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
    isRunning: Boolean,
    modifier: Modifier = Modifier,
) {
    val text =
        if (isRunning) {
            stringResource(R.string.snowflake_enabled)
        } else {
            stringResource(R.string.app_name) + ": " + stringResource(R.string.snowflake_stopped)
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
