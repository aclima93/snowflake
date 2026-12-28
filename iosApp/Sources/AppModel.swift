import Observation
import Shared

// Connects the screens to the shared Kotlin code
@MainActor
@Observable
final class AppModel {
    static let shared = AppModel(dependencies: Dependencies(snowflakeProxy: AppleSnowflakeProxy()))

    let home: FlowState<ui.home.HomeViewModel.State>

    var isProxyActive: Bool {
        if case .stopped = home.value.snowflakeState.sealedType() { false } else { true }
    }

    @ObservationIgnored private let homeViewModel: ui.home.HomeViewModel
    @ObservationIgnored private let proxyRunner: background.ProxyRunner
    @ObservationIgnored private let refreshServers: domain.RefreshStunServers
    @ObservationIgnored private var task: Task<Void, Error>?

    init(dependencies: Dependencies) {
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

    func setOpen(_ isOpen: Bool) {
        proxyRunner.setAppOpen(value: isOpen)
    }

    func setEnabled(_ isEnabled: Bool) {
        _ = homeViewModel.onEvent(event: ui.home.HomeViewModel.Event.EnabledChange(value: isEnabled))
    }
}
