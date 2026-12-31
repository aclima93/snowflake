import Foundation
import Shared

extension models.WaitingReason {
    var text: LocalizedStringResource {
        switch self {
        case .Internet: .snowflakeWaitingInternet
        case .UnmeteredNetwork: .snowflakeWaitingUnmetered
        case .Charger: .snowflakeWaitingCharger
        case .ChargerAndUnmeteredNetwork: .snowflakeWaitingChargerUnmetered
        case .System: .snowflakeWaitingSystem
        }
    }

    // For screen readers
    var spokenText: String { "\(String(localized: .snowflakeWaiting)) \(String(localized: text))" }
}
