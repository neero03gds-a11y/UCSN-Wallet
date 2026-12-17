import 's05.dart';

extension AccountQueries on S05Peer {
  Future<Json> balance(String address) async {
    final owner = publicHex(address);
    final data = await call('wallet-balance', {'owner': owner});
    if (data['network'] != network ||
        data['owner'] != owner ||
        data['version'] != 1 ||
        [
          'confirmed',
          'reserved',
          'available',
          'pending_incoming',
          'height',
        ].any((k) => data[k] is! int || data[k] < 0) ||
        data['confirmed'] - data['reserved'] != data['available']) {
      throw const FormatException('Invalid S05 wallet balance');
    }
    unhex(data['checkpoint'] as String, 32);
    return data;
  }

  Future<Json> history(
    String address, {
    required bool outgoing,
    Json? cursor,
    int limit = 20,
  }) async {
    final owner = publicHex(address);
    final role = outgoing ? 'sender' : 'recipient';
    final other = outgoing ? 'recipient' : 'sender';
    final data = await call(
      outgoing ? 'outgoing-transfers' : 'incoming-transfers',
      {role: owner, 'limit': limit, if (cursor != null) 'cursor': cursor},
    );
    final end = data['cursor'] as Json;
    final rows = data['receipts'] as List;
    final tip = data['height'] as int;
    int last = cursor?['height'] as int? ?? 0;
    if (data[role] != owner ||
        end['network'] != network ||
        end[role] != owner ||
        rows.length > limit ||
        data['more'] is! bool ||
        tip < last) {
      throw const FormatException('Invalid S05 history page');
    }
    unhex(data['checkpoint'] as String, 32);
    for (final row in rows.cast<Json>()) {
      for (final key in [other, 'payment', 'checkpoint', 'block']) {
        unhex(row[key] as String, 32);
      }
      if (row['status'] != 'finalized' ||
          row['height'] is! int ||
          row['height'] <= last ||
          row['height'] > tip ||
          row['amount'] is! int ||
          row['amount'] <= 0 ||
          [
            'commission',
            'operations',
            'debit',
          ].any((k) => row[k] is! int || row[k] < 0) ||
          BigInt.from(row['debit']) !=
              BigInt.from(row['amount']) +
                  BigInt.from(row['commission']) +
                  BigInt.from(row['operations'])) {
        throw const FormatException('Invalid finalized transfer');
      }
      last = row['height'] as int;
    }
    final more = data['more'] as bool;
    if ((more && rows.isEmpty) ||
        end['height'] != (more ? last : tip) ||
        end['checkpoint'] !=
            (more ? rows.last['checkpoint'] : data['checkpoint'])) {
      throw const FormatException('Invalid S05 history cursor');
    }
    return data;
  }
}
