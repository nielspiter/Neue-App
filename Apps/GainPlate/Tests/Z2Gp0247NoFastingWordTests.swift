import XCTest
@testable import GainPlate

/// GP-0247 (Masterplan E10 „Fasten nicht als eigene Kategorie“, SOLL X8 „kein Wort Fastentag“): Kein sichtbarer Text und
/// kein Suchwort nennt Fasten. Nur die Werte werden geprüft; Schlüsselnamen wie `diary.summary.fasting` sind intern.
final class Z2Gp0247NoFastingWordTests: XCTestCase {
    func testNoTextValueMentionsFasting() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for (lang, words) in [("de", ["fasten", "fastentag", "intervallfasten"]), ("en", ["fasting", "fast day", "intermittent fast"])] {
            let text = try String(contentsOf: app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for line in text.split(separator: "\n") where line.hasPrefix("\"") {
                guard let eq = line.range(of: "\" = \"") else { continue }
                let value = line[eq.upperBound...].lowercased()
                for word in words {
                    XCTAssertFalse(value.contains(word), "\(lang): \(line.prefix(80))")
                }
            }
        }
    }
}
