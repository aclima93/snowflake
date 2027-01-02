import Shared
import SwiftUI
import UIKit

// What the shared screens need from iOS. Sources/Mac has the same names for macOS

// Apps can't create an automation, so this explains how and opens the list of triggers in the Shortcuts app
struct AutomationSetting: View {
    // Apple doesn't document this address
    static let url = URL(string: "shortcuts://create-automation")

    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            Text(.settingsAutomation)
                .font(.app(16, relativeTo: .headline, weight: .semibold))
                .listRowBackground(Theme.cell)
            Button(.settingsAutomationCreate) {
                if let url = Self.url { openURL(url) }
            }
            .font(.app(16, relativeTo: .headline))
            .foregroundStyle(Theme.primary)
            .listRowBackground(Theme.cell)
        } footer: {
            Text(.settingsAutomationContext(String(localized: .switchDescription)))
                .font(.app(14, relativeTo: .subheadline))
        }
        .foregroundStyle(Theme.text)
    }
}

// "Background App Refresh", which people can turn off for each app
@MainActor
enum BackgroundPermission {
    static let changes = UIApplication.backgroundRefreshStatusDidChangeNotification
    static var isBlocked: Bool { UIApplication.shared.backgroundRefreshStatus != .available }

    static func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

extension Dependencies {
    static let shared = Dependencies(
        snowflakeProxy: AppleSnowflakeProxy(),
        backgroundScheduler: AppleBackgroundScheduler()
    )
}

extension LocalizedStringResource {
    static let backgroundContext = settingsBackgroundContextIos
    static let backgroundBlocked = settingsBackgroundRefreshOff
    static let censorshipAnswer = aboutText4Ios
    static let chargingContext = settingsChargingContext
    static let unmeteredContext = settingsUnmeteredContext
    static let waitingUnmetered = snowflakeWaitingUnmetered
    static let waitingChargerUnmetered = snowflakeWaitingChargerUnmetered
    static let capacityWarning = settingsCapacityWarning
    static let openSystem = settingsOpenSystem
}

extension HomeNotice {
    var text: Text { Text(whileOpen) + Text(verbatim: " ") + Text(whenClosed) }

    var whileOpen: LocalizedStringResource {
        switch (config?.unmeteredOnly == true, config?.chargingOnly == true) {
        case (false, false): .homeNoticeOpen
        case (true, false): .homeNoticeOpenWifi
        case (false, true): .homeNoticeOpenCharging
        case (true, true): .homeNoticeOpenWifiCharging
        }
    }

    var whenClosed: LocalizedStringResource {
        config?.background == true
            ? .homeNoticeClosedBackground
            : .homeNoticeClosedStops
    }
}

extension View {
    func titleBar(_ title: LocalizedStringResource, close: @escaping () -> Void) -> some View {
        NavigationStack {
            navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(.close, systemImage: "xmark", action: close)
                    }
                    ToolbarItem(placement: .principal) {
                        ScreenTitle(title: title)
                    }
                }
        }
    }

    // Toolbars need it on iOS
    func inNavigation() -> some View {
        NavigationStack { navigationBarTitleDisplayMode(.inline) }.tint(Theme.text)
    }

    func sheetSize() -> some View { self }
    func appControls() -> some View { self }
}
