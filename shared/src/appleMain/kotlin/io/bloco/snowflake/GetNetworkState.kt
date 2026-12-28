package io.bloco.snowflake

import io.bloco.snowflake.models.NetworkState
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.callbackFlow
import platform.Network.nw_path_get_status
import platform.Network.nw_path_is_constrained
import platform.Network.nw_path_is_expensive
import platform.Network.nw_path_monitor_cancel
import platform.Network.nw_path_monitor_create
import platform.Network.nw_path_monitor_set_queue
import platform.Network.nw_path_monitor_set_update_handler
import platform.Network.nw_path_monitor_start
import platform.Network.nw_path_status_satisfied
import platform.darwin.dispatch_queue_create

// Mobile data, personal hotspots and Low Data Mode count as metered
internal fun getNetworkState() =
    callbackFlow {
        val monitor = nw_path_monitor_create()
        nw_path_monitor_set_queue(monitor, dispatch_queue_create("io.bloco.snowflake.network", null))
        nw_path_monitor_set_update_handler(monitor) { path ->
            trySend(
                when {
                    nw_path_get_status(path) != nw_path_status_satisfied -> NetworkState.None
                    nw_path_is_expensive(path) || nw_path_is_constrained(path) -> NetworkState.Metered
                    else -> NetworkState.NotMetered
                },
            )
        }
        nw_path_monitor_start(monitor)
        awaitClose { nw_path_monitor_cancel(monitor) }
    }
