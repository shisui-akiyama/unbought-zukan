import Foundation
public enum RecordEditing {
    public static func appendingChoice(to record: ObjectRecord, choice: Choice, amount: String, date: Date = Date()) throws -> ObjectRecord {
        let raw = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        var price: Int64?
        if !raw.isEmpty {
            guard let value = Int64(raw), value >= 0 else { throw QuickEntryError.invalidAmount }
            price = value
        }
        var next = record
        next.append(try ChoiceEvent(choice: choice, date: date, price: price))
        return next
    }
}
