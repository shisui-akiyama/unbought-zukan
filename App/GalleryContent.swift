import SwiftUI
import MononomaCore

struct GalleryContent<Destination: View>: View {
    let records: [ObjectRecord]
    let mode: GalleryDisplayMode
    @ViewBuilder let destination: (ObjectRecord) -> Destination
    var body: some View {
        if mode == .exhibition {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                    ForEach(records) { record in
                        NavigationLink { destination(record) } label: {
                            VStack(spacing: 10) {
                                LineIcon(id: record.iconID, size: 64)
                                    .frame(maxWidth: .infinity).frame(height: 112)
                                    .background(Color.accentColor.opacity(0.09))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                Text(record.name).font(.subheadline).lineLimit(2)
                                if let choice = record.history.last?.choice { Text(label(choice)).font(.caption).foregroundStyle(.secondary) }
                            }.frame(maxWidth: .infinity).padding(10)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
                        }.buttonStyle(.plain)
                    }
                }.padding()
            }
        } else {
            List(records) { record in
                NavigationLink { destination(record) } label: {
                    HStack(spacing: 12) {
                        LineIcon(id: record.iconID, size: mode == .simple ? 24 : 36).frame(width: 36)
                        VStack(alignment: .leading) {
                            Text(record.name)
                            if mode == .list {
                                if let group = record.category { Text(group).font(.caption).foregroundStyle(.secondary) }
                                if !record.tags.isEmpty { Text(record.tags.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary) }
                                if let event = record.history.last {
                                    Text(label(event.choice)).font(.caption).foregroundStyle(.secondary)
                                    if let price = event.price { Text(price.formatted(.currency(code: "JPY"))).font(.caption) }
                                }
                            }
                        }
                        Spacer(minLength: 0)
                        if record.isBeloved { Image(systemName: "heart").accessibilityLabel("愛用品") }
                    }.frame(minHeight: 44)
                }
            }
        }
    }
    private func symbol(_ record: ObjectRecord) -> some View {
        Image(systemName: IconCatalog.find(record.iconID)?.symbol ?? "square.dashed")
            .foregroundStyle(Color.accentColor).accessibilityHidden(true)
    }
}
