package io.bloco.snowflake.ui

import io.bloco.snowflake.background.SnowflakeManager.State
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.emptyFlow
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals

class MainViewModelTest {
    @BeforeTest
    fun setMain() = Dispatchers.setMain(UnconfinedTestDispatcher())

    @AfterTest
    fun resetMain() = Dispatchers.resetMain()

    @Test
    fun changesOnlyWhenTheProxyStartsOrStops() {
        val proxy = MutableStateFlow<State>(State.Stopped)
        val viewModel = MainViewModel({ proxy }, { emptyFlow() }, { emptyFlow() })
        val isRunning =
            listOf(
                State.Stopped,
                State.Starting,
                State.Running(0),
                State.Running(2),
                State.Starting,
                State.Stopped,
            ).map {
                proxy.value = it
                viewModel.state.value.isRunning
            }

        assertEquals(listOf(false, false, true, true, true, false), isRunning)
    }
}
