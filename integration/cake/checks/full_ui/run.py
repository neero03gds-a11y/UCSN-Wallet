"""Drive Cake's own navigator; only exchange encrypted disposable UI exports."""
import argparse
import json
import os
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
    return uid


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
    with tempfile.TemporaryDirectory() as tmp:
        flags = Path(tmp) / "flags.json"
        flags.write_text(json.dumps({"UCSN_LAB": "true", "CI_BUILD": "true", "WS03_PHASE": args.phase,
                                     "WS03_INCOMING": json.dumps(incoming) if incoming else ""}))
        device = simulator() if platform == "ios" else "windows"
        # Build before starting a wallet, so compiler diagnostics can be read in full.
        target = "--target=integration_test/ws03_ui_test.dart"
        defines = f"--dart-define-from-file={flags}"
        if platform == "windows":
            run(shutil.which("flutter"), "build", "windows", "--debug", "--no-pub", target, defines,
                cwd=args.source)
            bundle, = (args.source / "build/windows/x64/runner/Debug").glob("*.exe")
        else:
            run(shutil.which("flutter"), "build", "ios", "--simulator", "--debug", "--no-pub", target, defines,
                cwd=args.source)
            bundle = args.source / "build/ios/iphonesimulator/Runner.app"
        command = [shutil.which("flutter"), "drive", "-d", device, "--debug", "--no-pub",
                   target, "--driver=test_driver/ws03.dart", f"--use-application-binary={bundle.resolve()}",
                   f"--dart-define-from-file={flags}"]
        # The integration framework may dump widgets on failure. Only disclose
        # milestones, compiler diagnostics and source locations from the UI run.
        with subprocess.Popen(command, cwd=args.source, stdout=subprocess.PIPE,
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
    p.add_argument("phase", choices=("stage", "create", "ios", "return"))
    p.add_argument("--source", type=Path, default=Path("upstream"))
    p.add_argument("--incoming", type=Path)
    p.add_argument("--original", type=Path)
    p.add_argument("--output", type=Path)
    args = p.parse_args()
    if args.phase == "stage":
        stage(args.source.resolve())
    else:
        drive(args)
