import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/recovery.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/account.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/community.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/economy.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/payment_route.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/s05.dart';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

void check(bool good, String reason) {
  if (!good) throw StateError(reason);
}

final clock = Stopwatch()..start();
int now() => clock.elapsedMicroseconds;
void tell(Json x) => stdout.writeln(jsonEncode(x));
final ops = <Json>[];
String kind = 'start';

class Peer extends S05Peer {
  Peer(Json p)
    : super(
        p['host'],
        p['port'],
        p['network'],
        p['member'],
        binding: p['binding'],
      );
  @override
  Future<Json> call(String op, Json fields) async {
    final t = now();
    final reply = await super.call(op, fields);
    ops.add({
      'mode': kind,
      'op': op,
      'us': now() - t,
      if (reply['status'] != null) 'status': reply['status'],
    });
    return reply;
  }
}

String label(String key) => 'ws03-local-' + base64Url.encode(unhex(key, 32));
const modes = [
  'address',
  'qr',
  'qr_amount',
  'signed_v1',
  'signed_v2',
  'shop',
  'shared',
  'raised',
  'discount',
  'exit_zero',
  'returned',
  'delayed_qr',
];
int atoms(String mode) => mode == 'shared' ? 101000 : 100000;
Future<Json> message(Peer p, String op) async {
  final t = now();
  final socket = await Socket.connect(
    p.host,
    p.port,
    timeout: const Duration(seconds: 8),
  );
  try {
    socket.writeln(jsonEncode({'op': op, 'mode': kind, 'network': p.network}));
    await socket.flush();
    final value = jsonDecode(
      await utf8.decoder
          .bind(socket)
          .transform(const LineSplitter())
          .first
          .timeout(const Duration(seconds: 90)),
    );
    ops.add({'mode': kind, 'op': op, 'us': now() - t});
    return value as Json;
  } finally {
    socket.destroy();
  }
}

