"""Run the Cake payment panels against a clean Coin checkout and emit public evidence."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

KEYS = Path(__file__).resolve().parents[1]
WALLET = KEYS.parents[2]


def revision(repo):
    def git(*args):
        return subprocess.check_output(["git", "-C", repo, *args], text=True).strip()

    if git("status", "--porcelain"):
        raise SystemExit(f"Uncommitted files in {repo}")
    return git("rev-parse", "HEAD")


def main(coin, output):
    sources = [revision(WALLET), revision(coin)]
    with tempfile.TemporaryDirectory() as tmp:
        race = Path(tmp) / "race.json"
        outage = Path(tmp) / "outage.json"
        subprocess.run(["flutter", "test", "--no-pub", "-j", "1", "-r", "expanded",
                        f"--dart-define=UCSN_COIN_ROOT={coin}", "test/ws08_notice_test.dart"],
                       check=True, cwd=KEYS,
                       env=dict(os.environ, UCSN_RACE_REPORT=str(race), UCSN_WS08_REPORT=str(outage)))
        first = json.loads(race.read_text())
        second = json.loads(outage.read_text())

    if sources != [revision(WALLET), revision(coin)]:
        raise SystemExit("Sources changed during the test")
    cut = second["outage"]
    held = cut["balances"][1]
    final = second["final_state"]
    report = {
        "utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "wallet_sha": sources[0], "coin_sha": sources[1],
        "scope": "Cake Flutter widgets, QR payload callback, loopback S05 processes",
        "unit": "atom",
        "same_qr": first,
        "disconnect": {
            "request": second["request"], "payer_payment": second["payer_payment"],
            "offline": {"seconds": round(cut["elapsed_s"], 3),
                        "held_payment": second["held_payment"],
                        "ui_held": second["held_visible_offline"],
                        "ui_pending": second["offline_pending_atoms"],
                        "ui_confirmed": second["offline_confirmed_atoms"],
                        "pending": held["pending_incoming"], "confirmed": held["confirmed"],
                        "wallet_refused": cut["wallet_refused"], "peer_refused": cut["peer_refused"]},
            "shop_payment": final["receipt"]["payment"],
            "shop_ui_confirmed": second["final_recipient_atoms"],
            "identical_receipt": second["identical_receipt"],
            "replayed_receipt": second["replayed_receipt"],
            "nodes": final["observations"],
        },
    }
    with output.open("x", encoding="utf-8") as file:
        json.dump(report, file, indent=2, ensure_ascii=False)
        file.write("\n")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: python3 tool/check_merchant.py COIN_ROOT NEW_REPORT.json")
    main(Path(sys.argv[1]).resolve(), Path(sys.argv[2]))
