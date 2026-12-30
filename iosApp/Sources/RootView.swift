import SwiftUI

// The home screen and the screens it opens
struct RootView: View {
    let model: AppModel
    @State private var isAboutOpen = false
    @State private var stats: StatsModel?
    @State private var settings: SettingsModel?

    var body: some View {
        HomeScreen(
            state: model.home.value,
            onEnabledChange: model.setEnabled,
            openAbout: { isAboutOpen = true },
            openStats: { stats = model.makeStats() },
            openSettings: { settings = model.makeSettings() }
        )
        .sheet(isPresented: $isAboutOpen) {
            AboutScreen(close: { isAboutOpen = false }).sheetSize()
        }
        .sheet(item: $stats) { stats in
            StatsScreen(table: stats.table, close: { self.stats = nil }).sheetSize()
        }
        .sheet(item: $settings) { SettingsSheet(model: $0).sheetSize() }
    }
}
