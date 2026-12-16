"""Offline interop check against an unmodified, pinned UCSN-Coin checkout.

Usage from integration/cake:
  dart tool/lab_packets.dart | python3 -B tool/coin_check.py /path/to/coin
Only deterministic public test data. No node, socket, private key or ledger write.
"""
import json
from pathlib import Path
import sys
from itertools import product


def check(condition, message):
    if not condition:
        raise ValueError(message)


def main(root, lines):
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
    for line in lines:
        variant, genesis, packet = json.loads(line)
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
    print(f"Coin lab verified {total} Wallet requests and rejected {rejected} altered cases")


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve(), sys.stdin)
