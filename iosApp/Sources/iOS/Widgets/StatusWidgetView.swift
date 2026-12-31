import SwiftUI
import WidgetKit

struct StatusWidgetView: View {
    @Environment(\.locale) private var locale
    let family: WidgetFamily
    let state: WidgetState
    let date: Date

    private var stats: WidgetState.Stats { state.stats(on: date) }

    var body: some View {
        switch family {
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        case .systemMedium: medium
        default: small
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            summary
            Spacer(minLength: 0)
            stat(.snowflakeStatsConnections, "\(stats.connections)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var medium: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                summary
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading) {
                stat(.snowflakeStatsConnections, "\(stats.connections)")
                Spacer(minLength: 0)
                stat(.snowflakeStatsInbound, bytes(stats.inboundBytes))
                Spacer(minLength: 0)
                stat(.snowflakeStatsOutbound, bytes(stats.outboundBytes))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // On the Lock Screen
    private var rectangular: some View {
        VStack(alignment: .leading) {
            Label { Text(.appName) } icon: { icon }
                .font(.headline)
                .widgetAccentable()
            Text(state.status.text)
            Text("\(connections) ") + Text(.todayAfterValue)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                icon.widgetAccentable()
                Text(verbatim: "\(stats.connections)")
                    .font(.headline)
                    .minimumScaleFactor(0.5)
            }
            .padding(4)
        }
        .accessibilityElement()
        .accessibilityLabel(Text(.appName))
        .accessibilityValue("\(Text(state.status.text)), \(connections) \(Text(.todayAfterValue))")
    }

    @ViewBuilder private var summary: some View {
        icon
            .font(.title2)
            .foregroundStyle(Theme.primary)
            .widgetAccentable()
        Text(state.isEnabled ? .enabled : .disabled)
            .font(.app(17, relativeTo: .headline, weight: .semibold))
            .foregroundStyle(Theme.primary)
        if state.isEnabled {
            Text(state.status.text)
                .font(.app(13, relativeTo: .footnote))
                .foregroundStyle(Theme.text)
                .minimumScaleFactor(0.8)
        }
    }

    private var icon: some View {
        Image(systemName: state.isEnabled ? "snowflake" : "snowflake.slash")
            .accessibilityHidden(true)
    }

    private var connections: Text { Text(.statsConnectionsCount(Int(stats.connections))) }

    private func stat(_ title: LocalizedStringResource, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.app(12, relativeTo: .caption, weight: .semibold))
            (Text(verbatim: "\(value) ") + Text(.todayAfterValue))
                .font(.app(13, relativeTo: .footnote))
        }
        .foregroundStyle(Theme.text)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
    }

    private func bytes(_ count: Int64) -> String { count.formattedAsBytes(locale) }
}

extension WidgetState {
    var background: Color { isEnabled ? Theme.enabledBackground : Theme.background }
}

extension WidgetState.Status {
    var text: LocalizedStringResource {
        switch self {
        case .disabled: .disabled
        case .waiting: .widgetWaiting
        case .needsOpenApp: .widgetNeedsOpenApp
        case .starting: .snowflakeStarting
        case .looking: .snowflakeLookingToHelp
        case .helping(let count): .widgetHelping(count)
        }
    }
}
