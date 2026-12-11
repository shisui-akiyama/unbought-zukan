import SwiftUI
@main struct MononomaApp: App {
    var body: some Scene { WindowGroup { TabView {
        page("ホーム", "house", "選ぶことから、好きを知る。")
        page("図鑑", "book", "物との出会いを記録する")
        page("好きを知る", "heart", "自分の好みを見つける")
        page("発信", "square.and.pencil", "好きなものを言葉にする")
        page("読み物", "books.vertical", "新しい魅力に出会う")
    }.tint(Color(red: 0.39, green: 0.55, blue: 0.48)) } }
    private func page(_ title: String, _ symbol: String, _ subtitle: String) -> some View {
        NavigationStack { VStack(spacing: 16) { Image(systemName: symbol).font(.largeTitle); Text(subtitle) }.navigationTitle(title) }.tabItem { Label(title, systemImage: symbol) }
    }
}
