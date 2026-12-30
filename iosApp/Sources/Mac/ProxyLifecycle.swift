import AppKit
import Observation

// Runs the proxy for as long as the app is open and the Mac is awake
@MainActor
final class ProxyLifecycle {
    private let model: AppModel
    private let notifications: NotificationCenter
    // Downloads the list when it is old
    let refreshStunServers: () async -> Void
    private var tasks: [Task<Void, Never>] = []
    private(set) var activity: NSObjectProtocol?

    init(
        model: AppModel,
        notifications: NotificationCenter = NSWorkspace.shared.notificationCenter,
        refreshStunServers: @escaping () async -> Void
    ) {
        self.model = model
        self.notifications = notifications
        self.refreshStunServers = refreshStunServers
    }

    deinit {
        tasks.forEach { $0.cancel() }
    }

    func start() {
        let sleeps = notifications.notifications(named: NSWorkspace.willSleepNotification).map { _ in }
        let wakes = notifications.notifications(named: NSWorkspace.didWakeNotification).map { _ in }
        tasks = [
            Task { [model] in for await _ in sleeps { model.setOpen(false) } },
            // The shared code waits 5 seconds before it starts the proxy again
            Task { [model, refreshStunServers] in
                await refreshStunServers()
                for await _ in wakes {
                    model.setOpen(true)
                    await refreshStunServers()
                }
            }
        ]
        model.setOpen(true)
        followProxy()
    }

    // Lets clients disconnect before the app quits. Gives up after a few seconds, so quitting always works
    func stopProxy() async {
        model.setOpen(false)
        for _ in 0 ..< 60 where model.isProxyActive {
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    // macOS slows down apps without a window in front (App Nap), unless they say that they are busy
    private func followProxy() {
        let isActive = withObservationTracking { model.isProxyActive } onChange: { [weak self] in
            Task { @MainActor in self?.followProxy() }
        }
        if isActive, activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep,
                reason: "Running a Snowflake proxy"
            )
        } else if !isActive, let running = activity {
            ProcessInfo.processInfo.endActivity(running)
            activity = nil
        }
    }
}
