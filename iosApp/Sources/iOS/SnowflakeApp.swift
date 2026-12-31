import BackgroundTasks
import SwiftUI

@main
struct SnowflakeApp: App {
    // Tests create what they need, without real data or network
    private static let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    private static let notification = RunningNotification()

    init() {
        guard !Self.isTesting else { return }

        // iOS requires this before the app finishes launching
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: AppleBackgroundScheduler.identifier,
            using: .main
        ) { task in
            MainActor.assumeIsolated {
                AppModel.shared.run(task, notification: Self.notification)
                Task { await AppModel.shared.refreshStunServers() }
            }
        }
        SwitchIntent.action = { await AppModel.shared.setEnabledFromSwitch($0) }
        #if DEBUG
            Task { await AppModel.shared.keepDiary() }
        #endif
        Task { await AppModel.shared.updateWidgets() }
        Task { await AppModel.shared.updateNotification(Self.notification) }
        // Someone closed it in the app switcher
        NotificationCenter.default.addObserver(
            forName: UIApplication.willTerminateNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated { AppModel.shared.showStoppedInWidgets() }
        }
    }

    var body: some Scene {
        WindowGroup {
            if !Self.isTesting {
                PhoneRoot(notification: Self.notification)
            }
        }
    }
}

private struct PhoneRoot: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var model = AppModel.shared
    let notification: RunningNotification

    var body: some View {
        RootView(model: model)
            .onChange(of: scenePhase, initial: true) {
                if scenePhase == .background, model.isProxyActive { ClosingTime.start() }
                model.setOpen(scenePhase != .background)
                Diary.note("app \(scenePhase)")
                if scenePhase != .background { Task { await notification.hide() } }
            }
            // Locking the screen stops the proxy, until iOS runs it in the background
            .onChange(of: model.isProxyActive, initial: true) {
                UIApplication.shared.isIdleTimerDisabled = model.isProxyActive
            }
            .task { await model.refreshStunServers() }
            .task(id: model.home.value.config) { await model.askToNotify() }
    }
}
