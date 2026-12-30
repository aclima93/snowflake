import Shared
import SwiftUI

struct SettingsScreen: View {
    typealias ViewModel = ui.settings.SettingsViewModel

    @Environment(\.dynamicTypeSize) private var textSize
    let state: ViewModel.State
    let isBackgroundRefreshOff: Bool
    let onEvent: (any ViewModel.Event) -> Void
    let openSystemSettings: () -> Void
    let close: () -> Void

    private var isBackgroundOn: Bool { state.config?.background == true }

    var body: some View {
        NavigationStack {
            Form {
                background
                SettingsSwitch(
                    title: .settingsUnmetered,
                    context: .settingsUnmeteredContext,
                    isOn: state.config?.unmeteredOnly == true,
                    onChange: { onEvent(ViewModel.Event.UnmeteredOnlyChange(value: $0)) }
                )
                SettingsSwitch(
                    title: .settingsCharging,
                    context: .settingsChargingContext,
                    isOn: state.config?.chargingOnly == true,
                    onChange: { onEvent(ViewModel.Event.ChargingOnlyChange(value: $0)) }
                )
                CapacitySetting(state: state, onChange: { onEvent(ViewModel.Event.CapacityChange(value: $0)) })
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.close, systemImage: "xmark", action: close)
                }
                ToolbarItem(placement: .principal) {
                    Text(.settings)
                        .font(.app(20, relativeTo: .headline, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .tint(Theme.primary)
    }

    @ViewBuilder private var background: some View {
        SettingsSwitch(
            title: .settingsBackground,
            context: .settingsBackgroundContext,
            isOn: isBackgroundOn,
            onChange: { onEvent(ViewModel.Event.BackgroundChange(value: $0)) }
        )
        if isBackgroundOn, isBackgroundRefreshOff {
            Section {
                Group {
                    if textSize.isAccessibilitySize {
                        Text(.settingsBackgroundRefreshOff)
                    } else {
                        Label(.settingsBackgroundRefreshOff, systemImage: "exclamationmark.triangle")
                    }
                }
                .foregroundStyle(Theme.onNotice)
                Button(.settingsOpenSystem, action: openSystemSettings)
            }
            .font(.app(14, relativeTo: .subheadline))
            .listRowBackground(Theme.notice)
        }
    }
}

private struct SettingsSwitch: View {
    @Environment(\.dynamicTypeSize) private var textSize
    let title: LocalizedStringResource
    let context: LocalizedStringResource
    let isOn: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Section {
            Group {
                // Next to the switch, very large words would break in the middle
                if textSize.isAccessibilitySize {
                    toggle.toggleStyle(SwitchBelowText())
                } else {
                    toggle
                }
            }
            .sensoryFeedback(.selection, trigger: isOn)
            .listRowBackground(Theme.cell)
        } footer: {
            Text(context).font(.app(14, relativeTo: .subheadline))
        }
        .foregroundStyle(Theme.text)
    }

    private var toggle: some View {
        Toggle(isOn: Binding(get: { isOn }, set: onChange)) {
            Text(title).font(.app(16, relativeTo: .headline, weight: .semibold))
        }
    }
}

private struct CapacitySetting: View {
    // The last position of the slider means unlimited
    private static let positions = 1.0 ... 6.0

    let state: ui.settings.SettingsViewModel.State
    let onChange: (any models.Capacity) -> Void

    private var position: Double {
        guard let value = state.capacity?.value else { return Self.positions.lowerBound }
        return value == 0 ? Self.positions.upperBound : Double(value)
    }

    private var text: Text {
        guard let value = state.capacity?.value else { return Text(verbatim: "") }
        return value == 0
            ? Text(.settingsCapacityUnlimited)
            : Text(.settingsCapacitySpecific(Int(value)))
    }

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text(.settingsCapacity)
                    .font(.app(16, relativeTo: .headline, weight: .semibold))
                    .accessibilityHidden(true)
                Slider(value: Binding(get: { position }, set: select), in: Self.positions, step: 1) {
                    Text(.settingsCapacity)
                }
                .accessibilityValue(text)
                .sensoryFeedback(.selection, trigger: position)
            }
            .listRowBackground(Theme.cell)
        } footer: {
            VStack(alignment: .trailing, spacing: 4) {
                text.font(.app(14, relativeTo: .subheadline)).accessibilityHidden(true)
                if state.capacityWasChanged {
                    Text(.settingsCapacityWarning).font(.app(12, relativeTo: .caption))
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .foregroundStyle(Theme.text)
    }

    // Dragging the slider repeats the same position many times
    private func select(_ newPosition: Double) {
        guard newPosition != position else { return }
        onChange(newPosition == Self.positions.upperBound
            ? models.Capacity.Unlimited.shared
            : models.Capacity.Specific(value: Int64(newPosition)))
    }
}
