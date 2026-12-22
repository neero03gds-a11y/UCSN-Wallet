import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  test(
    'Two wallets use the same receiver-issued code at different nodes',
    () async {
      final dir = await Directory.systemTemp.createTemp('receiver-qr-');
      addTearDown(() => dir.delete(recursive: true));
      final wallets = <VaultSession>[];
      for (final name in ['receiver', 'first', 'second']) {
        final w = await VaultSession.create(
          VaultFile(File('${dir.path}/$name')),
          'Disposable trial passphrase',
        );
        wallets.add(w);
        addTearDown(w.close);
      }
      final receiver = wallets[0];
      final server = await Process.start('python3', [
        '-B',
        'tool/s05_test_network.py',
        coin,
        publicHex(wallets[1].address),
        publicHex(receiver.address),
        '--paired',
        publicHex(wallets[2].address),
      ]);
      server.stderr.listen(stderr.add);
      final lines = StreamIterator(
        server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
      );
      addTearDown(() async {
        await server.stdin.close();
        await lines.cancel();
        await server.exitCode;
      });
      expect(await lines.moveNext(), isTrue);
      server.stdin.writeln('paired-links');
      expect(await lines.moveNext(), isTrue);
      final endpoints = jsonDecode(lines.current) as Json;
      final routes = [
        S05Peer.fromJson(endpoints['shop']),
        S05Peer.fromJson(endpoints['remote']),
      ];
      final entry = routes.first;
      const atoms = 1000000;
      final qr = await receiver.signReceiveRequest(
        ReceiveRequest.issue(
          receiver.address,
          entry,
          atoms,
          await entry.balance(receiver.address),
        ),
      );
      final target = readReceivingAddress(qr);
      final request = target.request!;
      expect(request.member, entry.member);
      expect(request.atoms, atoms);
      expect(request.address, receiver.address);
      expect(qr, isNot(contains(wallets[1].address)));
      expect(qr, isNot(contains(wallets[2].address)));
      await request.verify(target.signature!);
      final altered = readReceivingAddress(
        qr.replaceFirst('atoms=1000000', 'atoms=1000001'),
      );
      await expectLater(
        altered.request!.verify(altered.signature!),
        throwsFormatException,
      );
      // Another transaction advances the tip while both wallets hold the same QR.
      final missed = await wallets[2].signPayment(
        entry,
        request.bind(
          await entry.quote(wallets[2].address, receiver.address, atoms),
        ),
      );
      final other = await wallets[1].signPayment(
        entry,
        await entry.quote(wallets[1].address, wallets[2].address, 100),
      );
      await other.receipt(submit: true);
      for (final route in routes) {
        while ((await other.receipt(via: route))['status'] != 'finalized') {
          await Future<void>.delayed(const Duration(milliseconds: 35));
        }
      }
      expect((await missed.receipt())['status'], 'not-included');
      final opening = [
        for (final wallet in wallets.skip(1))
          (await entry.balance(wallet.address))['confirmed'] as int,
      ];
      final signed = await Future.wait(
        List.generate(2, (i) async {
          final wallet = wallets[i + 1], peer = routes[i];
          final quote = await peer.quote(
            wallet.address,
            request.address,
            request.atoms,
          );
          return wallet.signPayment(peer, request.bind(quote));
        }),
      );
      final holds = <String>{};
      // Each replay goes to its signed producer. An entry-side final notice
      // alone does not mean that the remote producer has caught up.
      Future<void> observe(S05Peer route) async {
        final deadline = DateTime.now().add(const Duration(seconds: 30));
        while (DateTime.now().isBefore(deadline)) {
          final notice = await incomingNotice(
            route,
            receiver.address,
            request.height - 1,
          );
          if (notice['status'] == 'idle') continue;
          expect(request.matches(notice), isTrue);
          holds.add(notice['payment'] as String);
          if (notice['status'] == 'finalized') return;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        fail('No final merchant proof at ${route.member}');
      }

      await Future.wait([
        for (final route in routes) observe(route),
        for (final transfer in signed)
          () async {
            try {
              await transfer.receipt(submit: true);
            } on StateError {
              /* An occupied checkpoint is resolved below. */
            }
          }(),
      ]);
      expect(holds, hasLength(1));
      final receipts = await Future.wait(
        signed.map((t) => t.receipt(via: entry)),
      );
      expect(
        receipts.map((r) => r['status']),
        unorderedEquals(['finalized', 'not-included']),
      );
      for (int i = 0; i < 2; i++) {
        final won = receipts[i]['status'] == 'finalized';
        expect(holds.contains(await signed[i].order.paymentId), won);
        final funds = await entry.balance(wallets[i + 1].address);
        expect(funds['reserved'], 0);
        expect(
          funds['confirmed'],
          opening[i] - (won ? signed[i].order.total : 0),
        );
        expect(await signed[i].checkedReceipt(submit: true), receipts[i]);
      }
      expect((await entry.balance(receiver.address))['confirmed'], atoms);
      expect(
        (await entry.history(receiver.address, outgoing: false))['receipts'],
        hasLength(1),
      );
      final nextQuote = await entry.quote(
        wallets[1].address,
        receiver.address,
        atoms,
      );
      final duplicate = await wallets[1].signPayment(
        entry,
        request.bind(nextQuote),
      );
      await expectLater(
        duplicate.receipt(submit: true),
        throwsA(
          isA<StateError>().having(
            (e) => e.message.toString(),
            'reason',
            contains('already paid'),
          ),
        ),
      );
      final proof = await incomingNotice(
        entry,
        receiver.address,
        0,
        waitMs: 0,
        requestId: request.id,
        requestAtoms: atoms,
      );
      expect(request.matches(proof), isTrue);
      expect(proof['status'], 'finalized');
      expect((await entry.balance(receiver.address))['confirmed'], atoms);
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
