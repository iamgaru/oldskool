import SwiftUI

struct TimeWidget: TerminalWidget {
    let label = "TIME"
    let title = WidgetKind.time.symbol
    
    var value: String { Self.format(Date()) }
    
    var body: some View {
        // Updates on the minute, including while dimmed with the wrist down
        TimelineView(.everyMinute) { context in
            TerminalWidgetRow(label: label, title: title, value: Self.format(context.date))
        }
    }
    
    private static func format(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}
