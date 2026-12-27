package io.bloco.snowflake.data.database

import kotlinx.datetime.LocalDate
import kotlin.test.Test
import kotlin.test.assertEquals

class LocalDateConverterTest {
    private val converter = LocalDateConverter()

    // Existing Android databases already hold dates in this format
    @Test
    fun usesTheIsoFormat() {
        val date = LocalDate(2026, 1, 5)

        assertEquals("2026-01-05", converter.fromLocalDate(date))
        assertEquals(date, converter.toLocalDate("2026-01-05"))
    }
}
