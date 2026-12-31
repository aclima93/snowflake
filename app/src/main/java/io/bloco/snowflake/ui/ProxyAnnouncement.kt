package io.bloco.snowflake.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import io.bloco.snowflake.R

// An invisible element that TalkBack reads each time its text changes, on any screen
@Composable
fun ProxyAnnouncement(
    state: MainViewModel.State,
    modifier: Modifier = Modifier,
) {
    val text =
        when {
            state.isRunning ->
                stringResource(R.string.snowflake_enabled) + " " +
                    stringResource(R.string.snowflake_enabled_explanation)

            !state.isEnabled -> stringResource(R.string.app_name) + ": " + stringResource(R.string.snowflake_stopped)

            // Says nothing until the reason is known
            else ->
                state.waitingReason
                    ?.let { stringResource(R.string.snowflake_waiting) + " " + stringResource(it.text) }
                    .orEmpty()
        }
    Box(
        modifier
            .size(1.dp)
            .semantics {
                liveRegion = LiveRegionMode.Polite
                contentDescription = text
            },
    )
}
