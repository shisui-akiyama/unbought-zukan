import XCTest
@testable import MononomaCore
final class RecordEditingTests: XCTestCase {
    func testAppendPreservesOriginalAndIdentity() throws {
        let original = try QuickEntry.make(name: "本", choice: .skipped, amount: "1000")
        let updated = try RecordEditing.appendingChoice(to: original, choice: .purchased, amount: "900")
        XCTAssertEqual(original.history.count, 1)
        XCTAssertEqual(updated.history.count, 2)
        XCTAssertEqual(original.id, updated.id)
        XCTAssertEqual(updated.history.last?.price, 900)
    }
    func testInvalidPriceRejected() {
        XCTAssertThrowsError(try RecordEditing.appendingChoice(to: ObjectRecord(name: "本"), choice: .purchased, amount: "-1"))
    }
}
