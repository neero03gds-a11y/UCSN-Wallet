import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ucsn_lab/ws03/s05.dart';
import '../lib/ucsn_lab/ws03/direct_card.dart';
import '../lib/ucsn_lab/ws03/vault.dart';
import '../lib/ucsn_lab/ws03/secure_link.dart';

void main() {
  test('Reject unpinned off-device traffic before opening a socket', () async {
    await expectLater(
      openTrialSocket('192.0.2.1', 443, null),
      throwsFormatException,
    );
    await expectLater(
      openTrialSocket('example.invalid', 443, null),
      throwsFormatException,
    );
    await expectLater(
      matchesOwner('192.0.2.1:1234', {}),
      throwsFormatException,
    );
  });
  const coin = String.fromEnvironment('UCSN_COIN_ROOT');
  test(
    'TLS card exchange accepts the provisioned identity and rejects another certificate',
    () async {
      final dir = await Directory.systemTemp.createTemp('ucsn-tls-');
      addTearDown(() => dir.delete(recursive: true));
      final rng = Random.secure();
      final vault = await VaultSession.create(
        VaultFile(File('${dir.path}/test.vault')),
        base64.encode(List.generate(32, (_) => rng.nextInt(256))),
      );
      addTearDown(vault.close);
      Future<Directory> issue(String name) async {
        final dest = Directory('${dir.path}/$name');
        final p = await Process.run('python3', [
          '-B',
          '../checks/merchant_qr/network/secure_link.py',
          dest.path,
          '127.0.0.1',
        ]);
        expect(p.exitCode, 0, reason: 'TLS fixture creation failed');
        return dest;
      }

      final identity = await issue('identity');
      final q = {
        'target': publicHex(vault.address),
        'network': 'ac' * 32,
        'profile': {
          'card': {'name': 'S05 Test'},
          'version': 1,
          'latest': 1,
        },
      };
      final host = await WalletCardHost.start(
        InternetAddress.loopbackIPv4,
        vault,
        q,
        identity: identity,
      );
      addTearDown(host.close);
      expect(await matchesOwner(host.endpoint, q), isTrue);
      final other = await issue('other');
      final wrong = cardCertificate(
        await File('${other.path}/server.pem').readAsBytes(),
      );
      await expectLater(
        matchesOwner('${host.endpoint.split('#').first}#$wrong', q),
        throwsA(isA<HandshakeException>()),
      );
      expect(await matchesOwner(host.endpoint, q), isTrue);
    },
    skip: coin.isEmpty,
  );
}
