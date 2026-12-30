import UIKit

extension AppModel {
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
