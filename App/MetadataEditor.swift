import SwiftUI
import MononomaCore
struct MetadataEditor: View {
    @Environment(\.dismiss) private var dismiss
    let record: ObjectRecord
    let save: (ObjectRecord) throws -> Void
    @State private var name: String
    @State private var iconID: String?
    @State private var category: String
    @State private var tags: String
    @State private var errorMessage: String?
    init(record: ObjectRecord, save: @escaping (ObjectRecord) throws -> Void) {
        self.record = record; self.save = save
        _name = State(initialValue: record.name)
        _iconID = State(initialValue: record.iconID)
        _category = State(initialValue: record.customCategory ?? "")
        _tags = State(initialValue: record.tags.joined(separator: "、"))
    }
    var body: some View {
        NavigationStack {
            Form {
                TextField("名前", text: $name)
                IconPicker(selection: $iconID)
                TextField("独自分類（任意）", text: $category)
                Text("空欄の場合はアイコンの分類を使用します。").font(.caption)
                TextField("タグ（読点区切り）", text: $tags)
                if let errorMessage { Text(errorMessage).foregroundStyle(.secondary) }
            }.navigationTitle("基本情報を編集")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("保存") {
                        var next = record
                        do {
                            try next.setMetadata(name: name, iconID: iconID, category: category, tags: tags.components(separatedBy: "、"))
                            try save(next)
                            dismiss()
                        } catch MetadataError.invalidName { errorMessage = "名前は1〜200文字で入力してください。" }
                        catch MetadataError.invalidCategory { errorMessage = "分類は80文字以内で入力してください。" }
                        catch MetadataError.invalidTags { errorMessage = "タグは30個まで、各80文字以内です。" }
                        catch { errorMessage = "保存できませんでした。入力内容は保持されています。" }
                    } }
                }
        }
    }
}
