import SwiftUI
import Testing
import WidgetKit
@testable import Snowflake

// iOS draws the real ones, so these show their content in about the same sizes
extension ScreenSnapshots {
    @Test(arguments: [ColorScheme.light, .dark])
    func widgets(colorScheme: ColorScheme) {
        assertScreen(WidgetGallery(), colorScheme: colorScheme)
    }
}

private struct WidgetGallery: View {
    private static let now = Date.now
    private static let stats = WidgetState.Stats(connections: 12, inboundBytes: 1_234_000, outboundBytes: 653_682_000)

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                widget(.systemSmall, .disabled)
                widget(.systemSmall, .helping(2))
            }
            HStack(spacing: 12) {
                widget(.systemSmall, .waiting)
                widget(.systemSmall, .needsOpenApp)
            }
            widget(.systemMedium, .looking)
            HStack(spacing: 12) {
                widget(.accessoryRectangular, .helping(2))
                widget(.accessoryCircular, .helping(2))
                widget(.accessoryCircular, .disabled)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray)
    }

    private func widget(_ family: WidgetFamily, _ status: WidgetState.Status) -> some View {
        let state = WidgetState(status: status, stats: Self.stats, day: Self.now)
        let size = switch family {
        case .systemSmall: CGSize(width: 158, height: 158)
        case .systemMedium: CGSize(width: 338, height: 158)
        case .accessoryRectangular: CGSize(width: 160, height: 72)
        default: CGSize(width: 72, height: 72)
        }
        let isOnLockScreen = size.height < 100
        return StatusWidgetView(family: family, state: state, date: Self.now)
            .padding(isOnLockScreen ? 0 : 16)
            .frame(width: size.width, height: size.height)
            .background(isOnLockScreen ? .clear : state.background, in: .rect(cornerRadius: 22))
    }
}
