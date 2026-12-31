package io.bloco.snowflake.data.database

import androidx.room.Dao
import androidx.room.Query
import androidx.room.Upsert
import io.bloco.snowflake.models.DayStats
import kotlinx.coroutines.flow.Flow
import kotlinx.datetime.LocalDate

@Dao
interface StatsDao {
    @Upsert
    suspend fun insertOrUpdate(dayStats: DayStats)

    @Query("SELECT * FROM day_stats WHERE date = :date")
    fun getDay(date: LocalDate): Flow<DayStats?>

    @Query("SELECT * FROM day_stats ORDER BY date")
    fun getAll(): Flow<List<DayStats>>
}
