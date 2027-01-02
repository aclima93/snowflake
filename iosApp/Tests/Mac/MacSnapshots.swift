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
    func homeWaiting(colorScheme: ColorScheme) {
        assertScreen(Screens.homeWaiting, colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func settings(colorScheme: ColorScheme) {
        assertSheet(Screens.settings(), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func settingsWithoutBattery(colorScheme: ColorScheme) {
        assertSheet(Screens.settings(hasBattery: false), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func about(colorScheme: ColorScheme) {
        assertSheet(AboutScreen(version: "1.0", close: {}), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func statistics(colorScheme: ColorScheme) {
        assertSheet(StatsScreen(table: Screens.table, close: {}), colorScheme: colorScheme)
    }

    private func assertScreen(_ screen: some View, colorScheme: ColorScheme, testName: String = #function) {
        use(colorScheme)
        let window = NSWindow.main(showing: fixedLocale(screen))
        // What is behind a title bar can't be drawn into an image, and macOS makes windows that have one fit the screen
        window.styleMask = .borderless
        window.setContentSize(CGSize(width: 400, height: 800))
        assertWindow(window, named: "\(colorScheme)", testName: testName)
    }

    // The README shows them too
    @Test func menuBarIcons() throws {
        let icons = [("on", NSImage(resource: .menuBarOn)), ("off", NSImage(resource: .menuBarOff)),
                     ("waiting", .menuBarWaiting)]
        for (name, icon) in icons {
            assertSnapshot(of: try enlarged(icon), as: .almostSameImage, named: name)
        }
    }

    // Always the same number of pixels, on any screen
    private func enlarged(_ icon: NSImage) throws -> NSImage {
        let size = CGSize(width: 128, height: 128)
        let bitmap = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: 128, pixelsHigh: 128, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let bounds = CGRect(origin: .zero, size: size)
        NSColor.white.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: 24, yRadius: 24).fill()
        icon.draw(in: bounds.insetBy(dx: 20, dy: 20))
        NSGraphicsContext.restoreGraphicsState()
        let image = NSImage(size: size)
        image.addRepresentation(bitmap)
        return image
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
        window.orderBack(nil)
        // SwiftUI needs a moment to draw everything
        RunLoop.main.run(until: Date().addingTimeInterval(1))

        // Each version draws some details of the controls in its own way
        let version = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        assertSnapshot(
            of: window.image,
            as: .almostSameImage,
            named: "macOS\(version)-\(name)",
            testName: String(testName.prefix { $0 != "(" })
        )
        window.close()
    }
}

private extension Snapshotting where Value == NSImage, Format == NSImage {
    // Macs draw some colors a little differently. The library's own tolerance is too strict with colors close to black
    static var almostSameImage: Snapshotting {
        let exact = Diffing<NSImage>.image
        return Snapshotting(pathExtension: "png", diffing: Diffing(toData: exact.toData, fromData: exact.fromData) {
            let saved = exact.fromData(exact.toData($1))
            return $0.isAlmostSame(as: saved) ? nil : exact.diff($0, saved)
        })
    }
}

private extension NSImage {
    // No red, green, blue or alpha value differs by more than 4 of 255
    func isAlmostSame(as other: NSImage) -> Bool {
        guard let mine = colorValues, let others = other.colorValues, mine.count == others.count else { return false }
        return zip(mine, others).allSatisfy { abs(Int($0) - Int($1)) <= 4 }
    }

    private var colorValues: [UInt8]? {
        guard let image = cgImage(forProposedRect: nil, context: nil, hints: nil),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        var values = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let isDrawn = values.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: image.width * 4,
                space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        return isDrawn ? values : nil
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
