import Observation
import Shared
import UIKit

// Connects the screens to the shared Kotlin code
@MainActor
@Observable
final class AppModel {
    static let shared = {
        let model = AppModel(dependencies: Dependencies(
            snowflakeProxy: AppleSnowflakeProxy(),
            backgroundScheduler: AppleBackgroundScheduler()
        ))
        Task { await model.followBattery() }
        return model
    }()

    let home: FlowState<ui.home.HomeViewModel.State>

    var isProxyActive: Bool {
        if case .stopped = home.value.snowflakeState.sealedType() { false } else { true }
    }

    @ObservationIgnored private let dependencies: Dependencies
    @ObservationIgnored private let homeViewModel: ui.home.HomeViewModel
    @ObservationIgnored private let proxyRunner: background.ProxyRunner
    @ObservationIgnored private let refreshServers: domain.RefreshStunServers
    @ObservationIgnored private var task: Task<Void, Error>?

    init(dependencies: Dependencies) {
        self.dependencies = dependencies
        homeViewModel = dependencies.homeViewModel()
        home = FlowState(homeViewModel.state)
        proxyRunner = dependencies.proxyRunner
        refreshServers = dependencies.refreshStunServers
        task = Task { [proxyRunner] in try await proxyRunner.run() }
    }

    deinit {
        task?.cancel()
    }

    // Without a new list, the proxy uses the last one or the default server
    func refreshStunServers() async {
        try? await refreshServers()
    }

    func makeSettings() -> SettingsModel {
        SettingsModel(dependencies: dependencies)
    }

    func makeStats() -> StatsModel {
        StatsModel(dependencies: dependencies)
    }

    func setOpen(_ isOpen: Bool) {
        proxyRunner.setAppOpen(value: isOpen)
    }

    func setCharging(_ isCharging: Bool) {
        proxyRunner.setCharging(value: isCharging)
    }

    // iOS closes the app if it takes too long to complete the task after calling the expiration handler
    func run(_ task: some BackgroundTask) {
        let run = Task {
            try? await proxyRunner.runInBackground()
            task.setTaskCompleted(success: !Task.isCancelled)
        }
        task.expirationHandler = { run.cancel() }
    }

    private func followBattery() async {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        let changes = NotificationCenter.default.notifications(named: UIDevice.batteryStateDidChangeNotification)
        setCharging(device.isPluggedIn)
        for await _ in changes {
            setCharging(device.isPluggedIn)
        }
    }

    func setEnabled(_ isEnabled: Bool) {
        _ = homeViewModel.onEvent(event: ui.home.HomeViewModel.Event.EnabledChange(value: isEnabled))
    }
}

private extension UIDevice {
    var isPluggedIn: Bool { batteryState == .charging || batteryState == .full }
}
