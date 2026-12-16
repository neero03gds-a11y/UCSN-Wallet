// Only run in a disposable Linux profile. No funded wallets or imported seeds.
import 'dart:io';
import 'dart:math';

import 'package:cake_wallet/di.dart';
import 'package:cake_wallet/main.dart' as app;
import 'package:cake_wallet/new-ui/pages/settings_page.dart';
import 'package:cake_wallet/new-ui/widgets/seed/seed_checkbox_row.dart';
import 'package:cake_wallet/src/screens/seed/seed_verification/seed_verification_page.dart';
import 'package:cake_wallet/store/app_store.dart';
import 'package:cake_wallet/ucsn_lab/lab_page.dart';
import 'package:cw_core/root_dir.dart';
import 'package:cw_core/wallet_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'core/app_launcher.dart';
import 'robots/create_pin_welcome_page_robot.dart';
import 'robots/home_page_robot.dart';
import 'robots/new_dashboard_robot.dart';
import 'robots/new_settings_page_robot.dart';
import 'robots/new_wallet_page_robot.dart';
import 'robots/new_wallet_type_page_robot.dart';
import 'robots/pre_seed_page_robot.dart';
import 'robots/restore_from_seed_or_key_robot.dart';
import 'robots/seed_verification_page_robot.dart';
import 'robots/wallet_seed_page_robot.dart';
import 'robots/welcome_page_robot.dart';
import 'transfer_flow.dart';

