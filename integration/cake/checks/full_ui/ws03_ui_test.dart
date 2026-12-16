import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:bip39/bip39.dart' as bip39;
import 'package:cake_wallet/di.dart';
import 'package:cake_wallet/main.dart' as cake;
import 'package:cake_wallet/new-ui/pages/settings_page.dart';
import 'package:cake_wallet/store/app_store.dart';
import 'package:cake_wallet/ucsn_lab/ws03/key_page.dart';
import 'package:cw_core/wallet_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'core/app_launcher.dart';
import 'robots/create_pin_welcome_page_robot.dart';
import 'robots/new_wallet_type_page_robot.dart';
import 'robots/restore_from_seed_or_key_robot.dart';
import 'robots/restore_options_page_robot.dart';
import 'robots/setup_pin_code_robot.dart';
import 'robots/welcome_page_robot.dart';
import 'robots/home_page_robot.dart';

const pass = 'WS03 public Cake UI test passphrase';
const valid = 'A kiválasztott tárca próbaaláírása érvényes.';
const newVault = 'Első próbatárca létrehozása';
const export = 'Titkosított mentés megjelenítése';

final exchange = Platform.environment['WS03_EXCHANGE'];

void milestone(String value) {
  final dir = exchange;
  if (dir != null) {
    File('$dir/steps').writeAsStringSync('$value\n', mode: FileMode.append, flush: true);
  }
}

void require(bool ok, String reason) {
  if (!ok) throw StateError(reason);
}

Future<void> openDisposableHostWallet(WidgetTester tester) async {
  milestone('welcome');
  await CreatePinWelcomePageRobot(tester).tapSetAPinButton();
  final setup = SetupPinCodeRobot(tester);
  await setup.isDisplayed();
  const pin = [0, 8, 0, 1];
  await setup.enterPinCode(pin);
  await setup.enterPinCode(pin);
  await setup.tapSuccessButton();
  milestone('pin-created');
  await WelcomePageRobot(tester).navigateToRestoreWalletPage();
  await RestoreOptionsPageRobot(tester).navigateToRestoreFromSeedsOrKeysPage();
  final types = NewWalletTypePageRobot(tester);
  await types.isDisplayed();
  await types.findParticularWalletTypeInScrollableList(WalletType.solana);
  await types.selectWalletType(WalletType.solana);
  final restore = RestoreFromSeedOrKeysPageRobot(tester);
  await restore.isDisplayed();
  milestone('host-restore-form');
  await restore.selectWalletNameFromAvailableOptions();
  await restore.enterSeedPhraseForWalletRestore(bip39.generateMnemonic());
  await restore.onRestoreWalletButtonPressed();
  milestone('host-restore-submitted');
}

