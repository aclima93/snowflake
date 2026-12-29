import Shared
import SwiftUI

struct HomeStats: View {
    @Environment(\.locale) private var locale
    let state: ui.home.HomeViewModel.State

    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            GridRow {
                clients
                cell(title: .snowflakeStatsConnections, text: today("\(state.stats.connections)"))
            }
            GridRow {
                cell(title: .snowflakeStatsInbound, text: today(state.stats.inboundBytes.formattedAsBytes(locale)))
                cell(title: .snowflakeStatsOutbound, text: today(state.stats.outboundBytes.formattedAsBytes(locale)))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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
