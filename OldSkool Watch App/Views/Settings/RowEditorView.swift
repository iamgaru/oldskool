import SwiftUI

/// Edit one row: change a stock's ticker, move the row, or remove it.
struct RowEditorView: View {
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    let rowID: RowConfig.ID
    let onDone: () -> Void
    
    private var layout: RowLayout { RowLayout(storedValue: layoutValue) }
    
    var body: some View {
        if let row = layout.row(withID: rowID), let index = layout.rows.firstIndex(of: row) {
            List {
                if row.kind == .stock {
                    Section("Ticker") {
                        TickerField(rowID: rowID, initialTicker: row.ticker ?? "", onSaved: nil)
                    }
                }
                
                Section {
                    Button {
                        update { $0.move(rowWithID: rowID, by: -1) }
                    } label: {
                        Label("Move up", systemImage: "arrow.up")
                    }
                    .disabled(index == 0)
                    
                    Button {
                        update { $0.move(rowWithID: rowID, by: 1) }
                    } label: {
                        Label("Move down", systemImage: "arrow.down")
                    }
                    .disabled(index == layout.rows.count - 1)
                } footer: {
                    Text("Row \(index + 1) of \(layout.rows.count)")
                }
                
                Section {
                    Button(role: .destructive) {
                        update { $0.remove(rowWithID: rowID) }
                        onDone()
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
            .navigationTitle(row.displayName)
        } else {
            Text("This row was removed.")
        }
    }
    
    private func update(_ change: (inout RowLayout) -> Void) {
        var layout = layout
        change(&layout)
        layoutValue = layout.storedValue
    }
}

/// Ticker entry for a new stock row.
struct StockTickerView: View {
    let rowID: RowConfig.ID?
    let onDone: () -> Void
    
    var body: some View {
        List {
            Section {
                TickerField(rowID: rowID, initialTicker: "", onSaved: onDone)
            } header: {
                Text("Ticker")
            } footer: {
                Text("Yahoo Finance ticker. Add .AX for ASX stocks, e.g. AXQ.AX")
            }
        }
        .navigationTitle("Stock")
    }
}

/// Text field that saves a ticker on submit: to an existing stock row,
/// or as a new stock row when `rowID` is nil.
struct TickerField: View {
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    let rowID: RowConfig.ID?
    let initialTicker: String
    let onSaved: (() -> Void)?
    
    @State private var draft = ""
    @State private var problem: String?
    
    var body: some View {
        TextField("e.g. AXQ.AX", text: $draft)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .onAppear { draft = initialTicker }
            .onSubmit(save)
        if let problem {
            Text(problem)
                .foregroundColor(.red)
        }
    }
    
    private func save() {
        var layout = RowLayout(storedValue: layoutValue)
        // Unchanged ticker on an existing row: nothing to do
        if let rowID, AppSettings.normalizedTicker(draft) == layout.row(withID: rowID)?.ticker {
            problem = nil
            return
        }
        if let message = layout.tickerProblem(draft, excluding: rowID) {
            problem = message
            return
        }
        if let rowID {
            layout.setTicker(draft, forRow: rowID)
        } else {
            layout.add(.stock, ticker: draft)
        }
        layoutValue = layout.storedValue
        problem = nil
        draft = AppSettings.normalizedTicker(draft)
        onSaved?()
    }
}
