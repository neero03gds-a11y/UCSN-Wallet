import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/send_panel.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  testWidgets(
    'Cake discount preview, signature, submission and final receipt',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dir = Directory.systemTemp.createTempSync('ws05-cake-');
      addTearDown(() => dir.deleteSync(recursive: true));
      late VaultSession vault;
      late String payer, payee, code;
      late Process server;
      late StreamIterator<String> lines;
      late Json profile;
      await tester.runAsync(() async {
        vault = await VaultSession.create(
          VaultFile(File('${dir.path}/vault')),
          'Disposable WS05 test passphrase',
        );
        payer = vault.address;
        await vault.addWallet();
        payee = vault.address;
        server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          coin,
          publicHex(payer),
          publicHex(payee),
          '--ws05',
        ]);
        server.stderr.listen(stderr.add);
        lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        expect(await lines.moveNext(), isTrue);
        profile = jsonDecode(lines.current) as Json;
        final shop = S05Peer.fromJson(profile);
        final request = ReceiveRequest.issue(
          payee,
          shop,
          1000000,
          await shop.balance(payee),
        );
        code = await vault.signReceiveRequest(request);
        await vault.select(0);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: S05SendPanel(vault, scanQr: (_) async => code),
              ),
            ),
          ),
        );
      });
      addTearDown(() async {
        await server.stdin.close();
        await lines.cancel();
        await server.exitCode;
        vault.close();
      });
      Future<void> waitFor(Finder finder) async {
        final deadline = DateTime.now().add(const Duration(seconds: 45));
        while (finder.evaluate().isEmpty) {
          if (DateTime.now().isAfter(deadline)) {
            fail(
              'Missing $finder. Current text: ${tester.widgetList<Text>(find.byType(Text)).map((w) => w.data).join(" | ")}',
            );
          }
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 35)),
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

      final inputs = find.byType(TextField);
      await waitFor(inputs);
      await tester.enterText(
        inputs.at(0),
        jsonEncode({
          ...profile,
          'port': 1,
          'payment_peers': [profile],
        }),
      );
      await tester.enterText(inputs.at(3), '0,25');
      await press('Scan payment QR');
      await waitFor(find.textContaining('temporarily excludes you'));
      final preview = tester
          .widget<SelectableText>(find.byType(SelectableText))
          .data!;
      expect(preview, contains('Community commission (0.25%): 2500 atoms'));
      expect(preview, contains('Operating fee: 5 atoms'));
      expect(preview, contains('Total debit: 1002505 atoms'));
      await press('Jóváhagyás, aláírás és küldés');
      await waitFor(find.text('Függőben – véglegesítésre vár'));
      await tester.runAsync(() async {
        final transfer = (await vault.readTransfer()).$2!;
        expect(transfer.order.basisPoints, 25);
        expect(transfer.peer.port, profile['port']);
        expect((await vault.readRoutes()).$2!['payment_peers'], isNotEmpty);
        expect((await transfer.receipt())['status'], 'pending');
        server.stdin.writeln('quorum');
        expect(await lines.moveNext(), isTrue);
        expect(jsonDecode(lines.current), 'joined');
      });
      await waitFor(find.text('Végleges nyugta'));
      await tester.runAsync(() async {
        final transfer = (await vault.readTransfer()).$2!;
        final receipt = await transfer.receipt();
        expect(receipt['status'], 'finalized');
        expect(receipt['amount'], 1000000);
        expect(receipt['commission'], 2500);
        expect(receipt['operations'], 5);
        expect(receipt['debit'], 1002505);
        expect(await transfer.receipt(submit: true), receipt);
        await expectLater(
          vault.signPayment(transfer.peer, transfer.order),
          throwsStateError,
        );
        expect((await transfer.peer.balance(payer))['confirmed'], 3997495);
        expect((await transfer.peer.balance(payee))['confirmed'], 1100000);
        server.stdin.writeln('verify-discount');
        expect(await lines.moveNext(), isTrue);
        final verified = jsonDecode(lines.current);
        expect(verified['height'], 1);
        expect(verified['checkpoint'], receipt['checkpoint']);
        expect(verified['receipt'], receipt);
        server.stdin.writeln('second-producer');
        expect(await lines.moveNext(), isTrue);
        final second = jsonDecode(lines.current) as Json;
        final destination = readReceivingAddress(
          receivingUri(payee, S05Peer.fromJson(second)),
        );
        final nextPeer = await selectPaymentPeer({
          ...profile,
          'payment_peers': [second],
        }, preferredMember: destination.member);
        expect(nextPeer.member, second['member']);
        expect(nextPeer.member, isNot(transfer.peer.member));
        final quote = await nextPeer.quote(payer, payee, 1000);
        final next = await vault.signPayment(nextPeer, quote);
        await next.receipt(submit: true);
        Json result = {};
        for (var i = 0; i < 100; i++) {
          result = await next.receipt();
          if (result['status'] == 'finalized') break;
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        expect(result['status'], 'finalized');
        expect(result['height'], 2);
        expect(result['payment'], isNot(receipt['payment']));
        expect((await nextPeer.balance(payee))['confirmed'], 1101000);
      });
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
