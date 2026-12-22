import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import 'account.dart';
import 'secure_link.dart';
import 'community.dart' show communityInfo;

typedef Json = Map<String, dynamic>;
const receiverRequestPolicy = 'until-held-v2';
const paymentDomain = 'UCSN-S05-external-payment-v1';
const sharedLevy = 'gross-half-50bps-v1';
const _version = 'ucsn-s05-r2_v2-1';
String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

List<int> unhex(String value, int bytes) {
  if (value.length != bytes * 2 || !RegExp(r'^[0-9a-f]+$').hasMatch(value)) {
    throw const FormatException('Érvénytelen hexadecimális azonosító.');
  }
  return [
    for (var i = 0; i < value.length; i += 2)
      int.parse(value.substring(i, i + 2), radix: 16),
  ];
}

String publicHex(String label) {
  const prefix = 'ws03-local-';
  if (!label.startsWith(prefix))
    throw const FormatException('WS03 próbacím szükséges.');
  final bytes = base64Url.decode(label.substring(prefix.length));
  if (bytes.length != 32 || label != '$prefix${base64Url.encode(bytes)}') {
    throw const FormatException('Érvénytelen WS03 próbacím.');
  }
  return hex(bytes);
}

Object? _ordered(Object? value) {
  if (value is List) return value.map(_ordered).toList();
  if (value is Json) {
    return SplayTreeMap<String, dynamic>.from(
      value.map((k, v) => MapEntry(k, _ordered(v))),
    );
  }
  return value;
}

// Match the S05 Python encoder, including UTF-16 surrogate escapes for public profile text.
List<int> canonical(Object? value) {
  final out = StringBuffer();
  for (final unit in jsonEncode(_ordered(value)).codeUnits) {
    if (unit >= 127) {
      out.write(r'\u');
      out.write(unit.toRadixString(16).padLeft(4, '0'));
    } else {
      out.writeCharCode(unit);
    }
  }
  return ascii.encode(out.toString());
}

// The v2 encoder sorts object keys. Isolate a signed field without decoding and
// re-encoding its mining targets, which may exceed the Dart integer range.
String canonicalField(String raw, Json object, String field) {
  final keys = object.keys.toList()..sort();
  final i = keys.indexOf(field);
  if (i < 0) throw const FormatException('Missing signed field');
  String pair(String k) =>
      '${jsonEncode(k)}:${ascii.decode(canonical(object[k]))}';
  final before =
      '{${[...keys.take(i).map(pair), jsonEncode(field)].join(',')}:';
  final after = '${keys.skip(i + 1).map((k) => ',${pair(k)}').join()}}';
  if (!raw.startsWith(before) || !raw.endsWith(after)) {
    throw const FormatException('Invalid canonical packet');
  }
  return raw.substring(before.length, raw.length - after.length);
}

Future<String> _digest(Object? value) async =>
    hex((await Sha256().hash(canonical(value))).bytes);
String _nonce() {
  final random = Random.secure();
  return hex(List.generate(16, (_) => random.nextInt(256)));
}

class S05Peer {
  S05Peer(
    this.host,
    this.port,
    this.network,
    this.member, {
    this.binding,
    this.tlsDer,
  }) {
    if (host.isEmpty || port < 1 || port > 65535)
      throw const FormatException('Érvénytelen társcím.');
    unhex(network, 32);
    unhex(member, 32);
  }

  factory S05Peer.fromJson(Json data) => S05Peer(
    data['host'] as String,
    data['port'] as int,
    data['network'] as String,
    data['member'] as String,
    binding: data['binding'] as List?,
    tlsDer: data['tls_der'] as String?,
  );
  final String host, network, member;
  final int port;
  final List? binding;
  final String? tlsDer;
  Future<Socket> connect() => openTrialSocket(host, port, tlsDer);
  Json get profile => {
    'host': host,
    'port': port,
    'network': network,
    'member': member,
    if (binding != null) 'binding': binding,
    if (tlsDer != null) 'tls_der': tlsDer,
  };

