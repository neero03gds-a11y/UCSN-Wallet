import 'dart:convert';
import 'package:flutter/material.dart';
import 'account.dart';
import 'community.dart';
import 'economy.dart';
import 's05.dart';
import 'send_panel.dart' show TransferUnit;

class AccountPanel extends StatefulWidget {
  const AccountPanel(this.address, {super.key});
  final String address;
  @override
  State<AccountPanel> createState() => _AccountState();
}

class _AccountState extends State<AccountPanel> {
  final profile = TextEditingController();
  Json? balance, page;
  final entries = <Json>[];
  bool outgoing = false, busy = false;
  String error = '';
  bool? participating;
  Json? economy;
  bool genesis = false;

  void clear() {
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
      if (!more) clear();
    });
    try {
      final peer = S05Peer.fromJson(jsonDecode(profile.text) as Json);
      final address = widget.address;
      final next = await peer.history(
        address,
        outgoing: outgoing,
        cursor: more ? page!['cursor'] as Json : null,
      );
      final funds = await peer.balance(address);
      if (!mounted) return;
      if (funds['checkpoint'] != next['checkpoint'] ||
          (more && balance!['checkpoint'] != next['checkpoint'])) {
        throw StateError(
          tr(
            'Új blokk érkezett. Frissítsd a nézetet.',
            'A new block arrived. Refresh the view.',
          ),
        );
      }
      balance = funds;
      page = next;
      entries.addAll((next['receipts'] as List).cast<Json>());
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
    profile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final funds = balance;
    return Column(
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
          onChanged: (_) => setState(clear),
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
                    clear();
                  });
                  if (profile.text.trim().isNotEmpty) read();
                },
        ),
        TextButton(
          onPressed: busy ? null : () => read(),
          child: Text(tr('Frissítés', 'Refresh')),
        ),
        if (funds != null) ...[
          Text(
            "${tr('Végleges egyenleg', 'Confirmed balance')}: ${money(funds['confirmed'])}",
          ),
          Text(
            "${tr('Elkölthető', 'Available')}: ${money(funds['available'])}",
          ),
          Text("${tr('Foglalt', 'Reserved')}: ${money(funds['reserved'])}"),
          Text(
            "${tr('Függő beérkezés', 'Pending incoming')}: ${money(funds['pending_incoming'])}",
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
  }
}
