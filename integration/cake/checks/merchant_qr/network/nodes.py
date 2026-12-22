import asyncio
import secure_link
import json
import os
import subprocess
import sys
import traceback
from collections import Counter
from pathlib import Path
from types import SimpleNamespace

home = Path(__file__).resolve().parent
os.chdir(home)
lab = home / "simulations/computational/system_lab"
sys.path.insert(0, str(lab))
import v2_node as v2


def write(name, obj):
    tmp = Path(name + ".tmp")
    tmp.write_text(json.dumps(obj, indent=2))
    tmp.replace(name + ".json")


def read(name):
    return json.loads(Path(name + ".json").read_text())


def init():
    if any((home / n).exists() for n in ("network.json", "nodes.json", "profile.json")):
        raise SystemExit("Use a fresh session directory")

    mac, win = sys.argv[2:4]
    voters = sys.argv[4:7]
    keys = sys.argv[7:9]
    assert len(set(keys + voters)) == 5 and all(
        len(bytes.fromhex(k)) == 32 for k in keys + voters
    )
    genesis = json.loads((lab / "scenario.json").read_text())
    genesis.pop("blocks")
    genesis.update(work_profile="q15-active48-v2-lab-v1")
    genesis["opening"][3:] = [[0, 5000000], [0, 0]]
    write(
        "network",
        dict(
            version=v2.VERSION,
            genesis=genesis,
            voters=voters,
            payments=dict(
                owners=voters + keys,
                ops=5,
                settlement="network-v2",
                receiver_requests=v2.payment.RECEIVER_REQUESTS,
            ),
        ),
    )
    write("lan", dict(mac=mac, windows=win))
    return


if not __debug__:
    raise SystemExit("Enable assertions")

if sys.argv[1] == "init":
    init()
    sys.exit(0)
scenario, roster, policy = v2.load_config(home / "network.json")
binding = v2.network_binding(scenario, roster, policy)
network = v2.digest(binding)
lan = read("lan")
nodes = {}
children = []


def start(name, *peers):
    args = [
        sys.executable,
        "-B",
        "ucsn.py",
        "node",
        "serve",
        "--config",
        "network.json",
        "--dir",
        name,
        "--listen",
        "127.0.0.1:0",
    ]
    for p in peers:
        args += ["--peer", p]
    proc = subprocess.Popen(
        args,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE,
        stderr=open(name + ".log", "a"),
        text=True,
    )
    children.append(proc)
    row = json.loads(proc.stdout.readline())
    assert row["network"] == network
    nodes[name] = dict(**row, pid=proc.pid)
    return row["port"]


async def gateway(port, tls):
    codes = {}
    paired = asyncio.Event()
    calls = Counter()

    async def accept(r, w):
        try:
            async with asyncio.timeout(122):
                ip = w.get_extra_info("peername")[0]
                if ip not in lan.values():
                    return
                role = "mac" if ip == lan["mac"] else "windows"
                other = "windows" if role == "mac" else "mac"
                raw = await asyncio.wait_for(r.readline(), 8)
                msg = json.loads(raw)
                if msg.get("network") != network:
                    return
                op = msg.get("op")
                if op == "trial-qr":
                    if (
                        len(raw) > 16384
                        or not isinstance(msg.get("code"), str)
                        or not msg["code"].startswith("ucsn:")
                        or (role in codes and codes[role] != msg["code"])
                    ):
                        return
                    codes[role] = msg["code"]
                    if len(codes) == 2:
                        paired.set()
                    await asyncio.wait_for(paired.wait(), 95)
                    result = json.dumps({"code": codes[other]}).encode() + b"\n"
                elif op in {
                    "status",
                    "get",
                    "get-first",
                    "settle",
                    "relay-first",
                    "wallet-balance",
                    "wallet-quote",
                    "payment-info",
                    "incoming-transfers",
                    "outgoing-transfers",
                    "incoming-notice",
                    "payment-receipt",
                    "prior-transfer",
                    "submit",
                    "wallet-economy",
                }:
                    rd, wr = await asyncio.open_connection(
                        "127.0.0.1", port, limit=v2.LIMIT
                    )
                    try:
                        wr.write(raw)
                        await wr.drain()
                        result = await rd.readline()
                    finally:
                        await v2.close_writer(wr)
                else:
                    return
                calls[role + " " + op] += 1
                if calls[role + " " + op] <= 6 or op in ("submit", "settle"):
                    write("traffic", dict(calls))
                w.write(result)
                await w.drain()
        except (OSError, ValueError, TypeError, KeyError, AttributeError):
            pass
        finally:
            await v2.close_writer(w)

    return await asyncio.start_server(accept, lan["mac"], 0, limit=v2.LIMIT, ssl=tls, ssl_handshake_timeout=5)


