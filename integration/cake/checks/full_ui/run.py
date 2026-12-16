"""Drive Cake's own navigator; only exchange encrypted disposable UI exports."""
import argparse
import json
import os
import plistlib
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent
CAKE = HERE.parents[1]
UPSTREAM = "aca188cc41874c86157f5bfa88364626188861b5"


def run(*args, **kwargs):
    return subprocess.run(list(map(str, args)), check=True, **kwargs)


def stage(source):
    if run("git", "-C", source, "rev-parse", "HEAD", capture_output=True, text=True).stdout.strip() != UPSTREAM:
        raise RuntimeError("Unexpected Cake revision")
    with tempfile.TemporaryDirectory() as tmp:
        staged = Path(tmp) / "staged"
        import sys
        run(sys.executable, CAKE / "tool/prepare.py", source, "--stage", staged)
        for path in ("lib/new-ui/pages/settings_page.dart", "lib/src/screens/new_wallet/new_wallet_type_page.dart"):
            shutil.copyfile(staged / path, source / path)
        shutil.copytree(staged / "lib/ucsn_lab", source / "lib/ucsn_lab")
    shutil.copyfile(HERE / "ws03_ui_test.dart", source / "integration_test/ws03_ui_test.dart")
    (source / "test_driver").mkdir(exist_ok=True)
    shutil.copyfile(HERE / "driver.dart", source / "test_driver/ws03.dart")


def simulator():
    def sim(*args):
        return run("xcrun", "simctl", *args, capture_output=True, text=True).stdout
    devices = json.loads(sim("list", "devices", "available", "-j"))["devices"]
    phones = [d for runtime, entries in devices.items() if ".iOS-" in runtime
              for d in entries if d.get("isAvailable") and d["name"].startswith("iPhone")]
    phone = next((d for d in phones if d["state"] == "Booted"), phones[0])
    uid = phone["udid"]
    if phone["state"] != "Booted":
        sim("boot", uid)
    sim("bootstatus", uid, "-b")
    print("WS03 simulator:", phone["name"], flush=True)
    runtime_id = next(runtime for runtime, entries in devices.items() if phone in entries)
    runtimes = json.loads(sim("list", "runtimes", "-j"))["runtimes"]
    runtime = next(r for r in runtimes if r["identifier"] == runtime_id)
    return uid, runtime


def run_ios(bundle, incoming, output):
    device, runtime = simulator()
    launch_env = dict(os.environ)
    # WebKit bug 293831: Swift's overlay is in the 18.5 simulator's Cryptex.
    if runtime["version"] == "18.5":
        root = (Path(runtime["runtimeRoot"]) if runtime.get("runtimeRoot") else
                Path(runtime["bundlePath"]) / "Contents/Resources/RuntimeRoot")
        swift = root / "System/Cryptexes/OS/usr/lib/swift"
        if not (swift / "libswiftWebKit.dylib").is_file():
            raise FileNotFoundError(swift / "libswiftWebKit.dylib")
        launch_env["SIMCTL_CHILD_DYLD_FALLBACK_LIBRARY_PATH"] = str(swift)
    print("WS03 iOS runtime:", runtime["version"], runtime["buildversion"], flush=True)
    with (bundle / "Info.plist").open("rb") as stream:
        app_id = plistlib.load(stream)["CFBundleIdentifier"]
    run("xcrun", "simctl", "install", device, bundle, timeout=180)
    data = run("xcrun", "simctl", "get_app_container", device, app_id, "data",
               capture_output=True, text=True).stdout.strip()
    # The test and simctl share only this new directory inside Cake's sandbox.
    temp_root = Path(data) / "tmp"
    temp_root.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=temp_root) as name:
        exchange = Path(name)
        (exchange / "input.json").write_text(json.dumps(incoming), encoding="utf-8")
        launch = run("xcrun", "simctl", "launch", device, app_id,
                     env={**launch_env, "SIMCTL_CHILD_WS03_EXCHANGE": name},
                     capture_output=True, text=True, timeout=60)
        pid = int(launch.stdout.strip().rsplit(":", 1)[1])
        print("WS03 simulator launched Cake", flush=True)
        result = exchange / "result.json"
        seen = 0
        deadline = time.monotonic() + 480
        while True:
            steps = exchange / "steps"
            if steps.exists():
                lines = steps.read_text(encoding="utf-8").splitlines()
                for line in lines[seen:]:
                    if re.fullmatch(r"[a-zA-Z0-9_-]{1,80}", line):
                        print(f"WS03 simulator: {line}", flush=True)
                seen = len(lines)
            if result.exists():
                break
            if time.monotonic() >= deadline:
                raise TimeoutError("Cake UI test did not finish within eight minutes")
            os.kill(pid, 0)
            time.sleep(1)
        if json.loads(result.read_text(encoding="utf-8")).get("failed"):
            raise RuntimeError("Flutter reported a failed Cake UI test")
        shutil.copyfile(result, output)


