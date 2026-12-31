package io.bloco.snowflake.ui.stats

import androidx.compose.runtime.Immutable
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.models.sum
import kotlinx.collections.immutable.ImmutableList
import kotlinx.collections.immutable.persistentListOf
import kotlinx.collections.immutable.toPersistentList
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.datetime.DateTimeUnit
import kotlinx.datetime.LocalDate
import kotlinx.datetime.minus

class StatsViewModel(
    getAllStats: () -> Flow<List<DayStats>>,
    getCurrentDate: () -> Flow<LocalDate>,
) : ViewModel() {
    private val _state = MutableStateFlow(State())
    val state = _state.asStateFlow()

    init {
        combine(getAllStats(), getCurrentDate(), ::buildState)
            .onEach { _state.value = it }
            .launchIn(viewModelScope)
    }

    private fun buildState(
        stats: List<DayStats>,
        today: LocalDate,
    ): State {
        val firstDate = stats.firstOrNull()?.date ?: today
        val days = (0.until(LAST_N_DAYS))
            .map { today.minus(it, DateTimeUnit.DAY) }
            .filter { it >= firstDate }
            .map { day -> stats.firstOrNull { it.date == day } ?: DayStats(date = day) }
            .toPersistentList()
        val months = stats
            .filter { it.date >= today.firstOfMonth().minus(LAST_N_MONTHS, DateTimeUnit.MONTH) }
            .groupBy { it.date.firstOfMonth() }
            .map { (month, stats) ->
                (stats.sum() ?: DayStats()).copy(date = month)
            }.sortedByDescending { it.date }
            .toPersistentList()
        val years = stats
            .groupBy { LocalDate(it.date.year, 1, 1) }
            .map { (year, stats) ->
                (stats.sum() ?: DayStats()).copy(date = year)
            }.sortedByDescending { it.date }
            .toPersistentList()
        return State(
            days = days,
            months = months,
            years = years,
            total = stats.sum() ?: DayStats(),
        )
    }

    private fun LocalDate.firstOfMonth() = LocalDate(year, month, 1)

    @Immutable
    data class State(
        val days: ImmutableList<DayStats> = persistentListOf(),
        val months: ImmutableList<DayStats> = persistentListOf(),
        val years: ImmutableList<DayStats> = persistentListOf(),
        val total: DayStats? = null,
    )

    companion object {
        private const val LAST_N_DAYS = 5L
        private const val LAST_N_MONTHS = 6L
    }
}
