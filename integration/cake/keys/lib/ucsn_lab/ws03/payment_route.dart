import 'dart:async';
import 'dart:math' as math;

import 's05.dart';

typedef RouteArea = ({double lat, double lon});

// A QR may suggest a node identity. It never supplies a socket address.
typedef ReceivingAddress = ({
  String address,
  String? network,
  String? member,
  int? atoms,
  ReceiveRequest? request,
  String? signature,
});

String receivingUri(String address, S05Peer peer, {int? atoms}) {
  if (atoms != null && atoms <= 0) throw ArgumentError.value(atoms);
  return Uri(
    scheme: 'ucsn',
    path: address,
    queryParameters: {
      'network': peer.network,
      'node': peer.member,
      if (atoms != null) 'atoms': atoms.toString(),
    },
  ).toString();
}

ReceivingAddress readReceivingAddress(String input) {
  if (!input.startsWith('ucsn:')) {
    publicHex(input);
    return (
      address: input,
      network: null,
      member: null,
      atoms: null,
      request: null,
      signature: null,
    );
  }
  final uri = Uri.parse(input);
  final fields = uri.queryParametersAll;
  final fixed = fields.containsKey('payment');
  final durable = fields.containsKey('v');
  final allowed = {
    if (fixed && durable) 'v',
    'node',
    'network',
    'atoms',
    if (fixed) ...{'payment', 'height', 'prev', 'sig'},
  };
  if ((durable && fields['v']?.join() != '2') ||
      uri.hasAuthority ||
      uri.hasFragment ||
      fields.keys.any((key) => !allowed.contains(key)) ||
      fields.values.any((v) => v.length != 1) ||
      (fixed && fields.length != allowed.length) ||
      fields['node']?.length != 1 ||
      fields['network']?.length != 1) {
    throw const FormatException('Invalid UCSN payment address');
  }
  publicHex(uri.path);
  final network = fields['network']!.single, member = fields['node']!.single;
  unhex(network, 32);
  unhex(member, 32);
  final price = fields['atoms']?.single;
  final atoms = price == null ? null : int.tryParse(price, radix: 10);
  if (price != null &&
      (atoms == null || atoms <= 0 || atoms.toString() != price)) {
    throw const FormatException('Invalid UCSN payment amount');
  }
  ReceiveRequest? request;
  final signature = fields['sig']?.single;
  if (fixed) {
    final rawHeight = fields['height']!.single;
    final height = int.tryParse(rawHeight, radix: 10);
    if (height == null || height.toString() != rawHeight || atoms == null) {
      throw const FormatException('Invalid payment request');
    }
    unhex(signature!, 64);
    request = ReceiveRequest(
      uri.path,
      network,
      member,
      atoms,
      fields['payment']!.single,
      height,
      fields['prev']!.single,
      durable: durable,
    );
  }
  return (
    address: uri.path,
    network: network,
    member: member,
    atoms: atoms,
    request: request,
    signature: signature,
  );
}

RouteArea? readArea(dynamic data) {
  if (data is! List || data.length != 2) return null;
  final lat = data[0], lon = data[1];
  if (lat is! num ||
      lon is! num ||
      !lat.isFinite ||
      !lon.isFinite ||
      lat.abs() > 90 ||
      lon.abs() > 180) {
    return null;
  }
  return (lat: lat.toDouble(), lon: lon.toDouble());
}

// Haversine's monotonic term, also valid across the date line.
double _distance(RouteArea a, RouteArea? b) {
  if (b == null) return double.infinity;
  const rad = math.pi / 180;
  final dy = math.sin((b.lat - a.lat) * rad / 2);
  final dx = math.sin((b.lon - a.lon) * rad / 2);
  return dy * dy + math.cos(a.lat * rad) * math.cos(b.lat * rad) * dx * dx;
}

typedef _Reply = ({
  S05Peer peer,
  int height,
  String prev,
  int producer,
  int ms,
});

