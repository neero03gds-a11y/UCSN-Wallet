"""Reconcile public reports offline. This checks recorded facts, not private journals."""

import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

if not __debug__:
    raise SystemExit("Enable assertions")
root = Path(__file__).resolve().parent


def read(name):
    return json.loads((root / name).read_text(encoding="utf-8"))


wallet = "61d72c78b531cf9403beba63f1f02aa647309ffd"
coin = "841bc6f863d05e21760c95f4684ae94d307d0dbb"
native = read("2026-12-22-native.json")
assert native["wallet_sha"] == wallet and native["coin_sha"] == coin
assert native["cake_sha"] == "aca188cc41874c86157f5bfa88364626188861b5"
assert native["camera"] is False
driver = (root / "merchant_native_test.dart").read_bytes().replace(b"\r\n", b"\n")
assert hashlib.sha256(driver).hexdigest() == native["driver_sha256"]
for case, buyers in [("race", 2), ("cut", 1)]:
    result = native[case]
    receipt = result["receipt"]
    assert result["approvals"] == buyers and len(result["payer_ui"]) == buyers
    assert receipt["amount"] == 1000000 and receipt["debit"] == 1005005
    assert receipt["status"] == "finalized" and receipt["height"] == 1
    assert result["shop_ui"] == dict(
        payment=receipt["payment"], confirmed=1000000, pending=0, credits=1
    )
    assert result["confirmed"]["shop"] == 1000000
    (winner,) = [
        who for who, state in result["payer_ui"].items() if state == "Végleges nyugta"
    ]
    assert result["confirmed"][winner] == 5000000 - receipt["debit"]
    if case == "race":
        (loser,) = [
            who
            for who, state in result["payer_ui"].items()
            if state == "This request has already been reserved."
        ]
        assert (
            result["confirmed"][loser] == 5000000
            and result["other_attempt"] != receipt["payment"]
        )
    else:
        cut = result["offline"]
        assert (
            cut["payment"] == receipt["payment"]
            and cut["pending"] == 1000000
            and cut["confirmed"] == 0
        )
        assert (
            cut["seconds"] >= 3
            and cut["wallet_refused"]
            and cut["peer_refused"]
            and result["replay_equal"]
        )
        assert len(result["nodes"]) == len({n["member"] for n in result["nodes"]}) == 4
        for n in result["nodes"]:
            assert n["payment"] == receipt["payment"] and n["credits"] == 1
            assert n["confirmed"] == 1000000 and n["pending"] == 0
assert native["cut"]["request"] != native["race"]["request"]
lan = read("2026-12-22-lan.json")
assert lan["coin_sha"] == coin and lan["wallet_core_sha"] == wallet
assert len(lan["nodes"]) == len({x["member"] for x in lan["nodes"].values()}) == 4
a, b = lan["blocks"]
assert b["prev"] == a["checkpoint"] and [a["height"], b["height"]] == [1, 2]
assert a["payment"] != b["payment"] and a["block"] != b["block"]
balance = lan["opening"].copy()
for h, tx in enumerate((a, b)):
    assert (
        tx["status"] == "finalized"
        and tx["debit"] == tx["amount"] + tx["commission"] + tx["operations"]
    )
    assert len(set(tx["votes"])) >= 2 and set(tx["votes"]) <= {"V0", "V1", "V2"}
    balance[tx["sender"]] -= tx["debit"]
    balance[tx["recipient"]] += tx["amount"]
    for node in lan["nodes"].values():
        phases = node["phases_by_height"][h]
        assert set(phases) == {"hold", "debit", "credit"}
        assert all(
            len(set(m)) >= 2 and set(m) <= {"V0", "V1", "V2"} for m in phases.values()
        )
assert balance == lan["confirmed"] == dict(macos=4094995, windows=899495)
pair = read("network/paired.json")
assert len(pair["pairs"]) == 6
ids = set()
for item in pair["pairs"]:
    for row in item["payments"]:
        final = row["attempts"][-1]
        assert (
            final["outcome"] == "finalized"
            and row["notice"]["finalized_us"] >= final["submit_us"]
        )
        ids.add(final["payment"])
