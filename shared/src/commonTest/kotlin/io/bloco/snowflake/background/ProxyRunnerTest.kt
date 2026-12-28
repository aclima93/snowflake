package io.bloco.snowflake.background

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals

class ProxyRunnerTest {
    private val config = MutableStateFlow(config(isEnabled = true))
    private val network = MutableStateFlow(NetworkState.NotMetered)
    private val calls = mutableListOf<String>()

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

    private fun TestScope.runner(start: suspend () -> Unit = { calls += "start" }): ProxyRunner {
        val runner =
            ProxyRunner(
                getAppConfig = { config },
                getNetworkState = { network },
                start = start,
                stop = { calls += "stop" },
            )
        backgroundScope.launch { runner.run() }
        return runner
    }

    private fun TestScope.assertCalls(vararg expected: String) {
        runCurrent()
        assertEquals(expected.toList(), calls)
        calls.clear()
    }

    private fun config(
        isEnabled: Boolean,
        unmeteredOnly: Boolean = true,
    ) = AppConfig(isEnabled, background = true, unmeteredOnly = unmeteredOnly, chargingOnly = false)
}
