import XCTest
@testable import GainPlate

/// GP-0011 (D184): Jeder Hilfe-Artikel der neuen Oberfläche (ns.help3.*) hat höchstens 4 kurze Sätze, DE und EN.
final class Z2CoverageHelpLengthTests: XCTestCase {
    private static let maxSentences = 4

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    /// Ein Satz endet bei . ! ? vor Leerzeichen oder am Textende.
    static func sentenceCount(_ text: String) -> Int {
        let ends = try! NSRegularExpression(pattern: "[.!?…]+[”“\"’)]*(?=\\s|$)")
        let range = NSRange(text.startIndex..., in: text)
        let count = ends.numberOfMatches(in: text, range: range)
        let tail = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let endsWithMark = tail.last.map { ".!?…”“\"’)".contains($0) } ?? true
        return count + (endsWithMark ? 0 : 1)
    }

    func testCounterCountsSentences() {
        XCTAssertEqual(Self.sentenceCount("Eins. Zwei! Drei?"), 3)
        XCTAssertEqual(Self.sentenceCount("Ohne Punkt"), 1)
        XCTAssertEqual(Self.sentenceCount("Tippe „Heute“ an. Dann „Foto“."), 2)
    }

    func testNewSurfaceHelpTextsHaveAtMostFourSentences() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            let keys = strings.keys.filter { $0.hasPrefix("ns.help3.") }
            XCTAssertGreaterThanOrEqual(keys.count, 10, "\(language): Hilfe-Texte fehlen")
            for key in keys.sorted() {
                let value = try XCTUnwrap(strings[key])
                let n = Self.sentenceCount(value)
                XCTAssertLessThanOrEqual(n, Self.maxSentences, "\(language) \(key): \(n) Sätze")
            }
        }
    }

    func testBodiesAreStillPresent() throws {
        for language in ["de", "en"] {
            let strings = try table(language)
            for key in ["map", "logging", "diary", "protection"] {
                XCTAssertFalse((strings["ns.help3.\(key).body"] ?? "").isEmpty, "\(language) \(key)")
            }
        }
    }
}
