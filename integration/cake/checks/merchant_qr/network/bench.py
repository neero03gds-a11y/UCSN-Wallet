"""One disposable S05 network. SSH transports launch settings and audit results only."""

import asyncio as a
import secure_link
import hashlib
import json
import os
import shlex
import secrets
import sys
import subprocess
import tempfile
import time
import traceback
from datetime import datetime, timezone
from pathlib import Path
from types import SimpleNamespace

win = sys.argv[1] == "win"
root = Path(os.environ.get("COIN", "../S05")).resolve()
lab = root / "simulations/computational/system_lab"
sys.path.insert(0, str(lab))
import v2_node as v

procs = []


async def spawn(*args):
    p = await a.create_subprocess_exec(
        *args, stdin=a.subprocess.PIPE, stdout=a.subprocess.PIPE, limit=v.LIMIT
    )
    procs.append(p)
    return p


async def read(p):
    data = await a.wait_for(p.stdout.readline(), 120)
    if not data:
        raise RuntimeError("client closed: " + str(await p.wait()))
    return json.loads(data)


def send(p, data):
    p.stdin.write(json.dumps(data).encode() + b"\n")


def tell(obj):
    print(json.dumps(obj), flush=True)


def us():
    return time.monotonic_ns() // 1000


async def node(name, peer=None):
    cmd = [
        sys.executable,
        "-B",
        root / "ucsn.py",
        "node",
        "serve",
        "--dir",
        tmp / name,
        "--config",
        cfg,
        "--listen",
        "127.0.0.1:0",
    ]
    if peer:
        cmd += ["--peer", peer]
    p = await spawn(*cmd)
    row = await read(p)
    assert row["network"] == net and row["node"] == v.public(v.local_key(tmp / name))
    nodes[name] = row
    return row["port"]


async def audit():
    reports = {}
    for name, row in nodes.items():

        async def rpc(op, row=row, **kw):
            return (
                await v.call(
                    ("127.0.0.1", row["port"]),
                    net,
                    op,
                    expected_member=row["node"],
                    **kw,
                )
            )[1]

        for i in range(100):
            s = await rpc("status")
            if s["height"] == 16:
                break
            await a.sleep(0.2)
        assert s["height"] == 16 and not any(s["reserved"])
        key = v.local_key(tmp / name)
        result = []
        prior = None
        for h in range(1, 17):
            x = await rpc("get", height=h, requester=key)
            b = x["body"]
            assert b["height"] == h and (prior is None or prior == b["prev"])
            prior = v.digest(b)
            voters = v.Node.votes(
                SimpleNamespace(network=net, voters=roster, owners=owners),
                prior,
                x["votes"],
                b,
            )
            assert len(voters) >= 2
            if "external_payment" in b["input"]:
                assert v.settlement.checked(
                    x["settlement"], v.settlement.statements(net, b, prior), roster
                )
                result.append(v.payment.receipt(b, "finalized"))
            else:
                result.append(
                    dict(
                        height=h,
                        message=v.digest(b["input"]["system_message"]),
                        checkpoint=prior,
                        block=b["payload"]["h"],
                    )
                )
        assert prior == s["checkpoint"]
        payments = [r for r in result if "payment" in r]
        assert len(set(r["payment"] for r in payments)) == len(payments) == 12
        for op, who, one, other, two in [
            ("incoming-transfers", "recipient", 4, "sender", 3),
            ("outgoing-transfers", "sender", 3, "recipient", 4),
        ]:
            p = await rpc(op, **{who: owners[one]}, limit=50)
            assert (
                p["receipts"] == [dict(r, **{other: owners[two]}) for r in payments]
                and not p["more"]
            )
        reports[name] = dict(state=s, entries=result)
    return reports


