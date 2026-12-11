import SwiftUI
import MononomaCore

enum DetailError: Error { case missingRecord }
struct RecordDetailView: View {
    @State var record: ObjectRecord
    let save: (ObjectRecord) throws -> Void
    @State private var choice: Choice = .interested
    @State private var amount = ""
    @State private var errorMessage: String?
    @State private var editingMetadata = false
    @State private var confirmingTrash = false
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Form {
            Section("基本情報") {
                Text(record.name)
                if let category = record.category { Text("分類：\(category)") }
                if !record.tags.isEmpty { Text(record.tags.joined(separator: " · ")).font(.caption) }
                Button("基本情報を編集") { editingMetadata = true }
                Picker("所有状態", selection: Binding(get: { record.ownership }, set: { state in
                    var next = record
                    next.setOwnership(state)
                    commit(next)
                })) {
                    ForEach(Ownership.allCases, id: \.self) { state in Text(ownershipTitle(state)).tag(state) }
                }
                Toggle("愛用品", isOn: Binding(get: { record.isBeloved }, set: { value in
                    var next = record
                    do { try next.setBeloved(value); commit(next) }
                    catch { errorMessage = "愛用品は所有している物に設定できます。" }
                })).disabled(record.ownership != .owned)
            }
            Section("所有履歴") {
                ForEach(Array(record.ownershipHistory.enumerated()), id: \.offset) { _, event in
                    VStack(alignment: .leading) {
                        Text(ownershipTitle(event.state))
                        Text(event.date.formatted(date: .abbreviated, time: .shortened)).font(.caption)
                    }
                }
            }
            Section("選択履歴") {
                ForEach(Array(record.history.enumerated()), id: \.offset) { _, event in
                    VStack(alignment: .leading) {
                        Text(title(event.choice))
                        Text(event.date.formatted(date: .abbreviated, time: .shortened)).font(.caption)
                        if let price = event.price { Text(price.formatted(.currency(code: "JPY"))) }
                    }
                }
            }
            Section("選択を追加") {
                Picker("選択", selection: $choice) {
                    ForEach([Choice.interested, .skipped, .purchased, .admired], id: \.self) { value in Text(title(value)).tag(value) }
                }
                TextField("価格（任意・円）", text: $amount).keyboardType(.numberPad)
                Button("履歴に追加") {
                    do {
                        let next = try RecordEditing.appendingChoice(to: record, choice: choice, amount: amount)
                        if commit(next) { amount = "" }
                    } catch { errorMessage = "価格は0以上の整数で入力してください。" }
                }
            }
            Section { Button("ゴミ箱へ移動", role: .destructive) { confirmingTrash = true } }
            if let errorMessage { Text(errorMessage).foregroundStyle(.secondary) }
        }.navigationTitle(record.name)
        .confirmationDialog("ゴミ箱へ移動しますか？", isPresented: $confirmingTrash, titleVisibility: .visible) {
            Button("移動", role: .destructive) {
                var next = record
                next.moveToTrash()
                if commit(next) { dismiss() }
            }
        } message: { Text("履歴を含めてゴミ箱から復元できます。") }
        .sheet(isPresented: $editingMetadata) { MetadataEditor(record: record, save: { next in
            try save(next)
            record = next
            errorMessage = nil
        }) }
    }
    @discardableResult private func commit(_ next: ObjectRecord) -> Bool {
        do { try save(next); record = next; errorMessage = nil; return true }
        catch { errorMessage = "保存できませんでした。記録は変更されていません。"; return false }
    }
    private func ownershipTitle(_ state: Ownership) -> String {
        switch state {
        case .unknown: return "未設定"
        case .owned: return "所有している"
        case .none: return "所有していない"
        case .former: return "以前所有していた"
        }
    }
    private func title(_ choice: Choice) -> String {
        switch choice {
        case .interested: return "気になる"
        case .skipped: return "見送り"
        case .purchased: return "購入"
        case .admired: return "持たずに楽しむ"
        }
    }
}
