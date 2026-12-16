"""Print native simulator crash metadata without widget trees, wallet data or registers."""
import json
from pathlib import Path
import re
import subprocess
import sys
import time


def decode_report(path):
    raw = path.read_text(errors="replace").lstrip()
    decoder = json.JSONDecoder()
    entries = []
    while raw:
        entry, offset = decoder.raw_decode(raw)
        entries.append(entry)
        raw = raw[offset:].lstrip()
    return entries[-1]


def diagnose(device, pid, app_id):
    root = Path.home() / "Library/Logs"
    for attempt in range(10):
        reports = list((root / "DiagnosticReports").glob("**/*.ips"))
        reports += list((root / "CrashReporter/CoreSimulator" / device).glob("**/*.ips"))
        for path in sorted(reports, key=lambda p: p.stat().st_mtime, reverse=True):
            if time.time() - path.stat().st_mtime > 180:
                continue
            try:
                info = decode_report(path)
            except (OSError, ValueError):
                continue
            if info.get("pid") != pid and info.get("bundleInfo", {}).get("CFBundleIdentifier") != app_id:
                continue
            print("Crash report:", path.name, flush=True)
            for key in ("exception", "termination", "asi", "ktriageinfo"):
                if key in info:
                    print(key, json.dumps(info[key], ensure_ascii=True)[:3500], flush=True)
            for thread in info.get("threads", []):
                if thread.get("triggered"):
                    print("Crashed thread:", [f.get("symbol", f.get("imageIndex"))
                                              for f in thread.get("frames", [])[:16]], flush=True)
            return
        time.sleep(2)
    print("No matching IPS report. Inspecting simulator launch diagnostics.", flush=True)
    logs = subprocess.run(["xcrun", "simctl", "spawn", device, "log", "show", "--last", "3m",
                           "--style", "compact", "--predicate", 'process == "Runner" OR process == "ReportCrash"'],
                          capture_output=True, text=True, errors="replace", timeout=60)
    native = re.compile(r"dyld|library not loaded|symbol not found|NSException|unrecognized selector|terminating app|FlutterEngine|SIGABRT|code signature", re.I)
    for line in [line for line in logs.stdout.splitlines() if native.search(line)][-25:]:
        if not any(value in line for value in ("UCSN-WS03", "ws03-local-", "mnemonic")):
            print(line[:700], flush=True)


if __name__ == "__main__":
    diagnose(sys.argv[1], int(sys.argv[2]), sys.argv[3])