async def main():
    global net, roster, owners
    assert sys.flags.optimize == 0
    keys = [
        v.public(v.local_key(tmp / name))
        for name in (["V1", "V2"] if win else ["V0", "R"])
    ]
    # Generate a random per-run wrapping password locally on each host.
    # No secret goes through SSH, command arguments, configuration or reports.
    password = secrets.token_urlsafe(32)
    if sys.platform == "win32":
        # SSH sessions may have no Credential Manager logon session. Use
        # CurrentUser DPAPI locally. Only the protected blob goes to disk.
        protect = """
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Security
$scope = [Security.Cryptography.DataProtectionScope]::CurrentUser
$value = [Text.Encoding]::UTF8.GetBytes([Console]::ReadLine())
$sealed = [Security.Cryptography.ProtectedData]::Protect($value, $null, $scope)
[IO.File]::WriteAllBytes('trial.dpapi', $sealed)
$stored = [IO.File]::ReadAllBytes('trial.dpapi')
$clear = [Security.Cryptography.ProtectedData]::Unprotect($stored, $null, $scope)
if (-not [Linq.Enumerable]::SequenceEqual($value, $clear)) { exit 1 }
"""
        subprocess.run(["powershell.exe", "-NoProfile", "-NonInteractive", "-Command", protect],
                       input=password + "\n", text=True, cwd=tmp, check=True,
                       stdout=subprocess.DEVNULL)
    elif sys.platform == "darwin":
        from keyring.backends.macOS import Keyring
        keyring = Keyring()
        service = "org.ucsn.s05.measure"
        keyring.set_password(service, tmp.name, password)
        if keyring.get_password(service, tmp.name) != password:
            raise RuntimeError("Cannot recover the trial key")
    else:
        raise RuntimeError("The paired benchmark requires a supported local key store")
    wallet = await spawn(
        os.environ.get("DARTVM", "./dartvm.exe"),
        "money.dill",
        "sender" if win else "receiver",
    )
    send(wallet, dict(vault=str(tmp / "trial.vault"), password=password))
    del password
    if not win:
        remote = await spawn(*shlex.split(os.environ["SSH"]), os.environ["TARGET"])
    owner = (await read(wallet))["owner"]
    if win:
        tell(dict(keys=keys, owner=owner))
        config = json.loads(input())
    else:
        info = await read(remote)
        voters = [keys[0], *info["keys"]]
        genesis = json.loads((lab / "scenario.json").read_text())
        genesis.pop("blocks")
        genesis.update(work_profile="q15-active48-v2-lab-v1")
        genesis["opening"][3:] = [[0, 5000000], [0, 100000]]
        config = dict(
            version=v.VERSION,
            genesis=genesis,
            voters=voters,
            payments=dict(
                owners=voters + [info["owner"], owner],
                ops=5,
                settlement="network-v2",
                receiver_requests=v.payment.RECEIVER_REQUESTS,
                shared_levy=v.payment.SHARED_LEVY,
                wallet_economy=v.payment.WALLET_ECONOMY,
                community="ws06-v2",
                profile_rates=[[1, 17], [5, 23]],
            ),
        )
        send(remote, config)
    cfg.write_text(json.dumps(config))
    scenario, roster, policy = v.load_config(cfg)
    owners = policy["owners"]
    binding = v.network_binding(scenario, roster, policy)
    net = v.digest(binding)
    if win:
        profile = json.loads(input())
        assert profile["network"] == net and profile["host"].startswith("192.168.")
        tunnel = await secure_link.bridge(profile, v.LIMIT)
        addr = "127.0.0.1:" + str(tunnel.sockets[0].getsockname()[1])
        await node("V1", addr)
        await node("V2", addr)
        tell({"joined": True})
        assert input().strip() == "true"
        profile["payment_peers"] = [
            dict(host="127.0.0.1", port=row["port"], member=row["node"], network=net)
            for row in nodes.values()
        ]
        send(wallet, profile)
        while True:
            data = await read(wallet)
            tell(data)
            if "ops" in data:
                break
        tell(await audit())
        return
    port = await node("V0")
    await node("R", "127.0.0.1:" + str(port))
    lan = json.loads((root / "lan.json").read_text())
    slot = {}

    async def notice(mode):
        start = us()
        send(wallet, dict(observe=mode))
        proof = await read(wallet)
        return dict(proof, ingress_to_verified_balance_us=us() - start)

    async def accept(rd, wr, delay):
        try:
            if wr.get_extra_info("peername")[0] != lan["windows"]:
                return
            raw = await a.wait_for(rd.readline(), 6)
            m = json.loads(raw)
            if m.get("network") != net:
                return
            op = m["op"]
            if op not in ("status", "get"):
                print("begin", op, us(), flush=True)
            if delay:
                await a.sleep(0.094)
            if op == "trial-code" and not slot:
                slot["mode"] = m["mode"]
                send(wallet, dict(mode=slot["mode"]))
                inv = await read(wallet)
                slot["make_us"] = inv["make_us"]
                reply = json.dumps(inv["invoice"]).encode() + b"\n"
            elif op == "trial-proof" and m["mode"] == slot["mode"]:
                proof = await slot["task"]
                reply = (
                    json.dumps(dict(proof, make_us=slot["make_us"])).encode() + b"\n"
                )
                slot.clear()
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
                "community-info",
                "community-submit",
                "community-receipt",
                "community-final",
            }:
                if op == "submit" and slot and "task" not in slot:
                    slot["task"] = a.create_task(notice(slot["mode"]))
                r, w = await a.open_connection("127.0.0.1", port, limit=v.LIMIT)
                try:
                    w.write(raw)
                    await w.drain()
                    reply = await a.wait_for(r.readline(), 120)
                finally:
                    await v.close_writer(w)
            else:
                return
            if delay:
                await a.sleep(0.094)
            if op not in ("status", "get"):
                print("end", op, len(reply), us(), flush=True)
            wr.write(reply)
            await wr.drain()
        except (ConnectionError, TimeoutError) as err:
            print(type(err).__name__, flush=True)
        except Exception:
            traceback.print_exc()
        finally:
            await v.close_writer(wr)

    tls, der = secure_link.identity(tmp / "tls", lan["mac"])
    servers = [
        await a.start_server(
            lambda r, w, d=d: accept(r, w, d), lan["mac"], 0, limit=v.LIMIT, ssl=tls, ssl_handshake_timeout=5
        )
        for d in [False, True]
    ]
    try:
        regular, delayed = [srv.sockets[0].getsockname()[1] for srv in servers]
        profile = dict(
            host=lan["mac"],
            tls_der=der,
            port=regular,
            delayed=delayed,
            network=net,
            member=keys[0],
            binding=binding,
        )
        send(remote, profile)
        assert (await read(remote))["joined"]
        send(wallet, dict(profile, host="127.0.0.1", port=port, tls_der=None))
        assert (await read(wallet))["online"]
        print("four nodes ready", flush=True)
        send(remote, True)
        rows = []
        while True:
            data = await read(remote)
            if "ops" in data:
                break
            print(
                data.get("mode", data.get("system")),
                data.get("submit_final_us", data.get("sign_to_final_us")),
                flush=True,
            )
            rows.append(data)
        other = await read(wallet)
        reports = await read(remote) | await audit()
        assert len(reports) == 4 and all(x == reports["V0"] for x in reports.values())
        assert len(rows) == 16
        for item, record in zip(rows, reports["V0"]["entries"], strict=True):
            if "receipt" in item:
                assert (
                    item["receipt"] == record
                    and item["proof"]["payment"] == record["payment"]
                )
            else:
                assert (
                    item["message"] == record["message"]
                    and item["height"] == record["height"]
                )
        state = reports["V0"]["state"]
        assert state["balances"][3:] == [
            rows[-1]["confirmed"],
            rows[-1]["proof"]["confirmed"],
        ]
        report = dict(
            utc=datetime.now(timezone.utc).isoformat(timespec="seconds"),
            network=net,
            clock="microseconds, monotonic by process",
            transport="TLSv1.3",
            delayed_qr_added_rtt_ms=188,
            windows_sender_calls=data["ops"],
            mac_receiver_calls=other["ops"],
            records=rows,
            verified_nodes=sorted(reports),
            state=state,
            system_blocks=[r for r in reports["V0"]["entries"] if "message" in r],
            coin_sha="841bc6f863d05e21760c95f4684ae94d307d0dbb",
            wallet_sha=os.environ["UCSN_WALLET_SHA"],
            kernel_sha256=hashlib.sha256(Path("money.dill").read_bytes()).hexdigest(),
        )
        Path("timing-" + net[:10] + ".json").write_text(
            json.dumps(report, indent=2) + "\n"
        )
        print("verified", net, state["balances"][3:], flush=True)
    finally:
        for srv in servers:
            srv.close()


async def run():
    try:
        await main()
    finally:
        for p in reversed(procs):
            if not p.stdin.is_closing():
                p.stdin.close()
            if p.returncode is None:
                try:
                    await a.wait_for(p.wait(), 1 if p.stdout.at_eof() else 0.4)
                except TimeoutError:
                    p.terminate()
                    await p.wait()


if not win and (len(os.environ.get("UCSN_WALLET_SHA","")) != 40 or
                set(os.environ["UCSN_WALLET_SHA"]) - set("0123456789abcdef")):
    raise SystemExit("Supply the exact UCSN_WALLET_SHA used for this benchmark")
# No automatic cleanup. A timed-out process may still have a payment in flight.
private = Path.home() / ".ucsn-s05-measure"
private.mkdir(mode=0o700, exist_ok=True)
tmp = Path(tempfile.mkdtemp(prefix="s05-measure-", dir=private))
cfg = tmp / "network.json"
nodes = {}
a.run(run())
