// dart tool/paired_checkout.dart /path/to/UCSN-Coin report.json [pair count]
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void check(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<void> main(List<String> args) async {
  final count = args.length == 3 ? int.parse(args[2]) : 6;
  check(count >= 1 && count <= 40, '1–40 pairs');
  final dir = await Directory.systemTemp.createTemp('ucsn-paired-');
  final wallets = <VaultSession>[];
  Process? fixture;
  try {
    for (final name in ['local', 'distant', 'shop']) {
      wallets.add(
        await VaultSession.create(
          VaultFile(File('${dir.path}/$name')),
          'Disposable trial passphrase',
        ),
      );
    }
    final payee = wallets[2].address;
    final server = await Process.start('python3', [
      '-B',
      'tool/s05_test_network.py',
      args[0],
      publicHex(wallets[0].address),
      publicHex(payee),
      '--paired',
      publicHex(wallets[1].address),
    ]);
    fixture = server;
    server.stderr.listen(stderr.add);
    final lines = StreamIterator(
      server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
    );
    Future<Json> read() async {
      check(
        await lines.moveNext().timeout(const Duration(seconds: 45)),
        'Network exited',
      );
      return jsonDecode(lines.current) as Json;
    }

    await read();
    server.stdin.writeln('paired-links');
    final endpoints = await read();
    await lines.cancel();
    final shop = S05Peer.fromJson(endpoints['shop']);
    final distant = S05Peer.fromJson(endpoints['remote']);
    final witness = S05Peer.fromJson(endpoints['witness']);
    final qr = receivingUri(payee, shop);
    final profiles = <Json>[
      {
        ...endpoints['remote_from_shop'] as Json,
        'payment_peers': [endpoints['shop']],
      },
      {
        ...endpoints['shop_from_remote'] as Json,
        'payment_peers': [endpoints['remote']],
      },
    ];
    final samples = <Json>[];
    final ids = <String>{};
    final clocks = Stopwatch()..start();
    int now() => clocks.elapsedMicroseconds;
    const amounts = [10000, 20000];
    for (var pair = 0; pair < count; pair++) {
      final rows = List<Json>.generate(
        2,
        (i) => {
          'payer': i == 0 ? 'local' : 'distant',
          'atoms': amounts[i],
          'attempts': <Json>[],
        },
      );
      final start = now();
      Future<SignedTransfer> prepare(int i) async {
        final target = readReceivingAddress(qr);
        final peer = await selectPaymentPeer(
          profiles[i],
          preferredMember: target.member,
        );
        check(
          peer.member == [shop.member, distant.member][i],
          'Unexpected payment ingress',
        );
        final picked = now();
        final quote = await peer.quote(
          wallets[i].address,
          target.address,
          amounts[i],
        );
        final signed = await wallets[i].signPayment(peer, quote);
        final (previous, _) = await wallets[i].readTransfer();
        await wallets[i].saveTransfer(previous, signed);
        (rows[i]['attempts'] as List).add({
          'selected_member': peer.member,
          'height': quote.intent['height'],
          'selected_us': picked - start,
          'ready_us': now() - start,
        });
        return signed;
      }

      final signed = await Future.wait([prepare(0), prepare(1)]);
      final height = 2 * pair + 1;
      check(
        signed.every((s) => s.order.intent['height'] == height),
        'Different initial checkpoint',
      );
      final notices = <String, Json>{};
      Future<void> observe(int after) async {
        final deadline = now() + 30000000;
        while (now() < deadline) {
          final n = await incomingNotice(shop, payee, after);
          if (n['status'] == 'idle') continue;
          check(n['height'] == after + 1, 'Skipped incoming height');
          final item = notices.putIfAbsent(
            n['payment'] as String,
            () => {'credit': n['credit']},
          );
          item.putIfAbsent('${n['status']}_us', () => now() - start);
          if (n['status'] == 'finalized') return;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        throw TimeoutException(
          'No certified final notice at height ${after + 1}',
        );
      }

      Future<void> submit(int i) async {
        final attempt = (rows[i]['attempts'] as List).last as Json;
        attempt['submit_us'] = now() - start;
        try {
          final reply = await signed[i].receipt(submit: true);
          attempt['submit_status'] = reply['status'];
        } on StateError catch (e) {
          // A peer may already be processing the other candidate. Its final
          // receipt below decides whether a second signature is permissible.
          attempt['submit_error'] = e.toString();
        }
      }

      await Future.wait([observe(height - 1), submit(0), submit(1)]);
      Future<Json> settled(SignedTransfer transfer) async {
        for (var i = 0; i < 80; i++) {
          final result = await transfer.receipt(via: shop);
          if (['finalized', 'not-included'].contains(result['status']))
            return result;
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        throw TimeoutException('No terminal receipt');
      }

      final initial = await Future.wait(signed.map(settled));
      final losers = <int>[];
      for (var i = 0; i < 2; i++) {
        final receipt = initial[i];
        (rows[i]['attempts'] as List).last.addAll({
          'outcome': receipt['status'],
          'payment': receipt['payment'],
        });
        if (receipt['status'] == 'not-included') losers.add(i);
      }
      check(losers.length == 1, 'Unexpected number of payments at one height');
      final loser = losers.single;
      // Wait until the original producer independently confirms non-inclusion.
      for (var i = 0; i < 100; i++) {
        if ((await signed[loser].peer.balance(payee))['height'] == height)
          break;
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      check(
        (await signed[loser].receipt())['status'] == 'not-included',
        'Original producer has not confirmed exclusion',
      );
      signed[loser] = await prepare(
        loser,
      ); // new authorization by disposable test wallet
      await Future.wait([observe(height), submit(loser)]);
      for (var i = 0; i < 2; i++) {
        final result = await settled(signed[i]);
        final id = result['payment'] as String;
        check(
          result['status'] == 'finalized' && ids.add(id),
          'Missing or duplicate final payment',
        );
        (rows[i]['attempts'] as List).last.addAll({
          'outcome': 'finalized',
          'payment': id,
        });
        check(
          notices[id]?['credit'] == amounts[i] &&
              notices[id]?['finalized_us'] != null,
          'Missing recipient proof',
        );
        rows[i]['notice'] = notices[id];
        check(
          (await signed[i].receipt(submit: true))['payment'] == id,
          'Replay changed payment',
        );
      }
      for (final p in [shop, distant, witness]) {
        Json balance = {};
        for (var i = 0; i < 100; i++) {
          balance = await p.balance(payee);
          if (balance['height'] == height + 1) break;
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
        check(
          balance['confirmed'] == (pair + 1) * 30000 &&
              balance['pending_incoming'] == 0,
          'Balance mismatch',
        );
        final history = await p.history(payee, outgoing: false, limit: 100);
        final tx = (history['receipts'] as List)
            .map((r) => r['payment'])
            .toList();
        check(
          tx.length == ids.length &&
              ids.containsAll(tx) &&
              tx.toSet().length == ids.length,
          'History mismatch',
        );
      }
      samples.add({'pair': pair + 1, 'payments': rows});
      stderr.writeln('Pair ${pair + 1}: both finalized');
    }
    final checkpointResults = await Future.wait(
      [shop, distant, witness].map((p) => p.balance(payee)),
    );
    check(
      checkpointResults.map((v) => v['checkpoint']).toSet().length == 1,
      'Final checkpoint mismatch',
    );
    final payerBalances = <int>[];
    for (var i = 0; i < 2; i++) {
      final amount = amounts[i];
      final totalDebit = amount + amount * 50 ~/ 10000 + 5;
      final states = await Future.wait(
        [shop, distant, witness].map((p) => p.balance(wallets[i].address)),
      );
      check(
        states.every(
          (b) =>
              b['available'] == 5000000 - count * totalDebit &&
              b['reserved'] == 0,
        ),
        'Unexpected sender debit or reservation',
      );
      payerBalances.add(states.first['available'] as int);
    }
    final report = {
      'injected_rtt_ms': {'local': 4, 'distant': 188},
      'nodes': 3,
      'local_producer': shop.member,
      'distant_producer': distant.member,
      'network': shop.network,
      'pairs': samples,
      'unique_final_ids': ids.length,
      'receiver_states': checkpointResults,
      'sender_balances': payerBalances,
    };
    await File(
      args[1],
    ).writeAsString('${const JsonEncoder.withIndent('  ').convert(report)}\n');
  } finally {
    if (fixture != null) {
      await fixture.stdin.close();
      await fixture.exitCode.timeout(const Duration(seconds: 30));
    }
    for (final wallet in wallets) {
      wallet.close();
    }
    await dir.delete(recursive: true);
  }
}
