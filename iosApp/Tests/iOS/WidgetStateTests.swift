import Foundation
import Shared
import Testing
@testable import Snowflake

struct WidgetStateTests {
    typealias ProxyState = background.SnowflakeManager.State

    // An old day, so none of it should show as today's
    private let stats = models.DayStats(
        date: ExportedKotlinPackages.kotlinx.datetime.LocalDate(year: 2026, month: 1, day: 15),
        connections: 12,
        failedConnections: 0,
        inboundBytes: 1,
        outboundBytes: 1
    )

    @Test func saysWhatSnowflakeIsDoing() {
        let stopped = ProxyState.Stopped.shared
        #expect(status(isEnabled: false, stopped) == .disabled)
        #expect(status(stopped) == .waiting)
        #expect(status(canRunInBackground: false, stopped) == .needsOpenApp)
        #expect(status(ProxyState.Starting.shared) == .starting)
        #expect(status(ProxyState.Running(clientsConnected: 0)) == .looking)
        #expect(status(ProxyState.Running(clientsConnected: 3)) == .helping(3))
    }

    @Test func waitsForTheSettings() {
        #expect(WidgetState(ui.home.HomeViewModel.State(
            snowflakeState: ProxyState.Stopped.shared,
            config: nil,
            stats: stats,
            isIgnoringBatteryOptimizations: true
        )) == nil)
    }

    @Test func aNewDayStartsFromZero() throws {
        let now = Date.now
        let stats = WidgetState.Stats(connections: 5, inboundBytes: 10, outboundBytes: 20)
        let state = WidgetState(status: .waiting, stats: stats, day: Calendar.current.startOfDay(for: now))
        #expect(state.stats(on: now) == stats)
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: now))
        #expect(state.stats(on: tomorrow) == WidgetState.Stats())
    }

    @Test func readsWhatTheAppSaved() throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(WidgetState.load(from: defaults) == .initial)

        let stats = WidgetState.Stats(connections: 5, inboundBytes: 10, outboundBytes: 20)
        let state = WidgetState(status: .helping(2), stats: stats, day: .now)
        state.save(to: defaults)
        #expect(WidgetState.load(from: defaults) == state)
    }

    private func status(
        isEnabled: Bool = true,
        canRunInBackground: Bool = true,
        _ proxy: any ProxyState
    ) -> WidgetState.Status? {
        let state = WidgetState(ui.home.HomeViewModel.State(
            snowflakeState: proxy,
            config: models.AppConfig(
                isEnabled: isEnabled,
                background: canRunInBackground,
                unmeteredOnly: true,
                chargingOnly: false
            ),
            stats: stats,
            isIgnoringBatteryOptimizations: true
        ))
        #expect(state?.stats == WidgetState.Stats())
        return state?.status
    }
}
