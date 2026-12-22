import "dart:convert";
import "dart:io";

import "package:cake_wallet/di.dart";
import "package:cake_wallet/main.dart" as cake;
import "package:cake_wallet/new-ui/pages/settings_page.dart";
import "package:cake_wallet/store/app_store.dart";
import "package:cake_wallet/ucsn_lab/ws03/account_panel.dart";
import "package:cake_wallet/ucsn_lab/ws03/economy.dart";
import "package:cake_wallet/ucsn_lab/ws03/key_page.dart";
import "package:cake_wallet/ucsn_lab/ws03/payment_route.dart";
import "package:cake_wallet/ucsn_lab/ws03/s05.dart";
import "package:cake_wallet/ucsn_lab/ws03/send_panel.dart";
import "package:cw_core/wallet_type.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:integration_test/integration_test.dart";
import "package:path_provider/path_provider.dart";
import "package:qr_flutter/qr_flutter.dart";

import "core/app_launcher.dart";
import "robots/home_page_robot.dart";
import "ws03_ui_test.dart" as host;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  integrationTest("Native Cake merchant checkout", (t) async {
    final dir = (await getApplicationDocumentsDirectory()).path;
    File file(String name) => File("$dir/$name.json");
    void emit(String name, Json data) {
      final tmp = file("$name-tmp");
      tmp.writeAsStringSync(jsonEncode(data), flush: true);
      tmp.renameSync(file(name).path);
    }

    final config = jsonDecode(file("config").readAsStringSync()) as Json;
    final shop = config["role"] == "shop";
    final cut = config["scenario"] == "cut";
    String step = "startup";
    final original = FlutterError.onError;
    Future<void> wait(String what, bool Function() ok) async {
      step = what;
      final end = DateTime.now().add(const Duration(seconds: 1200));
      while (!ok()) {
        if (DateTime.now().isAfter(end)) {
          throw StateError("Timeout $what");
        }
        await t.pump(Duration(milliseconds: what == "profile" ? 350 : 45));
      }
    }

    Future<Json> input(String key) async {
      await wait(key, () => file(key).existsSync());
      return jsonDecode(file(key).readAsStringSync()) as Json;
    }

    bool has(String text) => t.any(find.text(text));
    Future<void> show(Finder target) async {
      if (!t.any(target)) {
        await t.scrollUntilVisible(
          target,
          160,
          scrollable: find
              .descendant(of: find.byType(UcsnKeyPage), matching: find.byType(Scrollable))
              .first,
          maxScrolls: 30,
        );
      }
      await t.ensureVisible(target);
      await t.pump(const Duration(milliseconds: 200));
    }

    Future<void> tap(String text) async {
      step = "tap $text";
      await show(find.text(text));
      await t.tap(find.text(text));
      await t.pump(const Duration(milliseconds: 360));
    }

    Future<void> enter(Finder field, String value) async {
      await show(field);
      await t.enterText(field, value);
      await SystemChannels.textInput.invokeMethod<void>("TextInput.hide");
      await t.pump(const Duration(milliseconds: 200));
    }

    String label(String prefix) => t
        .widget<SelectableText>(
          find
              .byWidgetPredicate(
                (w) => w is SelectableText && (w.data?.startsWith(prefix) ?? false),
              )
              .first,
        )
        .data!;
    const ok = "Végleges nyugta";
    const blocked = "This request has already been reserved.";
    const confirm = "Jóváhagyás, aláírás és küldés";
    try {
      step = "cake-root";
      await AppLauncher(t).launchApp(testKey: "ucsn_native_merchant");
      expect(find.byType(cake.App), findsOneWidget);
      step = "host-wallet";
      emit("launched", {"cake": true});
      await host.openDisposableHostWallet(t);
      final home = HomePageRobot(t);
      await home.isDisplayed();
      expect(getIt.get<AppStore>().wallet?.type, WalletType.solana);
      emit("dashboard", {"ok": true});
      await home.openSettingsSheet();
      final tile = find.descendant(
        of: find.byType(SettingsMainPage),
        matching: find.text("UCSN • Tartós próbatárcák"),
      );
      await wait("settings", () => t.any(tile));
      await t.ensureVisible(tile);
      await t.tap(tile);
      await wait("fresh-vault", () => t.any(find.byType(UcsnKeyPage)) && has(host.newVault));
      final fields = find.byType(TextField);
      await enter(fields.first, host.pass);
      await enter(fields.last, host.pass);
      await tap(host.newVault);
      await wait("created", () => t.any(find.byType(DropdownButton<int>)));
      final address = label("ws03-local-");
      emit("ready", {"owner": publicHex(address), "cake": true, "os": Platform.operatingSystem});
      final profile = await input("profile");
      if (shop) {
        await tap("Balance and history");
        final account = find.byType(AccountPanel);
        final inputs = find.descendant(of: account, matching: fields);
        await enter(inputs.first, jsonEncode(profile));
        await tap("Refresh");
        await wait("empty shop", () => has("Confirmed balance: 0.00000000 UCSN"));
        await tap("Receive QR with my node");
        await enter(inputs.last, "0.01");
        await tap("Create payment QR");
        final qr = find.descendant(of: account, matching: find.byType(QrImageView));
        await wait("signed QR", () => has("Copy payment request") && t.any(qr));
        await show(qr);
        emit("qr", {"request": label("Request ID: ").substring(12)});
        if (cut) {
          await wait("hold", () => has("Verified hold for this request"));
          expect(find.text("Confirmed balance: 0.00000000 UCSN"), findsOneWidget);
          expect(find.text("Pending incoming: 0.01000000 UCSN"), findsOneWidget);
          emit("held", {"payment": label("Payment ID: ").substring(12)});
          await wait(
            "offline",
            () => has("Disconnected. Showing the last known state. Reconnecting…"),
          );
          void offline() {
            expect(find.text("Incoming transfer held · 0.01000000 UCSN · #1"), findsOneWidget);
            expect(find.text("Pending incoming: 0.01000000 UCSN"), findsOneWidget);
            expect(find.text("Confirmed balance: 0.00000000 UCSN"), findsOneWidget);
            expect(find.text("Payment finalized for this request"), findsNothing);
          }

          offline();
          emit("offline", {
            "pending": 1000000,
            "confirmed": 0,
            "payment": label("Payment ID: ").substring(12),
          });
          await input("recheck");
          offline();
          emit("still-held", {"held": true});
        }
        await wait(
          "shop credit",
          () =>
              has("Payment finalized for this request") &&
              has("Confirmed balance: 0.01000000 UCSN") &&
              has("Pending incoming: 0.00000000 UCSN"),
        );
        final id = label("Payment ID: ").substring(12);
        await show(find.text("Confirmed balance: 0.01000000 UCSN"));
        await input("history");
        await tap("Refresh");
        await wait(
          "shop history",
          () => has("0.01000000 UCSN · #1") && !t.any(find.byType(LinearProgressIndicator)),
        );
        expect(find.text("0.01000000 UCSN · #1"), findsOneWidget);
        expect(find.textContaining("Payment: $id"), findsOneWidget);
        emit("done", {"payment": id, "confirmed": 1000000, "pending": 0, "credits": 1});
      } else {
        await tap("Utalás az S05 teszthálózaton");
        final sender = find.byType(S05SendPanel);
        final inputs = find.descendant(of: sender, matching: fields);
        await wait("send panel", () => t.any(inputs));
        await enter(inputs.first, jsonEncode(profile));
        final code = (await input("scan"))["code"] as String;
        final target = readReceivingAddress(code);
        expect(target.atoms, 1000000);
        await enter(inputs.at(1), code);
        await tap("Utalás ellenőrzése");
        await wait("quote", () => has(confirm) && !t.any(find.byType(LinearProgressIndicator)));
        await show(find.text(confirm));
        emit("preview", {"request": target.request!.id});
        await input("go");
        await t.tap(find.text(confirm));
        emit("approved", {"button": confirm});
        final end = DateTime.now().add(const Duration(seconds: 180));
        step = "payer proof";
        while (!has(ok) && !has(blocked)) {
          if (DateTime.now().isAfter(end)) {
            throw StateError("unresolved");
          }
          await t.pump(const Duration(milliseconds: 80));
          if (cut && has("Nyugta lekérése") && !t.any(find.byType(LinearProgressIndicator))) {
            await tap("Nyugta lekérése");
          }
        }
        final vault = t.widget<S05SendPanel>(sender).vault;
        final transfer = (await vault.readTransfer()).$2;
        if (has(blocked)) {
          expect(find.text(ok), findsNothing);
          expect(find.text("Payment credited"), findsNothing);
          expect(find.textContaining("Credited to recipient:"), findsNothing);
          await show(find.text(blocked));
          emit("done", {"ui": blocked, "attempt": await transfer?.order.paymentId});
        } else {
          expect(find.text(blocked), findsNothing);
          await show(find.text(ok));
          final before = await transfer!.checkedReceipt();
          expect(before["status"], "finalized");
          expect(before["payment"], await transfer.order.paymentId);
          expect(transfer.order.intent["receiver_request"], target.request!.id);
          expect(find.textContaining('Megbízás: ${before["payment"]}'), findsOneWidget);
          if (cut) {
            final replay = await transfer.checkedReceipt(submit: true);
            expect(replay, before);
          }
          emit("done", {"ui": ok, "receipt": before, "replay_equal": cut ? true : null});
        }
      }
      await input("finish");
      expect(t.takeException(), isNull);
      emit("complete", {"passed": true});
    } catch (e) {
      emit("failure", {"step": step, "error": e.runtimeType.toString()});
      rethrow;
    } finally {
      FlutterError.onError = original;
    }
  });
}
