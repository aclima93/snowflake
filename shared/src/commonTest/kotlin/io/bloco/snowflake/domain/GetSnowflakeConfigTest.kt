package io.bloco.snowflake.domain

import io.bloco.snowflake.models.Capacity
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class GetSnowflakeConfigTest {
    @Test
    fun usesTheSavedServers() =
        runTest {
            val config = GetSnowflakeConfig({ flowOf(Capacity.Specific(3)) }, { flowOf(listOf("stun:saved")) })().first()

            assertEquals(3, config.capacity.value)
            assertEquals("stun:saved", config.stunServer)
        }

    @Test
    fun usesADefaultServerWhenNoneAreSaved() =
        runTest {
            listOf<List<String>?>(null, emptyList()).forEach { servers ->
                val config = GetSnowflakeConfig({ flowOf(Capacity.Unlimited) }, { flowOf(servers) })().first()

                assertTrue(config.stunServer.startsWith("stun:"))
            }
        }
}
