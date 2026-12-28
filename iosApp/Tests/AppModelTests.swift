import Foundation
import Shared
import Testing
@testable import Snowflake

@MainActor
struct AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func runsTheProxyWhileEnabledAndOpen() async throws {
        let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let proxy = FakeProxy()
        let dependencies = Dependencies(snowflakeProxy: proxy, dataDirectory: directory.path())
        // So the test also passes on a computer that uses a phone's hotspot
        let settings = dependencies.settingsViewModel()
        _ = settings.onEvent(event: ui.settings.SettingsViewModel.Event.UnmeteredOnlyChange(value: false))
        let model = AppModel(dependencies: dependencies)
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

    private func wait(until condition: () -> Bool) async throws {
        while !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}
