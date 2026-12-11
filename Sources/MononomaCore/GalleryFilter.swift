import Foundation
public enum GalleryKind: String, CaseIterable, Sendable {
    case all, interested, skipped, purchased, beloved, admired
    public func matches(_ record: ObjectRecord) -> Bool {
        switch self {
        case .all: return true
        case .interested: return record.history.last?.choice == .interested
        case .skipped: return record.history.last?.choice == .skipped
        case .purchased: return record.history.last?.choice == .purchased
        case .beloved: return record.isBeloved && record.ownership == .owned
        case .admired: return record.history.last?.choice == .admired && record.ownership != .owned
        }
    }
}
public enum GalleryFilter {
    public static func apply(_ records: [ObjectRecord], kind: GalleryKind = .all, query: String = "", group: String? = nil, tag: String? = nil) -> [ObjectRecord] {
        let terms = query.split(whereSeparator: { $0.isWhitespace }).map { String($0) }
        return records.filter { record in
            guard !record.isDeleted, kind.matches(record) else { return false }
            let icon = IconCatalog.find(record.iconID)
            guard group == nil || record.category == group else { return false }
            if let tag, !record.tags.contains(tag) { return false }
            let fields = [record.name, icon?.name ?? "", record.category ?? ""] + record.tags
            return terms.allSatisfy { term in
                fields.contains { $0.range(of: term, options: [.caseInsensitive, .widthInsensitive, .diacriticInsensitive]) != nil }
            }
        }
    }
}
