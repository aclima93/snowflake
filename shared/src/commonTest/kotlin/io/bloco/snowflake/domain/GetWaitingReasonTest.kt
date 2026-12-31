package io.bloco.snowflake.domain

import io.bloco.snowflake.background.SnowflakeManager.State
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.BatteryState
import io.bloco.snowflake.models.NetworkState
import io.bloco.snowflake.models.WaitingReason
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.seconds

class GetWaitingReasonTest {
    private val state = MutableStateFlow<State>(State.Stopped)
    private val config = MutableStateFlow(config(unmeteredOnly = true, chargingOnly = true))
    private val network = MutableStateFlow(NetworkState.Metered)
    private val battery = MutableStateFlow(BatteryState.NotCharging)
    private val reasons = mutableListOf<WaitingReason?>()

    // Every combination of settings, network and charger
    @Test
    fun onlyNamesWhatTheSettingsNeed() {
        val charging = BatteryState.Charging
        val notCharging = BatteryState.NotCharging
        for (network in listOf(NetworkState.None, NetworkState.Metered, NetworkState.NotMetered)) {
            for (battery in listOf(charging, notCharging)) {
                val isOffline = network == NetworkState.None
                val isMetered = network == NetworkState.Metered
                val internet = WaitingReason.Internet.takeIf { isOffline }
                val unmetered = internet ?: WaitingReason.UnmeteredNetwork.takeIf { isMetered }
                val charger = internet ?: WaitingReason.Charger.takeIf { battery == notCharging }
                val both =
                    if (isMetered && battery == notCharging) {
                        WaitingReason.ChargerAndUnmeteredNetwork
                    } else {
                        unmetered ?: charger
                    }

                assertEquals(internet, config().missing(network, battery))
                assertEquals(unmetered, config(unmeteredOnly = true).missing(network, battery))
                assertEquals(charger, config(chargingOnly = true).missing(network, battery))
                assertEquals(both, config(unmeteredOnly = true, chargingOnly = true).missing(network, battery))
            }
        }
    }

    @Test
    fun followsTheNetworkAndTheCharger() =
        runTest {
            collectReasons()
            battery.value = BatteryState.Charging
            runCurrent()
            network.value = NetworkState.None
            runCurrent()

            assertReasons(
                WaitingReason.ChargerAndUnmeteredNetwork,
                WaitingReason.UnmeteredNetwork,
                WaitingReason.Internet,
            )
        }

    @Test
    fun thereIsNoReasonWhileOffOrNotStopped() =
        runTest {
            config.value = config(isEnabled = false)
            collectReasons()
            state.value = State.Starting
            config.value = config(chargingOnly = true)
            runCurrent()
            state.value = State.Running(1)
            runCurrent()
            assertReasons(null)

            state.value = State.Stopped
            runCurrent()
            assertReasons(null, WaitingReason.Charger)
        }

    @Test
    fun saysNothingUntilTheNetworkAndTheChargerAreKnown() =
        runTest {
            network.value = NetworkState.Unknown
            battery.value = BatteryState.Unknown
            collectReasons()
            network.value = NetworkState.Metered
            runCurrent()
            assertReasons(null)

            battery.value = BatteryState.Charging
            runCurrent()
            assertReasons(null, WaitingReason.UnmeteredNetwork)
        }

    @Test
    fun namesTheSystemOnlyIfItTakesLong() =
        runTest {
            config.value = config(isEnabled = false)
            collectReasons()
            config.value = config()
            advanceTimeBy(1.seconds)
            state.value = State.Starting
            advanceTimeBy(10.seconds)
            assertReasons(null)

            state.value = State.Stopped
            advanceTimeBy(3.seconds)
            assertReasons(null, WaitingReason.System)
        }

    private fun TestScope.collectReasons() {
        GetWaitingReason({ state }, { config }, { network }, { battery })()
            .onEach { reasons += it }
            .launchIn(backgroundScope)
        runCurrent()
    }

    // The screen doesn't notice the same value twice
    private fun assertReasons(vararg expected: WaitingReason?) =
        assertEquals(
            expected.toList(),
            reasons.filterIndexed { i, reason -> i == 0 || reason != reasons[i - 1] },
        )

    private fun config(
        isEnabled: Boolean = true,
        unmeteredOnly: Boolean = false,
        chargingOnly: Boolean = false,
    ) = AppConfig(isEnabled, background = true, unmeteredOnly, chargingOnly)
}
