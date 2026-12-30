import AppKit
import SnapshotTesting
import SwiftUI
import Testing
@testable import Snowflake

// Compares each screen with its images in __Snapshots__, in a window behind all others
@MainActor
@Suite(.serialized)
struct MacSnapshots {
    @Test(arguments: [ColorScheme.light, .dark])
    func homeStopped(colorScheme: ColorScheme) {
        assertScreen(Screens.home(isEnabled: false, state: .Stopped.shared, connections: 12), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func homeRunning(colorScheme: ColorScheme) {
        let screen = Screens.home(isEnabled: true, state: .Running(clientsConnected: 2), connections: 3)
        assertScreen(screen, colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func settings(colorScheme: ColorScheme) {
        assertSheet(Screens.settings, colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func about(colorScheme: ColorScheme) {
        assertSheet(AboutScreen(close: {}), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func statistics(colorScheme: ColorScheme) {
        assertSheet(StatsScreen(table: Screens.table, close: {}), colorScheme: colorScheme)
    }

    private func assertScreen(_ screen: some View, colorScheme: ColorScheme, testName: String = #function) {
        use(colorScheme)
        let window = NSWindow.main(showing: fixedLocale(screen))
        // What is behind the title bar can't be drawn into an image
        window.styleMask.remove(.fullSizeContentView)
        assertWindow(window, named: "\(colorScheme)", testName: testName)
    }

    private func assertSheet(_ screen: some View, colorScheme: ColorScheme, testName: String = #function) {
        use(colorScheme)
        let window = NSWindow(contentViewController: NSHostingController(rootView: fixedLocale(screen.sheetSize())))
        window.isReleasedWhenClosed = false
        assertWindow(window, named: "\(colorScheme)", testName: testName)
    }

    // Before the window exists, because a later change is animated
    private func use(_ colorScheme: ColorScheme) {
        NSApp.appearance = NSAppearance(named: colorScheme == .dark ? .darkAqua : .aqua)
    }

    private func fixedLocale(_ screen: some View) -> some View {
        screen.environment(\.locale, Locale(identifier: "en_US"))
    }

    private func assertWindow(_ window: NSWindow, named name: String, testName: String) {
        // Scroll bars take up space or not, depending on the mouse
        UserDefaults.standard.setVolatileDomain(
            ["AppleShowScrollBars": "WhenScrolling"],
            forName: UserDefaults.argumentDomain
        )
        window.orderBack(nil)
        // SwiftUI needs a moment to draw everything
        RunLoop.main.run(until: Date().addingTimeInterval(1))

        // Small color differences between Macs are ignored
        assertSnapshot(
            of: window.image,
            as: .image(perceptualPrecision: 0.98),
            named: name,
            testName: String(testName.prefix { $0 != "(" })
        )
        window.close()
    }
}

private extension NSWindow {
    // Leaves out filters, such as the gray drawing while Snowflake is off.
    // Always at twice the size, like a Retina screen, so every Mac draws the same image
    var image: NSImage {
        guard let view = contentView, let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(view.bounds.width) * 2,
            pixelsHigh: Int(view.bounds.height) * 2,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return NSImage() }
        bitmap.size = view.bounds.size
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let image = NSImage(size: view.bounds.size)
        image.addRepresentation(bitmap)
        return image
    }
}
