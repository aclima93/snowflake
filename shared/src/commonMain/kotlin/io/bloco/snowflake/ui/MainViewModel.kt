package io.bloco.snowflake.ui

import androidx.compose.runtime.Immutable
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import io.bloco.snowflake.background.SnowflakeManager
import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.WaitingReason
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.filter
import kotlinx.coroutines.flow.launchIn
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.flow.update

class MainViewModel(
    getSnowflakeState: () -> Flow<SnowflakeManager.State>,
    getWaitingReason: () -> Flow<WaitingReason?>,
    getAppConfig: () -> Flow<AppConfig>,
) : ViewModel() {
    private val _state = MutableStateFlow(State())
    val state = _state.asStateFlow()

    init {
        getSnowflakeState()
            // Only the result of starting matters
            .filter { it != SnowflakeManager.State.Starting }
            .onEach { _state.update { state -> state.copy(isRunning = it is SnowflakeManager.State.Running) } }
            .launchIn(viewModelScope)

        getWaitingReason()
            .onEach { _state.update { state -> state.copy(waitingReason = it) } }
            .launchIn(viewModelScope)

        getAppConfig()
            .onEach { _state.update { state -> state.copy(isEnabled = it.isEnabled) } }
            .launchIn(viewModelScope)
    }

    @Immutable
    data class State(
        val isEnabled: Boolean = false,
        val isRunning: Boolean = false,
        val waitingReason: WaitingReason? = null,
    )
}
