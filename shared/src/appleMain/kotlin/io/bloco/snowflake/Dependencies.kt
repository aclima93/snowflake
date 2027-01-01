package io.bloco.snowflake

import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.room.Room
import androidx.sqlite.driver.bundled.BundledSQLiteDriver
import io.bloco.snowflake.background.BackgroundScheduler
import io.bloco.snowflake.background.ProxyRunner
import io.bloco.snowflake.background.SnowflakeManager
import io.bloco.snowflake.background.SnowflakeProxy
import io.bloco.snowflake.common.currentDate
import io.bloco.snowflake.data.AppDataStore
import io.bloco.snowflake.data.FetchStunServers
import io.bloco.snowflake.data.StatsStore
import io.bloco.snowflake.data.database.AppDatabase
import io.bloco.snowflake.domain.GetSnowflakeConfig
import io.bloco.snowflake.domain.GetWaitingReason
import io.bloco.snowflake.domain.RefreshStunServers
import io.bloco.snowflake.ui.home.HomeViewModel
import io.bloco.snowflake.ui.settings.SettingsViewModel
import io.bloco.snowflake.ui.stats.StatsViewModel
import io.ktor.client.HttpClient
import io.ktor.client.engine.darwin.Darwin
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.serialization.kotlinx.json.json
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.IO
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flowOf
import kotlinx.datetime.LocalDate
import kotlinx.serialization.json.Json
import okio.Path.Companion.toPath

// Creates the shared classes for Apple platforms, like Dependencies in the Android app.
// Only one can use a data directory at a time. Tests don't update the STUN servers, to stay away from the Tor network
class Dependencies(
    snowflakeProxy: SnowflakeProxy,
    backgroundScheduler: BackgroundScheduler,
    dataDirectory: String,
    updatesStunServers: Boolean,
) {
    constructor(snowflakeProxy: SnowflakeProxy, backgroundScheduler: BackgroundScheduler) :
        this(snowflakeProxy, backgroundScheduler, defaultDataDirectory(), updatesStunServers = true)

    init {
        createDataDirectory(dataDirectory)
    }

    private val dataStore by lazy {
        PreferenceDataStoreFactory.createWithPath { "$dataDirectory/preferences.preferences_pb".toPath() }
    }
    private val httpClient by lazy {
        HttpClient(Darwin) {
            install(ContentNegotiation) {
                json(
                    Json {
                        isLenient = true
                        ignoreUnknownKeys = true
                    },
                )
            }
        }
    }
    private val statsDao by lazy {
        Room
            .databaseBuilder<AppDatabase>("$dataDirectory/snowflake")
            .setDriver(BundledSQLiteDriver())
            .setQueryCoroutineContext(Dispatchers.IO)
            .build()
            .statsDao()
    }

    internal val appDataStore by lazy { AppDataStore { dataStore } }
    internal val statsStore by lazy {
        StatsStore(
            getDayStats = statsDao::getDay,
            updateStats = statsDao::insertOrUpdate,
            getAllStats = statsDao::getAll,
            getCurrentDate = ::getCurrentDate,
        )
    }

    // An app that iOS froze yesterday shows the new day as soon as it opens
    private fun getCurrentDate(): Flow<LocalDate> = currentDate(wakeUps = proxyRunner.appOpenings)

    private val getSnowflakeConfig by lazy {
        GetSnowflakeConfig(
            getCapacity = appDataStore::capacity,
            getStunServers = appDataStore::stunServers,
        )
    }

    private val refreshStunServers by lazy {
        RefreshStunServers(
            fetchStunServers = FetchStunServers(::httpClient)::invoke,
            getStunServersDate = appDataStore::stunServersDate,
            setStunServersDate = appDataStore::setStunServersDate,
            setStunServers = appDataStore::setStunServers,
        )
    }

    val snowflakeManager by lazy {
        SnowflakeManager(
            snowflakeProxyProvider = { snowflakeProxy },
            backgroundContext = Dispatchers.IO,
            getSnowflakeConfig = getSnowflakeConfig::invoke,
            storeStatsInstant = statsStore::incrementInstant,
            storeClientConnection = statsStore::incrementConnections,
            // Not when the app opens, because contacting Tor can be a risk for people who never turn Snowflake on
            beforeStart = { if (updatesStunServers) refreshStunServers() },
        )
    }

    val proxyRunner by lazy {
        ProxyRunner(
            getAppConfig = appDataStore::appConfig,
            getNetworkState = ::getNetworkState,
            start = snowflakeManager::start,
            stop = snowflakeManager::stop,
            scheduler = backgroundScheduler,
        )
    }

    private val getWaitingReason by lazy {
        GetWaitingReason(
            getSnowflakeState = snowflakeManager::state,
            getAppConfig = appDataStore::appConfig,
            getNetworkState = ::getNetworkState,
            getBatteryState = proxyRunner::batteryState,
        )
    }

    fun homeViewModel() =
        HomeViewModel(
            getSnowflakeState = snowflakeManager::state,
            getWaitingReason = getWaitingReason::invoke,
            getAppConfig = appDataStore::appConfig,
            setIsEnabled = appDataStore::setSnowflakeEnabled,
            // Apple platforms have no battery optimization to turn off
            isIgnoringBatteryOptimizations = { flowOf(true) },
            getTodayStats = statsStore::today,
        )

    // For the widgets, which only know what the app saves for them. The view model's state starts with empty statistics,
    // and this one waits for the saved ones
    fun savedHomeState(): Flow<HomeViewModel.State> =
        combine(snowflakeManager.state, appDataStore.appConfig, statsStore.today()) { state, config, stats ->
            HomeViewModel.State(snowflakeState = state, config = config, stats = stats)
        }

    fun settingsViewModel() =
        SettingsViewModel(
            getAppConfig = appDataStore::appConfig,
            getCapacity = appDataStore::capacity,
            setBackground = appDataStore::setBackground,
            setUnmeteredOnly = appDataStore::setUnmeteredOnly,
            setChargingOnly = appDataStore::setChargingOnly,
            setCapacity = appDataStore::setCapacity,
        )

    // Android does this by itself when the user leaves the screen
    fun close(viewModel: ViewModel) = viewModel.viewModelScope.cancel()

    fun statsViewModel() =
        StatsViewModel(
            getAllStats = statsStore::all,
            getCurrentDate = ::getCurrentDate,
        )
}
