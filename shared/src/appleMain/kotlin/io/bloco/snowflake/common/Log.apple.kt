package io.bloco.snowflake.common

import platform.Foundation.NSLog

internal actual fun logInfo(
    tag: String,
    message: String,
) = NSLog("%s", "$tag: $message")

internal actual fun logWarning(
    tag: String,
    message: String,
    error: Throwable?,
) = NSLog("%s", "$tag: $message" + error?.let { " ($it)" }.orEmpty())
