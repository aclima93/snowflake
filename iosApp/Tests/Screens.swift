import Shared
import SwiftUI
@testable import Snowflake

// What the snapshots of both apps show
@MainActor
enum Screens {
    // The same values as in the Android snapshots
    static func home(
        isEnabled: Bool,
        state: any background.SnowflakeManager.State,
        waitingReason: models.WaitingReason? = nil,
        connections: Int64
    ) -> some View {
        let config = models.AppConfig(isEnabled: isEnabled, background: true, unmeteredOnly: true, chargingOnly: false)
        let stats = day(15, connections: connections)
        return HomeScreen(
            state: .init(
                snowflakeState: state,
                waitingReason: waitingReason,
                config: config,
                stats: stats,
                isIgnoringBatteryOptimizations: true
            ),
            onEnabledChange: { _ in },
            openAbout: {},
            openStats: {},
            openSettings: {}
        )
    }

    // The longest text
    static var homeWaiting: some View {
        home(isEnabled: true, state: .Stopped.shared, waitingReason: .ChargerAndUnmeteredNetwork, connections: 12)
    }

    static func settings(hasBattery: Bool = true) -> some View {
        let config = models.AppConfig(isEnabled: true, background: true, unmeteredOnly: true, chargingOnly: false)
        return SettingsScreen(
            state: .init(config: config, capacity: models.Capacity.Specific(value: 2), capacityWasChanged: true),
            isBackgroundBlocked: true,
            hasBattery: hasBattery,
            onEvent: { _ in },
            openSystemSettings: {},
            close: {}
        )
    }

    static var table: ui.stats.StatsTable {
        ui.stats.StatsTable(
            days: [day(15, connections: 12), day(14, connections: 5), day(13, connections: 0, inbound: 0, outbound: 0)],
            months: [day(1, connections: 17), day(1, month: 12, year: 2025, connections: 1083)],
            years: [day(1, connections: 17), day(1, year: 2025, connections: 12480, outbound: 1_234_567_890_000)],
            total: day(1, connections: 12497, outbound: 1_235_000_000_000)
        )
    }

    private static func day(
        _ day: Int32,
        month: Int32 = 1,
        year: Int32 = 2026,
        connections: Int64,
        inbound: Int64 = 1_234_000,
        outbound: Int64 = 653_682_000
    ) -> models.DayStats {
        models.DayStats(
            date: ExportedKotlinPackages.kotlinx.datetime.LocalDate(year: year, month: month, day: day),
            connections: connections,
            failedConnections: 0,
            inboundBytes: inbound,
            outboundBytes: outbound
        )
    }
}
