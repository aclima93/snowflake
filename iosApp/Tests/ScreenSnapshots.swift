import Shared
import SnapshotTesting
import SwiftUI
import Testing
@testable import Snowflake

// Compares each screen with its images in __Snapshots__, on the simulator the tests run on
@MainActor
@Suite(.serialized)
struct ScreenSnapshots {
    @Test(arguments: [ColorScheme.light, .dark])
    func homeStopped(colorScheme: ColorScheme) {
        let stopped = background.SnowflakeManager.State.Stopped.shared
        assertScreen(Screens.home(isEnabled: false, state: stopped, connections: 12), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func homeRunning(colorScheme: ColorScheme) {
        let running = background.SnowflakeManager.State.Running(clientsConnected: 2)
        assertScreen(Screens.home(isEnabled: true, state: running, connections: 3), colorScheme: colorScheme)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func homeWaiting(colorScheme: ColorScheme) {
        assertScreen(Screens.homeWaiting, colorScheme: colorScheme)
    }

    @Test func homeWaitingLargestText() {
        assertLargestText(Screens.homeWaiting)
    }

    @Test func homeLargestText() {
        let running = background.SnowflakeManager.State.Running(clientsConnected: 2)
        assertLargestText(Screens.home(isEnabled: true, state: running, connections: 3))
    }

    // Also shows the warnings, which the Android snapshot doesn't
    @Test(arguments: [ColorScheme.light, .dark])
    func settings(colorScheme: ColorScheme) {
        assertScreen(Screens.settings(), colorScheme: colorScheme)
    }

    @Test func settingsLargestText() {
        assertLargestText(Screens.settings())
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func about(colorScheme: ColorScheme) {
        assertScreen(AboutScreen(version: "1.0", close: {}), colorScheme: colorScheme)
    }

    // More rows than the Android snapshot, which has no months or years
    @Test(arguments: [ColorScheme.light, .dark])
    func statistics(colorScheme: ColorScheme) {
        assertScreen(StatsScreen(table: Screens.table, close: {}), colorScheme: colorScheme)
    }

    @Test func statisticsLargestText() {
        assertLargestText(StatsScreen(table: Screens.table, close: {}))
    }

    // Taller than the device, to show more of the screen
    private func assertLargestText(_ screen: some View, testName: String = #function) {
        assertScreen(
            screen.environment(\.dynamicTypeSize, .accessibility5),
            colorScheme: .light,
            heights: 2,
            testName: testName
        )
    }

    func assertScreen(
        _ screen: some View,
        colorScheme: ColorScheme,
        heights: CGFloat = 1,
        testName: String = #function
    ) {
        let device = UIDevice.current
        let version = device.systemVersion.prefix { $0 != "." }
        let model = device.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        let screenSize = UIScreen.main.bounds.size
        let style: UIUserInterfaceStyle = colorScheme == .dark ? .dark : .light

        assertSnapshot(
            of: WithoutSafeArea(
                UIHostingController(rootView: screen.environment(\.locale, Locale(identifier: "en_US")))
            ),
            // The locale is fixed, so numbers look the same on every Mac
            // The key window is needed to draw system materials. Small color differences between Macs are ignored
            as: .image(
                drawHierarchyInKeyWindow: true,
                perceptualPrecision: 0.98,
                size: CGSize(width: screenSize.width, height: screenSize.height * heights),
                traits: UITraitCollection(userInterfaceStyle: style)
            ).comparingSavedImages,
            named: "iOS\(version)-\(model)-\(colorScheme)",
            testName: String(testName.prefix { $0 != "(" })
        )
    }
}

// The images have no status bar. Without this, iOS 26 still leaves its space between the title and the content
private final class WithoutSafeArea: UIViewController {
    private let content: UIViewController

    init(_ content: UIViewController) {
        self.content = content
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        addChild(content)
        content.view.frame = view.bounds
        content.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(content.view)
        content.didMove(toParent: self)
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        let space = view.safeAreaInsets
        content.additionalSafeAreaInsets = UIEdgeInsets(
            top: -space.top, left: -space.left, bottom: -space.bottom, right: -space.right
        )
    }
}

private extension Snapshotting where Format == UIImage {
    // An image in memory can hold colors that a PNG can't, so without this small differences look like big ones
    var comparingSavedImages: Snapshotting {
        Snapshotting(pathExtension: pathExtension, diffing: diffing, asyncSnapshot: { value in
            snapshot(value).map { image in
                image.pngData().flatMap { UIImage(data: $0, scale: image.scale) } ?? image
            }
        })
    }
}
