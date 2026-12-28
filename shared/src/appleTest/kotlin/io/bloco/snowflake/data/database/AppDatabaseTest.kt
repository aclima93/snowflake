package io.bloco.snowflake.data.database

import androidx.room.Room
import androidx.sqlite.driver.bundled.BundledSQLiteDriver
import io.bloco.snowflake.models.DayStats
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import kotlinx.datetime.LocalDate
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class AppDatabaseTest {
    private val database = Room.inMemoryDatabaseBuilder<AppDatabase>().setDriver(BundledSQLiteDriver()).build()
    private val dao = database.statsDao()

    @AfterTest
    fun close() = database.close()

    @Test
    fun savesOneRowPerDay() =
        runTest {
            assertNull(dao.getLastDate().first())
            val first = DayStats(LocalDate(2026, 1, 15), 1, 2, 3, 4)
            val second = DayStats(LocalDate(2026, 1, 16), 5, 6, 7, 8)

            dao.insertOrUpdate(second)
            dao.insertOrUpdate(first.copy(connections = 100))
            dao.insertOrUpdate(first)

            assertEquals(second, dao.getLastDate().first())
            assertEquals(listOf(first, second), dao.getAll().first())
        }
}
