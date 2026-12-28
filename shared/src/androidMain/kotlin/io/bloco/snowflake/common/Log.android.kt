package io.bloco.snowflake.common

import timber.log.Timber

internal actual fun logInfo(
    tag: String,
    message: String,
) = Timber.tag(tag).i(message)

internal actual fun logWarning(
    tag: String,
    message: String,
    error: Throwable?,
) = Timber.tag(tag).w(error, message)

internal actual fun logError(
    tag: String,
    message: String,
    error: Throwable,
) = Timber.tag(tag).e(error, message)
