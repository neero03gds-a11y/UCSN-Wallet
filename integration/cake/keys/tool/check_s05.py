"""Run the Wallet suite against the pinned Coin checkout and reject missing evidence."""

import argparse
import json
import os
import subprocess
import tempfile
from pathlib import Path

KEYS = Path(__file__).resolve().parents[1]
WALLET = KEYS.parents[2]
COIN_SHA = "389dab917288d2a39a0ba030c8bdf38c3a75bc33"
REQUIRED = {
    ("merchant_outage_test.dart", "Recipient sees the hold through a link cut, then one credit"),
    ("s06_route_choice_test.dart", "Choose between two live producers and fall back after receiver link loss"),
    (
        "tls_test.dart",
        "TLS card exchange accepts the provisioned identity and rejects another certificate",
    ),
    (
        "recovery_test.dart",
        "Recover the same signed payment after restart, a lost reply and gateway failure",
    ),
    (
        "paired_checkout_test.dart",
        "Local and distant payers settle at one shop through different nodes",
    ),
    (
        "receiver_race_test.dart",
        "Two wallets use the same receiver-issued code at different nodes",
    ),
    (
        "saved_request_retry_test.dart",
        "Retry a saved request, or accept an intervening third-party payment",
    ),
    (
        "shop_code_test.dart",
        "One signed shop code pays once and reopens its receipt via another node",
    ),
    (
        "ws05_discount_test.dart",
        "Cake discount preview, signature, submission and final receipt",
    ),
    (
        "ws05_shared_test.dart",
        "Two Cake wallets sign a shared request and read both histories",
    ),
    (
        "ws07_economy_test.dart",
        "Verify both economic statements at three consecutive finalized checkpoints",
    ),
    ("ws08_notice_test.dart", "Two Cake approvals for one merchant QR"),
    (
        "ws08_notice_test.dart",
        "Recipient sees the hold through a link cut, then one credit",
    ),
}


def revision(path):
    if not (path / ".git").exists():
        raise ValueError(f"Missing Git checkout: {path.name}")

    def git(*args):
        return subprocess.check_output(["git", "-C", path, *args], text=True).strip()

    if git("status", "--porcelain"):
        raise ValueError(f"Uncommitted changes: {path.name}")
    return git("rev-parse", "HEAD")


def evaluate(events):
    suites, started, completed = {}, {}, set()
    passed, problems = [], []
    done = False
    for event in events:
        # Flutter also emits arrays with process notifications.
        if isinstance(event, list):
            continue
        kind = event["type"]
        if kind == "suite":
            suite = event["suite"]
            suites[suite["id"]] = Path(suite["path"]).name
        elif kind == "testStart":
            case = event["test"]
            if case["id"] in started:
                raise ValueError("Duplicate Flutter test ID")
            started[case["id"]] = case
        elif kind == "testDone":
            ident = event["testID"]
            if ident in completed or ident not in started:
                raise ValueError("Unmatched Flutter test completion")
            completed.add(ident)
            case = started[ident]
            name = case["name"]
            if event["skipped"] or case["metadata"]["skip"]:
                problems.append(f"skipped: {name}")
            elif event["result"] != "success":
                problems.append(f"failed: {name}")
            elif not event["hidden"]:
                passed.append((suites[case["suiteID"]], name))
        elif kind == "error":
            problems.append(f"Flutter error in test {event.get('testID')}")
        elif kind == "done":
            done = event["success"] is True
    if not done or completed != set(started):
        problems.append("Flutter run incomplete or unsuccessful")
    for item in sorted(REQUIRED):
        if passed.count(item) != 1:
            problems.append(f"Expected exactly one success: {item[0]} / {item[1]}")
    return passed, problems


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("coin", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    coin = args.coin.resolve()
    wallet_sha, coin_sha = revision(WALLET), revision(coin)
    if coin_sha != COIN_SHA or not (coin / "ucsn.py").is_file():
        raise ValueError(f"Expected UCSN-Coin at {COIN_SHA}")
    if os.getenv("GITHUB_ACTIONS") == "true" and wallet_sha != os.environ["GITHUB_SHA"]:
        raise ValueError("Wallet checkout differs from the event revision")
    if os.getenv("PYTHONOPTIMIZE"):
        raise ValueError("S05 fixtures require Python assertions")
    subprocess.run(["python3", "-B", "-c", "import cryptography, networkx"], check=True)
    # The Flutter console can mix "Shell:" log lines into --machine output.
    # Only the dedicated JSON reporter provides an isolated event stream.
    with tempfile.TemporaryDirectory() as work:
        events = Path(work) / "events.jsonl"
        run = subprocess.run(
            [
                "flutter",
                "test",
                "--no-pub",
                "-j",
                "1",
                "-r",
                "expanded",
                f"--file-reporter=json:{events}",
                f"--dart-define=UCSN_COIN_ROOT={coin}",
            ],
            cwd=KEYS,
        )
        with events.open(encoding="utf-8") as lines:
            passed, problems = evaluate(
                json.loads(line) for line in lines if line.strip()
            )
    if run.returncode:
        problems.append(f"flutter test exited with {run.returncode}")
    if (revision(WALLET), revision(coin)) != (wallet_sha, coin_sha):
        problems.append("Source changed during the tests")
    report = dict(
        wallet_sha=wallet_sha,
        coin_sha=coin_sha,
        success=not problems,
        passed=len(passed),
        integrations=len(REQUIRED & set(passed)),
        problems=problems,
        cases=[
            dict(file=f, name=n, required_s05=(f, n) in REQUIRED)
            for f, n in sorted(passed)
        ],
    )
    args.output.write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print(
        f"Wallet {wallet_sha}, Coin {coin_sha}, {len(passed)} passed, {report['integrations']}/{len(REQUIRED)} S05"
    )
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with Path(summary).open("a", encoding="utf-8") as out:
            print(
                f"### Wallet and Coin\n\nWallet `{wallet_sha}`  \nCoin `{coin_sha}`\n\n{len(passed)} passed. Required S05 cases:",
                file=out,
            )
            for item in sorted(REQUIRED):
                print(
                    f"- [{'x' if passed.count(item) == 1 else ' '}] {item[1]}", file=out
                )
    if problems:
        raise SystemExit("\n".join(problems))


if __name__ == "__main__":
    main()
