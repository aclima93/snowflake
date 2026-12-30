import Shared
import SwiftUI

struct StatsScreen: View {
    let table: ui.stats.StatsTable
    let close: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                StatsRows(table: table)
                    .frame(maxWidth: 560)
                    .padding(16)
                    .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.close, systemImage: "xmark", action: close)
                }
                ToolbarItem(placement: .principal) {
                    Text(.stats)
                        .font(.app(20, relativeTo: .headline, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .tint(Theme.primary)
    }
}

private struct StatsRows: View {
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.locale) private var locale
    let table: ui.stats.StatsTable

    var body: some View {
        let rows = StatsRow.all(table, locale: locale)
        // Takes the first one that fits
        if textSize.isAccessibilitySize {
            ViewThatFits(in: .horizontal) {
                StatsGrid(rows: rows, spacing: 48).frame(minWidth: 500)
                StatsGrid(rows: rows, spacing: 16)
                StatsGrid(rows: rows, spacing: 8)
                StatsList(rows: rows, isStacked: false)
                StatsList(rows: rows, isStacked: true)
            }
        } else {
            // Text only gets smaller than the size chosen in Settings when it has to
            ViewThatFits(in: .horizontal) {
                StatsGrid(rows: rows, spacing: 48).frame(minWidth: 500)
                StatsGrid(rows: rows, spacing: 16)
                StatsGrid(rows: rows, spacing: 8)
                StatsGrid(rows: rows, spacing: 8).dynamicTypeSize(min(textSize, .xxLarge))
                StatsGrid(rows: rows, spacing: 8).dynamicTypeSize(min(textSize, .xLarge))
                StatsGrid(rows: rows, spacing: 8).dynamicTypeSize(min(textSize, .large))
            }
        }
    }
}

private struct StatsGrid: View {
    let rows: [StatsRow]
    let spacing: CGFloat

    var body: some View {
        Grid(alignment: .trailing, horizontalSpacing: spacing, verticalSpacing: 8) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                cell(Text(.snowflakeStatsConnections))
                cell(Text(.snowflakeStatsInbound))
                cell(Text(.snowflakeStatsOutbound))
            }
            // Each row already says what its numbers are
            .accessibilityHidden(true)
            Divider()

            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                GridRow {
                    cell(Text(verbatim: row.label), weight: .bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(Text(row.spoken))
                    Group {
                        cell(Text(verbatim: row.connections))
                        cell(Text(verbatim: row.received))
                        cell(Text(verbatim: row.sent))
                    }
                    .accessibilityHidden(true)
                }
                Divider()
            }
        }
        .foregroundStyle(Theme.text)
    }

    private func cell(_ text: Text, weight: Font.Weight = .regular) -> some View {
        text
            .font(.app(13, relativeTo: .footnote, weight: weight))
            .fixedSize()
    }
}

// For very large text, which doesn't fit in a table
private struct StatsList: View {
    let rows: [StatsRow]
    // Puts each number below its name, when both don't fit on one line
    let isStacked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                VStack(alignment: .leading, spacing: isStacked ? 8 : 4) {
                    Text(verbatim: row.label).font(.app(13, relativeTo: .footnote, weight: .bold))
                    number(row.connections, .snowflakeStatsConnections)
                    number(row.received, .snowflakeStatsInbound)
                    number(row.sent, .snowflakeStatsOutbound)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(row.spoken))
                Divider()
            }
        }
        .font(.app(13, relativeTo: .footnote))
        .foregroundStyle(Theme.text)
    }

    @ViewBuilder private func number(_ value: String, _ name: LocalizedStringResource) -> some View {
        if isStacked {
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                Text(verbatim: value)
            }
        } else {
            HStack(spacing: 16) {
                Text(name)
                Spacer(minLength: 0)
                Text(verbatim: value)
            }
        }
    }
}
