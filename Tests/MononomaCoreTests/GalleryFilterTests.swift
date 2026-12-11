import XCTest
@testable import MononomaCore
final class GalleryFilterTests: XCTestCase {
    func testLatestChoiceControlsGallery() throws {
        var item = try QuickEntry.make(name: "本", choice: .skipped, amount: "")
        item.append(try ChoiceEvent(choice: .purchased, date: Date()))
        XCTAssertTrue(GalleryFilter.apply([item], kind: .skipped).isEmpty)
        XCTAssertEqual(GalleryFilter.apply([item], kind: .purchased).count, 1)
    }
    func testBelovedIndependentOfPurchase() throws {
        var item = ObjectRecord(name: "贈り物")
        item.setOwnership(.owned)
        try item.setBeloved(true)
        XCTAssertEqual(GalleryFilter.apply([item], kind: .beloved).count, 1)
    }
    func testSearchAndGroup() throws {
        let item = try QuickEntry.make(name: "ＡＢＣ", choice: .interested, amount: "", iconID: "ST-003")
        XCTAssertEqual(GalleryFilter.apply([item], query: "abc 万年筆", group: "文房具").count, 1)
        XCTAssertTrue(GalleryFilter.apply([item], query: "abc", group: "本").isEmpty)
    }
    func testAdmiredExcludesOwned() throws {
        var item = try QuickEntry.make(name: "花瓶", choice: .admired, amount: "")
        XCTAssertEqual(GalleryFilter.apply([item], kind: .admired).count, 1)
        item.setOwnership(.owned)
        XCTAssertTrue(GalleryFilter.apply([item], kind: .admired).isEmpty)
    }
}
