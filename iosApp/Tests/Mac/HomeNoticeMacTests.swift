import Testing
@testable import Snowflake

extension HomeNoticeTests {
    @Test(arguments: [true, false])
    func closingTheWindowChangesNothing(background: Bool) {
        let expected = "It keeps running when you close this window, and stops while your Mac sleeps."
        #expect(String(localized: makeNotice(background: background).whenClosed) == expected)
    }
}
