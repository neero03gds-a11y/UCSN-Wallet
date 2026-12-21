import 'dart:convert';

import 'package:flutter/material.dart';

import 's05.dart';
import 'vault.dart';
import 'community_panel.dart';

// The S05 wire format uses positive native integers for transfer amounts.
enum TransferUnit {
  atoms,
  ucsn;

  int parse(String input) {
    final text = input.trim();
    final pattern = this == atoms ? r'^[0-9]+$' : r'^[0-9]+([.,][0-9]{1,8})?$';
    if (!RegExp(pattern).hasMatch(text)) throw const FormatException();
    final parts = text.split(RegExp('[.,]'));
    final digits = this == atoms
        ? text
        : parts.first + (parts.length == 1 ? '' : parts.last).padRight(8, '0');
    final value = int.tryParse(digits, radix: 10);
    if (value == null || value <= 0) throw const FormatException();
    return value;
  }

  String format(int value, bool hu) {
    if (this == atoms) return value.toString();
    final digits = value.toString().padLeft(9, '0');
    final split = digits.length - 8;
    return '${digits.substring(0, split)}${hu ? ',' : '.'}${digits.substring(split)}';
  }
}

class S05SendPanel extends StatefulWidget {
  const S05SendPanel(this.vault, {super.key, this.openSource});
  final VaultSession vault;
  final Future<bool> Function(Uri)? openSource;

  @override
  State<S05SendPanel> createState() => _S05SendState();
}

class _S05SendState extends State<S05SendPanel> {
  final profile = TextEditingController();
  final destination = TextEditingController();
  final commission = TextEditingController();
  final amount = TextEditingController();
  TransferUnit unit = TransferUnit.atoms;
  S05Peer? peer;
  S05Order? order;
  SignedTransfer? signed;
  Json? receipt;
  String? previous;
  bool lookup = false;
  String error = '';
  bool busy = false, loaded = false;

  @override
  void initState() {
    super.initState();
    run(load);
  }

  Future<void> load() async {
    final (raw, transfer) = await widget.vault.readTransfer();
    if (!mounted) return;
    previous = raw;
    signed = transfer;
    peer = transfer?.peer;
    order = transfer?.order;
    loaded = true;
    if (transfer != null) await checkReceipt();
  }

