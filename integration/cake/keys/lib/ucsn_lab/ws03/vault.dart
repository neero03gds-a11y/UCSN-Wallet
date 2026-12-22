import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 's05.dart';

const _format = 'UCSN-WS03-v1';
const _maxWallets = 64;
const _maxEnvelope = 8192;
final _cipher = AesGcm.with256bits();
final _signer = Ed25519();

Uint8List _random(int length) {
  final rng = Random.secure();
  return Uint8List.fromList(List.generate(length, (_) => rng.nextInt(256)));
}

Future<SecretKey> _derive(String password, List<int> salt) async {
  final bytes = await Isolate.run(() async {
    final algorithm = Argon2id(
      parallelism: 1,
      memory: 19456,
      iterations: 2,
      hashLength: 32,
    );
    final key = await algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return Uint8List.fromList(await key.extractBytes());
  });
  return SecretKeyData(bytes, overwriteWhenDestroyed: true);
}

List<int> _challenge(List<int> nonce) {
  if (nonce.length != 32) throw ArgumentError('32-byte challenge required');
  return [...utf8.encode('UCSN/WS03/local-proof/v1\u0000'), ...nonce];
}

String _address(SimplePublicKey key) =>
    'ws03-local-${base64Url.encode(key.bytes)}';

/// All mutations use a compare-and-swap on the entire encrypted snapshot.
/// The UI isolate serializes local writers; the OS lock coordinates processes.
class VaultFile {
  VaultFile(this.file, {this.maxBytes = _maxEnvelope});
  final int maxBytes;
  final File file;
  static Future<void> _writers = Future.value();

  Future<String?> read() async {
    if (!await file.exists()) return null;
    if (await file.length() > maxBytes) throw const FormatException('Size');
    return file.readAsString();
  }

