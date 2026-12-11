import Foundation
import XCTest
@testable import MononomaCore
final class RecordStoreTests: XCTestCase {
    func testPersistence() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RecordStore(fileURL: directory.appendingPathComponent("records.json"))
        XCTAssertTrue(try store.load().isEmpty)
        let item = ObjectRecord(name: "万年筆", isBeloved: true)
        try store.save([item])
        XCTAssertEqual(try store.load().first?.id, item.id)
        XCTAssertEqual(try store.load().first?.isBeloved, true)
    }
    func testCorruptFileIsNotSilentlyReset() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        try Data("invalid".utf8).write(to: url)
        XCTAssertThrowsError(try RecordStore(fileURL: url).load())
    }
}
