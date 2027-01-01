package io.bloco.snowflake.common

import kotlinx.coroutines.flow.MutableSharedFlow

// Keeps every event until it is handled, so tryEmit never loses one
@Suppress("ktlint:standard:function-naming")
fun <E> PublishFlow() = MutableSharedFlow<E>(extraBufferCapacity = Int.MAX_VALUE)
