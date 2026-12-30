import BackgroundTasks
import SwiftUI

@main
struct SnowflakeApp: App {
    // Tests create what they need, without real data or network
    private static let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    init() {
        guard !Self.isTesting else { return }

        // iOS requires this before the app finishes launching
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: AppleBackgroundScheduler.identifier,
            using: .main
        ) { task in
            MainActor.assumeIsolated {
                AppModel.shared.run(task)
                Task { await AppModel.shared.refreshStunServers() }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            if !Self.isTesting {
                RootView()
            }
        }
    }
}

private struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var model = AppModel.shared
    @State private var isAboutOpen = false
    @State private var stats: StatsModel?
    @State private var settings: SettingsModel?

    var body: some View {
        HomeScreen(
            state: model.home.value,
            onEnabledChange: model.setEnabled,
            openAbout: { isAboutOpen = true },
            openStats: { stats = model.makeStats() },
            openSettings: { settings = model.makeSettings() }
        )
        .sheet(isPresented: $isAboutOpen) {
            AboutScreen(close: { isAboutOpen = false })
        }
        .sheet(item: $stats) { stats in
            StatsScreen(table: stats.table, close: { self.stats = nil })
        }
        .sheet(item: $settings) { SettingsSheet(model: $0) }
        .onChange(of: scenePhase, initial: true) {
            model.setOpen(scenePhase != .background)
        }
        // Locking the screen stops the proxy, until iOS runs it in the background
        .onChange(of: model.isProxyActive, initial: true) {
            UIApplication.shared.isIdleTimerDisabled = model.isProxyActive
        }
        .task { await model.refreshStunServers() }
    }
}