  Future<Json> call(String op, Json fields) async {
    final request = {
      'network': network,
      'op': op,
      'nonce': _nonce(),
      ...fields,
    };
    final socket = await connect();
    try {
      socket.add([...canonical(request), 10]);
      final raw =
          await (() async {
            await socket.flush();
            final bytes = <int>[];
            await for (final chunk in socket) {
              final end = chunk.indexOf(10);
              bytes.addAll(end < 0 ? chunk : chunk.sublist(0, end));
              if (bytes.length >
                  (op == 'wallet-economy' || op == 'incoming-notice'
                      ? 4 * 1024 * 1024
                      : 65536))
                throw const FormatException('Túl nagy csomóponti válasz.');
              if (end >= 0) return utf8.decode(bytes);
            }
            throw const SocketException('Hiányos csomóponti válasz.');
          })().timeout(
            Duration(
              seconds: (op == 'submit' || op == 'community-submit') ? 120 : 8,
            ),
          );
      final reply = jsonDecode(raw) as Json;
      if (reply.containsKey('error'))
        throw StateError(
          'A csomópont elutasította a kérést: ${reply['error']}',
        );
      final payload = reply['data'];
      final data = op == 'peer-exchange'
          ? {'contacts': payload as List}
          : payload as Json;
      final exact = op == 'incoming-notice'
          ? canonicalField(raw, reply, 'data')
          : null;
      final dataHash = exact == null
          ? await _digest(payload)
          : hex((await Sha256().hash(ascii.encode(exact))).bytes);
      final valid =
          reply['member'] == member &&
          await Ed25519().verify(
            canonical([_version, 'reply', await _digest(request), dataHash]),
            signature: Signature(
              unhex(reply['signature'] as String, 64),
              publicKey: SimplePublicKey(
                unhex(member, 32),
                type: KeyPairType.ed25519,
              ),
            ),
          );
      if (!valid) throw const FormatException('Hibás csomóponti aláírás.');
      if (exact != null && data['packet'] != null) {
        return {...data, 'packet': canonicalField(exact, data, 'packet')};
      }
      return data;
    } finally {
      socket.destroy();
    }
  }

  Future<Set<String>> trustedVoters() async {
    final rules = binding;
    if (rules == null) return {};
    if (rules.length != 5 || await _digest(rules) != network) {
      throw const FormatException('Invalid payment network binding');
    }
    return (rules[2] as List).cast<String>().toSet();
  }

  Future<List<S05Peer>> discoverPaymentPeers() async {
    final rules = binding;
    if (rules == null) return [];
    if (rules.length != 5 || await _digest(rules) != network) {
      throw const FormatException('Invalid payment network binding');
    }
    final voters = rules[2] as List;
    final reply = await call('peer-exchange', {'contacts': []});
    final contacts = reply['contacts'] as List;
    if (contacts.length > voters.length)
      throw const FormatException('Invalid voter directory');
    final result = <S05Peer>[];
    for (final record in contacts) {
      final key = record['member'] as String;
      final ip = record['host'] as String;
      final port = record['port'] as int;
      final seq = record['seq'] as int;
      if (!voters.contains(key) ||
          InternetAddress.tryParse(ip) == null ||
          seq < 1 ||
          result.any((p) => p.member == key))
        throw const FormatException('Invalid voter contact');
      final valid = await Ed25519().verify(
        canonical(['UCSN-S05-voter-contact-v1', network, key, ip, port, seq]),
        signature: Signature(
          unhex(record['sig'] as String, 64),
          publicKey: SimplePublicKey(unhex(key, 32), type: KeyPairType.ed25519),
        ),
      );
      if (!valid)
        throw const FormatException('Invalid voter contact signature');
      // Discovery cannot add new TLS trust or redirect a remote client to loopback.
      if (tlsDer == null &&
          InternetAddress.tryParse(host)?.isLoopback == true &&
          InternetAddress.tryParse(ip)?.isLoopback == true) {
        result.add(S05Peer(ip, port, network, key, binding: rules));
      }
    }
    return result;
  }

