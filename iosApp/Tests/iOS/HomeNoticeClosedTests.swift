import Testing
@testable import Snowflake

extension HomeNoticeTests {
    @Test func saysWhatHappensWhenTheAppIsClosed() {
        let withBackground = makeNotice(background: true).whenClosed
        #expect(String(localized: withBackground) == "When it is closed, iOS decides when Snowflake can run.")
        let withoutBackground = makeNotice(background: false).whenClosed
        #expect(String(localized: withoutBackground) == "It stops when you close the app.")
    }
}
