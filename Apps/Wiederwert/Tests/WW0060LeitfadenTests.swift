import XCTest
import SwiftUI
@testable import Wiederwert

/// Paket WW-0060: Leitfaden-Fragen erneut geprüft (Stand e4wcma d11e8d22). Kleine Behebungen in Teilen, die seit WW-0026
/// dazugekommen sind, nur neue Oberfläche. Ergebnisliste im PR-Text.
final class WW0060LeitfadenTests: XCTestCase {
    private func source(_ file: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources").appendingPathComponent(file)
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Zeilen ohne reine Kommentarzeilen.
    private func code(_ file: String) throws -> [String] {
        try source(file).components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") && !$0.trimmingCharacters(in: .whitespaces).hasPrefix("///") }
    }

    // MARK: Frage 15: nur die vier Textrollen

    /// Erklärzeile im Profil der nahen Fassung: Rolle „Zusatz“ (13), nicht 15.
    func testProfileNoteUsesNoteRole() {
        XCTAssertEqual(ProfileSurface.noteFont(on: true), .footnote)
        XCTAssertEqual(ProfileSurface.noteFont(on: false), .footnote)
    }

    /// Filter über dem Stapel: keine halbfette 13 und keine 15, nur die Rolle „Zusatz“.
    func testStackFilterBarUsesOnlyTextRoles() throws {
        let lines = try code("Views/StackFilterBar.swift")
        XCTAssertFalse(lines.contains { $0.contains(".footnote, weight:") }, "StackFilterBar: 13 halbfett")
        XCTAssertFalse(lines.contains { $0.contains("subheadline") }, "StackFilterBar: 15")
        XCTAssertTrue(lines.contains { $0.contains(".textRole(.note)") })
    }

    /// Überschrift über der Fotoleiste im Ergebnis: Rolle „betont“ statt 15 halbfett.
    func testResultHeadingUsesBodyStrong() throws {
        let lines = try code("Views/ItemResultView.swift")
        XCTAssertFalse(lines.contains { $0.contains("theme.font(.subheadline, weight: .semibold)") })
        let text = try source("Views/ItemResultView.swift")
        let heading = try XCTUnwrap(text.range(of: "Text(T(ResultHead.headingKey))"))
        XCTAssertTrue(text[heading.upperBound...].prefix(80).contains(".textRole(.bodyStrong)"))
    }

    // MARK: Frage 16 und 17: Abstände aus der Leiste, höchstens drei Radien

    /// Filter: keine Kapsel (wäre ein vierter Radius), Abstände nur 4, 8, 12, 16, 24.
    func testStackFilterBarShapeAndSpacing() throws {
        let lines = try code("Views/StackFilterBar.swift")
        XCTAssertFalse(lines.contains { $0.contains("Capsule") }, "StackFilterBar: Kapsel")
        XCTAssertTrue(lines.contains { $0.contains("SurfaceStyle.current.buttonRadius") })
        let allowed: Set<Int> = [0, 4, 8, 12, 16, 24]
        let pattern = try NSRegularExpression(pattern: #"(?:spacing: |padding\(\.(?:horizontal|vertical), )(\d+)"#)
        for line in lines {
            let range = NSRange(line.startIndex..., in: line)
            for match in pattern.matches(in: line, range: range) {
                let value = Int((line as NSString).substring(with: match.range(at: 1))) ?? -1
                XCTAssertTrue(allowed.contains(value), "StackFilterBar: Abstand \(value) in „\(line.trimmingCharacters(in: .whitespaces))“")
            }
        }
    }
}
