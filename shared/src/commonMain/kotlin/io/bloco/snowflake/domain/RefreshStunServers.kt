package io.bloco.snowflake.domain

import io.bloco.snowflake.common.logInfo
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlin.time.Clock
import kotlin.time.Duration.Companion.days
import kotlin.time.Instant

class RefreshStunServers(
    private val fetchStunServers: suspend () -> List<String>?,
    private val getStunServersDate: () -> Flow<Instant?>,
    private val setStunServersDate: suspend (Instant) -> Unit,
    private val setStunServers: suspend (List<String>) -> Unit,
) {
    suspend operator fun invoke() {
        val now = Clock.System.now()
        val lastDate = getStunServersDate().first()

        if (lastDate != null && now - lastDate < UPDATE_THRESHOLD) {
            logInfo(TAG, "STUN servers up-to-date")
            return
        }

        setStunServers(fetchStunServers() ?: return)
        setStunServersDate(now)
        logInfo(TAG, "STUN servers refreshed")
    }

    companion object {
        private const val TAG = "RefreshStunServers"
        private val UPDATE_THRESHOLD = 2.days
    }
}
