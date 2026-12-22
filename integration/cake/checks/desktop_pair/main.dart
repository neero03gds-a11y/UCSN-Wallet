import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'ucsn_lab/ws03/account.dart';
import 'ucsn_lab/ws03/account_panel.dart';
import 'ucsn_lab/ws03/economy.dart';
import 'ucsn_lab/ws03/key_page.dart';
import 'ucsn_lab/ws03/payment_route.dart';
import 'ucsn_lab/ws03/s05.dart';
import 'ucsn_lab/ws03/send_panel.dart';
import 'ucsn_lab/ws03/vault.dart';

void check(bool valid, String reason) {
  if (!valid) throw StateError(reason);
}

Widget qr(String code, String label) => QrImageView(
  data: code,
  semanticsLabel: label,
  backgroundColor: Colors.white,
  size: 290,
  padding: const EdgeInsets.all(24),
);

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  final trial =
      Platform.environment['UCSN_PAIR_TEST'] == '1' ||
      (args.length == 1 && args.single == '--pair-test');
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UCSN • S05 teszttárca',
      theme: ThemeData(colorSchemeSeed: const Color(0xff136969)),
      home: trial ? const PairScreen() : const UcsnKeyPage(addressQr: qr),
    ),
  );
}

// Only a new throwaway session can participate in this fixed two-payment test.
// No imported vault or persistent wallet is ever opened by the pair runner.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});
  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  final mac = Platform.isMacOS;
  VaultSession? session;
  S05Peer? peer;
  String status = 'Új helyi tesztazonosító készül…';
  String? sent, received;
  int? balance;
  bool done = false;
  late Directory folder;

  @override
  void initState() {
    super.initState();
    run().catchError((Object error) {
      if (mounted)
        setState(() => status = 'A próba megállt • ${error.runtimeType}');
      if (session != null)
        write('failed', {'error': error.runtimeType.toString()});
    });
  }

  void write(String name, Json data) {
    final path = '${folder.path}/$name.json';
    File('$path.part').writeAsStringSync(jsonEncode(data), flush: true);
    File('$path.part').renameSync(path);
  }

  Future<String> exchange(String code) async {
    final p = peer!;
    final socket = await Socket.connect(
      p.host,
      p.port,
      timeout: const Duration(seconds: 8),
    );
    try {
      socket.writeln(
        jsonEncode({'op': 'trial-qr', 'network': p.network, 'code': code}),
      );
      await socket.flush();
      final response = await utf8.decoder
          .bind(socket)
          .transform(const LineSplitter())
          .first
          .timeout(const Duration(seconds: 100));
      return jsonDecode(response)['code'] as String;
    } finally {
      socket.destroy();
    }
  }

  Future<void> run() async {
    final base = await getApplicationSupportDirectory();
    folder = await Directory('${base.path}/s05-pair').create(recursive: true);
    final tmp = await Directory.systemTemp.createTemp('ucsn-s05-');
    final rng = Random.secure();
    final password = base64Url.encode(
      List.generate(32, (_) => rng.nextInt(256)),
    );
    final vault = await VaultSession.create(
      VaultFile(File('${tmp.path}/trial')),
      password,
    );
    session = vault;
    final owner = publicHex(vault.address);
    write('ready', {'owner': owner, 'os': Platform.operatingSystem});
    setState(() => status = 'Várakozás a helyi S05 teszthálózatra…');
    final config = File('${folder.path}/$owner.json');
    while (!await config.exists()) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    final data = jsonDecode(await config.readAsString()) as Json;
    final endpoint = S05Peer.fromJson(data['profile']);
    peer = endpoint;
    final other = data['partner'] as String;
    final keys = endpoint.binding![4]['owners'] as List;
    final ip = InternetAddress(endpoint.host);
    check(
      ip.type == InternetAddressType.IPv4 &&
          ip.rawAddress[0] == 192 &&
          ip.rawAddress[1] == 168 &&
          keys.length == 5 &&
          keys[mac ? 3 : 4] == owner &&
          keys[mac ? 4 : 3] == other &&
          other != owner,
      'test roster',
    );
    final opening = await endpoint.balance(vault.address);
    check(
      opening['confirmed'] == (mac ? 5000000 : 0) && opening['height'] == 0,
      'fresh genesis',
    );
    await vault.saveRoutes(null, endpoint.profile);
    final incoming = mac ? 100000 : 1000000;
    final outgoing = mac ? 1000000 : 100000;
    final bill = ReceiveRequest.issue(
      vault.address,
      endpoint,
      incoming,
      opening,
    );
    setState(
      () => status = 'Aláírt fizetési kérelmek cseréje a helyi hálózaton…',
    );
    final target = readReceivingAddress(
      await exchange(await vault.signReceiveRequest(bill)),
    );
    final request = target.request!;
    await request.verify(target.signature!);
    check(
      publicHex(target.address) == other &&
          request.network == endpoint.network &&
          request.atoms == outgoing &&
          request.durable,
      'payment request',
    );
    Future<void> receive() async {
      final deadline = DateTime.now().add(const Duration(minutes: 2));
      while (DateTime.now().isBefore(deadline)) {
        final n = await incomingNotice(
          endpoint,
          vault.address,
          0,
          waitMs: 0,
          requestId: bill.id,
          requestAtoms: incoming,
        );
        if (n['status'] == 'finalized') {
          check(
            bill.matches(n) && publicHex(n['sender']) == other,
            'recipient proof',
          );
          setState(() => received = n['payment'] as String);
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      throw TimeoutException('incoming payment');
    }

    if (!mac) await receive();
    final quote = request.bind(
      await endpoint.quote(vault.address, target.address, outgoing),
    );
    check(quote.total == (mac ? 1005005 : 100505), 'unexpected debit');
    final tx = await vault.signPayment(endpoint, quote);
    await vault.saveTransfer(null, tx);
    var result = await tx.checkedReceipt(submit: true);
    for (int i = 0; i < 180 && result['status'] == 'pending'; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      result = await tx.checkedReceipt();
    }
    check(result['status'] == 'finalized', 'missing proof');
    setState(() => sent = result['payment'] as String);
    if (mac) await receive();
    final funds = await endpoint.balance(vault.address);
    final page = await endpoint.history(vault.address, outgoing: false);
    check(
      !page['more'] &&
          (page['receipts'] as List).single['payment'] == received &&
          funds['pending_incoming'] == 0 &&
          funds['reserved'] == 0 &&
          funds['height'] == 2 &&
          funds['confirmed'] == (mac ? 4094995 : 899495),
      'ledger convergence',
    );
    setState(() {
      done = true;
      status = 'Mindkét fizetés végleges';
      balance = funds['confirmed'] as int;
    });
    await WidgetsBinding.instance.endOfFrame;
    write('result', {
      'os': Platform.operatingSystem,
      'owner': owner,
      'network': endpoint.network,
      'sent': result,
      'received': received,
      'balance': balance,
      'checkpoint': funds['checkpoint'],
      'height': funds['height'],
    });
  }

  @override
  void dispose() {
    session?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = session;
    return Scaffold(
      appBar: AppBar(title: const Text('UCSN  /  S05  •  TESZTÜZEM')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mac ? 'Mac · helyi próbatárca' : 'Windows · helyi próbatárca',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(status, style: Theme.of(context).textTheme.titleLarge),
                if (balance != null)
                  Text('Egyenleg a próba végén: $balance tesztatom'),
                const SizedBox(height: 12),
                const Text(
                  'A próbaazonosító csak ebben a munkamenetben használható. Bezáráskor a hozzáférés megszűnik.',
                ),
                const Divider(height: 32),
                if (v != null) SelectableText('Saját cím\n${v.address}'),
                if (sent != null) SelectableText('Kimenő fizetés\n$sent'),
                if (received != null)
                  SelectableText('Bejövő fizetés\n$received'),
                if (done && v != null) ...[
                  const Divider(height: 32),
                  AccountPanel(
                    v.address,
                    collapsible: true,
                    signRequest: v.signReceiveRequest,
                    buildQr: qr,
                  ),
                  ExpansionTile(
                    title: const Text('Küldés a teszthálózaton'),
                    children: [S05SendPanel(v)],
                  ),
                  ExpansionTile(
                    title: const Text('S05 kapcsolati profil'),
                    children: [SelectableText(jsonEncode(peer!.profile))],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
