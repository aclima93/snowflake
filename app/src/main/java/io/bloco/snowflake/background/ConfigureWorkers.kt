package io.bloco.snowflake.background

import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkInfo
import androidx.work.WorkManager
import io.bloco.snowflake.models.AppConfig
import kotlinx.coroutines.flow.first
import java.util.concurrent.TimeUnit
import kotlin.time.Duration.Companion.hours

class ConfigureWorkers(
    private val workManager: WorkManager,
) {
    fun background(config: AppConfig) {
        if (config.isEnabled && config.background) {
            workManager.enqueueUniquePeriodicWork(
                uniqueWorkName = WORK_NAME_BACKGROUND,
                // New rules apply at once, or from the next run if one is running
                existingPeriodicWorkPolicy = ExistingPeriodicWorkPolicy.UPDATE,
                request = PeriodicWorkRequestBuilder<SnowflakeWorker>(
                    repeatInterval = PERIODIC_INTERVAL.inWholeMilliseconds,
                    repeatIntervalTimeUnit = TimeUnit.MILLISECONDS,
                ).setInitialDelay(
                    duration = PERIODIC_INTERVAL.inWholeMilliseconds,
                    timeUnit = TimeUnit.MILLISECONDS,
                ).setConstraints(config.toConstraints())
                    .build(),
            )
        } else {
            workManager.cancelUniqueWork(WORK_NAME_BACKGROUND)
        }
    }

    suspend fun foreground(config: AppConfig) {
        if (config.isEnabled) {
            updateWaitingWork(config)
            workManager.enqueueUniqueWork(
                uniqueWorkName = WORK_NAME_ONE_OFF,
                existingWorkPolicy = ExistingWorkPolicy.KEEP,
                request = oneOffRequest(config).build(),
            )
        } else {
            workManager.cancelUniqueWork(WORK_NAME_ONE_OFF)
        }
    }

    // Work that hasn't started would wait for its old rules, because KEEP ignores the new ones.
    // Work that is running keeps its rules until it ends
    private suspend fun updateWaitingWork(config: AppConfig) {
        val waiting =
            workManager
                .getWorkInfosForUniqueWorkFlow(WORK_NAME_ONE_OFF)
                .first()
                .firstOrNull { it.state == WorkInfo.State.ENQUEUED } ?: return
        if (waiting.constraints != config.toConstraints()) {
            workManager.updateWork(oneOffRequest(config).setId(waiting.id).build())
        }
    }

    private fun oneOffRequest(config: AppConfig) = OneTimeWorkRequestBuilder<SnowflakeWorker>().setConstraints(config.toConstraints())

    private fun AppConfig.toConstraints() =
        Constraints
            .Builder()
            .setRequiredNetworkType(
                if (unmeteredOnly) {
                    NetworkType.UNMETERED
                } else {
                    NetworkType.CONNECTED
                },
            ).setRequiresCharging(chargingOnly)
            .build()

    companion object {
        private const val WORK_NAME_ONE_OFF = "snowflake"
        private const val WORK_NAME_BACKGROUND = "snowflake_background"
        private val PERIODIC_INTERVAL = 2.hours
    }
}
