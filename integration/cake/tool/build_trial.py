"""Build a manually usable full Cake trial on its native host."""
import argparse
import hashlib
import json
import platform
import plistlib
import shutil
import subprocess
import tempfile
from pathlib import Path

CAKE_REV = "aca188cc41874c86157f5bfa88364626188861b5"
WINDOWS = "windows-x64"
MAC = "macos-arm64"
IOS = "ios-simulator-arm64"


def archive(source, target, dest):
    if target == WINDOWS:
        directory = source / "build/windows/x64/runner/Release"
        exe, = directory.glob("*.exe")
        if not (directory / "flutter_windows.dll").is_file() or not (directory / "data/flutter_assets").is_dir():
            raise ValueError(f"Incomplete Flutter distribution in {exe.parent}")
        shutil.make_archive(str(dest.with_suffix("")), "zip", directory)
        return exe.name
    if target == MAC:
        bundle, = (source / "build/macos/Build/Products/Release").glob("*.app")
        contents = bundle / "Contents"
    else:
        bundle = source / "build/ios/iphonesimulator/Runner.app"
        contents = bundle
    with (contents / "Info.plist").open("rb") as stream:
        info = plistlib.load(stream)
    sdk = "MacOSX" if target == MAC else "iPhoneSimulator"
    if sdk not in info.get("CFBundleSupportedPlatforms", []):
        raise ValueError(f"Expected a {sdk} application")
    binary = (contents / "MacOS" if target == MAC else contents) / info["CFBundleExecutable"]
    subprocess.run(["lipo", binary, "-verify_arch", "arm64"], check=True)
    subprocess.run(["ditto", "-c", "-k", "--sequesterRsrc", "--keepParent", bundle, dest], check=True)
    return bundle.name


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", choices=(WINDOWS, MAC, IOS))
    parser.add_argument("--source", type=Path, required=True, help="Prepared, disposable Cake checkout")
    parser.add_argument("--out", type=Path, required=True, help="New directory for this package")
    parser.add_argument("--series", choices=("ws03", "ws06"), default="ws03", help="Package series")
    args = parser.parse_args()
    target, source, out = args.target, args.source.resolve(), args.out.resolve()
    system, arch = platform.system(), platform.machine().lower()
    if not ((target == WINDOWS and system == "Windows" and arch in ("amd64", "x86_64")) or
            (target != WINDOWS and system == "Darwin" and arch == "arm64")):
        parser.error("Use a native Windows x64 or Apple silicon host matching the target")
    if out.exists() or out.is_relative_to(source):
        parser.error("Choose a new output directory outside the Cake checkout")
    revision = subprocess.check_output(["git", "-C", source, "rev-parse", "HEAD"], text=True).strip()
    if revision != CAKE_REV:
        parser.error("Unexpected Cake revision")
    settings = source / "lib/new-ui/pages/settings_page.dart"
    if ("UCSN_WS03_TRIAL" not in settings.read_text(encoding="utf-8") or
            not (source / "assets/images/ucsn_coin.png").is_file()):
        parser.error("Stage the WS03 overlay and its coin icon first")
    if args.series == "ws06":
        staged = source / "lib/ucsn_lab/ws03"
        overlay = Path(__file__).resolve().parents[1] / "keys/lib/ucsn_lab/ws03"
        for name in ("send_panel.dart", "community_panel.dart", "s05.dart", "vault.dart", "key_page.dart"):
            if (staged / name).read_bytes() != (overlay / name).read_bytes():
                parser.error(f"Staged WS06 source differs from the wallet checkout: {name}")
    wallet_rev = subprocess.check_output(["git", "-C", Path(__file__).resolve().parent,
                                          "rev-parse", "HEAD"], text=True).strip()
    build = {WINDOWS: ["windows", "--release"], MAC: ["macos", "--release"],
             IOS: ["ios", "--simulator", "--debug"]}[target]
    flutter = shutil.which("flutter")
    if not flutter:
        parser.error("Flutter is missing from PATH")
    version = json.loads(subprocess.check_output([flutter, "--version", "--machine"], text=True))
    if version["frameworkVersion"] != "3.41.9":
        parser.error("Use Flutter 3.41.9 with this Cake revision")
    subprocess.run([flutter, "build", *build, "--no-pub", "--target=lib/main.dart",
                    "--dart-define=UCSN_WS03_TRIAL=true"], cwd=source, check=True)
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out.parent) as tmp:
        package_dir = Path(tmp) / "ready"
        package_dir.mkdir()
        package = package_dir / f"ucsn-{args.series}-{target}.zip"
        entry = archive(source, target, package)
        digest = hashlib.sha256()
        with package.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                digest.update(chunk)
        manifest = {"target": target, "entry": entry, "file": package.name, "sha256": digest.hexdigest(),
                    "walletRevision": wallet_rev, "cakeRevision": revision, "flutter": version["frameworkVersion"]}
        (package_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
        package_dir.rename(out)
    print(out / package.name)


if __name__ == "__main__":
    main()
