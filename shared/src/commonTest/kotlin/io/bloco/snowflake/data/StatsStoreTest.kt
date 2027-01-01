package io.bloco.snowflake.data

import io.bloco.snowflake.common.now
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.models.StatsInstant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.datetime.DateTimeUnit
import kotlinx.datetime.LocalDate
import kotlinx.datetime.minus
import kotlinx.datetime.plus
import kotlin.test.Test
import kotlin.test.assertEquals

class StatsStoreTest {
    private val today = LocalDate.now()
    private val yesterday = today.minus(1, DateTimeUnit.DAY)
    private val currentDate = MutableStateFlow(today)
    private val saved = MutableStateFlow(emptyMap<LocalDate, DayStats>())
    private val store =
        StatsStore(
            updateStats = { saved.value += it.date to it },
            getDayStats = { date -> saved.map { it[date] } },
            getAllStats = { saved.map { days -> days.values.sortedBy { it.date } } },
            getCurrentDate = { currentDate },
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

    @Test
    fun todayFollowsTheDate() =
        runTest {
            val previous = DayStats(yesterday, 5, 5, 5, 5)
            saved.value = mapOf(yesterday to previous)
            currentDate.value = yesterday
            val shown = mutableListOf<DayStats>()
            backgroundScope.launch { store.today().collect { shown += it } }
            runCurrent()

            currentDate.value = today
            runCurrent()

            assertEquals(listOf(previous, DayStats(today)), shown.toList())
        }

    // After flying west, or correcting a clock that was ahead
    @Test
    fun aLaterDayDoesNotReplaceToday() =
        runTest {
            val tomorrow = DayStats(today.plus(1, DateTimeUnit.DAY), 7)
            saved.value = mapOf(today to DayStats(today, 50), tomorrow.date to tomorrow)

            store.incrementConnections()

            assertEquals(DayStats(today, 51), store.today().first())
            assertEquals(listOf(DayStats(today, 51), tomorrow), store.all().first())
        }
}
