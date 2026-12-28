package io.bloco.snowflake.common

internal expect fun logInfo(
    tag: String,
    message: String,
)

internal expect fun logWarning(
    tag: String,
    message: String,
    error: Throwable? = null,
)

internal expect fun logError(
    tag: String,
    message: String,
    error: Throwable,
)
