import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/account_panel.dart';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/send_panel.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  for (final race in [true, false]) {
    testWidgets(
      race
          ? 'Two Cake approvals for one merchant QR'
          : 'Recipient sees the hold through a link cut, then one credit',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(2700, 2100));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final dir = Directory.systemTemp.createTempSync('ws08-');
        late SignedTransfer signed;
        late VaultSession payer, second, receiver;
        late List<Json> routes;
        late String code;
        late S05Peer peer;
        late Json profile;
        late String recipient;
        late Future<dynamic> Function(String) command;

        Future<void> waitFor(Finder finder, {bool gone = false}) async {
          final deadline = DateTime.now().add(const Duration(seconds: 45));
          while (finder.evaluate().isEmpty != gone) {
            if (DateTime.now().isAfter(deadline)) {
              fail('Timed out waiting for $finder (gone=$gone)');
            }
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)),
            );
            await tester.pump(const Duration(milliseconds: 50));
          }
        }

        Future<void> waitText(String text) => waitFor(find.text(text));

        await tester.runAsync(() async {
          payer = await VaultSession.create(
            VaultFile(File('${dir.path}/payer')),
            'Disposable payer passphrase',
          );
          receiver = await VaultSession.create(
            VaultFile(File('${dir.path}/recipient')),
            'Disposable recipient passphrase',
          );
          second = await VaultSession.create(
            VaultFile(File('${dir.path}/second')),
            'Disposable second passphrase',
          );
          recipient = receiver.address;
          final server = await Process.start('python3', [
            '-B',
            'tool/s05_test_network.py',
            coin,
            publicHex(payer.address),
            publicHex(recipient),
            '--paired',
            publicHex(second.address),
          ]);
          server.stderr.listen(stderr.add);
          final lines = StreamIterator(
            server.stdout
                .transform(utf8.decoder)
                .transform(const LineSplitter()),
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
            second.close();
            receiver.close();
            dir.deleteSync(recursive: true);
          });
          peer = S05Peer.fromJson(await next() as Json);
          if (race) {
            final links = await command('paired-links') as Json;
            profile = links['shop'] as Json;
            routes = [profile, links['remote'] as Json];
          } else {
            profile = await command('notice-links') as Json;
            routes = [peer.profile, peer.profile];
          }
        });
        final buyers = [payer, second];
        Finder within(int i, Finder child) => find.descendant(
          of: find.byKey(ValueKey('buyer-$i')),
          matching: child,
        );
        const approve = 'Jóváhagyás, aláírás és küldés';
        const reserved = 'This request has already been reserved.';
        const success = 'Végleges nyugta';
        Future<void> tap(int i, String label) async {
          final button = within(i, find.text(label));
          await tester.ensureVisible(button);
          await tester.runAsync(() => tester.tap(button));
          await tester.pump();
        }

        void noSuccess(int i) {
          expect(within(i, find.text(success)), findsNothing);
          expect(within(i, find.text('Payment credited')), findsNothing);
          expect(
            within(i, find.textContaining('Credited to recipient:')),
            findsNothing,
          );
        }

        await tester.runAsync(
          () => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < buyers.length; i++)
                      Expanded(
                        child: SingleChildScrollView(
                          child: S05SendPanel(
                            buyers[i],
                            key: ValueKey('buyer-$i'),
                            scanQr: (_) async => code,
                          ),
                        ),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: AccountPanel(
                          recipient,
                          collapsible: true,
                          signRequest: receiver.signReceiveRequest,
                          buildQr: (uri, label) =>
                              Text(uri, key: const Key('shop-qr')),
                        ),
                      ),
                    ),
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
          find.descendant(
            of: find.byType(AccountPanel),
            matching: find.byType(TextField),
          ),
          jsonEncode(profile),
        );
        await tester.runAsync(() => tester.tap(find.text('Refresh')));
        await waitText('Confirmed balance: 0.00000000 UCSN');
        await tester.tap(find.text('Receive QR with my node'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        final price = find.widgetWithText(
          TextField,
          'Price in UCSN (optional)',
        );
        await tester.enterText(price, '0.000000001');
        await tester.pump();
        final qr = find.byKey(const Key('shop-qr'));
        expect(qr, findsNothing);
        await tester.enterText(price, '0,01');
        await tester.pump();
        await tester.runAsync(() => tester.tap(find.text('Create payment QR')));
        await waitFor(qr);
        code = tester.widget<Text>(qr).data!;
        final request = readReceivingAddress(code);
        expect(request.address, recipient);
        expect(request.atoms, 1000000);
        final requestId = request.request!.id;
        expect(request.request!.durable, isTrue);
        for (int i = 0; i < buyers.length; i++) {
          await tester.enterText(
            within(i, find.byType(TextField)).first,
            jsonEncode(routes[i]),
          );
          await tap(i, 'Scan payment QR');
          await waitFor(within(i, find.text(approve)));
          noSuccess(i);
        }
        // Pass QR text between widgets. Signing and persistence run in the panels.
        await tap(0, approve);
        if (race) await tap(1, approve);
        Future<void> refreshIfNeeded(int i) async {
          final until = DateTime.now().add(const Duration(seconds: 45));
          while (within(i, find.text(success)).evaluate().isEmpty &&
              within(i, find.text(reserved)).evaluate().isEmpty) {
            if (DateTime.now().isAfter(until))
              fail('Payment did not resolve for buyer $i');
            if (!race &&
                within(
                  i,
                  find.byType(LinearProgressIndicator),
                ).evaluate().isEmpty &&
                within(i, find.text('Nyugta lekérése')).evaluate().isNotEmpty) {
              await tap(i, 'Nyugta lekérése');
            }
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 80)),
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        if (race) {
          await refreshIfNeeded(0);
          await refreshIfNeeded(1);
          await waitText('Payment finalized for this request');
          await waitText('Confirmed balance: 0.01000000 UCSN');
          expect(find.text(success), findsOneWidget);
          expect(find.text(reserved), findsOneWidget);
          final winner = within(0, find.text(success)).evaluate().isEmpty
              ? 1
              : 0;
          final loser = 1 - winner;
          noSuccess(loser);
          expect(within(loser, find.text(reserved)), findsOneWidget);
          await tester.runAsync(() async {
            final transfer = (await buyers[winner].readTransfer()).$2!;
            final other = (await buyers[loser].readTransfer()).$2;
            final receipt = await transfer.checkedReceipt();
            final id = receipt['payment'] as String;
            await expectLater(
              incomingNotice(
                peer,
                recipient,
                0,
                waitMs: 0,
                requestId: requestId,
                requestAtoms: 1000000,
                expectedCheckpoint: '0' * 64,
              ),
              throwsFormatException,
            );
            expect(transfer.order.intent['receiver_request'], requestId);
            expect(receipt['status'], 'finalized');
            expect(find.text('Payment ID: $id'), findsOneWidget);
            expect(
              within(winner, find.textContaining('Megbízás: $id')),
              findsOneWidget,
            );
            if (other != null) {
              expect(other.order.intent['receiver_request'], requestId);
              expect(await other.order.paymentId, isNot(id));
              expect(
                (await other.receipt(via: peer))['status'],
                'not-included',
              );
            }
            final balances = <int>[];
            for (int i = 0; i < buyers.length; i++) {
              final balance = await peer.balance(buyers[i].address);
              expect(balance['reserved'], 0);
              expect(
                balance['confirmed'],
                5000000 - (i == winner ? transfer.order.total : 0),
              );
              balances.add(balance['confirmed'] as int);
            }
            final page = await peer.history(recipient, outgoing: false);
            final row = (page['receipts'] as List).single as Json;
            expect(page['more'], false);
            expect(row['payment'], id);
            expect(row['checkpoint'], receipt['checkpoint']);
            expect(row['sender'], publicHex(buyers[winner].address));
            if (Platform.environment['UCSN_RACE_REPORT'] case final path?) {
              File(path).writeAsStringSync(
                jsonEncode({
                  'request': requestId,
                  'approvals': 2,
                  'winner_index': winner,
                  'payer_payment': id,
                  'shop_payment': row['payment'],
                  'checkpoint': row['checkpoint'],
                  'other_payment': await other?.order.paymentId,
                  'winner_ui': tester
                      .widget<Text>(within(winner, find.text(success)))
                      .data,
                  'other_ui': tester
                      .widget<Text>(within(loser, find.text(reserved)))
                      .data,
                  'other_status': other == null ? 'not-signed' : 'not-included',
                  'winner_status': receipt['status'],
                  'success_count': find.text(success).evaluate().length,
                  'payer_balances': balances,
                  'shop_confirmed': (await peer.balance(
                    recipient,
                  ))['confirmed'],
                  'credits': (page['receipts'] as List).length,
                }),
              );
            }
          });
          await tester.pumpWidget(const SizedBox());
          return;
        }
        late String paymentId, heldPayment;
        const held = 'Incoming transfer held · 0.01000000 UCSN · #1';
        const credited = 'Incoming transfer credited · 0.01000000 UCSN · #1';
        await waitText(held);
        expect(find.text('Verified hold for this request'), findsOneWidget);
        await tester.runAsync(() async {
          signed = (await payer.readTransfer()).$2!;
          expect(signed.order.intent['receiver_request'], requestId);
          paymentId = await signed.order.paymentId;
        });
        noSuccess(0);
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
        await tap(1, approve);
        await waitText(reserved);
        noSuccess(0);
        noSuccess(1);
        expect(within(1, find.text(approve)), findsNothing);
        await tester.runAsync(() async {
          expect((await second.readTransfer()).$2, isNull);
        });
        late Json outage, finalState;
        await tester.runAsync(() async {
          await command('isolated');
          final heldProof = await incomingNotice(
            peer,
            recipient,
            0,
            waitMs: 0,
            requestId: requestId,
            requestAtoms: 1000000,
          );
          expect(heldProof['status'], 'held');
          heldPayment = heldProof['payment'] as String;
          expect(heldPayment, paymentId);
          expect((await signed.checkedReceipt())['status'], 'pending');
          await Future<void>.delayed(const Duration(seconds: 3));
          outage = await command('restore') as Json;
          expect(outage['elapsed_s'], greaterThanOrEqualTo(3));
        });
        expect(find.text(held), findsOneWidget);
        expect(find.text('Confirmed balance: 0.00000000 UCSN'), findsOneWidget);
        noSuccess(0);
        await waitText(credited);
        await refreshIfNeeded(0);
        expect(within(0, find.text(success)), findsOneWidget);
        expect(
          within(0, find.textContaining('Megbízás: $paymentId')),
          findsOneWidget,
        );
        expect(find.text('Payment ID: $paymentId'), findsOneWidget);
        expect(find.text('Payment finalized for this request'), findsOneWidget);
        await tap(1, 'Scan payment QR');
        await waitFor(
          within(1, find.byType(LinearProgressIndicator)),
          gone: true,
        );
        expect(within(1, find.text(reserved)), findsOneWidget);
        expect(within(1, find.text(approve)), findsNothing);
        noSuccess(1);
        await waitText('Confirmed balance: 0.01000000 UCSN');
        await waitText('Pending incoming: 0.00000000 UCSN');
        expect(find.text(held), findsNothing);
        await tester.runAsync(() async {
          final before = await signed.checkedReceipt();
          expect(before['status'], 'finalized');
          final replay = await signed.checkedReceipt(submit: true);
          expect(replay, before);
          finalState = await command('notice-final') as Json;
          expect(finalState['receipt'], {
            ...before,
            'sender': publicHex(payer.address),
          });
          expect(finalState['observations'], hasLength(4));
          if (Platform.environment['UCSN_WS08_REPORT'] case final path?) {
            File(path).writeAsStringSync(
              const JsonEncoder.withIndent('  ').convert({
                    'outage': outage,
                    'final_state': finalState,
                    'request': requestId,
                    'payer_payment': paymentId,
                    'held_payment': heldPayment,
                    'offline_pending_atoms': 1000000,
                    'replayed_receipt': replay,
                    'identical_receipt': true,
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
}
