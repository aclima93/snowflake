import IPtProxy
import KotlinRuntime
import Shared

// Connects the shared Kotlin code to IPtProxy, like AndroidSnowflakeProxy in the Android app
final class AppleSnowflakeProxy: KotlinBase, background.SnowflakeProxy {
    private let proxy = IPtProxySnowflakeProxy()

    var isRunning: Bool { proxy.isRunning() }

    func start(config: models.SnowflakeConfig, events: any background.SnowflakeProxyEvents) throws {
        proxy.capacity = Int(config.capacity.value)
        proxy.brokerUrl = config.brokerUrl
        proxy.relayUrl = config.relayUrl
        proxy.stunServer = config.stunServer
        proxy.natProbeUrl = config.natProbeUrl
        proxy.pollInterval = Int(config.pollInterval.inWholeSeconds)
        proxy.summaryInterval = Int(config.summaryInterval.inWholeSeconds)
        proxy.proxyTypeIdentifier = config.proxyTypeIdentifier
        proxy.covertDTLSConfig = config.covertDTLSConfig
        proxy.clientEvents = ClientEvents(events)
        try proxy.start()
    }

    func stop() {
        proxy.stop()
    }
}

private final class ClientEvents: NSObject, IPtProxySnowflakeClientEventsProtocol {
    private let events: any background.SnowflakeProxyEvents

    init(_ events: any background.SnowflakeProxyEvents) {
        self.events = events
    }

    func connected() {
        events.connected()
    }

    func connectionFailed() {
        events.connectionFailed()
    }

    func disconnected(_ country: String?) {
        events.disconnected(country: country)
    }

    // The library decides the parameters
    // swiftlint:disable:next function_parameter_count
    func stats(
        _ connectionCount: Int,
        failedConnectionCount: Int64,
        inboundBytes: Int64,
        outboundBytes: Int64,
        inboundUnit: String?,
        outboundUnit: String?,
        summaryInterval: Int64
    ) {
        events.stats(
            connectionCount: Int64(connectionCount),
            failedConnectionCount: failedConnectionCount,
            inboundBytes: inboundBytes,
            outboundBytes: outboundBytes,
            inboundUnit: inboundUnit,
            outboundUnit: outboundUnit,
            summaryInterval: summaryInterval
        )
    }

    func natTypeUpdated(_ natType: String?) {
        events.natTypeUpdated(natType: natType)
    }
}
