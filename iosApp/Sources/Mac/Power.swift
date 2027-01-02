import IOKit.ps
import notify

enum Battery {
    // Only the Mac's own. The one in a UPS doesn't count
    static let isPresent: Bool = {
        let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let sources = IOPSCopyPowerSourcesList(info).takeRetainedValue() as [CFTypeRef]
        return sources.contains {
            let source = IOPSGetPowerSourceDescription(info, $0)?.takeUnretainedValue() as? [String: Any]
            return source?[kIOPSTypeKey] as? String == kIOPSInternalBatteryType
        }
    }()
}

extension AppModel {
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

    // A Mac without a battery always counts as charging, also while it uses a UPS.
    // It doesn't show "Charging only", so nobody could turn that off
    private static var isPluggedIn: Bool {
        guard Battery.isPresent else { return true }
        let sources = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        return IOPSGetProvidingPowerSourceType(sources).takeUnretainedValue() as String == kIOPMACPowerKey
    }
}
