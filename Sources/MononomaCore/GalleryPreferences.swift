import Foundation
public enum GalleryDisplayMode: String, Codable, CaseIterable, Sendable {
    case exhibition, list, simple
    public var title: String {
        switch self { case .exhibition: return "展示"; case .list: return "一覧"; case .simple: return "簡易" }
    }
}
public enum GallerySort: String, CaseIterable, Sendable {
    case recent, oldest, name
    public var title: String {
        switch self { case .recent: return "登録順（新しい順）"; case .oldest: return "登録順（古い順）"; case .name: return "名前順" }
    }
    public func apply(_ records: [ObjectRecord]) -> [ObjectRecord] {
        switch self {
        case .recent: return Array(records.reversed())
        case .oldest: return records
        case .name: return records.sorted {
            let result = $0.name.localizedStandardCompare($1.name)
            return result == .orderedSame ? $0.id.uuidString < $1.id.uuidString : result == .orderedAscending
        }
        }
    }
}
public enum GalleryPreferences {
    public static func decode(_ raw: String) -> [String: GalleryDisplayMode] {
        (try? JSONDecoder().decode([String: GalleryDisplayMode].self, from: Data(raw.utf8))) ?? [:]
    }
    public static func encode(_ modes: [String: GalleryDisplayMode]) -> String {
        guard let data = try? JSONEncoder().encode(modes) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }
}
