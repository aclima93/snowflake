import Shared

// Lives while the statistics screen is open, like its view model on Android
@MainActor
final class StatsModel: Identifiable {
    var table: ui.stats.StatsTable { ui.stats.StatsTable(state: state.value) }

    private let state: FlowState<ui.stats.StatsViewModel.State>
    private let viewModel: ui.stats.StatsViewModel
    private let dependencies: Dependencies

    init(dependencies: Dependencies) {
        self.dependencies = dependencies
        viewModel = dependencies.statsViewModel()
        state = FlowState(viewModel.state)
    }

    deinit {
        dependencies.close(viewModel: viewModel)
    }
}
