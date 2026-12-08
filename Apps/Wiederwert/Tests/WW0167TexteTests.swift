import XCTest
@testable import Wiederwert

/// WW-0167: Datenschutz-Texte nennen nur, was wirklich gesendet wird (keine „Rückfrage“), und die Ablage in der Mediathek.
final class WW0167TexteTests: XCTestCase {
    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
        return bundle.localizedString(forKey: key, value: "", table: nil)
    }

    func testKeineRueckfrage() throws {
        for key in ["core.consent.details.text", "core.settings.privacy.body.new"] {
            XCTAssertFalse(try text(key, "de").contains("Rückfrage"), key)
            XCTAssertFalse(try text(key, "en").contains("follow-up"), key)
        }
    }

    func testMediathekGenannt() throws {
        XCTAssertTrue(try text("core.settings.privacy.body.new", "de").contains("Mediathek"))
        XCTAssertTrue(try text("core.settings.privacy.body.new", "en").contains("photo library"))
    }
}
