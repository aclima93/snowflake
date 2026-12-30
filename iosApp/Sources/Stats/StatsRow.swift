import Shared
import SwiftUI

// The texts of one line of the table: a day, a month, a year or the total
struct StatsRow {
    let label: String
    let connections: String
    let received: String
    let sent: String
    // What VoiceOver reads, because a number on its own doesn't say what it counts
    let spoken: LocalizedStringResource

    init(_ stats: models.DayStats, label: String, locale: Locale) {
        self.label = label
        connections = "\(stats.connections)"
        received = stats.inboundBytes.formattedAsBytes(locale)
        sent = stats.outboundBytes.formattedAsBytes(locale)
        let count = String.localized(.statsConnectionsCount(Int(stats.connections)), locale)
        spoken = .statsRow(label, count, received, sent)
    }

    static func all(_ table: ui.stats.StatsTable, locale: Locale) -> [StatsRow] {
        func rows(_ days: [models.DayStats], _ label: (LocalDay) -> String) -> [StatsRow] {
            days.map { StatsRow($0, label: label(LocalDay($0.date)), locale: locale) }
        }
        let days = rows(table.days) {
            $0.isToday
                ? .localized(.statsToday, locale)
                : $0.formatted(.dateTime.day(.twoDigits).month(.abbreviated), locale)
        }
        let months = table.months.count > 1
            ? rows(table.months) { $0.formatted(.dateTime.month(.abbreviated).year(), locale) }
            : []
        let years = table.years.count > 1
            ? rows(table.years) { $0.formatted(.dateTime.year(), locale) }
            : []
        let total = table.total.map { rows([$0]) { _ in .localized(.statsTotal, locale) } } ?? []
        return days + months + years + total
    }
}

private extension String {
    static func localized(_ resource: LocalizedStringResource, _ locale: Locale) -> String {
        var resource = resource
        resource.locale = locale
        return String(localized: resource)
    }
}
