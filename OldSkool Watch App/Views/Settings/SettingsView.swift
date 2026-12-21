import SwiftUI

/// Screens inside Settings
enum SettingsRoute: Hashable {
    case editRow(RowConfig.ID)
    case addRow
    case addStock
}

/// Opened with a long press on the main screen. Lists the rows in order;
/// rows can be dragged, swiped away, opened to edit, or added.
struct SettingsView: View {
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    @State private var path: [SettingsRoute] = []
    @State private var isConfirmingReset = false
    
    private var layout: RowLayout { RowLayout(storedValue: layoutValue) }
    
    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    ForEach(layout.rows) { row in
                        NavigationLink(value: SettingsRoute.editRow(row.id)) {
                            RowSummary(row: row)
                        }
                    }
                    .onMove { source, destination in
                        update { $0.move(fromOffsets: source, toOffset: destination) }
                    }
                    .onDelete { offsets in
                        update { $0.remove(atOffsets: offsets) }
                    }
                } header: {
                    Text("Rows")
                } footer: {
                    if layout.rows.count > RowLayout.maxRows {
                        // Layouts saved before the 9-row limit can have more
                        Text("\(layout.rows.count) rows. Complications show the first \(RowLayout.maxRows): remove \(layout.rows.count - RowLayout.maxRows) to include them all.")
                    } else {
                        Text("\(layout.rows.count) of \(RowLayout.maxRows). Hold and drag to reorder, swipe to remove.")
                    }
                }
                
                Section {
                    NavigationLink(value: SettingsRoute.addRow) {
                        Label("Add row", systemImage: "plus")
                    }
                    .disabled(layout.addableKinds.isEmpty)
                } footer: {
                    if layout.isFull {
                        Text("Remove a row to add another.")
                    }
                }
                
                Section {
                    Button("Reset rows", role: .destructive) {
                        isConfirmingReset = true
                    }
                    .disabled(layout.isStandard)
                } footer: {
                    Text("Back to the default rows and order, with \(AppSettings.defaultStockTicker).")
                }
                #if PERSONAL_BUILD
                KeepAwakeSection()
                #endif
            }
            .navigationTitle("Rows")
            .confirmationDialog("Reset rows?", isPresented: $isConfirmingReset) {
                Button("Reset", role: .destructive) {
                    layoutValue = RowLayout.standard().storedValue
                }
            } message: {
                Text("Your rows and stocks are replaced with the defaults.")
            }
            .navigationDestination(for: SettingsRoute.self) { route in
                switch route {
                case .editRow(let id):
                    RowEditorView(rowID: id) { path.removeAll() }
                case .addRow:
                    AddRowView { path.removeAll() }
                case .addStock:
                    StockTickerView(rowID: nil) { path.removeAll() }
                }
            }
        }
        .font(.system(.body, design: .monospaced))
        .tint(TerminalTheme.primaryTextColor)
    }
    
    private func update(_ change: (inout RowLayout) -> Void) {
        var layout = layout
        change(&layout)
        layoutValue = layout.storedValue
    }
}

/// A row as it appears in Settings lists, e.g. "STEP Steps".
struct RowSummary: View {
    let row: RowConfig
    
    var body: some View {
        HStack {
            Text(row.kind.symbol)
            Text(row.displayName)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

#if PERSONAL_BUILD
/// Personal builds only: the switch for `KeepAwakeSession`.
private struct KeepAwakeSection: View {
    @AppStorage(KeepAwakeSession.storageKey) private var keepAwake = false
    @ObservedObject private var session = KeepAwakeSession.shared

    var body: some View {
        Section {
            Toggle("Always on", isOn: $keepAwake)
                .onChange(of: keepAwake) {
                    if keepAwake {
                        Task {
                            await session.startIfEnabled()
                            BatteryLog.shared.record("alwaysOnSwitchedOn")
                        }
                    } else {
                        session.stop()
                        BatteryLog.shared.record("alwaysOnSwitchedOff")
                    }
                }
        } footer: {
            if let problem = session.problem, keepAwake, !session.isRunning {
                Text(problem)
            } else {
                Text("Keeps OldSkool on screen using a workout session. Uses more battery. Personal builds only.")
            }
        }
    }
}
#endif
