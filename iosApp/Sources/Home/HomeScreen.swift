import Shared
import SwiftUI

struct HomeScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    let state: ui.home.HomeViewModel.State
    let onEnabledChange: (Bool) -> Void
    let openAbout: () -> Void
    let openStats: () -> Void
    let openSettings: () -> Void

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
        .animation(.default, value: state.waitingReason)
        .onChange(of: state.snowflakeState.isRunning) {
            // While it is on, the reason follows
            if isEnabled, state.snowflakeState.isRunning == false { return }
            announce(state.snowflakeState.announcement)
        }
        .onChange(of: state.waitingReason) {
            announce(state.waitingReason?.announcement)
        }
    }

    private func announce(_ news: AttributedString?) {
        guard scenePhase == .active, let news else { return }
        AccessibilityNotification.Announcement(news).post()
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            Spacer()

            Button(action: openAbout) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.app(24, relativeTo: .title2, weight: .semibold))
                    if isEnabled {
                        Text(state.waitingReason?.text ?? .snowflakeEnabledExplanation)
                            .font(.app(16, relativeTo: .headline, weight: .semibold))
                    }
                }
                .foregroundStyle(Theme.primary)
                .multilineTextAlignment(.leading)
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text(.homeAboutHint))
            // Texts that change move with their block, instead of appearing where it will end
            .geometryGroup()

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
                HomeNotice(config: state.config)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(16)
    }

    private var title: LocalizedStringResource {
        guard isEnabled else { return .snowflakeDisabled }
        return state.waitingReason == nil ? .snowflakeEnabled : .snowflakeWaiting
    }

    private var header: some View {
        HStack {
            Image(.logo)
                .foregroundStyle(Theme.primary)
                .accessibilityLabel(Text(.appName))
            Spacer()
            headerButton(.about, icon: "info.circle", action: openAbout)
            headerButton(.stats, icon: "chart.bar", action: openStats)
            headerButton(.settings, icon: "gearshape", action: openSettings)
        }
        .padding(.vertical, 4)
        // Larger icons would overlap. Holding one shows it, and its name, in the middle of the screen
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func headerButton(
        _ label: LocalizedStringResource,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Theme.text)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer {
            Image(systemName: icon)
            Text(label)
        }
    }

    private var enabledToggle: some View {
        Toggle(isOn: Binding(get: { isEnabled }, set: onEnabledChange)) {
            Text(isEnabled ? .enabled : .disabled)
                .font(.app(16, relativeTo: .headline, weight: .semibold))
                .foregroundStyle(isEnabled ? Theme.onEnabledCard : Theme.text)
                .geometryGroup()
        }
        .appControls()
        .tint(Theme.primary)
        // VoiceOver already says if it is on. Voice Control also accepts the text on the screen
        .accessibilityLabel(Text(.appName))
        .accessibilityInputLabels([Text(.appName), Text(isEnabled ? .enabled : .disabled)])
        .padding(.horizontal, 32)
        .padding(.vertical, 40)
        .animation(Theme.enabledAnimation) {
            $0.background(isEnabled ? Theme.enabledCard : Theme.disabledCard, in: .rect(cornerRadius: 20))
        }
        .sensoryFeedback(.selection, trigger: isEnabled)
    }
}
