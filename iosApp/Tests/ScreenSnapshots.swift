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

    // Also shows the warnings, which the Android snapshot doesn't
    @Test(arguments: [ColorScheme.light, .dark])
    func settings(colorScheme: ColorScheme) {
        let config = models.AppConfig(isEnabled: true, background: true, unmeteredOnly: true, chargingOnly: false)
        let screen = SettingsScreen(
            state: .init(config: config, capacity: models.Capacity.Specific(value: 2), capacityWasChanged: true),
            isBackgroundRefreshOff: true,
            onEvent: { _ in },
            openSystemSettings: {},
            close: {}
        )
        assertScreen(screen, colorScheme: colorScheme)
    }

    // The same values as in the Android snapshots
    private func home(isEnabled: Bool, state: any background.SnowflakeManager.State, connections: Int64) -> some View {
        let config = models.AppConfig(isEnabled: isEnabled, background: true, unmeteredOnly: true, chargingOnly: false)
        let stats = models.DayStats(
            date: ExportedKotlinPackages.kotlinx.datetime.LocalDate(year: 2026, month: 1, day: 15),
            connections: connections,
            failedConnections: 0,
            inboundBytes: 1_234_000,
            outboundBytes: 653_682_000
        )
        return HomeScreen(
            state: .init(snowflakeState: state, config: config, stats: stats, isIgnoringBatteryOptimizations: true),
            onEnabledChange: { _ in },
            openSettings: {}
        )
    }

    private func assertScreen(
        _ screen: some View,
        colorScheme: ColorScheme,
        testName: String = #function
    ) {
        let device = UIDevice.current
        let version = device.systemVersion.prefix { $0 != "." }
        let model = device.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        let style: UIUserInterfaceStyle = colorScheme == .dark ? .dark : .light

        assertSnapshot(
            of: UIHostingController(rootView: screen.environment(\.locale, Locale(identifier: "en_US"))),
            // The locale is fixed, so numbers look the same on every Mac
            // The key window is needed to draw system materials. Small color differences between Macs are ignored
            as: .image(
                drawHierarchyInKeyWindow: true,
                perceptualPrecision: 0.98,
                size: UIScreen.main.bounds.size,
                traits: UITraitCollection(userInterfaceStyle: style)
            ),
            named: "iOS\(version)-\(model)-\(colorScheme)",
            testName: String(testName.prefix { $0 != "(" })
        )
    }
}
