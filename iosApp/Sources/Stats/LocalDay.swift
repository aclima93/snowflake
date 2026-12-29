import Foundation
import Shared

// A day without a time or time zone, as saved in the statistics
struct LocalDay {
    private let date: Date

    init(_ day: ExportedKotlinPackages.kotlinx.datetime.LocalDate) {
        date = Date(timeIntervalSince1970: Double(day.toEpochDays()) * 86400)
    }

    var isToday: Bool {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = .gmt
        var local = utc
        local.timeZone = .current
        let units: Set<Calendar.Component> = [.year, .month, .day]
        return utc.dateComponents(units, from: date) == local.dateComponents(units, from: .now)
    }

    func formatted(_ style: Date.FormatStyle, _ locale: Locale) -> String {
        var style = style.locale(locale)
        style.timeZone = .gmt
        return date.formatted(style)
    }
}