assert len(ids) == pair["unique_final_ids"] == 12
assert len({s["checkpoint"] for s in pair["receiver_states"]}) == 1
summary = read("2026-12-22-timing.json")
for i, net in enumerate(summary["runs"], 1):
    r = read(f"network/sample-{i}.json")
    assert r["network"] == net and r["coin_sha"] == coin and r["wallet_sha"] == wallet
assert len(set(summary["runs"])) == len(summary["runs"])
with tempfile.TemporaryDirectory() as work:
    subprocess.run([sys.executable, root / "network/summary.py"], check=True, cwd=work)
    assert (
        json.loads((Path(work) / "2026-12-22-timing.json").read_text(encoding="utf-8"))
        == summary
    )
recovery = read("network/resilience.json")
assert recovery["coin_sha"] == coin and recovery["wallet_sha"] == wallet
assert recovery["one_voter_cut"]["others_height"] == 1
outage = recovery["both_remote_voters_cut"]
assert (
    outage["status"] == "pending"
    and outage["observed_ms"] >= 3000
    and outage["replay_equal"]
)
assert recovery["gateway_cut"]["failed_wallet_queries"] == 2
assert (
    recovery["producer_restart"]["credits_per_node"] == [2] * 4
    and recovery["producer_restart"]["same_checkpoint"]
)
assert recovery["balances"] == [4698490, 300000]
gate = read("network/local-s05.json")
assert gate["success"] and gate["coin_sha"] == coin and not gate["problems"]
assert len(gate["cases"]) == gate["passed"] == 18
assert sum(t["required_s05"] for t in gate["cases"]) == gate["integrations"] == 9
checks = read("network/checks.json")
assert len(checks["standalone"]["passed"]) == 7 and len(checks["q18"]["passed"]) == 3
print(
    "OK: native, LAN, paired checkout, recovery, timing and integration records agree."
)

# Compare the updated reports independently of the original baseline.
from statistics import median
from math import ceil

updated = read("2026-12-22-recovery-tls.json")
local, ci = read("network/tls-s05.json"), read("network/ci-tls-s05.json")
assert updated["wallet_sha"] == local["wallet_sha"]
assert updated["coin_sha"] == coin
for check in (local, ci):
    assert check["coin_sha"] == coin and check["success"] and not check["problems"]
    assert check["passed"] == len(check["cases"]) == 23
    assert sum(case["required_s05"] for case in check["cases"]) == check["integrations"] == 11
assert local["cases"] == ci["cases"]
runs = updated["runs"]
assert len(runs) == 7
for run in runs:
    assert run["checked_nodes"] == 4
    assert [row["height"] for row in run["records"]] == list(range(1, 17))
    payments = [row for row in run["records"] if "mode" in row]
    assert len(payments) == 12 and len({row["mode"] for row in payments}) == 12
    assert all(row["proof_matches"] and row["replay_equal"] for row in payments)
for run in runs[4:]:
    assert run["wallet_sha"] == local["wallet_sha"] and run["transport"] == "TLSv1.3"
for label, batch in [("historical_slow_poll", runs[:1]), ("adjusted_before_tls", runs[1:4]),
                     ("adjusted_tls", runs[4:])]:
    totals = updated[label]
    assert sum(run["normal_receipt_reads"] for run in batch) == totals["normal_receipt_reads"]
    rows = [row for run in batch for row in run["records"]]
    groups = {
        "normal_us": [r["submit_final_us"] for r in rows if "mode" in r and r["mode"] != "delayed_qr"],
        "delayed_qr_us": [r["submit_final_us"] for r in rows if r.get("mode") == "delayed_qr"],
        "system_us": [r["sign_to_final_us"] for r in rows if "system" in r],
    }
    for key, times in groups.items():
        assert totals[key] == dict(n=len(times), median=median(times),
                                   p95=sorted(times)[ceil(.95 * len(times)) - 1], max=max(times))
assert updated["live_network"]["unchanged_audits"] == 4
assert updated["separate_coin_fixture"]["credits"] == 1
print("OK: TLS, fallback, payment timings and 23 local/CI results agree.")
