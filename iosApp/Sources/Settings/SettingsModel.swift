import Shared

// Lives while the settings screen is open, like its view model on Android
@MainActor
final class SettingsModel: Identifiable {
    let state: FlowState<ui.settings.SettingsViewModel.State>

    private let viewModel: ui.settings.SettingsViewModel
    private let dependencies: Dependencies

    init(dependencies: Dependencies) {
        self.dependencies = dependencies
        viewModel = dependencies.settingsViewModel()
        state = FlowState(viewModel.state)
    }

    deinit {
        dependencies.close(viewModel: viewModel)
    }

    func onEvent(_ event: any ui.settings.SettingsViewModel.Event) {
        _ = viewModel.onEvent(event: event)
    }
}
