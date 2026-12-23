import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 's05.dart';

const _economy = 'UCSN-S05-wallet-economy-v1';
const _ballot = 'UCSN-S05-checkpoint-ballot-v2';
const _settlement = 'UCSN-S05-network-settlement-v1';
const _version = 'ucsn-s05-r2_v2-1';

void _check(bool ok) {
  if (!ok)
    throw const FormatException(
      'Érvénytelen hálózati igazolás. / Invalid network proof.',
    );
}

Future<String> _hash(Object? data) async =>
    hex((await Sha256().hash(canonical(data))).bytes);

Future<void> _verify(String member, String sig, List message) async {
  _check(
    await Ed25519().verify(
      canonical(message),
      signature: Signature(
        unhex(sig, 64),
        publicKey: SimplePublicKey(
          unhex(member, 32),
          type: KeyPairType.ed25519,
        ),
      ),
    ),
  );
}

Future<void> _first(Json v, String network) async {
  _check(
    v['round'] == 1 &&
        v['producer'] is int &&
        v['producer'] >= 0 &&
        v['producer'] < 3,
  );
  unhex(v['root'] as String, 32);
  await _verify(v['member'], v['signature'], [
    _version,
    'vote',
    network,
    v['root'],
  ]);
  await _verify(v['member'], v['context_signature'], [
    _ballot,
    network,
    1,
    v['height'],
    v['prev'],
    v['producer'],
    v['root'],
  ]);
}

Future<void> _votes(
  List votes,
  List roster,
  String network,
  String root,
  Json body,
) async {
  _check(votes.length >= 2 && votes.length <= 3);
  final members = <String>{};
  final round = votes.first['round'];
  String? splitHash;
  for (final v in votes.cast<Json>()) {
    _check(
      roster.contains(v['member']) &&
          members.add(v['member']) &&
          v['round'] == round &&
          v['height'] == body['height'] &&
          v['prev'] == body['prev'] &&
          v['root'] == root &&
          v['producer'] == body['input']['miner'],
    );
    if (round == 1) {
      await _first(v, network);
    } else {
      _check(round == 2);
      final split = v['split'] as List;
      final digest = await _hash(split);
      if (splitHash == null) {
        _check(
          split.length == 3 &&
              split.map((x) => x['root']).toSet().length == 3 &&
              split.map((x) => x['producer']).toSet().length == 3 &&
              v['producer'] == (v['height'] - 1) % 3,
        );
        for (var i = 0; i < 3; i++) {
          final first = split[i] as Json;
          _check(
            first['member'] == roster[i] &&
                first['height'] == v['height'] &&
                first['prev'] == v['prev'],
          );
          await _first(first, network);
          if (first['producer'] == v['producer']) _check(first['root'] == root);
        }
        splitHash = digest;
      }
      _check(digest == splitHash);
      await _verify(v['member'], v['signature'], [
        _ballot,
        network,
        2,
        v['height'],
        v['prev'],
        v['producer'],
        root,
        digest,
      ]);
    }
  }
}

Future<void> _phases(
  Json packet,
  Json body,
  List roster,
  String network,
  String root, {
  bool held = false,
}) async {
  final input = body['input'] as Json;
  if (!input.containsKey('external_payment')) {
    _check(input.containsKey('system_message'));
    return;
  }
  final order = body['payload']['payment'] as Json;
  final credit =
      BigInt.from(order['amount']) - BigInt.from(order['recipient_fee'] ?? 0);
  final debit = credit + BigInt.from(order['fee']) + BigInt.from(order['ops']);
  _check(
    credit.isValidInt &&
        debit.isValidInt &&
        credit >= BigInt.zero &&
        debit >= credit,
  );
  var prev = await _hash(input['external_payment']);
  final evidence = packet['settlement'] as Json;
  const phases = ['hold', 'debit', 'credit'];
  _check(evidence.keys.every(phases.contains));
  var quorum = true;
  for (final phase in phases) {
    final command = phase == 'credit'
        ? [order['destination'], credit.toInt()]
        : [order['source'], debit.toInt()];
    final message = [
      _settlement,
      network,
      body['height'],
      body['prev'],
      root,
      phase,
      prev,
      command,
    ];
    final attestations = (evidence[phase] ?? <String, dynamic>{}) as Json;
    _check(
      (quorum || attestations.isEmpty) &&
          attestations.keys.every(roster.contains),
    );
    quorum = attestations.length >= 2;
    if (phase == 'hold') _check(quorum);
    for (final a in attestations.entries) {
      await _verify(a.key, a.value, message);
    }
    prev = await _hash(message);
  }
  _check(held != quorum);
}

