import Foundation
import KotlinCoroutineSupport
import KotlinRuntime
import Shared
import Testing
@testable import Snowflake

@Suite(.serialized)
struct AppleSnowflakeProxyTests {
    // Nothing listens on these addresses, so the real library runs without joining the Tor network
    private func config(covertDTLSConfig: String = "randomizemimic") -> models.SnowflakeConfig {
        let defaults = ExportedKotlinPackages.kotlin.time.Duration.Companion.shared
        return models.SnowflakeConfig(
            capacity: models.Capacity.Specific(value: 1),
            brokerUrl: "http://127.0.0.1:9/",
            relayUrl: "ws://127.0.0.1:9",
            stunServer: "stun:127.0.0.1:9",
            natProbeUrl: "http://127.0.0.1:9/probe",
            pollInterval: defaults.ZERO,
            summaryInterval: defaults.ZERO,
            proxyTypeIdentifier: "test",
            covertDTLSConfig: covertDTLSConfig
        )
    }

    @Test(.timeLimit(.minutes(1)))
    func runsTheRealLibrary() async throws {
        let proxy = AppleSnowflakeProxy()
        #expect(!proxy.isRunning)

        // The library starts on its own thread. Stopping it before its first event can crash the app
        let (natTypes, continuation) = AsyncStream.makeStream(of: String?.self)
        try proxy.start(config: config(), events: Events { continuation.yield($0) })
        for await natType in natTypes {
            #expect(natType == "unknown")
            break
        }
        #expect(proxy.isRunning)

        proxy.stop()
        #expect(!proxy.isRunning)
    }

    @Test func reportsAnErrorWhenTheLibraryDoesNotStart() {
        #expect(throws: (any Error).self) {
            try AppleSnowflakeProxy().start(config: config(covertDTLSConfig: "wrong"), events: Events { _ in })
        }
    }

    // Swift to Kotlin and back: Kotlin starts a proxy written in Swift, and Swift follows the Kotlin state
    @Test(.timeLimit(.minutes(1)))
    func sharedCodeRunsASwiftProxy() async throws {
        // Not deleted afterwards, because Kotlin may still be using it. The system cleans this folder
        let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let proxy = FakeProxy()
        let dependencies = Dependencies(snowflakeProxy: proxy, dataDirectory: directory.path())
        let manager = dependencies.snowflakeManager
        let viewModel = dependencies.homeViewModel()

        try await manager.start()
        #expect(proxy.isRunning)
        #expect(proxy.capacity == 1)
        proxy.events?.connected()

        // Shown on the home screen: one client now, and one connection saved for today
        for try await state in viewModel.state.asAsyncSequence() {
            guard case .running(let running) = state.snowflakeState.sealedType() else { continue }
            if running.value.clientsConnected == 1, state.stats.connections == 1 { break }
        }

        try await manager.stop()
        #expect(!proxy.isRunning)
    }
}

private final class FakeProxy: KotlinBase, background.SnowflakeProxy {
    var isRunning = false
    var capacity: Int64?
    var events: (any background.SnowflakeProxyEvents)?

    func start(config: models.SnowflakeConfig, events: any background.SnowflakeProxyEvents) throws {
        isRunning = true
        capacity = config.capacity.value
        self.events = events
    }

    func stop() {
        isRunning = false
    }
}

private final class Events: KotlinBase, background.SnowflakeProxyEvents {
    private let onNatType: (String?) -> Void

    init(onNatType: @escaping (String?) -> Void) {
        self.onNatType = onNatType
        super.init()
    }

    func natTypeUpdated(natType: String?) {
        onNatType(natType)
    }

    func connected() {}
    func connectionFailed() {}
    func disconnected(country: String?) {}
    // swiftlint:disable:next function_parameter_count
    func stats(
        connectionCount: Int64,
        failedConnectionCount: Int64,
        inboundBytes: Int64,
        outboundBytes: Int64,
        inboundUnit: String?,
        outboundUnit: String?,
        summaryInterval: Int64
    ) {}
}
