import SwiftUI
import MononomaCore

@main struct MononomaApp: App {
    var body: some Scene { WindowGroup { RootView() } }
}
struct RootView: View {
    @State private var records: [ObjectRecord] = []
    @State private var loaded = false
    @State private var errorMessage: String?
    @State private var showingEntry = false
    @State private var showingTrash = false
    private var activeRecords: [ObjectRecord] { records.filter { !$0.isDeleted } }
    @State private var galleryKind: GalleryKind = .all
    @State private var galleryQuery = ""
    @State private var galleryGroup: String?
    @State private var galleryTag: String?
    @AppStorage("gallery.displayModes") private var displayModes = ""
    @AppStorage("gallery.sort") private var gallerySort: GallerySort = .recent
    private var galleryMode: GalleryDisplayMode { GalleryPreferences.decode(displayModes)[galleryKind.rawValue] ?? .list }
    private var visibleRecords: [ObjectRecord] { gallerySort.apply(GalleryFilter.apply(records, kind: galleryKind, query: galleryQuery, group: galleryGroup, tag: galleryTag)) }
    private var store: RecordStore {
        RecordStore(fileURL: URL.applicationSupportDirectory.appendingPathComponent("Mononoma/records.json"))
    }
    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 20) {
                    Text("選ぶことから、好きを知る。")
                    Button("簡易登録") { showingEntry = true }.buttonStyle(.borderedProminent).disabled(!loaded)
                    Text("記録：\(activeRecords.count)件")
                    if !loaded { Button("読み込みを再試行", action: load) }
                }.navigationTitle("ホーム")
            }.tabItem { Label("ホーム", systemImage: "house") }
            NavigationStack {
                GalleryContent(records: visibleRecords, mode: galleryMode) { record in
                    RecordDetailView(record: record) { updated in
                        guard let index = records.firstIndex(where: { $0.id == updated.id }) else { throw DetailError.missingRecord }
                        var next = records
                        next[index] = updated
                        try store.save(next)
                        records = next
                    }
                }.navigationTitle("図鑑")
                .searchable(text: $galleryQuery, prompt: "名前・アイコン・分類・タグ")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("ゴミ箱") { showingTrash = true }
                            Picker("表示方式", selection: Binding(get: { galleryMode }, set: { mode in
                                var modes = GalleryPreferences.decode(displayModes)
                                modes[galleryKind.rawValue] = mode
                                displayModes = GalleryPreferences.encode(modes)
                            })) {
                                ForEach(GalleryDisplayMode.allCases, id: \.self) { mode in Text(mode.title).tag(mode) }
                            }
                            Picker("並び替え", selection: $gallerySort) {
                                ForEach(GallerySort.allCases, id: \.self) { sort in Text(sort.title).tag(sort) }
                            }
                            Picker("物との関係", selection: $galleryKind) {
                                ForEach(GalleryKind.allCases, id: \.self) { kind in
                                    Text(galleryTitle(kind)).tag(kind)
                                }
                            }
                            Picker("分類", selection: $galleryGroup) {
                                Text("すべての分類").tag(nil as String?)
                                ForEach(Array(Set(IconCatalog.all.map(\.group) + activeRecords.compactMap(\.category))).sorted(), id: \.self) { group in
                                    Text(group).tag(Optional(group))
                                }
                            }
                            Picker("タグ", selection: $galleryTag) {
                                Text("すべてのタグ").tag(nil as String?)
                                ForEach(Array(Set(activeRecords.flatMap(\.tags))).sorted(), id: \.self) { tag in Text(tag).tag(Optional(tag)) }
                            }
                        } label: { Label("絞り込み", systemImage: "line.3.horizontal.decrease.circle") }
                    }
                }
                .overlay {
                    if visibleRecords.isEmpty {
                        ContentUnavailableView("該当する記録はありません", systemImage: "book")
                    }
                }
                .safeAreaInset(edge: .top) {
                    HStack {
                        Text(galleryTitle(galleryKind))
                        if let galleryGroup { Text(galleryGroup) }
                        if let galleryTag { Text(galleryTag) }
                        Spacer()
                        Text("\(visibleRecords.count)件")
                    }.font(.caption).padding(8).background(.bar)
                }
            }.tabItem { Label("図鑑", systemImage: "book") }
            page("好きを知る", "heart")
            page("発信", "square.and.pencil")
            page("読み物", "books.vertical")
        }
        .tint(Color(red: 0.39, green: 0.55, blue: 0.48))
        .task { if !loaded { load() } }
        .sheet(isPresented: $showingTrash) {
            TrashView(records: records.filter(\.isDeleted)) { id in
                guard let index = records.firstIndex(where: { $0.id == id && $0.isDeleted }) else { throw DetailError.missingRecord }
                var next = records
                next[index].restoreFromTrash()
                try store.save(next)
                records = next
            }
        }
        .sheet(isPresented: $showingEntry) { QuickEntryView { record in
            let next = records + [record]
            try store.save(next)
            records = next
        } }
        .alert("読み込みできませんでした", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("閉じる", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }
    private func load() {
        do { records = try store.load(); loaded = true }
        catch { loaded = false; errorMessage = "既存の記録を保護するため、登録を停止しています。" }
    }
    private func page(_ title: String, _ symbol: String) -> some View {
        NavigationStack { Text("準備中").navigationTitle(title) }.tabItem { Label(title, systemImage: symbol) }
    }
}
private func galleryTitle(_ kind: GalleryKind) -> String {
    switch kind {
    case .all: return "すべて"
    case .interested: return "気になる"
    case .skipped: return "見送り"
    case .purchased: return "購入"
    case .beloved: return "愛用品"
    case .admired: return "持たずに楽しむ"
    }
}
func label(_ choice: Choice) -> String {
    switch choice {
    case .interested: return "気になる"
    case .skipped: return "見送り"
    case .purchased: return "購入"
    case .admired: return "持たずに楽しむ"
    }
}
struct QuickEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var iconID: String?
    @State private var amount = ""
    @State private var choice: Choice = .interested
    @State private var errorMessage: String?
    let save: (ObjectRecord) throws -> Void
    var body: some View {
        NavigationStack {
            Form {
                TextField("物の名前（アイコンで補完可）", text: $name)
                IconPicker(selection: $iconID)
                Picker("選択", selection: $choice) {
                    ForEach([Choice.interested, .skipped, .purchased, .admired], id: \.self) { value in Text(label(value)).tag(value) }
                }
                TextField("価格（任意・円）", text: $amount).keyboardType(.numberPad)
                if let errorMessage { Text(errorMessage).foregroundStyle(.secondary) }
            }.navigationTitle("簡易登録")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("閉じる") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("保存") {
                    do { try save(QuickEntry.make(name: name, choice: choice, amount: amount, iconID: iconID)); dismiss() }
                    catch QuickEntryError.missingName { errorMessage = "名前またはアイコンを選んでください。" }
                    catch QuickEntryError.invalidAmount { errorMessage = "価格は0以上の整数で入力してください。" }
                    catch { errorMessage = "保存できませんでした。入力内容は保持されています。" }
                } }
            }
        }
    }
}
