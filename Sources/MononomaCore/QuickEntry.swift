import Foundation
public enum QuickEntryError: Error { case missingName, invalidAmount }
public enum QuickEntry {
    public static func make(name: String, choice: Choice, amount: String, date: Date = Date()) throws -> ObjectRecord {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { throw QuickEntryError.missingName }
        let raw = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        var price: Int64?
        if !raw.isEmpty {
            guard let value = Int64(raw), value >= 0 else { throw QuickEntryError.invalidAmount }
            price = value
        }
        var record = ObjectRecord(name: clean)
        record.append(try ChoiceEvent(choice: choice, date: date, price: price))
        return record
    }
}
