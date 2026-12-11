import SwiftUI
import MononomaCore
struct IconPicker: View {
    @Binding var selection: String?
    @State private var expanded = false
    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            Button("アイコンなし") { selection = nil }
            ForEach(Array(Set(IconCatalog.all.map(\.group))).sorted(), id: \.self) { group in
                Text(group).font(.caption)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))]) {
                    ForEach(IconCatalog.all.filter { $0.group == group }) { item in
                        Button { selection = item.id } label: {
                            VStack {
                                LineIcon(id: item.id, size: 32)
                                Text(item.name).font(.caption2)
                            }.frame(minHeight: 52).padding(4)
                            .background(selection == item.id ? Color.accentColor.opacity(0.18) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }.buttonStyle(.plain).accessibilityAddTraits(selection == item.id ? .isSelected : [])
                    }
                }
            }
        } label: {
            HStack { LineIcon(id: selection, size: 28); Text(IconCatalog.find(selection)?.name ?? "アイコンを選ぶ") }
        }
    }
}
