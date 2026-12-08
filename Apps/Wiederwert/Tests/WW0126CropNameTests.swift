import XCTest
@testable import Wiederwert

/// WW-0126: Der VoiceOver-Name des Zuschnitt-Rahmens verlangt kein Ziehen (Bedienung steht im Hinweis).
final class WW0126CropNameTests: XCTestCase {
    func testNameOhneZiehen() throws {
        for (lang, word) in [("de", "zieh"), ("en", "drag")] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let name = Bundle(path: path)!.localizedString(forKey: "crop.area.a11y", value: "__fehlt__", table: nil)
            XCTAssertNotEqual(name, "__fehlt__")
            XCTAssertFalse(name.lowercased().contains(word), "\(lang): \(name)")
        }
    }
}
