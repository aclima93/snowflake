package io.bloco.snowflake

import io.bloco.snowflake.background.BackgroundScheduler
import io.bloco.snowflake.background.SnowflakeManager.State
import io.bloco.snowflake.background.SnowflakeProxy
import io.bloco.snowflake.background.SnowflakeProxyEvents
import io.bloco.snowflake.models.Capacity
import io.bloco.snowflake.models.SnowflakeConfig
import kotlinx.cinterop.ExperimentalForeignApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import platform.Foundation.NSFileManager
import platform.Foundation.NSTemporaryDirectory
import platform.Foundation.NSURL
import platform.Foundation.NSURLIsExcludedFromBackupKey
import platform.Foundation.NSUUID
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

@OptIn(ExperimentalForeignApi::class)
class DependenciesTest {
    private val directory = NSTemporaryDirectory() + NSUUID().UUIDString
    private val proxy = FakeProxy()
    private val dependencies = Dependencies(proxy, FakeBackgroundScheduler, directory, hasWidgets = true)

    @AfterTest
    fun deleteDirectory() {
        NSFileManager.defaultManager.removeItemAtPath(directory, null)
    }

    @Test
    fun runsTheProxyWithTheSavedSettingsAndSavesStatistics() =
        runBlocking {
            dependencies.appDataStore.setCapacity(Capacity.Specific(3))
            dependencies.snowflakeManager.start()
            assertEquals(3, proxy.config?.capacity?.value)

            proxy.events?.connected()
            assertEquals(State.Running(clientsConnected = 1), dependencies.snowflakeManager.state.value)
            assertEquals(
                1,
                dependencies.statsStore
                    .today()
                    .first { it.connections > 0 }
                    .connections,
            )

            val files = NSFileManager.defaultManager.contentsOfDirectoryAtPath(directory, null).orEmpty()
            assertTrue(files.containsAll(listOf("preferences.preferences_pb", "snowflake")), "$files")
            // Write-ahead logging, which keeps the file locked, would have these
            assertTrue(files.none { "$it".endsWith("-wal") || "$it".endsWith("-shm") }, "$files")
        }

    @Test
    fun includesDataInBackups() {
        val values = NSURL.fileURLWithPath(directory).resourceValuesForKeys(listOf(NSURLIsExcludedFromBackupKey), null)

        assertEquals(false, values?.get(NSURLIsExcludedFromBackupKey))
    }

    private class FakeProxy : SnowflakeProxy {
        override var isRunning = false
        var config: SnowflakeConfig? = null
        var events: SnowflakeProxyEvents? = null

        override fun start(
            config: SnowflakeConfig,
            events: SnowflakeProxyEvents,
        ) {
            isRunning = true
            this.config = config
            this.events = events
        }

        override fun stop() {
            isRunning = false
        }
    }
}

private object FakeBackgroundScheduler : BackgroundScheduler {
    override fun schedule(needsCharger: Boolean) = Unit

    override fun cancel() = Unit
}
