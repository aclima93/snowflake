package io.bloco.snowflake.ui.settings

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.Capacity
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlin.test.AfterTest
import kotlin.test.BeforeTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.time.Duration.Companion.milliseconds

class SettingsViewModelTest {
    private val config =
        MutableStateFlow(AppConfig(isEnabled = false, background = true, unmeteredOnly = true, chargingOnly = false))
    private val capacity = MutableStateFlow<Capacity>(Capacity.Specific(1))

    @BeforeTest
    fun setMain() = Dispatchers.setMain(UnconfinedTestDispatcher())

    @AfterTest
    fun resetMain() = Dispatchers.resetMain()

    @Test
    fun everyEventChangesItsSetting() {
        val viewModel =
            SettingsViewModel(
                getAppConfig = { config },
                getCapacity = { capacity },
                setBackground = { value -> config.update { it.copy(background = value) } },
                setUnmeteredOnly = { value -> config.update { it.copy(unmeteredOnly = value) } },
                setChargingOnly = { value -> config.update { it.copy(chargingOnly = value) } },
                setCapacity = { capacity.value = it },
            )
        assertEquals(SettingsViewModel.State(config.value, Capacity.Specific(1)), viewModel.state.value)

        viewModel.onEvent(SettingsViewModel.Event.BackgroundChange(false))
        viewModel.onEvent(SettingsViewModel.Event.UnmeteredOnlyChange(false))
        viewModel.onEvent(SettingsViewModel.Event.ChargingOnlyChange(true))
        viewModel.onEvent(SettingsViewModel.Event.CapacityChange(Capacity.Unlimited))

        assertEquals(
            SettingsViewModel.State(
                config = AppConfig(isEnabled = false, background = false, unmeteredOnly = false, chargingOnly = true),
                capacity = Capacity.Unlimited,
                capacityWasChanged = true,
            ),
            viewModel.state.value,
        )
    }

    @Test
    fun savesEveryChangeWhenSavingIsSlow() =
        runTest(UnconfinedTestDispatcher()) {
            Dispatchers.setMain(UnconfinedTestDispatcher(testScheduler))
            val saved = mutableListOf<Capacity>()
            val viewModel =
                SettingsViewModel(
                    getAppConfig = { config },
                    getCapacity = { capacity },
                    setBackground = {},
                    setUnmeteredOnly = {},
                    setChargingOnly = {},
                    setCapacity = {
                        delay(100.milliseconds)
                        saved += it
                    },
                )

            val changes = (1L..5L).map { Capacity.Specific(it) }
            changes.forEach { viewModel.onEvent(SettingsViewModel.Event.CapacityChange(it)) }
            advanceUntilIdle()

            assertEquals<List<Capacity>>(changes, saved)
        }
}
