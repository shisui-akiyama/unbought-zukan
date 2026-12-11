import Foundation
import XCTest
@testable import MononomaCore
final class MetadataTests: XCTestCase {
    func testEditPreservesHistory() throws {
        var record = try QuickEntry.make(name: "本", choice: .purchased, amount: "100")
        let id = record.id
        let history = record.history
        try record.setMetadata(name: " 古書 ", iconID: nil, category: "英国", tags: ["青", "青", " ABC ", "ＡＢＣ"])
        XCTAssertEqual(record.id, id)
        XCTAssertEqual(record.history, history)
        XCTAssertEqual(record.ownership, .owned)
        XCTAssertEqual(record.name, "古書")
        XCTAssertEqual(record.tags, ["青", "ABC"])
        XCTAssertEqual(GalleryFilter.apply([record], query: "古書 青", group: "英国", tag: "青").count, 1)
    }
    func testInvalidEditDoesNotMutate() throws {
        var record = ObjectRecord(name: "本")
        XCTAssertThrowsError(try record.setMetadata(name: "", iconID: nil, category: "新", tags: []))
        XCTAssertEqual(record.name, "本")
        XCTAssertNil(record.customCategory)
    }
    func testLegacyDecode() throws {
        let data = Data(#"{"id":"00000000-0000-0000-0000-000000000001","name":"本","isBeloved":false,"history":[]}"#.utf8)
        let record = try JSONDecoder().decode(ObjectRecord.self, from: data)
        XCTAssertTrue(record.tags.isEmpty)
        XCTAssertNil(record.customCategory)
    }
    func testMetadataRoundTrip() throws {
        var record = ObjectRecord(name: "本")
        try record.setMetadata(name: "本", iconID: nil, category: "古書", tags: ["装丁"])
        let restored = try JSONDecoder().decode(ObjectRecord.self, from: JSONEncoder().encode(record))
        XCTAssertEqual(restored.category, "古書")
        XCTAssertEqual(restored.tags, ["装丁"])
    }
}
