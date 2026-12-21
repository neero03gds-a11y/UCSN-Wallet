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
    'One signed shop code pays once and reopens its receipt via another node',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dir = Directory.systemTemp.createTempSync('ws05-shared-');
      late VaultSession payer, payee;
      late Process server;
      late StreamIterator<String> lines;
      late Json profile, readerEntry;
      await tester.runAsync(() async {
        payer = await VaultSession.create(
          VaultFile(File('${dir.path}/payer')),
          'Disposable payer password',
        );
        payee = await VaultSession.create(
          VaultFile(File('${dir.path}/payee')),
          'Disposable payee password',
        );
        server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          coin,
          publicHex(payer.address),
          publicHex(payee.address),
          '--shared',
          '--discover',
        ]);
        server.stderr.listen(stderr.add);
        lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        expect(await lines.moveNext(), isTrue);
        profile = jsonDecode(lines.current) as Json;
        server.stdin.writeln('reader-entry');
        expect(await lines.moveNext(), isTrue);
        readerEntry = jsonDecode(lines.current) as Json;
        expect(readerEntry['member'], isNot(profile['member']));
      });
      addTearDown(() async {
        await server.stdin.close();
        await lines.cancel();
        await server.exitCode;
        payer.close();
        payee.close();
        dir.deleteSync(recursive: true);
      });
      Future<void> waitFor(Finder f) async {
        final deadline = DateTime.now().add(const Duration(seconds: 35));
        while (f.evaluate().isEmpty) {
          if (DateTime.now().isAfter(deadline))
            fail(
              'Missing $f: ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data).join(" | ")}',
            );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 35)),
          );
          await tester.pump();
        }
      }

      Future<void> press(String label) async {
        final button = find.text(label).last;
        await tester.ensureVisible(button);
        await tester.runAsync(() => tester.tap(button));
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 2),
        );
      }

      Future<void> launch(VaultSession vault, String mode) async {
        await tester.runAsync(
          () => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: S05SendPanel(vault, key: ValueKey(vault.address)),
                ),
              ),
            ),
          ),
        );
        await waitFor(find.byType(TextField));
        await tester.enterText(
          find.byType(TextField).first,
          jsonEncode(vault == payer ? readerEntry : profile),
        );
        await press('Transfer');
        await press(mode);
      }

      await launch(payee, 'Create single-payment shop code');
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), payer.address);
      await tester.enterText(fields.at(2), 'SHOP-001');
      await tester.enterText(fields.at(3), '1000');
      // Network I/O continues in real time while the widget test clock is paused.
      Future<void> action(String name) async {
        final button = find.text(name);
        await tester.ensureVisible(button);
        await tester.runAsync(() => tester.tap(button));
        await tester.pump();
      }

      await action('Utalás ellenőrzése');
      await waitFor(find.text('Sign request'));
      await action('Sign request');
      await waitFor(find.text('Copy signed request'));
      final export = tester
          .widgetList<SelectableText>(find.byType(SelectableText))
          .map((w) => w.data!)
          .singleWhere((s) => s.startsWith('{'));
      await launch(payer, 'Open shop code');
      await tester.enterText(fields.at(1), export);
      await action('Utalás ellenőrzése');
      await waitFor(find.text('Jóváhagyás, aláírás és küldés'));
      await tester.runAsync(() async {
        final peer = S05Peer.fromJson(profile);
        final raw = jsonDecode(export) as Json;
        final request = await ShopRequest.verify(raw);
        expect(request.member, profile['member']);
        expect(request.reference, 'SHOP-001');
        expect(request.order.recipient, payee.address);
        expect(request.order.amount, 1000);
        for (final change in [
          {'node': readerEntry['member']},
          {'reference': 'SHOP-002'},
          {
            'intent': {...request.order.intent, 'amount': 1001},
          },
        ]) {
          await expectLater(
            ShopRequest.verify({...raw, ...change}),
            throwsFormatException,
          );
        }
        expect((await peer.balance(payer.address))['reserved'], 0);
      });
      await action('Jóváhagyás, aláírás és küldés');
      await waitFor(find.text('Függőben – véglegesítésre vár'));
      await tester.runAsync(() async {
        server.stdin.writeln('quorum');
        expect(await lines.moveNext(), isTrue);
        expect(jsonDecode(lines.current), 'joined');
      });
      await waitFor(find.text('Végleges nyugta'));
      await tester.runAsync(() async {
        final restored = (await payer.readTransfer()).$2!;
        final receipt = await restored.receipt();
        expect(receipt['status'], 'finalized');
        expect(receipt['amount'], 1000);
        final request = await ShopRequest.verify(jsonDecode(export) as Json);
        expect(receipt['payment'], await request.paymentId);
        expect(await restored.receipt(submit: true), receipt);
        final reader = S05Peer.fromJson(readerEntry);
        Json other = {};
        for (var i = 0; i < 50; i++) {
          other = await restored.receipt(via: reader);
          if (other['status'] == 'finalized') break;
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        expect(other, receipt);
        await expectLater(
          restored.receipt(via: reader, submit: true),
          throwsFormatException,
        );
        await expectLater(
          restored.order.checkFresh(restored.peer),
          throwsStateError,
        );
        for (final outgoing in [false, true]) {
          final history = await restored.peer.history(
            outgoing ? payer.address : payee.address,
            outgoing: outgoing,
          );
          final row = (history['receipts'] as List).single as Json;
          expect(
            row,
            containsPair(
              outgoing ? 'recipient' : 'sender',
              publicHex(outgoing ? payee.address : payer.address),
            ),
          );
          expect(row, containsPair('payment', receipt['payment']));
          expect(row['amount'], 1000);
        }
      });
      // Clear the payer's last transfer. The code must work without the local receipt.
      await action('Új utalás');
      await waitFor(find.text('Transfer'));
      await press('Transfer');
      await press('Open shop code');
      await tester.enterText(fields.at(1), export);
      await action('Utalás ellenőrzése');
      await waitFor(find.text('Payment credited'));
      expect(find.text('Jóváhagyás, aláírás és küldés'), findsNothing);
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
