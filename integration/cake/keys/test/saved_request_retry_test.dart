import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/send_panel.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  testWidgets(
    'Retry a saved request, or accept an intervening third-party payment',
    (tester) async {
      final dir = Directory.systemTemp.createTempSync('qr-outbox-');
      addTearDown(() => dir.delete(recursive: true));
      late VaultSession payer, other, recipient;
      late S05Peer entry;
      late SignedTransfer first, second;
      late ReceiveRequest gift;
      Future<void> finalize(SignedTransfer transfer) async {
        await transfer.receipt(submit: true);
        for (int i = 0; i < 100; i++) {
          if ((await transfer.receipt())['status'] == 'finalized') return;
          await Future<void>.delayed(const Duration(milliseconds: 80));
        }
        fail('Payment did not finalize');
      }

      await tester.runAsync(() async {
        Future<VaultSession> wallet(String name) async {
          final w = await VaultSession.create(
            VaultFile(File('${dir.path}/$name')),
            'Disposable trial passphrase',
          );
          addTearDown(w.close);
          return w;
        }

        payer = await wallet('payer');
        other = await wallet('other');
        recipient = await wallet('recipient');
        final server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          coin,
          publicHex(payer.address),
          publicHex(recipient.address),
          '--paired',
          publicHex(other.address),
        ]);
        final lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        server.stderr.listen(stderr.add);
        addTearDown(() async {
          await server.stdin.close();
          await lines.cancel();
          await server.exitCode;
        });
        expect(await lines.moveNext(), isTrue);
        entry = S05Peer.fromJson(jsonDecode(lines.current) as Json);
        server.stdin.writeln('quorum');
        expect(await lines.moveNext(), isTrue);
        final funds = await entry.balance(recipient.address);
        final request = ReceiveRequest.issue(
          recipient.address,
          entry,
          1000,
          funds,
        );
        gift = ReceiveRequest.issue(recipient.address, entry, 1000, funds);
        final quote = await entry.quote(payer.address, recipient.address, 1000);
        first = await payer.signPayment(entry, request.bind(quote));
        second = await payer.signPayment(entry, gift.bind(quote));
        await payer.saveTransfer(null, first);
        await finalize(
          await other.signPayment(
            entry,
            await entry.quote(other.address, recipient.address, 20),
          ),
        );
      });
      Future<void> waitFor(String label) async {
        final deadline = DateTime.now().add(const Duration(seconds: 35));
        while (find.text(label).evaluate().isEmpty) {
          if (DateTime.now().isAfter(deadline))
            fail(
              'Missing $label: ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data)}',
            );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
      }

      Future<void> press(String label) async {
        final button = find.text(label);
        await tester.ensureVisible(button);
        await tester.runAsync(() => tester.tap(button));
        await tester.pump();
      }

      Future<void> reopen() async {
        await tester.runAsync(
          () => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: S05SendPanel(payer, key: UniqueKey()),
                ),
              ),
            ),
          ),
        );
        await waitFor('Get a fresh quote for saved request');
        await press('Get a fresh quote for saved request');
        await waitFor('Approve retry');
      }

      await reopen();
      await press('Approve retry');
      await waitFor('Végleges nyugta');
      late int balance;
      await tester.runAsync(() async {
        final (raw, replacement) = await payer.readTransfer();
        expect(replacement!.order.intent['height'], 2);
        expect(
          replacement.order.intent['receiver_request'],
          first.order.intent['receiver_request'],
        );
        expect(replacement.order.intent['nonce'], first.order.intent['nonce']);
        balance = (await entry.balance(payer.address))['confirmed'];
        expect(balance, 5000000 - replacement.order.total);
        await payer.saveTransfer(raw, second);
      });
      await reopen();
      await tester.runAsync(() async {
        await finalize(
          await other.signPayment(
            entry,
            gift.bind(
              await entry.quote(other.address, recipient.address, 1000),
            ),
          ),
        );
      });
      await press('Approve retry');
      await waitFor('This request has already been reserved.');
      expect(find.text('Approve retry'), findsNothing);
      expect(find.text('Payment credited'), findsNothing);
      expect(find.text('Végleges nyugta'), findsNothing);
      await tester.runAsync(() async {
        final (_, saved) = await payer.readTransfer();
        expect(saved!.signature, second.signature);
        expect((await entry.balance(payer.address))['confirmed'], balance);
        expect((await entry.balance(recipient.address))['confirmed'], 2020);
      });
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
