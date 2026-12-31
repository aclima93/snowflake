import KotlinCoroutineSupport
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
    func updateWidgets(in defaults: UserDefaults = SharedStorage.defaults) async {
        var wasRunning: Bool?
        await followWidgetState { state in
            state.save(to: defaults)
            // iOS limits how often this works while the app is closed, so only a start or stop counts then
            if UIApplication.shared.applicationState != .background || state.isRunning != wasRunning {
                reloadWidgets()
            }
            if !state.isRunning { ClosingTime.end() }
            wasRunning = state.isRunning
            return true
        }
    }

    // For the last moments of the app, when there is no time to wait for the state to change
    func showStoppedInWidgets(in defaults: UserDefaults = SharedStorage.defaults) {
        if var state = WidgetState.load(from: defaults), let config = home.value.config {
            state.status = WidgetState.Status(config, activity: nil)
            state.save(to: defaults)
        }
        reloadWidgets()
    }

    // For switches outside the app. iOS can freeze it as soon as this returns, so everything is saved by then
    func setEnabledFromSwitch(_ isEnabled: Bool, savingIn defaults: UserDefaults = SharedStorage.defaults) async {
        Diary.note("switch outside the app \(isEnabled)")
        setEnabled(isEnabled)
        await followWidgetState { state in
            guard state.isEnabled == isEnabled else { return true }
            state.save(to: defaults)
            return false
        }
        reloadWidgets()
        try? await proxyRunner.schedule()
    }

    // Ends when the action returns false
    private func followWidgetState(_ action: (WidgetState) -> Bool) async {
        do {
            for try await state in dependencies.savedHomeState().asAsyncSequence() {
                guard let state = WidgetState(state) else { continue }
                if !action(state) { return }
            }
        } catch {}
    }
}

extension WidgetState {
    // Nil if the settings are unknown
    init?(_ home: ui.home.HomeViewModel.State) {
        guard let config = home.config else { return nil }
        status = Status(config, activity: ProxyActivity(home.snowflakeState))
        stats = Stats(
            connections: home.stats.connections,
            inboundBytes: home.stats.inboundBytes,
            outboundBytes: home.stats.outboundBytes
        )
        let date = Date(timeIntervalSince1970: Double(home.stats.date.toEpochDays()) * 86400)
        day = Self.day(of: date, in: .gmt)
    }
}

extension WidgetState.Status {
    init(_ config: models.AppConfig, activity: ProxyActivity?) {
        self = if !config.isEnabled {
            .disabled
        } else if let activity {
            .running(activity)
        } else {
            config.background ? .waiting : .needsOpenApp
        }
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
