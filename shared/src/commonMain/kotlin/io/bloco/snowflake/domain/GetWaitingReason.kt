package io.bloco.snowflake.domain

import io.bloco.snowflake.background.SnowflakeManager
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.BatteryState
import io.bloco.snowflake.models.NetworkState
import io.bloco.snowflake.models.WaitingReason
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.transformLatest
import kotlin.time.Duration.Companion.seconds

class GetWaitingReason(
    private val getSnowflakeState: () -> Flow<SnowflakeManager.State>,
    private val getAppConfig: () -> Flow<AppConfig>,
    private val getNetworkState: () -> Flow<NetworkState>,
    private val getBatteryState: () -> Flow<BatteryState>,
) {
    // Null while Snowflake is off, or isn't waiting
    operator fun invoke(): Flow<WaitingReason?> =
        combine(
            getSnowflakeState(),
            getAppConfig(),
            getNetworkState(),
            getBatteryState(),
        ) { state, config, network, battery ->
            when {
                !config.isEnabled || state != SnowflakeManager.State.Stopped -> null

                // Not known yet
                network == NetworkState.Unknown || battery == BatteryState.Unknown -> null

                else -> config.missing(network, battery) ?: WaitingReason.System
            }
        }.distinctUntilChanged()
            .transformLatest {
                // The proxy usually starts sooner, and then the text would flash
                if (it == WaitingReason.System) delay(START_TIME)
                emit(it)
            }

    companion object {
        private val START_TIME = 2.seconds
    }
}

// What the settings need before the proxy can run. Android's WorkManager applies the same rules
internal fun AppConfig.missing(
    network: NetworkState,
    battery: BatteryState,
): WaitingReason? {
    val needsUnmetered = unmeteredOnly && network != NetworkState.NotMetered
    val needsCharger = chargingOnly && battery != BatteryState.Charging
    return when {
        network == NetworkState.None || network == NetworkState.Unknown -> WaitingReason.Internet
        needsUnmetered && needsCharger -> WaitingReason.ChargerAndUnmeteredNetwork
        needsUnmetered -> WaitingReason.UnmeteredNetwork
        needsCharger -> WaitingReason.Charger
        else -> null
    }
}
