package io.bloco.snowflake.background

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.testTimeSource
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlin.time.Duration
import kotlin.time.Duration.Companion.seconds

class ProxyRunnerTest {
    private val config = MutableStateFlow(config(isEnabled = true))
    private val network = MutableStateFlow(NetworkState.NotMetered)
    private val calls = mutableListOf<String>()
    private val requests = mutableListOf<String>()

    @Test
    fun runsOnlyWhileTheAppIsOpen() =
        runTest {
            val runner = runner()
            assertCalls("stop")

            runner.setAppOpen(true)
            assertCalls("start")

            runner.setAppOpen(false)
            assertCalls("stop")
        }

    @Test
    fun followsTheEnabledSetting() =
        runTest {
            config.value = config(isEnabled = false)
            runner().setAppOpen(true)
            assertCalls("stop")

            config.value = config(isEnabled = true)
            assertCalls("start")

            config.value = config(isEnabled = false)
            assertCalls("stop")
        }

    @Test
    fun stopsOnAMeteredNetworkUnlessAllowed() =
        runTest {
            runner().setAppOpen(true)
            assertCalls("start")

            network.value = NetworkState.Metered
            assertCalls("stop")

            config.value = config(isEnabled = true, unmeteredOnly = false)
            assertCalls("start")

            network.value = NetworkState.None
            assertCalls("stop")
        }

    @Test
    fun ignoresChangesThatDoNotMatter() =
        runTest {
            runner().setAppOpen(true)
            assertCalls("start")

            config.value = config(isEnabled = true, unmeteredOnly = false)
            network.value = NetworkState.Metered
            assertCalls()
        }

    @Test
    fun leavingTheAppCancelsAStartThatIsStillWaiting() =
        runTest {
            val runner = runner(start = {
                calls += "start"
                try {
                    awaitCancellation()
                } finally {
                    calls += "cancelled"
                }
            })
            runner.setAppOpen(true)
            assertCalls("start")

            runner.setAppOpen(false)
            assertCalls("cancelled", "stop")
        }

    @Test
    fun chargingOnlyAlsoAppliesWhileTheAppIsOpen() =
        runTest {
            config.value = config(chargingOnly = true)
            val runner = runner()
            runner.setAppOpen(true)
            assertCalls("stop")

            runner.setCharging(true)
            assertCalls("start")

            runner.setCharging(false)
            assertCalls("stop")
        }

    @Test
    fun asksForBackgroundRunsWhileBothSettingsAreOn() =
        runTest {
            runner()
            assertEquals(listOf("schedule"), requests())

            config.value = config(chargingOnly = true)
            assertEquals(listOf("schedule charging"), requests())

            config.value = config(background = false)
            assertEquals(listOf("cancel"), requests())

            config.value = config(isEnabled = false)
            assertEquals(listOf("cancel"), requests())
        }

    @Test
    fun aBackgroundRunAsksForTheNextOneAndEndsWithTheRules() =
        runTest {
            val runner = runner()
            assertCalls("stop")
            requests()

            val run = launch { runner.runInBackground() }
            assertCalls("start")
            assertEquals(listOf("schedule"), requests())
            assertTrue(run.isActive)

            network.value = NetworkState.Metered
            assertCalls("stop")
            assertTrue(run.isCompleted)

            network.value = NetworkState.NotMetered
            assertCalls()
        }

    @Test
    fun aCancelledBackgroundRunEndsOnlyAfterTheProxyStops() =
        runTest {
            var canStop = CompletableDeferred(Unit)
            val runner = runner(stop = {
                canStop.await()
                calls += "stop"
            })
            assertCalls("stop")

            val run = launch { runner.runInBackground() }
            assertCalls("start")

            canStop = CompletableDeferred()
            run.cancel()
            assertCalls()
            assertFalse(run.isCompleted)

            canStop.complete(Unit)
            assertCalls("stop")
            assertTrue(run.isCompleted)
        }

