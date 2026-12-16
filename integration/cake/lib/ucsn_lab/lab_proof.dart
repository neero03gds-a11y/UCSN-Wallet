part of 'payment.dart';

/// Public test vectors only. No private key, seed or live network is accepted.
/// identity(scenario.json, variant) at UCSN-Coin f03b5940.
enum LabNetwork {
  r2v1(
    'r2_v1',
    'R2-P9 v1',
    '2c635948bd8fdba1fc24865f34ebde6393193213ea5139ac60d35b44bca7d238',
  ),
  r2v2(
    'r2_v2',
    'R2-P9 v2',
    'ba6ac258ee25bbe5f2cce8485e07e27ae674af56b891f9a2927a7cfcef458d4e',
  ),
  dag2(
    'dag2',
    'DAG-2',
    '89e3d333b6abe941f9b8fe82cc74315ce6785abad5ce1db35d52b5ba0ac55d1b',
  );

  const LabNetwork(this.variant, this.label, this.genesis);
  final String variant;
  final String label;
  final String genesis;

  String get _domain => jsonEncode(['ucsn-system-lab', 1, variant, genesis]);
}

/// Only PaymentLab.approve constructs this envelope. Coin uses a shared
/// public HMAC fixture for each numbered account. It proves no ownership.
final class LabProof {
  LabProof._(this.network, this.request, this.tag);
  final LabNetwork network;
  final String request;
  final String tag;
  String get packet => '{"request":$request,"signature":"$tag"}';

  static LabProof _approved(LabNetwork network, int id, Quote q) {
    if (q.operatingFee != BigInt.zero) {
      throw StateError('The pinned Coin scenario supports ops=0 only');
    }
    // Sorted, compact JSON like h3_wallet_replica.encode. BigInt.toString
    // preserves integer atoms beyond int64. All interpolated fields are integers.
    final request =
        '{"amount":${q.amount},"bps":${q.bps},'
        '"destination":${q.recipient.labId},"fee":${q.fee},'
        '"ops":0,"source":${q.sender.labId},"tx":$id}';
    final body = '["UCSN-payment-v2",${network._domain},$request]';
    final fixture = utf8.encode('l2-test-owner-${q.sender.labId}');
    final tag = Hmac(sha256, fixture).convert(utf8.encode(body)).toString();
    return LabProof._(network, request, tag);
  }
}
