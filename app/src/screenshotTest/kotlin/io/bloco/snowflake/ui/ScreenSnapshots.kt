package io.bloco.snowflake.ui

import android.app.Activity
import android.content.Context
import android.content.res.Configuration.UI_MODE_NIGHT_YES
import androidx.activity.compose.LocalActivity
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.tooling.preview.Preview
import com.android.tools.screenshot.PreviewTest
import io.bloco.snowflake.background.SnowflakeManager
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.Capacity
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.models.WaitingReason
import io.bloco.snowflake.ui.about.AboutScreen
import io.bloco.snowflake.ui.home.HomeScreen
import io.bloco.snowflake.ui.home.HomeViewModel
import io.bloco.snowflake.ui.settings.SettingsScreen
import io.bloco.snowflake.ui.settings.SettingsViewModel
import io.bloco.snowflake.ui.stats.StatsScreen
import io.bloco.snowflake.ui.stats.StatsViewModel
import io.bloco.snowflake.ui.theme.SnowflakeTheme
import kotlinx.collections.immutable.persistentListOf
import kotlinx.datetime.DateTimeUnit
import kotlinx.datetime.LocalDate
import kotlinx.datetime.minus

@Preview(name = "light", locale = "en", device = "id:pixel_9")
@Preview(name = "dark", locale = "en", device = "id:pixel_9", uiMode = UI_MODE_NIGHT_YES)
private annotation class LightAndDark

// The largest text size on Android
@Preview(name = "largestText", locale = "en", device = "id:pixel_9", fontScale = 2f)
private annotation class LargestText

@PreviewTest
@LightAndDark
@LargestText
@Composable
fun HomeRunning() =
    Snapshot {
        Home(
            HomeViewModel.State(
                snowflakeState = SnowflakeManager.State.Running(2),
                config = config(isEnabled = true),
                isIgnoringBatteryOptimizations = false,
                stats = day.copy(connections = 3),
            ),
        )
    }

// The longest text
@PreviewTest
@LightAndDark
@LargestText
@Composable
fun HomeWaiting() =
    Snapshot {
        Home(
            HomeViewModel.State(
                snowflakeState = SnowflakeManager.State.Stopped,
                waitingReason = WaitingReason.ChargerAndUnmeteredNetwork,
                config = config(isEnabled = true),
                isIgnoringBatteryOptimizations = true,
                stats = day,
            ),
        )
    }

@PreviewTest
@LightAndDark
@Composable
fun HomeStopped() =
    Snapshot {
        Home(
            HomeViewModel.State(
                snowflakeState = SnowflakeManager.State.Stopped,
                config = config(isEnabled = false),
                isIgnoringBatteryOptimizations = true,
                // The snapshot tool shows a raw placeholder instead of values below 1 kB
                stats = day,
            ),
        )
    }

@PreviewTest
@LightAndDark
@LargestText
@Composable
fun Settings() =
    Snapshot {
        SettingsScreen(
            state = SettingsViewModel.State(capacity = Capacity.Specific(2)),
            onEvent = {},
            goBack = {},
        )
    }

@PreviewTest
@LightAndDark
@LargestText
@Composable
fun Stats() =
    Snapshot {
        StatsScreen(
            state = StatsViewModel.State(
                total = day.copy(connections = 100),
                days = persistentListOf(day, day.copy(date = day.date.minus(1, DateTimeUnit.DAY), connections = 5)),
            ),
            goBack = {},
        )
    }

@PreviewTest
@LightAndDark
@Composable
fun About() =
    Snapshot {
        AboutScreen(goBack = {})
    }

@Composable
private fun Snapshot(content: @Composable () -> Unit) {
    val context = LocalContext.current
    CompositionLocalProvider(LocalActivity provides remember(context) { SnapshotActivity(context) }) {
        SnowflakeTheme {
            Surface(content = content)
        }
    }
}

// Snapshots have no Activity, and the screens need one to format byte counts
private class SnapshotActivity(
    context: Context,
) : Activity() {
    init {
        attachBaseContext(context)
    }
}

@Composable
private fun Home(state: HomeViewModel.State) =
    HomeScreen(
        state = state,
        onEvent = {},
        requestBatteryOptimization = {},
        openAbout = {},
        openSettings = {},
        openStats = {},
    )

private fun config(isEnabled: Boolean) =
    AppConfig(
        isEnabled = isEnabled,
        background = true,
        unmeteredOnly = false,
        chargingOnly = false,
    )

// A fixed past date, so the snapshots don't change from one day to the next
private val day =
    DayStats(
        date = LocalDate(2026, 1, 15),
        connections = 12,
        inboundBytes = 1_234_000,
        outboundBytes = 653_682_000,
    )
