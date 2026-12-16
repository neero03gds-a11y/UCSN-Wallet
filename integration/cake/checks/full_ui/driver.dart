import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) throw StateError('Missing Cake UI result');
    final file = File(Platform.environment['WS03_RESULT']!);
    await file.writeAsString(jsonEncode(data), flush: true);
  },
);
