import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

import '../lib/ucsn_lab/ws03/vault.dart';

void main() {
  const password = 'WS03-only test passphrase';
  final nonce = List.generate(32, (i) => i);
  late Directory profile;
  VaultFile device(String name) =>
      VaultFile(File('${profile.path}/$name/vault'));

  setUp(
    () async => profile = await Directory.systemTemp.createTemp('ws03-test-'),
  );
  tearDown(() => profile.delete(recursive: true));

  test(
    'reopen and recover both signing identities, selection and encrypted snapshot',
    () async {
      final s = await VaultSession.create(device('one'), password);
      final first = s.address;
      final a = await s.signChallenge(nonce);
      await s.addWallet();
      final second = s.address;
      expect(second, isNot(first));
      final b = await s.signChallenge(nonce);
      expect(await VaultSession.verify(second, nonce, b), isTrue);
      expect(await VaultSession.verify(first, nonce, b), isFalse);
      expect(
        await VaultSession.verify(second, nonce.reversed.toList(), b),
        isFalse,
      );
      final backup = await s.backup();
      expect(backup, isNot(contains(password)));
      expect(backup, isNot(contains(first)));
      s.close();
      await expectLater(s.signChallenge(nonce), throwsStateError);

      final reopened = await VaultSession.open(device('one'), password);
      expect(reopened.address, second);
      expect((await reopened.signChallenge(nonce)).bytes, b.bytes);
      reopened.close();
      final restored = await VaultSession.open(
        device('two'),
        password,
        backup: backup,
      );
      expect(restored.addresses, [first, second]);
      expect(restored.address, second);
      await restored.select(0);
      expect((await restored.signChallenge(nonce)).bytes, a.bytes);
      restored.close();
      final again = await VaultSession.open(device('two'), password);
      expect(again.address, first);
      again.close();
    },
  );

  test(
    'reject wrong passphrase, corrupt backup, unknown version and overwrite',
    () async {
      final source = device('source');
      final target = device('target');
      final s = await VaultSession.create(source, password);
      final backup = await s.backup();
      final parts = backup.split('.');
      final bytes = base64Url.decode(parts.last);
      bytes[bytes.length ~/ 2] ^= 128;
      final corrupt = [parts[0], parts[1], base64Url.encode(bytes)].join('.');
      for (final (input, pass) in [
        (backup, 'wrong'),
        (corrupt, password),
        ('other', password),
      ]) {
        await expectLater(
          VaultSession.open(target, pass, backup: input),
          throwsA(anything),
        );
        expect(await target.read(), isNull);
      }
      await expectLater(
        VaultSession.open(source, password, backup: backup),
        throwsStateError,
      );
      expect(await source.read(), backup);
      s.close();
    },
  );

  test(
    'concurrent creates and stale edits preserve the winning snapshot',
    () async {
      final target = device('shared');
      final candidates = await Future.wait([
        for (var i = 0; i < 2; i++)
          VaultSession.create(target, password).then<VaultSession?>(
            (v) => v,
            onError: (Object e) {
              expect(e, isStateError);
              return null;
            },
          ),
      ]);
      final a = candidates.whereType<VaultSession>().single;
      final b = await VaultSession.open(target, password);
      await a.addWallet();
      final snapshot = await a.backup();
      await expectLater(b.addWallet(), throwsStateError);
      await expectLater(b.signChallenge(nonce), throwsStateError);
      expect(await target.read(), snapshot);
      a.close();
      b.close();
    },
  );
}
