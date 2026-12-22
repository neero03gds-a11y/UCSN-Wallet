import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 's05.dart';
import 'recovery.dart';
import 'payment_route.dart';
import 'vault.dart';
import 'economy.dart' show MerchantReceipt, incomingNotice;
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

enum _PaymentMode { send, request, pay, shopOpen }

class S05SendPanel extends StatefulWidget {
  const S05SendPanel(
    this.vault, {
    super.key,
    this.openSource,
    this.requestQr,
    this.scanQr,
  });
  final Widget Function(String, String)? requestQr;
  final Future<String?> Function(BuildContext)? scanQr;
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
  final requestText = TextEditingController();
  _PaymentMode mode = _PaymentMode.send;
  String? recipientSignature;
  bool get issuing => mode == _PaymentMode.request;
  bool get opening => mode == _PaymentMode.pay || mode == _PaymentMode.shopOpen;
  ShopRequest? shop;
  Json? shopNotice;

  void resetShop() {
    shop = null;
    shopNotice = null;
    covered = false;
  }

  Future<Json?> checkShopNotice(S05Peer entry, ShopRequest request) async {
    final notice = await incomingNotice(
      entry,
      request.order.recipient,
      request.order.intent['height'] - 1,
      waitMs: 0,
    );
    return notice['payment'] == await request.paymentId ? notice : null;
  }

  Future<void> openShop(Json directory) async {
    resetShop();
    final request = await ShopRequest.verify(
      jsonDecode(requestText.text.trim()) as Json,
    );
    final entry = S05Peer.fromJson(directory);
    if (entry.network != request.order.intent['network'])
      throw StateError('Foreign payment network');
    final owner = widget.vault.address;
    if (owner != request.order.sender && owner != request.order.recipient)
      throw StateError('Wrong wallet');
    final notice = await checkShopNotice(entry, request);
    if (notice != null || owner == request.order.recipient) {
      if (!mounted) return;
      shop = request;
      shopNotice = notice ?? {'status': 'unconfirmed'};
      return;
    }
    final endpoint = await selectPaymentPeer(
      directory,
      area: area,
      request: request.order,
      preferredMember: request.member,
    );
    await request.order.checkFresh(endpoint);
    await rememberRoute(directory, endpoint);
    if (!mounted) return;
    shop = request;
    peer = endpoint;
    order = request.order;
  }

  TransferUnit unit = TransferUnit.atoms;
  S05Peer? peer, receiptPeer;
  ({S05Peer peer, S05Order order})? retryQuote;
  bool covered = false;
  S05Order? order;
  SignedTransfer? signed;
  Json? receipt;
  String? previous, routeSnapshot;
  bool lookup = false;
  RouteArea? lastArea;
  DateTime? areaTime;
  RouteArea? get area =>
      areaTime != null &&
          DateTime.now().difference(areaTime!) < const Duration(minutes: 10)
      ? lastArea
      : null;
  String areaStatus = '';

  Future<void> locate() async {
    try {
      final value = await const MethodChannel(
        'org.ucsn.wallet/route',
      ).invokeMethod<List<dynamic>>('area');
      lastArea = readArea(value);
      areaTime = DateTime.now();
    } on PlatformException {
      lastArea = null;
    } on MissingPluginException {
      lastArea = null;
    }
    if (mounted)
      areaStatus = area == null
          ? (hu
                ? 'Helyadat nélkül, válaszidő alapján.'
                : 'Using response time without location.')
          : (hu ? 'Közeli csomópontok előnyben.' : 'Nearby nodes preferred.');
  }

  String error = '';
  bool busy = false, loaded = false;

  @override
  void initState() {
    super.initState();
    run(load);
  }

