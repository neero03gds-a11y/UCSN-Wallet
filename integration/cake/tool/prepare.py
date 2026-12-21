"""Verify Cake v6.6.1 source files and prepare a local, offline test target."""
import argparse
import hashlib
import json
import plistlib
from pathlib import Path
import shutil
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SETTINGS = "lib/new-ui/pages/settings_page.dart"
PICKER = "lib/src/screens/new_wallet/new_wallet_type_page.dart"
PICKER_ANCHOR = "            Expanded(\n              child: SingleChildScrollView("
PICKER_TILE = """            if (kDebugMode && const bool.fromEnvironment('UCSN_LAB') &&
                widget.isCreate && !widget.isHardwareWallet)
              const UcsnLabTile(fromPicker: true),
"""
ANCHOR = "                  for (final (index, section) in _sections(context).indexed) ...["
IMPORTS = """import "package:flutter/foundation.dart" show kDebugMode;
import "package:cake_wallet/ucsn_lab/lab_page.dart";
"""
KEY_IMPORT = '''import "package:cake_wallet/ucsn_lab/ws03/key_page.dart";
import "package:cake_wallet/src/widgets/primary_button.dart";
import "package:cake_wallet/src/screens/auth/auth_page.dart" show AuthPageState;
import "package:url_launcher/url_launcher.dart" as ws06links;
import "package:qr_flutter/qr_flutter.dart" as ucsnQr;
import "package:cake_wallet/entities/qr_scanner.dart" as ucsnScan;
import "package:cake_wallet/utils/permission_handler.dart" as ucsnCamera;
import "package:permission_handler_platform_interface/permission_handler_platform_interface.dart" as ucsnPermissions;
'''
TILE = """                  if (kDebugMode && const bool.fromEnvironment('UCSN_LAB'))
                    const UcsnLabTile(),
"""
KEY_ROW = """            if ((kDebugMode && const bool.fromEnvironment('UCSN_LAB')) ||
                const bool.fromEnvironment('UCSN_WS03_TRIAL'))
              "ucsn_ws03": [
                ListItemRegularRow(
                  keyValue: "ucsn_ws03",
                  testId: "settings_ucsn_trial_wallets",
                  label: "UCSN • Tartós próbatárcák",
                  iconPath: "assets/images/ucsn_coin.png",
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(builder: (_) => UcsnKeyPage(
                      deviceUnlock: authService.settingsStore.useTOTP2FA ? null : CakeDeviceUnlock(
                        authenticate: (pageContext) async {
                          if (authService.settingsStore.useTOTP2FA || !await authService.canAuthenticate() || !pageContext.mounted) return false;
                          var accepted = false;
                          await Navigator.of(pageContext, rootNavigator: true).pushNamed<void>(
                            Routes.auth, arguments: (bool ok, AuthPageState page) {
                              if (ok && !accepted) { accepted = true; page.close(); }
                            },
                          );
                          return accepted && !authService.settingsStore.useTOTP2FA;
                        },
                        read: (id) => authService.secureStorage.read(key: id),
                        write: (id, value) => authService.secureStorage.write(key: id, value: value),
                        remove: (id) => authService.secureStorage.delete(key: id),
                      ),
                      scanQr: (ctx) async {
                        final ok = await ucsnCamera.PermissionHandler.checkPermission(ucsnPermissions.Permission.camera, ctx);
                        if (!ok || !ctx.mounted) return null;
                        return ucsnScan.presentQRScanner(ctx);
                      },
                      addressQr: (address, label) => ucsnQr.QrImageView(
                        data: address,
                        size: 232,
                        padding: const EdgeInsets.all(28),
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        semanticsLabel: label,
                      ),
                      openSource: (uri) => ws06links.launchUrl(uri, mode: ws06links.LaunchMode.externalApplication),
                      submitButton: (context, label, action) => PrimaryButton(
                        text: label,
                        color: Theme.of(context).colorScheme.primary,
                        textColor: Theme.of(context).colorScheme.onPrimary,
                        onPressed: action,
                        isDisabled: action == null,
                      ),
                    )),
                  ),
                ),
              ],
"""


def stage_route_area(tree):
    runner = tree / "ios/Runner"
    delegate = runner / "AppDelegate.swift"
    text = delegate.read_text()
    anchor = "    installUcsnPush("
    if text.count(anchor) != 1:
        raise ValueError("Missing UCSN messenger installation")
    start = text.index(anchor)
    line = text[start:text.index("\n", start)]
    delegate.write_text("import CoreLocation\n" + text.replace(line, line + "\n" +
                        line.replace("installUcsnPush", "UcsnRouteArea.install")) +
                        "\n" + (ROOT / "routing/area.swift.inc").read_text())
    # Cake generates Info.plist from InfoBase.plist during iOS configuration.
    for plist in (runner / "InfoBase.plist", *runner.glob("Info.plist")):
        info = plistlib.loads(plist.read_bytes())
        info.setdefault("NSLocationWhenInUseUsageDescription",
                        "Allow approximate location to find nearby UCSN payment nodes.")
        plist.write_bytes(plistlib.dumps(info))


