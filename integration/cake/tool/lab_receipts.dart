// Test-only return path for the first transfer in the pinned Coin scenario.
// Public fixture keys cannot establish trust on a live network. Do not mount
// this verifier in the Cake UI or use it for arbitrary addresses or balances.
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:ucsn_cake_lab/ucsn_lab/payment.dart';

typedef _Map = Map<String, dynamic>;

// Coin hashes sorted compact JSON. This fixture uses only ASCII strings.
Object? _ordered(Object? value) {
  if (value is _Map) {
    return {for (final k in value.keys.toList()..sort()) k: _ordered(value[k])};
  }
  if (value is List) return value.map(_ordered).toList();
  return value;
}

String _encode(Object value) => jsonEncode(_ordered(value));
String _hash(Object value) =>
    sha256.convert(utf8.encode(_encode(value))).toString();

bool _validDecision(Object? cert, LabNetwork network, _Map command, int slot) {
  if (cert is! _Map ||
      cert['rank'] is! int ||
      cert['rank'] < 0 ||
      cert['token'] is! int ||
      cert['token'] <= 0 ||
      cert['collector'] is! int ||
      !const [0, 1, 2].contains(cert['collector'])) {
    return false;
  }
  final responses = cert['responses'];
  if (responses is! List || responses.length != 2) return false;
  final instance = {
    'wallet': command['wallet'],
    'slot': slot,
    'prev': command['prev'],
    'rank': cert['rank'],
    'token': cert['token'],
  };
  final expected = {
    ...instance,
    'protocol': 'L2-v1',
    'collector': cert['collector'],
    'command': command,
    'responses': responses,
  };
  if (_encode(cert) != _encode(expected)) return false;
  final voters = <int>{};
  for (final vote in responses) {
    if (vote is! _Map) return false;
    final src = vote['src'];
    if (src is! int || src < 0 || src > 2 || !voters.add(src)) return false;
    final body = {
      ...instance,
      'src': src,
      'dst': cert['collector'],
      'kind': 'resp',
      'members': [0, 1, 2],
      'phase': 'B',
      'value': [
        [true, _encode(command)],
      ],
    };
    final domain = ['ucsn-system-lab', 1, network.variant, network.genesis];
    final bytes = utf8.encode(_encode(['UCSN-L2-wire-v2', domain, body]));
    final key = utf8.encode('l2-test-replica-$src');
    final sig = Hmac(sha256, key).convert(bytes).toString();
    if (_encode(vote) != _encode({...body, 'sig': sig})) return false;
  }
  return true;
}

/// Require a complete chain anchored in our own local quote and opening state.
/// Unverified input never alters the journal. Repeated delivery is idempotent.
bool applyLabReceipts(PaymentLab lab, Object? chain) {
  if (chain is! List || chain.length != 3 || lab.history.length != 1)
    return false;
  final entry = lab.history.single;
  final quote = entry.quote;
  if (entry.id != 2 || entry.proof.network != lab.network) return false;
  final sender = quote.sender;
  final recipient = quote.recipient;
  final credited = entry.phase == Phase.credited;
  final opening = BigInt.from(90000000);
  if (lab.settled(sender) != (credited ? opening - quote.total : opening) ||
      lab.settled(recipient) != (credited ? opening + quote.amount : opening))
    return false;
  final request = jsonDecode(entry.proof.request) as _Map;
  final rate = request.remove('bps');
  var ref = 'l2ref:v1:${_hash(["UCSN-L2-request-v1", request])}:$rate';
  String initial(Account a) => _hash(['h3-genesis', a.labId, opening.toInt()]);
  var prev = initial(sender);
  for (final (i, kind) in ['hold', 'debit', 'credit'].indexed) {
    final account = kind == 'credit' ? recipient : sender;
    final slot = kind == 'debit' ? 2 : 1;
    final command = {
      'wallet': account.labId,
      'tx': entry.id,
      'kind': kind,
      'amount': quote.amount.toInt(),
      'fee': kind == 'credit' ? 0 : quote.fee.toInt(),
      'ops': 0,
      'prev': kind == 'credit' ? initial(recipient) : prev,
      'proof': ref,
    };
    if (!_validDecision(chain[i], lab.network, command, slot)) return false;
    prev = _hash([prev, slot, command]);
    ref =
        'l2ref:v1:${_hash(["UCSN-L2-decision-v1", account.labId, slot, command])}';
  }
  lab.replay(entry.id, Phase.credited);
  return true;
}
