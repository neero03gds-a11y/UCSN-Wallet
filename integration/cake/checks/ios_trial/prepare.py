"""Stage an isolated, unsigned, test-only iPhone wallet from the S05 source."""
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys

here = Path(__file__).resolve().parent
keys = here.parents[1] / "keys"
dest = Path(sys.argv[1]).resolve()
if dest.exists():
    raise SystemExit("Use a fresh destination outside the repository")
flutter = Path(shutil.which("flutter")).resolve()
subprocess.run([flutter, "create", "--no-pub", "--platforms=ios", "--org", "org.ucsn",
                "--project-name", "ucsn_test_wallet", dest], check=True)
shutil.copytree(keys / "lib/ucsn_lab", dest / "lib/ucsn_lab")
shutil.copy2(here / "main.dart", dest / "lib/main.dart")
spec = (keys / "pubspec.yaml").read_text().replace("ucsn_ws03_lab","ucsn_test_wallet")
spec = spec.replace("  path_provider:", """  flutter_localizations:
    sdk: flutter
  qr_flutter: 4.1.0
  mobile_scanner: 7.1.4
  path_provider:""")
(dest / "pubspec.yaml").write_text(spec+"\nversion: 0.1.0+1\nflutter:\n  uses-material-design: true\n")
if (here / "pubspec.lock").exists():
    shutil.copy2(here / "pubspec.lock", dest / "pubspec.lock")
ios = dest / "ios"
project = ios / "Runner.xcodeproj/project.pbxproj"
project.write_text(project.read_text().replace("IPHONEOS_DEPLOYMENT_TARGET = 13.0;", "IPHONEOS_DEPLOYMENT_TARGET = 15.0;"))
pod = (flutter.parents[1] / "packages/flutter_tools/templates/cocoapods/Podfile-ios").read_text()
(ios / "Podfile").write_text(pod.replace("# platform :ios, '13.0'", "platform :ios, '15.0'").replace(
    "flutter_additional_ios_build_settings(target)",
    """flutter_additional_ios_build_settings(target)
    target.build_configurations.each { |cfg| cfg.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0' }"""))
info = ios / "Runner/Info.plist"
data = plistlib.loads(info.read_bytes())
data.update(CFBundleDisplayName="UCSN Teszt", CFBundleDevelopmentRegion="hu",
            NSCameraUsageDescription="A kamera az UCSN tesztfizetés QR-kódját olvassa be.",
            NSLocalNetworkUsageDescription="A tárca a kijelölt UCSN tesztcsomópontoktól kér egyenleget és nyugtát.")
info.write_bytes(plistlib.dumps(data))
