import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart'
    show SecretBoxAuthenticationError;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'vault.dart';
import 'account_panel.dart';
import 'community_panel.dart';
import 'send_panel.dart';

class UcsnKeyTile extends StatelessWidget {
  const UcsnKeyTile({super.key});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.key),
    title: const Text('UCSN • Tartós próbatárcák'),
    onTap: () => Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => const UcsnKeyPage())),
  );
}

class CakeDeviceUnlock {
  const CakeDeviceUnlock({
    required this.authenticate,
    required this.read,
    required this.write,
    required this.remove,
  });
  final Future<bool> Function(BuildContext) authenticate;
  final Future<String?> Function(String) read;
  final Future<void> Function(String, String) write;
  final Future<void> Function(String) remove;
}

class UcsnKeyPage extends StatefulWidget {
  const UcsnKeyPage({
    super.key,
    this.store,
    this.submitButton,
    this.openSource,
    this.addressQr,
    this.scanQr,
    this.deviceUnlock,
  });
  final Widget Function(BuildContext, String, VoidCallback?)? submitButton;
  final Future<bool> Function(Uri)? openSource;
  final Widget Function(String address, String label)? addressQr;
  final Future<String?> Function(BuildContext)? scanQr;
  final CakeDeviceUnlock? deviceUnlock;
  final VaultFile? store;

  @override
  State<UcsnKeyPage> createState() => _UcsnKeyPageState();
}

