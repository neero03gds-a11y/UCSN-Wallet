"""Install simulator-only diagnostics into an already staged disposable Cake checkout."""
from pathlib import Path
import shutil
import sys
root=Path(sys.argv[1])
p=root/'ios/Runner/AppDelegate.swift'
s=p.read_text()
anchor='        case "profile":'
assert s.count(anchor)==1
p.write_text(s.replace(anchor, '''        case "ciDelivered":
            UNUserNotificationCenter.current().getDeliveredNotifications { list in
                let ids = list.compactMap { $0.request.content.userInfo["ucsn_event"] as? String }
                DispatchQueue.main.async { reply(ids) }
            }
        case "profile":
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            if let address = call.arguments as? String,
               let profile = try? String(contentsOf: docs.appendingPathComponent("ws08-profile.json"), encoding: .utf8) {
                UserDefaults.standard.set(profile, forKey: "ucsn.alert.peer." + address)
            }
'''))
shutil.copyfile(Path(__file__).with_name('simulator.dart'),root/'lib/ws08_simulator.dart')
