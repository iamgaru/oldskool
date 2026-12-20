import SwiftUI

/// Opened with a long press on the main screen.
struct SettingsView: View {
    @AppStorage(AppSettings.stockTickerKey) private var stockTicker = AppSettings.defaultStockTicker
    @AppStorage(AppSettings.hiddenWidgetsKey) private var hiddenWidgetsValue = ""
    @State private var tickerDraft = ""
    
    var body: some View {
        List {
            Section {
                TextField("Ticker", text: $tickerDraft)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .onSubmit(saveTicker)
            } header: {
                Text("Stock")
            } footer: {
                Text("Yahoo Finance ticker. Add .AX for ASX stocks, e.g. AXQ.AX")
            }
            
            Section("Rows") {
                ForEach(WidgetKind.allCases) { kind in
                    Toggle(kind.displayName, isOn: isShown(kind))
                }
            }
        }
        .font(.system(.body, design: .monospaced))
        .tint(TerminalTheme.primaryTextColor)
        .onAppear {
            tickerDraft = stockTicker
        }
    }
    
    private func saveTicker() {
        let ticker = AppSettings.normalizedTicker(tickerDraft)
        if !ticker.isEmpty {
            stockTicker = ticker
        }
        tickerDraft = stockTicker
    }
    
    private func isShown(_ kind: WidgetKind) -> Binding<Bool> {
        Binding {
            !AppSettings.hiddenWidgets(from: hiddenWidgetsValue).contains(kind)
        } set: { isShown in
            var hidden = AppSettings.hiddenWidgets(from: hiddenWidgetsValue)
            if isShown {
                hidden.remove(kind)
            } else {
                hidden.insert(kind)
            }
            hiddenWidgetsValue = AppSettings.storedValue(forHidden: hidden)
        }
    }
}
