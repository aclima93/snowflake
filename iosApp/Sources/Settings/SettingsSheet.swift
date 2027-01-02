import SwiftUI

// Connects the settings screen to its model and to what only the system knows
struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isBackgroundBlocked = BackgroundPermission.isBlocked
    let model: SettingsModel

    var body: some View {
        SettingsScreen(
            state: model.state.value,
            isBackgroundBlocked: isBackgroundBlocked,
            hasBattery: Battery.isPresent,
            onEvent: model.onEvent,
            openSystemSettings: BackgroundPermission.openSystemSettings,
            close: { dismiss() }
        )
        .onReceive(NotificationCenter.default.publisher(for: BackgroundPermission.changes)) { _ in
            isBackgroundBlocked = BackgroundPermission.isBlocked
        }
    }
}
