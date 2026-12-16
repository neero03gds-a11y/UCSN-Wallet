// Emit public lab fixtures to stdout for coin_check.py. No external input.
import 'dart:convert';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';

// The scenarios below use small integer atom counts. Keep string conversion
// here so even larger UI fixture balances never pass through floating point.
List<List<String>> snapshot(PaymentLab lab) => [
  for (final account in Account.values)
    [
      lab.spendable(account).toString(),
      lab.held(account).toString(),
      lab.settled(account).toString(),
    ],
];

Iterable<PaymentLab> cases() sync* {
  for (final network in LabNetwork.values) {
    for (final sender in Account.values) {
      for (final (amount, bps) in [
        ('0.001', 50),
        ('0.000001', 25),
        ('0.000001', 50),
      ]) {
        final lab = PaymentLab(network: network)..select(sender);
        lab.approve(lab.prepare(amount, bps));
        yield lab;
      }
    }
  }
}

void main() {
  for (final lab in cases()) {
    final network = lab.network;
    final id = lab.history.single.id;
    final held = snapshot(lab);
    lab.replay(id, Phase.credited);
    final proof = lab.history.single.proof;
    print(
      jsonEncode([
        network.variant,
        network.genesis,
        proof.packet,
        held,
        snapshot(lab),
      ]),
    );
  }
}
