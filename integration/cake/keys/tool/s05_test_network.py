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
second_sender = sys.argv[5] if sys.argv[4:5] == ["--paired"] else None
discover = "--discover" in sys.argv[4:]
shared = "--shared" in sys.argv[4:]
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
    owners = [*voters, sender, recipient]
    if second_sender:
        assert len(bytes.fromhex(second_sender)) == 32 and second_sender not in owners
        owners.append(second_sender)
        genesis["opening"].append([0, 5000000])
    config = root / "network.json"
    config.write_text(json.dumps(dict(version=v2.VERSION, genesis=genesis, voters=voters,
                                     payments=dict(owners=owners, ops=5, settlement="network-v2",
                                                   **({"receiver_requests": v2.payment.RECEIVER_REQUESTS} if hasattr(v2.payment, "RECEIVER_REQUESTS") else {}),
                                                   **({"shared_levy": v2.payment.SHARED_LEVY} if shared else {}),
                                                   **({"wallet_economy": v2.payment.WALLET_ECONOMY} if discounted else {}),
                                                   **({"community": "ws06-v2", "profile_rates": [[1, 17], [5, 23]]} if community else {})))))

    processes = []

    def cpu_seconds():
        if not sys.platform.startswith("linux"):
            return None
        ticks = os.sysconf("SC_CLK_TCK")
        def used(proc):
            fields = Path(f"/proc/{proc.pid}/stat").read_text().rsplit(")", 1)[1].split()
            return (int(fields[11]) + int(fields[12])) / ticks
        return sum(used(p) for p in processes)

    def start(name, peers=()):
        args = [*cli, "serve", "--config", str(config), "--dir", str(root / str(name)), "--listen", "127.0.0.1:0"]
        if discover:
            args.append("--discover")
        for port in peers:
            args.extend(["--peer", f"127.0.0.1:{port}"])
        p = stack.enter_context(subprocess.Popen(args, stdout=subprocess.PIPE, text=True))
        processes.append(p)
        stack.callback(p.kill)
        return json.loads(p.stdout.readline())

    a = start(0)
    ports = [a["port"]]
    members = [a["node"]]
    scenario, roster, policy = v2.load_config(config)
    binding = [v2.VERSION, v2.identity(scenario, "r2_v2"), roster, v2.payment.DOMAIN, policy]
    emit(dict(host="127.0.0.1", port=a["port"], network=a["network"], member=a["node"], binding=binding))
    measurements = []
    def read(port, op, **args):
        return asyncio.run(v2.call(("127.0.0.1", port), a["network"], op, **args))[1]

    def join_notice_nodes():
        for node in (start(2, ports[:1]), start("reader", ports[1:2])):
            ports.append(node["port"])
            members.append(node["node"])

    for cmd in sys.stdin:
        if cmd.strip() == "paired-links" and second_sender:
            from s05_test_link import link

            def delayed(port, rtt_ms):
                half = rtt_ms / 2000
                return stack.enter_context(link(port, half, half)).server_address[1]

            far_to_shop = delayed(a["port"], 188)
            distant = start(1, [far_to_shop])
            shop_to_far = delayed(distant["port"], 188)
            witness = start(2, [delayed(a["port"], 4), shop_to_far])
            ports.extend([distant["port"], witness["port"]])

            def endpoint(node, port):
                return dict(host="127.0.0.1", port=port, network=a["network"], member=node["node"], binding=binding)

            near_shop = endpoint(a, delayed(a["port"], 4))
            near_distant = endpoint(distant, delayed(distant["port"], 4))
            emit(dict(shop=near_shop, remote=near_distant,
                      shop_from_remote=endpoint(a, far_to_shop),
                      remote_from_shop=endpoint(distant, shop_to_far),
                      witness=endpoint(witness, witness["port"])))
        elif cmd.strip() == "reader-entry":
            reader = start("entry", ports[:1])
            deadline = time.monotonic() + 10
            while time.monotonic() < deadline:
                _, contacts = asyncio.run(v2.call(("127.0.0.1", reader["port"]), a["network"], "peer-exchange", contacts=[]))
                if any(c["member"] == a["node"] for c in contacts):
                    break
                time.sleep(.1)
            else:
                raise RuntimeError("Reader did not discover the payment producer")
            emit(dict(host="127.0.0.1", port=reader["port"], network=a["network"], member=reader["node"], binding=binding))
        elif cmd.strip() == "quorum":
            ports.append(start(1, ports[:1])["port"])
            ports.append(start(2, ports[:1])["port"])
            ports.append(start("reader", ports[1:2])["port"])
            emit("joined")
        elif cmd.strip() == "second-producer":
            emit(dict(host="127.0.0.1", port=ports[1], member=voters[1], network=a["network"], binding=binding))
        elif cmd.strip() == "notice-links":
            from s05_test_link import link
            backbone = stack.enter_context(link(ports[0], delay=1.2))
            second = start(1, [backbone.server_address[1]])
            ports.append(second["port"])
            members.append(second["node"])
            wallet_link = stack.enter_context(link(second["port"]))
            emit(dict(host="127.0.0.1", port=wallet_link.server_address[1], member=second["node"],
                      network=a["network"], binding=binding))
        elif cmd.strip() == "metrics-start":
            cpu_start = cpu_seconds()
            emit("started")
        elif cmd.strip() == "healthy-join":
            join_notice_nodes()
            emit("joined")
        elif cmd.strip() == "route-metrics":
            emit(dict(node_cpu_s=None if cpu_start is None else cpu_seconds()-cpu_start, wallet=wallet_link.metrics(),
                      backbone=backbone.metrics()))
        elif cmd.strip() == "cut":
            backbone.cut()
            wallet_link.cut()
            cut_at = time.monotonic()
            emit("cut")
        elif cmd.strip() in {"isolated", "restore"}:
            frozen = [read(port, "wallet-balance", owner=recipient) for port in ports]
            assert all(b["height"] == 0 and b["confirmed"] == 0 for b in frozen)
            assert frozen[1]["pending_incoming"] == 1000000
            elapsed = time.monotonic() - cut_at
            if cmd.strip() == "restore":
                assert wallet_link.rejected and backbone.rejected
                backbone.restore()
                wallet_link.restore()
                join_notice_nodes()
            emit(dict(elapsed_s=elapsed, balances=frozen, wallet_refused=wallet_link.rejected,
                      peer_refused=backbone.rejected))
        elif cmd.strip() == "notice-final":
            end = time.monotonic() + 30
            for port in ports:
                while read(port, "status")["height"] != 1:
                    if time.monotonic() >= end:
                        raise AssertionError("node failed to converge")
                    time.sleep(.05)
            states = [read(port, "status") for port in ports]
            assert len(ports) == 4 and states == [states[0]] * 4
            expected = [3994995, 1000000] + ([5000000] if second_sender else [])
            assert states[0]["balances"][3:] == expected and not any(states[0]["reserved"])
            assert len(set(members)) == 4
            rows = []
            receipts = []
            for member, port in zip(members, ports, strict=True):
                page = read(port, "incoming-transfers", recipient=recipient, limit=20)
                assert len(page["receipts"]) == 1 and not page["more"]
                receipt = page["receipts"][0]
                balance = read(port, "wallet-balance", owner=recipient)
                assert balance["confirmed"] == 1000000 and balance["pending_incoming"] == 0
                assert balance["checkpoint"] == receipt["checkpoint"] == page["checkpoint"]
                assert receipt["status"] == "finalized" and receipt["sender"] == sender
                receipts.append(receipt)
                rows.append(dict(member=member, payment=receipt["payment"], credits=len(page["receipts"]),
                                 confirmed=balance["confirmed"], pending=balance["pending_incoming"]))
            assert receipts == [receipts[0]] * 4
            emit(dict(nodes=4, height=1, balances=states[0]["balances"][3:], receipt=receipts[0],
                      history_rows=[r["credits"] for r in rows], observations=rows))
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
