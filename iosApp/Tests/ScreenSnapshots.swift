import SnapshotTesting
import SwiftUI
import Testing
@testable import Snowflake

// Compares each screen with its images in __Snapshots__, on the simulator the tests run on
@MainActor
@Suite(.serialized)
struct ScreenSnapshots {
    @Test(arguments: [ColorScheme.light, .dark])
    func content(colorScheme: ColorScheme) {
        assertScreen(ContentView(), colorScheme: colorScheme)
    }

    private func assertScreen(
        _ screen: some View,
        colorScheme: ColorScheme,
        testName: String = #function
    ) {
        let device = UIDevice.current
        let version = device.systemVersion.prefix { $0 != "." }
        let model = device.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        let style: UIUserInterfaceStyle = colorScheme == .dark ? .dark : .light

        assertSnapshot(
            of: UIHostingController(rootView: screen),
            // The key window is needed to draw system materials. Small color differences between Macs are ignored
            as: .image(
                drawHierarchyInKeyWindow: true,
                perceptualPrecision: 0.98,
                size: UIScreen.main.bounds.size,
                traits: UITraitCollection(userInterfaceStyle: style)
            ),
            named: "iOS\(version)-\(model)-\(colorScheme)",
            testName: String(testName.prefix { $0 != "(" })
        )
    }
}
