package io.bloco.snowflake.ui.home

import android.text.format.Formatter
import androidx.activity.compose.LocalActivity
import androidx.compose.animation.animateColor
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.updateTransition
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.basicMarquee
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.FlowRowScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.systemBars
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.adaptive.currentWindowAdaptiveInfoV2
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ColorMatrix
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.window.core.layout.WindowSizeClass
import io.bloco.snowflake.R
import io.bloco.snowflake.background.SnowflakeManager
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.DayStats
import io.bloco.snowflake.ui.MainActivity
import io.bloco.snowflake.ui.text
import io.bloco.snowflake.ui.theme.SnowflakeTheme
import io.bloco.snowflake.ui.theme.enabledTransitionSpec

@Composable
fun HomeScreen(
    state: HomeViewModel.State,
    onEvent: (HomeViewModel.Event) -> Unit,
    requestBatteryOptimization: (MainActivity) -> Unit,
    openAbout: () -> Unit,
    openSettings: () -> Unit,
    openStats: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val hapticFeedback = LocalHapticFeedback.current
    val appName = stringResource(R.string.app_name)
    val isEnabled = state.config?.isEnabled == true
    val waitingText = state.waitingReason?.text.takeIf { isEnabled }
    val explanation = waitingText ?: R.string.snowflake_enabled_explanation.takeIf { isEnabled }
    val enabledTransition = updateTransition(isEnabled, label = "enabled")
    val sizeClass = currentWindowAdaptiveInfoV2().windowSizeClass
    val isShortHeight =
        !sizeClass.isHeightAtLeastBreakpoint(WindowSizeClass.HEIGHT_DP_MEDIUM_LOWER_BOUND)

    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        modifier =
            modifier
                .fillMaxSize()
                // The spacers still fill the screen when everything fits
                .verticalScroll(rememberScrollState())
                .padding(WindowInsets.systemBars.asPaddingValues()),
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier =
                Modifier
                    .fillMaxWidth()
                    .padding(vertical = 8.dp),
        ) {
            Box(
                modifier = Modifier
                    .weight(1f)
                    .padding(start = 20.dp),
            ) {
                Image(
                    painterResource(R.drawable.logo),
                    contentDescription = appName,
                    colorFilter = ColorFilter.tint(MaterialTheme.colorScheme.primary),
                    contentScale = ContentScale.Inside,
                    modifier = Modifier.align(Alignment.CenterStart),
                )
            }

            Row(
                modifier = Modifier.padding(8.dp),
            ) {
                IconButton(
                    onClick = { openAbout() },
                ) {
                    Icon(
                        painter = painterResource(R.drawable.ic_about),
                        contentDescription = stringResource(R.string.about),
                    )
                }
                IconButton(
                    onClick = { openStats() },
                ) {
                    Icon(
                        painter = painterResource(R.drawable.ic_stats),
                        contentDescription = stringResource(R.string.stats),
                    )
                }
                IconButton(
                    onClick = { openSettings() },
                ) {
                    Icon(
                        painter = painterResource(R.drawable.ic_settings),
                        contentDescription = stringResource(R.string.settings),
                    )
                }
            }
        }

        Spacer(Modifier.weight(2f))

        Column(
            verticalArrangement = Arrangement.spacedBy(4.dp),
            modifier =
                Modifier
                    .fillMaxWidth()
                    .clickable(
                        onClickLabel = stringResource(R.string.home_about_hint),
                        onClick = { openAbout() },
                    ).padding(horizontal = 16.dp),
        ) {
            Text(
                text =
                    stringResource(
                        when {
                            !isEnabled -> R.string.snowflake_disabled
                            waitingText != null -> R.string.snowflake_waiting
                            else -> R.string.snowflake_enabled
                        },
                    ),
                color = MaterialTheme.colorScheme.primary,
                style = MaterialTheme.typography.headlineSmall,
                // Fills two lines, which would make the short titles with an explanation below too large
                maxLines = if (explanation == null) 2 else Int.MAX_VALUE,
                autoSize = if (explanation == null) TextAutoSize.StepBased() else null,
            )
            explanation?.let {
                Text(
                    text = stringResource(it),
                    color = MaterialTheme.colorScheme.primary,
                    style = MaterialTheme.typography.titleMedium,
                )
            }
        }

        val surfaceColor by enabledTransition.animateColor(
            transitionSpec = { enabledTransitionSpec() },
        ) {
            if (it) MaterialTheme.colorScheme.primaryContainer else MaterialTheme.colorScheme.surfaceContainer
        }
        Surface(
            color = surfaceColor,
            modifier =
                Modifier
                    .fillMaxWidth()
                    .padding(16.dp)
                    .clip(MaterialTheme.shapes.medium)
                    // The content description makes TalkBack say "Snowflake, on" instead of "Enabled, on"
                    .toggleable(
                        value = isEnabled,
                        role = Role.Switch,
                        onValueChange = {
                            onEvent(HomeViewModel.Event.EnabledChange(it))
                            hapticFeedback.performHapticFeedback(
                                when {
                                    it -> HapticFeedbackType.ToggleOn
                                    else -> HapticFeedbackType.ToggleOff
                                },
                            )
                        },
                    ).semantics { contentDescription = appName },
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier
                    .padding(
                        horizontal = 32.dp,
                        vertical = if (isShortHeight) 16.dp else 40.dp,
                    ),
            ) {
                Text(
                    text = stringResource(if (isEnabled) R.string.enabled else R.string.disabled),
                    style = MaterialTheme.typography.titleMedium,
                    modifier = Modifier.weight(1f),
                )
                Switch(
                    checked = isEnabled,
                    onCheckedChange = null,
                    thumbContent = {
                        if (isEnabled) {
                            Icon(
                                painterResource(R.drawable.ic_check),
                                contentDescription = null,
                            )
                        }
                    },
                    modifier = Modifier.scale(1.5f),
                )
            }
        }

        if (!isShortHeight) {
            Spacer(Modifier.weight(2f))

            val saturation by enabledTransition.animateFloat(
                transitionSpec = { enabledTransitionSpec() },
            ) { if (it) 1f else 0f }
            Image(
                painter = painterResource(R.drawable.home_mobile),
                contentDescription = null,
                colorFilter = ColorFilter.colorMatrix(
                    ColorMatrix().apply {
                        setToSaturation(
                            saturation,
                        )
                    },
                ),
                modifier = Modifier.height(96.dp),
            )
        }

        Spacer(Modifier.weight(2f))

        Stats(state, isShortHeight)

        if (state.isIgnoringBatteryOptimizations == false && !isShortHeight) {
            BatteryOptimizationWarning(requestBatteryOptimization)
        }

        Spacer(Modifier.weight(1f))
    }
}