  Future<S05Order> quote(
    String sender,
    String recipient,
    int amount, {
    int? requestedBps,
    bool shared = false,
  }) async {
    final keys = {
      'sender': publicHex(sender),
      'recipient': publicHex(recipient),
      'amount': amount,
    };
    final discounted = requestedBps == 25;
    if (shared && requestedBps != null && requestedBps != 50) {
      throw const FormatException('50/50 requires 0.5%');
    }
    final q = await call('wallet-quote', {
      ...keys,
      if (discounted) 'bps': 25,
      if (shared) 'levy_split': sharedLevy,
    });
    if (q['network'] != network ||
        keys.entries.any((e) => q[e.key] != e.value)) {
      throw const FormatException('Eltérő hálózat, összeg vagy címzett.');
    }
    // A non-community development network has no participation endpoint.
    // Its exported genesis binding proves which rules apply, even when offline.
    var rules = binding;
    if (rules != null &&
        (rules.length != 5 || await _digest(rules) != network)) {
      throw const FormatException('Invalid payment network binding.');
    }
    var participates = true;
    if (rules == null || rules[4]['community'] != null) {
      final Json state;
      try {
        state = await communityInfo(this, sender, sender);
      } on StateError catch (error) {
        if (rules == null &&
            error.message.toString().endsWith('WS06 disabled')) {
          throw const FormatException(
            'Régi S05-hálózat: importáld a binding mezőt tartalmazó kapcsolati profilt. / Import the connection profile with its network binding.',
          );
        }
        rethrow;
      }
      if (state['prev'] != q['prev'] || state['height'] != q['height']) {
        throw const FormatException(
          'A díjajánlat elavult. Kérj új előnézetet. / Refresh the fee preview.',
        );
      }
      rules = state['binding'] as List;
      if (rules[4]['community'] == 'ws06-v2') {
        participates = state['participating'] as bool;
      }
    }
    final policy = rules[4] as Json;
    final owners = policy['owners'] as List;
    if (rules[0] != _version ||
        rules[3] != paymentDomain ||
        (rules[2] as List).indexOf(member) != q['producer'] ||
        owners.indexOf(keys['sender']) != q['source'] ||
        owners.indexOf(keys['recipient']) != q['destination'] ||
        policy['ops'] != q['ops']) {
      throw const FormatException(
        'Eltérő hálózati díjajánlat. / Payment quote does not match the network.',
      );
    }
    if (discounted &&
        (!participates ||
            policy['wallet_economy'] != 'm02-m03-proof-v1' ||
            q['commission_rates'] is! Map ||
            q['commission_rates']['discount'] != 25)) {
      throw const FormatException(
        'A hálózat ennél a tárcánál nem engedélyezi a kedvezményes utalást. / Discount unavailable for this sender on this network.',
      );
    }
    if (shared != q.containsKey('levy_split') ||
        (shared &&
            (!participates ||
                policy['shared_levy'] != sharedLevy ||
                q['levy_split'] != sharedLevy))) {
      throw const FormatException('Incompatible shared commission quote');
    }
    final expectedBps = discounted ? 25 : (participates ? 50 : 0);
    if (q['bps'] != expectedBps) {
      throw const FormatException(
        'A jutalék nem felel meg a küldő igazolt részvételének. / Commission does not match the sender’s confirmed participation.',
      );
    }
    final intent = {
      for (final k in S05Order.fields.where(
        (k) => k != 'nonce' && !k.endsWith('_key'),
      ))
        k: q[k],
      'source_key': keys['sender'],
      'destination_key': keys['recipient'],
      'nonce': _nonce(),
      if (shared) 'levy_split': sharedLevy,
    };
    final order = S05Order(sender, recipient, intent);
    if (q['commission'] != order.commission ||
        q['debit'] != order.total ||
        !order.matchesSplit(q)) {
      throw const FormatException('Eltérő díjösszeg.');
    }
    if (requestedBps == null || requestedBps == order.basisPoints) return order;
    if (!participates || requestedBps < 50 || requestedBps > 10000) {
      throw const FormatException(
        'Ez a jutalék nem választható. / Commission unavailable.',
      );
    }
    final raised = S05Order(sender, recipient, {
      ...intent,
      'bps': requestedBps,
    });
    final funds = await balance(sender);
    if (funds['checkpoint'] != intent['prev'] ||
        funds['height'] + 1 != intent['height'] ||
        raised.total > funds['available']) {
      throw StateError(
        'A fedezet vagy a blokk megváltozott. / Check available funds and refresh.',
      );
    }
    return raised;
  }
}