async def serve(role):
    write("supervisor", dict(pid=os.getpid(), role=role))
    if role == "mac":
        port = start("mac-v0")
        start("mac-reader", "127.0.0.1:" + str(port))
        tls, der = secure_link.identity(home / "tls", lan["mac"])
        srv = await gateway(port, tls)
        write(
            "profile",
            dict(
                host=lan["mac"],
                tls_der=der,
                port=srv.sockets[0].getsockname()[1],
                network=network,
                member=nodes["mac-v0"]["node"],
                binding=binding,
            ),
        )
    elif role == "windows":
        profile = read("profile")
        assert profile["network"] == network and profile["host"] == lan["mac"]
        srv = await secure_link.bridge(profile, v2.LIMIT)
        addr = ("127.0.0.1", srv.sockets[0].getsockname()[1])
        await v2.call(addr, network, "status", expected_member=profile["member"])
        for name in ["win-v1", "win-v2"]:
            start(name, "%s:%s" % addr)
    else:
        raise ValueError(role)
    write("nodes", nodes)
    # This profile stays on the client host. Its loopback addresses are local.
    wallet_profile = read("profile")
    wallet_profile["payment_peers"] = [
        dict(host="127.0.0.1", port=row["port"], network=network, member=row["node"])
        for row in nodes.values() if row["node"] in roster
    ]
    write("wallet-profile", wallet_profile)
    while not Path("STOP").exists() and all(p.poll() is None for p in children):
        await asyncio.sleep(2)


async def audit():
    reports = {}
    for name, row in read("nodes").items():
        addr = ("127.0.0.1", row["port"])

        async def rpc(op, addr=addr, row=row, **kw):
            return (
                await v2.call(addr, network, op, expected_member=row["node"], **kw)
            )[1]

        state = await rpc("status")
        print(name, state["height"], state["balances"][3:], flush=True)
        if sys.argv[1] == "status":
            continue
        assert (
            state["height"] == 2
            and state["balances"][3:] == [4094995, 899495]
            and not any(state["reserved"])
        )
        key = v2.local_key(home / name)
        assert v2.public(key) == row["node"]
        blocks = []
        for h in (1, 2):
            packet = await rpc("get", height=h, requester=key)
            b = packet["body"]
            root = v2.digest(b)
            assert b["height"] == h and b["profile"] == "network-v2"
            if h == 2:
                assert (
                    b["prev"] == blocks[0]["receipt"]["checkpoint"]
                    and root == state["checkpoint"]
                    and b["payload"]["h"] == state["block"]
                )
            verified = v2.Node.votes(
                SimpleNamespace(
                    network=network, voters=roster, owners=policy["owners"]
                ),
                root,
                packet["votes"],
                b,
            )
            assert len(verified) >= 2
            proof = packet["settlement"]
            assert v2.settlement.checked(
                proof, v2.settlement.statements(network, b, root), roster
            )
            receipt = v2.payment.receipt(b, "finalized")
            source, target = [3, 4] if h == 1 else [4, 3]
            assert receipt["amount"] == (1000000 if h == 1 else 100000)
            page = await rpc(
                "incoming-transfers", recipient=policy["owners"][target], limit=20
            )
            assert not page["more"] and page["receipts"] == [
                dict(receipt, sender=policy["owners"][source])
            ]
            assert (
                await rpc("payment-receipt", payment=b["input"]["external_payment"])
                == receipt
            )

            def labels(keys):
                return sorted("V" + str(policy["owners"].index(k)) for k in keys)

            blocks.append(
                dict(
                    receipt=receipt,
                    credits=1,
                    voters=labels(verified),
                    phases={k: labels(v) for k, v in proof.items()},
                )
            )
        reports[name] = dict(
            member=row["node"],
            network=network,
            blocks=blocks,
            balances=state["balances"][3:],
            height=state["height"],
        )
    if reports:
        write("audit", reports)


try:
    if sys.argv[1] in ("audit", "status"):
        asyncio.run(audit())
    else:
        asyncio.run(serve(sys.argv[1]))
except BaseException:
    with open("error.log", "a") as f:
        traceback.print_exc(file=f)
    raise
finally:
    for child in children:
        if child.poll() is None:
            child.terminate()
