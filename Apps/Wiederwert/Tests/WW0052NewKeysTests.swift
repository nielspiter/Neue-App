import XCTest
@testable import Wiederwert

/// WW-0052: Schutz für `.new`-Schlüssel. Jeder Schlüssel mit Endung `.new` muss in DE und EN stehen, und sein
/// Grundschlüssel (ohne `.new`) muss ebenfalls in DE und EN bleiben, damit die alte Oberfläche gleich bleibt.
/// Prüft die Dateien direkt, ohne die Oberfläche zu starten.
final class WW0052NewKeysTests: XCTestCase {
    private static let suffix = ".new"

    /// Alle `.new`-Schlüssel (aus DE und EN zusammen) gibt es in beiden Sprachen.
    func testEveryNewKeyExistsInBothLanguages() throws {
        let de = try keys(in: "de")
        let en = try keys(in: "en")
        let newKeys = de.union(en).filter { $0.hasSuffix(Self.suffix) }.sorted()
        XCTAssertFalse(newKeys.isEmpty, "Keine .new-Schlüssel gefunden")
        for key in newKeys {
            XCTAssertTrue(de.contains(key), "de: .new-Schlüssel fehlt: \(key)")
            XCTAssertTrue(en.contains(key), "en: .new-Schlüssel fehlt: \(key)")
        }
    }

    /// Der Grundschlüssel jedes `.new`-Schlüssels (ohne `.new`) gibt es ebenfalls in DE und EN.
    func testBaseKeyOfEveryNewKeyExistsInBothLanguages() throws {
        let de = try keys(in: "de")
        let en = try keys(in: "en")
        let newKeys = de.union(en).filter { $0.hasSuffix(Self.suffix) }.sorted()
        for key in newKeys {
            let base = String(key.dropLast(Self.suffix.count))
            XCTAssertTrue(de.contains(base), "de: Grundschlüssel fehlt: \(base) (zu \(key))")
            XCTAssertTrue(en.contains(base), "en: Grundschlüssel fehlt: \(base) (zu \(key))")
        }
    }

    /// Liest alle Schlüssel einer Localizable.strings-Datei (Zeilen der Form `"schluessel" = "...";`).
    private func keys(in lang: String) throws -> Set<String> {
        let url = Self.appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings")
        let text = try String(contentsOf: url, encoding: .utf8)
        var result = Set<String>()
        for line in text.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("\"") else { continue }
            let parts = String(trimmed.dropFirst()).components(separatedBy: "\"")
            if let key = parts.first, !key.isEmpty { result.insert(key) }
        }
        return result
    }

    private static var appURL: URL {
        // …/Apps/Wiederwert/Tests/<Datei> -> …/Apps/Wiederwert
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }
}
