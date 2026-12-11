import SwiftUI
import MononomaCore
struct TrashView: View {
    @Environment(\.dismiss) private var dismiss
    let records: [ObjectRecord]
    let restore: (UUID) throws -> Void
    @State private var message: String?
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(records) { record in
                        VStack(alignment: .leading) {
                            Text(record.name)
                            if let date = record.deletedAt { Text(date.formatted(date: .abbreviated, time: .shortened)).font(.caption) }
                            Button("復元") {
                                do { try restore(record.id); message = nil }
                                catch { message = "復元できませんでした。記録は保持されています。" }
                            }.buttonStyle(.bordered)
                        }
                    }
                } footer: { Text("ゴミ箱の記録は通常の図鑑に表示されません。現在は自動削除されません。") }
                if let message { Text(message) }
            }.overlay { if records.isEmpty { ContentUnavailableView("ゴミ箱は空です", systemImage: "trash") } }
            .navigationTitle("ゴミ箱")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("閉じる") { dismiss() } } }
        }
    }
}
