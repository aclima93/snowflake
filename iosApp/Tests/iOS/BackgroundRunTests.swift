import Foundation
import Testing
@testable import Snowflake

extension AppModelTests {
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
