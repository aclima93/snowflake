import Shared
import SwiftUI

struct HomeStats: View {
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.locale) private var locale
    let state: ui.home.HomeViewModel.State

    var body: some View {
        Group {
            // Two columns would break words in the middle
            if textSize.isAccessibilitySize {
                VStack(spacing: 2) {
                    clients
                    connections
                    received
                    sent
                }
            } else {
                Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                    GridRow {
                        clients
                        connections
                    }
                    GridRow {
                        received
                        sent
                    }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var connections: some View {
        cell(title: .snowflakeStatsConnections, text: today("\(state.stats.connections)"))
    }

    private var received: some View {
        cell(title: .snowflakeStatsInbound, text: today(state.stats.inboundBytes.formattedAsBytes(locale)))
    }

    private var sent: some View {
        cell(title: .snowflakeStatsOutbound, text: today(state.stats.outboundBytes.formattedAsBytes(locale)))
    }

    @ViewBuilder private var clients: some View {
        switch state.snowflakeState.sealedType() {
        case .stopped:
            cell(title: .snowflakeStopped)
        case .starting:
            cell(title: .snowflakeStarting)
        case .running(let running):
            if running.value.clientsConnected > 0 {
                cell(title: .snowflakeHelping, text: Text(.persons(Int(running.value.clientsConnected))))
            } else {
                cell(text: Text(.snowflakeLookingToHelp))
            }
        }
    }

    private func today(_ value: String) -> Text {
        Text(verbatim: "\(value) ") + Text(.todayAfterValue)
    }

    private func cell(title: LocalizedStringResource? = nil, text: Text? = nil) -> some View {
        VStack(spacing: 4) {
            if let title {
                Text(title).font(.app(14, relativeTo: .subheadline, weight: .semibold))
            }
            if let text {
                text.font(.app(14, relativeTo: .subheadline))
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Theme.text)
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 72, maxHeight: .infinity)
        .background(Theme.cell, in: .rect(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }
}
