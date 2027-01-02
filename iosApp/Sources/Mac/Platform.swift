import ServiceManagement
import Shared
import SwiftUI

// What the shared screens need from macOS. Sources/iOS has the same names for iOS

// The login item, which people can turn off in System Settings
@MainActor
enum BackgroundPermission {
    static let changes = NSApplication.didBecomeActiveNotification
    static var isBlocked: Bool { SMAppService.mainApp.status == .requiresApproval }

    static func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}

// Only iOS has it. On a Mac the app can always keep running
struct AutomationSetting: View {
    var body: some View { EmptyView() }
}

extension Dependencies {
    static let shared = Dependencies(
        snowflakeProxy: AppleSnowflakeProxy(),
        backgroundScheduler: AppleBackgroundScheduler()
    )
}

extension LocalizedStringResource {
    static let backgroundContext = settingsBackgroundContextMac
    static let backgroundBlocked = settingsLoginItemOff
    static let censorshipAnswer = aboutText4
    static let chargingContext = settingsChargingContextMac
    static let unmeteredContext = settingsUnmeteredContextMac
    static let waitingUnmetered = snowflakeWaitingUnmeteredMac
    static let waitingChargerUnmetered = snowflakeWaitingChargerUnmeteredMac
    static let capacityWarning = settingsCapacityWarningMac
    static let openSystem = settingsOpenSystemMac
}

extension HomeNotice {
    // The same with any settings, because an open window makes no difference
    var text: Text { Text(.homeNoticeMac) }
}

extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(nsColor: NSColor(name: nil) {
            NSColor(Color(hex: $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light))
        })
    }
}

extension View {
    // In a sheet, macOS would move the close button to the bottom
    func titleBar(_ title: LocalizedStringResource, close: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            ZStack {
                ScreenTitle(title: title)
                Button(.close, systemImage: "xmark", action: close)
                    .labelStyle(.iconOnly)
                    .closeButtonStyle()
                    .keyboardShortcut(.cancelAction)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            self
        }
        .background(Theme.background)
    }

    // The window has the toolbar
    func inNavigation() -> some View { self }

    func sheetSize() -> some View { frame(width: 400, height: 600) }

    // On a Mac, switches are checkboxes and forms are narrow by default
    func appControls() -> some View { toggleStyle(WideSwitch()).formStyle(.grouped) }
}

private extension View {
    @ViewBuilder
    func closeButtonStyle() -> some View {
        if #available(macOS 26, *) {
            buttonStyle(.glass).buttonBorderShape(.circle).controlSize(.large)
        } else {
            buttonStyle(.borderless).font(.title3)
        }
    }
}

private struct WideSwitch: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            // The switch already has a name in VoiceOver
            configuration.label.accessibilityHidden(true)
            Spacer()
            Toggle(configuration)
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.large)
        }
    }
}