class S05Order {
  S05Order(this.sender, this.recipient, Json values)
    : intent = Map.unmodifiable(values) {
    if (intent.length !=
            fields.length +
                (shared ? 1 : 0) +
                (intent.containsKey('receiver_request') ? 1 : 0) ||
        (intent.containsKey('receiver_request') &&
            (shared || intent['receiver_request'] != intent['nonce'])) ||
        (shared && intent['bps'] != 50) ||
        !fields.every(intent.containsKey) ||
        intent['source_key'] != publicHex(sender) ||
        intent['destination_key'] != publicHex(recipient) ||
        publicHex(sender) == publicHex(recipient))
      throw const FormatException('Érvénytelen utalás.');
    for (final k in [
      'source',
      'destination',
      'height',
      'producer',
      'amount',
      'bps',
      'ops',
    ]) {
      if (intent[k] is! int || intent[k] < 0)
        throw const FormatException('Érvénytelen utalási mező.');
    }
    if (intent['source'] == intent['destination'] ||
        intent['height'] == 0 ||
        intent['producer'] > 2 ||
        amount == 0 ||
        !(basisPoints == 0 ||
            basisPoints == 25 ||
            (basisPoints >= 50 && basisPoints <= 10000)) ||
        !_total.isValidInt)
      throw const FormatException('Érvénytelen utalási feltételek.');
    unhex(intent['network'] as String, 32);
    unhex(intent['prev'] as String, 32);
    unhex(intent['nonce'] as String, 16);
  }
  static const fields = [
    'amount',
    'bps',
    'destination',
    'destination_key',
    'height',
    'network',
    'nonce',
    'ops',
    'prev',
    'producer',
    'source',
    'source_key',
  ];
  final String sender, recipient;
  final Json intent;
  Future<String> get paymentId => _digest([paymentDomain, intent]);
  int get amount => intent['amount'] as int;
  int get operations => intent['ops'] as int;
  int get basisPoints => intent['bps'] as int;
  int get commission =>
      (BigInt.from(amount) * BigInt.from(basisPoints) ~/ BigInt.from(10000))
          .toInt();
  bool get shared => intent['levy_split'] == sharedLevy;
  int get senderLevy => shared ? commission ~/ 2 : commission;
  int get recipientLevy => commission - senderLevy;
  int get credit => amount - recipientLevy;
  bool matchesSplit(Json data) => shared
      ? data['sender_levy'] == senderLevy &&
            data['recipient_levy'] == recipientLevy &&
            data['credit'] == credit
      : !['sender_levy', 'recipient_levy', 'credit'].any(data.containsKey);

  Future<void> checkFresh(S05Peer peer) async {
    if (peer.network != intent['network'])
      throw StateError('Foreign payment network');
    final fresh = await peer.quote(
      sender,
      recipient,
      amount,
      requestedBps: basisPoints,
      shared: shared,
    );
    if (intent.keys.any(
      (k) =>
          k != 'nonce' &&
          k != 'receiver_request' &&
          fresh.intent[k] != intent[k],
    )) {
      throw StateError(
        'Megváltozott az ajánlat. Új ajánlat és jóváhagyás szükséges. / The quote changed. Request a fresh quote and approval.',
      );
    }
  }

