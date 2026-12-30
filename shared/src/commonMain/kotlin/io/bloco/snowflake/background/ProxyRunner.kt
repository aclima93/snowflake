package io.bloco.snowflake.background

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlin.time.Duration.Companion.seconds

// Starts and stops the proxy on platforms without WorkManager, which applies the same rules on Android
class ProxyRunner(
    private val getAppConfig: () -> Flow<AppConfig>,
    private val getNetworkState: () -> Flow<NetworkState>,
    private val start: suspend () -> Unit,
    private val stop: suspend () -> Unit,
    private val scheduler: BackgroundScheduler,
) {
    private val isAppOpen = MutableStateFlow(false)
    private val isInBackgroundRun = MutableStateFlow(false)
    private val isCharging = MutableStateFlow(false)

    // True from before the proxy starts until after it stops
    private val isActive = MutableStateFlow(false)

    fun setAppOpen(value: Boolean) {
        isAppOpen.value = value
    }

    fun setCharging(value: Boolean) {
        isCharging.value = value
    }

    // Runs until cancelled
    suspend fun run() =
        coroutineScope {
            launch { getAppConfig().distinctUntilChanged().collect(::schedule) }

            combine(
                getAppConfig(),
                getNetworkState(),
                isAppOpen,
                isInBackgroundRun,
                isCharging,
            ) { config, network, isAppOpen, isInBackgroundRun, isCharging ->
                config.isEnabled &&
                    (isAppOpen || (isInBackgroundRun && config.background)) &&
                    config.allows(network) &&
                    (isCharging || !config.chargingOnly)
            }.distinctUntilChanged()
                .collectLatest {
                    if (it) {
                        isActive.value = true
                        start()
                    } else {
                        stop()
                        isActive.value = false
                    }
                }
        }

    // Needs run() to be running too. Returns once the rules no longer allow the proxy and it has stopped.
    // Cancel it to end the run early
    suspend fun runInBackground() {
        // The system forgets a request once it starts the run
        schedule(getAppConfig().first())

        // iOS freezes the app right after each run. Work that the proxy had left then ends when the app wakes up, and can
        // crash a proxy that has just started
        delay(WAKE_UP_PAUSE)

        isInBackgroundRun.value = true
        try {
            withTimeoutOrNull(START_TIMEOUT) { isActive.first { it } } ?: return
            isActive.first { !it }
        } finally {
            isInBackgroundRun.value = false
            withContext(NonCancellable) {
                combine(isActive, isAppOpen) { isActive, isAppOpen -> !isActive || isAppOpen }.first { it }
            }
        }
    }

    private fun schedule(config: AppConfig) =
        if (config.isEnabled && config.background) {
            scheduler.schedule(needsCharger = config.chargingOnly)
        } else {
            scheduler.cancel()
        }

    private fun AppConfig.allows(network: NetworkState) =
        when (network) {
            NetworkState.NotMetered -> true
            NetworkState.Metered -> !unmeteredOnly
            NetworkState.None, NetworkState.Unknown -> false
        }

    companion object {
        private val START_TIMEOUT = 10.seconds
        private val WAKE_UP_PAUSE = 5.seconds
    }
}
