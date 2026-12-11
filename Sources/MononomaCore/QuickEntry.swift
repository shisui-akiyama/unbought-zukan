import Foundation
public enum QuickEntryError: Error { case missingName, invalidAmount }
public enum QuickEntry {
    public static func make(name: String, choice: Choice, amount: String, date: Date = Date(), iconID: String? = nil) throws -> ObjectRecord {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let icon = IconCatalog.find(iconID)
        guard !clean.isEmpty || icon != nil else { throw QuickEntryError.missingName }
        let raw = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        var price: Int64?
        if !raw.isEmpty {
            guard let value = Int64(raw), value >= 0 else { throw QuickEntryError.invalidAmount }
            price = value
        }
        var record = ObjectRecord(name: clean.isEmpty ? (icon?.name ?? clean) : clean)
        record.iconID = icon?.id
        record.append(try ChoiceEvent(choice: choice, date: date, price: price))
        return record
    }
}
