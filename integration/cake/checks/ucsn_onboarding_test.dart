// Only run in a disposable Linux profile. No funded wallets or imported seeds.
import 'dart:io';
import 'dart:math';

import 'package:cake_wallet/di.dart';
import 'package:cake_wallet/main.dart' as app;
import 'package:cake_wallet/new-ui/pages/settings_page.dart';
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

Future<void> createEmptyWallet(WidgetTester tester) async {
  final intro = CreatePinWelcomePageRobot(tester);
  await intro.isDisplayed();
  debugPrint('WS02-E2E welcome');
  await intro.tapSetAPinButton();
  final welcome = WelcomePageRobot(tester);
  await welcome.navigateToCreateNewWalletPage();
  final types = NewWalletTypePageRobot(tester);
  await types.isDisplayed();
  debugPrint('WS02-E2E wallet-selection');
  await types.findParticularWalletTypeInScrollableList(WalletType.solana);
  await types.selectWalletType(WalletType.solana);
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
  await reminder.onConfirmButtonPressed();
  final backup = WalletSeedPageRobot(tester);
  await backup.isDisplayed();
  debugPrint('WS02-E2E backup-page');
  backup.confirmWalletDetailsDisplayCorrectly();
  backup.confirmWalletSeedReminderDisplays();
  await backup.onVerifySeedButtonPressed();
  final verification = SeedVerificationPageRobot(tester);
  await verification.isDisplayed();
  verification.hasTitle();
  debugPrint('WS02-E2E verification-page');
  await verification.verifyWalletSeeds();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  integrationTest('WS02: fresh Linux wallet to dashboard, UCSN and back', (
    tester,
  ) async {
    final path = Platform.environment['CAKE_WALLET_DIR']!;
    final root = Directory(path);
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
      expect(find.byType(app.App), findsOneWidget);
      final store = getIt.get<AppStore>();
      expect(store.wallet == null, isTrue);
      await createEmptyWallet(tester);
      final dashboard = NewDashboardRobot(tester);
      final home = HomePageRobot(tester);
      await dashboard.isDisplayed();
      await home.isDisplayed();
      final wallet = store.wallet!;
      expect(wallet.type, WalletType.solana);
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
    } finally {
      FlutterError.onError = original;
    }
  });
}
