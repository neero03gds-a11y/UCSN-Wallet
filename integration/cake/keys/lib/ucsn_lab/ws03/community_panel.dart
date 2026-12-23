import 'dart:convert';
import 'dart:io';
import 'direct_card.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'community.dart';
import 's05.dart';
import 'vault.dart';

const _roles = {
  'individual': ['Magánszemély', 'Individual'],
  'business': ['Vállalkozó/vállalat', 'Business'],
  'charity': ['Segélyszervezet', 'Aid organisation'],
  'state': ['Állam', 'State'],
};
const _labels = {
  'name': ['Név vagy becenév', 'Name or nickname'],
  'about': ['Bemutatkozás', 'About'],
  'website': ['Weboldal', 'Website'],
  'registry': ['Nyilvános nyilvántartási adatlap', 'Public register link'],
  'tax_id': ['Adószám', 'Tax ID'],
  'registration_id': ['Nyilvántartási szám', 'Registration ID'],
  'institution': ['Eljáró állami intézmény', 'Representing state institution'],
  'institution_id': ['Intézményi azonosító', 'Institution ID'],
  'listed_address': [
    'A hivatalos oldalon szereplő teljes UCSN-cím',
    'Full UCSN address shown on the official website',
  ],
  'documents': [
    'Dokumentumhivatkozások, soronként egy',
    'Document links, one per line',
  ],
};

class CommunityPanel extends StatefulWidget {
  const CommunityPanel(
    this.vault, {
    super.key,
    this.openSource,
    this.connection,
    this.lookupAddress,
  });
  final VaultSession vault;
  final String? connection, lookupAddress;
  final Future<bool> Function(Uri)? openSource;
  @override
  State<CommunityPanel> createState() => _CommunityState();
}

class _CommunityState extends State<CommunityPanel> {
  final endpoint = TextEditingController(), recipient = TextEditingController();
  final editors = {
    for (final key in _labels.keys) key: TextEditingController(),
  };
  final direct = TextEditingController();
  final bind = TextEditingController(text: '127.0.0.1');
  WalletCardHost? host;
  final has = <String, bool>{};
  final knownHeights = <String, int>{};
  String role = 'individual', notice = '', error = '';
  bool busy = false, fresh = false, draftLoaded = false;
  String? draftRevision;
  Json? result;

  String get owner => widget.vault.address;
  bool get hu => Localizations.localeOf(context).languageCode == 'hu';
  String tr(String h, String e) => hu ? h : e;
  String pair(List<String> labels) => labels[hu ? 0 : 1];
  String label(String key) => pair(_labels[key]!);
  String get target =>
      recipient.text.trim().isEmpty ? owner : recipient.text.trim();
  List<String> get identifiers => role == 'state'
      ? ['institution_id']
      : role == 'individual'
      ? []
      : ['tax_id', 'registration_id'];
  List<String> get fields => [
    'name',
    'about',
    'website',
    if (role == 'business' || role == 'charity') 'registry',
    if (role == 'state') ...['institution', 'listed_address'],
    ...identifiers.where((i) => has[i] == true),
    'documents',
  ];

  @override
  void initState() {
    super.initState();
    _run(() async {
      if (widget.lookupAddress != null) {
        endpoint.text = widget.connection!;
        recipient.text = widget.lookupAddress!;
        await loadCard();
        return;
      }
      final (rev, draft) = await widget.vault.readProfileDraft();
      if (!mounted) return;
      draftRevision = rev;
      if (draft != null) _fill(draft);
      draftLoaded = true;
    });
  }

