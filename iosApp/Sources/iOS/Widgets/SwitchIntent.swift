import AppIntents

// What the switch in Control Center does. LiveActivityIntent makes iOS run it in the app, without opening the app's
// screen. Only the app can change its settings
struct SwitchIntent: SetValueIntent, LiveActivityIntent {
    // The app sets it when it starts. Widgets never call it
    @MainActor static var action: (Bool) async -> Void = { _ in }

    static let title: LocalizedStringResource = "switch_description"
    static let isDiscoverable = false

    @Parameter(title: "app_name")
    var value: Bool

    func perform() async throws -> some IntentResult {
        await Self.action(value)
        return .result()
    }
}
