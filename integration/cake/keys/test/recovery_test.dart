import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ucsn_lab/ws03/account.dart';
import '../lib/ucsn_lab/ws03/economy.dart';
import '../lib/ucsn_lab/ws03/recovery.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/vault.dart';

// Only the first receipt read stalls. All later calls use the real Coin server.
class FirstReadStalls extends S05Peer {
  FirstReadStalls(S05Peer p)
    : super(p.host, p.port, p.network, p.member, binding: p.binding);
  int reads = 0;
  @override
  Future<Json> call(String op, Json fields) async {
    if (op == 'submit') throw StateError('Unexpected submission');
    if (op == 'payment-receipt' && ++reads == 1) {
      await Future<void>.delayed(const Duration(seconds: 8));
      throw TimeoutException('lost reply');
    }
    return super.call(op, fields);
  }
}

void main() {
  final first = S05Peer('127.0.0.1', 1, 'ab' * 32, 'cd' * 32);
  final profile = {
    ...first.profile,
    'payment_peers': [
      {...first.profile, 'port': 2, 'member': 'ef' * 32},
      {...first.profile, 'port': 3, 'network': 'fe' * 32},
      {...first.profile, 'port': 4},
    ],
  };
  test(
    'Drop and slow response use pinned addresses, ignoring late replies',
    () async {
      for (final slow in [false, true]) {
        final routes = ReadRoutes(first, profile);
        final used = <int>[];
        final late = Completer<int>();
        final result = await routes.read((p) async {
          used.add(p.port);
          if (p.port == 1) {
            if (slow) return late.future;
            throw const SocketException('cut');
          }
          return p.port;
        }, grace: const Duration(milliseconds: 10));
        expect(used, [1, 4]);
        expect(result, 4);
        late.complete(1);
        expect(await routes.read((p) async => p.port), 4);
      }
    },
  );
  test(
    'Validation errors cannot be hidden by retrying another gateway',
    () async {
      final used = <int>[];
      await expectLater(
        ReadRoutes(first, profile).read((p) async {
          used.add(p.port);
          throw const FormatException('invalid signature');
        }),
        throwsFormatException,
      );
      expect(used, [1]);
      expect(receiptDelay(999).inMilliseconds, 2500);
    },
  );

  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  test(
    'Recover the same signed payment after restart, a lost reply and gateway failure',
    () async {
      final folder = await Directory.systemTemp.createTemp('ucsn-retain-');
      final store = VaultFile(File('${folder.path}/payer'));
      final random = Random.secure();
      String password() =>
          base64Url.encode(List.generate(32, (_) => random.nextInt(256)));
      final pass = password();
      var payer = await VaultSession.create(store, pass);
      final recipient = await VaultSession.create(
        VaultFile(File('${folder.path}/shop')),
        password(),
      );
      final address = payer.address;
      final server = await Process.start('python3', [
        '-B',
        'tool/s05_test_network.py',
        coin,
        publicHex(address),
        publicHex(recipient.address),
      ]);
      final lines = StreamIterator(
        server.stdout.transform(utf8.decoder).transform(const LineSplitter()),
      );
      server.stderr.listen(stderr.add);
      Future<dynamic> read() async {
        expect(await lines.moveNext(), isTrue);
        return jsonDecode(lines.current);
      }

      addTearDown(() async {
        await server.stdin.close();
        await lines.cancel();
        await server.exitCode;
        payer.close();
        recipient.close();
        await folder.delete(recursive: true);
      });
      final primary = S05Peer.fromJson(await read());
      final bill = ReceiveRequest.issue(
        recipient.address,
        primary,
        1000,
        await primary.balance(recipient.address),
      );
      final tx = await payer.signPayment(
        primary,
        bill.bind(await primary.quote(address, recipient.address, 1000)),
      );
      final code = await recipient.signReceiveRequest(bill);
      final state = {'remote': code, 'payment': await tx.order.paymentId};
      final snapshot = await payer.savePairState(null, state);
      expect(snapshot.contains(code), isFalse);
      final raw = await payer.saveTransfer(null, tx);
      final pending = await tx.checkedReceipt(submit: true);
      expect(pending['status'], 'pending');
      payer.close();
      expect((await store.read())!.contains(pass), isFalse);
      await expectLater(
        VaultSession.open(store, password()),
        throwsA(anything),
      );
      payer = await VaultSession.open(store, pass);
      expect(payer.address, address);
      final (saved, restored) = await payer.readTransfer();
      expect(saved, raw);
      expect((await payer.readPairState()).$2, state);
      await expectLater(payer.savePairState(null, {}), throwsStateError);
      expect(restored!.payment, tx.payment);
      server.stdin.writeln('quorum');
      expect(await read(), 'joined');
      server.stdin.writeln('second-producer');
      final second = await read() as Json;
      final backup = S05Peer.fromJson(second);
      final verified = await waitForReceipt(
        restored,
        ReadRoutes(backup, second),
      );
      expect(verified['status'], 'finalized');
      // A slow gateway must not use up the primary's whole reply window.
      final delayed = FirstReadStalls(primary);
      final recoveryTime = Stopwatch()..start();
      final retry = waitForReceipt(
        restored,
        ReadRoutes(delayed, delayed.profile),
        initial: pending,
      );
      final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final held = <Socket>[];
      silent.listen((s) {
        held.add(s);
        s.listen((_) {}, onError: (_) {});
      });
      addTearDown(() async {
        await silent.close();
        for (final s in held) {
          s.destroy();
        }
      });
      final stuck = S05Peer.fromJson({...primary.profile, 'port': silent.port});
      final directory = {
        ...stuck.profile,
        'payment_peers': [second],
      };
      await payer.saveRoutes(null, directory);
      final watch = Stopwatch()..start();
      final recovered = await waitForReceipt(
        restored,
        ReadRoutes(stuck, directory),
      );
      expect(recovered, verified);
      expect(held, isNotEmpty);
      expect(watch.elapsed.inSeconds, lessThan(8));
      final fallbackMs = watch.elapsedMilliseconds;
      await payer.savePairState(snapshot, {
        ...state,
        'finalReceipt': recovered,
      });
      await silent.close();
      for (final s in held) {
        s.destroy();
      }
      expect(await retry, verified);
      expect(delayed.reads, 2);
      print(
        'S05 single path: retry_ms=${recoveryTime.elapsedMilliseconds}, submissions=0',
      );
      payer.close();
      payer = await VaultSession.open(store, pass);
      expect((await payer.readPairState()).$2!['finalReceipt'], verified);
      final savedDirectory = (await payer.readRoutes()).$2!;
      final routes = ReadRoutes(
        S05Peer.fromJson(savedDirectory),
        savedDirectory,
      );
      final finalReceipt = await routes.receipt(
        (await payer.readTransfer()).$2!,
      );
      expect(finalReceipt, verified);
      expect(finalReceipt['payment'], await tx.order.paymentId);
      final history = await routes.read(
        (p) => p.history(recipient.address, outgoing: false),
      );
      expect(
        (history['receipts'] as List).single['payment'],
        finalReceipt['payment'],
      );
      expect((await backup.balance(recipient.address))['confirmed'], 1000);
      expect(await tx.checkedReceipt(submit: true), verified);
      expect(
        (await backup.history(recipient.address, outgoing: false))['receipts'],
        hasLength(1),
      );
      print('S05 recovery: fallback_ms=$fallbackMs, restarts=2, credits=1');
    },
    skip: coin.isEmpty,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
