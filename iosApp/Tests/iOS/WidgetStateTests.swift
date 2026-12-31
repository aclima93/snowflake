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
        let state = WidgetState(status: .waiting, stats: stats, day: WidgetState.day(of: now))
        #expect(state.stats(on: now) == stats)
        let tomorrow = try #require(Calendar.current.date(byAdding: .day, value: 1, to: now))
        #expect(state.stats(on: tomorrow) == WidgetState.Stats())
    }

    private func status(
        isEnabled: Bool = true,
        canRunInBackground: Bool = true,
        _ proxy: any ProxyState
    ) -> WidgetState.Status {
        let config = models.AppConfig(
            isEnabled: isEnabled, background: canRunInBackground, unmeteredOnly: true, chargingOnly: false
        )
        return WidgetState.Status(config, activity: ProxyActivity(proxy))
    }
}

extension AppModelTests {
    @Test(.timeLimit(.minutes(1)))
    func widgetsShowWhatTheAppSaves() async throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(WidgetState.load(from: defaults) == nil)

        let model = makeModel()
        let updates = Task { await model.updateWidgets(in: defaults) }
        defer { updates.cancel() }
        try await wait { WidgetState.load(from: defaults)?.status == .disabled }

        model.setOpen(true)
        model.setEnabled(true)
        try await wait { WidgetState.load(from: defaults)?.status == .running(.looking) }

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
        try await wait {
            let stats = WidgetState.load(from: defaults)?.stats(on: .now)
            return stats?.connections == 1 && stats?.outboundBytes ?? 0 > 0
        }
        let saved = try #require(WidgetState.load(from: defaults))
        #expect(saved.status == .running(.helping(1)))
        #expect(saved.stats.inboundBytes == model.home.value.stats.inboundBytes)
        #expect(saved.stats.outboundBytes == model.home.value.stats.outboundBytes)

        let settings = model.makeSettings()
        settings.onEvent(ui.settings.SettingsViewModel.Event.BackgroundChange(value: false))
        try await wait { model.home.value.config?.background == false }
        // Someone closes the app before the proxy can stop
        model.showStoppedInWidgets(in: defaults)
        let closed = try #require(WidgetState.load(from: defaults))
        #expect(closed.status == .needsOpenApp)
        #expect(closed.stats == saved.stats)

        model.setEnabled(false)
        try await wait { WidgetState.load(from: defaults)?.status == .disabled }
    }

    // iOS can freeze the app as soon as the switch's action returns
    @Test(.timeLimit(.minutes(1)))
    func switchesOutsideTheAppSaveEverythingBeforeTheyReturn() async throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let model = makeModel()

        await model.setEnabledFromSwitch(true, savingIn: defaults)
        #expect(scheduler.isScheduled)
        #expect(WidgetState.load(from: defaults)?.status == .waiting)
        // The app is closed, so only a background run can start it
        #expect(!model.isProxyActive)

        await model.setEnabledFromSwitch(false, savingIn: defaults)
        #expect(!scheduler.isScheduled)
        #expect(WidgetState.load(from: defaults)?.status == .disabled)
    }

    private func makeDefaults() throws -> (UserDefaults, String) {
        let name = UUID().uuidString
        return try (#require(UserDefaults(suiteName: name)), name)
    }
}
