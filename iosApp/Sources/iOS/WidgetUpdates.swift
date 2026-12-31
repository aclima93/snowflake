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

extension AppModel {
    // Never returns
    func updateWidgets() async {
        var last = WidgetState.load()
        await followHome { home in
            guard let state = WidgetState(home) else { return true }
            defer { if !state.isRunning { ClosingTime.end() } }
            guard state != last else { return true }

            state.save()
            // iOS limits how often this works while the app is closed, so only a start or stop counts then
            if UIApplication.shared.applicationState != .background || state.isRunning != last.isRunning {
                WidgetState.showNew()
            }
            last = state
            return true
        }
    }

    // For when someone closes the app in the app switcher, which ends the proxy before the state can change
    func updateWidgetsBeforeQuitting() {
        let stopped = ui.home.HomeViewModel.State(
            snowflakeState: background.SnowflakeManager.State.Stopped.shared,
            config: home.value.config,
            stats: home.value.stats,
            isIgnoringBatteryOptimizations: home.value.isIgnoringBatteryOptimizations
        )
        WidgetState(stopped)?.save()
        WidgetState.showNew()
    }
}

extension AppModel {
    // For the switch in Control Center. iOS can freeze the app as soon as it returns, so everything is saved by then
    func setEnabledFromSwitch(_ isEnabled: Bool, defaults: UserDefaults = WidgetState.sharedDefaults) async {
        setEnabled(isEnabled)
        await followHome { home in
            guard home.config?.isEnabled == isEnabled else { return true }
            WidgetState(home)?.save(to: defaults)
            return false
        }
        WidgetState.showNew()
        try? await proxyRunner.schedule()
    }
}

extension WidgetState {
    static func showNew() {
        WidgetCenter.shared.reloadAllTimelines()
        ControlCenter.shared.reloadAllControls()
    }

    // Nil until the app has read its settings
    init?(_ home: ui.home.HomeViewModel.State, now: Date = .now) {
        guard let config = home.config else { return nil }
        status = switch home.snowflakeState.sealedType() {
        case _ where !config.isEnabled: .disabled
        case .stopped: config.background ? .waiting : .needsOpenApp
        case .starting: .starting
        case .running(let running):
            running.value.clientsConnected > 0 ? .helping(Int(running.value.clientsConnected)) : .looking
        }
        stats = LocalDay(home.stats.date).isToday
            ? Stats(
                connections: home.stats.connections,
                inboundBytes: home.stats.inboundBytes,
                outboundBytes: home.stats.outboundBytes
            )
            : Stats()
        day = Calendar.current.startOfDay(for: now)
    }
}
