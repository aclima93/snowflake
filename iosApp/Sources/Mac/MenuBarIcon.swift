import Shared
import SwiftUI

// The snowflake, with a slash across it while Snowflake is off and half of it with an hourglass while it is waiting
struct MenuBarIcon: View {
    let model: AppModel?

    private var isEnabled: Bool { model?.isEnabled == true }
    private var waitingReason: models.WaitingReason? { model?.home.value.waitingReason }

    var body: some View {
        image
            .accessibilityLabel(Text(.appName))
            .accessibilityValue(value)
    }

    private var value: String {
        guard isEnabled else { return String(localized: .disabled) }
        return waitingReason?.spokenText ?? String(localized: .enabled)
    }

    private var image: Image {
        if !isEnabled {
            Image(.menuBarOff)
        } else if waitingReason != nil {
            Image(nsImage: .menuBarWaiting)
        } else {
            Image(.menuBarOn)
        }
    }
}

extension NSImage {
    // Drawn here because Apple's symbols can't be copied into the app's files
    static let menuBarWaiting: NSImage = {
        let image = NSImage(size: CGSize(width: 18, height: 18), flipped: false) { bounds in
            // The left half of the snowflake, with its whole middle line, and the hourglass in the middle of the rest
            let (left, right) = bounds.divided(atDistance: 9.7, from: .minXEdge)
            NSGraphicsContext.saveGraphicsState()
            left.clip()
            NSImage(resource: .menuBarOn).draw(in: bounds)
            NSGraphicsContext.restoreGraphicsState()

            let style = NSImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
                .applying(.preferringMonochrome())
            if let hourglass = NSImage(systemSymbolName: "hourglass", accessibilityDescription: nil)?
                .withSymbolConfiguration(style) {
                let size = hourglass.size
                hourglass.draw(at: CGPoint(x: right.midX - size.width / 2, y: right.midY - size.height / 2),
                               from: .zero, operation: .sourceOver, fraction: 1)
            }
            return true
        }
        image.isTemplate = true
        return image
    }()
}
