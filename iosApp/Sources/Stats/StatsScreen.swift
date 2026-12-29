import Shared
import SwiftUI

struct StatsScreen: View {
    let table: ui.stats.StatsTable
    let close: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                StatsGrid(table: table)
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

private struct StatsGrid: View {
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.locale) private var locale
    let table: ui.stats.StatsTable

    var body: some View {
        // Takes the first one that fits. Text only gets smaller than the size chosen in Settings when it has to
        ViewThatFits(in: .horizontal) {
            grid(spacing: 48).frame(minWidth: 500)
            grid(spacing: 16)
            grid(spacing: 8)
            grid(spacing: 8).dynamicTypeSize(min(textSize, .accessibility3))
            grid(spacing: 8).dynamicTypeSize(min(textSize, .accessibility1))
            grid(spacing: 8).dynamicTypeSize(min(textSize, .xxxLarge))
            grid(spacing: 8).dynamicTypeSize(min(textSize, .xxLarge))
            grid(spacing: 8).dynamicTypeSize(min(textSize, .xLarge))
            grid(spacing: 8).dynamicTypeSize(min(textSize, .large))
        }
    }

    private func grid(spacing: CGFloat) -> some View {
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

            rows(table.days) {
                $0.isToday ? string(.statsToday) : $0.formatted(.dateTime.day(.twoDigits).month(.abbreviated), locale)
            }
            if table.months.count > 1 {
                rows(table.months) { $0.formatted(.dateTime.month(.abbreviated).year(), locale) }
            }
            if table.years.count > 1 {
                rows(table.years) { $0.formatted(.dateTime.year(), locale) }
            }
            if let total = table.total {
                rows([total]) { _ in string(.statsTotal) }
            }
        }
        .foregroundStyle(Theme.text)
    }

    private func rows(_ rows: [models.DayStats], label: @escaping (LocalDay) -> String) -> some View {
        ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
            let label = label(LocalDay(row.date))
            let received = row.inboundBytes.formattedAsBytes(locale)
            let sent = row.outboundBytes.formattedAsBytes(locale)
            GridRow {
                cell(Text(verbatim: label), weight: .bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(Text(.statsRow(
                        label, string(.statsConnectionsCount(Int(row.connections))), received, sent
                    )))
                Group {
                    cell(Text(verbatim: "\(row.connections)"))
                    cell(Text(verbatim: received))
                    cell(Text(verbatim: sent))
                }
                .accessibilityHidden(true)
            }
            Divider()
        }
    }

    private func string(_ resource: LocalizedStringResource) -> String {
        var resource = resource
        resource.locale = locale
        return String(localized: resource)
    }

    private func cell(_ text: Text, weight: Font.Weight = .regular) -> some View {
        text
            .font(.app(13, relativeTo: .footnote, weight: weight))
            .fixedSize()
    }
}
