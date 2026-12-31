import SwiftUI

@main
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
    }
}

// The snowflake, with a slash across it while Snowflake is off
struct MenuBarIcon: View {
    let model: AppModel?

    private var isEnabled: Bool { model?.isEnabled == true }

    var body: some View {
        Image(isEnabled ? .menuBarOn : .menuBarOff)
            .accessibilityLabel(Text(.appName))
            .accessibilityValue(Text(isEnabled ? .enabled : .disabled))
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
