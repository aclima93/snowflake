import Foundation
import Testing
@testable import Snowflake

@MainActor
struct RunningNotificationTests {
    private let center = FakeNotificationCenter()

    @Test func saysTheSameAsAndroid() {
        #expect(text(.looking) == "Looking for someone to help circumvent censorship…")
        #expect(text(.helping(1)) == "Helping 1 person circumvent censorship")
        #expect(text(.helping(3)) == "Helping 3 persons circumvent censorship")
    }

    @Test(arguments: [WidgetState.Status.starting, .waiting, .needsOpenApp, .disabled])
    func saysNothingWhileTheProxyIsNotRunning(status: WidgetState.Status) {
        #expect(text(status) == nil)
    }

    @Test func saysNothingWhileTheAppIsOpen() {
        #expect(RunningNotification.text(for: .helping(2), isAppOpen: true) == nil)
    }

    @Test func leavesNothingBehind() async {
        let notification = RunningNotification(center: center)
        notification.update(.looking, isAppOpen: false)
        notification.update(.looking, isAppOpen: false)
        notification.update(.helping(1), isAppOpen: false)
        await notification.hide()
        #expect(center.shown == [
            "Looking for someone to help circumvent censorship…",
            "Helping 1 person circumvent censorship",
            nil
        ])
    }

    @Test func removesOneThatWasLeft() async {
        let notification = RunningNotification(center: center)
        await notification.hide()
        await notification.hide()
        #expect(center.shown == [nil])
    }

    private func text(_ status: WidgetState.Status) -> String? {
        RunningNotification.text(for: status, isAppOpen: false).map { String(localized: $0) }
    }
}

private final class FakeNotificationCenter: NotificationCenterProtocol, @unchecked Sendable {
    // Nil each time it was hidden
    private(set) var shown: [String?] = []

    func show(_ text: String) async {
        await Task.yield()
        shown.append(text)
    }

    func hide() {
        shown.append(nil)
    }
}
