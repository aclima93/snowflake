package io.bloco.snowflake.background

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.BatteryManager
import androidx.core.content.ContextCompat
import io.bloco.snowflake.models.BatteryState
import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.callbackFlow

// What WorkManager checks before it lets the proxy run. It doesn't tell the app what is missing
class DeviceState(
    private val connectivityManager: ConnectivityManager,
    private val context: Context,
) {
    fun network() =
        callbackFlow {
            val callback =
                object : ConnectivityManager.NetworkCallback() {
                    override fun onCapabilitiesChanged(
                        network: Network,
                        networkCapabilities: NetworkCapabilities,
                    ) {
                        trySend(networkCapabilities.toNetworkState())
                    }

                    override fun onLost(network: Network) {
                        trySend(NetworkState.None)
                    }
                }
            // Without a network, Android doesn't call the callback
            if (connectivityManager.activeNetwork == null) trySend(NetworkState.None)
            connectivityManager.registerDefaultNetworkCallback(callback)
            awaitClose { connectivityManager.unregisterNetworkCallback(callback) }
        }

    fun battery() =
        callbackFlow {
            val receiver =
                object : BroadcastReceiver() {
                    override fun onReceive(
                        context: Context,
                        intent: Intent,
                    ) {
                        trySend(intent.toBatteryState())
                    }
                }
            // Android sends the current state as soon as this registers
            ContextCompat.registerReceiver(
                context,
                receiver,
                IntentFilter(Intent.ACTION_BATTERY_CHANGED),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            awaitClose { context.unregisterReceiver(receiver) }
        }

    private fun NetworkCapabilities.toNetworkState() =
        when {
            !hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) -> NetworkState.None
            hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED) -> NetworkState.NotMetered
            else -> NetworkState.Metered
        }

    private fun Intent.toBatteryState() =
        when (getIntExtra(BatteryManager.EXTRA_STATUS, BatteryManager.BATTERY_STATUS_UNKNOWN)) {
            BatteryManager.BATTERY_STATUS_CHARGING, BatteryManager.BATTERY_STATUS_FULL -> BatteryState.Charging
            else -> BatteryState.NotCharging
        }
}
