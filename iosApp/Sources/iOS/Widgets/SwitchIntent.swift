import AppIntents

// What switches outside the app do, and an action in the Shortcuts app. LiveActivityIntent makes iOS run it in the
// app, because only the app can change its settings. Turning Snowflake on also opens the app, so the proxy starts at
// once
struct SwitchIntent: SetValueIntent, LiveActivityIntent {
    // The app sets it when it starts. Widgets never call it
    @MainActor static var action: (Bool) async -> Void = { _ in }

    static let title: LocalizedStringResource = "switch_description"

    // Automations usually turn it on. Switches always choose the value
    @Parameter(title: "app_name", default: true)
    var value: Bool

    init() {}

    init(value: Bool) {
        self.value = value
    }

    func perform() async throws -> some IntentResult & OpensIntent {
        await Self.action(value)
        // Older versions can't choose, so there the proxy waits for the app or for the next background run
        guard value, #available(iOS 18.2, *) else { return .result() }
        return .result(opensIntent: OpenAppIntent())
    }
}

struct OpenAppIntent: AppIntent {
    static let title: LocalizedStringResource = "app_name"
    static let isDiscoverable = false
    static let openAppWhenRun = true

    func perform() async throws -> some IntentResult { .result() }
}
