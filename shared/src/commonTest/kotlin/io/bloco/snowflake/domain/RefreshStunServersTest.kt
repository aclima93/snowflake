package io.bloco.snowflake.domain

import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.time.Clock
import kotlin.time.Duration.Companion.days
import kotlin.time.Instant

class RefreshStunServersTest {
    private var savedServers: List<String>? = null
    private var savedDate: Instant? = null

    @Test
    fun savesServersTheFirstTime() =
        runTest {
            refresh(lastDate = null, fetched = listOf("stun:a"))

            assertEquals(listOf("stun:a"), savedServers)
            assertNotNull(savedDate)
        }

    @Test
    fun refreshesOnlyAfterTwoDays() =
        runTest {
            refresh(lastDate = Clock.System.now() - 1.days, fetched = listOf("stun:a"))
            assertNull(savedServers)

            refresh(lastDate = Clock.System.now() - 3.days, fetched = listOf("stun:a"))
            assertEquals(listOf("stun:a"), savedServers)
        }

    @Test
    fun keepsTheOldServersWhenFetchingFails() =
        runTest {
            refresh(lastDate = null, fetched = null)

            assertNull(savedServers)
            assertNull(savedDate)
        }

    private suspend fun refresh(
        lastDate: Instant?,
        fetched: List<String>?,
    ) = RefreshStunServers(
        fetchStunServers = { fetched },
        getStunServersDate = { flowOf(lastDate) },
        setStunServersDate = { savedDate = it },
        setStunServers = { savedServers = it },
    )()
}
