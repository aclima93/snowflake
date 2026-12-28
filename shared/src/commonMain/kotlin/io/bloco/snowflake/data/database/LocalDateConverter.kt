package io.bloco.snowflake.data.database

import androidx.room.TypeConverter
import kotlinx.datetime.LocalDate

class LocalDateConverter {
    @TypeConverter
    fun toLocalDate(days: String): LocalDate = LocalDate.parse(days)

    @TypeConverter
    fun fromLocalDate(date: LocalDate): String = date.toString()
}
