package io.bloco.snowflake.ui

import androidx.annotation.StringRes
import io.bloco.snowflake.R
import io.bloco.snowflake.models.WaitingReason

@get:StringRes
val WaitingReason.text
    get() =
        when (this) {
            WaitingReason.Internet -> R.string.snowflake_waiting_internet
            WaitingReason.UnmeteredNetwork -> R.string.snowflake_waiting_unmetered
            WaitingReason.Charger -> R.string.snowflake_waiting_charger
            WaitingReason.ChargerAndUnmeteredNetwork -> R.string.snowflake_waiting_charger_unmetered
            WaitingReason.System -> R.string.snowflake_waiting_system
        }