@Composable
private fun Stats(
    state: HomeViewModel.State,
    isShortHeight: Boolean,
) {
    val activity = LocalActivity.current

    FlowRow(
        horizontalArrangement = Arrangement.spacedBy(2.dp),
        verticalArrangement = Arrangement.spacedBy(2.dp),
        maxItemsInEachRow = if (isShortHeight) 4 else 2,
        modifier = Modifier.padding(horizontal = 16.dp),
    ) {
        val running = state.snowflakeState as? SnowflakeManager.State.Running
        StatsCell(
            title = when {
                state.snowflakeState == SnowflakeManager.State.Starting ->
                    stringResource(R.string.snowflake_starting)
                running == null -> stringResource(R.string.snowflake_stopped)
                running.clientsConnected > 0 -> stringResource(R.string.snowflake_helping)
                else -> null
            },
            text = if (running != null) {
                if (running.clientsConnected > 0) {
                    pluralStringResource(
                        R.plurals.persons,
                        running.clientsConnected,
                        running.clientsConnected,
                    )
                } else {
                    stringResource(R.string.snowflake_looking_to_help)
                }
            } else {
                null
            },
            maxTextLines = when {
                running != null && running.clientsConnected > 0 -> 1
                else -> 2
            },
        )
        StatsCell(
            title = stringResource(R.string.snowflake_stats_connections),
            text = state.stats.connections.toString() +
                " " +
                stringResource(R.string.today_after_value),
        )
        StatsCell(
            title = stringResource(R.string.snowflake_stats_inbound),
            text = Formatter.formatShortFileSize(
                activity,
                state.stats.inboundBytes,
            ) + " " + stringResource(R.string.today_after_value),
        )
        StatsCell(
            title = stringResource(R.string.snowflake_stats_outbound),
            text = Formatter.formatShortFileSize(
                activity,
                state.stats.outboundBytes,
            ) + " " + stringResource(R.string.today_after_value),
        )
    }
}

