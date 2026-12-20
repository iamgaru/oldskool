import SwiftUI
import WatchKit

struct SystemWidget: TerminalWidget {
    let label = "SYS "
    let title = "💻"
    
    var value: String { "wOS\(WKInterfaceDevice.current().systemVersion)" }
}
