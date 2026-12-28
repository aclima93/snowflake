package io.bloco.snowflake.background

import io.bloco.snowflake.models.SnowflakeConfig

// IPtProxy is a different library on Android and on Apple platforms, so each app connects its own
interface SnowflakeProxy {
    val isRunning: Boolean

    @Throws(Exception::class)
    fun start(
        config: SnowflakeConfig,
        events: SnowflakeProxyEvents,
    )

    fun stop()
}

// Called from the library's own threads
interface SnowflakeProxyEvents {
    fun connected()

    fun connectionFailed()

    fun disconnected(country: String?)

    fun stats(
        connectionCount: Long,
        failedConnectionCount: Long,
        inboundBytes: Long,
        outboundBytes: Long,
        inboundUnit: String?,
        outboundUnit: String?,
        summaryInterval: Long,
    )

    fun natTypeUpdated(natType: String?)
}
