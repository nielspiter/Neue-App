import XCTest
@testable import GainPlate

/// GP-0091 (D261): Jeder Stufe-2-Schlüssel (ns.*, z2.*) ist in DE und EN vorhanden, nicht leer,
/// höchstens 90 Zeichen je Zeile und ohne „garantiert“/„guaranteed“.
final class Z2Gp0091TextCheckTests: XCTestCase {
    static let maxLineLength = 90

    /// Hilfe-Artikel sind Lesetexte über mehrere Sätze (eigene Grenze: Z2CoverageHelpLengthTests, höchstens 4 Sätze);
    /// für sie gilt nur die Zeilenlänge nicht. Alle anderen Schlüssel halten die 90 Zeichen.
    static func isLongFormHelp(_ key: String) -> Bool {
        key.hasPrefix("ns.help3.") || key.hasPrefix("ns.p8.")
            || (key.hasPrefix("ns.help.") && (key.hasSuffix(".extra") || key.hasSuffix(".body")))
    }

    static func isStage2Key(_ key: String) -> Bool { key.hasPrefix("ns.") || key.hasPrefix("z2.") }

    static func violations(_ strings: [String: String], other: [String: String], language: String) -> [String] {
        var out: [String] = []
        for key in strings.keys.sorted() where isStage2Key(key) {
            let value = strings[key] ?? ""
            if other[key] == nil { out.append("\(language) \(key): Gegenstück fehlt") }
            if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { out.append("\(language) \(key): leer") }
            if !isLongFormHelp(key) {
                for line in value.components(separatedBy: "\n") where line.count > maxLineLength {
                    out.append("\(language) \(key): \(line.count) Zeichen")
                }
            }
            let lower = value.lowercased()
            if lower.contains("garantiert") || lower.contains("guaranteed") { out.append("\(language) \(key): Versprechen") }
        }
        return out
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testCheckerFindsProblems() {
        let long = String(repeating: "a", count: 91)
        let de = ["ns.a": long, "z2.b": "", "ns.c": "Ist garantiert gut", "ns.help3.x.body": long, "app.x": long]
        let en = ["ns.a": "ok", "ns.c": "guaranteed", "ns.help3.x.body": "ok"]
        let found = Self.violations(de, other: en, language: "de")
        XCTAssertEqual(found.count, 4, "\(found)")
        XCTAssertTrue(Self.violations(en, other: de, language: "en").contains { $0.contains("ns.c: Versprechen") })
    }

    func testAllStage2TextsAreComplete() throws {
        let de = try table("de"), en = try table("en")
        XCTAssertGreaterThan(de.keys.filter(Self.isStage2Key).count, 100)
        let found = Self.violations(de, other: en, language: "de") + Self.violations(en, other: de, language: "en")
        XCTAssertTrue(found.isEmpty, found.joined(separator: "\n"))
    }
}
