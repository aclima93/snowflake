package io.bloco.snowflake

import kotlin.test.Test
import kotlin.test.assertEquals

class SharedModuleTest {
    @Test
    fun status() {
        assertEquals("Shared Kotlin module connected", sharedModuleStatus())
    }
}
