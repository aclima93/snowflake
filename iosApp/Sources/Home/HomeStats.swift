import Shared
import SwiftUI

struct HomeStats: View {
    @Environment(\.locale) private var locale
    let state: ui.home.HomeViewModel.State

    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            GridRow {
                clients
                cell(title: "Connections", text: "\(state.stats.connections) today")
            }
            GridRow {
                cell(title: "Received", text: "\(size(state.stats.inboundBytes)) today")
                cell(title: "Sent", text: "\(size(state.stats.outboundBytes)) today")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var clients: some View {
        switch state.snowflakeState.sealedType() {
        case .stopped:
            cell(title: "Stopped")
        case .starting:
            cell(title: "Starting…")
        case .running(let running):
            if running.value.clientsConnected > 0 {
                cell(title: "Helping", text: "\(running.value.clientsConnected) persons")
            } else {
                cell(text: "Looking for someone to help…")
            }
        }
    }

    private func cell(title: LocalizedStringKey? = nil, text: LocalizedStringKey? = nil) -> some View {
        VStack(spacing: 4) {
            if let title {
                Text(title).font(.app(14, relativeTo: .subheadline, weight: .semibold))
            }
            if let text {
                Text(text).font(.app(14, relativeTo: .subheadline))
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Theme.text)
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 72, maxHeight: .infinity)
        .background(Theme.cell, in: .rect(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }

    private func size(_ bytes: Int64) -> String {
        bytes.formatted(.byteCount(style: .file, spellsOutZero: false).locale(locale))
    }
}
