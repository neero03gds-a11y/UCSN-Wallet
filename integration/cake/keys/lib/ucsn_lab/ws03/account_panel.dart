import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'account.dart';
import 'community.dart';
import 'economy.dart';
import 's05.dart';
import 'recovery.dart';
import 'payment_route.dart';
import 'send_panel.dart' show TransferUnit;

class AccountPanel extends StatefulWidget {
  const AccountPanel(
    this.address, {
    super.key,
    this.collapsible = false,
    this.buildQr,
    this.signRequest,
  });
  final Widget Function(String, String)? buildQr;
  final Future<String> Function(ReceiveRequest)? signRequest;
  final bool collapsible;
  final String address;
  @override
  State<AccountPanel> createState() => _AccountState();
}

class _AccountState extends State<AccountPanel> {
  S05Peer? observedPeer;
  final profile = TextEditingController();
  String price = '';
  int? get priceAtoms {
    try {
      return TransferUnit.ucsn.parse(price);
    } on FormatException {
      return null;
    }
  }

  ReceiveRequest? request;
  String? requestCode;
  Json? matchedNotice;
  Future<void> issue() async {
    final peer = observedPeer!, atoms = priceAtoms!;
    setState(() {
      busy = true;
      error = '';
      request = null;
      requestCode = null;
      matchedNotice = null;
    });
    try {
      final current = await peer.balance(widget.address);
      final next = ReceiveRequest.issue(widget.address, peer, atoms, current);
      final code = await widget.signRequest!(next);
      if (mounted)
        setState(() {
          request = next;
          requestCode = code;
        });
    } catch (e) {
      if (mounted) setState(() => error = 'S05: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Json? balance, page;
  final entries = <Json>[];
  bool outgoing = false, busy = false;
  String error = '';
  bool? participating;
  Json? economy;
  bool genesis = false;

  ReadRoutes? routes;
  Timer? retry;
  int generation = 0;
  int? cursor;
  Json? notice;
  String watchError = '';

  static const push = MethodChannel('org.ucsn.wallet/alerts');

  @override
  void initState() {
    super.initState();
    if (Platform.isIOS) restorePushProfile();
  }

  Future<void> restorePushProfile() async {
    try {
      final saved = await push.invokeMethod<String>('profile', widget.address);
      if (mounted && profile.text.isEmpty && saved != null) {
        profile.text = saved;
        await read();
      }
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<void> enablePush() async {
    final snapshot = balance;
    if (busy || snapshot == null) return;
    final address = widget.address;
    final language = hu ? 'hu' : 'en';
    final peer = S05Peer.fromJson(jsonDecode(profile.text) as Json);
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final registration = await push.invokeMapMethod<String, String>('token');
      if (!mounted || registration == null) return;
      final data = {
        'version': 1,
        ...registration,
        'lang': language,
        'owner': publicHex(address),
        'after': snapshot['height'],
        'peer': peer.profile,
      };
      await push.invokeMethod<bool>('export', {
        'json': jsonEncode(data),
        'address': address,
        'profile': jsonEncode(peer.profile),
      });
    } catch (e) {
      if (mounted)
        error = tr(
          'Az értesítési regisztráció nem sikerült. Ellenőrizd az iOS engedélyeit és az APNs-beállítást.',
          'Notification registration failed. Check iOS permissions and APNs configuration.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void stopWatching() {
    generation++;
    retry?.cancel();
    cursor = null;
    notice = null;
    watchError = '';
  }

  void startWatching(S05Peer peer, int height) {
    if (cursor != null) return;
    cursor = height;
    poll(peer, generation);
  }

  Future<void> poll(S05Peer peer, int token) async {
    bool active() => mounted && token == generation;
    var delay = const Duration(milliseconds: 450);
    try {
      final after = cursor!;
      final item = await routes!.read(
        (p) => incomingNotice(p, widget.address, after),
        grace: const Duration(milliseconds: 2200),
      );
      if (!active()) return;
      final status = item['status'];
      if (status == 'idle') {
        cursor = item['height'];
        delay = Duration.zero;
      } else {
        if (notice?['status'] == 'finalized' &&
            status == 'held' &&
            item['height'] <= notice?['height']) {
          throw const FormatException('Stale hold notice');
        }
        final changed =
            item['payment'] != notice?['payment'] ||
            status != notice?['status'];
        if (changed)
          setState(() {
            notice = item;
            if (request?.matches(item) == true) matchedNotice = item;
          });
        // Use the node's ledger for all balances and history, including after
        // a repeated notice. Never increment a wallet balance in this listener.
        final h = item['height'] as int;
        final needsRefresh = status == 'finalized'
            ? (balance?['height'] ?? -1) < h
            : (balance?['height'] ?? -1) < h &&
                  balance?['pending_incoming'] != item['credit'];
        if (needsRefresh && !busy) await read();
        if (!active()) return;
        if (status == 'finalized' && (balance?['height'] ?? -1) >= h)
          cursor = h;
      }
      if (watchError.isNotEmpty) setState(() => watchError = '');
    } catch (e) {
      if (!active()) return;
      final disconnected = e is SocketException || e is TimeoutException;
      final message = disconnected
          ? tr(
              'Kapcsolat megszakadt. Az utolsó ismert állapot látható. Újracsatlakozás…',
              'Disconnected. Showing the last known state. Reconnecting…',
            )
          : tr(
              'A frissítés nem ellenőrizhető. Az utolsó ismert állapot látható.',
              'Update unavailable or unverified. Showing the last known state.',
            );
      if (watchError != message) setState(() => watchError = message);
      delay = const Duration(seconds: 1);
    }
    if (active()) retry = Timer(delay, () => poll(peer, token));
  }

  void clear() {
    routes = null;
    observedPeer = null;
    request = null;
    requestCode = null;
    matchedNotice = null;
    balance = page = null;
    participating = null;
    economy = null;
    genesis = false;
    entries.clear();
    error = '';
  }

  Future<void> read({bool more = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final directory = jsonDecode(profile.text) as Json;
      final reader = routes ??= ReadRoutes(
        S05Peer.fromJson(directory),
        directory,
      );
      final address = widget.address;
      final from = more ? page!['cursor'] as Json : null;
      final (peer, next, funds) = await reader.read((p) async {
        final history = await p.history(
          address,
          outgoing: outgoing,
          cursor: from,
        );
        final balance = await p.balance(address);
        return (p, history, balance);
      });
      if (!mounted || reader != routes) return;
      if (balance?['height'] == funds['height'] &&
          balance?['checkpoint'] != funds['checkpoint']) {
        throw const FormatException('Conflicting checkpoint');
      }
      if (funds['height'] < (balance?['height'] ?? 0) ||
          funds['checkpoint'] != next['checkpoint'] ||
          (more && balance!['checkpoint'] != next['checkpoint'])) {
        throw StateError(
          tr(
            'Új blokk érkezett. Frissítsd a nézetet.',
            'A new block arrived. Refresh the view.',
          ),
        );
      }
      if (!more) {
        entries.clear();
        if (balance?['checkpoint'] != funds['checkpoint']) {
          economy = null;
          genesis = false;
          participating = null;
        }
      }
      observedPeer = peer;
      balance = funds;
      page = next;
      entries.addAll((next['receipts'] as List).cast<Json>());
      startWatching(peer, funds['height']);
    } catch (e) {
      if (mounted) error = 'S05: $e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> readParticipation() async {
    if (busy) return;
    final address = widget.address;
    setState(() {
      busy = true;
      error = '';
      participating = null;
    });
    try {
      final peer = S05Peer.fromJson(jsonDecode(profile.text) as Json);
      final result = await communityInfo(peer, address, address);
      if (!mounted) return;
      if (result['prev'] != balance?['checkpoint'] ||
          result['binding'][4]['community'] != 'ws06-v2') {
        throw StateError(
          tr(
            'Friss egyenleg és WS06-v2 hálózat szükséges.',
            'Refresh the balance and use a WS06-v2 network.',
          ),
        );
      }
      participating = result['participating'] as bool;
    } catch (e) {
      if (mounted) error = 'S05: $e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> readEconomy() async {
    if (busy || balance == null) return;
    setState(() {
      busy = true;
      error = '';
      economy = null;
      genesis = false;
    });
    try {
      final peer = S05Peer.fromJson(jsonDecode(profile.text) as Json);
      final view = await verifiedEconomy(
        peer,
        widget.address,
        checkpoint: balance!['checkpoint'],
        height: balance!['height'],
      );
      if (!mounted) return;
      economy = view;
      genesis = view == null;
    } catch (e) {
      if (mounted) error = 'S05: $e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String duration(List value) {
    final seconds = BigInt.from(value[0]);
    final divisor = BigInt.from(value[1]);
    final days = divisor * BigInt.from(86400);
    if (seconds > BigInt.zero && seconds % days == BigInt.zero) {
      final count = seconds ~/ days;
      return '$count ${tr("nap", count == BigInt.one ? "day" : "days")}';
    }
    final hour = divisor * BigInt.from(3600);
    if (seconds > BigInt.zero && seconds % hour == BigInt.zero) {
      final count = seconds ~/ hour;
      return '$count ${tr("óra", count == BigInt.one ? "hour" : "hours")}';
    }
    final exact = seconds % divisor == BigInt.zero
        ? '${seconds ~/ divisor}'
        : '${value[0]}/${value[1]}';
    return '$exact ${tr("másodperc", seconds == divisor ? "second" : "seconds")}';
  }

  bool get hu => Localizations.localeOf(context).languageCode == 'hu';
  String tr(String h, String e) => hu ? h : e;
  String money(int n) => '${TransferUnit.ucsn.format(n, hu)} UCSN';
  @override
  void dispose() {
    stopWatching();
    profile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final funds = balance;
    final receivingCode = price.isEmpty && observedPeer != null
        ? receivingUri(widget.address, observedPeer!)
        : requestCode;
    final held =
        notice?['status'] == 'held' &&
        funds != null &&
        notice!['height'] > funds['height'];
    final pending = held ? notice!['credit'] : funds?['pending_incoming'];
    final summary = notice == null && watchError.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (notice case final n?) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    '${n["status"] == "held" ? tr("Bejövő utalás lefoglalva", "Incoming transfer held") : tr("Bejövő utalás jóváírva", "Incoming transfer credited")} · ${money(n["credit"])} · #${n["height"]}',
                  ),
                ),
                SelectableText(
                  '${tr("Fizetési azonosító", "Payment ID")}: ${n["payment"]}',
                ),
              ],
              if (watchError.isNotEmpty) Text(watchError),
            ],
          );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: profile,
          enabled: !busy,
          decoration: InputDecoration(
            labelText: tr(
              'S05 kapcsolati profil (JSON)',
              'S05 connection profile (JSON)',
            ),
          ),
          onChanged: (_) => setState(() {
            stopWatching();
            clear();
          }),
        ),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(tr('Bejövő', 'Incoming'))),
            ButtonSegment(value: true, label: Text(tr('Kimenő', 'Outgoing'))),
          ],
          selected: {outgoing},
          onSelectionChanged: busy
              ? null
              : (values) {
                  setState(() {
                    outgoing = values.single;
                    page = null;
                    entries.clear();
                  });
                  if (profile.text.trim().isNotEmpty) read();
                },
        ),
        TextButton(
          onPressed: busy ? null : () => read(),
          child: Text(tr('Frissítés', 'Refresh')),
        ),
        if (funds != null && observedPeer != null && widget.buildQr != null)
          ExpansionTile(
            title: Text(
              tr('Fogadási QR a csomópontommal', 'Receive QR with my node'),
            ),
            children: [
              TextField(
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: tr(
                    'Vételár UCSN-ben (opcionális)',
                    'Price in UCSN (optional)',
                  ),
                  errorText: price.isNotEmpty && (priceAtoms ?? 0) <= 0
                      ? tr(
                          'Adj meg pozitív összeget, legfeljebb 8 tizedesjeggyel.',
                          'Enter a positive amount with up to 8 decimal places.',
                        )
                      : null,
                ),
                onChanged: (value) => setState(() {
                  price = value;
                  request = null;
                  requestCode = null;
                  matchedNotice = null;
                }),
              ),
              if (priceAtoms != null && widget.signRequest != null)
                TextButton(
                  onPressed: busy ? null : issue,
                  child: Text(tr('Új fizetési QR-kód', 'Create payment QR')),
                ),
              if (request case final active?) ...[
                Text(
                  tr(
                    'A kód az első igazolt foglalásig fizethető.',
                    'Pay until the first verified hold.',
                  ),
                ),
                SelectableText(
                  '${tr("Kérelemazonosító", "Request ID")}: ${active.id}',
                ),
                if (matchedNotice != null)
                  Text(
                    matchedNotice!['status'] == 'held'
                        ? tr(
                            'Ehhez a kérelemhez a foglalás igazolt',
                            'Verified hold for this request',
                          )
                        : tr(
                            'Ehhez a kérelemhez a fizetés végleges',
                            'Payment finalized for this request',
                          ),
                  )
                else if (!active.durable && funds['height'] >= active.height)
                  Text(
                    tr(
                      'A kód lejárt. Új fizetéshez készíts új kódot.',
                      'Code expired. Create a new code for a new payment.',
                    ),
                  ),
              ],
              if (receivingCode != null) ...[
                widget.buildQr!(
                  receivingCode,
                  tr('Fogadási cím csomóponttal', 'Receive address with node'),
                ),
                TextButton(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: receivingCode)),
                  child: Text(
                    price.isEmpty
                        ? tr('Cím másolása', 'Copy address')
                        : tr(
                            'Fizetési kérelem másolása',
                            'Copy payment request',
                          ),
                  ),
                ),
              ],
            ],
          ),
        if (funds != null) ...[
          if (Platform.isIOS)
            TextButton(
              onPressed: busy ? null : enablePush,
              child: Text(
                tr(
                  'Rendszerértesítés – privát regisztráció exportálása a saját node-hoz',
                  'System alerts – export private registration for your node',
                ),
              ),
            ),

          if (!widget.collapsible && summary != null) summary,
          Text(
            "${tr('Végleges egyenleg', 'Confirmed balance')}: ${money(funds['confirmed'])}",
          ),
          Text(
            "${tr('Elkölthető', 'Available')}: ${money(funds['available'])}",
          ),
          Text("${tr('Foglalt', 'Reserved')}: ${money(funds['reserved'])}"),
          Text(
            "${tr('Függő beérkezés', 'Pending incoming')}: ${money(pending)}",
          ),
          Text("${tr('Blokkmagasság', 'Block height')}: ${funds['height']}"),
          ExpansionTile(
            title: Text(tr('Saját gazdasági adatok', 'My economic activity')),
            children: [
              TextButton(
                onPressed: busy ? null : readParticipation,
                child: Text(
                  tr(
                    'Közösségi részvétel lekérése',
                    'Check community participation',
                  ),
                ),
              ),
              if (participating != null)
                Text(
                  participating!
                      ? tr(
                          'Közösségi részvétel aktív.',
                          'Community participation is active.',
                        )
                      : tr(
                          'A tárca kilépett a közösségi részvételből.',
                          'The wallet has left community participation.',
                        ),
                ),
              TextButton(
                onPressed: busy ? null : readEconomy,
                child: Text(
                  tr(
                    'Gazdasági adatok ellenőrzése',
                    'Verify economic statement',
                  ),
                ),
              ),
              if (genesis)
                Text(
                  tr(
                    'Az első végleges blokk után lesz igazolt kimutatás.',
                    'The first finalized block will certify the statement.',
                  ),
                ),
              if (economy case final view?) ...[
                Text(
                  '${tr("Igazolt blokkmagasság", "Verified block height")}: ${funds["height"]}',
                ),
                Text(
                  '${tr("Bejövő referenciaforgalom", "Incoming reference turnover")}: ${money(view["reference_incoming_atoms"])}',
                ),
                Text(
                  '${tr("Kimenő referenciaforgalom", "Outgoing reference turnover")}: ${money(view["reference_outgoing_atoms"])}',
                ),
                Text(
                  '${tr("Referenciaalap", "Reference basis")}: ${money(view["reference_atoms"])} (${switch (view["reference_source"]) {
                    "incoming" => tr("bejövő", "incoming"),
                    "outgoing" => tr("kimenő", "outgoing"),
                    _ => tr("nincs forgalom", "no turnover"),
                  }})',
                ),
                Text(
                  view["eligible"]
                      ? tr(
                          "Visszaosztásra jogosult",
                          "Eligible for redistribution",
                        )
                      : tr(
                          "Visszaosztásra jelenleg nem jogosult",
                          "Currently ineligible for redistribution",
                        ),
                ),
                Text(
                  '${tr("Hátralévő kizárás", "Remaining exclusion")}: ${duration(view["remaining_exclusion_seconds"])}',
                ),
                Text(
                  '${tr("Megszerzett járandóság", "Earned entitlements")}: ${money(view["earned_atoms"])}',
                ),
                Text(
                  '${tr("Kifizetve", "Paid")}: ${money(view["paid_atoms"])}',
                ),
                Text(
                  '${tr("Függő járandóság", "Pending entitlements")}: ${money(view["pending_atoms"])}',
                ),
              ],
            ],
          ),
          if (entries.isEmpty)
            Text(
              tr(
                'Nincs végleges utalás ebben az irányban.',
                'No finalized transfers in this direction.',
              ),
            ),
          for (final row in entries)
            ListTile(
              title: Text(
                "${money(row.containsKey('credit') ? row[outgoing ? 'debit' : 'credit'] : row['amount'])} · #${row['height']}",
              ),
              subtitle: SelectableText(
                [
                  'ws03-local-${base64Url.encode(unhex(row[outgoing ? 'recipient' : 'sender'], 32))}',
                  if (row.containsKey('credit')) ...[
                    "${tr('Kért bruttó összeg', 'Gross request')}: ${money(row['amount'])}",
                    "${tr('Küldő jutaléka', 'Sender share')}: ${money(row['sender_levy'])}",
                    "${tr('Fogadó jutaléka', 'Recipient share')}: ${money(row['recipient_levy'])}",
                  ],
                  "${tr('Jutalék', 'Commission')}: ${money(row['commission'])}",
                  "${tr('Üzemeltetési díj', 'Operating fee')}: ${money(row['operations'])}",
                  "${tr('Megbízás', 'Payment')}: ${row['payment']}",
                ].join('\n'),
              ),
            ),
          if (page?['more'] == true)
            TextButton(
              onPressed: busy ? null : () => read(more: true),
              child: Text(tr('További utalások', 'More transfers')),
            ),
        ],
        if (busy) const LinearProgressIndicator(),
        if (error.isNotEmpty) Text(error),
      ],
    );
    if (!widget.collapsible) return content;
    return ExpansionTile(
      title: Text(tr('Egyenleg és előzmények', 'Balance and history')),
      subtitle: summary,
      maintainState: true,
      children: [content],
    );
  }
}
