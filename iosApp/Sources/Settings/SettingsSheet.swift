import SwiftUI

// Connects the settings screen to its model and to what only iOS knows
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var isBackgroundRefreshOff = Self.isBackgroundRefreshOff
    let model: SettingsModel

    private static var isBackgroundRefreshOff: Bool { UIApplication.shared.backgroundRefreshStatus != .available }

    var body: some View {
        SettingsScreen(
            state: model.state.value,
            isBackgroundRefreshOff: isBackgroundRefreshOff,
            onEvent: model.onEvent,
            openSystemSettings: {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            },
            close: { dismiss() }
        )
        .onReceive(
            NotificationCenter.default.publisher(for: UIApplication.backgroundRefreshStatusDidChangeNotification)
        ) { _ in
            isBackgroundRefreshOff = Self.isBackgroundRefreshOff
        }
    }
}
