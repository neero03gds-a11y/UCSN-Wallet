"""Generate an isolated desktop target from the unmodified Cake S05 modules."""
from pathlib import Path
import shutil
import subprocess
import sys

here = Path(__file__).resolve().parent
keys = here.parents[1] / 'keys'
target = Path(sys.argv[1]).resolve()
if target.exists():
    raise SystemExit("Choose an empty build location")
subprocess.run([shutil.which('flutter') or 'flutter', 'create', '--no-pub', '--platforms=windows,macos', '--org', 'org.ucsn',
                '--project-name', 'ucsn_s05_trial', str(target)], check=True)
shutil.copytree(keys / 'lib/ucsn_lab', target / 'lib/ucsn_lab')
shutil.copy2(here / 'main.dart', target / 'lib/main.dart')
text = (keys / 'pubspec.yaml').read_text()
text = text.replace('ucsn_ws03_lab','ucsn_s05_trial').replace('  path_provider:', '  qr_flutter: 4.1.0\n  path_provider:')
(target/'pubspec.yaml').write_text(text+'\nflutter:\n  uses-material-design: true\n')
shutil.copy2(here / 'pubspec.lock' if (here/'pubspec.lock').exists() else keys/'pubspec.lock', target/'pubspec.lock')
for name in ['DebugProfile','Release']:
    ent = target / 'macos/Runner' / (name+'.entitlements')
    data = ent.read_text()
    if 'com.apple.security.network.client' not in data:
        ent.write_text(data.replace('</dict>', '<key>com.apple.security.network.client</key><true/>\n</dict>'))
