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
public enum RecordError: Error { case invalidPrice }
public struct ObjectRecord: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var isBeloved: Bool
    public private(set) var history: [ChoiceEvent]
    public init(id: UUID = UUID(), name: String, isBeloved: Bool = false) {
        self.id = id; self.name = name; self.isBeloved = isBeloved; self.history = []
    }
    public mutating func append(_ event: ChoiceEvent) { history.append(event) }
}
