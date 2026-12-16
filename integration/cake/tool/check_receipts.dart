import 'dart:convert';
import 'dart:io';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';
import 'lab_packets.dart' show cases, snapshot;
import 'lab_receipts.dart';

void check(bool condition, String reason) {
  if (!condition) throw StateError(reason);
}

void main(List<String> args) {
  final chains = jsonDecode(File(args.single).readAsStringSync()) as List;
  final labs = cases().toList();
  check(labs.length == 18 && chains.length == labs.length, 'Incomplete cases');
  var rejected = 0;
  for (final (index, lab) in labs.indexed) {
    final chain = chains[index] as List;
    final held = jsonEncode(snapshot(lab));
    final otherDomain = chains[(index + 6) % labs.length];
    final otherRate = chains[index - index % 3 + (index % 3 == 1 ? 2 : 1)];
    List copy() => jsonDecode(jsonEncode(chain)) as List;
    final duplicate = copy();
    duplicate[2]['responses'][1] = duplicate[2]['responses'][0];
    final altered = copy();
    altered[1]['responses'][1]['sig'] = '0' * 64;
    final wrong = copy();
    wrong[2]['command']['amount'] += 1;
    for (final bad in [
      otherDomain,
      otherRate,
      chains[(index + 3) % labs.length],
      chain.take(2).toList(),
      chain.reversed.toList(),
      duplicate,
      altered,
      wrong,
    ]) {
      check(!applyLabReceipts(lab, bad), 'Accepted an invalid receipt chain');
      check(
        lab.history.single.phase == Phase.held &&
            jsonEncode(snapshot(lab)) == held,
        'Invalid receipt changed state',
      );
      rejected++;
    }
    check(
      applyLabReceipts(lab, chain),
      'Rejected Coin certificates for case $index',
    );
    final settled = jsonEncode(snapshot(lab));
    check(
      lab.history.single.phase == Phase.credited && held != settled,
      'Missing credit',
    );
    check(applyLabReceipts(lab, chain), 'Duplicate delivery not recognized');
    lab.replay(lab.history.single.id, Phase.held);
    check(
      jsonEncode(snapshot(lab)) == settled &&
          lab.history.single.phase == Phase.credited,
      'Replay changed settlement',
    );
  }
  print(
    'Wallet verified ${chains.length} Coin certificate chains and rejected $rejected invalid chains',
  );
}
