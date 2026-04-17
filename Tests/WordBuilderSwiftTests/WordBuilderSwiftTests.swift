import XCTest
@testable import WordBuilderSwift

final class WordBuilderSwiftTests: XCTestCase {
    func testModuleLoads() {
        XCTAssertEqual(WordBuilder.version, "0.9.0",
                       "WordBuilderSwift module SHALL load and report its version")
    }
}
