import 'dart:convert';

import 'package:crypto/crypto.dart';

part 'lab_proof.dart';

/// Exact display amounts. No floating point or signed 64-bit intermediates.
final _scale = BigInt.from(100000000);
final _maxAtoms = (BigInt.one << 64) - BigInt.one;

BigInt parseUcsn(String input) {
  final text = input.trim();
  if (text.length > 21 ||
      !RegExp(r'^[0-9]{1,12}([.,][0-9]{1,8})?$').hasMatch(text)) {
    throw const FormatException(
      'UCSN amount requires up to eight decimal places',
    );
  }
  final parts = text.split(RegExp('[.,]'));
  final atoms =
      BigInt.parse(parts.first) * _scale +
      (parts.length == 1
          ? BigInt.zero
          : BigInt.parse(parts.last.padRight(8, '0')));
  if (atoms > _maxAtoms) throw const FormatException('Outside uint64');
  return atoms;
}

enum Account {
  a(0),
  b(1);

  const Account(this.labId);
  final int labId;

  Account get other => this == a ? b : a;
  String get label => name.toUpperCase();
}

enum Phase { held, credited }

/// Local preview only. A future Coin adapter must supply authenticated quotes
/// and statuses. This model cannot sign, submit, or prove a payment.
class Quote {
  Quote._(this.sender, this.amount, this.bps, this.fee, this.operatingFee);
  final Account sender;
  Account get recipient => sender.other;
  final BigInt amount;
  final int bps;
  final BigInt fee;
  final BigInt operatingFee;
  BigInt get total => amount + fee + operatingFee;

  factory Quote.fixture(
    Account sender,
    BigInt amount,
    int bps, {
    BigInt? operatingFee,
  }) {
    final extra = operatingFee ?? BigInt.zero;
    if (amount <= BigInt.zero ||
        extra.isNegative ||
        !(bps == 25 || (bps >= 50 && bps <= 10000))) {
      throw ArgumentError('Invalid local preview');
    }
    // Same rounding as the pinned Coin lab. Preserve bps even for zero fees.
    final fee = amount * BigInt.from(bps) ~/ BigInt.from(10000);
    final quote = Quote._(sender, amount, bps, fee, extra);
    if (quote.total > _maxAtoms) throw ArgumentError('Debit outside uint64');
    return quote;
  }
}

class JournalEntry {
  const JournalEntry(this.id, this.quote, this.phase, this.proof);
  final LabProof proof;
  final int id;
  final Quote quote;
  final Phase phase;
}

/// Two isolated accounts. Only the local simulator can create events.
/// A hold stays in the settled balance but is unavailable for another payment.
class PaymentLab {
  final LabNetwork network;
  PaymentLab({BigInt? opening, this.network = LabNetwork.r2v1}) {
    final initial = opening ?? BigInt.from(90000000);
    if (initial.isNegative || initial > _maxAtoms)
      throw ArgumentError('Invalid balance');
    for (final account in Account.values) {
      _opening[account] = initial;
    }
  }

  final _opening = <Account, BigInt>{};
  final _entries = <int, JournalEntry>{};
  // Transaction 2 matches UCSN-Coin test_wallet_baseline.py.
  int _next = 2;
  Account _active = Account.a;
  Account get active => _active;
  Quote? _preview;
  Quote? get preview => _preview;
  Iterable<JournalEntry> get history => _entries.values;

  BigInt settled(Account account) {
    var balance = _opening[account]!;
    for (final entry in history.where((e) => e.phase == Phase.credited)) {
      final q = entry.quote;
      balance += q.sender == account ? -q.total : q.amount;
    }
    return balance;
  }

  BigInt held(Account account) => history
      .where((e) => e.phase == Phase.held && e.quote.sender == account)
      .fold(BigInt.zero, (sum, e) => sum + e.quote.total);

  BigInt incoming(Account account) => history
      .where((e) => e.phase == Phase.held && e.quote.recipient == account)
      .fold(BigInt.zero, (sum, e) => sum + e.quote.amount);

  BigInt spendable(Account account) => settled(account) - held(account);

  void select(Account account) {
    _preview = null;
    _active = account;
  }

  void cancel() => _preview = null;

  Quote prepare(String amount, int bps, {BigInt? operatingFee}) {
    cancel();
    final quote = Quote.fixture(
      active,
      parseUcsn(amount),
      bps,
      operatingFee: operatingFee,
    );
    if (quote.total > spendable(active)) throw StateError('Insufficient funds');
    if (settled(quote.recipient) + incoming(quote.recipient) + quote.amount >
        _maxAtoms) {
      throw StateError('Recipient balance outside uint64');
    }
    return _preview = quote;
  }

  int approve(Quote reviewed) {
    if (!identical(_preview, reviewed) ||
        reviewed.sender != active ||
        reviewed.total > spendable(active)) {
      throw StateError('Review the current quote first');
    }
    final id = _next;
    final proof = LabProof._approved(network, id, reviewed);
    cancel();
    _next++;
    _entries[id] = JournalEntry(id, reviewed, Phase.held, proof);
    return id;
  }

  /// Replay local events by original ID. Neither a duplicate nor a late hold
  /// changes a final credit. Unknown IDs must not create credits.
  void replay(int id, Phase phase) {
    final previous = _entries[id];
    if (previous == null) throw StateError('Unknown local payment');
    if (previous.phase == Phase.credited || phase == Phase.held) return;
    _entries[id] = JournalEntry(
      id,
      previous.quote,
      Phase.credited,
      previous.proof,
    );
    cancel();
  }
}
