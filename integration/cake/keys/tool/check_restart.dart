import 'dart:convert';
import 'dart:io';
import '../lib/ucsn_lab/ws03/vault.dart';

// Fresh profiles and a lab-only password. Child output contains public data only.
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    final root = await Directory.systemTemp.createTemp('ws03-restart-');
    try {
      Future<String> run(String mode, String profile) async {
        final result = await Process.run(Platform.resolvedExecutable, [
          Platform.script.toFilePath(),
          mode,
          '${root.path}/$profile',
          '${root.path}/backup',
        ]);
        if (result.exitCode != 0)
          throw StateError('Child process failed: $mode');
        return result.stdout as String;
      }

      final first = await run('create', 'original');
      if (first != await run('open', 'original') ||
          first != await run('restore', 'restored')) {
        throw StateError('Wallet list, selection or signature changed');
      }
      stdout.writeln('WS03 restart and recovery passed in three processes.');
    } finally {
      await root.delete(recursive: true);
    }
    return;
  }
  final store = VaultFile(File('${args[1]}/vault'));
  final backup = File(args[2]);
  const password = 'WS03 local restart fixture';
  final session = switch (args[0]) {
    'create' => await VaultSession.create(store, password),
    'open' => await VaultSession.open(store, password),
    'restore' => await VaultSession.open(
      store,
      password,
      backup: await backup.readAsString(),
    ),
    _ => throw ArgumentError('Unknown mode'),
  };
  try {
    if (args[0] == 'create') {
      await session.addWallet();
      await backup.writeAsString(await session.backup());
    }
    final nonce = List.generate(32, (i) => i);
    final sig = await session.signChallenge(nonce);
    if (session.addresses.toSet().length != 2 ||
        session.selected != 1 ||
        !await VaultSession.verify(session.address, nonce, sig)) {
      throw StateError('Wrong signing identity');
    }
    stdout.write(
      jsonEncode([
        session.addresses,
        session.address,
        base64.encode(sig.bytes),
      ]),
    );
  } finally {
    session.close();
  }
}
