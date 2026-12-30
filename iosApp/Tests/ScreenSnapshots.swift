import Shared
import SnapshotTesting
import SwiftUI
import Testing
@testable import Snowflake

// Compares each screen with its images in __Snapshots__, on the simulator the tests run on
@MainActor
@Suite(.serialized)
struct ScreenSnapshots {
    @Test(arguments: [ColorScheme.light, .dark])
    func homeStopped(colorScheme: ColorScheme) {
        let stopped = background.SnowflakeManager.State.Stopped.shared
        assertScreen(home(isEnabled: false, state: stopped, connections: 12), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func homeRunning(colorScheme: ColorScheme) {
        let running = background.SnowflakeManager.State.Running(clientsConnected: 2)
        assertScreen(home(isEnabled: true, state: running, connections: 3), colorScheme: colorScheme)
    }

    @Test func homeLargestText() {
        let running = background.SnowflakeManager.State.Running(clientsConnected: 2)
        assertLargestText(home(isEnabled: true, state: running, connections: 3))
    }

    // Also shows the warnings, which the Android snapshot doesn't
    @Test(arguments: [ColorScheme.light, .dark])
    func settings(colorScheme: ColorScheme) {
        assertScreen(settings, colorScheme: colorScheme)
    }

    @Test func settingsLargestText() {
        assertLargestText(settings)
    }

    private var settings: some View {
        let config = models.AppConfig(isEnabled: true, background: true, unmeteredOnly: true, chargingOnly: false)
        return SettingsScreen(
            state: .init(config: config, capacity: models.Capacity.Specific(value: 2), capacityWasChanged: true),
            isBackgroundRefreshOff: true,
            onEvent: { _ in },
            openSystemSettings: {},
            close: {}
        )
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func about(colorScheme: ColorScheme) {
        assertScreen(AboutScreen(close: {}), colorScheme: colorScheme)
    }

    // More rows than the Android snapshot, which has no months or years
    @Test(arguments: [ColorScheme.light, .dark])
    func statistics(colorScheme: ColorScheme) {
        assertScreen(StatsScreen(table: table, close: {}), colorScheme: colorScheme)
    }

    @Test func statisticsLargestText() {
        assertLargestText(StatsScreen(table: table, close: {}))
    }

    private var table: ui.stats.StatsTable {
        ui.stats.StatsTable(
            days: [day(15, connections: 12), day(14, connections: 5), day(13, connections: 0, inbound: 0, outbound: 0)],
            months: [day(1, connections: 17), day(1, month: 12, year: 2025, connections: 1083)],
            years: [day(1, connections: 17), day(1, year: 2025, connections: 12480, outbound: 1_234_567_890_000)],
            total: day(1, connections: 12497, outbound: 1_235_000_000_000)
        )
    }

    private func day(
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

    // The same values as in the Android snapshots
    private func home(isEnabled: Bool, state: any background.SnowflakeManager.State, connections: Int64) -> some View {
        let config = models.AppConfig(isEnabled: isEnabled, background: true, unmeteredOnly: true, chargingOnly: false)
        let stats = day(15, connections: connections)
        return HomeScreen(
            state: .init(snowflakeState: state, config: config, stats: stats, isIgnoringBatteryOptimizations: true),
            onEnabledChange: { _ in },
            openAbout: {},
            openStats: {},
            openSettings: {}
        )
    }

    // Taller than the device, to show more of the screen
    private func assertLargestText(_ screen: some View, testName: String = #function) {
        assertScreen(
            screen.environment(\.dynamicTypeSize, .accessibility5),
            colorScheme: .light,
            heights: 2,
            testName: testName
        )
    }

    private func assertScreen(
        _ screen: some View,
        colorScheme: ColorScheme,
        heights: CGFloat = 1,
        testName: String = #function
    ) {
        let device = UIDevice.current
        let version = device.systemVersion.prefix { $0 != "." }
        let model = device.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        let screenSize = UIScreen.main.bounds.size
        let style: UIUserInterfaceStyle = colorScheme == .dark ? .dark : .light

        assertSnapshot(
            of: UIHostingController(rootView: screen.environment(\.locale, Locale(identifier: "en_US"))),
            // The locale is fixed, so numbers look the same on every Mac
            // The key window is needed to draw system materials. Small color differences between Macs are ignored
            as: .image(
                drawHierarchyInKeyWindow: true,
                perceptualPrecision: 0.98,
                size: CGSize(width: screenSize.width, height: screenSize.height * heights),
                traits: UITraitCollection(userInterfaceStyle: style)
            ).comparingSavedImages,
            named: "iOS\(version)-\(model)-\(colorScheme)",
            testName: String(testName.prefix { $0 != "(" })
        )
    }
}

private extension Snapshotting where Format == UIImage {
    // An image in memory can hold colors that a PNG can't, so without this small differences look like big ones
    var comparingSavedImages: Snapshotting {
        Snapshotting(pathExtension: pathExtension, diffing: diffing, asyncSnapshot: { value in
            snapshot(value).map { image in
                image.pngData().flatMap { UIImage(data: $0, scale: image.scale) } ?? image
            }
        })
    }
}