/// Optional preflight uses one authenticated, read-only request to a known
/// endpoint. The QR supplies its identity only. Normal quote checks still run.
Future<String?> probeReceiverRoute(
  Json directory,
  ReceiveRequest request,
) async {
  final entries = directory['payment_peers'] ?? const [];
  final receivers = directory['receiving_nodes'] ?? const [];
  if (entries is! List ||
      receivers is! List ||
      entries.length + receivers.length > 128)
    return null;
  try {
    final known = [
      directory,
      ...entries.whereType<Json>(),
      ...receivers.whereType<Json>(),
    ];
    final endpoint = known
        .where(
          (p) =>
              p['network'] == request.network && p['member'] == request.member,
        )
        .firstOrNull;
    if (endpoint == null) return null;
    final peer = S05Peer.fromJson(endpoint);
    final clock = Stopwatch()..start();
    final reply = await peer
        .call('route-probe', {})
        .timeout(const Duration(milliseconds: 1500));
    if (reply['network'] != request.network ||
        reply['member'] != request.member ||
        reply['height'] is! int ||
        reply['height'] < request.height - 1 ||
        (reply['height'] == request.height - 1 &&
            reply['checkpoint'] != request.prev))
      return null;
    final load = reply['active_other'];
    final neighbours = reply['neighbours'];
    if (load is! int ||
        load < 0 ||
        neighbours is! List ||
        neighbours.length > 3)
      return null;
    if (load == 0 && clock.elapsedMilliseconds < 100) return request.member;
    final trusted = [directory, ...entries.whereType<Json>()]
        .where((p) => p['network'] == request.network)
        .map((p) => p['member'])
        .toSet();
    final candidates =
        neighbours
            .whereType<Json>()
            .where(
              (n) =>
                  trusted.contains(n['member']) &&
                  n['age_ms'] is int &&
                  n['age_ms'] >= 0 &&
                  n['age_ms'] <= 2000 &&
                  n['rtt_us'] is int &&
                  n['rtt_us'] >= 0,
            )
            .toList()
          ..sort((a, b) => (a['rtt_us'] as int).compareTo(b['rtt_us'] as int));
    return candidates.isEmpty
        ? request.member
        : candidates.first['member'] as String;
  } on Exception {
    return null;
  } on StateError {
    return null;
  } on TypeError {
    return null;
  }
}

