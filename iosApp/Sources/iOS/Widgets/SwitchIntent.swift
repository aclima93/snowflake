import AppIntents

// What switches outside the app do. LiveActivityIntent makes iOS run it in the app, because only the app can change its
// settings. Turning Snowflake on also opens the app, so the proxy starts at once
struct SwitchIntent: SetValueIntent, LiveActivityIntent {
    // The app sets it when it starts. Widgets never call it
    @MainActor static var action: (Bool) async -> Void = { _ in }

    static let title: LocalizedStringResource = "switch_description"
    static let isDiscoverable = false

    @Parameter(title: "app_name")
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
