import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'ucsn_lab/ws03/recovery.dart';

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

// This encrypted trial vault is separate from the user's manual wallets.
// Never erase it on close, even after both receipts have arrived.
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});
  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  final mac = Platform.isMacOS;
  VaultSession? session;
  S05Peer? peer;
  String status = 'A helyi próbatár megnyitásához add meg a tesztjelmondatot.';
  String? sent, received;
  int? balance;
  bool done = false;
  late Directory folder;

  final pass = TextEditingController();
  final confirmation = TextEditingController();
  bool busy = false;
  bool? exists;
  late VaultFile store;

  @override
  void initState() {
    super.initState();
    prepare();
  }

  Future<void> prepare() async {
    try {
      final base = await getApplicationSupportDirectory();
      folder = await Directory('${base.path}/s05-pair').create(recursive: true);
      store = VaultFile(File('${folder.path}/pair-v2.vault'));
      final found = await store.file.exists();
      if (mounted) setState(() => exists = found);
    } catch (_) {
      if (mounted) setState(() => status = 'A próbatár nem elérhető.');
    }
  }

  Future<void> unlock() async {
    if (busy || exists == null) return;
    if (!exists! &&
        (pass.text.runes.length < 12 || pass.text != confirmation.text)) {
      setState(
        () => status = 'Legalább 12 karakteres egyező tesztjelmondat kell.',
      );
      return;
    }
    setState(() => busy = true);
    try {
      final opening = exists!
          ? VaultSession.open(store, pass.text)
          : VaultSession.create(store, pass.text);
      pass.clear();
      confirmation.clear();
      final vault = await opening;
      if (!mounted) {
        vault.close();
        return;
      }
      exists = true;
      session = vault;
      await run(vault);
    } catch (e) {
      session?.close();
      session = null;
      if (mounted)
        setState(
          () => status =
              'A próba megállt. A mentés megmaradt. Ellenőrizd a jelmondatot és a kapcsolatot. (${e.runtimeType})',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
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

  Future<void> run(VaultSession vault) async {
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
    final directory = data['profile'] as Json;
    final routes = ReadRoutes(endpoint, directory);
    final incoming = mac ? 100000 : 1000000;
    final outgoing = mac ? 1000000 : 100000;
    final (snapshot, saved) = await vault.readPairState();
    String? revision = snapshot;
    final state = saved ?? <String, dynamic>{};
    Future<void> persist() async {
      revision = await vault.savePairState(revision, state);
    }

    if (saved == null) {
      final opening = await routes.read((p) => p.balance(vault.address));
      check(
        opening['confirmed'] == (mac ? 5000000 : 0) && opening['height'] == 0,
        'fresh genesis',
      );
      final bill = ReceiveRequest.issue(
        vault.address,
        endpoint,
        incoming,
        opening,
      );
      state['local'] = await vault.signReceiveRequest(bill);
      state['partner'] = other;
      state['network'] = endpoint.network;
      await persist();
    }
    check(
      state['network'] == endpoint.network && state['partner'] == other,
      'wrong trial',
    );
    final (old, _) = await vault.readRoutes();
    await vault.saveRoutes(old, directory);
    final ownCode = state['local'] as String;
    final bill = readReceivingAddress(ownCode).request!;
    check(
      bill.address == vault.address && bill.atoms == incoming,
      'invalid local request',
    );
    if (state['remote'] == null) {
      setState(
        () => status = 'Aláírt fizetési kérelmek cseréje a helyi hálózaton…',
      );
    }
    final remote = state['remote'] as String? ?? await exchange(ownCode);
    final target = readReceivingAddress(remote);
    final request = target.request!;
    await request.verify(target.signature!);
    check(
      publicHex(target.address) == other &&
          request.network == endpoint.network &&
          request.atoms == outgoing &&
          request.durable,
      'payment request',
    );
    if (state['remote'] == null) {
      state['remote'] = remote;
      await persist();
    }
    Future<void> receive() async {
      final deadline = DateTime.now().add(const Duration(minutes: 2));
      while (DateTime.now().isBefore(deadline)) {
        final n = await routes.read(
          (p) => incomingNotice(
            p,
            vault.address,
            0,
            waitMs: 0,
            requestId: bill.id,
            requestAtoms: incoming,
          ),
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
    final (prior, signed) = await vault.readTransfer();
    final SignedTransfer tx;
    if (signed == null) {
      check(state['payment'] == null, 'missing outbox');
      final quote = request.bind(
        await endpoint.quote(vault.address, target.address, outgoing),
      );
      check(quote.total == (mac ? 1005005 : 100505), 'unexpected debit');
      tx = await vault.signPayment(endpoint, quote);
      await vault.saveTransfer(prior, tx);
    } else {
      tx = signed;
    }
    final id = await tx.order.paymentId;
    check(
      tx.order.intent['receiver_request'] == request.id &&
          tx.order.recipient == target.address &&
          tx.order.amount == outgoing &&
          tx.peer.member == endpoint.member &&
          tx.peer.network == endpoint.network &&
          (state['payment'] == null || state['payment'] == id),
      'outbox mismatch',
    );
    state['payment'] = id;
    await persist();
    Json? initial;
    if (signed != null) initial = await routes.receipt(tx);
    if (initial == null || initial['status'] == 'unknown') {
      try {
        initial = await tx.checkedReceipt(submit: true, via: endpoint);
      } catch (e) {
        if (!interrupted(e)) rethrow;
      }
    }
    final result = await waitForReceipt(
      tx,
      routes,
      initial: initial,
      active: () => mounted,
    );
    check(result['status'] == 'finalized', 'missing proof');
    setState(() => sent = result['payment'] as String);
    if (mac) await receive();
    final funds = await routes.read((p) => p.balance(vault.address));
    final page = await routes.read(
      (p) => p.history(vault.address, outgoing: false),
    );
    check(
      page['checkpoint'] == funds['checkpoint'] &&
          !page['more'] &&
          (page['receipts'] as List).single['payment'] == received &&
          funds['pending_incoming'] == 0 &&
          funds['reserved'] == 0 &&
          funds['height'] == 2 &&
          funds['confirmed'] == (mac ? 4094995 : 899495),
      'ledger convergence',
    );
    state['finalReceipt'] = result;
    state['received'] = received;
    state['checkpoint'] = funds['checkpoint'];
    await persist();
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
    pass.dispose();
    confirmation.dispose();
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
                if (v == null && exists != null) ...[
                  const Text(
                    'Külön helyi próbatár. A két tesztutalás összege 0,01 és 0,001 UCSN. A jelmondatot őrizd meg az újranyitáshoz.',
                  ),
                  TextField(
                    controller: pass,
                    enabled: !busy,
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Helyi tesztjelmondat',
                    ),
                  ),
                  if (!exists!)
                    TextField(
                      controller: confirmation,
                      enabled: !busy,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Tesztjelmondat újra',
                      ),
                    ),
                  FilledButton(
                    onPressed: busy ? null : unlock,
                    child: Text(
                      exists!
                          ? 'Mentett próba folytatása'
                          : 'Próbatár létrehozása és teszt indítása',
                    ),
                  ),
                ],
                if (balance != null)
                  Text('Egyenleg a próba végén: $balance tesztatom'),
                const SizedBox(height: 12),
                const Text(
                  'Bezárás után a titkosított próbatár és az aláírt megbízás megmarad.',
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
