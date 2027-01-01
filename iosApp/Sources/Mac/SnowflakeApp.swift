import SwiftUI

@main
enum Main {
    @MainActor
    static func main() {
        // Before anything opens the data
        let lock = SnowflakeApp.isTesting ? nil : DataLock.acquire()
        guard SnowflakeApp.isTesting || lock != nil else { return }
        withExtendedLifetime(lock) { SnowflakeApp.main() }
    }
}

struct SnowflakeApp: App {
    // Tests create what they need, without real data or network
    static let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra(isInserted: .constant(!Self.isTesting)) {
            // Just creating it opens the real data
            if !Self.isTesting {
                MenuBarMenu(openWindow: delegate.showWindow)
            }
        } label: {
            MenuBarIcon(model: Self.isTesting ? nil : .shared)
        }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(.menuAbout, action: delegate.openAbout)
            }
            CommandGroup(replacing: .appSettings) {
                Button(.menuSettings, action: delegate.openSettings)
                    .keyboardShortcut(",")
            }
            CommandGroup(replacing: .toolbar) {
                Button(.stats, action: delegate.openStats)
            }
            // Instead of "Snowflake Help", because the app has no help book
            CommandGroup(replacing: .help) {
                Button(.aboutTitle1, action: delegate.openAbout)
            }
            CommandMenu(Text(.menuProxy)) {
                if !Self.isTesting {
                    ProxyButton()
                }
            }
        }
    }
}

// For the menu that turns Snowflake on and off
extension AppModel {
    var switchTitle: LocalizedStringResource { isEnabled ? .menuTurnOff : .menuTurnOn }

    func toggle() {
        setEnabled(!isEnabled)
    }
}

private struct ProxyButton: View {
    @State private var model = AppModel.shared

    var body: some View {
        Button(model.switchTitle, action: model.toggle)
    }
}

private struct MenuBarMenu: View {
    @AppStorage(DockIcon.key) private var showsInDock = true
    @State private var model = AppModel.shared
    let openWindow: () -> Void

    var body: some View {
        Toggle(.appName, isOn: Binding(get: { model.isEnabled }, set: model.setEnabled))
        Divider()
        Button(.menuOpen, action: openWindow)
        Toggle(.menuShowInDock, isOn: $showsInDock)
        Divider()
        Button(.menuQuit) { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
