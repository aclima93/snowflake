package io.bloco.snowflake.common

import kotlin.math.pow

fun convertToBytes(
    bytes: Long,
    unit: String?,
): Long {
    if (unit == null) return bytes
    val units = listOf("B", "KB", "MB", "GB", "TB")
    val baseExp = units.indexOf(unit.uppercase()).coerceAtLeast(0)
    // Snowflake divides by 1000 to get its KB
    return bytes * (1000.toDouble().pow(baseExp)).toLong()
}
