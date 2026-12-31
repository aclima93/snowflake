import Foundation

// What widgets show. The app saves it for them, because only the app can use its own data
struct WidgetState: Codable, Equatable {
    enum Status: Codable, Equatable {
        case disabled
        // Enabled, but only runs again when iOS or the settings allow it
        case waiting
        // Enabled, but never runs while the app is closed
        case needsOpenApp
        case starting
        case looking
        case helping(Int)
    }

    struct Stats: Codable, Equatable {
        var connections: Int64 = 0
        var inboundBytes: Int64 = 0
        var outboundBytes: Int64 = 0
    }

    var status: Status
    var stats: Stats
    // The start of the day that the statistics are about
    var day: Date

    var isEnabled: Bool { status != .disabled }

    var isRunning: Bool {
        switch status {
        case .starting, .looking, .helping: true
        case .disabled, .waiting, .needsOpenApp: false
        }
    }

    // A new day starts from zero, even if the app hasn't run since
    func stats(on date: Date) -> Stats {
        Calendar.current.isDate(date, inSameDayAs: day) ? stats : Stats()
    }
}

extension WidgetState {
    static let initial = WidgetState(status: .disabled, stats: Stats(), day: .distantPast)

    private static let key = "widgetState"

    // Data that both the app and its widgets can use
    static let sharedDefaults = (Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String)
        .flatMap { UserDefaults(suiteName: $0) } ?? .standard

    static func load(from defaults: UserDefaults = sharedDefaults) -> WidgetState {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(WidgetState.self, from: $0) } ?? .initial
    }

    func save(to defaults: UserDefaults = sharedDefaults) {
        defaults.set(try? JSONEncoder().encode(self), forKey: Self.key)
    }
}
