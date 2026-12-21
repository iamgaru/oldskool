import SwiftUI

/// Lists the row types that can still be added.
struct AddRowView: View {
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    let onDone: () -> Void
    
    private var layout: RowLayout { RowLayout(storedValue: layoutValue) }
    
    var body: some View {
        List {
            ForEach(layout.addableKinds) { kind in
                if kind == .stock {
                    NavigationLink(value: SettingsRoute.addStock) {
                        label(for: kind)
                    }
                } else {
                    Button {
                        var layout = layout
                        layout.add(kind)
                        layoutValue = layout.storedValue
                        onDone()
                    } label: {
                        label(for: kind)
                    }
                }
            }
        }
        .navigationTitle("Add")
    }
    
    private func label(for kind: WidgetKind) -> some View {
        HStack {
            Text(kind.symbol)
            Text(kind.displayName)
        }
    }
}
