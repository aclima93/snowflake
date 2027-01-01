import SwiftUI

// Opens and closes the window by hand, because the app keeps running without it
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    // Tests replace it
    lazy var model = AppModel.shared
    private(set) var window: NSWindow?
    private var lifecycle: ProxyLifecycle?
    private var dockSetting: NSKeyValueObservation?

    func applicationDidFinishLaunching(_: Notification) {
        guard !SnowflakeApp.isTesting else { return }

        let lifecycle = ProxyLifecycle(model: model, refreshStunServers: model.refreshStunServers)
        lifecycle.start()
        self.lifecycle = lifecycle
        dockSetting = UserDefaults.standard.observe(\.showsInDock) { [weak self] _, _ in
            Task { @MainActor in self?.updateDockIcon() }
        }
        if !isLoginItemLaunch {
            showWindow()
        }
    }

    // Someone opened the app again, or clicked on its Dock icon
    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        showWindow()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { false }

    func applicationShouldTerminate(_ app: NSApplication) -> NSApplication.TerminateReply {
        guard let lifecycle, model.isProxyActive else { return .terminateNow }
        Task {
            await lifecycle.stopProxy()
            app.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func showWindow() {
        let window = window ?? makeWindow()
        self.window = window
        updateDockIcon()
        window.makeKeyAndOrderFront(nil)
        Task { await lifecycle?.refreshStunServers() }
    }

    func openAbout() {
        showWindow()
        model.open(.about)
    }

    func openStats() {
        showWindow()
        model.open(.stats(model.makeStats()))
    }

    func openSettings() {
        showWindow()
        model.open(.settings(model.makeSettings()))
    }

    // macOS adds its own items below
    func applicationDockMenu(_: NSApplication) -> NSMenu? {
        let item = NSMenuItem(
            title: String(localized: model.switchTitle), action: #selector(toggleProxy), keyEquivalent: ""
        )
        item.target = self
        let menu = NSMenu()
        menu.addItem(item)
        return menu
    }

    @objc private func toggleProxy() {
        model.toggle()
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow.main(showing: RootView(model: model))
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("main")
        return window
    }

    func updateDockIcon() {
        NSApp.setActivationPolicy(window != nil && UserDefaults.standard.showsInDock ? .regular : .accessory)
        // Hiding the Dock icon also sends the window to the back. Without ignoringOtherApps, macOS can refuse, and the
        // menu bar still belongs to the other app. The window only opens when someone asks for it
        if window != nil { NSApp.activate(ignoringOtherApps: true) }
    }

    private var isLoginItemLaunch: Bool {
        let event = NSAppleEventManager.shared().currentAppleEvent
        return event?.eventID == kAEOpenApplication
            && event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_: Notification) {
        window = nil
        model.closeSheet()
        updateDockIcon()
    }
}

extension NSWindow {
    // As narrow as a phone, with the screen's color behind the title bar
    static func main(showing screen: some View) -> NSWindow {
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 400, height: 800),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        // Screens in a window made by hand don't know that they are open
        window.contentView = NSHostingView(rootView: screen.environment(\.scenePhase, .active))
        window.contentMinSize = CGSize(width: 400, height: 560)
        window.contentMaxSize = CGSize(width: 400, height: CGFloat.greatestFiniteMagnitude)
        window.title = String(localized: .appName)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        return window
    }
}

// For the menus that turn Snowflake on and off
extension AppModel {
    var switchTitle: LocalizedStringResource { isEnabled ? .menuTurnOff : .menuTurnOn }

    func toggle() {
        setEnabled(!isEnabled)
    }
}

enum DockIcon {
    static let key = "showsInDock"
}

private extension UserDefaults {
    // Has to have the same name as the key, to be observed
    @objc dynamic var showsInDock: Bool { object(forKey: DockIcon.key) as? Bool ?? true }
}
