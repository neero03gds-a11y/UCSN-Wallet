// Copied only to the pinned Cake checkout, never to the production lib tree.
import 'package:cake_wallet/core/auth_service.dart';
import 'package:cake_wallet/generated/i18n.dart';
import 'package:cake_wallet/new-ui/pages/settings_page.dart';
import 'package:cake_wallet/ucsn_lab/lab_page.dart';
import 'package:cake_wallet/ucsn_lab/ws03/key_page.dart';
import 'package:cake_wallet/view_model/dashboard/dashboard_view_model.dart';
import 'package:cw_core/balance.dart';
import 'package:cw_core/transaction_history.dart';
import 'package:cw_core/transaction_info.dart';
import 'package:cw_core/wallet_base.dart';
import 'package:cw_core/wallet_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'transfer_flow.dart';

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
  await advanceFrames(tester);
  final settings = find.byType(SettingsMainPage);
  expect(settings, findsOneWidget);
  expect(find.text('WS02 Fixture'), findsOneWidget);
  expect(find.text(S.current.privacy), findsOneWidget);
  final tile = find.descendant(
    of: settings,
    matching: find.byType(UcsnLabTile),
  );
  final keyTile = find.descendant(
    of: settings,
    matching: find.text('UCSN • Tartós próbatárcák'),
  );
  expect(keyTile, enabled ? findsOneWidget : findsNothing);
  if (!enabled) {
    expect(find.byType(UcsnLabTile, skipOffstage: false), findsNothing);
    expect(find.text('UCSN • Helyi próba', skipOffstage: false), findsNothing);
    expect(find.byType(UcsnLabPage, skipOffstage: false), findsNothing);
    debugPrint('WS02 PASS: real Cake settings visible, UCSN absent by default');
    return;
  }
  await checkPayment(tester, tile, find.byType(UcsnLabPage));
}
