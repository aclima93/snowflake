import Shared
import UIKit
import WidgetKit

// iOS freezes the app moments after it closes. This gives the proxy time to stop, and the widgets to show it
@MainActor
enum ClosingTime {
    private static var task = UIBackgroundTaskIdentifier.invalid

    static func start() {
        end()
        task = UIApplication.shared.beginBackgroundTask { end() }
    }

    static func end() {
        UIApplication.shared.endBackgroundTask(task)
        task = .invalid
    }
}

// Includes the switch in Control Center
@MainActor
private func reloadWidgets() {
    WidgetCenter.shared.reloadAllTimelines()
    ControlCenter.shared.reloadAllControls()
}

extension AppModel {
    // Never returns
    func updateWidgets() async {
        var wasRunning: Bool?
        await followHome { home in
            guard home.config != nil else { return true }

            let activity = ProxyActivity(home.snowflakeState)
            let isRunning = activity != nil
            ProxyActivity.save(activity)
            // iOS limits how often this works while the app is closed, so only a start or stop counts then
            if UIApplication.shared.applicationState != .background || isRunning != wasRunning {
                reloadWidgets()
            }
            if !isRunning { ClosingTime.end() }
            wasRunning = isRunning
            return true
        }
    }

    // For the last moments of the app, when there is no time to wait for the state to change
    func showStoppedInWidgets() {
        ProxyActivity.save(nil)
        reloadWidgets()
    }

    // For switches outside the app. iOS can freeze it as soon as this returns, so everything is saved by then
    func setEnabledFromSwitch(_ isEnabled: Bool) async {
        Diary.note("switch outside the app \(isEnabled)")
        setEnabled(isEnabled)
        await followHome { $0.config?.isEnabled != isEnabled }
        reloadWidgets()
        try? await proxyRunner.schedule()
    }
}

extension ProxyActivity {
    // Nil if it is stopped
    init?(_ state: any background.SnowflakeManager.State) {
        switch state.sealedType() {
        case .stopped: return nil
        case .starting: self = .starting
        case .running(let running):
            self = running.value.clientsConnected > 0 ? .helping(Int(running.value.clientsConnected)) : .looking
        }
    }
}
