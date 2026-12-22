import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ucsn_lab/ws03/payment_route.dart';
import '../lib/ucsn_lab/ws03/s05.dart';

void main() {
  final net = 'aa' * 32, tip = 'ee' * 32;
  Json node(int n) => {
    'host': '127.0.0.1',
    'port': n,
    'network': net,
    'member': n.toRadixString(16).padLeft(64, '0'),
  };
  Json info({int height = 1, String? prev}) => {
    'network': net,
    'height': height,
    'producer': 0,
    'prev': prev ?? tip,
  };
  test(
    'QR round trip, legacy address, and rejection of arbitrary endpoint fields',
    () {
      final address = 'ws03-local-${base64Url.encode(List.filled(32, 7))}';
      final peer = S05Peer.fromJson(node(2));
      final qr = receivingUri(address, peer);
      expect(readReceivingAddress(qr), (
        address: address,
        network: net,
        member: peer.member,
        atoms: null,
        request: null,
        signature: null,
      ));
      expect(readReceivingAddress(address).member, isNull);
      final priced = receivingUri(address, peer, atoms: 1000000);
      expect(readReceivingAddress(priced).atoms, 1000000);
      for (final suffix in [
        '',
        '0',
        '-1',
        '1.2',
        '01',
        '9223372036854775808',
        '1&atoms=2',
      ]) {
        expect(
          () => readReceivingAddress('$qr&atoms=$suffix'),
          throwsFormatException,
        );
      }
      expect(
        () => readReceivingAddress('$qr&host=remote'),
        throwsFormatException,
      );
    },
  );
  test(
    'recent signed state wins over recipient preference and conflicting tips stop selection',
    () async {
      final directory = {
        ...node(1),
        'payment_peers': [node(2)],
      };
      final peer = await selectPaymentPeer(
        directory,
        preferredMember: node(1)['member'],
        probe: (p) async => info(height: p.port),
      );
      expect(peer.port, 2);
      await expectLater(
        selectPaymentPeer(directory, probe: (p) async => info(prev: p.member)),
        throwsStateError,
      );
    },
  );
  test(
    'regional shortlist, optional receiver hint and fallback beyond dead local seeds',
    () async {
      final entries = [
        for (var i = 2; i < 22; i++)
          {
            ...node(i),
            'area': i == 21 ? [-34, 151] : [48, 19],
          },
      ];
      final directory = {...node(1), 'payment_peers': entries};
      final contacted = <int>[];
      final peer = await selectPaymentPeer(
        directory,
        area: readArea([-34, 151]),
        preferredMember: node(21)['member'],
        probe: (p) async {
          contacted.add(p.port);
          return info();
        },
      );
      expect(contacted, contains(21));
      expect(peer.port, 21);
      final fallback = await selectPaymentPeer(
        directory,
        probe: (p) async {
          if (p.port != 20) throw StateError('offline');
          return info();
        },
      );
      expect(fallback.port, 20);
    },
  );
}