Future<S05Peer> selectPaymentPeer(
  Json profile, {
  RouteArea? area,
  bool receiving = false,
  String? preferredMember,
  String? requiredMember,
  S05Order? request,
  Future<Json> Function(S05Peer)? probe,
}) async {
  final primary = S05Peer.fromJson(profile);
  final nodes = profile['payment_peers'] ?? [];
  if (nodes is! List || nodes.length > 128) {
    throw const FormatException('Invalid payment peer directory');
  }
  final entries = <({S05Peer peer, RouteArea? area})>[];
  for (final item in nodes) {
    if (item is! Json || item['network'] != primary.network) continue;
    final peer = S05Peer.fromJson({...item, 'binding': primary.binding});
    entries.add((peer: peer, area: readArea(item['area'])));
  }
  if (area != null) {
    entries.sort(
      (a, b) => _distance(area, a.area).compareTo(_distance(area, b.area)),
    );
  }
  // The signed intent identifies the receiving wallet's chosen producer.
  // Include its known endpoints even if they fall outside the regional shortlist.
  final voters = primary.binding?.elementAtOrNull(2);
  final slot = request?.intent['producer'];
  final pinned = voters is List && slot is int
      ? voters.elementAtOrNull(slot)
      : null;
  final selected = <(String, int, String), S05Peer>{};
  for (final peer in [
    primary,
    if (pinned != null || requiredMember != null || preferredMember != null)
      ...entries
          .where(
            (e) =>
                e.peer.member == (pinned ?? requiredMember ?? preferredMember),
          )
          .map((e) => e.peer)
          .take(4),
    ...entries.map((e) => e.peer),
  ]) {
    selected[(peer.host, peer.port, peer.member)] = peer;
  }
  Future<List<S05Peer>> discover(S05Peer seed) async {
    try {
      return await seed.discoverPaymentPeers().timeout(
        const Duration(milliseconds: 1500),
      );
    } on Exception {
      return [];
    } on StateError {
      return [];
    } on TypeError {
      return [];
    }
  }

  final replies = <_Reply>[];
  final recipientContacts = <String>{};
  Future<void> measure(S05Peer peer) async {
    final clock = Stopwatch()..start();
    try {
      final info = await (probe?.call(peer) ?? peer.call('payment-info', {}))
          .timeout(const Duration(milliseconds: 1500));
      final height = info['height'],
          producer = info['producer'],
          prev = info['prev'];
      if (info['network'] != primary.network ||
          height is! int ||
          height < 1 ||
          producer is! int ||
          producer < 0 ||
          producer > 2 ||
          prev is! String ||
          (voters is List && voters.elementAtOrNull(producer) != peer.member))
        return;
      unhex(prev, 32);
      replies.add((
        peer: peer,
        height: height,
        prev: prev,
        producer: producer,
        ms: clock.elapsedMilliseconds,
      ));
    } on Exception {
      // An unavailable or malformed candidate cannot provide a route.
    } on StateError {
      // A read-only node can decline payment-info.
    } on TypeError {
      // A malformed wire response from one candidate must not mask healthy peers.
    }
  }

  final seeds = selected.values.toList();
  final known = <(String, int, String)>{};
  for (int i = 0; i < seeds.length; i += 12) {
    final batch = seeds.skip(i).take(12).toList();
    known.addAll(batch.map((p) => (p.host, p.port, p.member)));
    await Future.wait(
      batch.map((seed) async {
        await Future.wait([
          measure(seed),
          if (probe == null && seed.binding != null)
            discover(seed).then((contacts) async {
              if (seed.member == preferredMember) {
                recipientContacts.addAll(contacts.map((p) => p.member));
              }
              await Future.wait(
                contacts
                    .where((p) => known.add((p.host, p.port, p.member)))
                    .map(measure),
              );
            }),
        ]);
      }),
    );
    if (replies.any(
      (r) =>
          (slot == null || slot == r.producer) &&
          (requiredMember == null || r.peer.member == requiredMember),
    ))
      break;
  }
  if (replies.isEmpty) return primary; // normal quote still verifies this peer
  final height = replies.map((r) => r.height).reduce(math.max);
  final current = replies.where((r) => r.height == height).toList();
  if (current.map((r) => r.prev).toSet().length != 1) {
    throw StateError('Eltérő végleges állapot / Conflicting checkpoints');
  }
  if (request != null) {
    current.removeWhere(
      (r) =>
          r.producer != slot ||
          r.height != request.intent['height'] ||
          r.prev != request.intent['prev'],
    );
    if (current.isEmpty)
      throw StateError(
        'Az aláírt kérelemhez nincs friss útvonal. / No current route for the signed request.',
      );
  }
  if (requiredMember != null) {
    current.removeWhere((r) => r.peer.member != requiredMember);
    if (current.isEmpty)
      throw StateError(
        'Az eredeti befogadó nem érhető el. / Original producer unavailable.',
      );
  }
  current.sort((a, b) => a.ms.compareTo(b.ms));
  final preferred = preferredMember ?? (receiving ? primary.member : null);
  if (preferred != null) {
    for (final r in current) {
      if (r.peer.member == preferred && r.ms <= current.first.ms + 100)
        return r.peer;
    }
  }
  for (final r in current) {
    if (recipientContacts.contains(r.peer.member) &&
        r.ms <= current.first.ms + 100)
      return r.peer;
  }
  return current.first.peer;
}
