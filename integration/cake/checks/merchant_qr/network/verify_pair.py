"""Cross-check the signed node observations against both clients."""

import asyncio
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

os.chdir(Path(__file__).resolve().parent)
sys.path.insert(0, str(Path.cwd() / "simulations/computational/system_lab"))
import v2_node as v2


def data(name):
    return json.loads(Path(name + ".json").read_text())


if not __debug__:
    raise SystemExit("Enable assertions")

cfg = data("network")
voters = cfg["voters"]
profile = data("profile")
net = profile["network"]
if net != "e6320c142d8f7ee41e79bfa6a69e1ee89a584dcfe9a0d3ae02b6a254d9c54450":
    raise SystemExit("This verifier is specific to the recorded two-block run")

mac, win = data("macos-result"), data("windows-result")
rows = data("audit") | data("windows-audit")
assert set(rows) == {"mac-v0", "mac-reader", "win-v1", "win-v2"}
assert len(set(x["member"] for x in rows.values())) == 4
assert [rows[n]["member"] for n in ("mac-v0", "win-v1", "win-v2")] == voters
assert profile["binding"][4]["owners"][3:] == [mac["owner"], win["owner"]]
assert mac["network"] == win["network"] == net
assert (
    mac["sent"]["payment"] == win["received"]
    and win["sent"]["payment"] == mac["received"]
)
assert mac["checkpoint"] == win["checkpoint"] == win["sent"]["checkpoint"]
assert mac["height"] == win["height"] == 2
assert [mac["balance"], win["balance"]] == [4094995, 899495]
assert 5000000 - mac["balance"] - win["balance"] == sum(
    x["sent"]["commission"] + x["sent"]["operations"] for x in (mac, win)
)
for row in rows.values():
    assert (
        row["network"] == net
        and row["balances"] == [mac["balance"], win["balance"]]
        and row["height"] == 2
    )
    assert [b["receipt"] for b in row["blocks"]] == [mac["sent"], win["sent"]]
    assert all(
        b["credits"] == 1
        and len(b["voters"]) >= 2
        and all(len(b["phases"][phase]) >= 2 for phase in ("hold", "debit", "credit"))
        for b in row["blocks"]
    )
assert all(b["voters"] == ["V0", "V1"] for row in rows.values() for b in row["blocks"])
traffic = data("traffic")
assert (
    traffic["mac submit"] == traffic["windows submit"] == 1
    and traffic["windows settle"] > 0
)
blocks = []


async def verify():
    a = data("nodes")["mac-v0"]
    for h, tx in enumerate((mac, win), 1):
        _, record = await v2.call(
            ("127.0.0.1", a["port"]),
            net,
            "get",
            requester=v2.local_key(Path("mac-v0")),
            height=h,
            expected_member=a["node"],
        )
        b = record["body"]
        assert v2.payment.receipt(b, "finalized") == tx["sent"]
        assert sorted(voters)[b["input"]["miner"]] == voters[0]
        if h == 2:
            assert b["prev"] == mac["sent"]["checkpoint"]
        assert b["payload"]["work"]["mode"] == "aux"
        blocks.append(
            dict(
                sender=tx["os"],
                recipient=(win if h == 1 else mac)["os"],
                **tx["sent"],
                prev=b["prev"],
                producer="V0",
                work="aux",
                votes=["V0", "V1"],
            )
        )


asyncio.run(verify())
r = dict(
    verified_utc=datetime.now(timezone.utc).isoformat(timespec="seconds"),
    unit="atom",
    scope="Isolated Flutter S05 desktop apps, automatic disposable wallets, signed requests over private LAN TCP, no camera or manual approval",
    wallet_core_sha="61d72c78b531cf9403beba63f1f02aa647309ffd",
    coin_sha="841bc6f863d05e21760c95f4684ae94d307d0dbb",
    builds=dict(
        macos=dict(
            sha="62b08ab5b503c86734e751162902ba06a3f05e81",
            run=51038749299,
            zip_sha256="e5223324979194cbadcc08e731ba7e99404f4cac7c4544693eb09ef492918ed8",
        ),
        windows=dict(
            sha="482334098fce66db0a37f494e069d9b64ded3fc9",
            run=51039543953,
            zip_sha256="255337dfc45fb7d62ebcaec0221bf09377be05de22eed40dfd6b2ff75817cf92",
        ),
    ),
    network=net,
    profile=cfg["genesis"]["work_profile"],
    work_parent="synthetic lab only",
    macos=["V0", "reader"],
    windows=["V1", "V2"],
    opening=dict(macos=5000000, windows=0),
    confirmed=dict(macos=mac["balance"], windows=win["balance"]),
    blocks=blocks,
    verified_on_all_four=dict(
        equal_receipts=True,
        matching_received_ids=True,
        linked_checkpoints=True,
        height=2,
        credits_per_payment=1,
        reserved=0,
        required_votes=2,
    ),
    nodes={
        name: dict(
            member=row["member"], phases_by_height=[b["phases"] for b in row["blocks"]]
        )
        for name, row in rows.items()
    },
)
with Path("rechecked-lan.json").open("x") as out:
    out.write(json.dumps(r, indent=2) + "\n")
print("verified", r["confirmed"], [b["block"] for b in blocks])
