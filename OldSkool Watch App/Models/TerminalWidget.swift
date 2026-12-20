import SwiftUI

protocol TerminalWidget: View {
    var id: String { get }
    var label: String { get }
    var title: String { get }
    var value: String { get }
    var isLoading: Bool { get }
    
    func refresh() async
}

struct TerminalWidgetRow: View {
    private let label: String
    private let title: String
    private let value: String
    private let isLoading: Bool
    
    /// True while dimmed with the wrist down
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced
    
    /// Reads the widget's values up front, inside the widget's own `body`,
    /// so SwiftUI re-renders the row when the widget's state changes.
    init(widget: any TerminalWidget) {
        label = widget.label
        title = widget.title
        value = widget.value
        isLoading = widget.isLoading
    }
    
    var body: some View {
        HStack(spacing: 1) {
            Text(TerminalTheme.promptText)
                .font(TerminalTheme.primaryFont)
                .foregroundColor(TerminalTheme.primaryTextColor)
            
            Text(label)
                .font(TerminalTheme.primaryFont)
                .foregroundColor(TerminalTheme.primaryTextColor)
                .frame(width: 32, alignment: .leading)
            
            Text(title)
                .font(TerminalTheme.primaryFont)
                .foregroundColor(TerminalTheme.primaryTextColor)
            
            if isLoading {
                Text("...")
                    .font(TerminalTheme.primaryFont)
                    .foregroundColor(TerminalTheme.secondaryTextColor)
            } else {
                Text(value)
                    .font(TerminalTheme.primaryFont)
                    .foregroundColor(TerminalTheme.accentColor)
            }
        }
        .lineLimit(1)
        .opacity(isLuminanceReduced ? 0.6 : 1)
        .minimumScaleFactor(0.4)
    }
}