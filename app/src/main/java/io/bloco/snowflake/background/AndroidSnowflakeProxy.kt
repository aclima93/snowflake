package io.bloco.snowflake.background

import IPtProxy.SnowflakeClientEvents
import io.bloco.snowflake.models.SnowflakeConfig
import IPtProxy.SnowflakeProxy as IPtSnowflakeProxy

class AndroidSnowflakeProxy : SnowflakeProxy {
    private val proxy = IPtSnowflakeProxy()

    override val isRunning get() = proxy.isRunning

    override fun start(
        config: SnowflakeConfig,
        events: SnowflakeProxyEvents,
    ) {
        proxy.capacity = config.capacity.value
        proxy.brokerUrl = config.brokerUrl
        proxy.relayUrl = config.relayUrl
        proxy.stunServer = config.stunServer
        proxy.natProbeUrl = config.natProbeUrl
        proxy.pollInterval = config.pollInterval.inWholeSeconds
        proxy.summaryInterval = config.summaryInterval.inWholeSeconds
        proxy.proxyTypeIdentifier = config.proxyTypeIdentifier
        proxy.covertDTLSConfig = config.covertDTLSConfig
        proxy.clientEvents = ClientEvents(events)
        proxy.start()
    }

    override fun stop() = proxy.stop()

    private class ClientEvents(
        private val events: SnowflakeProxyEvents,
    ) : SnowflakeClientEvents {
        override fun connected() = events.connected()

        override fun connectionFailed() = events.connectionFailed()

        override fun disconnected(country: String?) = events.disconnected(country)

        override fun stats(
            connectionCount: Long,
            failedConnectionCount: Long,
            inboundBytes: Long,
            outboundBytes: Long,
            inboundUnit: String?,
            outboundUnit: String?,
            summaryInterval: Long,
        ) = events.stats(
            connectionCount,
            failedConnectionCount,
            inboundBytes,
            outboundBytes,
            inboundUnit,
            outboundUnit,
            summaryInterval,
        )

        override fun natTypeUpdated(natType: String?) = events.natTypeUpdated(natType)
    }
}
