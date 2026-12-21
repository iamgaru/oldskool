import SwiftUI
import WidgetKit

@main
struct OldSkoolWidgets: WidgetBundle {
    var body: some Widget {
        FirstRowsWidget()
        SecondRowsWidget()
        ThirdRowsWidget()
        FourthRowsWidget()
        LauncherWidget()
    }
}

// MARK: - Rows complications

// Three plain widget types with fixed names: WidgetKit trapped in
// configurationDisplayName when one generic type served all three.

/// Rows 1–3 of the user's layout
struct FirstRowsWidget: Widget {
    var body: some WidgetConfiguration {
        rowsConfiguration(page: 0)
            .configurationDisplayName("Rows 1–3")
            .description("Rows 1 to 3 of your OldSkool layout. Reorder them in the app.")
    }
}

/// Rows 4–6 of the user's layout
struct SecondRowsWidget: Widget {
    var body: some WidgetConfiguration {
        rowsConfiguration(page: 1)
            .configurationDisplayName("Rows 4–6")
            .description("Rows 4 to 6 of your OldSkool layout. Reorder them in the app.")
    }
}

/// Rows 7–9 of the user's layout
struct ThirdRowsWidget: Widget {
    var body: some WidgetConfiguration {
        rowsConfiguration(page: 2)
            .configurationDisplayName("Rows 7–9")
            .description("Rows 7 to 9 of your OldSkool layout. Reorder them in the app.")
    }
}

/// Row 10, the last row a layout can have
struct FourthRowsWidget: Widget {
    var body: some WidgetConfiguration {
        rowsConfiguration(page: 3)
            .configurationDisplayName("Row 10")
            .description("Row 10 of your OldSkool layout. Reorder rows in the app.")
    }
}

/// A rectangular complication showing three rows, starting at row `page * 3 + 1`
private func rowsConfiguration(page: Int) -> some WidgetConfiguration {
    StaticConfiguration(kind: "OldSkoolRows\(page + 1)", provider: RowsProvider(page: page)) { entry in
        RowsView(entry: entry)
    }
    .supportedFamilies([.accessoryRectangular])
}

struct RowsEntry: TimelineEntry {
    let date: Date
    let rows: [WidgetSnapshot.Row]
    let page: Int
}

struct RowsProvider: TimelineProvider {
    let page: Int
    
    func placeholder(in context: Context) -> RowsEntry {
        RowsEntry(date: .now, rows: WidgetSnapshot.sample.rows(onPage: page), page: page)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (RowsEntry) -> Void) {
        let snapshot = context.isPreview ? .sample : (WidgetSnapshot.load() ?? .sample)
        completion(RowsEntry(date: .now, rows: snapshot.rows(onPage: page), page: page))
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<RowsEntry>) -> Void) {
        let rows = WidgetSnapshot.load()?.rows(onPage: page) ?? []
        // One entry a minute keeps TIME and DATE current without using the reload budget.
        // The app reloads the timeline whenever its data changes.
        let start = Calendar.current.dateInterval(of: .minute, for: .now)?.start ?? .now
        let entries = (0..<60).map { minute in
            RowsEntry(date: start.addingTimeInterval(Double(minute) * 60), rows: rows, page: page)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct RowsView: View {
    let entry: RowsEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if entry.rows.isEmpty {
                // No rows on this page yet, or the app has not run
                Text(">_")
                    .foregroundColor(TerminalTheme.primaryTextColor)
                    .widgetAccentable()
                Text("Add rows \(entry.page * WidgetSnapshot.rowsPerPage + 1)+ in OldSkool")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.secondary)
            } else {
                ForEach(entry.rows, id: \.self) { row in
                    RowLine(row: row, date: entry.date)
                }
            }
        }
        .font(.system(size: 16, weight: .medium, design: .monospaced))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(Color.black, for: .widget)
    }
}

/// One terminal line: ">STEP 👣 7377"
struct RowLine: View {
    let row: WidgetSnapshot.Row
    let date: Date
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return formatter
    }()
    
    /// TIME and DATE come from the entry so they stay current
    private var value: String {
        switch row.kind {
        case "time": return date.formatted(date: .omitted, time: .shortened)
        case "date": return Self.dateFormatter.string(from: date)
        default: return row.value
        }
    }
    
    var body: some View {
        HStack(spacing: 2) {
            // Accented faces tint the prompt and label; values stay plain
            Text(">" + row.label.padding(toLength: 4, withPad: " ", startingAt: 0))
                .foregroundColor(TerminalTheme.primaryTextColor)
                .widgetAccentable()
            Text(row.symbol)
            Text(value)
                .foregroundColor(TerminalTheme.accentColor)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

// MARK: - Launcher

/// A small ">_" that opens OldSkool.
struct LauncherWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "OldSkoolLauncher", provider: LauncherProvider()) { _ in
            ZStack {
                AccessoryWidgetBackground()
                HStack(spacing: 0) {
                    Text(">")
                        .foregroundColor(TerminalTheme.primaryTextColor)
                        .widgetAccentable()
                    Text("_")
                        .foregroundColor(.white)
                }
                .font(.system(size: 20, weight: .bold, design: .monospaced))
            }
            .containerBackground(Color.black, for: .widget)
        }
        .configurationDisplayName("OldSkool")
        .description("Opens OldSkool.")
        .supportedFamilies([.accessoryCircular])
    }
}

struct LauncherProvider: TimelineProvider {
    struct Entry: TimelineEntry {
        let date: Date
    }
    
    func placeholder(in context: Context) -> Entry { Entry(date: .now) }
    
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: .now))
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry(date: .now)], policy: .never))
    }
}
