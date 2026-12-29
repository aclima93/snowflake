import Foundation
import Shared
import Testing
@testable import Snowflake

@MainActor
struct AppModelTests {
    private let proxy = FakeProxy()
    private let scheduler = FakeBackgroundScheduler()

    @Test(.timeLimit(.minutes(1)))
    func runsTheProxyWhileEnabledAndOpen() async throws {
        let model = makeModel()
        #expect(!model.isProxyActive)

        model.setOpen(true)
        model.setEnabled(true)
        try await wait { model.isProxyActive && proxy.isRunning }
        #expect(model.home.value.config?.isEnabled == true)

        model.setOpen(false)
        try await wait { !model.isProxyActive && !proxy.isRunning }

        // The proxy waits 30 seconds before starting again
        model.setOpen(true)
        try await wait { model.isProxyActive }
        #expect(!proxy.isRunning)

        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }

    @Test(.timeLimit(.minutes(1)))
    func aBackgroundRunEndsWhenIOSAsks() async throws {
        let model = makeModel()
        model.setEnabled(true)
        try await wait { scheduler.isScheduled }
        #expect(!model.isProxyActive)

        let task = FakeTask()
        model.run(task)
        try await wait { proxy.isRunning }
        #expect(task.success == nil)

        // iOS only needs to know once the proxy has stopped
        task.onCompleted = { [proxy] in #expect(!proxy.isRunning) }
        task.expirationHandler?()
        try await wait { task.success != nil }
        #expect(task.success == false)
    }

    @Test(.timeLimit(.minutes(1)))
    func aBackgroundRunEndsWhenTheRulesNoLongerAllowIt() async throws {
        let model = makeModel()
        model.setEnabled(true)
        let task = FakeTask()
        model.run(task)
        try await wait { proxy.isRunning }

        model.setEnabled(false)
        try await wait { task.success != nil }
        #expect(task.success == true)
        #expect(!proxy.isRunning)
        try await wait { !scheduler.isScheduled }
    }

    @Test(.timeLimit(.minutes(1)))
    func settingsAreSavedAndApplyAtOnce() async throws {
        let model = makeModel()
        model.setOpen(true)
        model.setEnabled(true)
        try await wait { proxy.isRunning }

        // The test never says that the device is charging
        let settings = model.makeSettings()
        settings.onEvent(ui.settings.SettingsViewModel.Event.ChargingOnlyChange(value: true))
        settings.onEvent(ui.settings.SettingsViewModel.Event.CapacityChange(value: models.Capacity.Unlimited.shared))
        try await wait { !proxy.isRunning && settings.state.value.capacityWasChanged }

        let reopened = model.makeSettings()
        try await wait { reopened.state.value.config != nil && reopened.state.value.capacity != nil }
        #expect(reopened.state.value.config?.chargingOnly == true)
        #expect(reopened.state.value.capacity?.value == 0)
        #expect(!reopened.state.value.capacityWasChanged)

        reopened.onEvent(ui.settings.SettingsViewModel.Event.ChargingOnlyChange(value: false))
        try await wait { model.isProxyActive }
        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }

    @Test(.timeLimit(.minutes(1)))
    func statisticsUpdateWhileOpen() async throws {
        let model = makeModel()
        let stats = model.makeStats()
        try await wait { stats.table.total != nil }
        #expect(stats.table.days.map(\.connections) == [0])

        model.setOpen(true)
        model.setEnabled(true)
        try await wait { proxy.isRunning }
        proxy.events?.connected()
        try await wait { stats.table.total?.connections == 1 }
        #expect(stats.table.days.map(\.connections) == [1])

        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }

    private func makeModel() -> AppModel {
        let dependencies = Dependencies(
            snowflakeProxy: proxy,
            backgroundScheduler: scheduler,
            dataDirectory: URL.temporaryDirectory.appending(path: UUID().uuidString).path()
        )
        // So the test also passes on a computer that uses a phone's hotspot
        _ = dependencies.settingsViewModel()
            .onEvent(event: ui.settings.SettingsViewModel.Event.UnmeteredOnlyChange(value: false))
        return AppModel(dependencies: dependencies)
    }

    private func wait(until condition: () -> Bool) async throws {
        while !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}

private final class FakeTask: BackgroundTask {
    var expirationHandler: (() -> Void)?
    var onCompleted: () -> Void = {}
    private(set) var success: Bool?

    func setTaskCompleted(success: Bool) {
        onCompleted()
        self.success = success
    }
}
