import Foundation
import Testing
@testable import Snowflake

extension AppModelTests {
    // iOS can freeze the app as soon as the switch's action returns
    @Test(.timeLimit(.minutes(1)))
    func theSwitchSavesEverythingBeforeItReturns() async throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let model = makeModel()

        await model.setEnabledFromSwitch(true, defaults: defaults)
        #expect(model.isEnabled)
        #expect(scheduler.isScheduled)
        #expect(WidgetState.load(from: defaults).status == .waiting)
        // The app is closed, so only a background run can start it
        #expect(!model.isProxyActive)

        await model.setEnabledFromSwitch(false, defaults: defaults)
        #expect(!model.isEnabled)
        #expect(!scheduler.isScheduled)
        #expect(WidgetState.load(from: defaults).status == .disabled)
    }
}