  Future<void> run(Future<void> Function() task) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      await task();
    } catch (e) {
      if (mounted) error = 'S05: $e';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool get hu => Localizations.localeOf(context).languageCode == 'hu';

  String get amountError => unit == TransferUnit.atoms
      ? (hu
            ? 'Pozitív, egész atomszám szükséges.'
            : 'Enter a positive whole number of atoms.')
      : (hu
            ? 'Pozitív UCSN-összeget adj meg, legfeljebb 8 tizedesjeggyel.'
            : 'Enter a positive UCSN amount with up to 8 decimal places.');

  void changeUnit(TransferUnit selected) {
    if (selected == unit) return;
    try {
      if (amount.text.trim().isNotEmpty) {
        amount.text = selected.format(unit.parse(amount.text), hu);
      }
      setState(() {
        unit = selected;
        error = '';
      });
    } on FormatException {
      setState(() => error = amountError);
    }
  }

  Future<void> preview() async {
    final endpoint = S05Peer.fromJson(jsonDecode(profile.text) as Json);
    final int atoms;
    try {
      atoms = unit.parse(amount.text);
    } on FormatException {
      throw FormatException(amountError);
    }
    int? bps;
    final rate = commission.text.trim();
    if (rate.isNotEmpty) {
      final match = RegExp(
        r'^([0-9]{1,3})(?:[.,]([0-9]{1,2}))?$',
      ).firstMatch(rate);
      if (match != null) {
        bps =
            int.parse(match[1]!) * 100 +
            int.parse((match[2] ?? '').padRight(2, '0'));
      }
      if (bps == null || (bps != 25 && bps < 50) || bps > 10000) {
        throw FormatException(
          hu
              ? '0,25% vagy 0,50–100,00% adható meg.'
              : 'Enter 0.25% or 0.50–100.00%.',
        );
      }
    }
    final quote = await endpoint.quote(
      widget.vault.address,
      destination.text.trim(),
      atoms,
      requestedBps: bps,
    );
    if (mounted) {
      peer = endpoint;
      order = quote;
    }
  }

  Future<void> approve() async {
    final vault = widget.vault;
    final transfer = await vault.signPayment(peer!, order!);
    if (!mounted) return;
    final raw = await vault.saveTransfer(previous, transfer);
    if (!mounted) return;
    signed = transfer;
    previous = raw;
    setState(() {});
    await deliver();
  }

  Future<void> deliver() async {
    receipt = await signed!.receipt(submit: true);
    if (mounted) await checkReceipt();
  }

  Future<void> checkReceipt() async {
    final transfer = signed!;
    for (var i = 0; i < 12 && mounted; i++) {
      final reply = await transfer.receipt();
      if (!mounted) return;
      setState(() => receipt = reply);
      if (reply['status'] != 'pending' || i == 11) return;
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  }

  bool isWalletAddress(String value) {
    try {
      publicHex(value);
      return true;
    } on FormatException {
      return false;
    }
  }

  @override
  void dispose() {
    profile.dispose();
    destination.dispose();
    amount.dispose();
    commission.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = order;
    final status = receipt?['status'];
    final rate = quote == null
        ? ''
        : (quote.basisPoints / 100)
              .toStringAsFixed(2)
              .replaceFirst(RegExp(r'0$'), '')
              .replaceFirst(RegExp(r'\.0$'), '');
    String ucsn(int atoms) => '${TransferUnit.ucsn.format(atoms, hu)} UCSN';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!loaded && !busy)
          TextButton(
            onPressed: () => run(load),
            child: const Text('Mentett megbízás betöltése'),
          ),
        if (loaded && quote == null) ...[
          TextField(
            controller: profile,
            onChanged: (_) => setState(() => lookup = false),
            enabled: !busy,
            decoration: const InputDecoration(
              labelText: 'S05 kapcsolati profil (JSON)',
            ),
          ),
          TextField(
            controller: destination,
            onChanged: (_) => setState(() => lookup = false),
            enabled: !busy,
            decoration: const InputDecoration(
              labelText: 'Címzett WS03 próbacíme',
            ),
          ),
          if (isWalletAddress(destination.text.trim()) && !lookup)
            TextButton(
              onPressed: busy ? null : () => setState(() => lookup = true),
              child: Text(
                Localizations.localeOf(context).languageCode == 'hu'
                    ? 'Infó lekérés'
                    : 'Look up',
              ),
            ),
          if (lookup)
            CommunityPanel(
              widget.vault,
              connection: profile.text,
              lookupAddress: destination.text.trim(),
              openSource: widget.openSource,
            ),
          SegmentedButton<TransferUnit>(
            segments: [
              ButtonSegment(
                value: TransferUnit.atoms,
                label: Text(hu ? 'atom' : 'atoms'),
              ),
              const ButtonSegment(
                value: TransferUnit.ucsn,
                label: Text('UCSN'),
              ),
            ],
            selected: {unit},
            onSelectionChanged: busy
                ? null
                : (units) => changeUnit(units.single),
          ),
          TextField(
            controller: amount,
            enabled: !busy,
            keyboardType: TextInputType.numberWithOptions(
              decimal: unit == TransferUnit.ucsn,
            ),
            decoration: InputDecoration(
              labelText: unit == TransferUnit.ucsn
                  ? (hu ? 'Küldendő összeg (UCSN)' : 'Amount to send (UCSN)')
                  : 'Küldendő összeg (atom)',
            ),
          ),
          TextField(
            controller: commission,
            enabled: !busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: hu
                  ? 'Választott jutalék (%)'
                  : 'Custom commission (%)',
              helperText: hu
                  ? 'Üresen a hálózati kulcs érvényes. Kedvezményes utaláshoz írj be 0,25-öt.'
                  : 'Leave blank for the network rate. Enter 0.25 for a discounted transfer.',
            ),
          ),
          TextButton(
            onPressed: busy ? null : () => run(preview),
            child: const Text('Utalás ellenőrzése'),
          ),
        ],
        if (quote != null) ...[
          SelectableText(
            hu
                ? 'Címzett: ${quote.recipient}\nHálózat: ${quote.intent['network']}\n'
                      'Összeg: ${quote.amount} atom\nJutalék (${rate.replaceFirst('.', ',')}%): ${quote.commission} atom\n'
                      'Üzemeltetési díj: ${quote.operations} atom\nTeljes terhelés: ${quote.total} atom'
                : 'Recipient: ${quote.recipient}\nNetwork: ${quote.intent['network']}\n'
                      'Amount: ${quote.amount} atoms\nCommunity commission ($rate%): ${quote.commission} atoms\n'
                      'Operating fee: ${quote.operations} atoms\nTotal debit: ${quote.total} atoms',
          ),
          if (signed == null && unit == TransferUnit.ucsn)
            Text(
              hu
                  ? 'Küldendő összeg: ${ucsn(quote.amount)}\nTeljes terhelés: ${ucsn(quote.total)}'
                  : 'Amount to send: ${ucsn(quote.amount)}\nTotal to pay: ${ucsn(quote.total)}',
            ),
          if (quote.basisPoints == 25)
            Text(
              hu
                  ? 'A 0,25%-os utalás átmenetileg kizár a közösségi visszaosztásból. A hálózat a meglévő kizárást meghosszabbítja.'
                  : 'The 0.25% transfer temporarily excludes you from community redistribution. The network extends any existing exclusion.',
            ),
          if (quote.basisPoints == 0)
            Text(
              Localizations.localeOf(context).languageCode == 'hu'
                  ? 'A küldő kilépett. Csak az üzemeltetési díjat fizeti.'
                  : 'The sender has left community participation. Only the operating fee applies.',
            ),
          if (signed == null) ...[
            FilledButton(
              onPressed: busy ? null : () => run(approve),
              child: const Text('Jóváhagyás, aláírás és küldés'),
            ),
            TextButton(
              onPressed: busy ? null : () => setState(() => order = null),
              child: const Text('Vissza a szerkesztéshez'),
            ),
          ] else ...[
            Text(switch (status) {
              'finalized' => 'Végleges nyugta',
              'pending' => 'Függőben – véglegesítésre vár',
              'not-included' => 'Másik megbízás került a blokkba',
              'unknown' => 'A csomópont még nem ismeri a megbízást',
              _ => 'Az aláírt megbízás mentve',
            }),
            if (status == 'finalized')
              SelectableText(
                hu
                    ? 'Címzett jóváírása: ${ucsn(receipt!['amount'])}\n'
                          'Közösségi jutalék: ${ucsn(receipt!['commission'])}\n'
                          'Üzemeltetési díj: ${ucsn(receipt!['operations'])}\n'
                          'Küldő terhelése: ${ucsn(receipt!['debit'])}'
                    : 'Credited to recipient: ${ucsn(receipt!['amount'])}\n'
                          'Community commission: ${ucsn(receipt!['commission'])}\n'
                          'Operating fee: ${ucsn(receipt!['operations'])}\n'
                          'Debited from sender: ${ucsn(receipt!['debit'])}',
              ),
            if (receipt != null)
              SelectableText(
                'Megbízás: ${receipt!['payment']}' +
                    (receipt!['block'] == null
                        ? ''
                        : '\nBlokk: ${receipt!['block']}'),
              ),
            TextButton(
              onPressed: busy ? null : () => run(checkReceipt),
              child: const Text('Nyugta lekérése'),
            ),
            if (status == 'unknown' || status == null)
              TextButton(
                onPressed: busy ? null : () => run(deliver),
                child: const Text('Az eredeti megbízás újraküldése'),
              ),
            if (status == 'finalized' || status == 'not-included')
              TextButton(
                onPressed: busy
                    ? null
                    : () => run(() async {
                        previous = await widget.vault.saveTransfer(
                          previous,
                          null,
                        );
                        signed = null;
                        order = null;
                        receipt = null;
                      }),
                child: const Text('Új utalás'),
              ),
          ],
        ],
        if (busy) const LinearProgressIndicator(),
        if (error.isNotEmpty) Text(error),
      ],
    );
  }
}
