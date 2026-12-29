import Shared
import SwiftUI

struct SettingsScreen: View {
    typealias ViewModel = ui.settings.SettingsViewModel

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
                    title: "Unmetered network only",
                    context: "Only run if connected to an unmetered network like WiFi",
                    isOn: state.config?.unmeteredOnly == true,
                    onChange: { onEvent(ViewModel.Event.UnmeteredOnlyChange(value: $0)) }
                )
                SettingsSwitch(
                    title: "Charging only",
                    context: "Only run if the device battery is charging",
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
                    Button("Close", systemImage: "xmark", action: close)
                }
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.app(20, relativeTo: .headline, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .tint(Theme.primary)
    }

    @ViewBuilder private var background: some View {
        SettingsSwitch(
            title: "Run in the background",
            context: "We’ll ask iOS to start the app in the background",
            isOn: isBackgroundOn,
            onChange: { onEvent(ViewModel.Event.BackgroundChange(value: $0)) }
        )
        if isBackgroundOn, isBackgroundRefreshOff {
            Section {
                Label(
                    "Background App Refresh is off, so iOS won’t start the app",
                    systemImage: "exclamationmark.triangle"
                )
                .foregroundStyle(Theme.onNotice)
                Button("Open Settings", action: openSystemSettings)
            }
            .font(.app(14, relativeTo: .subheadline))
            .listRowBackground(Theme.notice)
        }
    }
}

private struct SettingsSwitch: View {
    let title: LocalizedStringKey
    let context: LocalizedStringKey
    let isOn: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Section {
            Toggle(isOn: Binding(get: { isOn }, set: onChange)) {
                Text(title).font(.app(16, relativeTo: .headline, weight: .semibold))
            }
            .sensoryFeedback(.selection, trigger: isOn)
            .listRowBackground(Theme.cell)
        } footer: {
            Text(context).font(.app(14, relativeTo: .subheadline))
        }
        .foregroundStyle(Theme.text)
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
            ? Text("Help an unlimited number of persons")
            : Text("Help \(value) persons at the same time")
    }

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("How many people to help at the same time")
                    .font(.app(16, relativeTo: .headline, weight: .semibold))
                    .accessibilityHidden(true)
                Slider(value: Binding(get: { position }, set: select), in: Self.positions, step: 1) {
                    Text("How many people to help at the same time")
                }
                .accessibilityValue(text)
                .sensoryFeedback(.selection, trigger: position)
            }
            .listRowBackground(Theme.cell)
        } footer: {
            VStack(alignment: .trailing, spacing: 4) {
                text.font(.app(14, relativeTo: .subheadline)).accessibilityHidden(true)
                if state.capacityWasChanged {
                    Text("Changes only apply on service restart").font(.app(12, relativeTo: .caption))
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
