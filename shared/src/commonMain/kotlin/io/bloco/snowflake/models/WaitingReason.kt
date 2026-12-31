package io.bloco.snowflake.models

// What Snowflake is waiting for while it is on but its proxy is stopped
enum class WaitingReason {
    Internet,
    UnmeteredNetwork,
    Charger,
    ChargerAndUnmeteredNetwork,

    // Nothing is missing, but the system hasn't started the proxy yet
    System,
}