@Composable
fun FlowRowScope.StatsCell(
    title: String? = null,
    text: String? = null,
    maxTextLines: Int = 1,
) {
    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
        modifier = Modifier
            .background(
                MaterialTheme.colorScheme.surfaceContainerLowest,
                MaterialTheme.shapes.small,
            ).defaultMinSize(minHeight = 72.dp)
            .padding(horizontal = 8.dp, vertical = 4.dp)
            .weight(1f),
    ) {
        title?.let {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                textAlign = TextAlign.Center,
                maxLines = 1,
                modifier = Modifier
                    .padding(bottom = if (text == null) 0.dp else 4.dp)
                    .basicMarquee(),
            )
        }
        text?.let {
            Text(
                text = text,
                style = MaterialTheme.typography.labelLarge,
                textAlign = TextAlign.Center,
                maxLines = maxTextLines,
                overflow = TextOverflow.Ellipsis,
                modifier = when (maxTextLines) {
                    1 -> Modifier.basicMarquee()
                    else -> Modifier
                },
            )
        }
    }
}

@Composable
private fun BatteryOptimizationWarning(requestBatteryOptimization: (MainActivity) -> Unit) {
    val activity = LocalActivity.current

    Surface(
        color = MaterialTheme.colorScheme.surfaceVariant,
        shape = MaterialTheme.shapes.medium,
        modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp),
    ) {
        Column(
            Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp)
                .padding(top = 12.dp, bottom = 6.dp),
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(
                    painterResource(R.drawable.ic_battery),
                    contentDescription = null,
                    modifier = Modifier.padding(end = 16.dp),
                )
                Text(
                    text = stringResource(R.string.battery_optimizations_text),
                    style = MaterialTheme.typography.bodyMedium,
                )
            }
            TextButton(
                onClick = {
                    (activity as? MainActivity)?.let(requestBatteryOptimization::invoke)
                },
                modifier = Modifier.align(Alignment.End),
            ) {
                Text(stringResource(R.string.battery_optimizations_action))
            }
        }
    }
}

@Composable
@Preview
private fun HomeScreenPreview() {
    SnowflakeTheme {
        HomeScreen(
            state =
                HomeViewModel.State(
                    snowflakeState = SnowflakeManager.State.Running(2),
                    config =
                        AppConfig(
                            isEnabled = true,
                            background = true,
                            unmeteredOnly = false,
                            chargingOnly = false,
                        ),
                    isIgnoringBatteryOptimizations = false,
                    stats =
                        DayStats(
                            connections = 3,
                            inboundBytes = 1234,
                            outboundBytes = 653682,
                        ),
                ),
            onEvent = {},
            requestBatteryOptimization = {},
            openAbout = {},
            openSettings = {},
            openStats = {},
        )
    }
}

@Composable
@Preview
private fun HomeScreenDisabledPreview() {
    SnowflakeTheme {
        HomeScreen(
            state =
                HomeViewModel.State(
                    snowflakeState = SnowflakeManager.State.Stopped,
                    config =
                        AppConfig(
                            isEnabled = false,
                            background = true,
                            unmeteredOnly = false,
                            chargingOnly = false,
                        ),
                    isIgnoringBatteryOptimizations = true,
                ),
            onEvent = {},
            requestBatteryOptimization = {},
            openAbout = {},
            openSettings = {},
            openStats = {},
        )
    }
}
