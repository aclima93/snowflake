import Shared
import SwiftUI

struct HomeScreen: View {
    let state: ui.home.HomeViewModel.State
    let onEnabledChange: (Bool) -> Void

    private var isEnabled: Bool { state.config?.isEnabled == true }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                content
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .animation(Theme.enabledAnimation) {
            $0.background(isEnabled ? Theme.enabledBackground : Theme.background)
        }
        .animation(.default, value: isEnabled)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(.logo)
                .foregroundStyle(Theme.primary)
                .accessibilityLabel(Text(verbatim: "Snowflake"))
                .padding(.vertical, 16)

            Spacer()

            Text(isEnabled
                ? "Snowflake is Active. You’re helping bypass censorship."
                : "Enable Snowflake. Help others bypass censorship.")
                .font(.app(24, relativeTo: .title2, weight: .semibold))
                .foregroundStyle(Theme.primary)

            enabledToggle

            Spacer()

            Image(.homeIllustration)
                .resizable()
                .scaledToFit()
                .frame(height: 96)
                .animation(Theme.enabledAnimation) { $0.saturation(isEnabled ? 1 : 0) }
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            Spacer()

            HomeStats(state: state)

            if isEnabled {
                notice
            }
        }
        .padding(16)
    }

    private var enabledToggle: some View {
        Toggle(isOn: Binding(get: { isEnabled }, set: onEnabledChange)) {
            Text(isEnabled ? "Enabled" : "Disabled")
                .font(.app(16, relativeTo: .headline, weight: .semibold))
                .foregroundStyle(isEnabled ? Theme.onEnabledCard : Theme.text)
        }
        .tint(Theme.primary)
        .padding(.horizontal, 32)
        .padding(.vertical, 40)
        .animation(Theme.enabledAnimation) {
            $0.background(isEnabled ? Theme.enabledCard : Theme.disabledCard, in: .rect(cornerRadius: 20))
        }
        .sensoryFeedback(.selection, trigger: isEnabled)
    }

    private var notice: some View {
        Label {
            Text("""
            Snowflake only helps while this app is open and connected to Wi-Fi. \
            It stops when you leave the app or lock the screen.
            """)
        } icon: {
            Image(systemName: "info.circle")
        }
        .font(.app(14, relativeTo: .subheadline))
        .foregroundStyle(Theme.onNotice)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.notice, in: .rect(cornerRadius: 20))
    }
}
