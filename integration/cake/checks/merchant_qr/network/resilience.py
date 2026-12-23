"""Measure recovery of a temporary four-node S05 star. No live endpoints or wallets."""

import json
from pathlib import Path
import sys
import time
from contextlib import ExitStack
from datetime import datetime, timezone
from subprocess import check_output

coin, wallet, output = (Path(arg).resolve() for arg in sys.argv[1:])
if not __debug__ or output.exists():
    raise SystemExit("Require assertions and a new output file")


def revision(repo):
    return check_output(["git", "-C", repo, "rev-parse", "HEAD"], text=True).strip()


sys.path.insert(0, str(coin / "simulations/computational/system_lab"))
sys.path.insert(0, str(wallet / "integration/cake/keys/tool"))
import test_v2_node as fixture
from s05_test_link import link


def elapsed(start):
    return round((time.monotonic() - start) * 1000, 3)


def check():
    fixture.Standalone.setUpClass()
    f = fixture.Standalone()
    with ExitStack() as stack:
        stack.callback(f.doCleanups)
        f.setUp()
        keys = f.enable_payments(settlement=True)
        cfg = json.loads(f.config.read_text())
        cfg["payments"]["owners"][:3] = cfg["voters"]
        cfg["payments"]["receiver_requests"] = fixture.v2.payment.RECEIVER_REQUESTS
        f.config.write_text(json.dumps(cfg))
        a, pa, member = f.start(0)
        gateway = stack.enter_context(link(pa))
        ingress = gateway.server_address[1]
        left = stack.enter_context(link(ingress))
        right = stack.enter_context(link(ingress))
        _, pb, _ = f.start(1, [left.server_address[1]])
        _, pc, _ = f.start(2, [right.server_address[1]])
        _, pr, _ = f.start("reader", [pa])
        ports = [pa, pb, pc, pr]
        assert [f.call(p)["height"] for p in ports] == [0] * 4
        recipient = cfg["payments"]["owners"][4]
        report = dict(
            network=f.network,
            coin_sha=revision(coin),
            wallet_sha=revision(wallet),
            scope="Disposable loopback star. Four independent Coin processes. Simulated link loss, no desktop shutdown.",
        )

        def history(p):
            page = f.call(p, "incoming-transfers", recipient=recipient, limit=20)
            assert not page["more"]
            return [r["payment"] for r in page["receipts"]]

        def synchronized(height):
            states = [f.wait(p, height) for p in ports]
            assert states == [states[0]] * 4 and not any(states[0]["reserved"])
            return states[0]

        def unavailable():
            try:
                f.call(ingress)
            except (OSError, ValueError, TypeError):
                return True
            return False

        # One Windows voter is isolated. V0 + V2 still form a quorum.
        left.cut()
        first = f.sign_payment(ingress, keys[3], 100000)
        t = time.monotonic()
        f.call(ingress, "submit", payment=first)
        f.wait(pa, 1)
        duration = elapsed(t)
        f.wait(pc, 1)
        f.wait(pr, 1)
        assert f.call(pb)["height"] == 0 and not history(pb)
        final1 = f.call(ingress, "payment-receipt", payment=first)
        assert final1["status"] == "finalized" and left.rejected > 0
        t = time.monotonic()
        left.restore()
        synchronized(1)
        report["one_voter_cut"] = dict(
            final_ms=duration,
            lagging_height=0,
            others_height=1,
            catchup_ms=elapsed(t),
            payment=final1["payment"],
        )
        # V0 and its local reader cannot finalize alone.
        left.cut()
        right.cut()
        second = f.sign_payment(ingress, keys[3], 200000)
        t = time.monotonic()
        initial = f.call(ingress, "submit", payment=second)
        assert initial["status"] == "pending"
        time.sleep(3)
        still = f.call(ingress, "payment-receipt", payment=second)
        state = f.call(pa)
        assert still["status"] == "pending" and state["height"] == 1
        assert state["balances"][3:] == [4899495, 100000]
        assert all(history(p) == [final1["payment"]] for p in ports)
        assert right.rejected > 0
        blocked = elapsed(t)
        t = time.monotonic()
        left.restore()
        f.wait(pa, 2)
        final2 = f.call(ingress, "payment-receipt", payment=second)
        recovered = elapsed(t)
        assert final2["status"] == "finalized" and final2["payment"] == still["payment"]
        assert f.call(ingress, "submit", payment=second) == final2
        assert f.call(pc)["height"] == 1
        right.restore()
        tip = synchronized(2)
        assert tip["balances"][3:] == [4698490, 300000]
        report["both_remote_voters_cut"] = dict(
            observed_ms=blocked,
            status=still["status"],
            height=state["height"],
            balances=state["balances"][3:],
            reserved=state["reserved"][3:],
            after_one_returns_ms=recovered,
            payment=final2["payment"],
            replay_equal=True,
        )
        # One wallet endpoint for the whole LAN, even with all ledgers healthy.
        gateway.cut()
        t = time.monotonic()
        assert unavailable()
        time.sleep(1)
        assert unavailable() and synchronized(2) == tip
        observed = elapsed(t)
        gateway.restore()
        assert f.call(ingress) == tip
        report["gateway_cut"] = dict(
            observed_ms=observed,
            failed_wallet_queries=2,
            healthy_local_journals=4,
            after_restore_height=tip["height"],
        )
        # Reopen the same test node database on its original loopback port.
        f.stop(a)
        assert unavailable()
        t = time.monotonic()
        _, restored, identity = f.start(0, port=pa)
        assert (restored, identity) == (pa, member)
        assert f.call(ingress) == tip
        restarted = elapsed(t)
        assert f.call(ingress, "submit", payment=second) == final2
        assert synchronized(2) == tip
        assert all(history(p) == [final1["payment"], final2["payment"]] for p in ports)
        report["producer_restart"] = dict(
            reopen_ms=restarted,
            same_identity=True,
            same_checkpoint=True,
            replay_equal=True,
            credits_per_node=[len(history(p)) for p in ports],
        )
        report.update(
            height=2,
            checkpoint=tip["checkpoint"],
            balances=tip["balances"][3:],
            utc=datetime.now(timezone.utc).isoformat(timespec="seconds"),
        )
        return report


result = check()
with output.open("x") as out:
    json.dump(result, out, indent=2)
    out.write("\n")
print("Recovery and replay verified on all four processes.")
