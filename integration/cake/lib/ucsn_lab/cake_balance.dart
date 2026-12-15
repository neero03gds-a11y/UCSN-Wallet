import 'package:cw_core/amount/money.dart';
import 'package:cw_core/balance.dart';
import 'package:cw_core/crypto_currency.dart';

import 'payment.dart';

// Display only. Never persist an experimental raw wallet or currency ID.
const _currency = CryptoCurrency(name: 'UCSN Lab', title: 'UCSN', decimals: 8);

String formatUcsn(BigInt atoms) {
  final amount = Money(
    atoms,
    _currency,
  ).toStringWithPrecision(fractionalDigits: 8, trimZeros: false);
  return "${amount.replaceAll('.', ',')} UCSN";
}

class CakeLabBalance extends Balance {
  CakeLabBalance(PaymentLab lab, Account account)
    : incoming = Money(lab.incoming(account), _currency),
      super(
        Money(lab.spendable(account), _currency),
        Money(lab.held(account), _currency),
      );

  // Pending receipts do not contribute to Balance.total.
  final Money incoming;
}
