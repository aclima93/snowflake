import SwiftUI
import WidgetKit

@main
struct SnowflakeWidgets: WidgetBundle {
    var body: some Widget {
        StatusWidget()
        SwitchWidget()
        SnowflakeSwitch()
    }
}

// Says if Snowflake is running and what it did today. Tapping it opens the app
struct StatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "status", provider: StatusProvider()) { entry in
            StatusWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(Text(.appName))
        .description(Text(.widgetDescription))
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

// The same, with a switch
struct SwitchWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "statusWithSwitch", provider: StatusProvider()) { entry in
            StatusWidgetEntryView(entry: entry, hasSwitch: true)
        }
        .configurationDisplayName(Text(.appName))
        .description(Text(.switchDescription))
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct StatusWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: StatusEntry
    var hasSwitch = false

    var body: some View {
        StatusWidgetView(family: family, state: entry.state, date: entry.date, hasSwitch: hasSwitch)
            .containerBackground(entry.state.background, for: .widget)
    }
}

struct StatusEntry: TimelineEntry {
    let date: Date
    let state: WidgetState
}

struct StatusProvider: TimelineProvider {
    func placeholder(in _: Context) -> StatusEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (StatusEntry) -> Void) {
        guard !context.isPreview else { return completion(.sample) }
        completion(StatusEntry(date: .now, state: .load() ?? .initial))
    }

    // The app asks for a new timeline when something changes. Until then, only a new day changes the numbers
    func getTimeline(in _: Context, completion: @escaping (Timeline<StatusEntry>) -> Void) {
        let state = WidgetState.load()
        let today = Calendar.current.startOfDay(for: .now)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) ?? .distantFuture
        let entries = [Date.now, tomorrow].map { StatusEntry(date: $0, state: state ?? .initial) }
        completion(Timeline(entries: entries, policy: state == nil ? .after(.now + 15 * 60) : .never))
    }
}

private extension StatusEntry {
    // What people see before they add the widget
    static var sample: StatusEntry {
        let stats = WidgetState.Stats(connections: 12, inboundBytes: 1_234_000, outboundBytes: 653_682_000)
        let day = WidgetState.day(of: .now)
        return StatusEntry(date: .now, state: WidgetState(status: .running(.helping(2)), stats: stats, day: day))
    }
}
