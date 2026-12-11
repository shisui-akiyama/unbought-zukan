import XCTest
@testable import MononomaCore
final class LineIconTests: XCTestCase {
    func testFirstTwentyPaths() {
        XCTAssertEqual(LineIconCatalog.paths.count, 20)
        XCTAssertEqual(Set(LineIconCatalog.paths.values).count, 20)
        XCTAssertTrue(LineIconCatalog.paths.keys.allSatisfy { IconCatalog.find($0) != nil })
    }
}
