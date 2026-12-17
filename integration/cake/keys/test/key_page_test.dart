import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/key_page.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  testWidgets(
    'share selected address, lock, unlock and sign from the key screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1550));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final deviceKeys = <String, String>{};
      var authorize = false;
      var reads = 0;
      final copied = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData')
          copied.add(call.arguments['text'] as String);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final dir = Directory.systemTemp.createTempSync('ws03-ui-');
      addTearDown(() => dir.deleteSync(recursive: true));
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: UcsnKeyPage(
              store: VaultFile(File('${dir.path}/vault')),
              deviceUnlock: CakeDeviceUnlock(
                authenticate: (_) async => authorize,
                read: (id) async {
                  reads++;
                  return deviceKeys[id];
                },
                write: (id, value) async {
                  deviceKeys[id] = value;
                },
                remove: (id) async {
                  deviceKeys.remove(id);
                },
              ),
              addressQr: (address, label) =>
                  SizedBox(key: ValueKey('encoded-$address')),
            ),
          ),
        );
      });
      Future<void> ready(String label) async {
        final deadline = DateTime.now().add(const Duration(minutes: 2));
        while (find.text(label).evaluate().isEmpty ||
            find.byType(LinearProgressIndicator).evaluate().isNotEmpty) {
          if (DateTime.now().isAfter(deadline))
            fail('Expected screen control: $label');
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump();
        }
      }

      const pass = 'UI test passphrase 01';
      const create = 'Első próbatárca létrehozása';
      await ready(create);
      await tester.enterText(find.byType(TextField).first, pass);
      await tester.enterText(find.byType(TextField).last, pass);
      Future<void> press(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.runAsync(() async {
          await tester.tap(find.text(label));
        });
        await tester.pump();
      }

      await press(create);
      await ready('Zárolás');
      final addr = tester
          .widget<SelectableText>(find.byType(SelectableText))
          .data!;
      const qr = 'Wallet address QR code';
      Future<void> checkShare(String address) async {
        await tester.tap(find.byTooltip('Copy address'));
        await tester.pumpAndSettle();
        await ready('Wallet address copied.');
        expect(copied.last, address);
        await press(qr);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('encoded-$address')), findsOneWidget);
      }

      await checkShare(addr);
      await press('Másik próbatárca létrehozása');
      await ready('Zárolás');
      final second = tester
          .widget<SelectableText>(find.byType(SelectableText))
          .data!;
      expect(second, isNot(addr));
      expect(find.byKey(ValueKey('encoded-$addr')), findsNothing);
      await checkShare(second);
      await press('Zárolás');
      await ready('Feloldás');
      expect(find.text(second), findsNothing);
      expect(find.byKey(ValueKey('encoded-$second')), findsNothing);
      expect(find.byTooltip('Copy address'), findsNothing);
      await tester.enterText(find.byType(TextField), pass);
      await press('Feloldás');
      await ready('Zárolás');
      expect(find.text(second), findsOneWidget);
      expect(find.byKey(ValueKey('encoded-$second')), findsNothing);
      expect(copied, [addr, second]);
      await press('Próbaaláírás ellenőrzése');
      await ready('A kiválasztott tárca próbaaláírása érvényes.');
      await press('Device unlock');
      await tester.pumpAndSettle();
      await press('Enable on this device');
      expect(deviceKeys, isEmpty);
      authorize = true;
      await press('Enable on this device');
      await ready('Device unlock enabled.');
      expect(deviceKeys.length, 1);
      expect(deviceKeys.values.single, isNot(pass));
      await press('Zárolás');
      await ready('Feloldás');
      authorize = false;
      final initialReads = reads;
      await press('Unlock with Cake PIN or biometrics');
      expect(reads, initialReads);
      expect(find.text(second), findsNothing);
      authorize = true;
      await press('Unlock with Cake PIN or biometrics');
      await ready('Zárolás');
      expect(find.text(second), findsOneWidget);
      await press('Device unlock');
      await tester.pumpAndSettle();
      await press('Disable device unlock');
      await ready('Device unlock disabled.');
      expect(deviceKeys, isEmpty);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
    timeout: const Timeout(Duration(minutes: 4)),
  );
}
