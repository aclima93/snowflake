import AppKit

// Only one copy of the app can use the data at a time. Two would run two proxies and overwrite each other's settings
final class DataLock {
    private let file: Int32

    // Fails when another copy has it. macOS unlocks it when that copy quits, even after a crash
    init?(at url: URL) {
        file = open(url.path(percentEncoded: false), O_CREAT | O_RDWR | O_CLOEXEC, 0o600)
        // Any other error must not keep the app from opening
        if flock(file, LOCK_EX | LOCK_NB) != 0, errno == EWOULDBLOCK {
            close(file)
            return nil
        }
    }

    deinit {
        close(file)
    }
}

extension DataLock {
    private static let url = URL.applicationSupportDirectory.appending(path: "lock")

    // Without the lock, shows the window of the copy that has it. That copy may be about to quit, which takes up to 3
    // seconds, so this waits a little longer than that
    @MainActor
    static func acquire() -> DataLock? {
        try? FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        if let lock = DataLock(at: url) { return lock }
        showOtherCopy()
        for _ in 0 ..< 40 {
            RunLoop.main.run(until: .now + 0.1)
            if let lock = DataLock(at: url) { return lock }
        }
        return nil
    }

    @MainActor
    private static func showOtherCopy() {
        let copies = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
        guard let other = copies.first(where: { $0 != .current })?.bundleURL else { return }
        // Like opening it in Finder, which also opens its window
        NSWorkspace.shared.openApplication(at: other, configuration: .init())
    }
}
