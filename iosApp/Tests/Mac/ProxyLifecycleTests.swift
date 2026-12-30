import AppKit
import Shared
import Testing
@testable import Snowflake

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func theProxyStopsWhileTheMacSleeps() async throws {
        let notifications = NotificationCenter()
        let model = makeModel()
        var refreshes = 0
        let lifecycle = ProxyLifecycle(model: model, notifications: notifications) { refreshes += 1 }
        lifecycle.start()
        #expect(lifecycle.activity == nil)

        model.setEnabled(true)
        try await wait { proxy.isRunning && lifecycle.activity != nil }

        notifications.post(name: NSWorkspace.willSleepNotification, object: nil)
        try await wait { !model.isProxyActive && !proxy.isRunning && lifecycle.activity == nil }

        // It is active again at once, but waits before it starts the library
        notifications.post(name: NSWorkspace.didWakeNotification, object: nil)
        try await wait { model.isProxyActive }
        #expect(!proxy.isRunning)
        try await wait { refreshes == 2 }

        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }

    @Test(.timeLimit(.minutes(1)))
    func quittingWaitsForTheProxyToStop() async throws {
        let model = makeModel()
        let lifecycle = ProxyLifecycle(model: model, notifications: NotificationCenter()) {}
        lifecycle.start()
        model.setEnabled(true)
        try await wait { proxy.isRunning }

        await lifecycle.stopProxy()
        #expect(!proxy.isRunning)
        #expect(!model.isProxyActive)
    }
}