def stage_push(tree):
    delegate = tree / "ios/Runner/AppDelegate.swift"
    entitlement = tree / "ios/Runner/Runner.entitlements"
    text = delegate.read_text()
    anchor = "    let messenger = engineBridge.applicationRegistrar.messenger()"
    if text.count(anchor) != 1 or text.count("private func keyWindow()") != 1:
        raise ValueError("Unexpected Cake iOS app delegate")
    methods = (ROOT / "push/receiver.swift.inc").read_text()
    delegate.write_text(text.replace(anchor, anchor + "\n    installUcsnPush(messenger)")
                        .replace("private func keyWindow()", methods + "\nprivate func keyWindow()"))
    with entitlement.open("rb") as stream:
        rules = plistlib.load(stream)
    rules.setdefault("aps-environment", "development")
    entitlement.write_bytes(plistlib.dumps(rules))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cake", type=Path, help="Unmodified Cake v6.6.1 source directory")
    parser.add_argument("--stage", type=Path, help="Create a new Cake source copy with the debug menu")
    args = parser.parse_args()
    base = args.cake.resolve()
    if (base / "lib").is_symlink() or (base / "lib/new-ui").is_symlink() or (base / "lib/new-ui/pages").is_symlink():
        parser.error("Use an unmodified Cake checkout without linked menu directories")
    files = json.loads((ROOT / "tool" / "sources.json").read_text(encoding="utf-8"))
    for name, expected in files.items():
        path = base / name
        if path.resolve() != path or not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != expected:
            parser.error(f"Missing or changed Cake v6.6.1 source: {name}")
    picker = (base / PICKER).read_text(encoding="utf-8")
    if picker.count(PICKER_ANCHOR) != 1:
        parser.error("Expected a single new wallet insertion point")
    settings = (base / SETTINGS).read_text(encoding="utf-8")
    if settings.count(ANCHOR) != 1:
        parser.error("Expected a single settings menu insertion point")

    # Keep upstream files byte-identical. Only include the Money/Balance import
    # closure so these tests need neither unrelated native coins nor a node.
    target = ROOT / ".cake" / "cw_core"
    for name in files:
        if name.startswith("cw_core/lib/") or name == "LICENSE.md":
            output = target / name.removeprefix("cw_core/")
            output.parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(base / name, output)
    (target / "pubspec.yaml").write_text("""name: cw_core
publish_to: none
version: 0.0.1
environment:
  sdk: '>=3.11.0 <4.0.0'
dependencies:
  collection: 1.19.1
  intl: 0.20.2
""", encoding="utf-8")
    print(f"Verified {len(files)} Cake source files, prepared Money and Balance")
    if args.stage:
        dest = args.stage.resolve()
        if dest.exists() or dest.is_relative_to(base):
            parser.error("Choose a new path outside the Cake source tree")
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            tree = Path(tmp) / "cake"
            shutil.copytree(base, tree, symlinks=True,
                            ignore=shutil.ignore_patterns(".git", ".dart_tool", "build"))
            shutil.copytree(ROOT / "lib/ucsn_lab", tree / "lib/ucsn_lab")
            shutil.copytree(ROOT / "keys/lib/ucsn_lab/ws03", tree / "lib/ucsn_lab/ws03")
            stage_push(tree)
            stage_route_area(tree)
            asset = "assets/images/ucsn_coin.png"
            shutil.copyfile(ROOT.parents[1] / "docs/images/UCSN-Coin_rez-cian.png", tree / asset)
            group = '            "wallet_general": _buildRows(context, _sectionsResolver.walletGeneral(S.of(context))),'
            if settings.count(group) != 1:
                parser.error("Expected one Cake general wallet settings group")
            settings = settings.replace(group, KEY_ROW + group)
            (tree / SETTINGS).write_text(KEY_IMPORT + IMPORTS + settings.replace(ANCHOR, TILE + ANCHOR), encoding="utf-8")
            (tree / PICKER).write_text(IMPORTS + picker.replace(PICKER_ANCHOR, PICKER_TILE + PICKER_ANCHOR), encoding="utf-8")
            tree.rename(dest)
        print(f"Staged Cake debug sources in {dest}. Original unchanged.")


if __name__ == "__main__":
    main()
