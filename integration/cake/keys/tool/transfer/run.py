"""Build the isolated WS03 Flutter host and exercise the native vault implementation."""
import argparse
import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import time

KEYS = Path(__file__).resolve().parents[2]


def run(*args, **kwargs):
    return subprocess.run(list(map(str, args)), check=True, **kwargs)


def sim(*args):
    return run("xcrun", "simctl", *args, capture_output=True, text=True).stdout.strip()


def ios_trial(app, work):
    devices = json.loads(sim("list", "devices", "available", "-j"))["devices"]
    iphones = [d for runtime, entries in devices.items() if ".iOS-" in runtime
               for d in entries if d["name"].startswith("iPhone") and d.get("isAvailable")]
    if not iphones:
        raise RuntimeError("No available iPhone simulator")
    phone = next((d for d in iphones if d["state"] == "Booted"), iphones[0])
    device = phone["udid"]
    print(f"iOS target: {phone['name']}, {device}", flush=True)
    if phone["state"] != "Booted":
        sim("boot", device)
    sim("bootstatus", device, "-b")
    with (app / "Info.plist").open("rb") as file:
        bundle = plistlib.load(file)["CFBundleIdentifier"]
    sim("install", device, app)
    try:
        container = Path(sim("get_app_container", device, bundle, "data"))
        result = container / "Documents/result.json"
        if result.exists():
            raise RuntimeError("Simulator destination already contains a result")
        sim("launch", device, bundle)
        deadline = time.monotonic() + 180
        while not result.exists():
            if time.monotonic() >= deadline:
                raise TimeoutError("Simulator produced no transfer result")
            time.sleep(1)
        shutil.copyfile(result, work / "result.json")
    finally:
        sim("uninstall", device, bundle)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("phase", choices=("create", "ios", "return"))
    parser.add_argument("output", type=Path)
    parser.add_argument("--incoming", type=Path)
    parser.add_argument("--original", type=Path)
    args = parser.parse_args()
    if (args.phase != "create") != bool(args.incoming) or (args.phase == "return") != bool(args.original):
        parser.error("Restore phases require incoming data; the return check also requires the Windows original")
    platform = "ios" if args.phase == "ios" else "windows"
    if sys.platform != ("darwin" if platform == "ios" else "win32"):
        parser.error("Use a native Windows runner or a Mac with an iPhone simulator")
    flutter = shutil.which("flutter")
    if not flutter:
        raise RuntimeError("Flutter SDK missing")
    output = args.output.resolve()
    if output.exists():
        raise FileExistsError(output)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        host = work / "host"
        run(flutter, "create", "--no-pub", f"--platforms={platform}",
            "--project-name=ucsn_ws03_lab", "--org=org.ucsn.ws03trial", host)
        shutil.copytree(KEYS / "lib", host / "lib", dirs_exist_ok=True)
        for src, dst in (("native_main.dart", "main.dart"), ("trial.dart", "trial.dart")):
            shutil.copyfile(Path(__file__).with_name(src), host / "lib" / dst)
        spec = (KEYS / "pubspec.yaml").read_text()
        if args.incoming:
            (host / "assets").mkdir()
            shutil.copyfile(args.incoming, host / "assets/incoming.json")
            spec += "\nflutter:\n  assets:\n    - assets/incoming.json\n"
        (host / "pubspec.yaml").write_text(spec)
        shutil.copyfile(KEYS / "pubspec.lock", host / "pubspec.lock")
        run(flutter, "pub", "get", "--enforce-lockfile", cwd=host)
        define = f"--dart-define=WS03_PHASE={args.phase}"
        if platform == "ios":
            run(flutter, "build", "ios", "--simulator", "--debug", "--no-pub", define, cwd=host)
            ios_trial(host / "build/ios/iphonesimulator/Runner.app", work)
        else:
            run(flutter, "build", "windows", "--release", "--no-pub", define, cwd=host)
            exe, = (host / "build/windows").glob("*/runner/Release/ucsn_ws03_lab.exe")
            process = subprocess.run([exe], env={**os.environ, "WS03_RESULT_DIR": str(work)}, timeout=180)
            if process.returncode and not (work / "result.json").exists():
                raise RuntimeError(f"Native Windows runner exited with {process.returncode}")
        result = json.loads((work / "result.json").read_text())
        if "error" in result:
            raise RuntimeError(result["error"])
        if result["platform"] != platform or result["selected"] != int(args.phase == "create"):
            raise RuntimeError("Unexpected platform or persisted selection")
        if args.original:
            original = json.loads(args.original.read_text())
            if any(result[key] != original[key] for key in ("addresses", "proofs")):
                raise RuntimeError("Round trip differs from the original Windows result")
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(json.dumps(result), encoding="utf-8")
        print(f"WS03 {args.phase}: {platform}, two verified signing identities, selected wallet {result['selected'] + 1}")


if __name__ == "__main__":
    main()
