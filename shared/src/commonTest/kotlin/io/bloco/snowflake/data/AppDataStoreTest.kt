package io.bloco.snowflake.data

import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.Capacity
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.job
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runTest
import okio.FileSystem
import okio.SYSTEM
import kotlin.random.Random
import kotlin.random.nextULong
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.time.Instant

class AppDataStoreTest {
    private val file = FileSystem.SYSTEM_TEMPORARY_DIRECTORY / "test-${Random.nextULong()}.preferences_pb"

    @AfterTest
    fun deleteFile() = FileSystem.SYSTEM.delete(file)

    @Test
    fun defaults() =
        runTest {
            val store = store()

            assertEquals(
                AppConfig(isEnabled = false, background = true, unmeteredOnly = true, chargingOnly = false),
                store.appConfig.first(),
            )
            assertEquals(1, store.capacity.first().value)
            assertNull(store.stunServers.first())
            assertNull(store.stunServersDate.first())
        }

    @Test
    fun savesEveryPreference() =
        runTest {
            val scope = CoroutineScope(coroutineContext + Job())
            val store = store(scope)
            store.setSnowflakeEnabled(true)
            store.setBackground(false)
            store.setUnmeteredOnly(false)
            store.setChargingOnly(true)
            store.setCapacity(Capacity.Unlimited)
            store.setStunServers(listOf("stun:a", "stun:b"))
            store.setStunServersDate(Instant.fromEpochSeconds(1_000))
            // Only one store can use the file at a time
            scope.coroutineContext.job.cancelAndJoin()

            val reopened = store()
            assertEquals(
                AppConfig(isEnabled = true, background = false, unmeteredOnly = false, chargingOnly = true),
                reopened.appConfig.first(),
            )
            assertEquals(Capacity.Unlimited, reopened.capacity.first())
            assertEquals(setOf("stun:a", "stun:b"), reopened.stunServers.first()?.toSet())
            assertEquals(Instant.fromEpochSeconds(1_000), reopened.stunServersDate.first())
        }

    @Test
    fun clear() =
        runTest {
            val store = store()
            store.setSnowflakeEnabled(true)

            store.clear()

            assertEquals(false, store.appConfig.first().isEnabled)
        }

    private fun TestScope.store(scope: CoroutineScope = backgroundScope): AppDataStore {
        val dataStore = PreferenceDataStoreFactory.createWithPath(scope = scope) { file }
        return AppDataStore { dataStore }
    }
}