def build_ios(source):
    run(shutil.which("flutter"), "build", "ios", "--simulator", "--debug", "--no-pub",
        "--target=integration_test/ws03_ui_test.dart", "--dart-define=UCSN_LAB=true",
        "--dart-define=CI_BUILD=true", "--dart-define=WS03_PHASE=ios", cwd=source)


def run_windows(source, phase, incoming, output):
    with tempfile.TemporaryDirectory() as tmp:
        flags = Path(tmp) / "flags.json"
        flags.write_text(json.dumps({"UCSN_LAB": "true", "CI_BUILD": "true", "WS03_PHASE": phase,
                                     "WS03_INCOMING": json.dumps(incoming) if incoming else ""}))
        target = "--target=integration_test/ws03_ui_test.dart"
        defines = f"--dart-define-from-file={flags}"
        run(shutil.which("flutter"), "build", "windows", "--debug", "--no-pub", target, defines,
            cwd=source)
        bundle, = (source / "build/windows/x64/runner/Debug").glob("*.exe")
        command = [shutil.which("flutter"), "drive", "-d", "windows", "--debug", "--no-pub",
                   target, "--driver=test_driver/ws03.dart", f"--use-application-binary={bundle.resolve()}",
                   f"--dart-define-from-file={flags}"]
        # The integration framework may dump widgets on failure. Only disclose
        # milestones, compiler diagnostics and source locations from the UI run.
        with subprocess.Popen(command, cwd=source, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True, errors="replace",
                              env={**os.environ, "WS03_RESULT": str(output)}) as process:
            for line in process.stdout:
                if ("WS03 CAKE PASS" in line or "Timeout during " in line or
                    (".dart:" in line and ("Error:" in line or "#" in line)) or
                    any(x in line for x in ("CMake Error", "error C", "error MSB", "error LNK", "error: ", "Building ", "Xcode build", "Failure Details"))):
                    if not any(x in line for x in ("WS03_INCOMING", "UCSN-WS03-v1.", "ws03-local-")):
                        print(line.rstrip()[:420], flush=True)
            if process.wait():
                raise RuntimeError("Full Cake UI drive failed")


def drive(args):
    create = args.phase == "create"
    platform = "ios" if args.phase == "ios" else "windows"
    if bool(args.incoming) != (not create) or bool(args.original) != (args.phase == "return"):
        raise ValueError("Invalid transfer inputs")
    incoming = json.loads(args.incoming.read_text(encoding="utf-8")) if args.incoming else None
    if incoming and incoming["phase"] != ("create" if platform == "ios" else "ios"):
        raise ValueError("Unexpected source stage")
    output = args.output.resolve()
    if output.exists():
        raise FileExistsError(output)
    output.parent.mkdir(exist_ok=True, parents=True)
    if platform == "ios":
        run_ios(args.source / "build/ios/iphonesimulator/Runner.app", incoming, output)
    else:
        run_windows(args.source, args.phase, incoming, output)
    result = json.loads(output.read_text(encoding="utf-8"))
    if (result["platform"] != platform or result["phase"] != args.phase or result["selected"] != int(create)
        or len(result["addresses"]) != 2 or len(set(result["addresses"])) != 2
        or not all(a.startswith("ws03-local-") for a in result["addresses"])):
        raise ValueError("Invalid Cake UI evidence")
    if args.original and result["addresses"] != json.loads(args.original.read_text())["addresses"]:
        raise ValueError("Round trip differs from the original Windows result")
    print(f"WS03 full Cake {platform} {args.phase}: two addresses verified, active wallet {result['selected'] + 1}")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("phase", choices=("stage", "build-ios", "create", "ios", "return"))
    p.add_argument("--source", type=Path, default=Path("upstream"))
    p.add_argument("--incoming", type=Path)
    p.add_argument("--original", type=Path)
    p.add_argument("--output", type=Path)
    args = p.parse_args()
    if args.phase == "stage":
        stage(args.source.resolve())
    elif args.phase == "build-ios":
        build_ios(args.source)
    else:
        drive(args)
