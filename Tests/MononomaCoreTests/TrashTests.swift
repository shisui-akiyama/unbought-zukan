import Foundation
import XCTest
@testable import MononomaCore
final class TrashTests: XCTestCase {
    func testTrashAndRestorePreservesRecord() throws {
        var record = try QuickEntry.make(name: "本", choice: .purchased, amount: "100")
        try record.setBeloved(true)
        let id = record.id, history = record.history
        record.moveToTrash()
        XCTAssertTrue(GalleryFilter.apply([record]).isEmpty)
        record.restoreFromTrash()
        XCTAssertEqual(record.id, id)
        XCTAssertEqual(record.history, history)
        XCTAssertTrue(record.isBeloved)
        XCTAssertEqual(GalleryFilter.apply([record], kind: .beloved).count, 1)
    }
    func testTrashDateStable() {
        var record = ObjectRecord(name: "本")
        let date = Date(timeIntervalSince1970: 100)
        record.moveToTrash(at: date)
        record.moveToTrash(at: Date())
        XCTAssertEqual(record.deletedAt, date)
    }
    func testTrashRoundTrip() throws {
        var record = ObjectRecord(name: "本")
        record.moveToTrash()
        let decoded = try JSONDecoder().decode(ObjectRecord.self, from: JSONEncoder().encode(record))
        XCTAssertTrue(decoded.isDeleted)
    }
}
