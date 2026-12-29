package io.bloco.snowflake.ui.stats

import io.bloco.snowflake.models.DayStats

// The state of StatsViewModel for Swift, which can't see what is in an ImmutableList
class StatsTable(
    val days: List<DayStats>,
    val months: List<DayStats>,
    val years: List<DayStats>,
    val total: DayStats?,
) {
    constructor(state: StatsViewModel.State) : this(state.days, state.months, state.years, state.total)
}
