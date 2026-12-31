import AppKit
import Shared
import SwiftUI
import Testing
@testable import Snowflake

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func theMenuBarIconShowsIfSnowflakeIsOnOrWaiting() async throws {
        let model = makeModel()
        let view = NSHostingView(rootView: MenuBarIcon(model: model))
        view.frame.size = view.fittingSize
        let off = view.image
        #expect(view.frame.size == CGSize(width: 18, height: 18))

        // The network of the computer that runs the test decides if it also lacks internet
        model.setEnabled(true)
        try await wait { view.image != off }
        let whole = view.image

        model.setCharging(false)
        model.makeSettings().onEvent(ui.settings.SettingsViewModel.Event.ChargingOnlyChange(value: true))
        try await wait { model.home.value.waitingReason != nil && view.image != whole && view.image != off }

        model.setEnabled(false)
        try await wait { view.image == off }
    }
}

private extension NSView {
    var image: Data? {
        guard let bitmap = bitmapImageRepForCachingDisplay(in: bounds) else { return nil }
        cacheDisplay(in: bounds, to: bitmap)
        return bitmap.tiffRepresentation
    }
}
