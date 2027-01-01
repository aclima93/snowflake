import Testing
@testable import Snowflake

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func theScreenOnlyStaysOnWhileHelpingWithACharger() async throws {
        let model = makeModel()
        model.setCharging(true)
        #expect(!model.keepsScreenOn)

        model.setOpen(true)
        model.setEnabled(true)
        try await wait { model.keepsScreenOn }

        model.setCharging(false)
        #expect(!model.keepsScreenOn)
        #expect(model.isProxyActive)

        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }
}
