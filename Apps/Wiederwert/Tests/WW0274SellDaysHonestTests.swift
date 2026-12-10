import XCTest
@testable import Wiederwert

/// WW-0274 (Messlatte Nr. 38): Die Tageszahl bis zum Verkauf stammt aus der Auswertung (Schätzung). Die Texte nennen
/// die Herkunft und sprechen nicht von „üblich“, in beiden Sprachen.
final class WW0274SellDaysHonestTests: XCTestCase {
    private func strings(_ lang: String) throws -> [String: String] {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let url = app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    func testHerkunftGenannt() throws {
        let de = try strings("de"), en = try strings("en")
        XCTAssertTrue(try XCTUnwrap(de["plan.waiting.normal"]).contains("Die Auswertung schätzt"))
        XCTAssertTrue(try XCTUnwrap(en["plan.waiting.normal"]).contains("The analysis estimates"))
        for key in ["plan.waiting.slow", "plan.waiting.slow.noDrop"] {
            XCTAssertFalse(try XCTUnwrap(de[key]).contains("üblich"), key)
            XCTAssertFalse(try XCTUnwrap(en[key]).contains("usual"), key)
        }
    }
}