Future<void> createEmptyWallet(WidgetTester tester, WalletType type) async {
  final intro = CreatePinWelcomePageRobot(tester);
  await intro.isDisplayed();
  debugPrint('WS02-E2E welcome');
  await intro.tapSetAPinButton();
  final welcome = WelcomePageRobot(tester);
  await welcome.navigateToCreateNewWalletPage();
  final types = NewWalletTypePageRobot(tester);
  await types.isDisplayed();
  debugPrint('WS02-E2E wallet-selection');
  // Launch UCSN before Cake creates any native coin wallet or displays a seed.
  await advanceFrames(tester);
  final trial = find.byType(UcsnLabTile);
  expect(trial.hitTestable(), findsOneWidget);
  expect(tester.widget<UcsnLabTile>(trial).fromPicker, isTrue);
  await checkPayment(tester, trial, find.byType(UcsnLabPage));
  await types.isDisplayed();
  expect(getIt.get<AppStore>().wallet == null, isTrue);
  debugPrint('WS02-E2E direct-ucsn');
  await types.findParticularWalletTypeInScrollableList(type);
  await types.selectWalletType(type);
  await advanceFrames(tester);
  if (welcome.hasNewSingleSeedButton()) await welcome.tapNewSingleSeed();

  final form = NewWalletPageRobot(tester);
  await form.isDisplayed();
  debugPrint('WS02-E2E wallet-form');
  await form.generateWalletName();
  // Linux takes a direct wallet password, unlike mobile onboarding.
  final rng = Random.secure();
  final password = List.generate(
    24,
    (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  final fields = RestoreFromSeedOrKeysPageRobot(tester);
  await fields.enterPasswordForWalletRestore(password);
  await fields.enterPasswordRepeatForWalletRestore(password);
  await form.onNextButtonPressed();

  final reminder = PreSeedPageRobot(tester);
  await reminder.isDisplayed();
  debugPrint('WS02-E2E reminder');
  // The Linux window can clip the last row. Check every tap before
  // proceeding. The footer is mounted only after all three acknowledgments.
  for (final name in ['only_way', 'write_down', 'never_share']) {
    final row = find.byKey(ValueKey('pre_seed_page_${name}_checkbox_key'));
    await reminder.pumpUntilFound(row);
    debugPrint('WS02 found-checkbox');
    if (row.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(row), alignment: 0.5);
    }
    debugPrint('WS02 visible-checkbox');
    await advanceFrames(tester);
    expect(row.hitTestable(), findsOneWidget);
    await tester.tap(row);
    debugPrint('WS02 tapped-checkbox');
    await advanceFrames(tester);
    expect(tester.widget<SeedCheckboxRow>(row).isChecked, isTrue);
    debugPrint('WS02-E2E checked-$name');
  }
  final reveal = find.byKey(const ValueKey('pre_seed_page_button_key'));
  await reminder.pumpUntilFound(reveal.hitTestable());
  await tester.tap(reveal);
  debugPrint('WS02-E2E show-backup');
  final backup = WalletSeedPageRobot(tester);
  await backup.isDisplayed();
  debugPrint('WS02-E2E backup-page');
  backup.confirmWalletDetailsDisplayCorrectly();
  backup.confirmWalletSeedReminderDisplays();
  await backup.onVerifySeedButtonPressed();
  final verification = SeedVerificationPageRobot(tester);
  await verification.isDisplayed();
  verification.hasTitle();
  final challenge = tester
      .widget<SeedVerificationPage>(find.byType(SeedVerificationPage))
      .walletSeedViewModel;
  expect(challenge.verificationWordCount, 2);
  expect(challenge.verificationIndices.toSet(), hasLength(2));
  expect(challenge.isVerificationComplete, isFalse);
  debugPrint('WS02-E2E verification-page');
  await verification.verifyWalletSeeds();
  expect(challenge.isVerificationComplete, isTrue);
  expect(challenge.currentStepIndex, 1);
  debugPrint('WS02-E2E verification-complete');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  integrationTest('WS02: fresh Linux wallet to dashboard, UCSN and back', (
    tester,
  ) async {
    final path = Platform.environment['CAKE_WALLET_DIR']!;
    final root = Directory(path);
    expect(const bool.fromEnvironment('CI_BUILD'), isTrue);
    expect(const bool.fromEnvironment('UCSN_LAB'), isTrue);
    expect(
      Platform.isLinux && root.isAbsolute && root.listSync().isEmpty,
      isTrue,
    );
    setRootDirFromEnv();
    expect((await getAppDir()).absolute.path, root.absolute.path);
    final original = FlutterError.onError;
    try {
      await AppLauncher(tester)
          .launchApp(testKey: 'ucsn_first_start')
          .timeout(const Duration(seconds: 90));
      final handler = FlutterError.onError!;
      FlutterError.onError = (details) {
        debugPrint('WS02 flutter-error');
        debugPrintStack(stackTrace: details.stack, maxFrames: 12);
        handler(details);
      };
      expect(find.byType(app.App), findsOneWidget);
      final store = getIt.get<AppStore>();
      expect(store.wallet == null, isTrue);
      final type = switch (Platform.environment['WS02_COIN']) {
        'nano' => WalletType.nano,
        'solana' => WalletType.solana,
        _ => throw StateError('Unexpected trial wallet type'),
      };
      await createEmptyWallet(tester, type);
      await advanceFrames(tester);
      final dashboard = NewDashboardRobot(tester);
      final home = HomePageRobot(tester);
      await dashboard.isDisplayed();
      await home.isDisplayed();
      final wallet = store.wallet!;
      expect(wallet.type, type);
      expect(wallet.name.isNotEmpty, isTrue);
      expect(wallet.balance[wallet.currency]!.total.amount, BigInt.zero);
      debugPrint('WS02-E2E empty-dashboard');

      await home.openSettingsSheet();
      final settings = NewSettingsPageRobot(tester);
      await settings.isDisplayed();
      await advanceFrames(tester);
      final page = find.byType(SettingsMainPage);
      expect(
        find.descendant(of: page, matching: find.text(wallet.name)),
        findsOneWidget,
      );
      final tile = find.descendant(
        of: page,
        matching: find.byType(UcsnLabTile),
      );
      expect(tile.hitTestable(), findsOneWidget);
      debugPrint('WS02-E2E settings-from-home');
      await checkPayment(tester, tile, find.byType(UcsnLabPage));
      debugPrint('WS02-E2E payment-reopened');
      await tester.tap(
        find.descendant(of: page, matching: find.byIcon(Icons.close)).first,
      );
      await settings.pumpUntilGone(page);
      await advanceFrames(tester);
      await home.isDisplayed();
      expect(
        find
            .byKey(const ValueKey('home_page_settings_button_key'))
            .hitTestable(),
        findsOneWidget,
      );
      expect(identical(store.wallet, wallet), isTrue);
      expect(wallet.balance[wallet.currency]!.total.amount, BigInt.zero);
      debugPrint('WS02-E2E unchanged-wallet');
    } catch (error, stack) {
      // Flutter can wrap an integration error before rendering the test stack.
      // Log only a failure category and our own source line, never UI text.
      final frame = RegExp(
        r'ucsn_onboarding_test\.dart:\d+:\d+',
      ).firstMatch(stack.toString());
      if (frame != null) debugPrint(frame.group(0)!);
      debugPrint('WS02-ERROR ${error.runtimeType}');
      rethrow;
    } finally {
      FlutterError.onError = original;
    }
  });
}
