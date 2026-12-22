import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/community.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/direct_card.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/s05.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

void check(bool value, String message) {
  if (!value) throw StateError(message);
}

// Vary only the payment quote. Participation certificates and balances still
// come from the real S05 test network. Malformed or stale test quotes are never submitted.
class QuoteFixture extends S05Peer {
  QuoteFixture(S05Peer peer, this.bps, {this.stale = false})
    : super(peer.host, peer.port, peer.network, peer.member);
  final int bps;
  final bool stale;
  @override
  Future<Json> call(String op, Json fields) async {
    final q = await super.call(op, fields);
    if (op != 'wallet-quote') return q;
    final commission = (q['amount'] as int) * bps ~/ 10000;
    return {
      ...q,
      'bps': bps,
      'commission': commission,
      'debit': q['amount'] + commission + q['ops'],
      if (stale) 'height': q['height'] + 1,
    };
  }
}

Future<void> rejectsQuote(Future<Object?> Function() action) async {
  try {
    await action();
  } on FormatException {
    return;
  } on StateError {
    return;
  }
  throw StateError('Inconsistent fee or stale approval accepted');
}

Future<void> main(List<String> args) async {
  final dir = await Directory.systemTemp.createTemp('ws06-roundtrip');
  final file = VaultFile(File('${dir.path}/test.vault'));
  const password = 'Disposable WS06 test passphrase';
  var vault = await VaultSession.create(file, password);
  final voter = vault.address;
  await vault.addWallet();
  final owner = vault.address;
  final server = await Process.start('python3', [
    '-B',
    'tool/s05_test_network.py',
    args.single,
    publicHex(voter),
    publicHex(owner),
    '--ws06',
  ]);
  final lines = StreamIterator(
    server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
  );
  server.stderr.listen(stderr.add);
  try {
    check(await lines.moveNext(), 'missing endpoint');
    final peer = S05Peer.fromJson(jsonDecode(lines.current));
    server.stdin.writeln('quorum');
    check(
      await lines.moveNext() && jsonDecode(lines.current) == 'joined',
      'missing peers',
    );
    final card = {
      'role': 'charity',
      'name': 'Segítség 🌍',
      'registry': 'https://example.org/segitseg',
      'has_tax_id': false,
      'has_registration_id': false,
    };
    await vault.saveProfileDraft(null, card);
    vault.close();
    vault = await VaultSession.open(file, password);
    check(
      (await vault.readProfileDraft()).$2?['name'] == card['name'],
      'encrypted draft lost',
    );
    Future<Json> update(String kind, Object? value) async {
      final q = await communityInfo(peer, vault.address, owner);
      final intent = communityIntent(peer, q, vault.address, kind, value);
      final receipt = await sendCommunity(peer, vault, vault.address, intent);
      check(
        receipt['status'] == 'finalized',
        'system message pending: $receipt',
      );
      return (await communityInfo(peer, vault.address, owner))['profile']
          as Json;
    }

    check(
      (await update('publish', card))['card']['name'] == card['name'],
      'unicode card differs',
    );
    final networkCard = await communityInfo(peer, owner, owner);
    final host = await WalletCardHost.start(
      InternetAddress.loopbackIPv4,
      vault,
      networkCard,
    );
    try {
      check(
        await matchesOwner('127.0.0.1:${host.socket.port}', networkCard),
        'direct owner proof differs',
      );
    } finally {
      await host.close();
    }
    await vault.select(0);
    final quote = await peer.quote(voter, owner, 100000);
    final payment = await vault.signPayment(peer, quote);
    await vault.saveTransfer(null, payment);
    await payment.receipt(submit: true);
    for (
      var n = 0;
      n < 40 && (await payment.receipt())['status'] != 'finalized';
      n++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    check(
      (await payment.receipt())['status'] == 'finalized',
      'payment not final',
    );
    await update('data_vote', true);
    final v = await update('trust_vote', false);
    check(
      v['ratings']['data_vote']['yes'] == 1 &&
          v['ratings']['trust_vote']['no'] == 1,
      'incorrect independent counts',
    );
    final q = await communityInfo(peer, voter, owner);
    q['profile']['ratings']['data_vote']['yes'] = 8;
    var rejected = false;
    try {
      await verifyCommunityInfo(peer, {
        'viewer': publicHex(voter),
        'target': publicHex(owner),
      }, q);
    } on FormatException {
      rejected = true;
    }
    check(rejected, 'tampered aggregate accepted');
    await update('data_vote', null);
    await vault.select(1);
    await update('withdraw', null);
    check(
      (await communityInfo(
            peer,
            voter,
            owner,
            version: 1,
          ))['profile']['card']['name'] ==
          card['name'],
      'missing historical card',
    );
    // The recipient is now the selected wallet. Its exit does not waive
    // the sender's commission. An earlier finalized receipt remains readable.
    // This older WS06 profile has no wallet-economy discount.
    await rejectsQuote(() => peer.quote(owner, voter, 10000, requestedBps: 25));
    final activeOrder = await peer.quote(owner, voter, 10000);
    await update('participation', false);
    check(
      (await peer.quote(voter, owner, 10000)).basisPoints == 50,
      'recipient exit changed sender fee',
    );
    check(
      (await payment.receipt())['commission'] == 500,
      'finalized payment repriced after exit',
    );
    await rejectsQuote(() => vault.signPayment(peer, activeOrder));
    await rejectsQuote(() => QuoteFixture(peer, 50).quote(owner, voter, 10000));
    await rejectsQuote(
      () => QuoteFixture(peer, 0, stale: true).quote(owner, voter, 10000),
    );
    // Transfer only the exported vault, just as on a fresh installation.
    final backup = await vault.backup();
    vault.close();
    vault = await VaultSession.open(
      VaultFile(File('${dir.path}/second-device/test.vault')),
      password,
      backup: backup,
    );
    check(
      vault.selected == 1 && vault.address == owner,
      'restored selection differs',
    );
    check(
      (await vault.readProfileDraft()).$2 == null,
      'local draft travelled in backup',
    );
    final afterRestore = await communityInfo(peer, vault.address, owner);
    check(
      afterRestore['participating'] == false &&
          afterRestore['profile']['version'] > 0 &&
          afterRestore['profile']['card'] == null,
      'withdrawal or exit lost after restore',
    );
    final historical = await communityInfo(
      peer,
      vault.address,
      owner,
      version: 1,
    );
    check(
      historical['profile']['card']['name'] == card['name'],
      'profile history lost after restore',
    );
    await vault.select(0);
    check(
      vault.address == voter && (await vault.readTransfer()).$2 == null,
      'wrong restored voter or unexpected local order',
    );
    await vault.select(1);
    await rejectsQuote(
      () => peer.quote(owner, voter, 10000, requestedBps: 125),
    );
    final exitOrder = await peer.quote(owner, voter, 10000);
    check(
      exitOrder.commission == 0 &&
          exitOrder.total == 10000 + exitOrder.operations,
      'incorrect exit preview',
    );
    final signedExit = await vault.signPayment(peer, exitOrder);
    final restored = SignedTransfer.restore(signedExit.stored);
    check(
      restored.order.total == exitOrder.total &&
          restored.signature == signedExit.signature &&
          restored.order.basisPoints == 0,
      'signed zero-rate order not preserved',
    );
    var result = await restored.receipt(submit: true);
    for (var n = 0; n < 40 && result['status'] == 'pending'; n++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      result = await restored.receipt();
    }
    check(
      result['status'] == 'finalized' &&
          result['amount'] == 10000 &&
          result['commission'] == 0 &&
          result['operations'] == exitOrder.operations &&
          result['debit'] == exitOrder.total,
      'final receipt differs from the approved exit transfer',
    );
    await update('participation', true);
    check(
      (await peer.quote(owner, voter, 10000)).basisPoints == 50,
      'standard fee not restored on re-entry',
    );
    await rejectsQuote(() => QuoteFixture(peer, 0).quote(owner, voter, 10000));
    await rejectsQuote(() => vault.signPayment(peer, exitOrder));
    await vault.select(0);
    final returnBackup = await vault.backup();
    vault.close();
    vault = await VaultSession.open(
      VaultFile(File('${dir.path}/third-device/test.vault')),
      password,
      backup: returnBackup,
    );
    check(
      vault.address == voter &&
          vault.selected == 0 &&
          vault.addresses.length == 2 &&
          vault.addresses[1] == owner,
      'return backup lost identities or active selection',
    );
    final returnState = await communityInfo(peer, vault.address, owner);
    check(
      returnState['participating'] == true,
      'restored wallet could not read re-entry',
    );
    print(
      'WS06 PASS: two fresh vault restores, preserved identities and selection, network history and participation after restore, encrypted draft, Unicode publication, finalized payment, two votes, altered proof rejected, withdrawal, historical lookup and a finalized transfer with the native zero-rate quote.',
    );
  } finally {
    vault.close();
    await server.stdin.close();
    await lines.cancel();
    await server.exitCode;
    await dir.delete(recursive: true);
  }
}