  @override
  void dispose() {
    host?.close();
    for (final c in [endpoint, recipient, direct, bind, ...editors.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() task) async {
    if (busy) return;
    setState(() {
      busy = true;
      notice = '';
      error = '';
    });
    try {
      await task();
    } catch (e) {
      if (mounted) error = e.toString();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Json draft() => {
    'role': role,
    for (final k in fields)
      if (editors[k]!.text.trim().isNotEmpty)
        k: k == 'documents'
            ? const LineSplitter()
                  .convert(editors[k]!.text.trim())
                  .map((x) => x.trim())
                  .where((x) => x.isNotEmpty)
                  .toList()
            : editors[k]!.text.trim(),
    for (final k in identifiers) 'has_$k': has[k] ?? false,
  };
  void _fill(Json card) {
    role = card['role'];
    has.clear();
    for (final k in identifiers) {
      has[k] = card['has_$k'] == true;
    }
    for (final e in editors.entries) {
      final value = card[e.key];
      e.value.text = value is List ? value.join('\n') : (value ?? '') as String;
    }
  }

  Json checkedCard() {
    final card = draft();
    for (final k in identifiers) {
      if (has[k] == true && card[k] == null) throw FormatException(label(k));
    }
    if (role == 'state') {
      if (card['name'] == null ||
          card['institution'] == null ||
          card['website'] == null ||
          card['listed_address'] != owner) {
        throw FormatException(
          tr(
            'Ellenőrizd az ország, az intézmény, a hivatalos weboldal és az ott közzétett cím adatát.',
            'Check the country, institution, official website and the published address.',
          ),
        );
      }
      card['listed_address'] = publicHex(owner);
    } else if (role != 'individual' &&
        card['registry'] == null &&
        card['website'] == null) {
      throw FormatException(
        tr('Nyilvános forrás szükséges.', 'A public source is required.'),
      );
    }
    for (final url in [
      card['registry'],
      card['website'],
      ...?card['documents'] as List?,
    ].whereType<String>()) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !['https', 'http'].contains(uri.scheme) ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty) {
        throw FormatException(
          tr('Érvénytelen hivatkozás', 'Invalid link'),
          url,
        );
      }
    }
    return card;
  }

  S05Peer peer() => S05Peer.fromJson(jsonDecode(endpoint.text) as Json);
  Future<Json> query(S05Peer p, String who, {int? version}) async {
    final q = await communityInfo(p, owner, who, version: version);
    final old = knownHeights[p.network] ?? 0;
    if (q['height'] < old)
      throw StateError(tr('Elavult csomóponti állapot', 'Stale node state'));
    knownHeights[p.network] = q['height'];
    return q;
  }

  Future<void> loadCard({int? version}) async {
    final p = peer();
    final Json q;
    try {
      q = await query(p, target, version: version);
    } catch (_) {
      result = null;
      rethrow;
    }
    if (!mounted) return;
    if (version == null &&
        direct.text.trim().isNotEmpty &&
        q['profile']['card'] != null) {
      bool match = false;
      try {
        match = await matchesOwner(direct.text.trim(), q);
      } on Exception {
        /* Offline or stale owner. */
      } on StateError {
        /* Unavailable. */
      }
      if (!mounted) return;
      notice = match
          ? tr(
              'A tulajdonos aláírt válasza egyezik a végleges névjeggyel.',
              'Signed owner response matches the finalized card.',
            )
          : tr(
              'A véglegesített hálózati névjegy látható.',
              'Showing the finalized network card.',
            );
    }
    if (!mounted) return;

    result = q;
  }

  Future<void> act(String kind, Object? value, {bool mine = false}) async {
    final p = peer(), who = mine ? owner : target, account = owner;
    final q = await query(p, who);
    if (!mounted) return;
    if (!mine &&
        (result == null ||
            result!['target'] != q['target'] ||
            result!['profile']['version'] != q['profile']['version'])) {
      setState(() => result = q);
      throw StateError(
        tr(
          'A névjegy megváltozott. Ellenőrizd az új változatot.',
          'Profile changed. Review the current version.',
        ),
      );
    }
    final intent = communityIntent(p, q, account, kind, value);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Rendszerüzenet jóváhagyása', 'Review system message')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(actionName(kind, value)),
              if (kind == 'publish' || kind == 'new-activity')
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    tr(
                      'A névjegy adatai nyilvánosan és tartósan felkerülnek az UCSN blokkláncára. A névjegyet később visszavonhatod, de a korábban közzétett változatok továbbra is visszakereshetők.',
                      'Your profile details will be public and permanently recorded on the UCSN blockchain. You can withdraw your profile later, but previously published versions will remain accessible.',
                    ),
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              SelectableText(who),
              Text(
                tr(
                  'Genezishez kötött rendszercím',
                  'Genesis-bound system address',
                ),
              ),
              SelectableText(q['system']),
              if (value is Map) ...cardLines(value),
              if (kind == 'participation' && value == false)
                Text(
                  tr(
                    'Kilépés után sem szavazhatsz, sem új közösségi részesedést nem szerezhetsz. Korábbi szavazataid megmaradnak. Továbbra is utalhatsz és fogadhatsz.',
                    'Leaving ends voting and new community allocations. Earlier votes still count. You can continue sending and receiving funds.',
                  ),
                ),
              Text(
                tr(
                  "Jóváhagyandó adatdíj: ${intent['fee_atoms'] ?? 0} atom.",
                  "Data fee to approve: ${intent['fee_atoms'] ?? 0} atoms.",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Mégse', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Aláírás és küldés', 'Sign and send')),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    final receipt = await sendCommunity(p, widget.vault, account, intent);
    if (!mounted) return;
    final status = receipt['status'];
    notice = switch (status) {
      'finalized' => tr('Hálózaton véglegesítve.', 'Finalized by the network.'),
      'pending' => tr(
        'Függőben. Az Infó lekéréssel frissíthető.',
        'Pending. Use Look up to refresh.',
      ),
      _ => tr(
        'Nem került be. Kérj friss állapotot.',
        'Not included. Refresh the network state.',
      ),
    };
    if (mine) {
      if (status == 'finalized') fresh = false;
      if (host != null) {
        await host!.close();
        host = null;
      }
      if (!mounted) return;
      recipient.clear();
    }
    await loadCard();
  }

  String actionName(String kind, Object? v) => switch (kind) {
    'publish' => tr(
      'Névjegy közzététele vagy frissítése',
      'Publish or update profile',
    ),
    'new-activity' => tr(
      'Új tevékenység, mindkét értékelés újraindul',
      'New activity, reset both ratings',
    ),
    'withdraw' => tr(
      'Nyilvános profil visszavonása',
      'Withdraw public profile',
    ),
    'participation' =>
      v == true
          ? tr(
              'Visszalépés a közösségi részvételbe',
              'Rejoin community participation',
            )
          : tr(
              'Kilépés a közösségi részvételből',
              'Leave community participation',
            ),
    'data_vote' =>
      v == null
          ? tr('Adatszavazat visszavonása', 'Withdraw data vote')
          : v == true
          ? tr('Az adatok egyeznek', 'Data matches')
          : tr('Az adatok nem egyeznek', 'Data differs'),
    _ =>
      v == null
          ? tr('Bizalmi szavazat visszavonása', 'Withdraw trust vote')
          : v == true
          ? tr('Megbízható', 'Trustworthy')
          : tr('Nem megbízható', 'Not trustworthy'),
  };
  Iterable<Widget> cardLines(Map card) sync* {
    yield Text(pair(_roles[card['role']]!));
    for (final e in card.entries) {
      if (!_labels.containsKey(e.key)) continue;
      if (['website', 'registry', 'documents'].contains(e.key)) {
        for (final source in (e.value is List ? e.value : [e.value])) {
          yield SelectableText('${label(e.key)}: $source');
          if (widget.openSource != null)
            yield TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(source);
                if (uri != null &&
                    ['http', 'https'].contains(uri.scheme) &&
                    uri.host.isNotEmpty) {
                  try {
                    if (await widget.openSource!(uri)) return;
                  } catch (_) {}
                  if (mounted)
                    setState(
                      () => error = tr(
                        'A forrás nem nyitható meg.',
                        'Could not open source.',
                      ),
                    );
                }
              },
              child: Text(tr('Forrás megnyitása', 'Open source')),
            );
        }
      } else {
        String val = e.value.toString();
        if (e.key == 'listed_address') {
          val = displayAddress(val);
        }
        yield SelectableText('${label(e.key)}: $val');
      }
    }
  }

