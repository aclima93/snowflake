package io.bloco.snowflake.common

import platform.Foundation.NSLog
import kotlin.experimental.ExperimentalNativeApi

internal actual fun logInfo(
    tag: String,
    message: String,
) = log("$tag: $message")

internal actual fun logWarning(
    tag: String,
    message: String,
    error: Throwable?,
) = log("$tag: $message" + error?.let { " ($it)" }.orEmpty())

internal actual fun logError(
    tag: String,
    message: String,
    error: Throwable,
) = log("$tag: $message ($error)")

// Only in debug builds, like on Android
@OptIn(ExperimentalNativeApi::class)
private fun log(text: String) {
    if (Platform.isDebugBinary) NSLog("%s", text)
}
