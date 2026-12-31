import UIKit
import UserNotifications

// Says that the proxy is running in the background, like Android's notification
@MainActor
final class RunningNotification {
    private let center: any NotificationCenterProtocol
    // Not nil at first, because one can be left from a run that ended badly
    private var shown: WidgetState.Status? = .disabled
    private var last: Task<Void, Never>?

    init(center: any NotificationCenterProtocol = UNUserNotificationCenter.current()) {
        self.center = center
    }

    // Nil when there is nothing to say. While the app is open, its screen already says it
    static func text(for status: WidgetState.Status?, isAppOpen: Bool) -> LocalizedStringResource? {
        switch status {
        case _ where isAppOpen: nil
        case .looking: .notificationText
        case .helping(let count): .notificationTextConnected(count)
        case .starting, .waiting, .needsOpenApp, .disabled, nil: nil
        }
    }

    func update(_ status: WidgetState.Status?, isAppOpen: Bool) {
        let text = Self.text(for: status, isAppOpen: isAppOpen)
        let new = text == nil ? nil : status
        guard new != shown else { return }
        shown = new

        // One at a time, so that an old one never replaces a new one
        last = Task { [last, center] in
            await last?.value
            if let text {
                await center.show(String(localized: text))
            } else {
                center.hide()
            }
        }
    }

    // iOS can freeze the app right after a background run, so this waits until the notification is gone
    func hide() async {
        update(nil, isAppOpen: false)
        await last?.value
    }
}

// What the app uses of UNUserNotificationCenter, which tests can't create
protocol NotificationCenterProtocol: Sendable {
    func show(_ text: String) async
    func hide()
}

extension UNUserNotificationCenter: NotificationCenterProtocol {
    private static let identifier = "running"

    func show(_ text: String) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: .notificationChannel)
        content.body = text
        // No sound, and the screen stays off
        content.interruptionLevel = .passive
        // Replaces the last one, because the identifier is the same. Fails if the person doesn't allow notifications
        try? await add(UNNotificationRequest(identifier: Self.identifier, content: content, trigger: nil))
    }

    func hide() {
        removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        removeDeliveredNotifications(withIdentifiers: [Self.identifier])
    }
}

extension AppModel {
    // iOS only asks the first time
    func askToNotify() async {
        guard let config = home.value.config, config.isEnabled, config.background else { return }
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: .alert)
    }

    // Never returns
    func updateNotification(_ notification: RunningNotification) async {
        await notification.hide()
        await followHome { home in
            let isAppOpen = UIApplication.shared.applicationState != .background
            notification.update(WidgetState(home)?.status, isAppOpen: isAppOpen)
            return true
        }
    }
}
