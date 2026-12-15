import 'dart:async';

import 'package:cake_wallet/core/auth_service.dart';
import 'package:cake_wallet/di.dart';
import 'package:cake_wallet/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'core/app_launcher.dart';
import 'settings_flow.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  integrationTest('WS02: compiled Cake app, settings, transfer and return', (
    tester,
  ) async {
    final original = FlutterError.onError;
    try {
      await AppLauncher(tester)
          .launchApp(testKey: 'ucsn_test_root')
          .timeout(const Duration(seconds: 90));
    } finally {
      FlutterError.onError = original;
    }
    expect(find.byType(app.App), findsOneWidget);
    expect(find.byType(app.TopLevelErrorWidget), findsNothing);
    final navigator = app.navigatorKey.currentState!;
    debugPrint('WS02 PASS: Cake main and root navigator started');
    // Enter the real settings screen with fixture wallet metadata. No
    // onboarding, wallet import, signing or interaction with payment nodes.
    final route = MaterialPageRoute<void>(
      builder: (_) => settingsFixture(auth: getIt.get<AuthService>()),
    );
    unawaited(navigator.push<void>(route));
    await exerciseSettings(tester, enabled: true);
    expect(route.isCurrent, isTrue);
    navigator.pop();
    await tester.pump();
    for (var i = 0; i < 10 && route.isActive; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(route.isActive, isFalse);
  });
}
