// Simulator-only Cake entrypoint. This file is never staged in a distributable build.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cake_wallet/ucsn_lab/ws03/account_panel.dart';
import 'package:cake_wallet/ucsn_lab/ws03/s05.dart';
import 'package:cake_wallet/ucsn_lab/ws03/vault.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final docs = await getApplicationDocumentsDirectory();
  final store = VaultFile(File('${docs.path}/ws08-vault'));
  const password = 'Disposable simulator wallet';
  final session = await store.file.exists() ? await VaultSession.open(store,password) : await VaultSession.create(store,password);
  final address = session.address;
  session.close();
  final owner = File('${docs.path}/ws08-owner.json');
  if(!await owner.exists()) {
    await owner.writeAsString(jsonEncode({'owner':publicHex(address)}));
  }
  runApp(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:AccountPanel(address)))));
  final settings = File('${docs.path}/ws08-profile.json');
  if(!await settings.exists()) return;
  // This CI hook previously installed the same profile the user's APNs export
  // would have saved. AccountPanel restores and reads it through its normal path.
  final until = DateTime.now().add(const Duration(seconds:60));
  while(DateTime.now().isBefore(until)) {
    await Future<void>.delayed(const Duration(milliseconds:150));
    final labels=<String>[];
    void visit(Element e) {
      final w=e.widget;
      if(w is Text && w.data != null) labels.add(w.data!);
      e.visitChildElements(visit);
    }
    visit(WidgetsBinding.instance.rootElement!);
    if(labels.contains('Confirmed balance: 0.01000000 UCSN') &&
       labels.where((s)=>s=='0.01000000 UCSN · #1').length==1 &&
       labels.contains('Pending incoming: 0.00000000 UCSN')) {
      final ids = await const MethodChannel('org.ucsn.wallet/alerts').invokeListMethod<String>('ciDelivered');
      final file=File('${docs.path}/ws08-reopened.tmp');
      await file.writeAsString(jsonEncode({'ui_incoming_rows':1,'confirmed_atoms':1000000,'delivered_ids':ids}));
      await file.rename('${docs.path}/ws08-reopened.json');
      return;
    }
  }
  throw StateError('Cake did not display the single reopened credit');
}
