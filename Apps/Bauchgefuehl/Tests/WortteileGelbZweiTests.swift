import XCTest
@testable import Bauchgefuehl

@MainActor
final class WortteileGelbZweiTests: XCTestCase {
    func testNoOtherCompoundOfAYellowWordIsEverGreen() {
        XCTAssertEqual(WordParts.greenCompounds(of: .caution, remainders: [1]), [])
    }
}
