// Copied only to the pinned Cake checkout, never to the production lib tree.
import 'package:cake_wallet/core/auth_service.dart';
import 'package:cake_wallet/generated/i18n.dart';
import 'package:cake_wallet/new-ui/pages/settings_page.dart';
import 'package:cake_wallet/ucsn_lab/lab_page.dart';
import 'package:cake_wallet/view_model/dashboard/dashboard_view_model.dart';
import 'package:cw_core/balance.dart';
import 'package:cw_core/transaction_history.dart';
import 'package:cw_core/transaction_info.dart';
import 'package:cw_core/wallet_base.dart';
import 'package:cw_core/wallet_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Dashboard extends Mock implements DashboardViewModel {}

class _Wallet extends Mock
    implements
        WalletBase<
          Balance,
          TransactionHistoryBase<TransactionInfo>,
          TransactionInfo
        > {}

class _Auth extends Mock implements AuthService {}

// Supply only the two display fields used by Cake's settings landing page.
Widget settingsFixture({AuthService? auth}) {
  final dashboard = _Dashboard();
  final wallet = _Wallet();
  when(() => dashboard.wallet).thenReturn(wallet);
  when(() => wallet.name).thenReturn('WS02 Fixture');
  when(() => wallet.type).thenReturn(WalletType.monero);
  return Material(
    child: NewSettingsPage(
      dashboardViewModel: dashboard,
      authService: auth ?? _Auth(),
    ),
  );
}

Future<void> exerciseSettings(
  WidgetTester tester, {
  required bool enabled,
}) async {
  // Avoid waiting for unrelated recurring animations in the running app.
  Future<void> frames() async {
    await tester.pump();
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  await frames();
  final settings = find.byType(SettingsMainPage);
  expect(settings, findsOneWidget);
  expect(find.text('WS02 Fixture'), findsOneWidget);
  expect(find.text(S.current.privacy), findsOneWidget);
  final tile = find.descendant(
    of: settings,
    matching: find.byType(UcsnLabTile),
  );
  if (!enabled) {
    expect(find.byType(UcsnLabTile, skipOffstage: false), findsNothing);
    expect(find.text('UCSN • Helyi próba', skipOffstage: false), findsNothing);
    expect(find.byType(UcsnLabPage, skipOffstage: false), findsNothing);
    debugPrint('WS02 PASS: real Cake settings visible, UCSN absent by default');
    return;
  }
  expect(tile, findsOneWidget);
  await tester.tap(tile);
  await frames();
  final page = find.byType(UcsnLabPage);
  expect(page, findsOneWidget);
  expect(find.text('Próbautalás • A → B'), findsOneWidget);
  final list = find.descendant(of: page, matching: find.byType(ListView));
  final scroll = find
      .descendant(of: list, matching: find.byType(Scrollable))
      .first;
  Future<void> tap(String label, {bool up = false}) async {
    final item = find.descendant(of: page, matching: find.text(label));
    await tester.scrollUntilVisible(item, up ? -140 : 140, scrollable: scroll);
    await frames();
    await tester.tap(item);
    await frames();
  }

  expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
  await tap('Előnézet');
  expect(find.text('0,00000500 UCSN'), findsOneWidget);
  expect(find.text('0,00100500 UCSN'), findsOneWidget);
  await tap('Próbafoglalás jóváhagyása');
  expect(find.text('0,89899500 UCSN'), findsOneWidget);
  expect(find.text('0,00100500 UCSN'), findsOneWidget);
  await tap('B tárca', up: true);
  expect(find.text('0,00100000 UCSN'), findsOneWidget);
  expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
  await tap('Jóváírás szimulálása');
  expect(find.text('Jóváírva • szimulált'), findsOneWidget);
  expect(find.text('Jóváírás szimulálása'), findsNothing);
  await tester.drag(list, const Offset(0, 1000));
  await frames();
  expect(find.text('0,90100000 UCSN'), findsNWidgets(2));
  debugPrint('WS02 PASS: A 0.89899500, fee 0.00000500, B 0.90100000');
  await tester.tap(
    find.descendant(of: page, matching: find.byType(BackButton)),
  );
  await frames();
  expect(page, findsNothing);
  expect(tile, findsOneWidget);
  await tester.tap(tile);
  await frames();
  expect(page, findsOneWidget);
  expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
  expect(find.text('Még nincs próbautalás.'), findsOneWidget);
  await tester.tap(
    find.descendant(of: page, matching: find.byType(BackButton)),
  );
  await frames();
  expect(tile, findsOneWidget);
  debugPrint('WS02 PASS: back to settings and reopen with a fresh session');
}