  String displayAddress(String raw) =>
      'ws03-local-${base64Url.encode(unhex(raw, 32))}';
  Widget button(String text, Future<void> Function() action) => TextButton(
    onPressed: busy ? null : () => _run(action),
    child: Text(text),
  );
  List<Widget> ratings(Json v) {
    final r = v['ratings'] as Json?;
    if (r == null) return [];
    return [
      for (final k in ['data_vote', 'trust_vote'])
        ...ratingLine(k, r[k] as Json),
    ];
  }

  List<Widget> ratingLine(String k, Json row) {
    final yes = row['yes'] as int, no = row['no'] as int, total = yes + no;
    final data = k == 'data_vote';
    final state = total == 0
        ? tr('Nincs értékelés', 'Unrated')
        : data
        ? (yes == no
              ? tr('Nincs többség', 'No majority')
              : yes > no
              ? tr('Egyezést megerősítő többség', 'Matching-data majority')
              : tr('Egyezést elutasító többség', 'Nonmatching-data majority'))
        : '';
    return [
      Text(
        data
            ? tr('Adathitelesítés', 'Data verification')
            : tr('Bizalmi index', 'Trust index'),
      ),
      Text(
        '$state · $yes/$total${total == 0 ? '' : ' · ${(100 * yes / total).toStringAsFixed(1)}%'}',
      ),
      if (!data && total > 0) LinearProgressIndicator(value: yes / total),
    ];
  }

