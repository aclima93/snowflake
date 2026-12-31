import Foundation
import SQLite3

// Reads the files that the app's Kotlin code saves, because widgets have too little memory for that code.
// The names and formats are those of AppDataStore and DayStats, and a test compares both
struct SavedData {
    struct Settings: Equatable {
        var isEnabled = false
        var runsInBackground = true
    }

    struct ReadingError: Error {}

    let directory: String

    // DataStore replaces the whole file at once, so it is always complete
    func settings() throws -> Settings {
        let path = directory + "/preferences.preferences_pb"
        guard FileManager.default.fileExists(atPath: path) else { return Settings() }

        var settings = Settings()
        for entry in try ProtobufMessage(Data(contentsOf: URL(filePath: path))).messages(1) {
            // The value is a message with a field for each type, and booleans are the first
            let value = try entry.messages(2).last?.number(1)
            switch entry.text(1) {
            case "snowflake_enabled": settings.isEnabled = value == 1
            case "background": settings.runsInBackground = value == 1
            default: break
            }
        }
        return settings
    }

    func stats(on date: Date) throws -> WidgetState.Stats {
        let path = directory + "/snowflake"
        guard FileManager.default.fileExists(atPath: path) else { return WidgetState.Stats() }

        var database: OpaquePointer?
        defer { sqlite3_close(database) }
        // Only reads, but SQLite has to be able to repair the file if the app closed while writing
        guard sqlite3_open_v2(path, &database, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK else { throw ReadingError() }
        // The app can be writing
        sqlite3_busy_timeout(database, 2000)

        let day = date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        var query: OpaquePointer?
        defer { sqlite3_finalize(query) }
        let sql = "SELECT connections, inbound, outbound FROM day_stats WHERE date = '\(day)'"
        guard sqlite3_prepare_v2(database, sql, -1, &query, nil) == SQLITE_OK else { throw ReadingError() }

        switch sqlite3_step(query) {
        case SQLITE_ROW: return WidgetState.Stats(
                connections: sqlite3_column_int64(query, 0),
                inboundBytes: sqlite3_column_int64(query, 1),
                outboundBytes: sqlite3_column_int64(query, 2)
            )
        case SQLITE_DONE: return WidgetState.Stats()
        default: throw ReadingError()
        }
    }
}

// As much of the format as DataStore's file needs: https://protobuf.dev/programming-guides/encoding
private struct ProtobufMessage {
    private var numbers: [UInt64: UInt64] = [:]
    private var contents: [UInt64: [Data]] = [:]

    init(_ data: Data) throws {
        var rest = data
        while !rest.isEmpty {
            let tag = try Self.readNumber(&rest)
            switch tag & 7 {
            case 0: numbers[tag >> 3] = try Self.readNumber(&rest)
            case 1: _ = try Self.read(8, from: &rest)
            case 2: try contents[tag >> 3, default: []].append(Self.read(Self.readNumber(&rest), from: &rest))
            case 5: _ = try Self.read(4, from: &rest)
            default: throw SavedData.ReadingError()
            }
        }
    }

    func number(_ field: UInt64) -> UInt64? { numbers[field] }

    func text(_ field: UInt64) -> String? { contents[field]?.last.flatMap { String(data: $0, encoding: .utf8) } }

    func messages(_ field: UInt64) throws -> [ProtobufMessage] {
        try contents[field, default: []].map { try ProtobufMessage($0) }
    }

    private static func read(_ count: UInt64, from data: inout Data) throws -> Data {
        guard count <= data.count else { throw SavedData.ReadingError() }
        defer { data = data.dropFirst(Int(count)) }
        return data.prefix(Int(count))
    }

    // Seven bits in each byte, and the eighth says if there are more
    private static func readNumber(_ data: inout Data) throws -> UInt64 {
        var number: UInt64 = 0
        for shift in stride(from: UInt64(0), to: 64, by: 7) {
            guard let byte = data.popFirst() else { break }
            number |= UInt64(byte & 0x7F) << shift
            if byte & 0x80 == 0 { return number }
        }
        throw SavedData.ReadingError()
    }
}
