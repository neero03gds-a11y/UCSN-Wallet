/// Run with: dart tool/s05_roundtrip.dart /path/to/UCSN-Coin
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/s05.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/account.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

void check(bool value, String message) {
  if (!value) throw StateError(message);
}

Future<void> main(List<String> args) async {
  final dir = await Directory.systemTemp.createTemp('ws03-s05-');
  const password = 'Disposable integration passphrase';
  final file = VaultFile(File('${dir.path}/test.vault'));
  var vault = await VaultSession.create(file, password);
  Process? network;
  StreamIterator<String>? events;
  try {
    final sender = vault.address;
    await vault.addWallet();
    final payee = vault.address;
    await vault.select(0);
    final server = await Process.start('python3', [
      '-B',
      'tool/s05_test_network.py',
      args.single,
      publicHex(sender),
      publicHex(payee),
    ]);
    network = server;
    server.stderr.listen(stderr.add);
    final lines = StreamIterator(
      server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
    );
    events = lines;
    Future<dynamic> read() async {
      if (!await lines.moveNext().timeout(const Duration(seconds: 45)))
        throw StateError('Test network exited');
      return jsonDecode(lines.current);
    }

    final peer = S05Peer.fromJson(await read() as Json);
    final invalidPin = S05Peer(peer.host, peer.port, peer.network, '00' * 32);
    try {
      await invalidPin.quote(sender, payee, 1000000);
      throw StateError('Wrong server accepted');
    } on FormatException {
      /* A response signed by a different key is rejected. */
    }
    final q = await peer.quote(sender, payee, 1000000);
    check(
      q.intent['source'] == 3 &&
          q.intent['destination'] == 4 &&
          q.commission == 5000 &&
          q.operations == 5 &&
          q.total == 1005005,
      'Incorrect preview',
    );
    await vault.select(1);
    try {
      await vault.signPayment(peer, q);
      throw Exception('Changed signing account accepted');
    } on StateError {
      /* The approved source is bound to the signing key. */
    }
    await vault.select(0);
    final before = await peer.balance(sender);
    check(
      before['available'] == 5000000 && before['reserved'] == 0,
      'Initial funds differ',
    );
    for (final (amount, rate) in [(1000000, 25), (4000000, 10000)]) {
      try {
        await peer.quote(sender, payee, amount, requestedBps: rate);
        throw Exception('Invalid or unfunded custom rate accepted');
      } on FormatException {
        /* unsupported rate */
      } on StateError {
        /* unavailable funds */
      }
    }
    final raised = await peer.quote(sender, payee, 1000000, requestedBps: 125);
    check(
      raised.commission == 12500 && raised.total == 1012505,
      'Custom rate differs',
    );
    final signed = await vault.signPayment(peer, raised);
    await vault.saveTransfer(null, signed);
    check(
      (await signed.receipt(submit: true))['status'] == 'pending',
      'Initial submission should wait',
    );
    vault.close();
    vault = await VaultSession.open(file, password);
    final (_, restored) = await vault.readTransfer();
    check(
      restored != null &&
          jsonEncode(restored.payment['sig']) ==
              jsonEncode(signed.payment['sig']),
      'Signature was not recovered',
    );
    check(
      (await restored!.receipt())['status'] == 'pending',
      'Pending receipt not recovered',
    );
    server.stdin.writeln('quorum');
    check(await read() == 'joined', 'Peers did not join');
    server.stdin.writeln('verify-raised');
    final state = await read() as Json;
    final finalReceipt = await restored.receipt();
    check(
      finalReceipt['status'] == 'finalized' &&
          finalReceipt['block'] == state['block'] &&
          finalReceipt['checkpoint'] == state['checkpoint'],
      'Wrong final receipt',
    );
    check(
      jsonEncode(await restored.receipt(submit: true)) ==
          jsonEncode(finalReceipt),
      'Retry differs',
    );
    server.stdin.writeln('verify-raised');
    check(
      jsonEncode(await read()) == jsonEncode(state),
      'Retry changed ledger',
    );
    final outgoing = await peer.history(sender, outgoing: true, limit: 1);
    final incoming = await peer.history(payee, outgoing: false);
    check(
      outgoing['receipts'].single['payment'] == finalReceipt['payment'] &&
          incoming['receipts'].single['payment'] == finalReceipt['payment'] &&
          incoming['receipts'].single['sender'] == publicHex(sender) &&
          outgoing['receipts'].single['recipient'] == publicHex(payee) &&
          outgoing['receipts'].single['commission'] == 12500,
      'History mismatch',
    );
    final next = await peer.history(
      sender,
      outgoing: true,
      cursor: outgoing['cursor'] as Json,
    );
    check(
      next['receipts'].isEmpty && next['more'] == false,
      'History cursor repeated receipt',
    );
    check(
      (await peer.balance(sender))['available'] == 3987495 &&
          (await peer.balance(payee))['confirmed'] == 1000000,
      'Final funds differ',
    );
    stdout.writeln(
      'WS03 -> S05: pending, vault reopened, finalized, exact receipt on retry; three voters and reader agree.',
    );
  } finally {
    vault.close();
    await events?.cancel();
    if (network != null) {
      await network.stdin.close();
      await network.exitCode.timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          network!.kill();
          return -1;
        },
      );
    }
    await dir.delete(recursive: true);
  }
}
