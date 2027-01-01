import KotlinCoroutineSupport
import Observation
import Shared

// Connects the screens to the shared Kotlin code
@MainActor
@Observable
final class AppModel {
    static let shared = {
        let model = AppModel(dependencies: .shared)
        Task { await model.followPower() }
        return model
    }()

    let home: FlowState<ui.home.HomeViewModel.State>

    // On a Mac, the app's menus open them too
    var sheet: Sheet?

    var isProxyActive: Bool {
        if case .stopped = home.value.snowflakeState.sealedType() { false } else { true }
    }

    @ObservationIgnored let dependencies: Dependencies
    @ObservationIgnored private let homeViewModel: ui.home.HomeViewModel
    @ObservationIgnored let proxyRunner: background.ProxyRunner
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

    func open(_ sheet: Sheet) {
        self.sheet = sheet
    }

    func closeSheet() {
        sheet = nil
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

    var isEnabled: Bool { home.value.config?.isEnabled == true }

    // For what has to follow the state without a screen, as in a background run. Never returns
    func followHome(_ action: (ui.home.HomeViewModel.State) -> Void) async {
        do {
            for try await state in homeViewModel.state.asAsyncSequence() {
                action(state)
            }
        } catch {}
    }

    func setEnabled(_ isEnabled: Bool) {
        _ = homeViewModel.onEvent(event: ui.home.HomeViewModel.Event.EnabledChange(value: isEnabled))
    }
}
