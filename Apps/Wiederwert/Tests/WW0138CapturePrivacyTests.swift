import XCTest
@testable import Wiederwert

/// WW-0138 (Messlatte A17): Der Datenschutz-Satz an der Kamera sagt „nicht gespeichert“ nie ohne den Zusatz zu Training
/// und kurzem Vorhalten, nennt den Dienst und alles, was mitgeht (wie Datenblatt und Begrüßung).
final class WW0138CapturePrivacyTests: XCTestCase {
    private func text(_ lang: String) throws -> String {
        let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
        return bundle.localizedString(forKey: "capture.privacy.ww", value: "__fehlt__", table: nil)
    }

    func testPflichtZusatzDeutsch() throws {
        let line = try text("de")
        for part in ["nicht gespeichert", "nicht zum Training", "kurz vorhalten", "Zustimmung", "Vermittler", "Sprache", "Land",
                     "dein Text", "ohne Orts- und Kameradaten", "%@"] {
            XCTAssertTrue(line.contains(part), part)
        }
    }

    func testPflichtZusatzEnglisch() throws {
        let line = try text("en")
        for part in ["Not stored by us", "not used for training", "keep requests briefly", "consent", "relay", "language",
                     "country", "your text", "%@"] {
            XCTAssertTrue(line.contains(part), part)
        }
    }

    func testGleicherZusatzWieBegruessung() throws {
        let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))))
        let welcome = bundle.localizedString(forKey: "q.welcome.b3", value: "", table: nil)
        let addition = "nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten"
        XCTAssertTrue(welcome.contains(addition))
        XCTAssertTrue(try text("de").contains(addition), "überall gleich (A17)")
    }

    /// WW-0156: mehrere Fotos, jede Eingabe (auch Diktat), kurz genug für den Platz unter dem Auslöser.
    func testKurzUndGenau() throws {
        for lang in ["de", "en"] {
            let line = try text(lang)
            XCTAssertLessThanOrEqual(line.count, 285, lang)
            XCTAssertTrue(line.hasPrefix("Fotos") || line.hasPrefix("Photos"), lang)  // WW-0161: kürzer, Diktat zählt als „dein Text“
        }
    }
}
