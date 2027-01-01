package io.bloco.snowflake.background

import io.bloco.snowflake.background.SnowflakeManager.State
import io.bloco.snowflake.models.Capacity
import io.bloco.snowflake.models.SnowflakeConfig
import io.bloco.snowflake.models.StatsInstant
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.testTimeSource
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue
import kotlin.time.Duration.Companion.seconds

class SnowflakeManagerTest {
    private val proxy = FakeProxy()
    private val config = SnowflakeConfig(Capacity.Specific(2))
    private val savedStats = mutableListOf<StatsInstant>()
    private var savedConnections = 0

    @Test
    fun startsAndStopsTheProxy() =
        runTest {
            val manager = manager()
            assertEquals(State.Stopped, manager.state.value)

            manager.start()
            assertEquals(State.Running(), manager.state.value)
            assertEquals(config, proxy.config)

            manager.stop()
            assertEquals(State.Stopped, manager.state.value)
            assertFalse(proxy.isRunning)
        }

    @Test
    fun waitsThirtySecondsBeforeStartingAgain() =
        runTest {
            val manager = manager()
            manager.start()
            manager.stop()

            launch { manager.start() }
            advanceTimeBy(29.seconds)
            assertEquals(State.Starting, manager.state.value)
            assertFalse(proxy.isRunning)

            advanceTimeBy(1.seconds)
            runCurrent()
            assertEquals(State.Running(), manager.state.value)
            assertTrue(proxy.isRunning)
        }

    @Test
    fun theRestartDelayOnlyAppliesOnceTheProxyHasRun() =
        runTest {
            val manager = manager()
            manager.start(restartDelay = 5.seconds)
            assertTrue(proxy.isRunning)
            assertEquals(0, testScheduler.currentTime)
            manager.stop()
            advanceTimeBy(60.seconds)

            launch { manager.start(restartDelay = 5.seconds) }
            advanceTimeBy(4.seconds)
            assertEquals(State.Starting, manager.state.value)
            assertFalse(proxy.isRunning)

            advanceTimeBy(1.seconds)
            runCurrent()
            assertTrue(proxy.isRunning)
        }

    @Test
    fun updatesWhatItNeedsBeforeEachStart() =
        runTest {
            val wasRunning = mutableListOf<Boolean>()
            val manager = manager(beforeStart = { wasRunning += proxy.isRunning })
            assertEquals(emptyList(), wasRunning.toList())

            manager.start()
            assertEquals(listOf(false), wasRunning.toList())
            assertTrue(proxy.isRunning)
        }

    @Test
    fun startsWithoutTheUpdateWhenItFailsOrIsSlow() =
        runTest {
            manager(beforeStart = { error("No network") }).start()
            assertTrue(proxy.isRunning)
            proxy.stop()

            launch { manager(beforeStart = { awaitCancellation() }).start() }
            advanceTimeBy(5.seconds)
            assertFalse(proxy.isRunning)
            runCurrent()
            assertTrue(proxy.isRunning)
        }

    @Test
    fun staysStoppedWhenStoppedDuringTheUpdate() =
        runTest {
            val manager = manager(beforeStart = { awaitCancellation() })
            launch { manager.start() }
            runCurrent()
            assertEquals(State.Starting, manager.state.value)

            manager.stop()
            advanceTimeBy(10.seconds)
            assertEquals(State.Stopped, manager.state.value)
            assertFalse(proxy.isRunning)
        }

    @Test
    fun staysStoppedWhenStoppedWhileWaiting() =
        runTest {
            val manager = manager()
            manager.start()
            manager.stop()

            launch { manager.start() }
            runCurrent()
            manager.stop()
            advanceTimeBy(60.seconds)

            assertEquals(State.Stopped, manager.state.value)
            assertFalse(proxy.isRunning)
        }

    @Test
    fun isStoppedAfterAStartThatFailsAndCanStartAgain() =
        runTest {
            val manager = manager()
            proxy.error = IllegalStateException("No proxy")
            assertFailsWith<IllegalStateException> { manager.start() }
            assertEquals(State.Stopped, manager.state.value)

            proxy.error = null
            manager.start()
            assertEquals(State.Running(), manager.state.value)
        }

    @Test
    fun keepsRunningWhenStatisticsCanNotBeSaved() =
        runTest {
            val manager = manager(save = { error("The disk is full") })
            manager.start()

            proxy.events.connected()
            proxy.events.stats(1, 2, 3, 4, "KB", "MB", 10)
            runCurrent()

            assertEquals(State.Running(clientsConnected = 1), manager.state.value)
        }

    @Test
    fun countsClients() =
        runTest {
            val manager = manager()
            manager.start()

            proxy.events.connected()
            proxy.events.connected()
            proxy.events.disconnected("pt")
            assertEquals(State.Running(clientsConnected = 1), manager.state.value)
            assertEquals(2, savedConnections)

            proxy.events.disconnected(null)
            proxy.events.disconnected(null)
            assertEquals(State.Running(clientsConnected = 0), manager.state.value)
        }

    @Test
    fun savesTrafficInBytesAndIgnoresEmptyReports() =
        runTest {
            manager().start()

            proxy.events.stats(1, 2, 3, 4, "KB", "MB", 10)
            proxy.events.stats(0, 0, 0, 0, "KB", "KB", 10)
            proxy.events.stats(1, 2, 3, 4, "KB", "MB", 0)

            assertEquals(listOf(StatsInstant(2, 3_000, 4_000_000)), savedStats.toList())
        }

    private fun TestScope.manager(
        beforeStart: suspend () -> Unit = {},
        save: () -> Unit = {},
    ) = SnowflakeManager(
        snowflakeProxyProvider = { proxy },
        backgroundContext = UnconfinedTestDispatcher(testScheduler),
        getSnowflakeConfig = { flowOf(config) },
        storeStatsInstant = {
            save()
            savedStats += it
        },
        storeClientConnection = {
            save()
            savedConnections++
        },
        beforeStart = beforeStart,
        timeSource = testTimeSource,
    )

    private class FakeProxy : SnowflakeProxy {
        override var isRunning = false
        var error: Exception? = null
        var config: SnowflakeConfig? = null
        lateinit var events: SnowflakeProxyEvents

        override fun start(
            config: SnowflakeConfig,
            events: SnowflakeProxyEvents,
        ) {
            error?.let { throw it }
            isRunning = true
            this.config = config
            this.events = events
        }

        override fun stop() {
            isRunning = false
        }
    }
}
