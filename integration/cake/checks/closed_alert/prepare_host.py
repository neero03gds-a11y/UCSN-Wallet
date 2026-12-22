"""Install the actual UCSN Cake overlay and iOS channel into a simulator-only Flutter host."""
from pathlib import Path
import shutil
import sys
import subprocess

here = Path(__file__).resolve().parent
cake = here.parents[1]
host = Path(sys.argv[1]).resolve()
subprocess.run(["flutter", "create", "--platforms=ios", "--no-pub", "--project-name", "cake_wallet", str(host)], check=True)
shutil.copytree(cake / "keys/lib/ucsn_lab", host / "lib/ucsn_lab")
(host / "pubspec.yaml").write_text((cake / "keys/pubspec.yaml").read_text().replace("name: ucsn_ws03_lab","name: cake_wallet\nversion: 1.0.0+1"))
shutil.copyfile(cake / "keys/pubspec.lock",host / "pubspec.lock")
delegate = host / "ios/Runner/AppDelegate.swift"
s = delegate.read_text()
anchor = 'GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)'
assert s.count(anchor) == 1
s = s.replace(anchor, anchor+'\n    installUcsnPush(engineBridge.applicationRegistrar.messenger())')
pos=s.rindex('}')
delegate.write_text('import UserNotifications\n'+s[:pos]+(cake/'push/receiver.swift.inc').read_text()+'\n'+s[pos:])
sys.path.insert(0, str(cake / 'tool'))
from prepare import stage_route_area
stage_route_area(host)
subprocess.run([sys.executable,str(here/'stage_test.py'),str(host)],check=True)
