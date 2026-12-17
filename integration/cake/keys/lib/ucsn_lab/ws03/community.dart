import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 's05.dart';
import 'vault.dart';

const communityDomain = 'UCSN-S05-community-v1';
Future<String> _hash(Object? data) async =>
    hex((await Sha256().hash(canonical(data))).bytes);
void _check(bool ok) {
  if (!ok) throw const FormatException('Invalid WS06 network proof');
}

Future<String> _fold(String value, List path) async {
  for (final step in path) {
    _check(
      step is List &&
          step.length == 2 &&
          ['left', 'right'].contains(step.first),
    );
    unhex(step[1] as String, 32);
    value = await _hash([
      communityDomain,
      'branch',
      if (step[0] == 'left') step[1],
      value,
      if (step[0] == 'right') step[1],
    ]);
  }
  return value;
}

/// Read public data only after the user requests it. Pin the network, node and finalized state.
Future<Json> communityInfo(
  S05Peer peer,
  String viewer,
  String target, {
  int? version,
}) async {
  final fields = {
    'viewer': publicHex(viewer),
    'target': publicHex(target),
    if (version != null) 'version': version,
  };
  final q = await peer.call('community-info', fields);
  await verifyCommunityInfo(peer, fields, q);
  return q;
}

Future<void> verifyCommunityInfo(S05Peer peer, Json fields, Json q) async {
  final binding = q['binding'] as List;
  _check(
    await _hash(binding) == peer.network &&
        q['network'] == peer.network &&
        fields['viewer'] == q['viewer'] &&
        fields['target'] == q['target'] &&
        binding.length == 5 &&
        binding[1]['system_address'] == q['system'] &&
        ['ws06-v1', 'ws06-v2'].contains(binding[4]['community']) &&
        binding[4]['owners'].contains(q['target']),
  );
  final roster = binding[2] as List;
  _check(roster.length == 3 && roster.toSet().length == 3);
  final view = q['profile'] as Json;
  _check(view['version'] == (fields['version'] ?? view['latest']));
  final cert = q['certificate'] as Json?;
  if (cert == null) {
    _check(
      q['height'] == 1 &&
          view['latest'] == 0 &&
          view['version'] == 0 &&
          view['card'] == null &&
          view['ratings'] == null &&
          (binding[4]['community'] != 'ws06-v2' || q['participating'] == true),
    );
    return;
  }
  final proof = q['proof'] as Json;
  final ratings = view['ratings'] as Json?;
  final counts = ratings == null
      ? null
      : {
          for (final k in ['data_vote', 'trust_vote'])
            k: {'yes': ratings[k]['yes'], 'no': ratings[k]['no']},
        };
  final leaf = await _hash([
    communityDomain,
    'card',
    q['target'],
    view['version'],
    view['activity'],
    view['card'],
    counts,
  ]);
  final versionRoot = await _fold(leaf, proof['versions'] as List);
  final wallet = await _hash([
    communityDomain,
    'wallet',
    q['target'],
    view['latest'],
    versionRoot,
  ]);
  final root = await _fold(wallet, proof['wallets'] as List);
  final bodyBytes = base64.decode(cert['body'] as String);
  final body = jsonDecode(utf8.decode(bodyBytes)) as Json;
  _check(
    root == proof['root'] &&
        root == body['community_root'] &&
        body['height'] + 1 == q['height'],
  );
  if (binding[4]['community'] == 'ws06-v2') {
    final viewer = (binding[4]['owners'] as List).indexOf(q['viewer']);
    final exited = body['exited'] as List;
    _check(viewer >= 0 && q['participating'] == !exited.contains(viewer));
  }
  final checkpoint = hex((await Sha256().hash(bodyBytes)).bytes);
  _check(checkpoint == q['prev']);
  final signers = <String>{};
  for (final vote in cert['votes'] as List) {
    final signer = vote['member'] as String;
    _check(
      roster.contains(signer) &&
          signers.add(signer) &&
          vote['root'] == checkpoint &&
          vote['height'] == body['height'] &&
          vote['prev'] == body['prev'] &&
          vote['producer'] == body['input']['miner'],
    );
    final List message;
    if (vote['round'] == 1) {
      message = [binding.first, 'vote', peer.network, checkpoint];
    } else {
      _check(vote['round'] == 2);
      message = [
        'UCSN-S05-checkpoint-ballot-v2',
        peer.network,
        2,
        vote['height'],
        vote['prev'],
        vote['producer'],
        checkpoint,
        await _hash(vote['split']),
      ];
    }
    _check(
      await Ed25519().verify(
        canonical(message),
        signature: Signature(
          unhex(vote['signature'], 64),
          publicKey: SimplePublicKey(
            unhex(signer, 32),
            type: KeyPairType.ed25519,
          ),
        ),
      ),
    );
  }
  _check(signers.length >= 2);
}

Json communityIntent(
  S05Peer peer,
  Json quote,
  String sender,
  String kind,
  Object? value,
) {
  _check(
    quote['viewer'] == publicHex(sender) &&
        quote['network'] == peer.network &&
        quote['producer'] is int &&
        quote['binding'][2][quote['producer']] == peer.member &&
        quote['profile']['version'] == quote['profile']['latest'],
  );
  final intent = <String, dynamic>{
    for (final key in [
      'network',
      'system',
      'target',
      'height',
      'prev',
      'producer',
    ])
      key: quote[key],
    'sender': publicHex(sender),
    'kind': kind,
    'version': quote['profile']['version'],
    'value': value,
  };
  final policy = quote['binding'][4];
  if (policy['community'] == 'ws06-v2') {
    intent['fee_atoms'] = 0;
    if (kind == 'publish' || kind == 'new-activity') {
      final rates = policy['profile_rates'] as List;
      final rate =
          rates.lastWhere((row) => row[0] <= intent['height'])[1] as int;
      _check(rate > 0 && rate <= 1000000000);
      while (true) {
        final bytes = canonical({'intent': intent, 'sig': '0' * 128}).length;
        final cost = (bytes * rate + 1023) ~/ 1024;
        if (intent['fee_atoms'] == cost) break;
        intent['fee_atoms'] = cost;
      }
    }
  }
  return intent;
}

Future<Json> sendCommunity(
  S05Peer peer,
  VaultSession vault,
  String owner,
  Json intent,
) async {
  final signed = await vault.signCommunity(owner, intent);
  final expected = await _hash(signed);
  Future<Json> call(String op) async {
    final r = await peer.call(op, {'message': signed});
    _check(r['message'] == expected && r['height'] == intent['height']);
    return r;
  }

  var receipt = await call('community-submit');
  for (var n = 0; receipt['status'] == 'pending' && n < 8; n++) {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    receipt = await call('community-receipt');
  }
  return receipt;
}