void main() {
  milestone('dart-entry');
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final dir = exchange;
  if (dir != null) {
    // Publish only after Flutter has accounted for test and teardown failures.
    unawaited(binding.allTestsPassed.future.then((ok) {
      final result = ok ? binding.reportData : null;
      final file = File('$dir/result.tmp');
      file.writeAsStringSync(jsonEncode(result ?? {'failed': true}), flush: true);
      file.renameSync('$dir/result.json');
    }));
  }
  integrationTest('WS03 complete Cake UI backup transfer', (tester) async {
    const phase = String.fromEnvironment('WS03_PHASE');
    final incoming = dir == null
        ? const String.fromEnvironment('WS03_INCOMING')
        : File('$dir/input.json').readAsStringSync();
    final ios = phase == 'ios';
    final creating = phase == 'create';
    require(
      (ios && Platform.isIOS) ||
          ((creating || phase == 'return') && Platform.isWindows),
      'Wrong runtime',
    );
    final input = creating
        ? null
        : jsonDecode(incoming) as Map<String, dynamic>;
    final original = FlutterError.onError;
    try {
      milestone('launch-cake');
      await AppLauncher(tester).launchApp(testKey: 'ws03_full_cake');
      require(tester.any(find.byType(cake.App)), 'Cake root missing');
      milestone('cake-root');
      await openDisposableHostWallet(tester);
      final home = HomePageRobot(tester);
      await home.isDisplayed();
      require(
        getIt.get<AppStore>().wallet?.type == WalletType.solana,
        'Missing host wallet',
      );
      milestone('dashboard');
      await home.openSettingsSheet();
      final settings = find.byType(SettingsMainPage);
      final tile = find.descendant(
        of: settings,
        matching: find.byType(UcsnKeyTile),
      );

      Future<void> waitFor(bool Function() check, String step) async {
        final end = DateTime.now().add(const Duration(seconds: 45));
        while (!check()) {
          if (DateTime.now().isAfter(end))
            throw StateError('Timeout during $step');
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> open() async {
        await waitFor(() => tester.any(tile), 'Cake settings');
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await waitFor(() => tester.any(find.byType(UcsnKeyPage)), 'WS03 page');
        await waitFor(
          () =>
              tester.any(find.byType(TextField)) &&
              !tester.any(find.byType(LinearProgressIndicator)),
          'vault load',
        );
      }

      Future<void> reveal(Finder item, {bool up = false}) async {
        final scroll = find
            .descendant(
              of: find.byType(UcsnKeyPage),
              matching: find.byType(Scrollable),
            )
            .first;
        if (!tester.any(item)) {
          await tester.scrollUntilVisible(
            item,
            up ? -180 : 180,
            scrollable: scroll,
            maxScrolls: 50,
          );
        }
        await tester.ensureVisible(item);
        await tester.pump(const Duration(milliseconds: 250));
      }

      Future<void> tap(String label, {bool up = false}) async {
        final control = find.text(label);
        await reveal(control, up: up);
        await tester.tap(control);
        await tester.pump(const Duration(milliseconds: 300));
        await waitFor(
          () => !tester.any(find.byType(LinearProgressIndicator)),
          'vault operation',
        );
      }

      Finder value(String prefix) => find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data?.startsWith(prefix) ?? false),
      );
      final selector = find.byType(DropdownButton<int>);
      int selected() => tester.widget<DropdownButton<int>>(selector).value!;

      Future<void> select(int index) async {
        await reveal(selector, up: true);
        if (selected() == index) return;
        await tester.tap(selector);
        await tester.pump(const Duration(milliseconds: 350));
        final item = find.text('Próbatárca ${index + 1}').hitTestable().last;
        await tester.tap(item);
        await tester.pump(const Duration(milliseconds: 350));
        await waitFor(
          () =>
              !tester.any(find.byType(LinearProgressIndicator)) &&
              selected() == index,
          'wallet selection',
        );
      }

      await open();
      milestone('fresh-vault');
      require(tester.any(find.text(newVault)), 'Expected a fresh UCSN profile');
      if (creating) {
        await tester.enterText(find.byType(TextField).first, pass);
        await tester.enterText(find.byType(TextField).last, pass);
        await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
        await tap(newVault);
        await tap('Másik próbatárca létrehozása');
      } else {
        await tap('Meglévő titkosított mentés visszaállítása');
        await tester.enterText(
          find.byType(TextField).first,
          input!['backup'] as String,
        );
        await tester.enterText(find.byType(TextField).last, pass);
        await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
        await tap('Visszaállítás');
      }
      await reveal(selector, up: true);
      require(
        selected() == (phase == 'return' ? 0 : 1),
        'Wrong incoming selection',
      );
      milestone('vault-open');
      final ids = <String>[];
      for (var i = 0; i < 2; i++) {
        await select(i);
        final id = value('ws03-local-');
        await reveal(id);
        ids.add(tester.widget<SelectableText>(id).data!);
        await tap('Próbaaláírás ellenőrzése');
        await reveal(find.text(valid));
        milestone('signature-${i + 1}');
      }
      require(
        ids.toSet().length == 2,
        'Expected two distinct signing identities',
      );
      if (input != null)
        require(
          jsonEncode(ids) == jsonEncode(input['addresses']),
          'Address changed in transit',
        );
      final active = creating ? 1 : 0;
      await select(active);
      // Leave via the real Cake navigator and reopen the same menu.
      await tester.tap(
        find.descendant(
          of: find.byType(UcsnKeyPage),
          matching: find.byType(BackButton),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await open();
      require(
        tester.any(find.text('Feloldás')),
        'Vault did not lock on leaving',
      );
      await tester.enterText(find.byType(TextField), pass);
      await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      await tap('Feloldás');
      await reveal(selector, up: true);
      require(selected() == active, 'Reopen lost selection');
      await reveal(value('ws03-local-'));
      require(
        tester.widget<SelectableText>(value('ws03-local-')).data == ids[active],
        'Reopen lost identity',
      );
      final result = <String, dynamic>{
        'platform': Platform.operatingSystem,
        'phase': phase,
        'addresses': ids,
        'selected': active,
      };
      if (phase != 'return') {
        await tap(export);
        final encrypted = value('UCSN-WS03-v1.');
        await reveal(encrypted);
        result['backup'] = tester.widget<SelectableText>(encrypted).data!;
        require(result['backup'] != input?['backup'], 'Missing fresh export');
      }
      milestone('verified-reopen-and-export');
      binding.reportData = result;
      debugPrint('WS03 CAKE PASS $phase');
    } catch (error, stack) {
      final frame = RegExp(r'ws03_ui_test\.dart:(\d+)').firstMatch(stack.toString());
      milestone('failure-${error.runtimeType}-${frame?.group(1) ?? 'unknown'}');
      rethrow;
    } finally {
      FlutterError.onError = original;
    }
  });
}
