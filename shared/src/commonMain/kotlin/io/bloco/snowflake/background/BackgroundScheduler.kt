package io.bloco.snowflake.background

// Asks the system to open the app later, without showing it, and call ProxyRunner.runInBackground()
interface BackgroundScheduler {
    // Replaces the previous request
    fun schedule(needsCharger: Boolean)

    fun cancel()
}
