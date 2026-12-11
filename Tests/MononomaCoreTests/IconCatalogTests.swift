import XCTest
@testable import MononomaCore
final class IconCatalogTests: XCTestCase {
    func testCatalog() {
        XCTAssertEqual(IconCatalog.all.count, 120)
        XCTAssertEqual(Set(IconCatalog.all.map { $0.id }).count, 120)
        XCTAssertEqual(Set(IconCatalog.all.map { $0.group }).count, 12)
    }
    func testAutoName() throws {
        let record = try QuickEntry.make(name: "", choice: .interested, amount: "", iconID: "ST-003")
        XCTAssertEqual(record.name, "万年筆")
        XCTAssertEqual(record.iconID, "ST-003")
    }
    func testExplicitNameWins() throws {
        XCTAssertEqual(try QuickEntry.make(name: "青い万年筆", choice: .interested, amount: "", iconID: "ST-003").name, "青い万年筆")
    }
}
