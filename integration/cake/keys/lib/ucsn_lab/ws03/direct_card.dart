import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 's05.dart';
import 'vault.dart';

/// The peer can only disclose its own already-published card. The node independently proves the current version and ratings.
const directDomain = 'UCSN-WS06-owner-card-v1';

Future<Json> _read(Socket socket) async {
  final bytes = <int>[];
  await for (final chunk in socket) {
    final end = chunk.indexOf(10);
    bytes.addAll(end < 0 ? chunk : chunk.take(end));
    if (bytes.length > 24576)
      throw const FormatException('Card frame too large');
    if (end >= 0) return jsonDecode(utf8.decode(bytes)) as Json;
  }
  throw const FormatException('Incomplete card frame');
}

class WalletCardHost {
  WalletCardHost._(this.socket);
  final ServerSocket socket;
  final Set<Socket> clients = {};
  bool closed = false;
  static Future<WalletCardHost> start(
    InternetAddress bind,
    VaultSession vault,
    Json q,
  ) async {
    final address = vault.address;
    final target = publicHex(address);
    final network = q['network'] as String;
    final view = q['profile'] as Json;
    if (q['target'] != target ||
        view['card'] == null ||
        view['version'] != view['latest'])
      throw StateError('Current public card required');
    final host = WalletCardHost._(await ServerSocket.bind(bind, 0));
    host.socket.listen((client) async {
      if (host.closed || host.clients.length >= 4) {
        client.destroy();
        return;
      }
      host.clients.add(client);
      try {
        final request = await _read(client).timeout(const Duration(seconds: 3));
        if (request['network'] != network || request['target'] != target)
          return;
        final nonce = request['nonce'] as String;
        unhex(nonce, 16);
        final data = {
          'network': network,
          'target': target,
          'version': view['version'],
          'card': view['card'],
          'nonce': nonce,
        };
        final sig = await vault.signCardReply(address, data);
        if (host.closed) return;
        client.add([
          ...canonical({'data': data, 'sig': sig}),
          10,
        ]);
        await client.flush().timeout(const Duration(seconds: 3));
      } on Exception {
        /* A closed vault, timeout or malformed request ends this connection. */
      } on StateError {
        /* The active wallet changed. */
      } finally {
        host.clients.remove(client);
        client.destroy();
      }
    });
    return host;
  }

  Future<void> close() async {
    closed = true;
    for (final socket in clients.toList()) {
      socket.destroy();
    }
    await socket.close();
  }
}

Future<bool> matchesOwner(String endpoint, Json q) async {
  final peer = Uri.parse('tcp://$endpoint');
  final socket = await Socket.connect(
    peer.host,
    peer.port,
    timeout: const Duration(seconds: 3),
  );
  try {
    final random = Random.secure(),
        nonce = hex(List.generate(16, (_) => random.nextInt(256)));
    final target = q['target'] as String;
    socket.add([
      ...canonical({'network': q['network'], 'target': target, 'nonce': nonce}),
      10,
    ]);
    await socket.flush().timeout(const Duration(seconds: 3));
    final reply = await _read(socket).timeout(const Duration(seconds: 3));
    final expected = {
      'network': q['network'],
      'target': target,
      'nonce': nonce,
      'version': q['profile']['version'],
      'card': q['profile']['card'],
    };
    if (base64.encode(canonical(reply['data'])) !=
        base64.encode(canonical(expected)))
      return false;
    return Ed25519().verify(
      canonical([directDomain, expected]),
      signature: Signature(
        unhex(reply['sig'], 64),
        publicKey: SimplePublicKey(
          unhex(target, 32),
          type: KeyPairType.ed25519,
        ),
      ),
    );
  } finally {
    socket.destroy();
  }
}
