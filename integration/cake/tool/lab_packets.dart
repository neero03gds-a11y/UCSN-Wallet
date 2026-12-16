// Emit public lab fixtures to stdout for coin_check.py. No external input.
import 'dart:convert';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';

void main() {
  for (final network in LabNetwork.values) {
    for (final sender in Account.values) {
      for (final (amount, bps) in [
        ('0.001', 50),
        ('0.000001', 25),
        ('0.000001', 50),
      ]) {
        final lab = PaymentLab(network: network)..select(sender);
        lab.approve(lab.prepare(amount, bps));
        final proof = lab.history.single.proof;
        print(
          jsonEncode([
            network.variant,
            network.genesis,
            jsonDecode(proof.packet),
          ]),
        );
      }
    }
  }
}
