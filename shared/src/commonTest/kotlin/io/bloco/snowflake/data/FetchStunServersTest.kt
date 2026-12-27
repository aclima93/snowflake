package io.bloco.snowflake.data

import io.ktor.client.HttpClient
import io.ktor.client.engine.mock.MockEngine
import io.ktor.client.engine.mock.respond
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.HttpHeaders
import io.ktor.http.headersOf
import io.ktor.serialization.kotlinx.json.json
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.Json
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class FetchStunServersTest {
    @Test
    fun returnsStunServersFromTheFirstEntry() =
        runTest {
            assertEquals(
                listOf("stun:a:3478", "stun:b:3478"),
                fetch("""{"snowflake": ["snowflake 1.2.3.4:80 url=x ice=stun:a:3478,turn:c,stun:b:3478 utls=y"], "other": 1}"""),
            )
        }

    @Test
    fun returnsNothingWhenTheResponseIsUnusable() =
        runTest {
            assertNull(fetch("not json"))
            assertNull(fetch("""{"snowflake": []}"""))
            assertNull(fetch("""{"snowflake": ["snowflake url=x"]}"""))
            assertNull(fetch("""{"snowflake": ["snowflake ice=turn:c"]}"""))
        }

    private suspend fun fetch(response: String): List<String>? {
        val client =
            HttpClient(MockEngine { respond(response, headers = headersOf(HttpHeaders.ContentType, "application/json")) }) {
                install(ContentNegotiation) { json(Json { ignoreUnknownKeys = true }) }
            }
        return FetchStunServers { client }()
    }
}
