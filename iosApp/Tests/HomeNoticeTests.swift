import Shared
import Testing
@testable import Snowflake

@MainActor
struct HomeNoticeTests {
    @Test(arguments: [
        (false, false, "Keep this app open to help the most."),
        (true, false, "Keep this app open on Wi-Fi to help the most."),
        (false, true, "Keep this app open while charging to help the most."),
        (true, true, "Keep this app open on Wi-Fi while charging to help the most.")
    ])
    func namesOnlyTheConditionsThatAreOn(unmeteredOnly: Bool, chargingOnly: Bool, expected: String) {
        let notice = makeNotice(unmeteredOnly: unmeteredOnly, chargingOnly: chargingOnly)
        #expect(String(localized: notice.whileOpen) == expected)
    }

    func makeNotice(
        background: Bool = true,
        unmeteredOnly: Bool = true,
        chargingOnly: Bool = false
    ) -> HomeNotice {
        HomeNotice(config: .init(
            isEnabled: true, background: background, unmeteredOnly: unmeteredOnly, chargingOnly: chargingOnly
        ))
    }
}
