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

# Use a deployment target supported by newer Xcode installations too.
project = target / 'macos/Runner.xcodeproj/project.pbxproj'
project.write_text(project.read_text().replace('MACOSX_DEPLOYMENT_TARGET = 10.15;', 'MACOSX_DEPLOYMENT_TARGET = 12.0;'))
podfile = target / 'macos/Podfile'
if not podfile.exists():
    flutter=Path(shutil.which('flutter')).resolve().parents[1]
    shutil.copy2(flutter / "packages/flutter_tools/templates/cocoapods/Podfile-macos",podfile)
if podfile.exists():
    podfile.write_text(podfile.read_text().replace("platform :osx, '10.15'", "platform :osx, '12.0'").replace(
        "flutter_additional_macos_build_settings(target)",
        "flutter_additional_macos_build_settings(target)\n    target.build_configurations.each { |cfg| cfg.build_settings['MACOSX_DEPLOYMENT_TARGET'] = '12.0' }"))
