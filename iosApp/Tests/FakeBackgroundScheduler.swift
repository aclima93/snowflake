import KotlinRuntime
import Shared

final class FakeBackgroundScheduler: KotlinBase, background.BackgroundScheduler {
    private(set) var isScheduled = false

    func schedule(needsCharger _: Bool) {
        isScheduled = true
    }

    func cancel() {
        isScheduled = false
    }
}
