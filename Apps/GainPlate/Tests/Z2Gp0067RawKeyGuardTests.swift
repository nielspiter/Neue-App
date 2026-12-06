import XCTest
@testable import GainPlate

/// GP-0067 (D237): Außer `Design/SurfaceStyle.swift` liest keine Quelldatei den Schalter `surfaceStage2` roh.
/// Erlaubt sind nur `SurfaceStyle.isStage2` / `SurfaceStyle.current` und `@AppStorage(SurfaceStyle.stage2DefaultsKey)`
/// mit `SurfaceStyle.stage2Default` als Startwert (sonst wäre die Stufe ab Werk aus, Befund B).
final class Z2Gp0067RawKeyGuardTests: XCTestCase {
    private static let allowedFile = "SurfaceStyle.swift"
    private static let rawKeys = ["surfaceStage2", "stage2DefaultsKey"]

    /// Erlaubte Form: `@AppStorage(SurfaceStyle.stage2DefaultsKey) private var x = SurfaceStyle.stage2Default`.
    private static let allowedStorage = try! NSRegularExpression(
        pattern: #"^\s*@AppStorage\(SurfaceStyle\.stage2DefaultsKey\)\s+(private\s+)?var\s+\w+(\s*:\s*Bool)?\s*=\s*SurfaceStyle\.stage2Default\s*$"#)

    /// Prüflogik: Nummern (ab 1) der Zeilen, die den Schlüssel unerlaubt roh nennen.
    static func violations(in text: String) -> [Int] {
        var result: [Int] = []
        for (index, line) in text.components(separatedBy: .newlines).enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("//") { continue }                       // reine Kommentarzeile (// und ///)
            guard rawKeys.contains(where: { line.contains($0) }) else { continue }
            let range = NSRange(line.startIndex..., in: line)
            if allowedStorage.firstMatch(in: line, range: range) != nil { continue }
            result.append(index + 1)
        }
        return result
    }

    private var sourcesURL: URL {
        // …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate/Sources
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    func testNoSourceFileReadsSwitchRaw() throws {
        let fm = FileManager.default
        guard let walker = fm.enumerator(at: sourcesURL, includingPropertiesForKeys: nil) else {
            return XCTFail("Sources-Ordner nicht lesbar: \(sourcesURL.path)")
        }
        var checked = 0
        var found: [String] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            checked += 1
            if url.lastPathComponent == Self.allowedFile { continue }
            let text = try String(contentsOf: url, encoding: .utf8)
            for line in Self.violations(in: text) { found.append("\(url.lastPathComponent):\(line)") }
        }
        XCTAssertGreaterThan(checked, 50, "Zu wenige Quelldateien gefunden; Pfad stimmt nicht?")
        XCTAssertEqual(found, [], "Schalter surfaceStage2 roh gelesen; stattdessen SurfaceStyle.isStage2/current nutzen: \(found)")
    }

    // MARK: Beweis, dass die Prüfung greift

    func testGuardFlagsRawRead() {
        XCTAssertEqual(Self.violations(in: "let x = defaults.bool(forKey: SurfaceStyle.stage2DefaultsKey)"), [1])
        XCTAssertEqual(Self.violations(in: "let x = defaults.bool(forKey: \"surfaceStage2\")"), [1])
        XCTAssertEqual(Self.violations(in: "a\n  @AppStorage(SurfaceStyle.stage2DefaultsKey) private var s = false"), [2])
        XCTAssertEqual(Self.violations(in: "@AppStorage(\"surfaceStage2\") var s = SurfaceStyle.stage2Default"), [1])
    }

    func testGuardAllowsAppStorageWithDefaultAndComments() {
        XCTAssertEqual(Self.violations(in: "    @AppStorage(SurfaceStyle.stage2DefaultsKey) private var stage2 = SurfaceStyle.stage2Default"), [])
        XCTAssertEqual(Self.violations(in: "/// Schalter `surfaceStage2` ist ab Werk an"), [])
        XCTAssertEqual(Self.violations(in: "    // liest stage2DefaultsKey nicht roh"), [])
    }
}
