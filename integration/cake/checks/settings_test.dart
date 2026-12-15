import 'package:cake_wallet/generated/i18n.dart';
import 'package:cake_wallet/locales/locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_flow.dart';

void main() {
  const expected = bool.fromEnvironment('WS02_EXPECT_VISIBLE');
  testWidgets('Real Cake settings, expected lab visibility = $expected', (
    tester,
  ) async {
    await S.delegate.load(const Locale('en'));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: localizationDelegates,
        supportedLocales: S.delegate.supportedLocales,
        home: settingsFixture(),
      ),
    );
    await exerciseSettings(tester, enabled: expected);
  });
}
