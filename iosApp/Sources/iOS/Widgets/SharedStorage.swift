import Foundation

// What both the app and its widgets can use: the App Group of project.yml.
// Without it, as when nobody signs the app, the app still works but the widgets know nothing
enum SharedStorage {
    private static let group = Bundle.main.object(forInfoDictionaryKey: "AppGroup") as? String

    static let defaults = group.flatMap { UserDefaults(suiteName: $0) } ?? .standard

    // Where the app saves its settings and statistics. It is part of the device's backups
    static let dataDirectory = (container ?? .applicationSupportDirectory)
        .appending(path: "Snowflake").path(percentEncoded: false)

    private static var container: URL? {
        group.flatMap { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) }?
            .appending(path: "Library/Application Support")
    }
}
