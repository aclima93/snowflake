import Shared
import SwiftUI
import UIKit

// What the shared screens need from iOS. Sources/Mac has the same names for macOS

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
        backgroundScheduler: AppleBackgroundScheduler(),
        dataDirectory: SharedStorage.dataDirectory,
        hasWidgets: true
    )
}

extension LocalizedStringResource {
    static let backgroundContext = settingsBackgroundContextIos
    static let backgroundBlocked = settingsBackgroundRefreshOff
    static let censorshipAnswer = aboutText4Ios
}

extension HomeNotice {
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

    func sheetSize() -> some View { self }
    func appControls() -> some View { self }
}
