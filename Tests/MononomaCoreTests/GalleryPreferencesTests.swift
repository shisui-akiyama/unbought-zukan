import XCTest
@testable import MononomaCore
final class GalleryPreferencesTests: XCTestCase {
    func testIndependentModes() {
        let modes: [String: GalleryDisplayMode] = ["all": .exhibition, "beloved": .simple]
        XCTAssertEqual(GalleryPreferences.decode(GalleryPreferences.encode(modes)), modes)
    }
    func testInvalidSettingsFallback() {
        XCTAssertTrue(GalleryPreferences.decode("invalid").isEmpty)
    }
    func testRegistrationOrder() {
        let a = ObjectRecord(name: "A"), b = ObjectRecord(name: "B")
        XCTAssertEqual(GallerySort.recent.apply([a,b]).map { $0.id }, [b.id,a.id])
        XCTAssertEqual(GallerySort.oldest.apply([a,b]).map { $0.id }, [a.id,b.id])
    }
    func testNameOrder() {
        let a = ObjectRecord(name: "A"), b = ObjectRecord(name: "B")
        XCTAssertEqual(GallerySort.name.apply([b,a]).map { $0.id }, [a.id,b.id])
    }
}
