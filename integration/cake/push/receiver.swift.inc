// Included in the pinned Cake AppDelegate by the UCSN trial overlay.
private var ucsnEnrollment: FlutterResult?
private var ucsnTimeout: DispatchWorkItem?

private func installUcsnPush(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "org.ucsn.wallet/alerts", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, reply in
        guard let self = self else { reply(FlutterError(code: "closed", message: nil, details: nil)); return }
        switch call.method {
        case "token":
            guard self.ucsnEnrollment == nil else { reply(FlutterError(code: "busy", message: nil, details: nil)); return }
            self.ucsnEnrollment = reply
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { allowed, _ in
                DispatchQueue.main.async {
                    guard allowed else {
                        self.finishUcsnEnrollment(FlutterError(code: "denied", message: nil, details: nil)); return
                    }
                    let timeout = DispatchWorkItem { [weak self] in
                        self?.finishUcsnEnrollment(FlutterError(code: "timeout", message: nil, details: nil))
                    }
                    self.ucsnTimeout = timeout
                    DispatchQueue.main.asyncAfter(deadline: .now() + 20, execute: timeout)
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        case "export":
            guard let args = call.arguments as? [String:String], let contents = args["json"],
                  let address = args["address"], let profile = args["profile"],
                  let root = self.window?.rootViewController else {
                reply(FlutterError(code: "unavailable", message: nil, details: nil)); return
            }
            do {
                let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let file = folder.appendingPathComponent("ucsn-private-alert-registration.json")
                try Data(contents.utf8).write(to: file, options: [.atomic, .completeFileProtection])
                let sheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
                sheet.excludedActivityTypes = [.postToFacebook, .postToTwitter, .copyToPasteboard]
                var presenter = root
                while let next = presenter.presentedViewController { presenter = next }
                sheet.popoverPresentationController?.sourceView = presenter.view
                sheet.popoverPresentationController?.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 1, height: 1)
                sheet.completionWithItemsHandler = { _, complete, _, _ in
                    try? FileManager.default.removeItem(at: folder)
                    if complete { UserDefaults.standard.set(profile, forKey: "ucsn.alert.peer." + address) }
                    reply(complete)
                }
                presenter.present(sheet, animated: true)
            } catch { reply(FlutterError(code: "export", message: nil, details: nil)) }
        case "profile":
            guard let address = call.arguments as? String else { reply(nil); return }
            reply(UserDefaults.standard.string(forKey: "ucsn.alert.peer." + address))
        default: reply(FlutterMethodNotImplemented)
        }
    }
}

private func finishUcsnEnrollment(_ value: Any) {
    ucsnTimeout?.cancel()
    ucsnTimeout = nil
    let callback = ucsnEnrollment
    ucsnEnrollment = nil
    callback?(value)
}

override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    finishUcsnEnrollment(["token": deviceToken.map { String(format: "%02x", $0) }.joined(),
                          "topic": Bundle.main.bundleIdentifier ?? ""])
}

override func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
    finishUcsnEnrollment(FlutterError(code: "registration", message: error.localizedDescription, details: nil))
}
