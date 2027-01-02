import Shared
import SwiftUI

struct HomeScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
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
        .toolbar { toolbar }
        .inNavigation()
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

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        logo
        #if os(macOS)
            flexibleSpace
        #endif
        // In a group, they share one glass bubble
        ToolbarItemGroup(placement: .primaryAction) {
            Button(.about, systemImage: "info.circle", action: openAbout)
            Button(.stats, systemImage: "chart.bar", action: openStats)
            Button(.settings, systemImage: "gearshape", action: openSettings)
        }
    }

    private var logoHeight: CGFloat {
        #if os(macOS)
            // Leaves space for the window's buttons
            20
        #else
            // With very large text the icons need more space, and iOS would hide some of them in a menu
            dynamicTypeSize.isAccessibilitySize ? 20 : 25
        #endif
    }

    #if os(macOS)
        // Without it, the buttons are next to the logo
        @ToolbarContentBuilder
        private var flexibleSpace: some ToolbarContent {
            if #available(macOS 26, *) {
                ToolbarSpacer(.flexible)
            } else {
                ToolbarItem { Spacer() }
            }
        }
    #endif

    @ToolbarContentBuilder
    private var logo: some ToolbarContent {
        let item = ToolbarItem(placement: .navigation) {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(height: logoHeight)
                .fixedSize()
                .foregroundStyle(Theme.primary)
                .accessibilityLabel(Text(.appName))
        }
        // It isn't a button, so it has no glass
        if #available(iOS 26, macOS 26, *) {
            item.sharedBackgroundVisibility(.hidden)
        } else {
            item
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
