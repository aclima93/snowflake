import SwiftUI

// For very large text, which doesn't fit next to the switch
struct SwitchBelowText: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // The switch already has a name in VoiceOver
            configuration.label.accessibilityHidden(true)
            Toggle(configuration).toggleStyle(.switch).labelsHidden()
        }
    }
}
