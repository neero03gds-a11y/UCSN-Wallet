import 'dart:async';
import 'dart:io';
import 'economy.dart';
import 's05.dart';

bool interrupted(Object error) =>
    error is SocketException || error is TimeoutException;

/// Only idempotent reads may use this helper. Never race submissions or signatures.
class ReadRoutes {
  ReadRoutes(this.anchor, this.directory);
  final S05Peer anchor;
  final Json directory;
  S05Peer? _last;

  Future<List<S05Peer>> _peers() async {
    if (directory['network'] != anchor.network)
      throw const FormatException('Foreign network');
    final peers = directory['payment_peers'] ?? [];
    if (peers is! List || peers.length > 128)
      throw const FormatException('Invalid directory');
    final found = <(String, int, String), S05Peer>{};
    void add(S05Peer p) =>
        found.putIfAbsent((p.host, p.port, p.member), () => p);
    if (_last != null) add(_last!);
    add(anchor);
    final trusted = await anchor.trustedVoters();
    for (final item in [directory, ...peers]) {
      if (item is! Json ||
          item['network'] != anchor.network ||
          (item['member'] != anchor.member &&
              !trusted.contains(item['member'])))
        continue;
      add(S05Peer.fromJson({...item, 'binding': anchor.binding}));
    }
    return found.values.toList();
  }

  /// A slow primary retains its full response window. At most one extra
  /// request is in flight, and a late reply cannot mutate the UI.
  Future<T> read<T>(
    Future<T> Function(S05Peer) query, {
    Duration grace = const Duration(milliseconds: 900),
  }) async {
    final peers = await _peers();
    for (var i = 0; i < peers.length; i += 2) {
      final result = Completer<T>();
      Timer? timer;
      var active = 0, started = 0;
      final count = i + 1 < peers.length ? 2 : 1;
      Future<void> start() async {
        if (result.isCompleted || started >= count) return;
        final p = peers[i + started++];
        active++;
        try {
          final value = await query(p);
          if (!result.isCompleted) {
            _last = p;
            result.complete(value);
          }
        } catch (e, s) {
          if (result.isCompleted) return;
          if (!interrupted(e) || (started == count && active == 1)) {
            result.completeError(e, s);
          } else if (started < count) {
            timer?.cancel();
            unawaited(start());
          }
        } finally {
          active--;
        }
      }

      if (count == 2) timer = Timer(grace, start);
      unawaited(start());
      try {
        return await result.future;
      } catch (e) {
        if (!interrupted(e) || i + 2 >= peers.length) rethrow;
      } finally {
        timer?.cancel();
      }
    }
    throw const SocketException('No reachable node');
  }

  Future<Json> receipt(SignedTransfer transfer) async {
    if (anchor.network != transfer.peer.network)
      throw const FormatException('Foreign payment');
    final result = await read((p) => transfer.checkedReceipt(via: p));
    // A recovering node may be reachable but still behind the payment height.
    // Prefer a different known route for the next poll, keeping the prior hold.
    if (result['status'] == 'unknown' || result['status'] == 'pending') {
      final peers = await _peers();
      if (peers.length > 1) _last = peers[1];
    }
    return result;
  }
}

// Four short reads cover normal LAN settlement before backing off under load.
Duration receiptDelay(int attempt) {
  const ms = [95, 95, 95, 95, 150, 250, 450, 750, 1200, 1800, 2500];
  return Duration(milliseconds: ms[attempt.clamp(0, ms.length - 1)]);
}

/// Never equate a transport timeout with non-inclusion. Keep the signed outbox.
Future<Json> waitForReceipt(
  SignedTransfer tx,
  ReadRoutes routes, {
  Json? initial,
  Duration budget = const Duration(seconds: 45),
  bool Function()? active,
  void Function(Json)? progress,
  Future<bool> Function()? covered,
}) async {
  final watch = Stopwatch()..start();
  Json? last = initial;
  bool running() => (active?.call() ?? true) && watch.elapsed < budget;
  for (var i = 0; running(); i++) {
    if (last?['status'] == 'finalized' || last?['status'] == 'not-included')
      return last!;
    if (i > 0 || initial != null) await Future<void>.delayed(receiptDelay(i));
    if (!running()) break;
    try {
      Json data;
      try {
        data = await routes.receipt(tx).timeout(budget - watch.elapsed);
      } on StateError {
        if (covered == null) rethrow;
        if (await covered()) break;
        continue;
      }
      if (!(active?.call() ?? true)) break;
      final status = data['status'];
      if (covered != null &&
          (status == 'unknown' || status == 'not-included') &&
          await covered())
        break;
      if (status == 'unknown' && last?['status'] == 'pending') continue;
      last = data;
      progress?.call(data);
      if (status == 'finalized' || status == 'not-included') return data;
    } catch (e) {
      if (!interrupted(e)) rethrow;
    }
  }
  if (last != null) return last;
  throw TimeoutException('Payment unresolved');
}
