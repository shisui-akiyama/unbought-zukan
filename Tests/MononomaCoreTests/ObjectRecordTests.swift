import XCTest
@testable import MononomaCore
final class ObjectRecordTests: XCTestCase {
    func testHistoryPreservesIdentity() throws {
        var item = ObjectRecord(name: "万年筆")
        let id = item.id
        try item.append(ChoiceEvent(choice: .skipped, date: Date(), price: 4500))
        try item.append(ChoiceEvent(choice: .purchased, date: Date(), price: 4000))
        XCTAssertEqual(item.id, id)
        XCTAssertEqual(item.history.map(\.choice), [.skipped, .purchased])
    }
    func testUnknownAndZeroDiffer() throws {
        XCTAssertNil(try ChoiceEvent(choice: .admired, date: Date()).price)
        XCTAssertEqual(try ChoiceEvent(choice: .purchased, date: Date(), price: 0).price, 0)
    }
    func testNegativePriceRejected() { XCTAssertThrowsError(try ChoiceEvent(choice: .purchased, date: Date(), price: -1)) }
    func testRoundTrip() throws {
        let item = ObjectRecord(name: "花瓶", isBeloved: true)
        let decoded = try JSONDecoder().decode(ObjectRecord.self, from: JSONEncoder().encode(item))
        XCTAssertEqual(decoded.id, item.id); XCTAssertTrue(decoded.isBeloved)
    }
}
