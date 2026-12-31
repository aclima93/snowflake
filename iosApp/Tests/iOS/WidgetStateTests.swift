import Foundation
import Shared
import Testing
@testable import Snowflake

struct WidgetStateTests {
    typealias ProxyState = background.SnowflakeManager.State

    @Test func saysWhatSnowflakeIsDoing() {
        let stopped = ProxyState.Stopped.shared
        #expect(status(isEnabled: false, stopped) == .disabled)
        #expect(status(stopped) == .waiting)
        #expect(status(canRunInBackground: false, stopped) == .needsOpenApp)
        #expect(status(ProxyState.Starting.shared) == .running(.starting))
        #expect(status(ProxyState.Running(clientsConnected: 0)) == .running(.looking))
        #expect(status(ProxyState.Running(clientsConnected: 3)) == .running(.helping(3)))
    }

    @Test func aNewDayStartsFromZero() throws {
        let now = Date.now
        let stats = WidgetState.Stats(connections: 5, inboundBytes: 10, outboundBytes: 20)
        let state = WidgetState(status: .waiting, stats: stats, day: now)
        #expect(state.stats(on: now) == stats)
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: now))
        #expect(state.stats(on: tomorrow) == WidgetState.Stats())
    }

    private func status(
        isEnabled: Bool = true,
        canRunInBackground: Bool = true,
        _ proxy: any ProxyState
    ) -> WidgetState.Status {
        let settings = SavedData.Settings(isEnabled: isEnabled, runsInBackground: canRunInBackground)
        return WidgetState(settings: settings, stats: WidgetState.Stats(), activity: ProxyActivity(proxy)).status
    }
}

extension AppModelTests {
    // Fails if the Kotlin code saves something in another way
    @Test(.timeLimit(.minutes(1)))
    func widgetsReadTheAppsFiles() async throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let saved = SavedData(directory: dataDirectory)
        #expect(try saved.settings() == SavedData.Settings())
        #expect(try saved.stats(on: .now) == WidgetState.Stats())

        let model = makeModel()
        model.setOpen(true)
        model.setEnabled(true)
        try await wait { proxy.isRunning }
        #expect(try saved.settings() == SavedData.Settings(isEnabled: true, runsInBackground: true))
        let settings = model.makeSettings()
        settings.onEvent(ui.settings.SettingsViewModel.Event.BackgroundChange(value: false))
        try await wait { model.home.value.config?.background == false }
        #expect(try saved.settings() == SavedData.Settings(isEnabled: true, runsInBackground: false))
        #expect(WidgetState.load(from: saved, defaults: defaults)?.status == .needsOpenApp)

        proxy.events?.connected()
        proxy.events?.stats(
            connectionCount: 1,
            failedConnectionCount: 0,
            inboundBytes: 300,
            outboundBytes: 5_000_000,
            inboundUnit: "KB",
            outboundUnit: "KB",
            summaryInterval: 60
        )
        try await wait { model.home.value.stats.connections == 1 && model.home.value.stats.inboundBytes > 0 }
        let stats = model.home.value.stats
        #expect(try saved.stats(on: .now) == WidgetState.Stats(
            connections: 1,
            inboundBytes: stats.inboundBytes,
            outboundBytes: stats.outboundBytes
        ))
        ProxyActivity.save(ProxyActivity(model.home.value.snowflakeState), to: defaults)
        #expect(WidgetState.load(from: saved, defaults: defaults)?.status == .running(.helping(1)))

        ProxyActivity.save(nil, to: defaults)
        #expect(WidgetState.load(from: saved, defaults: defaults)?.isRunning == false)
        model.setEnabled(false)
        try await wait { !model.isProxyActive }
    }

    @Test func damagedFilesAreNotReadAsSettings() throws {
        try FileManager.default.createDirectory(atPath: dataDirectory, withIntermediateDirectories: true)
        for bytes in [[0x0A, 0xFF], [0x0A, 0x05, 0x01], [0xFF], [0x0B]] as [[UInt8]] {
            try Data(bytes).write(to: URL(filePath: dataDirectory + "/preferences.preferences_pb"))
            #expect(throws: SavedData.ReadingError.self) { try SavedData(directory: dataDirectory).settings() }
        }
    }

    // iOS can freeze the app as soon as the switch's action returns
    @Test(.timeLimit(.minutes(1)))
    func switchesOutsideTheAppSaveEverythingBeforeTheyReturn() async throws {
        let model = makeModel()

        await model.setEnabledFromSwitch(true)
        #expect(scheduler.isScheduled)
        #expect(try SavedData(directory: dataDirectory).settings().isEnabled)
        // The app is closed, so only a background run can start it
        #expect(!model.isProxyActive)

        await model.setEnabledFromSwitch(false)
        #expect(!scheduler.isScheduled)
        #expect(try !SavedData(directory: dataDirectory).settings().isEnabled)
    }
}