Future<void> main(List<String> args) async {
  final receiver = args.single == 'receiver';
  final input = StreamIterator(
    stdin.transform(utf8.decoder).transform(const LineSplitter()),
  );
  Future<Json> read() async {
    check(await input.moveNext(), 'input ended');
    return jsonDecode(input.current) as Json;
  }

  final local = await read();
  final vault = await VaultSession.create(
    VaultFile(File(local['vault'] as String)),
    local.remove('password') as String,
  );
  final address = vault.address;
  try {
    tell({'owner': publicHex(address)});
    final config = await read();
    final peer = Peer(config);
    final owners = peer.binding![4]['owners'];
    check(
      publicHex(address) == owners[receiver ? 4 : 3] &&
              InternetAddress(peer.host).isLoopback ||
          (publicHex(address) == owners[receiver ? 4 : 3] &&
              peer.host.startsWith('192.168.')),
      'roster',
    );
    final other = label(owners[receiver ? 3 : 4]);
    final opening = await ReadRoutes(
      peer,
      config,
    ).read((p) => p.balance(address));
    check(
      opening['height'] == 0 &&
          opening['confirmed'] == (receiver ? 100000 : 5000000),
      'genesis',
    );
    if (receiver) {
      tell({'online': true});
      for (final mode in modes) {
        kind = mode;
        final req = await read();
        check(req['mode'] == kind, 'invoice order');
        final funds = await peer.balance(address);
        final amount = atoms(kind);
        final start = now();
        Json data = {'value': address};
        if (kind == 'qr' || kind == 'qr_amount') {
          data = {
            'value': receivingUri(
              address,
              peer,
              atoms: kind == 'qr' ? null : amount,
            ),
          };
        } else if (['signed_v1', 'signed_v2', 'delayed_qr'].contains(kind)) {
          final r = ReceiveRequest.issue(address, peer, amount, funds);
          final q = kind == 'signed_v1'
              ? ReceiveRequest(
                  address,
                  peer.network,
                  peer.member,
                  amount,
                  r.id,
                  r.height,
                  r.prev,
                )
              : r;
          data = {'value': await vault.signReceiveRequest(q)};
        } else if (kind == 'shared' || kind == 'shop') {
          final order = await peer.quote(
            other,
            address,
            amount,
            shared: kind == 'shared',
          );
          data = kind == 'shared'
              ? {
                  'intent': order.intent,
                  'approval': await vault.approveSharedRequest(peer, order),
                }
              : await vault.signShopRequest(
                  peer,
                  ShopRequest(order, peer.member, 'trial'),
                );
        }
        tell({'invoice': data, 'make_us': now() - start});
        check((await read())['observe'] == kind, 'watch order');
        final watch = now();
        int? held;
        while (true) {
          check(now() - watch < 75000000, 'notice timeout');
          final n = await incomingNotice(
            peer,
            address,
            funds['height'],
            waitMs: 450,
          );
          if (n['status'] == 'held') held ??= now() - watch;
          if (n['status'] == 'finalized') {
            final done = now();
            check(
              n['sender'] == other && n['recipient'] == address,
              'counterparty',
            );
            final credited = await peer.balance(address);
            check(
              credited['confirmed'] == funds['confirmed'] + n['credit'] &&
                  credited['pending_incoming'] == 0,
              'credit',
            );
            tell({
              'payment': n['payment'],
              'block': n['block'],
              'credit': n['credit'],
              'confirmed': credited['confirmed'],
              'held_us': held,
              'watch_to_final_us': done - watch,
              'watch_to_balance_us': now() - watch,
            });
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }
      tell({'ops': ops});
      return;
    }
    Future<void> update(String action, dynamic value) async {
      kind = action + (value is bool ? (value ? '_on' : '_off') : '');
      final t = now();
      final q = await communityInfo(peer, address, address);
      final intent = communityIntent(peer, q, address, action, value);
      final start = now();
      final receipt = await sendCommunity(peer, vault, address, intent);
      final end = now();
      check(receipt['status'] == 'finalized', 'system message');
      final state = await communityInfo(peer, address, address);
      if (action == 'participation')
        check(state['participating'] == value, 'state');
      if (action == 'publish')
        check(state['profile']['card']['name'] == 'UCSN Trial', 'publish');
      if (action == 'withdraw')
        check(state['profile']['card'] == null, 'withdraw');
      tell({
        'system': kind,
        'height': receipt['height'],
        'message': receipt['message'],
        'fee': intent['fee_atoms'],
        'sign_to_final_us': end - start,
        'start_to_readback_us': now() - t,
      });
    }

    await update('publish', {
      'role': 'charity',
      'name': 'UCSN Trial',
      'registry': 'https://example.org/trial',
      'has_tax_id': false,
      'has_registration_id': false,
    });
    await update('withdraw', null);
    for (final mode in modes) {
      if (mode == 'exit_zero') await update('participation', false);
      if (mode == 'returned') await update('participation', true);
      kind = mode;
      final p = kind == 'delayed_qr'
          ? Peer({...config, 'port': config['delayed']})
          : peer;
      final amount = atoms(kind);
      final before = await p.balance(address);
      final t = now();
      final invoice = await message(p, 'trial-code');
      final got = now();
      S05Order order;
      String? approval;
      if (kind == 'shared') {
        order = S05Order(address, other, invoice['intent']);
        approval = invoice['approval'];
        await order.checkRecipient(approval!);
      } else if (kind == 'shop') {
        final req = await ShopRequest.verify(invoice);
        check(req.member == p.member && req.reference == 'trial', 'shop');
        order = req.order;
      } else {
        final target = readReceivingAddress(invoice['value']);
        check(
          target.address == other &&
              (target.atoms == null || target.atoms == amount),
          'wrong request',
        );
        if (target.request != null)
          await target.request!.verify(target.signature!);
        final q = await p.quote(
          address,
          target.address,
          amount,
          requestedBps: kind == 'discount'
              ? 25
              : kind == 'raised'
              ? 125
              : null,
        );
        order = target.request?.bind(q) ?? q;
      }
      check(
        order.amount == amount &&
            order.recipient == other &&
            order.sender == address &&
            order.shared == (kind == 'shared'),
        'terms',
      );
      check(
        order.basisPoints ==
            (kind == 'discount'
                ? 25
                : kind == 'raised'
                ? 125
                : kind == 'exit_zero'
                ? 0
                : 50),
        'rate',
      );
      final sign = now();
      final tx = await vault.signPayment(
        p,
        order,
        recipientSignature: approval,
      );
      final previous = await vault.readTransfer();
      await vault.saveRoutes((await vault.readRoutes()).$1, config);
      await vault.saveTransfer(previous.$1, tx);
      final start = now();
      Json? firstReply;
      try {
        firstReply = await tx.checkedReceipt(submit: true);
      } catch (e) {
        if (!interrupted(e)) rethrow;
      }
      final first = now();
      final initial = firstReply?['status'] ?? 'unconfirmed';
      final receipt = await waitForReceipt(
        tx,
        ReadRoutes(p, {...config, 'port': p.port}),
        initial: firstReply,
      );
      final end = now();
      check(receipt['status'] == 'finalized', 'terminal status');
      final proof = await message(p, 'trial-proof');
      check(
        proof['payment'] == receipt['payment'] &&
            proof['block'] == receipt['block'] &&
            proof['credit'] == order.credit,
        'proof',
      );
      final stored = (await vault.readTransfer()).$2!;
      final replayStart = now();
      final replay = await stored.checkedReceipt(submit: true);
      final replayEnd = now();
      check(
        base64Encode(canonical(replay)) == base64Encode(canonical(receipt)),
        'replay',
      );
      final after = await p.balance(address);
      check(
        after['confirmed'] == before['confirmed'] - order.total &&
            after['reserved'] == 0 &&
            after['height'] == receipt['height'],
        'debit',
      );
      tell({
        'mode': kind,
        'bps': order.basisPoints,
        'receipt': receipt,
        'initial': initial,
        'confirmed': after['confirmed'],
        'proof': proof,
        'invoice_us': got - t,
        'verify_quote_us': sign - got,
        'sign_save_us': start - sign,
        'submit_first_us': first - start,
        'submit_final_us': end - start,
        'request_final_us': end - t,
        'replay_us': replayEnd - replayStart,
        'replay_equal': true,
      });
    }
    tell({'ops': ops});
  } finally {
    vault.close();
    await input.cancel();
  }
}
