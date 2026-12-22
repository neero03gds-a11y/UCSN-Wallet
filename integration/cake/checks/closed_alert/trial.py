"""One real transfer while the recipient process is absent, optionally delivered via SpringBoard."""
import argparse
import asyncio
from contextlib import ExitStack
import json
import os
from pathlib import Path
import plistlib
import subprocess
import sys
import tempfile
import time

CAKE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(CAKE / "push"))
import relay


async def run(args):
    sys.path.insert(0, str(args.coin.resolve() / "simulations/computational/system_lab"))
    import v2_node as v2
    from types import SimpleNamespace
    owner = v2.Ed25519PrivateKey.generate()
    sender = v2.public(owner)
    sim = ["xcrun", "simctl"]
    def cmd(*a):
        return subprocess.check_output(a, text=True).strip()

    async def read_result(file):
        async with asyncio.timeout(90):
            while not file.exists():
                await asyncio.sleep(.2)
        return json.loads(file.read_text())

    with tempfile.TemporaryDirectory() as tmp, ExitStack() as stack:
        root = Path(tmp)
        local = [args.dart, "--packages=" + str(CAKE / "keys/.dart_tool/package_config.json"),
                 str(CAKE / "keys/tool/closed_reader.dart"), str(root / "vault")]
        if args.device:
            with (args.app / "Info.plist").open("rb") as f:
                topic = plistlib.load(f)["CFBundleIdentifier"]
            cmd(*sim, "install", args.device, str(args.app))
            cmd("applesimutils", "--byId", args.device, "--bundle", topic, "--setPermissions", "notifications=YES")
            pid = int(cmd(*sim, "launch", args.device, topic).rsplit(":", 1)[1])
            docs = Path(cmd(*sim, "get_app_container", args.device, topic, "data")) / "Documents"
            recipient = (await read_result(docs / "ws08-owner.json"))["owner"]
            cmd(*sim, "terminate", args.device, topic)
            async with asyncio.timeout(10):
                while True:
                    try:
                        os.kill(pid, 0)
                    except ProcessLookupError:
                        break
                    await asyncio.sleep(.1)
        else:
            topic = "local.wire.test"
            recipient = cmd(*local)  # process has exited

        fixture = stack.enter_context(subprocess.Popen([sys.executable, "-B", str(CAKE / 'keys/tool/s05_test_network.py'),
                            str(args.coin.resolve()), sender, recipient], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            text=True, bufsize=1))
        stack.callback(fixture.stdin.close)
        payer = json.loads(fixture.stdout.readline())
        fixture.stdin.write("notice-links\n")
        fixture.stdin.flush()
        peer = json.loads(fixture.stdout.readline())
        network = peer["network"]
        async def rpc(p, op, **kw):
            return (await v2.call((p["host"], p["port"]), network, op, expected_member=p["member"], **kw))[1]

        config = dict(owner=recipient, after=0, peer=peer, topic=topic, token="12"*32, lang="hu")
        opts = SimpleNamespace(coin=args.coin, simulator=args.device, state=root/"state.sqlite")
        delivered = []
        def send(a, r, payment, alert):
            if args.device:
                relay.deliver(a, r, payment, alert)
            delivered.append(alert)
        watcher = asyncio.create_task(relay.watch(opts, config, send, stop_after_final=True))
        try:
            q = await rpc(payer, "wallet-quote", sender=sender, recipient=recipient, amount=1000000)
            i = {k:q[k] for k in v2.payment.FIELDS-{"nonce"}}
            i.update(source_key=sender, destination_key=recipient, nonce=os.urandom(16).hex())
            witness = dict(intent=i, sig=v2.signature(owner, [v2.payment.DOMAIN, i]))
            payment = v2.digest([v2.payment.DOMAIN, i])
            await rpc(payer, "submit", payment=witness)
            await asyncio.wait_for(watcher, 75)
        finally:
            watcher.cancel()
            await asyncio.gather(watcher, return_exceptions=True)
        assert delivered == [relay.apple_alert(payment, True, True)]
        receipt = await rpc(peer, "payment-receipt", payment=witness)
        assert receipt["status"] == "finalized" and await rpc(peer, "submit", payment=witness) == receipt
        if args.device:
            (docs / "ws08-profile.json").write_text(json.dumps(peer))
            cmd(*sim, "launch", args.device, topic)
            result = await read_result(docs / "ws08-reopened.json")
            assert result["delivered_ids"] == [payment] and result["ui_incoming_rows"] == 1
        else:
            profile = root / "profile.json"
            profile.write_text(json.dumps(peer))
            result = json.loads(cmd(*local, str(profile), payment))
        assert result["confirmed_atoms"] == 1000000
        return dict(delivery="iOS Simulator" if args.device else "local payload capture", recipient_process_closed=True,
                    alert_count=len(delivered), payment=payment, replay_same_receipt=True, reopened=result)


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--coin", required=True, type=Path)
    p.add_argument("--dart", default="dart")
    p.add_argument("--device")
    p.add_argument("--app", type=Path)
    p.add_argument("--out", required=True,type=Path)
    a = p.parse_args()
    a.out.write_text(json.dumps(asyncio.run(run(a)), indent=2)+"\n")
