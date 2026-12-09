import XCTest
@testable import Wiederwert

/// WW-0204: Der Name des Bereichs („Stapel“) steht an einer Stelle (`AreaName`); alle Texte setzen ihn über Platzhalter ein.
final class WW0204AreaNameTests: XCTestCase {
    private static let appURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    /// Werte aller Schlüssel einer Sprache (Zeilen `"schluessel" = "wert";`).
    private func values(_ lang: String) throws -> [String: String] {
        let url = Self.appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("Datei nicht lesbar") }
        var result: [String: String] = [:]
        for line in text.split(separator: "\n") {
            guard line.hasPrefix("\""), let sep = line.range(of: "\" = \"") else { continue }
            result[String(line[line.index(after: line.startIndex)..<sep.lowerBound])] = String(line[sep.upperBound...].dropLast(2))
        }
        return result
    }

    func testKeinPlatzhalterBleibtStehen() throws {
        for lang in ["de", "en"] {
            for (key, value) in try values(lang) {
                let shown = AreaName.apply(value, language: lang)
                XCTAssertFalse(shown.range(of: #"\{[A-Za-z.]+\}"#, options: .regularExpression) != nil, "\(lang) \(key): \(shown)")
            }
        }
    }

    func testHeutigerNameUnveraendert() {
        XCTAssertEqual(AreaName.apply("{Area.in} ablegen", language: "de"), "Im Stapel ablegen")
        XCTAssertEqual(AreaName.apply("Teile in {area.your.dat}", language: "de"), "Teile in deinem Stapel")
        XCTAssertEqual(AreaName.apply("Back to {area.your}", language: "en"), "Back to your stack")
        XCTAssertEqual(AreaName.apply("ohne Klammern", language: "de"), "ohne Klammern")
        XCTAssertFalse(T("tab.stack").contains("{"))
        XCTAssertFalse(T("result.close.keep").contains("{"))
    }

    func testNameNurAnEinerStelle() throws {
        for lang in ["de", "en"] {
            let word = lang == "de" ? "Stapel" : "stack"
            let hits = try values(lang).filter { $0.value.range(of: "\\b\(word)\\b", options: [.regularExpression, .caseInsensitive]) != nil }
            XCTAssertEqual(hits.keys.sorted(), [], "\(lang): Wort steht noch direkt im Text")
        }
    }

    func testRundgaengeKennenDenselbenNamen() throws {
        let url = Self.appURL.appendingPathComponent("UITests/UIAreaName.swift")
        guard let source = try? String(contentsOf: url, encoding: .utf8) else { throw XCTSkip("Quelltext nicht lesbar") }
        let de = try XCTUnwrap(AreaName.table["de"])
        XCTAssertTrue(source.contains("static let tab = \"\(try XCTUnwrap(de["{Area}"]))\""), "Reiter-Name gleich")
        XCTAssertTrue(source.contains("static let keepButton = \"\(try XCTUnwrap(de["{Area.in}"])) ablegen\""), "Knopf gleich")
        XCTAssertEqual(T("result.close.keep"), AreaName.apply("{Area.in} ablegen", language: AreaName.language))
    }
}
