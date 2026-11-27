import XCTest
@testable import Restlos

final class RestlosTests: XCTestCase {
    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let analysis = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isFoodScene)
        XCTAssertEqual(analysis.recipes.count, 3)
        XCTAssertFalse(analysis.recipes[0].steps.isEmpty)
    }
}
