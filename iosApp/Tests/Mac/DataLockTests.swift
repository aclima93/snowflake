import Foundation
import Testing
@testable import Snowflake

struct DataLockTests {
    private let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)

    @Test func onlyOneCopyCanHaveIt() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "lock")

        var first = DataLock(at: url)
        #expect(first != nil)
        #expect(DataLock(at: url) == nil)

        first = nil
        #expect(DataLock(at: url) != nil)
    }

    @Test func aFileThatCanNotBeCreatedDoesNotKeepTheAppFromOpening() {
        #expect(DataLock(at: folder.appending(path: "missing/lock")) != nil)
    }
}
