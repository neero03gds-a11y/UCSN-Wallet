import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'ucsn_lab/ws03/key_page.dart';
import 'ucsn_lab/ws03/payment_route.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'UCSN Teszt',
    locale: const Locale('hu'),
    supportedLocales: const [Locale('hu'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(colorSchemeSeed: const Color(0xff136969)),
    home: UcsnKeyPage(
      addressQr: (value, label) => QrImageView(
        data: value,
        semanticsLabel: label,
        size: 290,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.all(24),
      ),
      scanQr: (context) => Navigator.of(
        context,
      ).push<String>(MaterialPageRoute(builder: (_) => const ScanPayment())),
    ),
  ),
);

class ScanPayment extends StatefulWidget {
  const ScanPayment({super.key});
  @override
  State<ScanPayment> createState() => _ScanState();
}

class _ScanState extends State<ScanPayment> {
  final camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    returnImage: false,
  );
  bool finished = false, invalid = false;
  void scanned(BarcodeCapture frame) {
    if (finished || !mounted || frame.barcodes.length != 1) return;
    final value = frame.barcodes.single.rawValue;
    if (value == null) return;
    try {
      if (value.length > 16384) throw const FormatException();
      readReceivingAddress(value);
    } catch (_) {
      if (!invalid) setState(() => invalid = true);
      return;
    }
    finished = true;
    Navigator.of(context).pop(value);
  }

  @override
  void dispose() {
    camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tesztfizetés beolvasása')),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: camera,
              onDetect: scanned,
              errorBuilder: (_, _) => const Center(
                child: Text(
                  'A kamera nem elérhető. Visszalépés után kézzel is megadhatod a címet.',
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              invalid
                  ? 'Nem érvényes UCSN fizetési QR. Próbáld újra.'
                  : 'Olvasd be a bolt fizetési kódját. Az utaláshoz külön jóváhagyás kell.',
            ),
          ),
        ],
      ),
    ),
  );
}
