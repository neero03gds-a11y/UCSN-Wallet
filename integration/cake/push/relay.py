"""Private, read-only S05 -> Apple alert relay. Never opens a wallet vault."""
import argparse
import asyncio
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import time


def apple_alert(payment, held, hu):
    if hu:
        message = "Bejövő utalás lefoglalva." if held else "Bejövő utalás jóváírva."
    else:
        message = "Incoming transfer held." if held else "Incoming transfer credited."
    return {"aps": {"alert": {"title": "UCSN", "body": message}, "sound": "default"},
            "ucsn_event": payment}


def deliver(args, registration, payment, payload):
    data = json.dumps(payload).encode()
    if args.simulator:
        subprocess.run(["xcrun", "simctl", "push", args.simulator, registration["topic"], "-"],
                       input=data, check=True, timeout=30, stdout=subprocess.DEVNULL)
        return
    token, topic = registration["token"], registration["topic"]
    if not re.fullmatch(r"[a-f0-9]{2,512}", token) or not re.fullmatch(r"[A-Za-z0-9.-]+", topic):
        raise ValueError("Invalid APNs registration")
    host = "api.push.apple.com" if args.production else "api.sandbox.push.apple.com"
    # Keep the device token out of argv and logs. A refused request never advances the cursor.
    config = f'url = "https://{host}/3/device/{token}"\n'
    response = subprocess.run(["curl", "--disable", "--silent", "--http2", "--max-time", "20", "--cert", str(args.cert),
                               "--header", "apns-topic: " + topic, "--header", "apns-push-type: alert",
                               "--header", "apns-collapse-id: " + payment, "--header", "apns-priority: 10",
                               "--header", "apns-expiration: " + str(int(time.time()) + 86400),
                               "--data-binary", data.decode(), "--output", os.devnull, "--write-out", "%{http_code}",
                               "--config", "-"], input=config.encode(), stdout=subprocess.PIPE, check=True)
    if response.stdout != b"200":
        raise RuntimeError("APNs returned " + response.stdout.decode("ascii"))


async def watch(args, registration, send=deliver, stop_after_final=False):
    sys.path.insert(0, str(args.coin.resolve() / "simulations/computational/system_lab"))
    import v2_node as v2
    p = registration["peer"]
    owner = registration["owner"]
    key = hashlib.sha256(v2.encode([p["network"], owner, registration["topic"], registration["token"]])).hexdigest()
    with sqlite3.connect(args.state, isolation_level=None) as db:
        db.execute("CREATE TABLE IF NOT EXISTS watches (key TEXT PRIMARY KEY, height INTEGER, alerted TEXT)")
        db.execute("INSERT OR IGNORE INTO watches VALUES (?,?,NULL)", (key, registration["after"]))
        while True:
            try:
                # The CLI runs a single watch. Protect concurrent starts and the durable delivery cursor.
                db.execute("BEGIN IMMEDIATE")
                height, alerted = db.execute("SELECT height,alerted FROM watches WHERE key=?", (key,)).fetchone()
                _, notice = await v2.call((p["host"], p["port"]), p["network"], "incoming-notice",
                                          owner=owner, after=height, wait_ms=1500, expected_member=p["member"])
                v2.check_incoming_notice(notice, p["network"], owner, height)
                held = notice["status"] == "held"
                if notice["status"] != "idle":
                    intent = notice["packet"]["body"]["input"]["external_payment"]["intent"]
                    payment = v2.digest([v2.payment.DOMAIN, intent])
                    if alerted != payment:
                        send(args, registration, payment, apple_alert(payment, held, registration.get("lang") == "hu"))
                    alerted = payment if held else None
                db.execute("UPDATE watches SET height=?,alerted=? WHERE key=?",
                           (height if held else notice["height"], alerted, key))
                db.commit()
                if stop_after_final and notice["status"] == "finalized":
                    return
            except (OSError, ValueError, RuntimeError, subprocess.SubprocessError, sqlite3.OperationalError) as error:
                db.rollback()
                print("Alert relay retry:", type(error).__name__, flush=True, file=sys.stderr)
                await asyncio.sleep(2)
            if 'held' in locals() and held:
                await asyncio.sleep(.2)


if __name__ == "__main__":
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--coin", type=Path, required=True)
    parser.add_argument("--registration", type=Path, required=True)
    parser.add_argument("--state", type=Path, required=True)
    targets = parser.add_mutually_exclusive_group(required=True)
    targets.add_argument("--cert", type=Path, help="Local APNs provider PEM certificate and key")
    targets.add_argument("--simulator", help="Booted iOS simulator UDID, for local delivery tests")
    parser.add_argument("--production", action="store_true")
    args = parser.parse_args()
    asyncio.run(watch(args, json.loads(args.registration.read_text())))
