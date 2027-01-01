import Foundation
import Shared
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

    @Test func aboutShowsTheVersion() {
        #expect(Bundle.main.version.first?.isNumber == true)
        #expect(String(localized: .aboutVersion("1.0")) == "Version 1.0")
    }

    @Test func aboutLinksToTheSnowflakeSite() {
        let links = AttributedString.withLinks(.aboutText2).runs.compactMap(\.link)
        #expect(links == [URL(string: "https://snowflake.torproject.org")])
    }

    @Test func statisticsRowNamesItsNumbers() {
        let row = LocalizedStringResource.statsRow("Today", "12 connections", "1.2 MB", "653.7 MB")
        #expect(String(localized: row) == "Today, 12 connections, 1.2 MB received, 653.7 MB sent")
    }

    @Test func voiceOverHearsOnlyWhenTheProxyStartsOrStops() {
        typealias State = background.SnowflakeManager.State
        let running = State.Running(clientsConnected: 0)
        #expect(running.announcement.map { String($0.characters) } == "Snowflake: Looking for someone to help…")
        #expect(State.Stopped.shared.announcement.map { String($0.characters) } == "Snowflake: Stopped")
        #expect(State.Starting.shared.announcement == nil)
        // Someone connecting is not news
        #expect(running.isRunning == State.Running(clientsConnected: 2).isRunning)
    }
}
