import XCTest
@testable import MononomaCore
final class OwnershipTests: XCTestCase {
    func testPurchaseAndReleasePreserveChoice() throws {
        var item = try QuickEntry.make(name: "本", choice: .purchased, amount: "")
        XCTAssertEqual(item.ownership, .owned)
        try item.setBeloved(true)
        item.setOwnership(.former)
        XCTAssertFalse(item.isBeloved)
        XCTAssertEqual(item.history.count, 1)
        XCTAssertEqual(item.ownershipHistory.map { $0.state }, [.owned, .former])
    }
    func testGiftOwnershipWithoutPurchase() throws {
        var item = ObjectRecord(name: "贈り物")
        item.setOwnership(.owned)
        try item.setBeloved(true)
        XCTAssertTrue(item.history.isEmpty)
        XCTAssertTrue(item.isBeloved)
    }
    func testUnownedCannotBeBeloved() {
        var item = ObjectRecord(name: "花瓶")
        XCTAssertThrowsError(try item.setBeloved(true))
    }
}
