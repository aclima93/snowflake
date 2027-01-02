import UIKit

enum Battery {
    static let isPresent = true
}

extension AppModel {
    // Locking the screen stops the proxy, until iOS runs it in the background.
    // Without a charger, that is better than an unlocked device with an empty battery
    var keepsScreenOn: Bool { isProxyActive && isCharging }

    func followPower() async {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        let changes = NotificationCenter.default.notifications(named: UIDevice.batteryStateDidChangeNotification)
        setCharging(device.isPluggedIn)
        for await _ in changes {
            setCharging(device.isPluggedIn)
        }
    }
}

private extension UIDevice {
    var isPluggedIn: Bool { batteryState == .charging || batteryState == .full }
}
