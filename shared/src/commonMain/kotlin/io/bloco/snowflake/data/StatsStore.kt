package io.bloco.snowflake.data

import io.bloco.snowflake.common.now
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.models.StatsInstant
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.flatMapLatest
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.datetime.LocalDate

class StatsStore(
    val updateStats: suspend (DayStats) -> Unit,
    val getDayStats: (LocalDate) -> Flow<DayStats?>,
    val getAllStats: () -> Flow<List<DayStats>>,
    val getCurrentDate: () -> Flow<LocalDate>,
) {
    private val mutex = Mutex()

    fun today() = getCurrentDate().flatMapLatest(::day)

    fun all() = getAllStats()

    // We may not have an entry yet
    private fun day(date: LocalDate) = getDayStats(date).map { it ?: DayStats(date) }

    suspend fun incrementInstant(instant: StatsInstant) =
        mutex.withLock {
            val previousValue = day(LocalDate.now()).first()
            val newValue = previousValue.copy(
                failedConnections = previousValue.failedConnections + instant.failedConnectionCount,
                inboundBytes = previousValue.inboundBytes + instant.inboundBytes,
                outboundBytes = previousValue.outboundBytes + instant.outboundBytes,
            )
            updateStats(newValue)
        }

    suspend fun incrementConnections() =
        mutex.withLock {
            val previousValue = day(LocalDate.now()).first()
            val newValue = previousValue.copy(
                connections = previousValue.connections + 1,
            )
            updateStats(newValue)
        }
}
