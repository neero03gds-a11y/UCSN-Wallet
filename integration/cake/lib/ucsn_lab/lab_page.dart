import 'package:flutter/material.dart';

import 'cake_balance.dart';
import 'payment.dart';

/// Mounted by the opt-in debug build only. No access to Cake keys or nodes.
class UcsnLabTile extends StatelessWidget {
  const UcsnLabTile({super.key, this.fromPicker = false});
  final bool fromPicker;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.science_outlined),
    title: Text(fromPicker ? 'UCSN • Próbatárca' : 'UCSN • Helyi próba'),
    subtitle: Text(
      fromPicker
          ? 'Ideiglenes, csak tesztadatokkal'
          : 'Két teszttárca, hálózat nélkül',
    ),
    onTap: () => Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => const UcsnLabPage())),
  );
}

class UcsnLabPage extends StatefulWidget {
  const UcsnLabPage({super.key});
  @override
  State<UcsnLabPage> createState() => _UcsnLabPageState();
}

class _UcsnLabPageState extends State<UcsnLabPage> {
  var lab = PaymentLab();
  final input = TextEditingController(text: '0,001');
  int rate = 50;
  String? error;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void _edit() {
    lab.cancel();
    error = null;
  }

  void _preview() {
    setState(() {
      error = null;
      try {
        lab.prepare(input.text, rate);
      } on FormatException {
        error = 'Adj meg pontos összeget legfeljebb 8 tizedesjeggyel.';
      } on ArgumentError {
        error =
            'Az összeg legyen pozitív és férjen el a megengedett tartományban.';
      } on StateError {
        error = 'Nincs elegendő elkölthető fedezet.';
      }
    });
  }

  Widget _amount(String label, BigInt atoms) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      children: [
        Text(label),
        Text(
          formatUcsn(atoms),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final active = lab.active;
    final balance = CakeLabBalance(lab, active);
    final quote = lab.preview;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('UCSN • Helyi próba'),
        actions: [
          PopupMenuButton<LabNetwork>(
            tooltip: 'Próbahálózat',
            icon: const Icon(Icons.hub_outlined),
            initialValue: lab.network,
            enabled: lab.history.isEmpty,
            onSelected: (network) {
              if (network == lab.network || lab.history.isNotEmpty) return;
              setState(() {
                lab = PaymentLab(network: network)..select(active);
                error = null;
              });
            },
            itemBuilder: (_) => [
              for (final n in LabNetwork.values)
                PopupMenuItem(value: n, child: Text(n.label)),
            ],
          ),
          IconButton(
            tooltip: 'Alaphelyzet',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              lab = PaymentLab(network: lab.network);
              error = null;
              rate = 50;
              input.text = '0,001';
              error = null;
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${lab.network.label} • Helyi próba nyilvános tesztkulccsal. Nincs hálózati utalás. Kilépéskor az adatok törlődnek.',
                ),
                const SizedBox(height: 16),
                SegmentedButton<Account>(
                  segments: [
                    for (final account in Account.values)
                      ButtonSegment(
                        value: account,
                        label: Text('${account.label} tárca'),
                      ),
                  ],
                  selected: {active},
                  onSelectionChanged: (value) => setState(() {
                    lab.select(value.single);
                    error = null;
                  }),
                ),
                const SizedBox(height: 20),
                Text('Elkölthető', style: theme.textTheme.labelLarge),
                Text(
                  formatUcsn(balance.available.amount),
                  style: theme.textTheme.headlineSmall,
                ),
                _amount('Foglalt', balance.unavailable.amount),
                _amount('Függő beérkezés', balance.incoming.amount),
                _amount('Könyvelt egyenleg', balance.total.amount),
                const Divider(height: 32),
                Text(
                  'Próbautalás • ${active.label} → ${active.other.label}',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  'Tesztazonosítók • ${active.labId} → ${active.other.labId}',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: input,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Összeg (UCSN)',
                    errorText: error,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => setState(_edit),
                ),
                DropdownButton<int>(
                  isExpanded: true,
                  value: rate,
                  items: const [
                    DropdownMenuItem(
                      value: 25,
                      child: Text('Tesztjutalék • 0,25%'),
                    ),
                    DropdownMenuItem(
                      value: 50,
                      child: Text('Tesztjutalék • 0,50%'),
                    ),
                  ],
                  onChanged: (value) => setState(() {
                    _edit();
                    rate = value!;
                  }),
                ),
                if (quote == null)
                  FilledButton(
                    onPressed: _preview,
                    child: const Text('Előnézet'),
                  )
                else ...[
                  _amount('Címzett kapja', quote.amount),
                  _amount('Jutalék', quote.fee),
                  _amount('Üzemeltetési díj', quote.operatingFee),
                  _amount('Teljes terhelés', quote.total),
                  FilledButton(
                    onPressed: () {
                      // A second tap may arrive before Flutter redraws the button.
                      if (identical(lab.preview, quote)) {
                        setState(() => lab.approve(quote));
                      }
                    },
                    child: const Text('Próbafoglalás jóváhagyása'),
                  ),
                  TextButton(
                    onPressed: () => setState(_edit),
                    child: const Text('Mégse'),
                  ),
                ],
                const Divider(height: 32),
                Text('Előzmények', style: theme.textTheme.titleMedium),
                if (lab.history.isEmpty) const Text('Még nincs próbautalás.'),
                for (final entry in lab.history.toList().reversed) ...[
                  const SizedBox(height: 12),
                  Text(
                    '#${entry.id} • ${entry.quote.sender.label} → ${entry.quote.recipient.label} • ${formatUcsn(entry.quote.amount)}',
                  ),
                  Text('Teszt-HMAC • ${entry.proof.tag.substring(0, 12)}…'),
                  if (entry.phase == Phase.held) ...[
                    Text(
                      active == entry.quote.sender
                          ? 'Fedezet lefoglalva'
                          : 'Jóváírásra vár',
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        lab.replay(entry.id, Phase.credited);
                        error = null;
                      }),
                      child: const Text('Jóváírás szimulálása'),
                    ),
                  ] else
                    const Text('Jóváírva • szimulált'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
