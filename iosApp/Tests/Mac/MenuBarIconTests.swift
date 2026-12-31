import AppKit
import SwiftUI
import Testing
@testable import Snowflake

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func theMenuBarIconShowsIfSnowflakeIsOn() async throws {
        let model = makeModel()
        let view = NSHostingView(rootView: MenuBarIcon(model: model))
        view.frame.size = view.fittingSize
        let off = view.image
        #expect(view.frame.size == CGSize(width: 18, height: 18))

        model.setEnabled(true)
        try await wait { view.image != off }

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