  List<int> get recipientSigningBytes =>
      canonical([sharedLevy, 'recipient', intent]);
  Future<void> checkRecipient(String signature) async {
    if (!shared ||
        !await Ed25519().verify(
          recipientSigningBytes,
          signature: Signature(
            unhex(signature, 64),
            publicKey: SimplePublicKey(
              unhex(intent['destination_key'], 32),
              type: KeyPairType.ed25519,
            ),
          ),
        )) {
      throw const FormatException(
        'Érvénytelen fogadói jóváhagyás. / Invalid recipient approval.',
      );
    }
  }

  BigInt get _total =>
      BigInt.from(amount) + BigInt.from(senderLevy) + BigInt.from(operations);
  int get total => _total.toInt();
  List<int> get signingBytes => canonical([paymentDomain, intent]);
}

/// Version 1 signs a single slot. Version 2 signs a request that survives new slots.
class ReceiveRequest {
  ReceiveRequest(
    this.address,
    this.network,
    this.member,
    this.atoms,
    this.id,
    this.height,
    this.prev, {
    this.durable = false,
  }) {
    publicHex(address);
    unhex(network, 32);
    unhex(member, 32);
    unhex(id, 16);
    unhex(prev, 32);
    if (atoms <= 0 || height <= 0)
      throw const FormatException('Invalid payment request');
  }

  final String address, network, member, id, prev;
  final int atoms, height;
  final bool durable;
  factory ReceiveRequest.issue(
    String address,
    S05Peer peer,
    int atoms,
    Json balance,
  ) {
    if (balance['receiver_requests'] != receiverRequestPolicy) {
      throw StateError(
        'A hálózat nem támogat tartós fizetési kérelmet. / Network does not support durable requests.',
      );
    }
    return ReceiveRequest(
      address,
      peer.network,
      peer.member,
      atoms,
      _nonce(),
      balance['height'] + 1,
      balance['checkpoint'],
      durable: true,
    );
  }
  Map<String, String> get fields => {
    'network': network,
    'node': member,
    'atoms': atoms.toString(),
    'payment': id,
    if (durable) 'v': '2',
    'height': height.toString(),
    'prev': prev,
  };
  List<int> get signingBytes => canonical([
    durable ? 'UCSN-receiver-request-v2' : 'UCSN-receiver-request-v1',
    address,
    fields,
  ]);
  String uri(String signature) => Uri(
    scheme: 'ucsn',
    path: address,
    queryParameters: {...fields, 'sig': signature},
  ).toString();
  Future<void> verify(String signature) async {
    if (!await Ed25519().verify(
      signingBytes,
      signature: Signature(
        unhex(signature, 64),
        publicKey: SimplePublicKey(
          unhex(publicHex(address), 32),
          type: KeyPairType.ed25519,
        ),
      ),
    )) {
      throw const FormatException('Invalid receiving request signature');
    }
  }

  S05Order bind(S05Order quote) {
    final intent = quote.intent;
    if (quote.shared ||
        quote.recipient != address ||
        quote.amount != atoms ||
        intent['network'] != network ||
        (durable
            ? intent['height'] < height
            : (intent['height'] != height || intent['prev'] != prev))) {
      throw StateError(
        'A fizetési kérelem lejárt. Kérj új QR-kódot. / Request expired. Ask for a new code.',
      );
    }
    return S05Order(quote.sender, address, {
      ...intent,
      'nonce': id,
      if (durable) 'receiver_request': id,
    });
  }

  bool matches(Json notice) =>
      notice['request_nonce'] == id &&
      (durable
          ? notice['receiver_request'] == id && notice['height'] >= height
          : notice['height'] == height && notice['prev'] == prev) &&
      notice['recipient'] == address &&
      notice['network'] == network &&
      notice['credit'] == atoms;
}

/// A reusable reference to one immutable payer-approved network intent.
class ShopRequest {
  ShopRequest(this.order, this.member, this.reference) {
    unhex(member, 32);
    if (order.shared ||
        !RegExp(r'^[A-Za-z0-9._/-]{0,80}$').hasMatch(reference)) {
      throw const FormatException('Invalid shop payment request');
    }
  }

