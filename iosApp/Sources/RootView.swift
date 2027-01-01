import SwiftUI

// The home screen and the screens it opens
struct RootView: View {
    @Bindable var model: AppModel

    var body: some View {
        HomeScreen(
            state: model.home.value,
            onEnabledChange: model.setEnabled,
            openAbout: { model.open(.about) },
            openStats: { model.open(.stats(model.makeStats())) },
            openSettings: { model.open(.settings(model.makeSettings())) }
        )
        .sheet(item: $model.sheet) { sheet in
            Group {
                switch sheet {
                case .about: AboutScreen(close: model.closeSheet)
                case let .stats(stats): StatsScreen(table: stats.table, close: model.closeSheet)
                case let .settings(settings): SettingsSheet(model: settings)
                }
            }
            .sheetSize()
        }
    }
}

// A screen that opens over the home screen
enum Sheet: Identifiable {
    case about
    case stats(StatsModel)
    case settings(SettingsModel)

    var id: String {
        switch self {
        case .about: "about"
        case .stats: "stats"
        case .settings: "settings"
        }
    }
}
