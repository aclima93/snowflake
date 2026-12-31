import SwiftUI
import WidgetKit

// Looks like the system's switch, which widgets can't show
struct WidgetSwitch: ToggleStyle {
    @Environment(\.widgetRenderingMode) private var renderingMode

    func makeBody(configuration: Configuration) -> some View {
        Capsule()
            .fill(track(isOn: configuration.isOn))
            .frame(width: 52, height: 28)
            .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule()
                    .fill(.white)
                    .frame(width: 30, height: 24)
                    .padding(2)
            }
            .accessibilityElement()
            .accessibilityLabel { _ in configuration.label }
    }

    private func track(isOn: Bool) -> Color {
        // Tinted widgets keep only the opacity of each color, and the knob has to stand out
        if renderingMode != .fullColor { return .white.opacity(isOn ? 0.5 : 0.2) }
        return isOn ? Theme.primary : .gray.opacity(0.5)
    }
}
