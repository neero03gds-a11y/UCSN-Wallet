"""Measure the repository's WS06 fixture without modifying production modules."""

import json
import subprocess
import sys
import tempfile
from pathlib import Path

keys, coin, output = (Path(arg).resolve() for arg in sys.argv[1:])
src = (keys / "tool/ws06_roundtrip.dart").read_text()
src = (
    src.replace(
        "    Future<Json> update(",
        """    final timings = <Json>[];
    Future<Json> update(""",
    )
    .replace(
        "      final receipt = await sendCommunity(",
        """      final timer = Stopwatch()..start();
      final receipt = await sendCommunity(""",
    )
    .replace(
        "      return (await communityInfo(peer, vault.address, owner))",
        """      timings.add({'kind':kind, if (value is! Map) 'value':value,
                   'message':receipt['message'], 'height':receipt['height'],
                   'sign_final_us':timer.elapsedMicroseconds});
      return (await communityInfo(peer, vault.address, owner))""",
    )
    .replace("        await matchesOwner(", "        await timedMatch(")
    .replace(
        "    final networkCard =",
        """    Future<bool> timedMatch(String endpoint, Json view) async {
      final timer = Stopwatch()..start();
      final match = await matchesOwner(endpoint, view);
      timings.add({'kind':'direct_owner_match','roundtrip_us':timer.elapsedMicroseconds});
      return match;
    }
    final networkCard =""",
    )
    .replace(
        "    print(\n      'WS06 PASS:",
        """    print(jsonEncode(timings));
    print(
      'WS06 PASS:""",
    )
)
with tempfile.TemporaryDirectory() as tmp:
    script = Path(tmp) / "measured.dart"
    script.write_text(src)
    raw = subprocess.check_output(
        [
            "dart",
            "--packages=" + str(keys / ".dart_tool/package_config.json"),
            script,
            coin,
        ],
        cwd=keys,
        text=True,
        timeout=180,
    )
    assert "WS06 PASS" in raw
    (observations,) = [
        json.loads(row) for row in raw.splitlines() if row.startswith("[{")
    ]
    assert len(observations) == 8
    output.write_text(
        json.dumps(
            dict(loopback=True, verified=True, observations=observations), indent=2
        )
        + "\n"
    )
