package io.bloco.snowflake

import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlin.test.Test
import kotlin.test.assertNotEquals
import kotlin.time.Duration.Companion.seconds

class GetNetworkStateTest {
    // The result depends on the computer that runs the test
    @Test
    fun reportsTheCurrentNetwork() =
        runBlocking {
            assertNotEquals(NetworkState.Unknown, withTimeout(10.seconds) { getNetworkState().first() })
        }
}