  final S05Order order;
  final String member;
  final String reference;
  static const domain = 'UCSN-shop-request-v1';
  Json get body => {
    'type': domain,
    'node': member,
    'reference': reference,
    'intent': order.intent,
  };
  List<int> get signingBytes => canonical([domain, body]);
  Future<String> get paymentId => _digest([paymentDomain, order.intent]);

  static Future<ShopRequest> verify(Json data) async {
    if (data.length != 5 ||
        data['type'] != domain ||
        data['intent'] is! Json ||
        data['node'] is! String ||
        data['reference'] is! String ||
        data['signature'] is! String) {
      throw const FormatException('Invalid shop payment request');
    }
    final intent = data['intent'] as Json;
    String address(String key) =>
        'ws03-local-${base64Url.encode(unhex(intent[key] as String, 32))}';
    final request = ShopRequest(
      S05Order(address('source_key'), address('destination_key'), intent),
      data['node'],
      data['reference'],
    );
    final valid = await Ed25519().verify(
      request.signingBytes,
      signature: Signature(
        unhex(data['signature'], 64),
        publicKey: SimplePublicKey(
          unhex(intent['destination_key'], 32),
          type: KeyPairType.ed25519,
        ),
      ),
    );
    if (!valid) throw const FormatException('Invalid shop signature');
    return request;
  }
}

class SignedTransfer {
  SignedTransfer(
    this.peer,
    this.order,
    this.signature, [
    this.recipientSignature,
  ]) {
    if (order.shared != (recipientSignature != null))
      throw const FormatException('Missing or unexpected recipient approval');
    if (recipientSignature != null) unhex(recipientSignature!, 64);
  }
  final String? recipientSignature;
  final S05Peer peer;
  final S05Order order;
  final String signature;
  Json get payment => {
    'intent': order.intent,
    'sig': signature,
    if (recipientSignature != null) 'recipient_sig': recipientSignature,
  };
  Json get stored => {
    'peer': peer.profile,
    'sender': order.sender,
    'recipient': order.recipient,
    'payment': payment,
  };
  factory SignedTransfer.restore(Json data) {
    final peer = S05Peer.fromJson(data['peer'] as Json);
    final payment = data['payment'] as Json;
    final order = S05Order(
      data['sender'] as String,
      data['recipient'] as String,
      payment['intent'] as Json,
    );
    if (peer.network != order.intent['network'])
      throw const FormatException('Eltérő mentett hálózat.');
    return SignedTransfer(
      peer,
      order,
      payment['sig'] as String,
      payment['recipient_sig'] as String?,
    );
  }
  Future<Json> receipt({bool submit = false, S05Peer? via}) async {
    final endpoint = via ?? peer;
    if (endpoint.network != peer.network ||
        (submit && endpoint.member != peer.member)) {
      throw const FormatException('Incompatible payment route');
    }
    final data = await endpoint.call(submit ? 'submit' : 'payment-receipt', {
      'payment': payment,
    });
    final id = await order.paymentId;
    if (data['payment'] != id || data['height'] != order.intent['height']) {
      throw const FormatException('Másik megbízáshoz tartozó nyugta.');
    }
    switch (data['status']) {
      case 'unknown':
        break;
      case 'not-included':
        unhex(data['checkpoint'] as String, 32);
        break;
      case 'pending':
      case 'finalized':
        unhex(data['checkpoint'] as String, 32);
        unhex(data['block'] as String, 32);
        if (data['amount'] != order.amount ||
            data['commission'] != order.commission ||
            data['operations'] != order.operations ||
            data['debit'] != order.total ||
            !order.matchesSplit(data)) {
          throw const FormatException('Eltérő nyugtaösszeg.');
        }
      default:
        throw const FormatException('Ismeretlen nyugtaállapot.');
    }
    return data;
  }
}
