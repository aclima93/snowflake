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
        let defaults = UserDefaults.standard
        let before = defaults.object(forKey: DockIcon.key)
        defer { defaults.set(before, forKey: DockIcon.key) }
        let delegate = AppDelegate()
        delegate.model = makeModel()

        defaults.set(false, forKey: DockIcon.key)
        delegate.showWindow()
        #expect(NSApp.activationPolicy() == .accessory)

        defaults.set(true, forKey: DockIcon.key)
        delegate.updateDockIcon()
        #expect(NSApp.activationPolicy() == .regular)
        delegate.window?.close()
    }
}
