import BackgroundTasks
import KotlinRuntime
import Shared
import UIKit

// Asks iOS to open the app in the background later. iOS decides when, and for how long
final class AppleBackgroundScheduler: KotlinBase, background.BackgroundScheduler {
    // Has to match BGTaskSchedulerPermittedIdentifiers in project.yml
    static let identifier = "\(Bundle.main.bundleIdentifier ?? "").proxy"

    func schedule(needsCharger: Bool) {
        let request = BGProcessingTaskRequest(identifier: Self.identifier)
        request.requiresNetworkConnectivity = true
        request.requiresExternalPower = needsCharger
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            // Expected in the simulator, and when the user turned off Background App Refresh
            #if DEBUG
                NSLog("Could not schedule a background run: %@", "\(error)")
            #endif
        }
    }

    func cancel() {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: Self.identifier)
    }
}

// What the app uses of BGTask, which tests can't create
protocol BackgroundTask: AnyObject {
    var expirationHandler: (() -> Void)? { get set }

    func setTaskCompleted(success: Bool)
}

extension BGTask: BackgroundTask {}

extension AppModel {
    // iOS closes the app if it takes too long to complete the task after calling the expiration handler
    func run(_ task: some BackgroundTask, notification: RunningNotification? = nil) {
        let run = Task {
            try? await proxyRunner.runInBackground()
            // It also ends when someone opens the app, and then the proxy keeps running
            if UIApplication.shared.applicationState == .background { showStoppedInWidgets() }
            await notification?.hide()
            task.setTaskCompleted(success: !Task.isCancelled)
        }
        task.expirationHandler = { run.cancel() }
    }
}
