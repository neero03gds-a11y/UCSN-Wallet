"""Drive Cake's own navigator; only exchange encrypted disposable UI exports."""
import argparse
import json
import mmap
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile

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
        for path in ("ios/Runner/AppDelegate.swift", "ios/Runner/Runner.entitlements",
                     "ios/Runner/InfoBase.plist", "assets/images/ucsn_coin.png",
                     "lib/new-ui/pages/settings_page.dart", "lib/src/screens/new_wallet/new_wallet_type_page.dart"):
            shutil.copyfile(staged / path, source / path)
        generated_plist = Path("ios/Runner/Info.plist")
        if (staged / generated_plist).is_file():
            shutil.copyfile(staged / generated_plist, source / generated_plist)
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


def ios_device():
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
    return device, launch_env


def build_ios(source):
    run(shutil.which("flutter"), "build", "ios", "--simulator", "--debug", "--no-pub",
        "--target=integration_test/ws03_ui_test.dart", "--dart-define=UCSN_LAB=true",
        "--dart-define=CI_BUILD=true", "--dart-define=WS03_PHASE=ios", cwd=source)
    bundle = source / "build/ios/iphonesimulator/Runner.app"
    kernel, = bundle.rglob("kernel_blob.bin")
    with kernel.open("rb") as stream, mmap.mmap(stream.fileno(), 0, access=mmap.ACCESS_READ) as data:
        if data.find(b"ws03_full_cake") < 0:
            raise RuntimeError("The simulator build lacks the WS03 test entrypoint")
    print("WS03 integration test found in Cake's simulator kernel", flush=True)


def run_ui(source, phase, incoming, output):
    if phase == "ios":
        device, environment = ios_device()
    else:
        device, environment = "windows", dict(os.environ)
    environment["WS03_RESULT"] = str(output)
    with tempfile.TemporaryDirectory() as tmp:
        flags = Path(tmp) / "flags.json"
        flags.write_text(json.dumps({"UCSN_LAB": "true", "CI_BUILD": "true", "WS03_PHASE": phase,
                                     "WS03_INCOMING": json.dumps(incoming) if incoming else ""}))
        target = "--target=integration_test/ws03_ui_test.dart"
        defines = f"--dart-define-from-file={flags}"
        command = [shutil.which("flutter"), "drive", "-d", device, "--debug", "--no-pub", target,
                   "--driver=test_driver/ws03.dart", defines]
        if phase == "ios":
            # Build the exact flagged app first, then let drive only install and attach.
            # A combined build-and-drive occasionally finishes Xcode but never exposes
            # its VM service on GitHub's simulator runner.
            run(shutil.which("flutter"), "build", "ios", "--simulator", "--debug", "--no-pub",
                target, defines, cwd=source)
            bundle = source / "build/ios/iphonesimulator/Runner.app"
            if not bundle.is_dir():
                raise FileNotFoundError(bundle)
            command.append(f"--use-application-binary={bundle.resolve()}")
        else:
            run(shutil.which("flutter"), "build", "windows", "--debug", "--no-pub", target, defines,
                cwd=source)
            bundle, = (source / "build/windows/x64/runner/Debug").glob("*.exe")
            command.append(f"--use-application-binary={bundle.resolve()}")
        # Keep wallet material and Flutter's widget dumps out of the public job log.
        with subprocess.Popen(command, cwd=source, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              text=True, errors="replace", env=environment) as process:
            for line in process.stdout:
                if any(value in line for value in ("WS03_INCOMING", "UCSN-WS03-v1.", "ws03-local-")):
                    continue
                marker = re.search(r"WS03_STEP ([A-Za-z0-9_-]+)", line)
                if marker:
                    print("Cake UI:", marker.group(1), flush=True)
                elif ("WS03 CAKE PASS" in line or "Timeout during " in line or
                      (".dart:" in line and ("Error:" in line or "#" in line)) or
                      any(x in line for x in ("CMake Error", "error C", "error MSB", "error LNK", "error: ",
                                             "Building ", "Xcode build", "Failure Details", "DriverError",
                                             "VM Service", "waiting for", "Lost connection", "Isolate found",
                                             "test driver", "Could not", "Unable to", "No devices"))):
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
    run_ui(args.source, args.phase, incoming, output)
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
