import Foundation
import Testing
@testable import Snowflake

struct TextTests {
    @Test func countsUseSingularAndPlural() {
        #expect(String(localized: .persons(1)) == "1 person")
        #expect(String(localized: .persons(2)) == "2 persons")
        #expect(String(localized: .settingsCapacitySpecific(1)) == "Help 1 person at the same time")
        #expect(String(localized: .settingsCapacitySpecific(5)) == "Help 5 persons at the same time")
        #expect(String(localized: .statsConnectionsCount(1)) == "1 connection")
        #expect(String(localized: .statsConnectionsCount(12)) == "12 connections")
    }

    @Test func aboutLinksToTheSnowflakeSite() {
        let links = AttributedString.withLinks(.aboutText2).runs.compactMap(\.link)
        #expect(links == [URL(string: "https://snowflake.torproject.org")])
    }

    @Test func statisticsRowNamesItsNumbers() {
        let row = LocalizedStringResource.statsRow("Today", "12 connections", "1.2 MB", "653.7 MB")
        #expect(String(localized: row) == "Today, 12 connections, 1.2 MB received, 653.7 MB sent")
    }
}
