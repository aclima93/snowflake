import SwiftUI
import WidgetKit

// Turns Snowflake on or off from Control Center, the Lock Screen or the Action button.
// It doesn't say if the proxy is running, because iOS doesn't update it when the app closes
struct SnowflakeSwitch: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "switch", provider: Provider()) { isEnabled in
            ControlWidgetToggle(isOn: isEnabled, action: SwitchIntent()) {
                Text(.appName)
            } valueLabel: { isOn in
                Label {
                    Text(isOn ? .enabled : .disabled)
                } icon: {
                    Image(systemName: isOn ? "snowflake" : "snowflake.slash")
                }
            }
            .tint(Theme.primary)
        }
        .displayName(.appName)
        .description(.switchDescription)
    }

    private struct Provider: ControlValueProvider {
        let previewValue = false

        func currentValue() async -> Bool { WidgetState.load().isEnabled }
    }
}
