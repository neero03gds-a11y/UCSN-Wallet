/// Run with UCSN_COIN_ROOT set to the matching Coin checkout.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/key_page.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/send_panel.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/s05.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

void main() {
  test('UCSN input preserves individual atoms and rejects inexact amounts', () {
    for (final (amount, atoms) in [
      ('0,00000001', 1),
      ('0.01', 1000000),
      ('1', 100000000),
      ('92233720368.54775807', 9223372036854775807),
    ]) {
      expect(TransferUnit.ucsn.parse(amount), atoms);
      for (final hu in [true, false]) {
        expect(
          TransferUnit.ucsn.parse(TransferUnit.ucsn.format(atoms, hu)),
          atoms,
        );
      }
    }
    for (final input in [
      '0',
      '-1',
      '1e2',
      '1.2,3',
      '0.000000001',
      '92233720368.54775808',
    ]) {
      expect(() => TransferUnit.ucsn.parse(input), throwsFormatException);
    }
    expect(() => TransferUnit.atoms.parse('1.5'), throwsFormatException);
    expect(() => TransferUnit.atoms.parse('0x10'), throwsFormatException);
  });
  testWidgets(
    'review, sign and read a network receipt from the unlocked WS03 screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dir = Directory.systemTemp.createTempSync('ws03-s05-screen-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = VaultFile(File('${dir.path}/test.vault'));
      const pass = 'Disposable screen test passphrase';
      late String payee;
      late Json profile;
      late Process server;
      late StreamIterator<String> lines;
      await tester.runAsync(() async {
        final vault = await VaultSession.create(store, pass);
        final sender = vault.address;
        await vault.addWallet();
        payee = vault.address;
        await vault.select(0);
        vault.close();
        server = await Process.start('python3', [
          '-B',
          'tool/s05_test_network.py',
          Platform.environment['UCSN_COIN_ROOT']!,
          publicHex(sender),
          publicHex(payee),
        ]);
        server.stderr.listen(stderr.add);
        lines = StreamIterator(
          server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
        );
        expect(
          await lines.moveNext().timeout(const Duration(seconds: 30)),
          isTrue,
        );
        profile = jsonDecode(lines.current) as Json;
      });
      addTearDown(() async {
        await lines.cancel();
        await server.stdin.close();
        await server.exitCode.timeout(const Duration(seconds: 10));
      });
      Future<void> waitFor(String label) async {
        final end = DateTime.now().add(const Duration(seconds: 35));
        while (find.textContaining(label).evaluate().isEmpty) {
          if (DateTime.now().isAfter(end)) fail('Timed out waiting for $label');
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 35)),
          );
          await tester.pump(const Duration(milliseconds: 80));
        }
      }

      Future<void> press(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.runAsync(() async {
          await tester.tap(target);
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      await tester.runAsync(
        () => tester.pumpWidget(MaterialApp(home: UcsnKeyPage(store: store))),
      );
      await waitFor('Feloldás');
      await tester.enterText(find.byType(TextField).first, pass);
      await press('Feloldás');
      await waitFor('Utalás az S05 teszthálózaton');
      await press('Balance and history');
      await tester.enterText(find.byType(TextField).first, jsonEncode(profile));
      await press('Refresh');
      await waitFor('Available: 0.05000000 UCSN');
      await waitFor('No finalized transfers in this direction.');
      await press('Balance and history');
      await press('Utalás az S05 teszthálózaton');
      await waitFor('Utalás ellenőrzése');
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), jsonEncode(profile));
      await tester.enterText(fields.at(1), payee);
      await tester.enterText(fields.at(2), '1000000');
      await press('UCSN');
      expect(
        tester.widget<TextField>(fields.at(2)).controller!.text,
        '0.01000000',
      );
      await press('atoms');
      expect(
        tester.widget<TextField>(fields.at(2)).controller!.text,
        '1000000',
      );
      await press('UCSN');
      await tester.enterText(fields.at(2), '0,01000000');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await press('Utalás ellenőrzése');
      await waitFor('Jóváhagyás, aláírás és küldés');
      final review = tester.widget<SelectableText>(
        find.byWidgetPredicate(
          (w) => w is SelectableText && (w.data ?? '').contains('Total debit'),
        ),
      );
      expect(review.data, contains(payee));
      expect(
        find.textContaining('Total to pay: 0.01005005 UCSN'),
        findsOneWidget,
      );
      expect(find.textContaining('Debited from sender:'), findsNothing);
      for (final item in [
        'Amount: 1000000 atoms',
        'Community commission (0.5%): 5000 atoms',
        'Operating fee: 5 atoms',
        'Total debit: 1005005 atoms',
      ]) {
        expect(review.data, contains(item));
      }
      await tester.runAsync(() async {
        final status = await S05Peer.fromJson(profile).call('status', {});
        expect(status['height'], 0);
        expect((status['balances'] as List).sublist(3), [5000000, 0]);
      });
      await press('Jóváhagyás, aláírás és küldés');
      await waitFor('Függőben');
      await tester.runAsync(() async {
        server.stdin.writeln('quorum');
        expect(
          await lines.moveNext().timeout(const Duration(seconds: 30)),
          isTrue,
        );
        server.stdin.writeln('verify');
        expect(
          await lines.moveNext().timeout(const Duration(seconds: 30)),
          isTrue,
        );
        final state = jsonDecode(lines.current) as Json;
        expect((state['balances'] as List).sublist(3), [3994995, 1000000]);
      });
      // The automatic lookup is bounded. An explicit read also works after a slow peer restart.
      await tester.pump();
      if (find.text('Végleges nyugta').evaluate().isEmpty) {
        for (
          var i = 0;
          i < 70 && find.byType(LinearProgressIndicator).evaluate().isNotEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
          await tester.pump();
        }
        if (find.text('Végleges nyugta').evaluate().isEmpty)
          await press('Nyugta lekérése');
      }
      await waitFor('Végleges nyugta');
      expect(
        find.text(
          'Credited to recipient: 0.01000000 UCSN\n'
          'Community commission: 0.00005000 UCSN\n'
          'Operating fee: 0.00000005 UCSN\n'
          'Debited from sender: 0.01005005 UCSN',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          (jsonDecode(lines.current) as Json)['block'] as String,
        ),
        findsOneWidget,
      );
    },
    variant: TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
