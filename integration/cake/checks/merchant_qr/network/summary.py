import json
import math
import statistics
from collections import defaultdict
from pathlib import Path

dest = Path.cwd()
key = "2026-12-22"
names = {
    "address": "Címre utalás",
    "qr": "QR-cím, összeg a küldőnél",
    "qr_amount": "QR-cím összeggel",
    "signed_v1": "Aláírt, egy magasságra szóló kérelem",
    "signed_v2": "Tartós, egyszer fizethető QR",
    "shop": "Megnevezett fizető bolti megbízása",
    "shared": "Megosztott jutalék",
    "raised": "Önként emelt díj",
    "discount": "Kedvezményes díj",
    "exit_zero": "Kilépés utáni utalás",
    "returned": "Visszalépés utáni utalás",
    "delayed_qr": "Tartós QR, további 188 ms RTT",
    "publish": "Profil közzététele",
    "withdraw": "Profil visszavonása",
    "participation_off": "Önkéntes kilépés",
    "participation_on": "Visszalépés",
}
files = sorted(Path(__file__).parent.glob("sample-*.json"))
if not files or not __debug__:
    raise SystemExit("Expected sample files and enabled assertions")


def read(p):
    return json.loads(Path(p).read_text(encoding="utf-8"))


runs = [read(p) for p in files]


def stat(v):
    v = [x / 1000 for x in v if x is not None]
    if not v:
        return dict(n=0)
    return dict(
        n=len(v),
        median=round(statistics.median(v), 3),
        minimum=round(min(v), 3),
        maximum=round(max(v), 3),
        p95=round(sorted(v)[math.ceil(0.95 * len(v)) - 1], 3),
    )


def aggregate(rs):
    samples = defaultdict(list)
    calls = defaultdict(list)
    for r in rs:
        assert (
            r["verified_nodes"] == ["R", "V0", "V1", "V2"]
            and r["state"]["height"] == 16
        )
        assert r["state"]["balances"][3:] == [3793175, 1300747] and not any(
            r["state"]["reserved"]
        )
        assert len(r["records"]) == 16
        assert (
            len({x["receipt"]["payment"] for x in r["records"] if "receipt" in x}) == 12
        )
        source, target = 5000000, 100000
        for height, row in enumerate(r["records"], 1):
            if "receipt" in row:
                tx = row["receipt"]
                assert tx["height"] == height and tx["status"] == "finalized"
                source -= tx["debit"]
                target += row["proof"]["credit"]
                assert (
                    source == row["confirmed"] and target == row["proof"]["confirmed"]
                )
            else:
                assert row["height"] == height
                assert any(
                    x["message"] == row["message"] and x["height"] == height
                    for x in r["system_blocks"]
                )
                source -= row["fee"]
        assert [source, target] == r["state"]["balances"][3:]
        assert r["records"][-1]["receipt"]["checkpoint"] == r["state"]["checkpoint"]
        for row in r["records"]:
            mode = row.get("mode", row.get("system"))
            samples[mode].append(row)
        for side in ["windows_sender_calls", "mac_receiver_calls"]:
            for call in r[side]:
                kind = (
                    "model"
                    if call["mode"] == "delayed_qr" and side.startswith("win")
                    else "lan"
                    if side.startswith("win")
                    else "local"
                )
                calls[kind + "/" + call["op"]].append(call["us"])
    assert set(samples) == set(names)
    items = {}
    for mode, rows in samples.items():
        assert len(rows) == len(rs)
        if "receipt" not in rows[0]:
            items[mode] = {
                k.removesuffix("_us"): stat([x[k] for x in rows])
                for k in ["sign_to_final_us", "start_to_readback_us"]
            }
            continue
        for x in rows:
            a = x["receipt"]
            assert (
                a["payment"] == x["proof"]["payment"]
                and a["block"] == x["proof"]["block"]
                and x["replay_equal"]
            )
            assert (
                a["debit"] == x["proof"]["credit"] + a["commission"] + a["operations"]
            )
        items[mode] = dict(
            bps=rows[0]["bps"],
            amount=rows[0]["receipt"]["amount"],
            commission=rows[0]["receipt"]["commission"],
            credit=rows[0]["proof"]["credit"],
        )
        for k in (
            "invoice",
            "verify_quote",
            "sign_save",
            "submit_first",
            "submit_final",
            "request_final",
            "replay",
        ):
            items[mode][k] = stat([x[k + "_us"] for x in rows])
        for k in (
            "held",
            "watch_to_final",
            "watch_to_balance",
            "ingress_to_verified_balance",
        ):
            items[mode][k] = stat([x["proof"][k + "_us"] for x in rows])
    return dict(
        modes=items,
        lan_submit_final=stat(
            [
                x["submit_final_us"]
                for r in rs
                for x in r["records"]
                if x.get("mode") not in {"delayed_qr", None}
            ]
        ),
        lan_watch_final=stat(
            [
                x["proof"]["watch_to_final_us"]
                for r in rs
                for x in r["records"]
                if x.get("mode") not in {"delayed_qr", None}
            ]
        ),
        calls={k: stat(v) for k, v in sorted(calls.items())},
    )


def save(obj, p):
    p.write_text(json.dumps(obj, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def fmt(n):
    return f"{n:,.1f}".replace(",", " ").replace(".", ",")


def summarize():
    summary = dict(
        unit="ms",
        money="atom",
        method="median, min, max and nearest-rank p95. *_us raw fields converted to ms in this summary.",
        runs=[r["network"] for r in runs],
        all_complete=aggregate(runs),
    )
    if len(runs) > 1:
        summary["without_simulators"] = aggregate(runs[1:])
    save(summary, dest / (key + "-timing.json"))
    data = summary.get("without_simulators", summary["all_complete"])
    print("samples:", len(runs))
    out = [
        "| Mód | Jutalék (atom) | Beadás → nyugta (ms) | Figyelés → igazolás (ms) | Kérés → nyugta (ms) | Újrabeadás (ms) |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for k, m in data["modes"].items():
        if "bps" in m:
            out.append(
                "| "
                + names[k]
                + " | "
                + str(m["commission"])
                + " | "
                + " | ".join(
                    fmt(m[j]["median"])
                    for j in (
                        "submit_final",
                        "watch_to_final",
                        "request_final",
                        "replay",
                    )
                )
                + " |"
            )
    out += [
        "",
        "| Rendszerüzenet | Aláírástól a végleges nyugtáig (ms) | Lekérdezéssel és visszaolvasással (ms) |",
        "|---|---:|---:|",
    ]
    for k, m in data["modes"].items():
        if "bps" not in m:
            out.append(
                "| "
                + names[k]
                + " | "
                + fmt(m["sign_to_final"]["median"])
                + " | "
                + fmt(m["start_to_readback"]["median"])
                + " |"
            )
    out += [
        "",
        "| Kérés a Windows-tárcából | Darab | Medián (ms) | p95 (ms) | Maximum (ms) |",
        "|---|---:|---:|---:|---:|",
    ]
    for k, v in data["calls"].items():
        if k.startswith("lan/"):
            out.append(
                "| `"
                + k.split("/")[1]
                + "` | "
                + str(v["n"])
                + " | "
                + " | ".join(fmt(v[j]) for j in ("median", "p95", "maximum"))
                + " |"
            )
    Path("tables.md").write_text("\n".join(out) + "\n", encoding="utf-8")
    print(
        "payment median",
        stat(
            [
                x["submit_final_us"]
                for r in runs[1:] or runs
                for x in r["records"]
                if x.get("mode") not in ("delayed_qr", None)
            ]
        ),
    )


summarize()