  List<Widget> view(Json q) {
    final v = q['profile'] as Json;
    final card = v['card'] as Json?;
    final historical = v['version'] != v['latest'];
    return [
      if (!historical && q['participating'] is bool) ...[
        Text(
          q['participating'] == true
              ? tr(
                  'Közösségi részvételed aktív.',
                  'Your community participation is active.',
                )
              : tr(
                  'Önként kiléptél a közösségi részvételből.',
                  'You have left community participation.',
                ),
        ),
        if (q['target'] == publicHex(owner) && widget.lookupAddress == null)
          button(
            actionName('participation', q['participating'] != true),
            () => act('participation', q['participating'] != true, mine: true),
          ),
      ],
      if (historical) Text(tr('Korábbi névjegy', 'Historical profile')),
      if (card == null)
        Text(
          v['version'] == 0
              ? tr('Nincs közzétett profil', 'No public profile')
              : tr('Nyilvános profil visszavonva', 'Public profile withdrawn'),
        )
      else
        ...cardLines(card),
      ...ratings(v),
      if (v['version'] > 1)
        button(
          tr('Előző változat', 'Previous version'),
          () => loadCard(version: v['version'] - 1),
        ),
      if (historical)
        button(tr('Aktuális változat', 'Current version'), () => loadCard()),
      if (!historical && card != null && q['target'] == publicHex(owner))
        button(tr('Betöltés a szerkesztőbe', 'Load in editor'), () async {
          _fill({
            ...card,
            if (card['listed_address'] != null)
              'listed_address': displayAddress(card['listed_address']),
          });
        }),
      if (!historical &&
          v['ratings'] != null &&
          q['target'] != publicHex(owner))
        ExpansionTile(
          title: Text(tr('Vélemény', 'Opinion')),
          children: [
            for (final k in ['data_vote', 'trust_vote']) ...[
              if (q['permissions'][k] != true)
                Text(
                  q['participating'] == false
                      ? tr(
                          'A szavazáshoz vissza kell lépned.',
                          'Rejoin participation to cast a vote.',
                        )
                      : k == 'data_vote'
                      ? tr(
                          'Adatszavazáshoz 30 napon belüli tulajdonosi aktivitás kell.',
                          'Data voting requires owner activity within 30 days.',
                        )
                      : tr(
                          'Bizalmi szavazáshoz teljesült utalás kell a két tárca között.',
                          'Trust voting requires a completed transfer between these wallets.',
                        ),
                )
              else
                for (final val in [true, false])
                  button(actionName(k, val), () => act(k, val)),
              if (v['ratings'][k]['own'] != null)
                button(actionName(k, null), () => act(k, null)),
            ],
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.lookupAddress == null) ...[
        TextField(
          controller: endpoint,
          enabled: !busy,
          decoration: InputDecoration(
            labelText: tr(
              'S05 kapcsolati profil (JSON)',
              'S05 connection profile (JSON)',
            ),
          ),
          onChanged: (_) => setState(() => result = null),
        ),
        ExpansionTile(
          title: Text(tr('Saját profil', 'My profile')),
          children: [
            DropdownButton<String>(
              value: role,
              items: [
                for (final k in _roles.keys)
                  DropdownMenuItem(value: k, child: Text(pair(_roles[k]!))),
              ],
              onChanged: busy ? null : (v) => setState(() => role = v!),
            ),
            for (final k in identifiers)
              CheckboxListTile(
                value: has[k] ?? false,
                title: Text(
                  '${label(k)} · ${tr('rendelkezésre áll', 'available')}',
                ),
                onChanged: busy ? null : (v) => setState(() => has[k] = v!),
              ),
            for (final k in fields)
              TextField(
                controller: editors[k],
                enabled: !busy,
                maxLines: k == 'documents' ? 3 : 1,
                decoration: InputDecoration(
                  labelText: k == 'name' && role == 'state'
                      ? tr('Ország hivatalos neve', 'Official country name')
                      : label(k),
                ),
              ),
            if (draftLoaded)
              button(
                tr('Piszkozat mentése helyben', 'Save draft locally'),
                () async {
                  draftRevision = await widget.vault.saveProfileDraft(
                    draftRevision,
                    draft(),
                  );
                  if (mounted)
                    notice = tr(
                      'Helyi piszkozat mentve.',
                      'Local draft saved.',
                    );
                },
              ),
            CheckboxListTile(
              value: fresh,
              title: Text(
                tr('Teljesen új tevékenység', 'Entirely new activity'),
              ),
              onChanged: busy ? null : (v) => setState(() => fresh = v!),
            ),
            button(
              tr('Közzététel előnézete', 'Preview publication'),
              () => act(
                fresh ? 'new-activity' : 'publish',
                checkedCard(),
                mine: true,
              ),
            ),
            button(
              actionName('withdraw', null),
              () => act('withdraw', null, mine: true),
            ),
          ],
        ),
        ExpansionTile(
          title: Text(tr('Közvetlen névjegyválasz', 'Direct card response')),
          children: [
            TextField(
              controller: bind,
              enabled: !busy && host == null,
              decoration: InputDecoration(
                labelText: tr(
                  'Helyi hálózati interfész IP-címe',
                  'Local network interface IP',
                ),
              ),
            ),
            if (host == null)
              button(
                tr(
                  'Saját közzétett névjegy megosztása',
                  'Share my published card',
                ),
                () async {
                  final q = await query(peer(), owner);
                  if (!mounted) return;
                  final address = InternetAddress(bind.text.trim());
                  final started = await WalletCardHost.start(
                    address,
                    widget.vault,
                    q,
                    identity: address.isLoopback
                        ? null
                        : Directory(
                            '${(await getApplicationSupportDirectory()).path}/s05-card-tls',
                          ),
                  );
                  if (!mounted) {
                    await started.close();
                    return;
                  }
                  host = started;
                },
              )
            else ...[
              SelectableText(host!.endpoint),
              button(tr('Megosztás leállítása', 'Stop sharing'), () async {
                await host?.close();
                host = null;
              }),
            ],
          ],
        ),
        TextField(
          controller: recipient,
          enabled: !busy,
          onChanged: (_) => setState(() => result = null),
          decoration: InputDecoration(
            labelText: tr(
              'Névjegy címe (üresen saját)',
              'Profile address (leave empty for your own)',
            ),
          ),
        ),
      ],
      TextField(
        controller: direct,
        enabled: !busy,
        decoration: InputDecoration(
          labelText: tr(
            'Címzett közvetlen címe (host:port#TLS, választható)',
            'Direct owner endpoint (host:port#TLS, optional)',
          ),
        ),
      ),
      button(tr('Infó lekérés', 'Look up'), () => loadCard()),
      if (result != null) ...view(result!),
      if (busy) const LinearProgressIndicator(),
      if (notice.isNotEmpty) Text(notice),
      if (error.isNotEmpty) SelectableText(error),
    ],
  );
}