  Future<void> load() async {
    final (raw, transfer) = await widget.vault.readTransfer();
    final (snapshot, routes) = await widget.vault.readRoutes();
    if (!mounted) return;
    routeSnapshot = snapshot;
    if (routes != null) profile.text = rememberedRoutes = jsonEncode(routes);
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

  Future<void> rememberRoute(Json directory, S05Peer endpoint) async {
    final nodes = List<Json>.from(directory['payment_peers'] ?? []);
    if (endpoint.host != directory['host'] ||
        endpoint.port != directory['port'] ||
        endpoint.member != directory['member']) {
      if (!nodes.any(
            (p) =>
                p['host'] == endpoint.host &&
                p['port'] == endpoint.port &&
                p['member'] == endpoint.member,
          ) &&
          nodes.length < 128) {
        nodes.add({
          'host': endpoint.host,
          'port': endpoint.port,
          'member': endpoint.member,
          if (endpoint.tlsDer != null) 'tls_der': endpoint.tlsDer,
          'network': endpoint.network,
        });
      }
    }
    final saved = {...directory, if (nodes.isNotEmpty) 'payment_peers': nodes};
    final raw = jsonEncode(saved);
    if (routeSnapshot != null && raw == rememberedRoutes) return;
    routeSnapshot = await widget.vault.saveRoutes(routeSnapshot, saved);
    rememberedRoutes = raw;
    if (mounted) profile.text = raw;
  }

  String? rememberedRoutes;
  Future<void> preview() async {
    resetShop();
    final directory = jsonDecode(profile.text) as Json;
    if (mode == _PaymentMode.shopOpen) {
      await openShop(directory);
      return;
    }
    if (mode == _PaymentMode.pay) {
      final raw = jsonDecode(requestText.text.trim()) as Json;
      if (raw.length != 2 ||
          !raw.containsKey('intent') ||
          !raw.containsKey('recipient_sig')) {
        throw const FormatException('Érvénytelen kérelem. / Invalid request.');
      }
      final intent = raw['intent'] as Json;
      final payee =
          'ws03-local-${base64Url.encode(unhex(intent['destination_key'] as String, 32))}';
      final request = S05Order(widget.vault.address, payee, intent);
      final approval = raw['recipient_sig'] as String;
      await request.checkRecipient(approval);
      final endpoint = await selectPaymentPeer(
        directory,
        area: area,
        request: request,
      );
      await request.checkFresh(endpoint);
      await rememberRoute(directory, endpoint);
      if (!mounted) return;
      peer = endpoint;
      order = request;
      recipientSignature = approval;
      return;
    }
    final target = readReceivingAddress(destination.text.trim());
    if (issuing && target.atoms != null) {
      throw FormatException(
        hu ? "A fizető címét add meg." : "Enter the payer address.",
      );
    }
    final int atoms;
    try {
      atoms = target.atoms ?? unit.parse(amount.text);
    } on FormatException {
      throw FormatException(amountError);
    }
    int? bps;
    final rate = commission.text.trim();
    if (mode == _PaymentMode.send && rate.isNotEmpty) {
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

    if (target.network != null && target.network != directory['network']) {
      throw const FormatException(
        'Másik UCSN-hálózat / Foreign payment network',
      );
    }
    final fixed = target.request;
    String? suggested;
    if (fixed != null) {
      await fixed.verify(target.signature!);
      if (const bool.fromEnvironment('UCSN_PING01') &&
          mode == _PaymentMode.send) {
        suggested = await probeReceiverRoute(directory, fixed);
      }
    }
    final endpoint = await selectPaymentPeer(
      directory,
      area: area,
      preferredMember: mode == _PaymentMode.send
          ? (suggested ?? target.member)
          : null,
      receiving: issuing,
    );
    if (fixed != null) {
      final notice = await incomingNotice(
        endpoint,
        fixed.address,
        fixed.durable ? 0 : fixed.height - 1,
        waitMs: 0,
        requestId: fixed.durable ? fixed.id : null,
        requestAtoms: fixed.atoms,
      );
      if (fixed.matches(notice)) {
        if (mounted) covered = true;
        return;
      }
    }
    final quote = await endpoint.quote(
      issuing ? target.address : widget.vault.address,
      issuing ? widget.vault.address : target.address,
      atoms,
      requestedBps: bps,
      shared: mode == _PaymentMode.request,
    );
    await rememberRoute(directory, endpoint);
    if (mounted) {
      peer = endpoint;
      order = fixed?.bind(quote) ?? quote;
    }
  }

  Future<void> approve() async {
    final vault = widget.vault;
    if (mode == _PaymentMode.request) {
      recipientSignature = await vault.approveSharedRequest(peer!, order!);
      return;
    }
    if (order!.intent['receiver_request'] case final String id) {
      final notice = await incomingNotice(
        peer!,
        order!.recipient,
        0,
        waitMs: 0,
        requestId: id,
        requestAtoms: order!.amount,
      );
      if (notice['status'] != 'idle') {
        if (mounted)
          setState(() {
            order = null;
            covered = true;
          });
        return;
      }
    }
    final transfer = await vault.signPayment(
      peer!,
      order!,
      recipientSignature: recipientSignature,
    );
    if (!mounted) return;
    final raw = await vault.saveTransfer(previous, transfer);
    if (!mounted) return;
    signed = transfer;
    previous = raw;
    setState(() {});
    await deliver();
  }

  ReadRoutes recovery(SignedTransfer transfer) {
    final directory = rememberedRoutes == null
        ? null
        : jsonDecode(rememberedRoutes!) as Json;
    return ReadRoutes(
      transfer.peer,
      directory?['network'] == transfer.peer.network
          ? directory!
          : transfer.peer.profile,
    );
  }

  Future<bool> requestAlreadyHeld(
    SignedTransfer transfer,
    S05Peer entry, {
    ReadRoutes? readRoutes,
  }) async {
    final id = transfer.order.intent['receiver_request'] as String?;
    if (id == null) return false;
    final notice =
        await (readRoutes ??
                (entry == transfer.peer
                    ? recovery(transfer)
                    : ReadRoutes(entry, entry.profile)))
            .read(
              (p) => incomingNotice(
                p,
                transfer.order.recipient,
                0,
                waitMs: 0,
                requestId: id,
                requestAtoms: transfer.order.amount,
              ),
            );
    if (!mounted || notice['status'] == 'idle') return false;
    final other = notice['payment'] != await transfer.order.paymentId;
    if (mounted)
      setState(() {
        covered = other;
        retryQuote = null;
      });
    return true;
  }

  Future<void> retrySaved({bool approve = false}) async {
    final original = signed!;
    final id = original.order.intent['receiver_request'] as String;
    final via = receiptPeer ?? original.peer;
    if (await requestAlreadyHeld(original, via)) return;
    if ((await (receiptPeer == null
                ? recovery(original)
                : ReadRoutes(via, via.profile))
            .receipt(original))['status'] !=
        'not-included') {
      throw StateError(
        'A korábbi megbízás még nincs lezárva. / Prior attempt unresolved.',
      );
    }
    if (!approve) {
      final directory = profile.text.trim().isEmpty
          ? original.peer.profile
          : jsonDecode(profile.text) as Json;
      if (directory['network'] != original.peer.network)
        throw StateError('Foreign payment network');
      final next = await selectPaymentPeer(directory, area: area);
      final fresh = await next.quote(
        original.order.sender,
        original.order.recipient,
        original.order.amount,
        requestedBps: original.order.basisPoints,
      );
      retryQuote = (
        peer: next,
        order: S05Order(fresh.sender, fresh.recipient, {
          ...fresh.intent,
          'nonce': id,
          'receiver_request': id,
        }),
      );
      return;
    }
    final choice = retryQuote!;
    if (await requestAlreadyHeld(original, choice.peer)) return;
    final replacement = await widget.vault.signPayment(
      choice.peer,
      choice.order,
    );
    final raw = await widget.vault.saveTransfer(previous, replacement);
    if (!mounted) return;
    setState(() {
      previous = raw;
      signed = replacement;
      order = choice.order;
      peer = choice.peer;
      receiptPeer = null;
      receipt = null;
      retryQuote = null;
      shopNotice = null;
      covered = false;
    });
    await deliver();
  }

  Future<void> deliver() async {
    final transfer = signed!;
    if (await requestAlreadyHeld(transfer, receiptPeer ?? transfer.peer)) {
      if (!covered && mounted) await checkReceipt();
      return;
    }
    try {
      receipt = await transfer.checkedReceipt(submit: true);
      if (receipt?['status'] == 'finalized') return;
    } catch (e) {
      if (interrupted(e)) {
        if (mounted) await checkReceipt();
        return;
      }
      if (e is! StateError) rethrow;
      if (transfer.order.intent['receiver_request'] == null) rethrow;
      await checkReceipt();
      if (covered ||
          receipt?['status'] == 'finalized' ||
          receipt?['status'] == 'pending' ||
          receipt?['status'] == 'not-included')
        return;
      rethrow;
    }
    if (mounted) await checkReceipt();
  }

  Future<void> reconnectReceipt() async {
    final transfer = signed!;
    final directory = jsonDecode(profile.text) as Json;
    final entry = S05Peer.fromJson(directory);
    if (entry.network != transfer.peer.network)
      throw const FormatException('Foreign payment network');
    if (await requestAlreadyHeld(transfer, entry) && covered) {
      receiptPeer = entry;
      return;
    }
    final reply = await transfer.checkedReceipt(via: entry);
    if (!mounted) return;
    receiptPeer = entry;
    receipt = reply;
    if (reply['status'] == 'unknown') {
      final producer = await selectPaymentPeer(
        directory,
        preferredMember: transfer.peer.member,
        requiredMember: transfer.peer.member,
      );
      if (producer.member == transfer.peer.member) {
        final next = SignedTransfer(
          producer,
          transfer.order,
          transfer.signature,
          transfer.recipientSignature,
        );
        final data = await next.checkedReceipt();
        final saved = await widget.vault.saveTransfer(previous, next);
        if (!mounted) return;
        signed = next;
        previous = saved;
        receiptPeer = producer;
        receipt = data;
      }
    }
  }

  Future<void> checkReceipt() async {
    final transfer = signed!;
    if (receipt?['status'] == 'finalized' || covered) return;
    final via = receiptPeer ?? transfer.peer;
    final routes = receiptPeer == null
        ? recovery(transfer)
        : ReadRoutes(via, via.profile);
    final merchant = transfer.order.intent['receiver_request'] != null;
    bool active() => mounted && !covered && identical(signed, transfer);
    Future<bool> taken() async =>
        await requestAlreadyHeld(transfer, via, readRoutes: routes) && covered;
    try {
      if (merchant && await taken()) return;
    } catch (e) {
      if (!interrupted(e)) rethrow;
    }
    if (!active()) return;
    try {
      await waitForReceipt(
        transfer,
        routes,
        initial: receipt,
        active: active,
        covered: merchant ? taken : null,
        progress: (reply) {
          if (active()) setState(() => receipt = reply);
        },
      );
    } catch (e) {
      if (!interrupted(e)) rethrow;
    }
    if (active() &&
        !{'finalized', 'not-included'}.contains(receipt?['status'])) {
      setState(
        () => error = hu
            ? 'A végleges nyugta még nem érkezett meg. A mentett megbízás újra ellenőrizhető.'
            : 'Awaiting final receipt. You can check the saved payment again.',
      );
    }
  }

  ReceivingAddress? get enteredAddress {
    try {
      return readReceivingAddress(destination.text.trim());
    } on FormatException {
      return null;
    }
  }

  Widget shopDetails(ShopRequest request) => SelectableText(
    [
      '${hu ? "Bolt csomópontja" : "Shop node"}: ${request.member}',
      if (request.reference.isNotEmpty)
        '${hu ? "Bolti hivatkozás" : "Shop reference"}: ${request.reference}',
      '${request.order.recipient} · ${TransferUnit.ucsn.format(request.order.amount, hu)} UCSN',
    ].join('\n'),
  );

  @override
  void dispose() {
    requestText.dispose();
    profile.dispose();
    destination.dispose();
    amount.dispose();
    commission.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = order;
    final export =
        mode == _PaymentMode.request &&
            recipientSignature != null &&
            quote != null
        ? jsonEncode({
            'intent': quote.intent,
            'recipient_sig': recipientSignature,
          })
        : null;
    final reservedText = hu
        ? 'Ezt a kérelmet már lefoglalták.'
        : 'This request has already been reserved.';
    final status = covered ? 'covered' : receipt?['status'];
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
            onChanged: (_) => setState(() {
              lookup = false;
              resetShop();
            }),
            enabled: !busy,
            decoration: const InputDecoration(
              labelText: 'S05 kapcsolati profil (JSON)',
            ),
          ),
          if (Platform.isIOS) ...[
            TextButton(
              onPressed: busy ? null : () => run(locate),
              child: Text(
                hu
                    ? 'Közeli csomópontok keresése hozzávetőleges hellyel'
                    : 'Find nearby nodes using approximate location',
              ),
            ),
            if (areaStatus.isNotEmpty) Text(areaStatus),
          ],
          DropdownButton<_PaymentMode>(
            value: mode,
            items: [
              DropdownMenuItem(
                value: _PaymentMode.send,
                child: Text(hu ? 'Utalás' : 'Transfer'),
              ),
              DropdownMenuItem(
                value: _PaymentMode.request,
                child: Text(
                  hu ? '50/50-es kérelem létrehozása' : 'Create 50/50 request',
                ),
              ),
              DropdownMenuItem(
                value: _PaymentMode.shopOpen,
                child: Text(
                  hu ? 'Korábbi bolti kód megnyitása' : 'Open legacy shop code',
                ),
              ),
              DropdownMenuItem(
                value: _PaymentMode.pay,
                child: Text(
                  hu ? '50/50-es kérelem fizetése' : 'Pay 50/50 request',
                ),
              ),
            ],
            onChanged: busy
                ? null
                : (value) => setState(() {
                    mode = value!;
                    resetShop();
                    lookup = false;
                    recipientSignature = null;
                    destination.clear();
                    requestText.clear();
                    error = '';
                  }),
          ),
          if (opening)
            TextField(
              controller: requestText,
              onChanged: (_) => setState(resetShop),
              enabled: !busy,
              decoration: InputDecoration(
                labelText: hu
                    ? 'Aláírt kérelem (JSON)'
                    : 'Signed request (JSON)',
              ),
            )
          else ...[
            TextField(
              controller: destination,
              onChanged: (_) => setState(() {
                lookup = false;
                resetShop();
              }),
              enabled: !busy,
              decoration: InputDecoration(
                labelText: issuing
                    ? (hu ? 'Fizető WS03 próbacíme' : 'Payer WS03 address')
                    : 'Címzett WS03 próbacíme',
              ),
            ),
            if (mode == _PaymentMode.send && widget.scanQr != null)
              TextButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(hu ? 'Fizetési QR beolvasása' : 'Scan payment QR'),
                onPressed: busy
                    ? null
                    : () => run(() async {
                        final code = await widget.scanQr!(context);
                        if (!mounted || code == null || code.isEmpty) return;
                        readReceivingAddress(code);
                        setState(() {
                          destination.text = code;
                          lookup = false;
                          resetShop();
                        });
                        if (enteredAddress?.request != null &&
                            profile.text.trim().isNotEmpty)
                          await preview();
                      }),
              ),
            if (enteredAddress != null && !lookup)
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
                lookupAddress: readReceivingAddress(
                  destination.text.trim(),
                ).address,
                openSource: widget.openSource,
              ),
            if (mode == _PaymentMode.send && enteredAddress?.atoms != null)
              Text(
                hu
                    ? 'Bolti vételár: ${ucsn(enteredAddress!.atoms!)}'
                    : 'Shop price: ${ucsn(enteredAddress!.atoms!)}',
              )
            else ...[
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
                  labelText: mode == _PaymentMode.request
                      ? '${hu ? "Kért bruttó összeg" : "Gross request"} (${unit.name})'
                      : unit == TransferUnit.ucsn
                      ? (hu
                            ? 'Küldendő összeg (UCSN)'
                            : 'Amount to send (UCSN)')
                      : 'Küldendő összeg (atom)',
                ),
              ),
            ],
            if (mode == _PaymentMode.send)
              TextField(
                controller: commission,
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: hu
                      ? 'Választott jutalék (%)'
                      : 'Custom commission (%)',
                  helperText: hu
                      ? 'Üresen a hálózati kulcs érvényes. Kedvezményes utaláshoz írj be 0,25-öt.'
                      : 'Leave blank for the network rate. Enter 0.25 for a discounted transfer.',
                ),
              ),
          ],
          TextButton(
            onPressed: busy ? null : () => run(preview),
            child: const Text('Utalás ellenőrzése'),
          ),
        ],
        if (quote == null && covered) Text(reservedText),
        if (quote == null && shopNotice != null && shop != null) ...[
          shopDetails(shop!),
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
          if (shop case final request?) shopDetails(request),
          if (signed == null && unit == TransferUnit.ucsn)
            Text(
              hu
                  ? 'Küldendő összeg: ${ucsn(quote.amount)}\nTeljes terhelés: ${ucsn(quote.total)}'
                  : 'Amount to send: ${ucsn(quote.amount)}\nTotal to pay: ${ucsn(quote.total)}',
            ),
          if (quote.shared)
            Text(
              hu
                  ? 'Fizető: ${quote.sender}\nKüldő jutaléka: ${ucsn(quote.senderLevy)}\nFogadó jutaléka: ${ucsn(quote.recipientLevy)}\nFogadó jóváírása: ${ucsn(quote.credit)}'
                  : 'Payer: ${quote.sender}\nSender share: ${ucsn(quote.senderLevy)}\nRecipient share: ${ucsn(quote.recipientLevy)}\nRecipient credit: ${ucsn(quote.credit)}',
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
            if (export != null) ...[
              if (widget.requestQr case final buildQr?)
                buildQr(
                  export,
                  hu ? 'Aláírt fizetési kérelem' : 'Signed payment request',
                ),
              SelectableText(export),
              TextButton(
                onPressed: () => Clipboard.setData(ClipboardData(text: export)),
                child: Text(
                  hu ? 'Aláírt kérelem másolása' : 'Copy signed request',
                ),
              ),
            ] else
              FilledButton(
                onPressed: busy ? null : () => run(approve),
                child: Text(
                  issuing
                      ? (hu ? 'Kérelem aláírása' : 'Sign request')
                      : 'Jóváhagyás, aláírás és küldés',
                ),
              ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => setState(() {
                      order = null;
                      resetShop();
                      recipientSignature = null;
                    }),
              child: const Text('Vissza a szerkesztéshez'),
            ),
          ] else ...[
            Text(switch (status) {
              'finalized' => 'Végleges nyugta',
              'pending' => 'Függőben – véglegesítésre vár',
              'covered' => reservedText,
              'not-included' => 'Másik megbízás került a blokkba',
              'unknown' => 'A csomópont még nem ismeri a megbízást',
              _ => 'Az aláírt megbízás mentve',
            }),
            if (status == 'finalized')
              SelectableText(
                hu
                    ? 'Címzett jóváírása: ${ucsn(receipt!['credit'] ?? receipt!['amount'])}\n'
                          'Közösségi jutalék: ${ucsn(receipt!['commission'])}\n'
                          'Üzemeltetési díj: ${ucsn(receipt!['operations'])}\n'
                          'Küldő terhelése: ${ucsn(receipt!['debit'])}'
                    : 'Credited to recipient: ${ucsn(receipt!['credit'] ?? receipt!['amount'])}\n'
                          'Community commission: ${ucsn(receipt!['commission'])}\n'
                          'Operating fee: ${ucsn(receipt!['operations'])}\n'
                          'Debited from sender: ${ucsn(receipt!['debit'])}',
              ),
            if (status != 'finalized' && status != 'not-included')
              ExpansionTile(
                title: Text(
                  hu
                      ? 'Kapcsolódás másik csomóponthoz'
                      : 'Connect through another node',
                ),
                children: [
                  TextField(
                    controller: profile,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: hu
                          ? 'S05 kapcsolati profil (JSON)'
                          : 'S05 connection profile (JSON)',
                    ),
                  ),
                  TextButton(
                    onPressed: busy ? null : () => run(reconnectReceipt),
                    child: Text(
                      hu
                          ? 'Eredeti megbízás keresése'
                          : 'Find original payment',
                    ),
                  ),
                ],
              ),
            if (!covered && receipt != null)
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
            if (status == 'not-included' &&
                signed?.order.intent['receiver_request'] != null) ...[
              TextButton(
                onPressed: busy ? null : () => run(() => retrySaved()),
                child: Text(
                  hu
                      ? 'Új ajánlat a mentett kérelemhez'
                      : 'Get a fresh quote for saved request',
                ),
              ),
              if (retryQuote case final choice?) ...[
                Text(
                  '${choice.order.recipient} · ${ucsn(choice.order.amount)} · ${hu ? "Teljes terhelés" : "Total debit"}: ${ucsn(choice.order.total)}',
                ),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => run(() => retrySaved(approve: true)),
                  child: Text(
                    hu ? 'Újrapróbálás jóváhagyása' : 'Approve retry',
                  ),
                ),
              ],
            ],
            if (status == 'covered' ||
                status == 'finalized' ||
                status == 'not-included')
              TextButton(
                onPressed: busy
                    ? null
                    : () => run(() async {
                        previous = await widget.vault.saveTransfer(
                          previous,
                          null,
                        );
                        resetShop();
                        mode = _PaymentMode.send;
                        recipientSignature = null;
                        requestText.clear();
                        signed = null;
                        retryQuote = null;
                        receiptPeer = null;
                        order = null;
                        receipt = null;
                      }),
                child: const Text('Új utalás'),
              ),
          ],
        ],
        if (shopNotice case final notice?) ...[
          Text(switch (notice['status']) {
            'held' => hu ? 'Foglalás igazolva' : 'Verified hold',
            'finalized' =>
              hu ? 'Fizetés véglegesen jóváírva' : 'Payment credited',
            _ =>
              hu
                  ? 'Ehhez a kódhoz még nincs igazolt fizetés'
                  : 'No verified payment for this code',
          }),
          if (notice['payment'] case final String id)
            SelectableText('${hu ? "Fizetési azonosító" : "Payment ID"}: $id'),
        ],
        if (busy) const LinearProgressIndicator(),
        if (error.isNotEmpty) Text(error),
      ],
    );
  }
}
