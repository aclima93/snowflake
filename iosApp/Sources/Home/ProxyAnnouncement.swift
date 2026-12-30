import Foundation
import Shared

// What VoiceOver says when the proxy starts or stops, wherever the person is in the app
extension background.SnowflakeManager.State {
    // Nil while it starts, because only the result matters
    var isRunning: Bool? {
        switch sealedType() {
        case .stopped: false
        case .starting: nil
        case .running: true
        }
    }

    var announcement: AttributedString? {
        let news: LocalizedStringResource
        switch sealedType() {
        case .stopped: news = .snowflakeStopped
        case .starting: return nil
        case .running: news = .snowflakeLookingToHelp
        }
        var text = AttributedString("\(String(localized: .appName)): \(String(localized: news))")
        // Waits for VoiceOver to finish what it is saying
        text.accessibilitySpeechAnnouncementPriority = .low
        return text
    }
}
