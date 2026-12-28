package io.bloco.snowflake.background

import io.bloco.snowflake.models.AppConfig
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.distinctUntilChanged

// Starts and stops the proxy on platforms without WorkManager, which applies the same rules on Android
class ProxyRunner(
    private val getAppConfig: () -> Flow<AppConfig>,
    private val getNetworkState: () -> Flow<NetworkState>,
    private val start: suspend () -> Unit,
    private val stop: suspend () -> Unit,
) {
    private val isAppOpen = MutableStateFlow(false)

    fun setAppOpen(value: Boolean) {
        isAppOpen.value = value
    }

    // Runs until cancelled
    suspend fun run() =
        combine(getAppConfig(), getNetworkState(), isAppOpen) { config, network, isAppOpen ->
            isAppOpen && config.isEnabled && config.allows(network)
        }.distinctUntilChanged()
            .collectLatest { if (it) start() else stop() }

    private fun AppConfig.allows(network: NetworkState) =
        when (network) {
            NetworkState.NotMetered -> true
            NetworkState.Metered -> !unmeteredOnly
            NetworkState.None, NetworkState.Unknown -> false
        }
}
