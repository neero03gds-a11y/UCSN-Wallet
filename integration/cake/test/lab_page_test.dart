import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_cake_lab/ucsn_lab/lab_page.dart';

import 'transfer_flow.dart';

void main() {
  for (final size in const [Size(360, 740), Size(480, 800), Size(800, 600)]) {
    testWidgets('local transfer, back and reopen at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: UcsnLabTile())),
      );
      await checkPayment(
        tester,
        find.byType(UcsnLabTile),
        find.byType(UcsnLabPage),
      );
    });
  }

  testWidgets('reset clears the hold and restores the opening balance', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: UcsnLabPage()));
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    final approve = find.text('Próbafoglalás jóváhagyása');
    await tester.scrollUntilVisible(
      approve,
      140,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(approve);
    await tester.pumpAndSettle();
    expect(find.text('0,89899500 UCSN'), findsOneWidget);
    await tester.tap(find.byTooltip('Alaphelyzet'));
    await tester.pumpAndSettle();
    expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Még nincs próbautalás.'), findsOneWidget);
  });

  testWidgets('edits and wallet switches invalidate approval', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: UcsnLabPage()));
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0.001000001');
    await tester.pumpAndSettle();
    expect(find.text('Próbafoglalás jóváhagyása'), findsNothing);
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('8 tizedesjeggyel'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0,001');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Előnézet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    expect(find.text('Próbafoglalás jóváhagyása'), findsOneWidget);
    await tester.ensureVisible(find.text('B tárca'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B tárca'));
    await tester.pumpAndSettle();
    expect(find.text('Próbafoglalás jóváhagyása'), findsNothing);
    expect(find.text('Próbautalás • B → A'), findsOneWidget);
  });

  testWidgets('standalone UCSN entry and network change discard review', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: UcsnLabTile(fromPicker: true))),
    );
    await tester.tap(find.text('UCSN • Próbatárca'));
    await tester.pumpAndSettle();
    expect(find.text('Tesztazonosítók • 0 → 1'), findsOneWidget);
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    final approve = find.text('Próbafoglalás jóváhagyása');
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(approve, 140, scrollable: scroll);
    await tester.pumpAndSettle();
    expect(approve.hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Próbahálózat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DAG-2'));
    await tester.pumpAndSettle();
    expect(approve, findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(find.textContaining('DAG-2 •'), findsOneWidget);
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(approve, 140, scrollable: scroll);
    await tester.pumpAndSettle();
    await tester.tap(approve);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Teszt-HMAC • 9c572b3106a0…'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.hub_outlined));
    await tester.pumpAndSettle();
    expect(find.text('R2-P9 v1'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('UCSN • Próbatárca'), findsOneWidget);
  });
}
