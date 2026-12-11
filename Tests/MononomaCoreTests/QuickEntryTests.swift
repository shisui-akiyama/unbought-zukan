import XCTest
@testable import MononomaCore
final class QuickEntryTests: XCTestCase {
    func testOptionalPrice() throws {
        let record = try QuickEntry.make(name: " 花瓶 ", choice: .admired, amount: "")
        XCTAssertEqual(record.name, "花瓶")
        XCTAssertNil(record.history.first?.price)
    }
    func testZeroPrice() throws {
        XCTAssertEqual(try QuickEntry.make(name: "本", choice: .purchased, amount: "0").history.first?.price, 0)
    }
    func testInvalidInput() {
        XCTAssertThrowsError(try QuickEntry.make(name: " ", choice: .interested, amount: ""))
        XCTAssertThrowsError(try QuickEntry.make(name: "本", choice: .skipped, amount: "-1"))
        XCTAssertThrowsError(try QuickEntry.make(name: "本", choice: .skipped, amount: "abc"))
    }
}
