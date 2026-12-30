import KotlinRuntime
import ServiceManagement
import Shared

// "Run in the background" opens the app when the person logs in. iOS decides when to open it instead
final class AppleBackgroundScheduler: KotlinBase, background.BackgroundScheduler {
    // The charger only matters once the app is open
    func schedule(needsCharger _: Bool) {
        guard SMAppService.mainApp.status != .enabled else { return }
        do {
            try SMAppService.mainApp.register()
        } catch {
            // Expected when the person turned it off in System Settings
            #if DEBUG
                NSLog("Could not open the app at login: %@", "\(error)")
            #endif
        }
    }

    func cancel() {
        guard SMAppService.mainApp.status == .enabled else { return }
        try? SMAppService.mainApp.unregister()
    }
}
