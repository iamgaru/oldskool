import SwiftUI

/// A row on the terminal screen: ">LABEL SYMBOL VALUE".
protocol TerminalWidget: View {
    var label: String { get }
    var title: String { get }
    var value: String { get }
    var isLoading: Bool { get }
}

extension TerminalWidget {
    var isLoading: Bool { false }
}

extension TerminalWidget where Body == TerminalWidgetRow {
    var body: TerminalWidgetRow { TerminalWidgetRow(widget: self) }
}

struct TerminalWidgetRow: View {
    private let label: String
    private let title: String
    private let value: String
    private let isLoading: Bool
    
    /// True while dimmed with the wrist down
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced
    
    init(label: String, title: String, value: String, isLoading: Bool = false) {
        self.label = label
        self.title = title
        self.value = value
        self.isLoading = isLoading
    }
    
    /// Reads the widget's values up front, inside the widget's own `body`,
    /// so SwiftUI re-renders the row when the widget's state changes.
    init(widget: any TerminalWidget) {
        self.init(label: widget.label, title: widget.title, value: widget.value, isLoading: widget.isLoading)
    }
    
    var body: some View {
        HStack(spacing: 1) {
            Text(TerminalTheme.promptText)
                .foregroundColor(TerminalTheme.primaryTextColor)
            
            // Padded so short labels like "AXQ" get the same size as "TIME"
            Text(label.padding(toLength: 4, withPad: " ", startingAt: 0))
                .foregroundColor(TerminalTheme.primaryTextColor)
                .frame(width: 32, alignment: .leading)
            
            Text(title)
                .foregroundColor(TerminalTheme.primaryTextColor)
            
            if isLoading {
                Text("...")
                    .foregroundColor(TerminalTheme.secondaryTextColor)
            } else {
                Text(value)
                    .foregroundColor(TerminalTheme.accentColor)
            }
        }
        .font(TerminalTheme.primaryFont)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .opacity(isLuminanceReduced ? 0.6 : 1)
    }
}