  Future<void> replace(String? expected, String next) {
    if (utf8.encode(next).length > maxBytes)
      throw const FormatException('Size');
    final result = _writers.then((_) async {
      await file.parent.create(recursive: true);
      final handle = await File(
        '${file.path}.lock',
      ).open(mode: FileMode.append);
      try {
        await handle.lock(FileLock.blockingExclusive);
        if (await read() != expected) throw StateError('Vault changed; reopen');
        final temp = await file.parent.createTemp('.ws03-');
        try {
          final pending = File('${temp.path}/pending');
          await pending.writeAsString(next, flush: true);
          await pending.rename(file.path);
        } finally {
          await temp.delete(recursive: true);
        }
      } finally {
        await handle.close();
      }
    });
    _writers = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

class _Envelope {
  _Envelope(this.salt, this.box);
  final List<int> salt;
  final SecretBox box;

  static _Envelope parse(String text) {
    if (text.length > _maxEnvelope) throw const FormatException('Size');
    final fields = text.split('.');
    if (fields.length != 3 || fields.first != _format)
      throw const FormatException('Version');
    final salt = base64Url.decode(fields[1]);
    final payload = base64Url.decode(fields[2]);
    if (salt.length != 16 ||
        payload.length < 29 ||
        base64Url.encode(salt) != fields[1] ||
        base64Url.encode(payload) != fields[2]) {
      throw const FormatException('Invalid envelope');
    }
    return _Envelope(
      salt,
      SecretBox.fromConcatenation(payload, nonceLength: 12, macLength: 16),
    );
  }
}

class VaultSession {
  VaultSession._(
    this.store,
    this._key,
    this._salt,
    this._snapshot,
    this._addressesList,
    this._selected,
  );
  final VaultFile store;
  final SecretKey _key;
  final List<int> _salt;
  String _snapshot;
  List<String> _addressesList;
  int _selected;
  List<String> get addresses => _addressesList;
  int get selected => _selected;
  String get address => addresses[selected];

  static Future<VaultSession> create(VaultFile store, String password) async {
    if (password.runes.length < 12)
      throw const FormatException('Passphrase too short');
    final salt = _random(16);
    final key = await _derive(password, salt);
    final s = VaultSession._(store, key, salt, '', const [], 0);
    try {
      final seed = _random(32);
      try {
        await s._write(null, [seed], 0);
      } finally {
        seed.fillRange(0, seed.length, 0);
      }
      return s;
    } catch (_) {
      s.close();
      rethrow;
    }
  }

  /// Restore is create-only. Authenticating and validating all seeds precedes publication.
  static Future<VaultSession> open(
    VaultFile store,
    String password, {
    String? backup,
  }) async {
    final text = backup ?? await store.read();
    if (text == null) throw StateError('Missing vault');
    final envelope = _Envelope.parse(text);
    final key = await _derive(password, envelope.salt);
    return _openSnapshot(store, text, envelope, key, restore: backup != null);
  }

  String get deviceKeyId => 'ucsn.ws03.device.v1.${base64Url.encode(_salt)}';

  Future<void> enrollDevice(Future<void> Function(String, String) write) async {
    await backup();
    await write(deviceKeyId, base64Url.encode(await _key.extractBytes()));
  }

  static Future<VaultSession?> openOnDevice(
    VaultFile store,
    Future<String?> Function(String) read,
  ) async {
    final text = await store.read();
    if (text == null) throw StateError('Missing vault');
    final envelope = _Envelope.parse(text);
    final encoded = await read(
      'ucsn.ws03.device.v1.${base64Url.encode(envelope.salt)}',
    );
    if (encoded == null) return null;
    final bytes = base64Url.decode(encoded);
    if (bytes.length != 32) throw const FormatException('Device key');
    final key = SecretKeyData(bytes, overwriteWhenDestroyed: true);
    return _openSnapshot(store, text, envelope, key);
  }

  static Future<VaultSession> _openSnapshot(
    VaultFile store,
    String text,
    _Envelope envelope,
    SecretKey key, {
    bool restore = false,
  }) async {
    final s = VaultSession._(store, key, envelope.salt, text, const [], 0);
    try {
      await s._withSeeds(text, (seeds, index) async {
        s._addressesList = await _addresses(seeds);
        s._selected = index;
      });
      if (restore) await store.replace(null, text);
      return s;
    } catch (_) {
      s.close();
      rethrow;
    }
  }

  static Future<List<String>> _addresses(List<List<int>> seeds) async {
    final list = <String>[];
    for (final seed in seeds) {
      final pair = await _signer.newKeyPairFromSeed(seed);
      try {
        list.add(_address(await pair.extractPublicKey()));
      } finally {
        pair.destroy();
      }
    }
    if (list.toSet().length != list.length)
      throw const FormatException('Duplicate wallet');
    return List.unmodifiable(list);
  }

  // Compact authenticated plaintext: selected index, then consecutive 32-byte seeds.
  Future<T> _withSeeds<T>(
    String snapshot,
    Future<T> Function(List<List<int>>, int) action,
  ) async {
    final box = _Envelope.parse(snapshot).box;
    final bytes = await _cipher.decrypt(
      box,
      secretKey: _key,
      aad: utf8.encode(_format),
    );
    final plain = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    try {
      if (plain.length < 33 ||
          plain.length > 1 + 32 * _maxWallets ||
          (plain.length - 1) % 32 != 0 ||
          plain.first >= (plain.length - 1) ~/ 32) {
        throw const FormatException('Wallet list');
      }
      return await action([
        for (var i = 1; i < plain.length; i += 32)
          Uint8List.sublistView(plain, i, i + 32),
      ], plain.first);
    } finally {
      plain.fillRange(0, plain.length, 0);
    }
  }

  Future<void> _write(
    String? previous,
    List<List<int>> seeds,
    int index,
  ) async {
    final ids = await _addresses(seeds);
    final plain = Uint8List(1 + seeds.length * 32)..[0] = index;
    for (var i = 0; i < seeds.length; i++) {
      plain.setAll(1 + i * 32, seeds[i]);
    }
    late final SecretBox box;
    try {
      box = await _cipher.encrypt(
        plain,
        secretKey: _key,
        aad: utf8.encode(_format),
      );
    } finally {
      plain.fillRange(0, plain.length, 0);
    }
    final next =
        '$_format.${base64Url.encode(_salt)}.${base64Url.encode(box.concatenation())}';
    await store.replace(previous, next);
    _snapshot = next;
    _addressesList = ids;
    _selected = index;
  }

  Future<void> addWallet() async {
    final previous = _snapshot;
    await _withSeeds(previous, (seeds, _) async {
      if (seeds.length >= _maxWallets) throw StateError('Vault full');
      final seed = _random(32);
      try {
        await _write(previous, [...seeds, seed], seeds.length);
      } finally {
        seed.fillRange(0, seed.length, 0);
      }
    });
  }

  Future<void> select(int index) async {
    final previous = _snapshot;
    await _withSeeds(previous, (seeds, _) async {
      RangeError.checkValidIndex(index, seeds);
      await _write(previous, seeds, index);
    });
  }

  Future<String> backup() async {
    if (_key.isDestroyed || await store.read() != _snapshot)
      throw StateError('Reopen vault');
    return _snapshot;
  }

  Future<Signature> signChallenge(List<int> nonce) async {
    return _sign(_challenge(nonce), address);
  }

  Future<String> signReceiveRequest(ReceiveRequest request) async => request
      .uri(hex((await _sign(request.signingBytes, request.address)).bytes));

  Future<Json> signShopRequest(S05Peer peer, ShopRequest request) async {
    if (address != request.order.recipient)
      throw StateError('Wrong shop wallet');
    await request.order.checkFresh(peer);
    final sig = await _sign(request.signingBytes, request.order.recipient);
    return {...request.body, 'signature': hex(sig.bytes)};
  }

  Future<String> approveSharedRequest(S05Peer peer, S05Order order) async {
    if (!order.shared || address != order.recipient)
      throw StateError('Wrong request recipient');
    await order.checkFresh(peer);
    return hex(
      (await _sign(order.recipientSigningBytes, order.recipient)).bytes,
    );
  }

  Future<SignedTransfer> signPayment(
    S05Peer peer,
    S05Order order, {
    String? recipientSignature,
  }) async {
    if (order.sender != address) throw StateError('Wrong signing account');
    if (order.shared != (recipientSignature != null))
      throw StateError('Missing or unexpected recipient approval');
    if (recipientSignature != null)
      await order.checkRecipient(recipientSignature);
    await order.checkFresh(peer);
    final proof = await _sign(order.signingBytes, order.sender);
    return SignedTransfer(peer, order, hex(proof.bytes), recipientSignature);
  }

  Future<String> signCardReply(String owner, Json data) async {
    if (data['target'] != publicHex(owner)) throw StateError('Foreign card');
    return hex(
      (await _sign(canonical(['UCSN-WS06-owner-card-v1', data]), owner)).bytes,
    );
  }

  Future<Json> signCommunity(String owner, Json intent) async {
    if (intent['sender'] != publicHex(owner))
      throw StateError('Wrong WS06 signer');
    final sig = await _sign(
      canonical(['UCSN-S05-community-v1', intent]),
      owner,
    );
    return {'intent': intent, 'sig': hex(sig.bytes)};
  }

  VaultFile get _profileDraft => VaultFile(
    File('${store.file.path}.${publicHex(address)}.ws06-draft'),
    maxBytes: 32768,
  );
  List<int> get _draftDomain => utf8.encode('UCSN-WS06-draft-v1/$address');

  Future<(String?, Json?)> readProfileDraft() =>
      _readLocalJson(_profileDraft, _draftDomain);
  Future<String> saveProfileDraft(String? previous, Json draft) =>
      _saveLocalJson(_profileDraft, _draftDomain, previous, draft);

  // Journal the paired trial separately from the editable routing profile.
  VaultFile get _pairFile => VaultFile(
    File('${store.file.path}.${publicHex(address)}.pair'),
    maxBytes: 65536,
  );
  List<int> get _pairDomain => utf8.encode('UCSN-S05-pair-v1/$address');
  Future<(String?, Json?)> readPairState() =>
      _readLocalJson(_pairFile, _pairDomain);
  Future<String> savePairState(String? previous, Json state) =>
      _saveLocalJson(_pairFile, _pairDomain, previous, state);

  VaultFile get _routeFile => VaultFile(
    File('${store.file.path}.${publicHex(address)}.routes'),
    maxBytes: 262144,
  );
  List<int> get _routeDomain => utf8.encode('UCSN-S05-routes-v1/$address');
  Future<(String?, Json?)> readRoutes() =>
      _readLocalJson(_routeFile, _routeDomain);
  Future<String> saveRoutes(String? previous, Json routes) =>
      _saveLocalJson(_routeFile, _routeDomain, previous, routes);

  Future<(String?, Json?)> _readLocalJson(VaultFile file, List<int> aad) async {
    final raw = await file.read();
    if (raw == null) return (null, null);
    final box = SecretBox.fromConcatenation(
      base64Url.decode(raw),
      nonceLength: 12,
      macLength: 16,
    );
    final bytes = await _cipher.decrypt(box, secretKey: _key, aad: aad);
    return (raw, jsonDecode(utf8.decode(bytes)) as Json);
  }

  Future<String> _saveLocalJson(
    VaultFile file,
    List<int> aad,
    String? previous,
    Json draft,
  ) async {
    final box = await _cipher.encrypt(
      canonical(draft),
      secretKey: _key,
      aad: aad,
    );
    final raw = base64Url.encode(box.concatenation());
    await file.replace(previous, raw);
    return raw;
  }

  Future<Signature> _sign(List<int> message, String expectedAddress) async {
    final snapshot = await backup();
    return _withSeeds(snapshot, (seeds, index) async {
      final pair = await _signer.newKeyPairFromSeed(seeds[index]);
      try {
        if (_key.isDestroyed ||
            _address(await pair.extractPublicKey()) != expectedAddress) {
          throw StateError('Signing identity changed');
        }
        final proof = await _signer.sign(message, keyPair: pair);
        if (_key.isDestroyed) throw StateError('Vault locked');
        return proof;
      } finally {
        pair.destroy();
      }
    });
  }

  VaultFile get _outbox =>
      VaultFile(File('${store.file.path}.${publicHex(address)}.s05'));
  List<int> get _outboxDomain =>
      utf8.encode('UCSN-WS03-S05-outbox-v1/$address');

  Future<(String?, SignedTransfer?)> readTransfer() async {
    final raw = await _outbox.read();
    if (raw == null || raw.isEmpty) return (raw, null);
    final box = SecretBox.fromConcatenation(
      base64Url.decode(raw),
      nonceLength: 12,
      macLength: 16,
    );
    final plain = await _cipher.decrypt(
      box,
      secretKey: _key,
      aad: _outboxDomain,
    );
    final transfer = SignedTransfer.restore(
      jsonDecode(utf8.decode(plain)) as Json,
    );
    if (transfer.order.sender != address)
      throw const FormatException('Foreign outbox');
    return (raw, transfer);
  }

  Future<String> saveTransfer(
    String? previous,
    SignedTransfer? transfer,
  ) async {
    final file = _outbox;
    var next = '';
    if (transfer != null) {
      if (transfer.order.sender != address)
        throw StateError('Signing identity changed');
      final box = await _cipher.encrypt(
        canonical(transfer.stored),
        secretKey: _key,
        aad: _outboxDomain,
      );
      next = base64Url.encode(box.concatenation());
    }
    await file.replace(previous, next);
    return next;
  }

  static Future<bool> verify(
    String address,
    List<int> nonce,
    Signature proof,
  ) async =>
      _address(proof.publicKey as SimplePublicKey) == address &&
      await _signer.verify(_challenge(nonce), signature: proof);

  void close() => _key.destroy();
}
