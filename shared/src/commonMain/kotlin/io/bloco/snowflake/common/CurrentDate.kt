package io.bloco.snowflake.common

import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.transformLatest
import kotlinx.datetime.LocalDate
import kotlin.time.Duration.Companion.minutes

// Today, and then each new day. It checks every minute instead of waiting for midnight, because a wait can stop while the
// device sleeps, and the time zone can change. Each value of wakeUps makes it check at once
fun currentDate(
    wakeUps: Flow<*> = flowOf(Unit),
    now: () -> LocalDate = { LocalDate.now() },
): Flow<LocalDate> =
    wakeUps
        .transformLatest {
            while (true) {
                emit(now())
                delay(1.minutes)
            }
        }.distinctUntilChanged()