// The packet is canonical JSON with "body" first. Preserve its exact bytes:
// native work targets can be larger than Dart's integer range.
Future<Json> _certifiedBody(
  String raw,
  List roster,
  String network,
  String? expectedRoot,
  int height, {
  bool held = false,
}) async {
  final packet = jsonDecode(raw) as Json;
  final bodyText = canonicalField(raw, packet, 'body');
  final root = hex((await Sha256().hash(ascii.encode(bodyText))).bytes);
  _check(expectedRoot == null || root == expectedRoot);
  final body = packet['body'] as Json;
  _check(body['height'] == height && body['profile'] == 'network-v2');
  await _votes(packet['votes'] as List, roster, network, root, body);
  await _phases(packet, body, roster, network, root, held: held);
  return body;
}

/// Returns null only for genesis, where no voter-certified statement exists.
Future<Json?> verifiedEconomy(
  S05Peer peer,
  String address, {
  required String checkpoint,
  required int height,
}) async {
  final owner = publicHex(address);
  final reply = await peer.call('wallet-economy', {'owner': owner});
  return verifyEconomyReply(
    peer.network,
    owner,
    reply,
    checkpoint: checkpoint,
    height: height,
  );
}

Future<Json?> verifyEconomyReply(
  String network,
  String owner,
  Json reply, {
  required String checkpoint,
  required int height,
}) async {
  final binding = reply['binding'] as List;
  _check(
    reply['version'] == 1 &&
        reply['network'] == network &&
        binding.length == 5 &&
        binding.first == _version &&
        binding[3] == paymentDomain &&
        await _hash(binding) == network &&
        binding[4]['wallet_economy'] == 'm02-m03-proof-v1',
  );
  if (reply['height'] != height || reply['checkpoint'] != checkpoint) {
    throw StateError(
      'A blokk megváltozott. Frissítsd az egyenleget. / The checkpoint changed. Refresh the balance.',
    );
  }
  _check(height >= 0);
  final view = reply['view'] as Json;
  final owners = binding[4]['owners'] as List;
  var index = owners.indexOf(owner), width = owners.length;
  _check(index >= 0 && view['owner'] == owner && view['account'] == index);
  if (height == 0) {
    _check(
      reply['certificate'] == null &&
          checkpoint ==
              await _hash([
                'UCSN-system-lab-v1',
                'r2_v2',
                binding[1]['genesis'],
              ]),
    );
    return null;
  }
  final roster = binding[2] as List;
  _check(roster.length == 3 && roster.toSet().length == 3);
  final body = await _certifiedBody(
    ascii.decode(base64.decode(reply['certificate'])),
    roster,
    network,
    checkpoint,
    height,
  );
  var hash = await _hash([_economy, 'leaf', view]);
  for (final step in reply['proof']['path'] as List) {
    _check(
      width > 1 &&
          step is List &&
          step.length == 2 &&
          step[0] == (index.isOdd ? 'left' : 'right'),
    );
    final other = step[1] as String;
    unhex(other, 32);
    if (index.isEven && index + 1 == width) _check(other == hash);
    hash = await _hash([
      _economy,
      'branch',
      if (index.isOdd) other,
      hash,
      if (index.isEven) other,
    ]);
    index ~/= 2;
    width = (width + 1) ~/ 2;
  }
  _check(
    width == 1 &&
        hash == reply['proof']['root'] &&
        hash == body['economic_root'],
  );
  for (final field in [
    'reference_atoms',
    'reference_incoming_atoms',
    'reference_outgoing_atoms',
    'earned_atoms',
    'paid_atoms',
    'pending_atoms',
  ]) {
    _check(view[field] is int && view[field] >= 0);
  }
  final remaining = view['remaining_exclusion_seconds'];
  _check(
    view['eligible'] is bool &&
        view['participating'] is bool &&
        remaining is List &&
        remaining.length == 2 &&
        remaining[0] is int &&
        remaining[0] >= 0 &&
        remaining[1] is int &&
        remaining[1] > 0 &&
        ['none', 'incoming', 'outgoing'].contains(view['reference_source']),
  );
  return view;
}

