import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_cake_lab/ucsn_lab/lab_page.dart';

void main() {
  testWidgets('open from settings, preview, switch, settle once and reset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: UcsnLabTile())),
    );
    Future<void> tap(String label) async {
      final item = find.text(label);
      if (find.byType(ListView).evaluate().isNotEmpty) {
        final list = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          item,
          label == 'B tárca' ? -140 : 140,
          scrollable: list,
        );
      }
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tap('UCSN • Helyi próba');
    await tap('Előnézet');
    expect(find.text('0,00000500 UCSN'), findsOneWidget);
    expect(find.text('0,00100500 UCSN'), findsOneWidget);
    await tap('Próbafoglalás jóváhagyása');
    expect(find.text('0,89899500 UCSN'), findsOneWidget);
    await tap('B tárca');
    expect(find.text('0,00100000 UCSN'), findsOneWidget);
    expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
    await tap('Jóváírás szimulálása');
    expect(find.text('Jóváírva • szimulált'), findsOneWidget);
    expect(find.text('Jóváírás szimulálása'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('0,90100000 UCSN'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Alaphelyzet'));
    await tester.pumpAndSettle();
    expect(find.text('Még nincs próbautalás.'), findsOneWidget);
    expect(find.text('0,90000000 UCSN'), findsNWidgets(2));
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
    await tester.tap(find.text('Előnézet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B tárca'));
    await tester.pumpAndSettle();
    expect(find.text('Próbafoglalás jóváhagyása'), findsNothing);
    expect(find.text('Próbautalás • B → A'), findsOneWidget);
  });
}
