import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';

void main() {
  // request_proof using Coin f03b5940, scenario.json, tx=2, source=0.
  final tags = {
    LabNetwork.r2v1:
        '751541ccb5ee8e5b6b06bfad2356f47cbb5c28de136167c5818f221cf2b15785',
    LabNetwork.r2v2:
        '0feec52ae831c92fb9c19a28813ce81d63ddf9fdce7b270ed1e0b132e5698645',
    LabNetwork.dag2:
        '9c572b3106a0b89875c72e20098d544a2d8af59147e77e9d29147f9b530c9b1a',
  };
  for (final network in LabNetwork.values) {
    test('approved request matches Coin on ${network.variant}', () {
      final lab = PaymentLab(network: network);
      final q = lab.prepare('0,001', 50);
      expect(lab.history, isEmpty);
      final id = lab.approve(q);
      final proof = lab.history.single.proof;
      expect(proof.network, network);
      expect(
        proof.packet,
        '{"request":{"amount":100000,"bps":50,"destination":1,"fee":500,"ops":0,"source":0,"tx":2},"signature":"${tags[network]}"}',
      );
      lab.replay(id, Phase.credited);
      expect(lab.history.single.proof, same(proof));
    });
  }
  test('zero-fee requests bind the exact rate, direction and transaction', () {
    final tags = <String>{};
    for (final account in Account.values) {
      for (final rate in [25, 50]) {
        final lab = PaymentLab()..select(account);
        for (var i = 0; i < 2; i++) {
          lab.approve(lab.prepare('0.000001', rate));
          final entry = lab.history.last;
          expect(entry.quote.fee, BigInt.zero);
          expect(tags.add(entry.proof.tag), isTrue);
        }
      }
    }
  });
  test('a different session cannot approve a quote or create a proof', () {
    final lab = PaymentLab(network: LabNetwork.dag2);
    final quote = lab.prepare('0.001', 50);
    final other = PaymentLab()..prepare('0.001', 50);
    expect(() => other.approve(quote), throwsStateError);
    expect(other.history, isEmpty);
    lab.cancel();
    expect(() => lab.approve(quote), throwsStateError);
    expect(lab.history, isEmpty);
  });
  test('a non-zero operating fee cannot silently become an ops=0 packet', () {
    final lab = PaymentLab();
    final quote = lab.prepare('0.001', 50, operatingFee: BigInt.one);
    expect(() => lab.approve(quote), throwsStateError);
    expect(lab.history, isEmpty);
    expect(lab.held(Account.a), BigInt.zero);
    expect(lab.approve(lab.prepare('0.001', 50)), 2);
  });
}