/// Returns the next signed incoming settlement after the last finalized cursor.
Future<Json> incomingNotice(
  S05Peer peer,
  String address,
  int after, {
  int waitMs = 1500,
  String? requestId,
  int? requestAtoms,
  String? expectedCheckpoint,
}) async {
  final owner = publicHex(address);
  final reply = await peer.call('incoming-notice', {
    'owner': owner,
    'after': after,
    'wait_ms': waitMs,
    if (requestId != null) ...{
      'receiver_request': requestId,
      'amount': requestAtoms,
    },
  });
  final h = reply['height'];
  final status = reply['status'];
  _check(h is int && h >= after);
  if (status == 'idle') {
    _check(
      reply['packet'] == null &&
          (requestId == null ||
              reply['receiver_requests'] == receiverRequestPolicy),
    );
    return {'status': status, 'height': h};
  }
  final binding = reply['binding'] as List;
  _check(
    (status == 'held' || status == 'finalized') &&
        h > after &&
        binding.length == 5 &&
        binding.first == _version &&
        binding[3] == paymentDomain &&
        await _hash(binding) == peer.network &&
        binding[4]['settlement'] == 'network-v2',
  );
  final voters = binding[2] as List;
  _check(voters.length == 3 && voters.toSet().length == 3);
  final body = await _certifiedBody(
    reply['packet'],
    voters,
    peer.network,
    expectedCheckpoint,
    h,
    held: status == 'held',
  );
  final witness = body['input']['external_payment'] as Json;
  final intent = witness['intent'] as Json;
  final owners = binding[4]['owners'] as List;
  final terms = body['payload']['payment'] as Json;
  final src = intent['source'] as int, dst = intent['destination'] as int;
  _check(
    src >= 0 &&
        src < owners.length &&
        dst >= 0 &&
        dst < owners.length &&
        owners[dst] == owner &&
        intent['network'] == peer.network &&
        intent['prev'] == body['prev'] &&
        intent['height'] == h &&
        intent['producer'] == body['input']['miner'] &&
        intent['ops'] == binding[4]['ops'],
  );
  final senderKey = owners[src] as String;
  final keyed =
      intent.containsKey('source_key') || intent.containsKey('destination_key');
  final order = S05Order(
    'ws03-local-${base64Url.encode(unhex(senderKey, 32))}',
    address,
    {
      ...intent,
      if (!keyed) ...{'source_key': senderKey, 'destination_key': owner},
    },
  );
  _check(
    terms['tx'] == 3 * h + intent['producer'] &&
        terms['source'] == src &&
        terms['destination'] == dst &&
        terms['amount'] == order.amount &&
        terms['ops'] == order.operations &&
        terms['bps'] == order.basisPoints &&
        terms['fee'] == order.commission &&
        (terms['recipient_fee'] ?? 0) == order.recipientLevy &&
        witness.length == (order.shared ? 3 : 2),
  );
  await _verify(senderKey, witness['sig'], [paymentDomain, intent]);
  if (order.shared) {
    _check(keyed && binding[4]['shared_levy'] == sharedLevy);
    await order.checkRecipient(witness['recipient_sig']);
  }
  if (intent.containsKey('receiver_request')) {
    _check(keyed && binding[4]['receiver_requests'] == receiverRequestPolicy);
  }
  if (requestId != null)
    _check(
      intent['receiver_request'] == requestId && order.credit == requestAtoms,
    );
  return {
    if (intent.containsKey('receiver_request'))
      'receiver_request': intent['receiver_request'],
    'block': body['payload']['h'],
    'sender': order.sender,
    'status': status,
    'height': h,
    'payment': await _hash([paymentDomain, intent]),
    'request_nonce': intent['nonce'],
    'prev': intent['prev'],
    'recipient': address,
    'network': peer.network,
    'credit': order.credit,
  };
}

/// A node's receipt summary alone does not certify a merchant payment.
extension MerchantReceipt on SignedTransfer {
  Future<Json> checkedReceipt({bool submit = false, S05Peer? via}) async {
    final result = await receipt(submit: submit, via: via);
    final request = order.intent['receiver_request'] as String?;
    if (request != null && result['status'] == 'finalized') {
      final proof = await incomingNotice(
        via ?? peer,
        order.recipient,
        0,
        waitMs: 0,
        requestId: request,
        requestAtoms: order.credit,
        expectedCheckpoint: result['checkpoint'] as String,
      );
      _check(
        proof['status'] == 'finalized' &&
            proof['payment'] == result['payment'] &&
            proof['sender'] == order.sender &&
            proof['height'] == result['height'] &&
            proof['block'] == result['block'],
      );
    }
    return result;
  }
}
