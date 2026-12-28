import KotlinRuntime
import Shared

final class FakeProxy: KotlinBase, background.SnowflakeProxy {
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
