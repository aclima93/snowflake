package io.bloco.snowflake.ui.stats

import io.bloco.snowflake.common.now
import io.bloco.snowflake.models.DayStats
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import kotlinx.datetime.DateTimeUnit
import kotlinx.datetime.LocalDate
import kotlinx.datetime.minus
import kotlinx.datetime.plus
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals

class StatsViewModelTest {
    private val today = LocalDate.now()
    private val thisMonth = LocalDate(today.year, today.month, 1)

    @BeforeTest
    fun setMain() = Dispatchers.setMain(UnconfinedTestDispatcher())

    @AfterTest
    fun resetMain() = Dispatchers.resetMain()

    @Test
    fun fillsMissingDaysSinceTheFirstOne() {
        val first = DayStats(today.minus(2, DateTimeUnit.DAY), 1)
        val state = state(first)

        assertEquals(listOf(DayStats(today), DayStats(today.minus(1, DateTimeUnit.DAY)), first), state.days)
        assertEquals(first, state.total)
    }

    @Test
    fun showsAtMostFiveDays() {
        val days = state(DayStats(today.minus(30, DateTimeUnit.DAY), 1)).days

        assertEquals((0..4).map { today.minus(it, DateTimeUnit.DAY) }, days.map { it.date })
    }

    @Test
    fun groupsByMonthAndKeepsTheLastSix() {
        val sixMonthsAgo = thisMonth.minus(6, DateTimeUnit.MONTH)
        val state =
            state(
                DayStats(sixMonthsAgo.minus(1, DateTimeUnit.DAY), 100),
                DayStats(sixMonthsAgo, 1, 1, 1, 1),
                DayStats(LocalDate(sixMonthsAgo.year, sixMonthsAgo.month, 2), 2, 2, 2, 2),
                DayStats(thisMonth, 4),
            )

        assertEquals(listOf(DayStats(thisMonth, 4), DayStats(sixMonthsAgo, 3, 3, 3, 3)), state.months)
    }

    @Test
    fun groupsByYear() {
        val state =
            state(
                DayStats(LocalDate(2020, 3, 5), 1),
                DayStats(LocalDate(2020, 12, 31), 2),
                DayStats(LocalDate(2021, 1, 1), 4),
            )

        assertEquals(listOf(DayStats(LocalDate(2021, 1, 1), 4), DayStats(LocalDate(2020, 1, 1), 3)), state.years)
        assertEquals(7, state.total?.connections)
    }

    @Test
    fun addsTheNewDayAtMidnight() {
        val date = MutableStateFlow(today)
        val viewModel = StatsViewModel({ flowOf(listOf(DayStats(today, 1))) }, { date })
        assertEquals(listOf(DayStats(today, 1)), viewModel.state.value.days)

        val tomorrow = today.plus(1, DateTimeUnit.DAY)
        date.value = tomorrow
        assertEquals(listOf(DayStats(tomorrow), DayStats(today, 1)), viewModel.state.value.days)
    }

    private fun state(vararg stats: DayStats) = StatsViewModel({ flowOf(stats.toList()) }, { flowOf(today) }).state.value
}
