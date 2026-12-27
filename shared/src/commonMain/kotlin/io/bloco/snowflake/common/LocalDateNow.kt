package io.bloco.snowflake.common

import kotlinx.datetime.LocalDate
import kotlinx.datetime.TimeZoneContext
import kotlinx.datetime.todayIn
import kotlin.time.Clock

fun LocalDate.Companion.now(): LocalDate = Clock.System.todayIn(TimeZoneContext.System.currentTimeZone())
