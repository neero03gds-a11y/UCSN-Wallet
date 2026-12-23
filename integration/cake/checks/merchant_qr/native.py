"""Full Cake workbench. Requires a staged iOS simulator app with merchant_native_test.dart."""

import argparse
import asyncio
import hashlib
import json
import plistlib
import subprocess as sp
import sys
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path

import zxingcpp
from PIL import Image


def check(ok, label):
    if not ok:
        raise RuntimeError(label)


def revision(path):
    return sp.check_output(["git", "-C", path, "rev-parse", "HEAD"], text=True).strip()


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(args, mode, v2):
    devices, folders = {}, {}
    simctl = ["xcrun", "simctl", "--set", str(args.devices)]
    buyers = ["A", "B"] if mode == "race" else ["A"]
    roles = ["shop", *buyers]
    bundle = plistlib.loads((args.app / "Info.plist").read_bytes())[
        "CFBundleIdentifier"
    ]
    server = None

    def sim(*cmd):
        return sp.check_output([*simctl, *cmd], text=True, timeout=420).strip()

    def send(role, name, data=None):
        path = folders[role] / (name + ".json")
        temp = path.with_suffix(".tmp")
        temp.write_text(json.dumps(data or {}))
        temp.replace(path)

    def read(role, name):
        deadline = time.monotonic() + (
            480 if name in ("ready", "launched", "dashboard") else 220
        )
        target = folders[role] / (name + ".json")
        while True:
            for actor, folder in folders.items():
                failure = folder / "failure.json"
                if failure.exists():
                    raise RuntimeError(f"{actor} {failure.read_text()}")
            if target.is_file():
                print(mode, role, name, flush=True)
                return json.loads(target.read_text())
            check(time.monotonic() < deadline, f"Timeout {role} {name}")
            time.sleep(0.025)

    def command(cmd=None):
        if cmd:
            server.stdin.write(cmd + "\n")
            server.stdin.flush()
        return json.loads(server.stdout.readline())

    try:
        ready = {}
        for role in [*buyers, "shop"]:
            uid = sim("create", "CakeTrial-" + role, args.model, args.runtime)
            devices[role] = uid
            print(mode, role, "boot", flush=True)
            sim("boot", uid)
            sim("bootstatus", uid, "-b")
            sim("install", uid, str(args.app))
            container = Path(sim("get_app_container", uid, bundle, "data"))
            folders[role] = container / "Documents"
            folders[role].mkdir(exist_ok=True)
            check(not (folders[role] / "ready.json").exists(), "old UI result")
            send(role, "config", dict(role=role, scenario=mode))
            print(mode, role, "installed", flush=True)
            sp.run(
                [
                    *simctl,
                    "launch",
                    uid,
                    bundle,
                    "-AppleLanguages",
                    "(en)",
                    "-AppleLocale",
                    "en_US",
                ],
                stdout=sp.DEVNULL,
                check=True,
                timeout=420,
            )
            print(mode, "Cake launched", role, flush=True)
            read(role, "launched")
            read(role, "dashboard")
            ready[role] = read(role, "ready")
        check(
            all(r["cake"] and r["os"] == "ios" for r in ready.values()), "native host"
        )
        owners = {role: data["owner"] for role, data in ready.items()}
        check(len(set(owners.values())) == len(roles), "wallet isolation")
        fixture = args.wallet / "integration/cake/keys/tool/s05_test_network.py"
        server = sp.Popen(
            [
                sys.executable,
                "-B",
                str(fixture),
                str(args.coin),
                owners["A"],
                owners["shop"],
                *(["--paired", owners["B"]] if mode == "race" else []),
            ],
            text=True,
            stdin=sp.PIPE,
            stdout=sp.PIPE,
        )
        entry = command()

        def query(op, **fields):
            return asyncio.run(
                v2.call(
                    (entry["host"], entry["port"]),
                    entry["network"],
                    op,
                    expected_member=entry["member"],
                    **fields,
                )
            )[1]

        if mode == "race":
            profiles = command("paired-links")
            routes = {
                "shop": profiles["shop"],
                "A": profiles["shop"],
                "B": profiles["remote"],
            }
        else:
            routes = {"shop": command("notice-links"), "A": entry}
        for role in roles:
            send(role, "profile", routes[role])
        request = read("shop", "qr")["request"]
        for attempt in range(8):
            with tempfile.TemporaryDirectory() as capture:
                png = Path(capture) / "shop.png"
                sp.run(
                    [
                        *simctl,
                        "io",
                        devices["shop"],
                        "screenshot",
                        "--type=png",
                        str(png),
                    ],
                    check=True,
                )
                with Image.open(png) as screen:
                    codes = zxingcpp.read_barcodes(
                        screen, formats=zxingcpp.BarcodeFormat.QRCode
                    )
            if len(codes) == 1 and codes[0].text.startswith("ucsn:"):
                break
            time.sleep(0.4)
        else:
            raise RuntimeError("No single merchant QR on screen")
        code = codes[0].text
        for role in buyers:
            send(role, "scan", {"code": code})
        for role in buyers:
            check(read(role, "preview")["request"] == request, "QR mismatch")
        for role in buyers:
            send(role, "go")
        for role in buyers:
            check(
                read(role, "approved")["button"] == "Jóváhagyás, aláírás és küldés",
                "approval",
            )
        report = dict(
            request=request,
            approvals=len(buyers),
            qr_text_sha256=hashlib.sha256(code.encode()).hexdigest(),
        )
        if mode == "cut":
            held = read("shop", "held")
            check(command("cut") == "cut", "disconnect")
            offline = read("shop", "offline")
            check(held["payment"] == offline["payment"], "lost hold")
            command("isolated")
            time.sleep(3)
            send("shop", "recheck")
            check(read("shop", "still-held")["held"], "offline display")
            outage = command("restore")
            check(
                outage["elapsed_s"] >= 3
                and outage["wallet_refused"]
                and outage["peer_refused"],
                "links",
            )
            report["offline"] = dict(
                **offline,
                seconds=round(outage["elapsed_s"], 3),
                wallet_refused=outage["wallet_refused"],
                peer_refused=outage["peer_refused"],
            )
        results = {r: read(r, "done") for r in buyers}
        winners = [r for r in buyers if results[r]["ui"] == "Végleges nyugta"]
        check(len(winners) == 1, "winner count")
        (winner,) = winners
        receipt = results[winner]["receipt"]
        check(
            receipt["status"] == "finalized" and receipt["amount"] == 1000000,
            "payer receipt",
        )
        if mode == "cut":
            check(
                results[winner]["replay_equal"]
                and held["payment"] == receipt["payment"],
                "receipt replay",
            )
            final = command("notice-final")
            check(
                final["receipt"] == {**receipt, "sender": owners[winner]},
                "node receipt",
            )
            report.update(nodes=final["observations"], replay_equal=True)
        else:
            loser = next(r for r in buyers if r != winner)
            check(
                results[loser]["ui"] == "This request has already been reserved.",
                "loser state",
            )
            check(results[loser]["attempt"] != receipt["payment"], "loser id")
            report.update(other_attempt=results[loser]["attempt"])
        send("shop", "history")
        shop = read("shop", "done")
        check(shop["payment"] == receipt["payment"], "shop receipt")
        page = query("incoming-transfers", recipient=owners["shop"], limit=20)
        check(
            page["receipts"] == [{**receipt, "sender": owners[winner]}]
            and not page["more"],
            "single credit",
        )
        balances = {}
        for role in roles:
            data = query("wallet-balance", owner=owners[role])
            expected = (
                1000000
                if role == "shop"
                else 5000000 - (receipt["debit"] if role == winner else 0)
            )
            check(
                data["confirmed"] == expected
                and not data["reserved"]
                and not data["pending_incoming"],
                "balances",
            )
            balances[role] = data["confirmed"]
        report.update(
            payer_ui={r: results[r]["ui"] for r in buyers},
            receipt=receipt,
            shop_ui=shop,
            confirmed=balances,
        )
        for role in roles:
            send(role, "finish")
        for role in roles:
            check(read(role, "complete")["passed"], "final UI assertions")
        print(mode, "verified", receipt["payment"], flush=True)
        return report
    finally:
        if server:
            server.stdin.close()
            server.wait(timeout=30)
        for uid in devices.values():
            sp.run([*simctl, "shutdown", uid], check=False)
            # Only dispose the simulator created above for this attempt.
            sp.run([*simctl, "delete", uid], check=True)


