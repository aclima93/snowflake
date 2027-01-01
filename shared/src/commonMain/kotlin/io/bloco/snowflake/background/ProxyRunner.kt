package io.bloco.snowflake.background

import io.bloco.snowflake.common.logError
import io.bloco.snowflake.domain.missing
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.BatteryState
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlin.coroutines.cancellation.CancellationException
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
    private val _batteryState = MutableStateFlow(BatteryState.Unknown)
    val batteryState get() = _batteryState.asStateFlow()

    private val isAppOpen = MutableStateFlow(false)
    internal val appOpenings: Flow<Boolean> get() = isAppOpen
    private val isInBackgroundRun = MutableStateFlow(false)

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
        _batteryState.value = if (value) BatteryState.Charging else BatteryState.NotCharging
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
                batteryState,
            ) { config, network, isAppOpen, isInBackgroundRun, battery ->
                config.isEnabled &&
                    (isAppOpen || (isInBackgroundRun && config.background)) &&
                    config.missing(network, battery) == null
            }.distinctUntilChanged()
                .collectLatest {
                    if (it) {
                        startOrTryAgain()
                    } else {
                        stop()
                        isActive.value = false
                    }
                }
        }

    // An error must not end run(), because then nothing would start or stop the proxy until the app is closed
    private suspend fun startOrTryAgain() {
        while (true) {
            isActive.value = true
            try {
                return start(remainingWakeUpPause())
            } catch (e: CancellationException) {
                throw e
            } catch (t: Throwable) {
                logError(TAG, "The proxy didn't start", t)
            }
            isActive.value = false
            delay(RETRY_DELAY)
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

    companion object {
        private const val TAG = "ProxyRunner"
        private val START_TIMEOUT = 10.seconds
        private val RETRY_DELAY = 30.seconds
        private val WAKE_UP_PAUSE = 5.seconds
    }
}
