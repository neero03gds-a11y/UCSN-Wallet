import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/account_panel.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  testWidgets(
    'Verify both economic statements at three consecutive finalized checkpoints',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dir = Directory.systemTemp.createTempSync('ws07-');
      late VaultSession payer, recipient;
      late Json profile;
      await tester.runAsync(() async {
        payer = await VaultSession.create(
          VaultFile(File('${dir.path}/a')),
          'Disposable payer passphrase',
        );
        recipient = await VaultSession.create(
          VaultFile(File('${dir.path}/b')),
          'Disposable recipient passphrase',
        );
        final server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          coin,
          publicHex(payer.address),
          publicHex(recipient.address),
          '--shared',
        ]);
        server.stderr.listen(stderr.add);
        final lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        Future<dynamic> next() async {
          expect(await lines.moveNext(), true);
          return jsonDecode(lines.current);
        }

        addTearDown(() async {
          await server.stdin.close();
          await lines.cancel();
          await server.exitCode;
          payer.close();
          recipient.close();
          dir.deleteSync(recursive: true);
        });
        profile = await next() as Json;
        final peer = S05Peer.fromJson(profile);
        final initial = await peer.balance(payer.address);
        expect(
          await verifiedEconomy(
            peer,
            payer.address,
            checkpoint: initial['checkpoint'],
            height: 0,
          ),
          isNull,
        );
        server.stdin.writeln('quorum');
        expect(await next(), 'joined');
        for (var h = 1; h <= 3; h++) {
          final shared = h == 2;
          final order = await peer.quote(
            payer.address,
            recipient.address,
            1000,
            shared: shared,
            requestedBps: h == 3 ? 25 : null,
          );
          final sig = shared
              ? await recipient.approveSharedRequest(peer, order)
              : null;
          final signed = await payer.signPayment(
            peer,
            order,
            recipientSignature: sig,
          );
          await signed.receipt(submit: true);
          server.stdin.writeln('economy $h');
          final reference = await next() as List;
          final receipt = await signed.receipt();
          expect(receipt['status'], 'finalized');
          final root = receipt['checkpoint'] as String;
          final owner = publicHex(payer.address);
          final a = (await verifiedEconomy(
            peer,
            payer.address,
            checkpoint: root,
            height: h,
          ))!;
          final b = (await verifiedEconomy(
            peer,
            recipient.address,
            checkpoint: root,
            height: h,
          ))!;
          expect([a, b], reference);
          expect(a['reference_outgoing_atoms'], 1000 * h);
          expect(b['reference_incoming_atoms'], 1000 * h - (h >= 2 ? 3 : 0));
          expect(a['remaining_exclusion_seconds'], [h == 3 ? 28800 : 0, 1]);
          if (h == 3) {
            expect(a['eligible'], false);
            final q = await peer.call('wallet-economy', {'owner': owner});
            Future<Json?> verify(Json changed) => verifyEconomyReply(
              peer.network,
              owner,
              changed,
              checkpoint: root,
              height: h,
            );
            await expectLater(
              verify({
                ...q,
                'view': {...a, 'eligible': true},
              }),
              throwsFormatException,
            );
            await expectLater(
              verify({...q, 'checkpoint': '00' * 32}),
              throwsStateError,
            );
            await expectLater(
              verifyEconomyReply(
                peer.network,
                publicHex(recipient.address),
                q,
                checkpoint: root,
                height: h,
              ),
              throwsFormatException,
            );
            final packet =
                jsonDecode(ascii.decode(base64.decode(q['certificate'])))
                    as Json;
            // Keep the original body bytes, including large integer mining targets.
            final raw = ascii.decode(base64.decode(q['certificate']));
            final oldTail = ascii
                .decode(
                  canonical(Map<String, dynamic>.from(packet)..remove('body')),
                )
                .substring(1);
            final prefix = raw.substring(0, raw.length - oldTail.length);
            for (final phase in ['hold', 'debit', 'credit']) {
              final altered =
                  jsonDecode(jsonEncode(packet['settlement'])) as Json;
              altered[phase] = {};
              final tail = Map<String, dynamic>.from(packet)..remove('body');
              tail['settlement'] = altered;
              final cert = base64.encode(
                ascii.encode(
                  prefix + ascii.decode(canonical(tail)).substring(1),
                ),
              );
              await expectLater(
                verify({...q, 'certificate': cert}),
                throwsFormatException,
              );
            }
            final tail = Map<String, dynamic>.from(packet)..remove('body');
            tail['votes'] = [packet['votes'][0], packet['votes'][0]];
            final cert = base64.encode(
              ascii.encode(prefix + ascii.decode(canonical(tail)).substring(1)),
            );
            await expectLater(
              verify({...q, 'certificate': cert}),
              throwsFormatException,
            );
          }
        }
      });
      Future<void> waitFor(String label) async {
        final deadline = DateTime.now().add(const Duration(seconds: 15));
        while (find.text(label).evaluate().isEmpty) {
          if (DateTime.now().isAfter(deadline))
            fail(
              'Missing $label: ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data)}',
            );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 35)),
          );
          await tester.pump();
        }
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: AccountPanel(payer.address)),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), jsonEncode(profile));
      await tester.runAsync(() => tester.tap(find.text('Refresh')));
      await waitFor('My economic activity');
      await tester.tap(find.text('My economic activity'));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => tester.tap(find.text('Verify economic statement')),
      );
      await waitFor('Verified block height: 3');
      expect(
        find.text('Outgoing reference turnover: 0.00003000 UCSN'),
        findsOneWidget,
      );
      expect(find.text('Remaining exclusion: 8 hours'), findsOneWidget);
      expect(
        find.text('Currently ineligible for redistribution'),
        findsOneWidget,
      );
      for (final prefix in [
        'Earned entitlements:',
        'Paid:',
        'Pending entitlements:',
      ]) {
        expect(find.textContaining(prefix), findsOneWidget);
      }
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
