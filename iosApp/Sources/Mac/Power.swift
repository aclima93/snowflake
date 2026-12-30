import IOKit.ps
import notify

extension AppModel {
    // A Mac without a battery always uses a charger
    func followPower() async {
        let (changes, continuation) = AsyncStream.makeStream(of: Void.self)
        var token = NOTIFY_TOKEN_INVALID
        notify_register_dispatch(kIOPSNotifyPowerSource, &token, .main) { _ in continuation.yield() }
        defer { notify_cancel(token) }

        setCharging(Self.isPluggedIn)
        for await _ in changes {
            setCharging(Self.isPluggedIn)
        }
    }

    private static var isPluggedIn: Bool {
        let sources = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        return IOPSGetProvidingPowerSourceType(sources).takeUnretainedValue() as String == kIOPMACPowerKey
    }
}
