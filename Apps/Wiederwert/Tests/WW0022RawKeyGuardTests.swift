import XCTest
@testable import Wiederwert

/// WW-0022: Außer `NewSurface.swift` liest keine Quelldatei den Schalter-Schlüssel `newSurface` roh.
/// Neue Stellen fragen nur `NewSurface.isOn` ab (kein `@AppStorage`, kein `defaults.bool(forKey:)`).
/// Verboten sind: jedes Textliteral, das `newSurface` enthält (auch `"-newSurface"`), und `NewSurface.defaultsKey`.
/// Nicht gemeint: Namen von Parametern und Eigenschaften (`newSurface: Bool`, `private var newSurface`), das ist kein Schlüssel.
/// Bekannte Ausnahmen gibt es heute keine (geprüft auf e4wcma 00b2cee4).
final class WW0022RawKeyGuardTests: XCTestCase {
    private static let allowedFile = "NewSurface.swift"

    /// Textliteral mit `newSurface` (z. B. `"newSurface"`, `"-newSurface"`) oder der Schlüsselname der Schalter-Datei.
    private static let rawKey = try! NSRegularExpression(
        pattern: #""[^"\n]*newSurface[^"\n]*"|NewSurface\s*\.\s*defaultsKey"#)

    /// Prüflogik: Nummern (ab 1) der Zeilen, die den Schlüssel unerlaubt roh nennen.
    static func violations(in text: String) -> [Int] {
        var result: [Int] = []
        var inBlockComment = false
        for (index, line) in text.components(separatedBy: .newlines).enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if inBlockComment {
                if trimmed.contains("*/") { inBlockComment = false }
                continue
            }
            if trimmed.hasPrefix("/*") {
                if !trimmed.contains("*/") { inBlockComment = true }
                continue
            }
            if trimmed.hasPrefix("//") { continue }                       // reine Kommentarzeile (// und ///)
            let range = NSRange(line.startIndex..., in: line)
            if rawKey.firstMatch(in: line, range: range) != nil { result.append(index + 1) }
        }
        return result
    }

    private var sourcesURL: URL {
        // …/Apps/Wiederwert/Tests/<Datei> -> …/Apps/Wiederwert/Sources
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    func testOnlyNewSurfaceFileReadsKeyRaw() throws {
        let fm = FileManager.default
        guard let walker = fm.enumerator(at: sourcesURL, includingPropertiesForKeys: nil) else {
            return XCTFail("Sources-Ordner nicht lesbar: \(sourcesURL.path)")
        }
        var checked = 0
        var sawAllowed = false
        var found: [String] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            if url.lastPathComponent == Self.allowedFile { sawAllowed = true; continue }
            let text = try String(contentsOf: url, encoding: .utf8)
            for line in Self.violations(in: text) { found.append("\(url.lastPathComponent):\(line)") }
        }
        XCTAssertGreaterThan(checked, 20, "Zu wenige Quelldateien gefunden; Pfad stimmt nicht?")
        XCTAssertTrue(sawAllowed, "NewSurface.swift nicht gefunden")
        XCTAssertEqual(found, [], "Schlüssel newSurface roh gelesen; stattdessen NewSurface.isOn nutzen: \(found)")
    }

    // MARK: Beweis, dass die Prüfung greift (Verstoß-Beispiele werden erkannt)

    func testGuardFlagsRawRead() {
        XCTAssertEqual(Self.violations(in: "let x = defaults.bool(forKey: \"newSurface\")"), [1])
        XCTAssertEqual(Self.violations(in: "let x = defaults.bool(forKey: NewSurface.defaultsKey)"), [1])
        XCTAssertEqual(Self.violations(in: "a\n  @AppStorage(\"newSurface\") private var on = false"), [2])
        XCTAssertEqual(Self.violations(in: "@AppStorage(NewSurface.defaultsKey) var on = false"), [1])
        XCTAssertEqual(Self.violations(in: "let args = [\"-newSurface\", \"YES\"]"), [1])
        XCTAssertEqual(Self.violations(in: "let y = 1 // x\nUserDefaults.standard.object(forKey: \"newSurface\")"), [2])
    }

    func testGuardAllowsCommentsAndNames() {
        XCTAssertEqual(Self.violations(in: "/// Startargument `-newSurface YES` schaltet ein"), [])
        XCTAssertEqual(Self.violations(in: "    // Schlüssel \"newSurface\" nur in NewSurface.swift"), [])
        XCTAssertEqual(Self.violations(in: "/* \"newSurface\"\n NewSurface.defaultsKey */\nlet a = 1"), [])
        XCTAssertEqual(Self.violations(in: "    private var newSurface: Bool { NewSurface.isOn }"), [])
        XCTAssertEqual(Self.violations(in: "static func f(newSurface: Bool = NewSurface.isOn) -> Int { newSurface ? 1 : 0 }"), [])
    }
}
