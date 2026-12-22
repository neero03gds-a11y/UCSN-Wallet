// Separate recipient processes on either side of the network test.
import 'dart:convert';
import 'dart:io';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

Future<void> main(List<String> args) async {
  final store = VaultFile(File(args[0]));
  const pass = 'Disposable closed alert wallet';
  final session = args.length == 1
      ? await VaultSession.create(store, pass)
      : await VaultSession.open(store, pass);
  try {
    if (args.length == 1) {
      print(publicHex(session.address));
      return;
    }
    final peer = S05Peer.fromJson(jsonDecode(File(args[1]).readAsStringSync()));
    final balance = await peer.balance(session.address);
    final rows =
        (await peer.history(session.address, outgoing: false))['receipts']
            as List;
    if (balance['confirmed'] != 1000000 ||
        balance['pending_incoming'] != 0 ||
        rows.length != 1 ||
        rows.single['payment'] != args[2])
      throw StateError('Inconsistent reopened ledger');
    print(
      jsonEncode({
        'confirmed_atoms': balance['confirmed'],
        'incoming_rows': rows.length,
        'height': balance['height'],
      }),
    );
  } finally {
    session.close();
  }
}
