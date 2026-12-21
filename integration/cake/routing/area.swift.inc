// One foreground fix. Only rounded coordinates cross the Flutter channel.
private final class UcsnRouteArea: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var pending: FlutterResult?
    private var timeout: DispatchWorkItem?

    static func install(_ messenger: FlutterBinaryMessenger) {
        let area = UcsnRouteArea()
        let channel = FlutterMethodChannel(name: "org.ucsn.wallet/route", binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            guard call.method == "area" else { result(FlutterMethodNotImplemented); return }
            guard area.pending == nil else { result(nil); return }
            area.pending = result
            let timer = DispatchWorkItem { [weak area] in area?.finish(nil) }
            area.timeout = timer
            DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: timer)
            area.manager.delegate = area
            if #available(iOS 14.0, *) {
                area.manager.desiredAccuracy = kCLLocationAccuracyReduced
            } else {
                area.manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
            }
            if CLLocationManager.authorizationStatus() == .notDetermined {
                area.manager.requestWhenInUseAuthorization()
            } else {
                area.check(CLLocationManager.authorizationStatus())
            }
        }
    }

    private func check(_ status: CLAuthorizationStatus) {
        guard pending != nil else { return }
        switch status {
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        case .notDetermined: break
        default: finish(nil)
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        check(status)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last, fix.horizontalAccuracy >= 0,
              abs(fix.timestamp.timeIntervalSinceNow) < 3600 else { finish(nil); return }
        finish([fix.coordinate.latitude.rounded(), fix.coordinate.longitude.rounded()])
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { finish(nil) }

    private func finish(_ value: Any?) {
        timeout?.cancel()
        timeout = nil
        let result = pending
        pending = nil
        manager.delegate = nil
        manager.stopUpdatingLocation()
        result?(value)
    }
}
