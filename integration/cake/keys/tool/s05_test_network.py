"""Loopback S05 test fixture. Accepts two public keys and never opens a wallet vault."""
import asyncio
from contextlib import ExitStack
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

coin = Path(sys.argv[1]).resolve()
lab = coin / "simulations/computational/system_lab"
sys.path.insert(0, str(lab))
import v2_node as v2

sender, recipient = sys.argv[2:4]
shared = sys.argv[4:] == ["--shared"]
discounted = shared or sys.argv[4:] == ["--ws05"]
community = discounted or sys.argv[4:] == ["--ws06"]
assert len(bytes.fromhex(sender)) == len(bytes.fromhex(recipient)) == 32 and sender != recipient
cli = [sys.executable, "-B", str(coin / "ucsn.py"), "node"]


def emit(data):
    print(json.dumps(data), flush=True)


with tempfile.TemporaryDirectory() as root, ExitStack() as stack:
    root = Path(root)
    voters = [subprocess.check_output([*cli, "key", "--dir", str(root / str(i))], text=True).strip()
              for i in range(3)]
    genesis = json.loads((lab / "scenario.json").read_text())
    genesis.pop("blocks")
    genesis.update(work_profile="q15-active48-v2-lab-v1")
    genesis["opening"][3:] = [[0, 5000000], [0, 100000 if community else 0]]
    config = root / "network.json"
    config.write_text(json.dumps(dict(version=v2.VERSION, genesis=genesis, voters=voters,
                                     payments=dict(owners=[*voters, sender, recipient], ops=5, settlement="network-v2",
                                                   **({"shared_levy": v2.payment.SHARED_LEVY} if shared else {}),
                                                   **({"wallet_economy": v2.payment.WALLET_ECONOMY} if discounted else {}),
                                                   **({"community": "ws06-v2", "profile_rates": [[1, 17], [5, 23]]} if community else {})))))

    def start(name, peers=()):
        args = [*cli, "serve", "--config", str(config), "--dir", str(root / str(name)), "--listen", "127.0.0.1:0"]
        for port in peers:
            args.extend(["--peer", f"127.0.0.1:{port}"])
        p = stack.enter_context(subprocess.Popen(args, stdout=subprocess.PIPE, text=True))
        stack.callback(p.kill)
        return json.loads(p.stdout.readline())

    a = start(0)
    ports = [a["port"]]
    scenario, roster, policy = v2.load_config(config)
    binding = [v2.VERSION, v2.identity(scenario, "r2_v2"), roster, v2.payment.DOMAIN, policy]
    emit(dict(host="127.0.0.1", port=a["port"], network=a["network"], member=a["node"], binding=binding))
    measurements = []
    for cmd in sys.stdin:
        if cmd.strip() == "quorum":
            ports.append(start(1, ports[:1])["port"])
            ports.append(start(2, ports[:1])["port"])
            ports.append(start("reader", ports[1:2])["port"])
            emit("joined")
        elif cmd.strip().startswith("economy "):
            height = int(cmd.strip().split()[1])
            views = []
            for port in ports:
                for owner in (sender, recipient):
                    end = time.monotonic() + 10
                    while True:
                        _, reply = asyncio.run(v2.call(("127.0.0.1", port), a["network"], "wallet-economy", owner=owner))
                        if reply["height"] == height:
                            break
                        if time.monotonic() >= end:
                            raise AssertionError("economic checkpoint unavailable")
                        time.sleep(.04)
                    assert v2.check_wallet_economy(reply, a["network"], owner) == "verified-checkpoint"
                    views.append(reply["view"])
            assert len(ports) == 4 and views == views[:2] * 4
            if path := os.environ.get("UCSN_WS07_REPORT"):
                measurements.append(dict(height=height, checkpoint=reply["checkpoint"], sender=views[0], recipient=views[1]))
                Path(path).write_text(json.dumps(dict(node_processes=len(ports), network=a["network"], statements=measurements),
                                                 indent=2) + "\n")
            emit(views[:2])
        elif cmd.strip() in {"verify", "verify-raised", "verify-discount", "verify-shared"}:
            states = []
            for port in ports:
                end = time.monotonic() + 8
                while True:
                    _, state = asyncio.run(v2.call(("127.0.0.1", port), a["network"], "status"))
                    if state["height"] == 1:
                        break
                    if time.monotonic() >= end:
                        raise AssertionError("node did not finalize")
                    time.sleep(.04)
                states.append(state)
            assert len(states) == 4 and all(s == states[0] for s in states)
            expected = {"verify": [3994995, 1000000], "verify-raised": [3987495, 1000000],
                        "verify-discount": [3997495, 1100000], "verify-shared": [4998993, 100997]}[cmd.strip()]
            assert not any(state["reserved"]) and state["balances"][3:] == expected
            if cmd.strip() in {"verify-discount", "verify-shared"}:
                _, packet = asyncio.run(v2.call(("127.0.0.1", ports[0]), a["network"], "get",
                                                requester=v2.local_key(root / "0"), height=1))
                witness = packet["body"]["input"]["external_payment"]
                receipts = []
                for port in ports:
                    _, receipt = asyncio.run(v2.call(("127.0.0.1", port), a["network"], "payment-receipt", payment=witness))
                    receipts.append(receipt)
                    _, data = asyncio.run(v2.call(("127.0.0.1", port), a["network"], "wallet-economy", owner=sender))
                    assert v2.check_wallet_economy(data, a["network"], sender) == "verified-checkpoint"
                    view = data["view"]
                    if cmd.strip() == "verify-shared":
                        assert view["reference_outgoing_atoms"] == 1000
                        _, received = asyncio.run(v2.call(("127.0.0.1", port), a["network"], "wallet-economy", owner=recipient))
                        assert v2.check_wallet_economy(received, a["network"], recipient) == "verified-checkpoint"
                        assert received["view"]["reference_incoming_atoms"] == 997
                    else:
                        assert view["reference_outgoing_atoms"] == 1000000
                        assert view["remaining_exclusion_seconds"] == [86400, 1] and not view["eligible"]
                assert all(r == receipts[0] for r in receipts) and receipts[0]["status"] == "finalized"
                state = dict(state, receipt=receipts[0])
            emit(state)
        else:
            raise ValueError("unexpected test command")
