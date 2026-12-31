import Foundation

// Debug builds write what happens in the background to Documents/diary.txt, because only a real device can show how
// often and for how long iOS runs the app. Release builds write nothing
enum Diary {
    #if DEBUG
        private static let url = URL.documentsDirectory.appending(path: "diary.txt")
        private static let queue = DispatchQueue(label: "diary")
    #endif

    static func note(_ text: @autoclosure () -> String) {
        #if DEBUG
            let line = "\(Date.now.ISO8601Format(.iso8601(timeZone: .current))) \(text())\n"
            queue.sync {
                if let file = try? FileHandle(forWritingTo: url) {
                    defer { try? file.close() }
                    _ = try? file.seekToEnd()
                    try? file.write(contentsOf: Data(line.utf8))
                } else {
                    try? Data(line.utf8).write(to: url)
                }
            }
        #endif
    }
}

#if DEBUG
    extension AppModel {
        // Never returns
        func keepDiary() async {
            var last = ""
            await followHome { home in
                let state = "\(home.snowflakeState)"
                if state != last { Diary.note("proxy \(state)") }
                last = state
                return true
            }
        }
    }
#endif
