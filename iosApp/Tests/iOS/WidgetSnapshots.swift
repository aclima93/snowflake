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

    @Test(arguments: [ColorScheme.light, .dark])
    func switchWidget(colorScheme: ColorScheme) {
        assertScreen(SwitchWidgetGallery(), colorScheme: colorScheme)
    }
}

private struct WidgetGallery: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                WidgetSample(.systemSmall, .disabled)
                WidgetSample(.systemSmall, .running(.helping(2)))
            }
            HStack(spacing: 12) {
                WidgetSample(.systemSmall, .waiting)
                WidgetSample(.systemSmall, .needsOpenApp)
            }
            WidgetSample(.systemMedium, .running(.looking))
            HStack(spacing: 12) {
                WidgetSample(.accessoryRectangular, .running(.helping(2)))
                WidgetSample(.accessoryCircular, .running(.helping(2)))
                WidgetSample(.accessoryCircular, .disabled)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray)
    }
}

private struct SwitchWidgetGallery: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                WidgetSample(.systemSmall, .disabled, hasSwitch: true)
                WidgetSample(.systemSmall, .running(.helping(2)), hasSwitch: true)
            }
            HStack(spacing: 12) {
                WidgetSample(.systemSmall, .running(.looking), hasSwitch: true)
                WidgetSample(.systemSmall, .needsOpenApp, hasSwitch: true)
            }
            WidgetSample(.systemMedium, .disabled, hasSwitch: true)
            WidgetSample(.systemMedium, .running(.looking), hasSwitch: true)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray)
    }
}

private struct WidgetSample: View {
    private static let now = Date.now
    private static let stats = WidgetState.Stats(connections: 12, inboundBytes: 1_234_000, outboundBytes: 653_682_000)

    private let family: WidgetFamily
    private let state: WidgetState
    private let hasSwitch: Bool

    init(_ family: WidgetFamily, _ status: WidgetState.Status, hasSwitch: Bool = false) {
        self.family = family
        state = WidgetState(status: status, stats: Self.stats, day: WidgetState.day(of: Self.now))
        self.hasSwitch = hasSwitch
    }

    var body: some View {
        StatusWidgetView(family: family, state: state, date: Self.now, hasSwitch: hasSwitch)
            .padding(isOnLockScreen ? 0 : 16)
            .frame(width: size.width, height: size.height)
            .background(isOnLockScreen ? .clear : state.background, in: .rect(cornerRadius: 22))
    }

    private var isOnLockScreen: Bool { size.height < 100 }

    private var size: CGSize {
        switch family {
        case .systemSmall: CGSize(width: 158, height: 158)
        case .systemMedium: CGSize(width: 338, height: 158)
        case .accessoryRectangular: CGSize(width: 160, height: 72)
        default: CGSize(width: 72, height: 72)
        }
    }
}
