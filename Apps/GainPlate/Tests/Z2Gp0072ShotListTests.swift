import XCTest

/// GP-0072 (D242): Die Fotoliste `screenshots.txt` bleibt aufgeräumt.
/// Jeder Name kommt einmal vor, jeder private Name hat einen Anfang im Verzeichnis,
/// jeder Anfang im Verzeichnis und jede Auswahl `[fotos:…]` trifft mindestens ein Foto.
final class Z2Gp0072ShotListTests: XCTestCase {

    /// …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate/screenshots.txt
    private func listText() throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Fotonamen: erste Spalte jeder Zeile ohne Kommentare, Leerzeilen und den Schaltern dark/light.
    static func names(in text: String) -> [String] {
        text.split(separator: "\n").compactMap { line -> String? in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { return nil }
            let first = String(trimmed.split(separator: " ")[0])
            return ["dark", "light"].contains(first) ? nil : first
        }
    }

    /// Anfänge „privat-…“ im Verzeichnis-Block.
    static func indexPrefixes(in text: String) -> [String] {
        guard let start = text.range(of: "# Fotoliste-Verzeichnis Anfang"),
              let end = text.range(of: "# Fotoliste-Verzeichnis Ende", range: start.upperBound..<text.endIndex)
        else { return [] }
        return matches("(privat-[a-z0-9-]+)", in: String(text[start.upperBound..<end.lowerBound]))
    }

    static func matches(_ pattern: String, in text: String) -> [String] {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return [] }
        return re.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { m in
            Range(m.range(at: 1), in: text).map { String(text[$0]) }
        }
    }

    func testNamesAreUnique() throws {
        let names = Self.names(in: try listText())
        XCTAssertGreaterThan(names.count, 300, "Fotoliste kaum gefüllt; Pfad stimmt nicht?")
        let doubles = Dictionary(grouping: names, by: { $0 }).filter { $0.value.count > 1 }.keys.sorted()
        XCTAssertTrue(doubles.isEmpty, "Doppelte Fotonamen: \(doubles)")
    }

    func testEveryPrivateNameHasAnIndexedPrefix() throws {
        let text = try listText()
        let prefixes = Self.indexPrefixes(in: text)
        XCTAssertGreaterThanOrEqual(prefixes.count, 30, "Verzeichnis fehlt oder ist zu kurz")
        let orphans = Self.names(in: text).filter { name in
            name.hasPrefix("privat-") && !prefixes.contains { name.hasPrefix($0) }
        }
        XCTAssertTrue(orphans.isEmpty, "Private Fotos ohne Anfang im Verzeichnis: \(orphans)")
    }

    func testEveryIndexedPrefixAndSelectionHitsAPhoto() throws {
        let text = try listText()
        let names = Self.names(in: text)
        // Nur echte Auswahlen (Kleinbuchstaben, Ziffern, Bindestrich), nicht der Platzhalter im Verzeichnis.
        let selections = Self.matches("\\[fotos:([a-z0-9-]+)\\]", in: text)
        for prefix in Self.indexPrefixes(in: text) + selections {
            XCTAssertTrue(names.contains { $0.hasPrefix(prefix) }, "Anfang \(prefix) trifft kein Foto")
        }
    }

    func testParserSkipsCommentsAndSwitches() {
        let sample = "# Kopf\ndark\nprivat-a-1 -x YES\n\nlight\n2-heute -y\n"
        XCTAssertEqual(Self.names(in: sample), ["privat-a-1", "2-heute"])
        let indexed = "# Fotoliste-Verzeichnis Anfang\n# privat-a- privat-b-\n# Fotoliste-Verzeichnis Ende\n# privat-c-"
        XCTAssertEqual(Self.indexPrefixes(in: indexed), ["privat-a-", "privat-b-"])
    }
}
