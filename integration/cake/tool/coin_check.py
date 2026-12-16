"""Offline interop check against an unmodified, pinned UCSN-Coin checkout.

Usage from integration/cake:
  dart tool/lab_packets.dart | python3 -B tool/coin_check.py /path/to/coin
Only deterministic public test data. Replica stores live in a temporary directory.
"""
from collections import deque
from contextlib import ExitStack
import json
from tempfile import TemporaryDirectory
from pathlib import Path
import sys
from itertools import product


def check(condition, message):
    if not condition:
        raise ValueError(message)


def snapshot(states):
    rows = []
    for i in (0, 1):
        state = states[i]
        held = sum(sum(parts) for parts in state["holds"].values())
        rows.append([str(state["balance"] - held), str(held), str(state["balance"])])
    return rows


def settle(runtime, packet, balances, held, final):
    # Feed the already ordered single request to three original Coin actors.
    # This fixture provides the order and FIFO delivery, not a network consensus.
    from execution import Local, MEMBERS
    from h3_l2_canonical import request_ref

    r = packet["request"]
    ref = request_ref(r)
    previous = None
    chain = []
    with TemporaryDirectory() as directory:
        for phase in ("hold", "debit", "credit", "replay"):
            with ExitStack() as stack:
                nodes = {}
                for n in MEMBERS:
                    node = nodes[n] = Local(n, Path(directory), runtime, balances)
                    stack.callback(node.close)
                    if previous is not None:
                        check(node.states() == previous, "durable state changed after reopening")
                    if phase in ("hold", "replay"):
                        check(node.v.insert_request(packet) == ref, "wrong request reference")
                    # Resume debit and credit from the stored witness without re-signing.
                    check(node.v.request(ref) == r, "missing persisted request")
                    node.order = [ref]
                    plan = node.planned()
                    if phase == "replay":
                        check(plan is None, "duplicate request restarted a transfer")
                    else:
                        check(plan and plan[1]["kind"] == phase, "wrong settlement order")

                queue = deque(m for actor in nodes.values() for m in actor.tick())
                for _ in range(1000):
                    if not queue:
                        break
                    message = queue.popleft()
                    queue.extend(nodes[message["dst"]].receive(message))
                check(not queue and all(not n.inbox for n in nodes.values()), "unsettled messages")
                states = nodes[MEMBERS[0]].states()
                check(all(n.states() == states for n in nodes.values()), "replica disagreement")
                source, recipient = states[r["source"]], states[r["destination"]]
                if phase == "hold":
                    check(snapshot(states) == held, "Wallet and Coin hold balances differ")
                    check(not recipient["credits"], "early credit")
                elif phase == "debit":
                    check(not source["holds"] and not recipient["credits"], "invalid debit")
                    check(source["terminal"] == {str(r["tx"]): "debit"}, "missing debit")
                else:
                    check(snapshot(states) == final, "Wallet and Coin final balances differ")
                    check(source["fee"] == r["fee"], "fee mismatch")
                    check(recipient["credits"] == {str(r["tx"]): r["amount"]}, "missing credit")
                    if phase == "replay":
                        check(states == previous, "replay changed balances or history")
                if phase != "replay":
                    wallet = r["destination" if phase == "credit" else "source"]
                    cert = nodes[MEMBERS[0]].find_cert(wallet, r["tx"], phase)
                    check(cert and nodes[MEMBERS[0]].v.valid_decision(cert), "invalid decision")
                    chain.append(cert)
                previous = states
    return chain


def main(root, lines):
    check(__debug__, "Coin checks require Python assertions")
    sys.path.insert(0, str(root / "simulations/computational/system_lab"))
    from model import EconomyState, HERE
    from execution import Runtime
    from system_address import VARIANTS, identity
    from h3_transfer_proofs import payment_network, request_proof
    from h3_wallet_replica import encode

    data = json.loads((HERE / "scenario.json").read_text())
    economy = EconomyState(data["policy"], data["opening"])
    runtime = Runtime(len(data["opening"]), 1)
    networks = {v: identity(data, v) for v in VARIANTS}
    cases = set(product(VARIANTS, (0, 1), ((100000, 50), (100, 25), (100, 50))))
    total = rejected = 0
    chains = []
    for line in lines:
        variant, genesis, raw, held, final = json.loads(line)
        packet = json.loads(raw)
        check(raw.encode() == encode(packet), "non-canonical Wallet bytes")
        domain = networks[variant]
        check(genesis == domain["genesis"], "different bootstrap")
        r = packet["request"]
        sender, amount, bps = r["source"], r["amount"], r["bps"]
        cases.remove((variant, sender, (amount, bps)))
        # Reconstruct the expected request independently through Coin's engine.
        block = dict(miner=2, payments=[[2, sender, 1 - sender, amount, bps]])
        runtime.requests = economy.requests(block, 86400)
        expected = runtime.requests[2]
        with payment_network(domain):
            check(runtime(packet) == expected, "Coin rejected Wallet request")
            check(request_proof(runtime.owners[sender], expected).encode() == encode(packet),
                  "non-matching canonical request or tag")
            chains.append(settle(runtime, packet, economy.balances()[:2], held, final))
            total += 1
            for field in expected:
                changed = dict(expected)
                changed[field] += 1
                check(runtime(dict(packet, request=changed)) is None, field)
                rejected += 1
            check(runtime(dict(packet, signature="0" * 64)) is None, "wrong tag")
            rejected += 1
            if amount == 100:
                # The fee is zero for both rates. Let policy accept the changed
                # request so only the original tag can distinguish the rates.
                switched = dict(expected, bps=25 if bps == 50 else 50)
                runtime.requests = {2: switched}
                check(runtime(dict(packet, request=switched)) is None, "changed rate")
                rejected += 1
                runtime.requests = {2: expected}
        for other in [m for m in networks.values() if m != domain] + [
            dict(domain, genesis="0"*64), dict(domain, version=2), dict(domain, network="other")
        ]:
            with payment_network(other):
                check(runtime(packet) is None, "foreign domain accepted")
                rejected += 1
    check(not cases, "incomplete fixture set")
    if len(sys.argv) > 2:
        with open(sys.argv[2], "x", encoding="utf-8") as output:
            json.dump(chains, output)
    print(f"Settled {total} cases on three local replicas with reopen and replay")
    print(f"Coin lab verified {total} Wallet requests and rejected {rejected} altered cases")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve(), sys.stdin)
