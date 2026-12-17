/// Run with UCSN_COIN_ROOT set to the matching Coin checkout.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/key_page.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/community.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/s05.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

void main() {
  testWidgets(
    'publish, read and withdraw a profile from the unlocked wallet',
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
          '--ws06',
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
        server.stdin.writeln('quorum');
        expect(await lines.moveNext(), isTrue);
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
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        });
      }

      await tester.runAsync(
        () => tester.pumpWidget(MaterialApp(home: UcsnKeyPage(store: store))),
      );
      await waitFor('Feloldás');
      await tester.enterText(find.byType(TextField).first, pass);
      await press('Feloldás');
      await waitFor('Profile and community ratings');
      await press('Profile and community ratings');
      await press('My profile');
      await waitFor('Save draft locally');
      Finder field(String label) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == label,
      );
      await tester.enterText(
        field('S05 connection profile (JSON)'),
        jsonEncode(profile),
      );
      await tester.enterText(field('Name or nickname'), 'Tesztnév');
      tester.testTextInput.hide();
      await tester.pump(const Duration(milliseconds: 300));
      await press('Save draft locally');
      await waitFor('Local draft saved.');
      final publicationNotice = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining(
          'public and permanently recorded on the UCSN blockchain',
        ),
      );
      expect(publicationNotice, findsNothing);
      await press('Preview publication');
      await waitFor('Review system message');
      expect(
        find.textContaining(
          RegExp(r'^Data fee to approve: [1-9][0-9]* atoms\.$'),
        ),
        findsOneWidget,
      );
      expect(publicationNotice, findsOneWidget);
      await press('Cancel');
      await press('Look up');
      await waitFor('No public profile');
      await press('Preview publication');
      await waitFor('Review system message');
      await press('Sign and send');
      await waitFor('Finalized by the network.');
      expect(find.text('Name or nickname: Tesztnév'), findsOneWidget);
      expect(find.text('Opinion'), findsNothing);
      for (final newActivity in [false, true]) {
        if (newActivity) await press('Entirely new activity');
        await press('Preview publication');
        await waitFor('Review system message');
        expect(publicationNotice, findsOneWidget);
        await press('Cancel');
      }
      await press('Withdraw public profile');
      await waitFor('Review system message');
      expect(publicationNotice, findsNothing);
      await press('Sign and send');
      await waitFor('Public profile withdrawn');
      await press('Leave community participation');
      await waitFor('Review system message');
      expect(find.text('Data fee to approve: 0 atoms.'), findsOneWidget);
      await press('Sign and send');
      await waitFor('You have left community participation.');
      await press('Rejoin community participation');
      await waitFor('Review system message');
      await press('Sign and send');
      await waitFor('Your community participation is active.');
      await press('Previous version');
      await waitFor('Historical profile');
      expect(find.text('Name or nickname: Tesztnév'), findsOneWidget);
      await press('Zárolás');
      await waitFor('Feloldás');
      await tester.runAsync(() async {
        final setup = await VaultSession.open(store, pass);
        final sender = setup.address;
        final peer = S05Peer.fromJson(profile);
        try {
          final payment = await setup.signPayment(
            peer,
            await peer.quote(sender, payee, 100000),
          );
          await payment.receipt(submit: true);
          for (
            var i = 0;
            i < 50 && (await payment.receipt())['status'] != 'finalized';
            i++
          ) {
            await Future<void>.delayed(const Duration(milliseconds: 200));
          }
          expect((await payment.receipt())['status'], 'finalized');
          await setup.select(1);
          final q = await communityInfo(peer, payee, payee);
          final card = {
            'role': 'charity',
            'name': 'Test Charity',
            'registry': 'https://example.org/charity',
            'has_tax_id': false,
            'has_registration_id': false,
          };
          final intent = communityIntent(peer, q, payee, 'publish', card);
          expect(
            (await sendCommunity(peer, setup, payee, intent))['status'],
            'finalized',
          );
          await setup.select(0);
        } finally {
          setup.close();
        }
      });
      await tester.enterText(find.byType(TextField).first, pass);
      await press('Feloldás');
      await waitFor('Utalás az S05 teszthálózaton');
      await press('Utalás az S05 teszthálózaton');
      await waitFor('Utalás ellenőrzése');
      await tester.enterText(
        field('S05 kapcsolati profil (JSON)'),
        jsonEncode(profile),
      );
      await tester.enterText(field('Címzett WS03 próbacíme'), payee);
      await tester.pump();
      expect(find.text('Name or nickname: Test Charity'), findsNothing);
      await press('Look up');
      await waitFor('Name or nickname: Test Charity');
      await press('Opinion');
      await press('Data matches');
      await waitFor('Review system message');
      await press('Sign and send');
      await waitFor('Matching-data majority');
      await press('Not trustworthy');
      await waitFor('Review system message');
      await press('Sign and send');
      await waitFor('0/1');
      if (find.text('Withdraw data vote').evaluate().isEmpty)
        await press('Opinion');
      await waitFor('Withdraw data vote');
      await press('Withdraw data vote');
      await waitFor('Review system message');
      await press('Sign and send');
      await waitFor('Unrated');
      expect(find.textContaining('0/1'), findsOneWidget);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.iOS,
    }),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
