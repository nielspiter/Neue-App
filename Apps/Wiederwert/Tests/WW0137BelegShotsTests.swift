import XCTest
@testable import Wiederwert

/// WW-0137: Belegfotos der Messlatte – Ziel „Ende des Ergebnisses“ und Einträge in der Fotoliste.
final class WW0137BelegShotsTests: XCTestCase {
    private func file(_ path: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(path), encoding: .utf8)
    }

    func testEndeAnker() throws {
        let view = try file("Sources/Views/ItemResultView.swift")
        XCTAssertTrue(view.contains(".id(\"resultEnd\")"))
        XCTAssertTrue(view.contains("case \"end\":"))
    }

    func testFotolisteNenntDieBelege() throws {
        let list = try file("screenshots.txt")
        for name in ["4-ergebnis-ende", "privat-beleg-1-zustimmung", "privat-beleg-3b-ergebnis-ende", "privat-beleg-5-profil",
                     "privat-beleg-6-bezahlseite", "privat-beleg-7-dunkel-ergebnis", "privat-beleg-8-groesste-schrift-ergebnis"] {
            XCTAssertTrue(list.contains("\n\(name) "), name)
        }
    }
}
