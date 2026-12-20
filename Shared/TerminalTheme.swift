import SwiftUI

enum TerminalTheme {
    static let backgroundColor = Color.black
    static let primaryTextColor = Color.green
    static let secondaryTextColor = Color.green.opacity(0.7)
    static let accentColor = Color.yellow
    
    static let promptText = ">"
    
    static let primaryFont = Font.system(.caption, design: .monospaced, weight: .regular)
    
    static let lineSpacing: CGFloat = 1
}
