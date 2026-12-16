import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The app can have unrelated recurring animations. Pump a bounded interval.
Future<void> advanceFrames(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// Identical assertions for the isolated UI, Cake's page, and the Linux runner.
Future<void> checkPayment(WidgetTester tester, Finder tile, Finder page) async {
  expect(tile, findsOneWidget);
  await tester.tap(tile);
  await advanceFrames(tester);
  expect(page, findsOneWidget);
  expect(find.text('Próbautalás • A → B'), findsOneWidget);
  final list = find.descendant(of: page, matching: find.byType(ListView));
  final scroll = find
      .descendant(of: list, matching: find.byType(Scrollable))
      .first;
  Future<void> tap(String label, {bool up = false}) async {
    final item = find.descendant(of: page, matching: find.text(label));
    await tester.scrollUntilVisible(item, up ? -140 : 140, scrollable: scroll);
    await advanceFrames(tester);
    await tester.tap(item);
    await advanceFrames(tester);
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
  expect(find.text('Teszt-HMAC • 751541ccb5ee…'), findsOneWidget);
  expect(find.text('Jóváírás szimulálása'), findsNothing);
  await tester.drag(list, const Offset(0, 1000));
  await advanceFrames(tester);
  expect(find.text('0,90100000 UCSN'), findsNWidgets(2));
  debugPrint('WS02 PASS: A 0.89899500, fee 0.00000500, B 0.90100000');
  await tester.tap(
    find.descendant(of: page, matching: find.byType(BackButton)),
  );
  await advanceFrames(tester);
  expect(page, findsNothing);
  expect(tile, findsOneWidget);
  await tester.tap(tile);
  await advanceFrames(tester);
  expect(page, findsOneWidget);
  expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
  // A short viewport may not have built the last ListView row yet.
  final empty = find.descendant(
    of: page,
    matching: find.text('Még nincs próbautalás.'),
  );
  await tester.scrollUntilVisible(empty, 140, scrollable: scroll);
  await advanceFrames(tester);
  expect(empty, findsOneWidget);
  await tester.tap(
    find.descendant(of: page, matching: find.byType(BackButton)),
  );
  await advanceFrames(tester);
  expect(tile, findsOneWidget);
  debugPrint('WS02 PASS: back and reopen with a fresh session');
}