def main():
    parser = argparse.ArgumentParser()
    for name in ("wallet", "coin", "upstream", "devices", "output"):
        parser.add_argument("--" + name, type=Path, required=True)
    parser.add_argument(
        "--model", default="com.apple.CoreSimulator.SimDeviceType.iPhone-16e"
    )
    parser.add_argument(
        "--runtime", default="com.apple.CoreSimulator.SimRuntime.iOS-27-2"
    )
    args = parser.parse_args()
    args.app = args.upstream / "build/ios/iphonesimulator/Runner.app"
    check(not args.output.exists(), "Choose a new report file")
    check(sys.flags.optimize == 0, "Enable assertions")
    args.devices.mkdir(exist_ok=True)
    sys.path.insert(0, str(args.coin / "simulations/computational/system_lab"))
    import v2_node as v2

    source = args.wallet / "integration/cake/keys/lib/ucsn_lab/ws03"
    for path in source.rglob("*.dart"):
        check(
            path.read_bytes()
            == (
                args.upstream / "lib/ucsn_lab/ws03" / path.relative_to(source)
            ).read_bytes(),
            "overlay",
        )
    for repo in [args.wallet, args.coin]:
        check(
            not sp.check_output(["git", "-C", repo, "status", "--porcelain"]),
            "dirty checkout",
        )
    (kernel,) = args.app.rglob("kernel_blob.bin")
    check(b"ucsn_native_merchant" in kernel.read_bytes(), "wrong Cake entrypoint")
    report = dict(
        wallet_sha=revision(args.wallet),
        coin_sha=revision(args.coin),
        cake_sha=revision(args.upstream),
        driver_sha256=digest(
            args.upstream / "integration_test/merchant_native_test.dart"
        ),
        kernel_sha256=digest(kernel),
        runtime=args.runtime,
        model=args.model,
        qr="simctl display PNG -> ZXing -> Cake recipient field",
        camera=False,
        unit="atom",
    )
    for mode in ("cut", "race"):
        report[mode] = run(args, mode, v2)
        print(mode, json.dumps(report[mode], ensure_ascii=False), flush=True)
    report["utc"] = datetime.now(timezone.utc).isoformat(timespec="seconds")
    with args.output.open("x") as out:
        json.dump(report, out, indent=2, ensure_ascii=False)
        out.write("\n")


if __name__ == "__main__":
    main()
