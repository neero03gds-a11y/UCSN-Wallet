import 'dart:convert';
import 'dart:io';
import 'package:ucsn_ws03_lab/ucsn_lab/ws03/vault.dart';

// Every transferred key belongs to a disposable, offline CI wallet.
const _password = 'WS03 public portability fixture';

Future<Map<String, dynamic>> transferTrial({
  required Directory profile,
  required String phase,
  Map<String, dynamic>? incoming,
}) async {
  final (initial, outgoing) = switch (phase) {
    'create' => (1, 1),
    'ios' => (1, 0),
    'return' => (0, 0),
    _ => throw ArgumentError('Unknown transfer phase'),
  };
  final store = VaultFile(File('${profile.path}/vault.v1'));
  final s = phase == 'create'
      ? await VaultSession.create(store, _password)
      : await VaultSession.open(
          store,
          _password,
          backup: incoming!['backup'] as String,
        );
  try {
    if (phase == 'create') await s.addWallet();
    if (s.selected != initial ||
        s.addresses.toSet().length != 2 ||
        s.addresses.length != 2) {
      throw StateError('Initial selection or wallet list mismatch');
    }
    await s.select(outgoing);
  } finally {
    s.close();
  }
  final opened = await VaultSession.open(store, _password);
  try {
    if (opened.selected != outgoing) throw StateError('Reopen lost selection');
    final proofs = <String>[];
    for (var index = 0; index < 2; index++) {
      await opened.select(index);
      final nonce = List.generate(32, (n) => n + index);
      final proof = await opened.signChallenge(nonce);
      if (!await VaultSession.verify(opened.address, nonce, proof) ||
          await VaultSession.verify(
            opened.addresses[1 - index],
            nonce,
            proof,
          )) {
        throw StateError('Signing identity mismatch');
      }
      proofs.add(base64.encode(proof.bytes));
    }
    await opened.select(outgoing);
    final public = {'addresses': opened.addresses, 'proofs': proofs};
    if (incoming != null &&
        (jsonEncode(incoming['addresses']) != jsonEncode(opened.addresses) ||
            jsonEncode(incoming['proofs']) != jsonEncode(proofs))) {
      throw StateError('Source and restored signing identities differ');
    }
    return {
      ...public,
      'selected': opened.selected,
      if (phase != 'return') 'backup': await opened.backup(),
    };
  } finally {
    opened.close();
  }
}
