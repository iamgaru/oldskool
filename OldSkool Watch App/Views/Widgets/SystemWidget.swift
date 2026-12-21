import SwiftUI
import WatchKit

struct SystemWidget: TerminalWidget {
    let label = "SYS "
    let title = WidgetKind.system.symbol
    
    var value: String { "wOS\(WKInterfaceDevice.current().systemVersion)" }
}