    @Test
    fun aBackgroundRunGivesUpWhenTheRulesNeverAllowIt() =
        runTest {
            network.value = NetworkState.None
            val runner = runner()
            assertCalls("stop")

            runner.runInBackground()
            assertCalls()
        }

    @Test
    fun openingTheAppDuringABackgroundRunKeepsTheProxyRunning() =
        runTest {
            val runner = runner()
            assertCalls("stop")
            val run = launch { runner.runInBackground() }
            assertCalls("start")

            runner.setAppOpen(true)
            run.cancel()
            assertCalls()
            assertTrue(run.isCompleted)

            runner.setAppOpen(false)
            assertCalls("stop")
        }

    @Test
    fun theProxyMayOnlyRestartFiveSecondsAfterTheAppWakesUp() =
        runTest {
            val delays = mutableListOf<Duration>()
            val runner = runner(start = { delays += it })
            runCurrent()

            runner.setAppOpen(true)
            runCurrent()
            runner.setAppOpen(false)
            runCurrent()
            advanceTimeBy(60.seconds)
            val run = launch { runner.runInBackground() }
            runCurrent()
            assertEquals(listOf(5.seconds, 5.seconds), delays.toList())
            delays.clear()

            // The app has been awake for a while
            advanceTimeBy(2.seconds)
            network.value = NetworkState.None
            runCurrent()
            assertTrue(run.isCompleted)
            runner.setAppOpen(true)
            advanceTimeBy(2.seconds)
            network.value = NetworkState.NotMetered
            runCurrent()
            config.value = config(isEnabled = false)
            runCurrent()
            advanceTimeBy(60.seconds)
            config.value = config(isEnabled = true)
            runCurrent()
            assertEquals(listOf(3.seconds, 0.seconds), delays.toList())
        }

    @Test
    fun triesAgainAfterAStartThatFails() =
        runTest {
            var fails = true
            val runner = runner(start = {
                calls += "start"
                if (fails) error("No proxy")
            })
            runner.setAppOpen(true)
            assertCalls("start")

            advanceTimeBy(30.seconds)
            assertCalls("start")

            fails = false
            advanceTimeBy(30.seconds)
            assertCalls("start")
            advanceTimeBy(60.seconds)
            assertCalls()

            runner.setAppOpen(false)
            assertCalls("stop")
        }

    @Test
    fun aBackgroundRunEndsWhenTheProxyDoesNotStart() =
        runTest {
            val runner = runner(start = {
                calls += "start"
                error("No proxy")
            })
            assertCalls("stop")

            // In this scope a run that never ends makes the test fail instead of hang
            val run = backgroundScope.launch { runner.runInBackground() }
            advanceTimeBy(11.seconds)
            assertTrue(run.isCompleted)
            assertCalls("start", "stop")
        }

    private fun TestScope.runner(
        start: suspend (Duration) -> Unit = { calls += "start" },
        stop: suspend () -> Unit = { calls += "stop" },
    ): ProxyRunner {
        val runner =
            ProxyRunner(
                getAppConfig = { config },
                getNetworkState = { network },
                start = start,
                stop = stop,
                scheduler =
                    object : BackgroundScheduler {
                        override fun schedule(needsCharger: Boolean) {
                            requests += if (needsCharger) "schedule charging" else "schedule"
                        }

                        override fun cancel() {
                            requests += "cancel"
                        }
                    },
                timeSource = testTimeSource,
            )
        backgroundScope.launch { runner.run() }
        return runner
    }

    private fun TestScope.assertCalls(vararg expected: String) {
        runCurrent()
        assertEquals(expected.toList(), calls)
        calls.clear()
    }

    private fun TestScope.requests(): List<String> {
        runCurrent()
        return requests.toList().also { requests.clear() }
    }

    private fun config(
        isEnabled: Boolean = true,
        background: Boolean = true,
        unmeteredOnly: Boolean = true,
        chargingOnly: Boolean = false,
    ) = AppConfig(isEnabled, background, unmeteredOnly, chargingOnly)
}
