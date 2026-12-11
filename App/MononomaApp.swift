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
    private var store: RecordStore {
        RecordStore(fileURL: URL.applicationSupportDirectory.appendingPathComponent("Mononoma/records.json"))
    }
    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 20) {
                    Text("選ぶことから、好きを知る。")
                    Button("簡易登録") { showingEntry = true }.buttonStyle(.borderedProminent).disabled(!loaded)
                    Text("記録：\(records.count)件")
                    if !loaded { Button("読み込みを再試行", action: load) }
                }.navigationTitle("ホーム")
            }.tabItem { Label("ホーム", systemImage: "house") }
            NavigationStack {
                List(records) { record in
                    NavigationLink { RecordDetailView(record: record) { updated in
                        guard let index = records.firstIndex(where: { $0.id == updated.id }) else { throw DetailError.missingRecord }
                        var next = records
                        next[index] = updated
                        try store.save(next)
                        records = next
                    } } label: {
                    VStack(alignment: .leading) {
                        Label(record.name, systemImage: IconCatalog.find(record.iconID)?.symbol ?? "square.dashed")
                        if let event = record.history.last {
                            Text(label(event.choice)).font(.caption).foregroundStyle(.secondary)
                            if let price = event.price { Text(price.formatted(.currency(code: "JPY"))).font(.caption) }
                        }
                    }
                    }
                }.navigationTitle("図鑑")
            }.tabItem { Label("図鑑", systemImage: "book") }
            page("好きを知る", "heart")
            page("発信", "square.and.pencil")
            page("読み物", "books.vertical")
        }
        .tint(Color(red: 0.39, green: 0.55, blue: 0.48))
        .task { if !loaded { load() } }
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
private func label(_ choice: Choice) -> String {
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
