import Shared
import Testing

// Shows which parts of the shared Kotlin code Swift can use
struct SharedModelsTests {
    @Test func appConfig() {
        let config = models.AppConfig(isEnabled: true, background: false, unmeteredOnly: true, chargingOnly: false)

        #expect(config.isEnabled)
        #expect(!config.background)
        #expect(config.unmeteredOnly)
        #expect(!config.chargingOnly)
    }

    @Test func dataClassesCompareByValue() {
        let first = models.StatsInstant(failedConnectionCount: 1, inboundBytes: 2, outboundBytes: 3)
        let second = models.StatsInstant(failedConnectionCount: 1, inboundBytes: 2, outboundBytes: 3)

        #expect(first == second)
        #expect(first != second.copy(failedConnectionCount: 1, inboundBytes: 2, outboundBytes: 4))
    }

    @Test func enums() {
        #expect(models.BatteryState.allCases == [.Charging, .NotCharging, .Unknown])
        #expect(models.NetworkState.allCases == [.Metered, .NotMetered, .None, .Unknown])
    }

    @Test func sealedInterface() {
        let companion = models.Capacity.Companion.shared

        #expect(companion.fromValue(value: nil).value == 1)
        guard case .specific(let specific) = companion.fromValue(value: 2).sealedType() else {
            Issue.record("Expected a specific capacity")
            return
        }
        #expect(specific.value.value == 2)
        guard case .unlimited = companion.fromValue(value: 0).sealedType() else {
            Issue.record("Expected an unlimited capacity")
            return
        }
    }

    // Swift has to pass every argument, because the Kotlin default values are lost
    @Test func snowflakeConfig() {
        let interval = ExportedKotlinPackages.kotlin.time.Duration.Companion.shared.ZERO
        let config = models.SnowflakeConfig(
            capacity: models.Capacity.Specific(value: 3),
            brokerUrl: "broker",
            relayUrl: "relay",
            stunServer: "stun",
            natProbeUrl: "probe",
            pollInterval: interval,
            summaryInterval: interval,
            proxyTypeIdentifier: "type",
            covertDTLSConfig: "dtls"
        )

        #expect(config.capacity.value == 3)
        #expect(config.brokerUrl == "broker")
        #expect(config.pollInterval == interval)
    }

    @Test func convertToBytes() {
        #expect(common.convertToBytes(bytes: 0, unit: nil) == 0)
        #expect(common.convertToBytes(bytes: 1, unit: "KB") == 1024)
        #expect(common.convertToBytes(bytes: 100, unit: "MB") == 100 * 1024 * 1024)
    }
}
