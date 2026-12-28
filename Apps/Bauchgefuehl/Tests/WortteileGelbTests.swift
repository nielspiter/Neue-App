import XCTest
@testable import Bauchgefuehl

@MainActor
final class WortteileGelbTests: XCTestCase {
    func testNoCompoundOfAYellowWordIsEverGreen() {
        XCTAssertEqual(WordParts.greenCompounds(of: .caution, remainders: [0]), [])
    }
}
