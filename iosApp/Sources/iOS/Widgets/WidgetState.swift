import Foundation

// What widgets show. The settings and statistics come from the app's own files
struct WidgetState: Equatable {
    enum Status: Equatable {
        case disabled
        // Enabled, but only runs again when iOS or the settings allow it
        case waiting
        // Enabled, but never runs while the app is closed
        case needsOpenApp
        case running(ProxyActivity)
    }

    struct Stats: Equatable {
        var connections: Int64 = 0
        var inboundBytes: Int64 = 0
        var outboundBytes: Int64 = 0
    }

    var status: Status
    var stats: Stats
    // When the statistics are from
    var day: Date

    var isEnabled: Bool { status != .disabled }

    var isRunning: Bool {
        if case .running = status { true } else { false }
    }

    // A new day starts from zero, even if the app hasn't run since
    func stats(on date: Date) -> Stats {
        Calendar.current.isDate(date, inSameDayAs: day) ? stats : Stats()
    }
}

extension WidgetState {
    static let initial = WidgetState(status: .disabled, stats: Stats(), day: .distantPast)

    init(settings: SavedData.Settings, stats: Stats, activity: ProxyActivity?, day: Date = .now) {
        status = if !settings.isEnabled {
            .disabled
        } else if let activity {
            .running(activity)
        } else {
            settings.runsInBackground ? .waiting : .needsOpenApp
        }
        self.stats = stats
        self.day = day
    }

    // Nil if the files can't be read, as before someone unlocks the device for the first time
    static func load(
        from savedData: SavedData = SavedData(directory: SharedStorage.dataDirectory),
        defaults: UserDefaults = SharedStorage.defaults
    ) -> WidgetState? {
        let day = Date.now
        guard let settings = try? savedData.settings(), let stats = try? savedData.stats(on: day) else { return nil }
        return WidgetState(settings: settings, stats: stats, activity: .load(from: defaults), day: day)
    }
}

// What the proxy is doing while it runs. Only the app knows, and it isn't in its files, so it tells the widgets
enum ProxyActivity: Codable, Equatable {
    case starting
    case looking
    case helping(Int)

    private static let key = "proxyActivity"

    static func load(from defaults: UserDefaults = SharedStorage.defaults) -> ProxyActivity? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(ProxyActivity.self, from: $0) }
    }

    // Nil when it stops
    static func save(_ activity: ProxyActivity?, to defaults: UserDefaults = SharedStorage.defaults) {
        defaults.set(activity.flatMap { try? JSONEncoder().encode($0) }, forKey: key)
    }
}
