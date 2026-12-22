// Read-only check for the original two-host trial. Never load a wallet key.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/recovery.dart';
import '../lib/ucsn_lab/ws03/s05.dart';

Future<void> main(List<String> args) async {
  final dir = Directory(args.single);
  Json read(String name) =>
      jsonDecode(File('${dir.path}/$name.json').readAsStringSync()) as Json;
  final primary = read('profile');
  final voters = read('nodes');
  final remote = S05Peer.fromJson(primary);
  final owners = remote.binding![4]['owners'];
  String address(int i) =>
      'ws03-local-${base64Url.encode(unhex(owners[i], 32))}';
  final fallback = <Json>[
    for (final n in ['mac-v0', 'win-v1', 'win-v2'])
      if (voters.containsKey(n))
        {
          'network': remote.network,
          'member': voters[n]['node'],
          'port': voters[n]['port'],
          'host': '127.0.0.1',
        },
  ];
  if (fallback.isEmpty) throw StateError('No local voter');
  Future<Json> inspect(S05Peer p) async {
    final funds = await p.balance(address(4));
    final history = await p.history(address(4), outgoing: false);
    final receipt = (history['receipts'] as List).single;
    final proof = await incomingNotice(
      p,
      address(4),
      0,
      waitMs: 0,
      expectedCheckpoint: receipt['checkpoint'],
    );
    if (funds['height'] != 2 ||
        funds['checkpoint'] != history['checkpoint'] ||
        funds['confirmed'] != 899495 ||
        funds['pending_incoming'] != 0 ||
        proof['status'] != 'finalized' ||
        proof['payment'] != receipt['payment'] ||
        proof['credit'] != 1000000 ||
        proof['sender'] != address(3))
      throw StateError('Mismatched finality');
    return {'funds': funds, 'proof': proof, 'receipt': receipt};
  }

  final before = await inspect(remote);
  final samples = <int>[];
  for (final mode in ['silent', 'closed']) {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    final held = <Socket>[];
    if (mode == 'silent') {
      server.listen((s) {
        held.add(s);
        s.listen((_) {}, onError: (_) {});
      });
    } else {
      await server.close();
    }
    try {
      final profile = {
        ...primary,
        'host': '127.0.0.1',
        'port': port,
        'payment_peers': fallback,
      };
      final routes = ReadRoutes(S05Peer.fromJson(profile), profile);
      final clock = Stopwatch()..start();
      final after = await routes.read(inspect);
      samples.add(clock.elapsedMilliseconds);
      if (base64Encode(canonical(before)) != base64Encode(canonical(after)) ||
          (mode == 'silent' && held.isEmpty)) {
        throw StateError('Failover mismatch');
      }
    } finally {
      if (mode == 'silent') await server.close();
      for (final s in held) {
        s.destroy();
      }
    }
  }
  print(
    jsonEncode({
      'os': Platform.operatingSystem,
      'silent_ms': samples[0],
      'closed_ms': samples[1],
      'height': 2,
      'same_credit': true,
      'same_proof': true,
      'same_balance': true,
      'submit_count': 0,
    }),
  );
}
