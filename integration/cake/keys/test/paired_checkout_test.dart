import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../tool/paired_checkout.dart' as paired;

void main() {
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  test(
    'Local and distant payers settle at one shop through different nodes',
    () async {
      final dir = await Directory.systemTemp.createTemp('paired-report-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/receipt.json');
      await paired.main([coin, file.path, '1']);
      final report = jsonDecode(await file.readAsString());
      expect(report['unique_final_ids'], 2);
      expect(report['sender_balances'], [4989945, 4979895]);
      expect(report['receiver_states'], hasLength(3));
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
