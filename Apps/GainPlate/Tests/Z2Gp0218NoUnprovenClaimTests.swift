import XCTest
@testable import GainPlate

/// GP-0218 (Textprüfung 8.12.): „weil Uhren den Verbrauch oft zu hoch schätzen“ stand ohne Beleg im Text (MESSLATTE
/// Fehlerliste: nicht belegte Aussagen). Neuer Satz sagt nur, was sicher ist: der Wert ist selbst eine Schätzung.
final class Z2Gp0218NoUnprovenClaimTests: XCTestCase {
    func testBurnedQuestionMakesNoUnprovenClaim() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let banned = ["de": ["zu hoch", "oft"], "en": ["too high", "often"]]
        for (lang, words) in banned {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("\"gp116.q.yes.sub\" = ") })
            for word in words { XCTAssertFalse(line.contains(word), "\(lang): „\(word)“ ohne Beleg") }
            XCTAssertEqual(line.components(separatedBy: "%d").count, 2, "\(lang): genau ein Platzhalter")
        }
    }
}
