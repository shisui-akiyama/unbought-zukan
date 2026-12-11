import Foundation
public enum Choice: String, Codable, Sendable { case interested, skipped, purchased, admired }
public struct ChoiceEvent: Codable, Equatable, Sendable {
    public let choice: Choice
    public let date: Date
    public let price: Int64?
    public init(choice: Choice, date: Date, price: Int64? = nil) throws {
        guard price.map({ $0 >= 0 }) ?? true else { throw RecordError.invalidPrice }
        self.choice = choice; self.date = date; self.price = price
    }
}
public enum MetadataError: Error { case invalidName, invalidCategory, invalidTags }
public enum RecordError: Error { case invalidPrice, belovedRequiresOwnership }
public enum Ownership: String, Codable, CaseIterable, Sendable { case unknown, owned, none, former }
public struct OwnershipEvent: Codable, Sendable {
    public let state: Ownership
    public let date: Date
    public init(state: Ownership, date: Date) { self.state = state; self.date = date }
}
public struct ObjectRecord: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var iconID: String?
    public private(set) var deletedAt: Date?
    public var isDeleted: Bool { deletedAt != nil }
    public mutating func moveToTrash(at date: Date = Date()) { if deletedAt == nil { deletedAt = date } }
    public mutating func restoreFromTrash() { deletedAt = nil }
    public var customCategory: String?
    private var storedTags: [String]?
    public var tags: [String] { storedTags ?? [] }
    public var category: String? { customCategory ?? IconCatalog.find(iconID)?.group }
    public mutating func setMetadata(name: String, iconID: String?, category: String, tags: [String]) throws {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, clean.count <= 200 else { throw MetadataError.invalidName }
        let cat = category.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cat.count <= 80 else { throw MetadataError.invalidCategory }
        var seen = Set<String>()
        let normalized = tags.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.filter { seen.insert($0.folding(options: [.caseInsensitive, .widthInsensitive], locale: Locale(identifier: "ja_JP"))).inserted }
        guard normalized.count <= 30, normalized.allSatisfy({ $0.count <= 80 }) else { throw MetadataError.invalidTags }
        self.name = clean; self.iconID = iconID; self.customCategory = cat.isEmpty ? nil : cat; self.storedTags = normalized
    }
    public private(set) var isBeloved: Bool
    private var ownershipEvents: [OwnershipEvent]?
    public var ownershipHistory: [OwnershipEvent] { ownershipEvents ?? [] }
    public var ownership: Ownership { ownershipHistory.last?.state ?? (isBeloved ? .owned : .unknown) }
    public private(set) var history: [ChoiceEvent]
    public init(id: UUID = UUID(), name: String, isBeloved: Bool = false) {
        self.id = id; self.name = name; self.isBeloved = isBeloved; self.history = []; self.ownershipEvents = isBeloved ? [OwnershipEvent(state: .owned, date: Date())] : []
    }
    public mutating func append(_ event: ChoiceEvent) {
        history.append(event)
        if event.choice == .purchased { setOwnership(.owned, date: event.date) }
    }
    public mutating func setOwnership(_ state: Ownership, date: Date = Date()) {
        guard state != ownership else { return }
        ownershipEvents = ownershipHistory + [OwnershipEvent(state: state, date: date)]
        if state != .owned { isBeloved = false }
    }
    public mutating func setBeloved(_ value: Bool) throws {
        guard !value || ownership == .owned else { throw RecordError.belovedRequiresOwnership }
        isBeloved = value
    }
}
