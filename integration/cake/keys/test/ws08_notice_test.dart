import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/account_panel.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  testWidgets(
    'Recipient sees the hold through a link cut, then one credit',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 1700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dir = Directory.systemTemp.createTempSync('ws08-');
      late SignedTransfer signed;
      late VaultSession payer, receiver;
      late S05Peer peer;
      late Json profile;
      late String recipient;
      late Future<dynamic> Function(String) command;

      Future<void> waitText(String text) async {
        final deadline = DateTime.now().add(const Duration(seconds: 45));
        while (find.text(text).evaluate().isEmpty) {
          if (DateTime.now().isAfter(deadline)) {
            fail(
              'Missing $text; found ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data)}',
            );
          }
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      await tester.runAsync(() async {
        payer = await VaultSession.create(
          VaultFile(File('${dir.path}/payer')),
          'Disposable payer passphrase',
        );
        receiver = await VaultSession.create(
          VaultFile(File('${dir.path}/recipient')),
          'Disposable recipient passphrase',
        );
        recipient = receiver.address;
        final server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          coin,
          publicHex(payer.address),
          publicHex(recipient),
        ]);
        server.stderr.listen(stderr.add);
        final lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        Future<dynamic> next() async {
          if (!await lines.moveNext().timeout(const Duration(seconds: 45)))
            throw StateError('Test network exited');
          return jsonDecode(lines.current);
        }

        command = (cmd) {
          server.stdin.writeln(cmd);
          return next();
        };
        addTearDown(() async {
          await server.stdin.close();
          await lines.cancel();
          await server.exitCode;
          payer.close();
          receiver.close();
          dir.deleteSync(recursive: true);
        });
        peer = S05Peer.fromJson(await next() as Json);
        profile = await command('notice-links') as Json;
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AccountPanel(
                recipient,
                collapsible: true,
                signRequest: receiver.signReceiveRequest,
                buildQr: (uri, label) => Text(uri, key: const Key('shop-qr')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Balance and history'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), jsonEncode(profile));
      await tester.runAsync(() => tester.tap(find.text('Refresh')));
      await waitText('Confirmed balance: 0.00000000 UCSN');
      await tester.tap(find.text('Receive QR with my node'));
      await tester.pumpAndSettle();
      final price = find.widgetWithText(TextField, 'Price in UCSN (optional)');
      await tester.enterText(price, '0.000000001');
      await tester.pump();
      final qr = find.byKey(const Key('shop-qr'));
      expect(qr, findsNothing);
      await tester.enterText(price, '0,01');
      await tester.pump();
      await tester.runAsync(() => tester.tap(find.text('Create payment QR')));
      final deadline = DateTime.now().add(const Duration(seconds: 10));
      while (qr.evaluate().isEmpty && DateTime.now().isBefore(deadline)) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump();
      }
      final request = readReceivingAddress(tester.widget<Text>(qr).data!);
      expect(request.address, recipient);
      expect(request.atoms, 1000000);
      late String paymentId;
      await tester.runAsync(() async {
        signed = await payer.signPayment(
          peer,
          request.request!.bind(
            await peer.quote(payer.address, request.address, request.atoms!),
          ),
        );
        paymentId = (await signed.receipt(submit: true))['payment'] as String;
      });
      const held = 'Incoming transfer held · 0.01000000 UCSN · #1';
      const credited = 'Incoming transfer credited · 0.01000000 UCSN · #1';
      await waitText(held);
      expect(find.text('Payment ID: $paymentId'), findsOneWidget);
      await tester.runAsync(() async {
        expect(await command('cut'), 'cut');
      });
      await waitText(
        'Disconnected. Showing the last known state. Reconnecting…',
      );
      expect(find.text(held), findsOneWidget);
      expect(find.text('Pending incoming: 0.01000000 UCSN'), findsOneWidget);
      expect(find.text(credited), findsNothing);
      expect(find.text('Confirmed balance: 0.00000000 UCSN'), findsOneWidget);
      expect(
        find.text('No finalized transfers in this direction.'),
        findsOneWidget,
      );
      late Json outage, finalState;
      await tester.runAsync(() async {
        await command('isolated');
        await Future<void>.delayed(const Duration(seconds: 3));
        outage = await command('restore') as Json;
        expect(outage['elapsed_s'], greaterThanOrEqualTo(3));
      });
      await waitText(credited);
      await waitText('Confirmed balance: 0.01000000 UCSN');
      await waitText('Pending incoming: 0.00000000 UCSN');
      expect(find.text(held), findsNothing);
      await tester.runAsync(() async {
        final before = await signed.receipt();
        expect(before['status'], 'finalized');
        expect(await signed.receipt(submit: true), before);
        finalState = await command('notice-final') as Json;
        expect(finalState['receipt']['payment'], before['payment']);
        expect(finalState['receipt']['checkpoint'], before['checkpoint']);
        if (Platform.environment['UCSN_WS08_REPORT'] case final path?) {
          File(path).writeAsStringSync(
            const JsonEncoder.withIndent('  ').convert({
                  'outage': outage,
                  'final_state': finalState,
                  'replayed_receipt': before,
                  'held_visible_before_cut': true,
                  'held_visible_offline': true,
                  'offline_confirmed_atoms': 0,
                  'final_recipient_atoms': 1000000,
                }) +
                '\n',
          );
        }
      });
      await tester.runAsync(() => tester.tap(find.text('Refresh')));
      await waitText('0.01000000 UCSN · #1');
      expect(find.text('0.01000000 UCSN · #1'), findsOneWidget);
      expect(find.text(credited), findsOneWidget);
      await tester.tap(find.text('Balance and history'));
      await tester.pumpAndSettle();
      expect(find.text(credited), findsOneWidget);
      expect(find.text('Confirmed balance: 0.01000000 UCSN'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
