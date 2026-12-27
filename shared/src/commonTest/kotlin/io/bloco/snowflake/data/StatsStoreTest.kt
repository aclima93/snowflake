package io.bloco.snowflake.data

import io.bloco.snowflake.common.now
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.models.StatsInstant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.test.runTest
import kotlinx.datetime.DateTimeUnit
import kotlinx.datetime.LocalDate
import kotlinx.datetime.minus
import kotlin.test.Test
import kotlin.test.assertEquals

class StatsStoreTest {
    private val today = LocalDate.now()
    private val yesterday = today.minus(1, DateTimeUnit.DAY)
    private val saved = MutableStateFlow(emptyMap<LocalDate, DayStats>())
    private val store =
        StatsStore(
            updateStats = { saved.value += it.date to it },
            getLastDayStats = { saved.map { days -> days.values.maxByOrNull { it.date } } },
            getAllStats = { saved.map { days -> days.values.sortedBy { it.date } } },
        )

    @Test
    fun addsToToday() =
        runTest {
            store.incrementConnections()
            store.incrementInstant(StatsInstant(failedConnectionCount = 1, inboundBytes = 2, outboundBytes = 3))
            store.incrementInstant(StatsInstant(failedConnectionCount = 1, inboundBytes = 2, outboundBytes = 3))

            assertEquals(listOf(DayStats(today, 1, 2, 4, 6)), store.all().first())
        }

    @Test
    fun startsANewDayFromZero() =
        runTest {
            val previous = DayStats(yesterday, 5, 5, 5, 5)
            saved.value = mapOf(yesterday to previous)

            assertEquals(DayStats(today), store.today().first())
            store.incrementConnections()

            assertEquals(listOf(previous, DayStats(today, 1)), store.all().first())
        }
}
