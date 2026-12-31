import Foundation

// What widgets show. The app saves it when something changes, because its own files need the shared Kotlin code, which
// takes too much of the memory that iOS gives widgets
struct WidgetState: Codable, Equatable {
    enum Status: Codable, Equatable {
        case disabled
        // Enabled, but only runs again when iOS or the settings allow it
        case waiting
        // Enabled, but never runs while the app is closed
        case needsOpenApp
        case running(ProxyActivity)
    }

    struct Stats: Codable, Equatable {
        var connections: Int64 = 0
        var inboundBytes: Int64 = 0
        var outboundBytes: Int64 = 0
    }

    private static let key = "widgetState"

    static let initial = WidgetState(status: .disabled, stats: Stats(), day: "")

    var status: Status
    var stats: Stats
    // When the statistics are from, as in "2026-12-31". A Date could be another day after changing the time zone
    var day: String

    var isEnabled: Bool { status != .disabled }

    var isRunning: Bool {
        if case .running = status { true } else { false }
    }

    // Nil if the app never saved it, or before someone unlocks the device for the first time
    static func load(from defaults: UserDefaults = SharedStorage.defaults) -> WidgetState? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(WidgetState.self, from: $0) }
    }

    static func day(of date: Date, in timeZone: TimeZone = .current) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: timeZone).year().month().day())
    }

    func save(to defaults: UserDefaults = SharedStorage.defaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }

    // A new day starts from zero, even if the app hasn't run since
    func stats(on date: Date) -> Stats {
        Self.day(of: date) == day ? stats : Stats()
    }
}

// What the proxy is doing while it runs
enum ProxyActivity: Codable, Equatable {
    case starting
    case looking
    case helping(Int)
}
