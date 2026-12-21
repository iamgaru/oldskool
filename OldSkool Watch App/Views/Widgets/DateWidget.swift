import SwiftUI

struct DateWidget: TerminalWidget {
    let label = "DATE"
    let title = WidgetKind.date.symbol
    
    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd"
        return formatter
    }()
    
    var value: String { Self.formatter.string(from: Date()) }
    
    var body: some View {
        TimelineView(.everyMinute) { context in
            TerminalWidgetRow(label: label, title: title, value: Self.formatter.string(from: context.date))
        }
    }
}
