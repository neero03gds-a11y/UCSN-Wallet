import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/account_panel.dart';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/send_panel.dart';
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
              'Missing $text; found ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data).join(' | ')}',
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
      late String code;
      final payerPanel = S05SendPanel(payer, scanQr: (_) async => code);
      final receiverPanel = AccountPanel(
        recipient,
        collapsible: true,
        signRequest: receiver.signReceiveRequest,
        buildQr: (uri, label) => Text(uri, key: const Key('shop-qr')),
      );
      await tester.runAsync(
        () => tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  for (final panel in [receiverPanel, payerPanel])
                    Expanded(child: SingleChildScrollView(child: panel)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Balance and history'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.enterText(
        find
            .descendant(
              of: find.byWidget(receiverPanel),
              matching: find.byType(TextField),
            )
            .first,
        jsonEncode(profile),
      );
      await tester.runAsync(() => tester.tap(find.text('Refresh')));
      await waitText('Confirmed balance: 0.00000000 UCSN');
      await tester.tap(find.text('Receive QR with my node'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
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
      code = tester.widget<Text>(qr).data!;
      await waitText('Scan payment QR');
      await tester.enterText(
        find
            .descendant(
              of: find.byWidget(payerPanel),
              matching: find.byType(TextField),
            )
            .first,
        jsonEncode({
          ...peer.profile,
          'receiving_nodes': [profile],
        }),
      );
      Future<void> press(String label) async {
        final button = find.text(label);
        await tester.ensureVisible(button);
        await tester.pump();
        expect(button.hitTestable(), findsOneWidget);
        await tester.runAsync(() => tester.tap(button));
        await tester.pump();
      }

      await tester.runAsync(() => command('metrics-start'));
      final scan = Stopwatch()..start();
      await press('Scan payment QR');
      const approve = 'Jóváhagyás, aláírás és küldés';
      await waitText(approve);
      scan.stop();
      await tester.runAsync(() async {
        expect((await peer.balance(payer.address))['reserved'], 0);
      });
      final approval = Stopwatch()..start();
      await press(approve);
      await waitText('Függőben – véglegesítésre vár');
      late String paymentId;
      await tester.runAsync(() async {
        signed = (await payer.readTransfer()).$2!;
        expect(signed.order.intent['receiver_request'], request.request!.id);
        paymentId = await signed.order.paymentId;
      });
      const held = 'Incoming transfer held · 0.01000000 UCSN · #1';
      const credited = 'Incoming transfer credited · 0.01000000 UCSN · #1';
      await waitText(held);
      final heldUs = approval.elapsedMicroseconds;
      expect(find.text('Payment ID: $paymentId'), findsOneWidget);
      final cut = Platform.environment['UCSN_ROUTE_TRACE'] != 'healthy';
      Json? outage;
      late Json finalState;
      if (cut) {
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

        await tester.runAsync(() async {
          await command('isolated');
          await Future<void>.delayed(const Duration(seconds: 3));
          outage = await command('restore') as Json;
          expect(outage!['elapsed_s'], greaterThanOrEqualTo(3));
        });
      } else {
        await tester.runAsync(() => command('healthy-join'));
      }
      await waitText(credited);
      final creditedUs = approval.elapsedMicroseconds;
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
                  'qr': code,
                  'qr_request': request.request!.id,
                  'approved_payment': paymentId,
                  'approved_via_payer_ui': true,
                  'outage': outage,
                  'final_state': finalState,
                  'replayed_receipt': before,
                  'trace': cut ? 'cut' : 'healthy',
                  'probe_enabled': const bool.fromEnvironment('UCSN_PING01'),
                  'scan_to_approval_ready_us': scan.elapsedMicroseconds,
                  'approval_to_held_ui_us': heldUs,
                  'approval_to_credited_ui_us': creditedUs,
                  'producer': signed.peer.member,
                  'metrics': await command('route-metrics'),
                  'held_visible_before_cut': cut,
                  'held_visible_offline': cut,
                  if (cut) 'offline_confirmed_atoms': 0,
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
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text(credited), findsOneWidget);
      expect(find.text('Confirmed balance: 0.01000000 UCSN'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
