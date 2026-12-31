package io.bloco.snowflake.background

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlin.time.ComparableTimeMark
import kotlin.time.Duration
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TimeSource

// Starts and stops the proxy on platforms without WorkManager, which applies the same rules on Android
class ProxyRunner(
    private val getAppConfig: () -> Flow<AppConfig>,
    private val getNetworkState: () -> Flow<NetworkState>,
    private val start: suspend (restartDelay: Duration) -> Unit,
    private val stop: suspend () -> Unit,
    private val scheduler: BackgroundScheduler,
    private val timeSource: TimeSource.WithComparableMarks = TimeSource.Monotonic,
) {
    private val isAppOpen = MutableStateFlow(false)
    private val isInBackgroundRun = MutableStateFlow(false)
    private val isCharging = MutableStateFlow(false)

    // True from before the proxy starts until after it stops
    private val isActive = MutableStateFlow(false)

    // iOS freezes the app while it is closed. Work that the proxy had left then ends when the app wakes up, and can
    // crash a proxy that has just started again
    private var wokeUpAt: ComparableTimeMark? = null

    fun setAppOpen(value: Boolean) {
        if (value && !isAppOpen.value) wokeUpAt = timeSource.markNow()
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
                        start(remainingWakeUpPause())
                    } else {
                        stop()
                        isActive.value = false
                    }
                }
        }

    // Needs run() to be running too. Returns once the rules no longer allow the proxy and it has stopped.
    // Cancel it to end the run early
    suspend fun runInBackground() {
        wokeUpAt = timeSource.markNow()

        // The system forgets a request once it starts the run
        schedule()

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

    // run() already does it for every change. This is for who has to know that it was done
    suspend fun schedule() = schedule(getAppConfig().first())

    private fun schedule(config: AppConfig) =
        if (config.isEnabled && config.background) {
            scheduler.schedule(needsCharger = config.chargingOnly)
        } else {
            scheduler.cancel()
        }

    private fun remainingWakeUpPause(): Duration {
        val elapsed = wokeUpAt?.elapsedNow() ?: return Duration.ZERO
        return (WAKE_UP_PAUSE - elapsed).coerceAtLeast(Duration.ZERO)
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
