import SwiftUI

@main
struct SnowflakeApp: App {
    // Tests create what they need, without real data or network
    private static let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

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

    var body: some View {
        HomeScreen(state: model.home.value, onEnabledChange: model.setEnabled)
            .onChange(of: scenePhase, initial: true) {
                model.setOpen(scenePhase != .background)
            }
            // Locking the screen stops the proxy
            .onChange(of: model.isProxyActive, initial: true) {
                UIApplication.shared.isIdleTimerDisabled = model.isProxyActive
            }
            .task { await model.refreshStunServers() }
    }
}
