package io.bloco.snowflake.common

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.datetime.LocalDate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.minutes
import kotlin.time.Duration.Companion.seconds

class CurrentDateTest {
    private val first = LocalDate(2026, 12, 31)
    private val second = LocalDate(2027, 1, 1)

    @Test
    fun followsTheDayAndChecksAtOnceAfterWakingUp() =
        runTest {
            var now = first
            val isAppOpen = MutableStateFlow(true)
            val dates = mutableListOf<LocalDate>()
            backgroundScope.launch { currentDate(isAppOpen) { now }.collect { dates += it } }
            advanceTimeBy(10.minutes)
            assertEquals(listOf(first), dates.toList())

            now = second
            advanceTimeBy(61.seconds)
            assertEquals(listOf(first, second), dates.toList())

            now = first
            isAppOpen.value = false
            runCurrent()
            assertEquals(listOf(first, second, first), dates.toList())
        }
}