class _UcsnKeyPageState extends State<UcsnKeyPage> with WidgetsBindingObserver {
  final password = TextEditingController();
  final confirm = TextEditingController();
  final recovery = TextEditingController();
  VaultFile? store;
  VaultSession? session;
  bool exists = false, restoring = false, busy = false;
  int epoch = 0;
  String notice = '', exported = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    await _run(() async {
      final file =
          widget.store ??
          VaultFile(
            File(
              '${(await getApplicationSupportDirectory()).path}/ucsn-ws03/vault.v1',
            ),
          );
      final found = await file.file.exists();
      if (mounted) {
        store = file;
        exists = found;
      }
    });
  }

  Future<void> _run(Future<void> Function() task) async {
    if (busy) return;
    final start = epoch;
    setState(() {
      busy = true;
      notice = '';
      exported = '';
    });
    try {
      await task();
    } catch (error) {
      if (mounted && start == epoch) {
        notice = switch (error) {
          SecretBoxAuthenticationError() =>
            'Hibás jelmondat vagy sérült titkosított mentés.',
          FormatException() => 'A mentés formátuma hibás vagy ismeretlen.',
          FileSystemException() =>
            'A tárolót nem sikerült olvasni vagy írni. Ellenőrizd az elérhetőségét.',
          StateError(message: 'Vault full') =>
            'A próbatárban legfeljebb 64 tárca lehet.',
          StateError() =>
            'A tárcatár állapota megváltozott. Zárd be és nyisd meg újra.',
          _ => 'A műveletet nem sikerült befejezni.',
        };
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _lock() {
    epoch++;
    session?.close();
    session = null;
    password.clear();
    confirm.clear();
    recovery.clear();
    notice = exported = '';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      setState(_lock);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lock();
    password.dispose();
    confirm.dispose();
    recovery.dispose();
    super.dispose();
  }

  Future<void> _unlock() => _run(() async {
    final start = epoch;
    final pass = password.text;
    final backup = !exists && restoring ? recovery.text.trim() : null;
    if (!exists &&
        !restoring &&
        (pass.runes.length < 12 || pass != confirm.text)) {
      notice = 'Legalább 12 karakteres, egyező jelmondat szükséges.';
      return;
    }
    final opened = exists || restoring
        ? await VaultSession.open(store!, pass, backup: backup)
        : await VaultSession.create(store!, pass);
    if (!mounted || epoch != start) {
      opened.close();
      if (mounted) {
        exists = true;
        restoring = false;
      }
      return;
    }
    session = opened;
    exists = true;
    restoring = false;
    password.clear();
    confirm.clear();
    recovery.clear();
  });

  Future<void> _device({required bool enroll}) => _run(() async {
    final access = widget.deviceUnlock!;
    final start = epoch;
    final hu = Localizations.localeOf(context).languageCode == 'hu';
    final current = session;
    if (!await access.authenticate(context) || !mounted || start != epoch)
      return;
    if (enroll) {
      await current!.enrollDevice((id, value) async {
        if (!mounted || start != epoch) throw StateError('Locked');
        await access.write(id, value);
        if (!mounted || start != epoch || await access.read(id) != value) {
          await access.remove(id);
          throw StateError('Device storage unavailable');
        }
      });
      if (mounted && start == epoch)
        notice = hu ? 'Eszközfeloldás bekapcsolva.' : 'Device unlock enabled.';
    } else {
      final opened = await VaultSession.openOnDevice(store!, (id) async {
        if (!mounted || start != epoch) return null;
        return access.read(id);
      });
      if (!mounted || start != epoch) {
        opened?.close();
        return;
      }
      if (opened == null) {
        notice = hu
            ? 'Először jelmondattal nyisd meg a tárat és kapcsold be az eszközfeloldást.'
            : 'Unlock with the passphrase first and enable device unlock.';
        return;
      }
      password.clear();
      session = opened;
    }
  });

  Widget _submit(BuildContext context, String label) {
    final onPressed = busy ? null : _unlock;
    return widget.submitButton?.call(context, label, onPressed) ??
        FilledButton(onPressed: onPressed, child: Text(label));
  }

  Widget _secretField(TextEditingController ctl, String label) => TextField(
    controller: ctl,
    enabled: !busy,
    obscureText: true,
    autocorrect: false,
    enableSuggestions: false,
    enableIMEPersonalizedLearning: false,
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) {
    final s = session;
    final hu = Localizations.localeOf(context).languageCode == 'hu';
    final qrLabel = hu ? 'A tárcacím QR-kódja' : 'Wallet address QR code';
    return Scaffold(
      appBar: AppBar(title: const Text('UCSN • Tartós próbatárcák')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'WS03 próbatárca. Az S05 teszthálózaton tesztatomokat küldhetsz.',
            ),
            if (busy) const LinearProgressIndicator(),
            if (store == null && !busy)
              TextButton(
                onPressed: _load,
                child: const Text('Tároló újbóli megnyitása'),
              ),
            if (store != null && s == null) ...[
              if (!exists)
                CheckboxListTile(
                  title: const Text(
                    'Meglévő titkosított mentés visszaállítása',
                  ),
                  value: restoring,
                  onChanged: busy
                      ? null
                      : (v) => setState(() {
                          restoring = v!;
                          recovery.clear();
                          confirm.clear();
                        }),
                ),
              if (restoring)
                TextField(
                  controller: recovery,
                  enabled: !busy,
                  maxLines: 3,
                  maxLength: 8192,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'Titkosított mentés',
                  ),
                ),
              _secretField(
                password,
                exists || restoring
                    ? 'Jelmondat'
                    : 'Új jelmondat (legalább 12 karakter)',
              ),
              if (!exists && !restoring)
                _secretField(confirm, 'Jelmondat ismét'),
              if (exists && widget.deviceUnlock != null)
                TextButton(
                  onPressed: busy ? null : () => _device(enroll: false),
                  child: Text(
                    hu
                        ? 'Feloldás Cake PIN-nel vagy biometriával'
                        : 'Unlock with Cake PIN or biometrics',
                  ),
                ),
              _submit(
                context,
                exists
                    ? 'Feloldás'
                    : restoring
                    ? 'Visszaállítás'
                    : 'Első próbatárca létrehozása',
              ),
            ],
            if (s != null) ...[
              DropdownButton<int>(
                value: s.selected,
                items: [
                  for (var i = 0; i < s.addresses.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text('Próbatárca ${i + 1}'),
                    ),
                ],
                onChanged: busy ? null : (i) => _run(() => s.select(i!)),
              ),
              Row(
                children: [
                  Expanded(child: SelectableText(s.address)),
                  IconButton(
                    tooltip: hu ? 'Cím másolása' : 'Copy address',
                    icon: const Icon(Icons.copy),
                    onPressed: busy
                        ? null
                        : () => _run(() async {
                            final address = s.address;
                            await Clipboard.setData(
                              ClipboardData(text: address),
                            );
                            if (mounted && identical(session, s)) {
                              notice = hu
                                  ? 'A tárcacím a vágólapra került.'
                                  : 'Wallet address copied.';
                            }
                          }),
                  ),
                ],
              ),
              if (widget.addressQr case final buildQr?)
                ExpansionTile(
                  key: ValueKey('address-qr-${s.address}'),
                  leading: const Icon(Icons.qr_code),
                  title: Text(qrLabel),
                  children: [
                    Builder(builder: (_) => buildQr(s.address, qrLabel)),
                  ],
                ),
              AccountPanel(
                s.address,
                key: ValueKey('account-${s.address}'),
                collapsible: true,
                buildQr: widget.addressQr,
                signRequest: s.signReceiveRequest,
              ),
              ExpansionTile(
                key: ValueKey('ws06-${s.address}'),
                title: Text(
                  Localizations.localeOf(context).languageCode == 'hu'
                      ? 'Profil és közösségi értékelés'
                      : 'Profile and community ratings',
                ),
                children: [CommunityPanel(s, openSource: widget.openSource)],
              ),
              ExpansionTile(
                key: ValueKey(s.address),
                maintainState: false,
                title: const Text('Utalás az S05 teszthálózaton'),
                children: [
                  S05SendPanel(
                    s,
                    openSource: widget.openSource,
                    requestQr: widget.addressQr,
                    scanQr: widget.scanQr,
                  ),
                ],
              ),
              TextButton(
                onPressed: busy ? null : () => _run(s.addWallet),
                child: const Text('Másik próbatárca létrehozása'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => _run(() async {
                        final random = Random.secure();
                        final nonce = List.generate(
                          32,
                          (_) => random.nextInt(256),
                        );
                        final id = s.address;
                        final valid = await VaultSession.verify(
                          id,
                          nonce,
                          await s.signChallenge(nonce),
                        );
                        if (mounted && identical(session, s))
                          notice = valid
                              ? 'A kiválasztott tárca próbaaláírása érvényes.'
                              : 'Érvénytelen próbaaláírás.';
                      }),
                child: const Text('Próbaaláírás ellenőrzése'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => _run(() async {
                        final backup = await s.backup();
                        if (mounted && identical(session, s)) exported = backup;
                      }),
                child: const Text('Titkosított mentés megjelenítése'),
              ),
              if (exported.isNotEmpty) ...[
                const Text(
                  'Másold ki a teljes mentést. Az összes jelenlegi próbatárcát tartalmazza. A visszaállításhoz a jelmondat is szükséges.',
                ),
                SelectableText(exported),
              ],
              if (widget.deviceUnlock case final access?)
                ExpansionTile(
                  title: Text(hu ? 'Eszközfeloldás' : 'Device unlock'),
                  children: [
                    TextButton(
                      onPressed: busy ? null : () => _device(enroll: true),
                      child: Text(
                        hu
                            ? 'Engedélyezés ezen az eszközön'
                            : 'Enable on this device',
                      ),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _run(() async {
                              await access.remove(s.deviceKeyId);
                              if (mounted && identical(session, s))
                                notice = hu
                                    ? 'Eszközfeloldás kikapcsolva.'
                                    : 'Device unlock disabled.';
                            }),
                      child: Text(
                        hu
                            ? 'Eszközfeloldás kikapcsolása'
                            : 'Disable device unlock',
                      ),
                    ),
                  ],
                ),
              OutlinedButton(
                onPressed: busy ? null : () => setState(_lock),
                child: const Text('Zárolás'),
              ),
            ],
            if (notice.isNotEmpty) Text(notice),
          ],
        ),
      ),
    );
  }
}
