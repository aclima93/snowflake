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
