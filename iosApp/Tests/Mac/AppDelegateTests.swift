import AppKit
import Testing
@testable import Snowflake

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func closingTheWindowOnlyHidesTheDockIcon() async throws {
        let delegate = AppDelegate()
        delegate.model = makeModel()
        delegate.model.setOpen(true)
        delegate.model.setEnabled(true)
        try await wait { proxy.isRunning }

        let arguments = setShowsInDock(true)
        defer { UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain) }

        delegate.showWindow()
        #expect(NSApp.activationPolicy() == .regular)

        delegate.window?.close()
        #expect(delegate.window == nil)
        #expect(NSApp.activationPolicy() == .accessory)
        #expect(!delegate.applicationShouldTerminateAfterLastWindowClosed(NSApp))
        #expect(proxy.isRunning)

        // Opening the app again shows its window
        #expect(!delegate.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false))
        #expect(delegate.window?.isVisible == true)
        delegate.window?.close()
    }

    @Test func theDockIconCanStayHidden() {
        let delegate = AppDelegate()
        delegate.model = makeModel()

        let arguments = setShowsInDock(false)
        defer { UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain) }
        delegate.showWindow()
        #expect(NSApp.activationPolicy() == .accessory)

        setShowsInDock(true)
        delegate.updateDockIcon()
        #expect(NSApp.activationPolicy() == .regular)
        delegate.window?.close()
    }

    @Test func menusOpenScreensInTheWindow() {
        let delegate = AppDelegate()
        delegate.model = makeModel()
        let arguments = setShowsInDock(true)
        defer { UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain) }

        let actions = [
            ("about", delegate.openAbout), ("stats", delegate.openStats), ("settings", delegate.openSettings)
        ]
        for (screen, open) in actions {
            open()
            #expect(delegate.window?.isVisible == true)
            #expect(delegate.model.sheet?.id == screen)
        }

        // The window opens again with the home screen
        delegate.window?.close()
        #expect(delegate.model.sheet == nil)
    }

    @Test(.timeLimit(.minutes(1)))
    func clickingOutsideAScreenClosesIt() async throws {
        let delegate = AppDelegate()
        delegate.model = makeModel()
        let arguments = setShowsInDock(true)
        defer { UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain) }
        delegate.openAbout()
        defer { delegate.window?.close() }
        let window = try #require(delegate.window)
        try await wait { window.attachedSheet != nil }

        try click(window.attachedSheet, at: CGPoint(x: 200, y: 300))
        try click(window, at: CGPoint(x: 200, y: window.frame.height - 5))
        #expect(delegate.model.sheet?.id == "about")

        try click(window, at: CGPoint(x: 200, y: 20))
        #expect(delegate.model.sheet == nil)
        try await wait { window.attachedSheet == nil }
    }

    private func click(_ window: NSWindow?, at point: CGPoint) throws {
        let window = try #require(window)
        // The release first, because macOS waits for it after a press on a title bar
        for type in [NSEvent.EventType.leftMouseUp, .leftMouseDown] {
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            ))
            if type == .leftMouseUp { NSApp.postEvent(event, atStart: false) } else { NSApp.sendEvent(event) }
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func theProxyMenuSaysWhatItWillDo() async throws {
        let model = makeModel()
        try await wait { model.home.value.config != nil }
        #expect(String(localized: model.switchTitle) == "Turn On Snowflake")

        model.toggle()
        try await wait { model.isEnabled }
        #expect(String(localized: model.switchTitle) == "Turn Off Snowflake")

        model.toggle()
        try await wait { !model.isEnabled }
    }

    // Only in memory, because the app may be open on this Mac and would follow a saved change. Returns what was there
    @discardableResult
    private func setShowsInDock(_ shows: Bool) -> [String: Any] {
        let defaults = UserDefaults.standard
        let arguments = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        defaults.setVolatileDomain(
            arguments.merging([DockIcon.key: shows]) { $1 },
            forName: UserDefaults.argumentDomain
        )
        return arguments
    }
}
