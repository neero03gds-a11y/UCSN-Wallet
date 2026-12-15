import 'package:flutter_test/flutter_test.dart';
import 'package:ucsn_cake_lab/ucsn_lab/cake_balance.dart';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';

void main() {
  const a = Account.a;
  const b = Account.b;

  test('Cake Money round-trips eight places across signed int64', () {
    for (final (amount, expected) in [
      ('0,00000001', '1'),
      ('92233720368,54775807', '9223372036854775807'),
      ('92233720368,54775808', '9223372036854775808'),
      ('180000000000,00000000', '18000000000000000000'),
      ('184467440737,09551615', '18446744073709551615'),
    ]) {
      final atoms = parseUcsn(amount);
      expect(atoms, BigInt.parse(expected));
      expect(formatUcsn(atoms), '$amount UCSN');
      expect(CakeLabBalance(PaymentLab(opening: atoms), a).total.amount, atoms);
    }
    final large = Quote.fixture(a, parseUcsn('100000000000'), 50);
    expect(large.total, BigInt.parse('10050000000000000000'));
  });

  test('reject malformed, excess precision, zero and overflow', () {
    for (final text in [
      '',
      '1,',
      '1,2.3',
      '1e6',
      '1.000000001',
      '-5',
      '184467440737.09551616',
    ]) {
      expect(() => parseUcsn(text), throwsFormatException);
    }
    final lab = PaymentLab();
    expect(() => lab.prepare('0', 50), throwsArgumentError);
    expect(() => lab.prepare('0.1', 49), throwsArgumentError);
    expect(() => lab.prepare('0.1', 10001), throwsArgumentError);
    expect(
      () => lab.prepare('0.1', 50, operatingFee: -BigInt.one),
      throwsArgumentError,
    );
    expect(() => lab.prepare('180000000000', 10000), throwsArgumentError);
    expect(lab.history, isEmpty);
  });

  test('100 atoms retain different bps even when both fees round down', () {
    final lab = PaymentLab();
    final low = lab.prepare('0.000001', 25);
    final high = lab.prepare('0,000001', 50);
    expect(low.amount, BigInt.from(100));
    expect(low.fee, BigInt.zero);
    expect(high.fee, BigInt.zero);
    expect(low.bps, isNot(high.bps));
    expect(() => lab.approve(low), throwsStateError);
  });

  test('preview includes operating fee, cancellation reserves nothing', () {
    final lab = PaymentLab();
    final q = lab.prepare('0.001', 50, operatingFee: BigInt.from(7));
    expect(q.total, BigInt.from(100507));
    lab.cancel();
    expect(() => lab.approve(q), throwsStateError);
    expect(lab.held(a), BigInt.zero);
    expect(lab.history, isEmpty);
  });

  test('switch invalidates the quote and prevents approval on return', () {
    final lab = PaymentLab();
    final q = lab.prepare('0.001', 50);
    lab.select(b);
    expect(() => lab.approve(q), throwsStateError);
    lab.select(a);
    expect(() => lab.approve(q), throwsStateError);
    expect(lab.history, isEmpty);
  });

  test('funds include fees and outstanding holds', () {
    final lab = PaymentLab();
    expect(() => lab.prepare('0.9', 50), throwsStateError);
    final q = lab.prepare('0.8', 50);
    lab.approve(q);
    expect(() => lab.approve(q), throwsStateError);
    expect(() => lab.prepare('0.1', 50), throwsStateError);
    lab.select(b);
    expect(() => lab.prepare('0.95', 50), throwsStateError);
    expect(lab.history.length, 1);
  });

  // Independent expected values from Coin 861e1196, test_wallet_baseline.py.
  test(
    'W08.3 A to B matches Coin and handles duplicate and delayed events',
    () {
      final lab = PaymentLab();
      final q = lab.prepare('0.001', 50);
      expect(q.amount, BigInt.from(100000));
      expect(q.fee, BigInt.from(500));
      expect(q.total, BigInt.from(100500));
      expect(lab.spendable(a), BigInt.from(90000000));
      final id = lab.approve(q);
      expect(id, 2);
      lab.replay(id, Phase.held);
      final sender = CakeLabBalance(lab, a);
      final receiver = CakeLabBalance(lab, b);
      expect(sender.available.amount, BigInt.from(89899500));
      expect(sender.unavailable.amount, BigInt.from(100500));
      expect(sender.total.amount, BigInt.from(90000000));
      expect(receiver.total.amount, BigInt.from(90000000));
      expect(receiver.incoming.amount, BigInt.from(100000));
      lab.select(b);
      for (final event in [Phase.credited, Phase.credited, Phase.held]) {
        lab.replay(id, event);
        expect(lab.history.single.phase, Phase.credited);
        expect(lab.spendable(a), BigInt.from(89899500));
        expect(lab.spendable(b), BigInt.from(90100000));
        expect(lab.held(a), BigInt.zero);
        expect(lab.incoming(b), BigInt.zero);
      }
      expect(() => lab.replay(999, Phase.credited), throwsStateError);
      expect(lab.history.length, 1);
    },
  );

  test('reverse direction, independent holds, out of order credits', () {
    final lab = PaymentLab();
    final x = lab.approve(lab.prepare('0.001', 50));
    lab.select(b);
    final y = lab.approve(lab.prepare('0.002', 25));
    lab.replay(y, Phase.credited);
    expect(lab.held(a), BigInt.from(100500));
    lab.replay(x, Phase.credited);
    expect(lab.history.length, 2);
    expect(lab.settled(a), BigInt.from(90099500));
    expect(lab.settled(b), BigInt.from(89899500));
  });
}
