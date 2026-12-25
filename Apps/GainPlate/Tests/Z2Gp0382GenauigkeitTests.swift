import XCTest
@testable import GainPlate

/// GP-0382: „Genauigkeit“ als eine Zeile, nichts Angeschnittenes über dem festen Knopf, freier Name neben dem Fotoknopf.
@MainActor
final class Z2Gp0382GenauigkeitTests: XCTestCase {
    private func strings(_ language: String) throws -> [String: String] {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let url = app.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    /// Entscheidung des Inhabers 2.12.2026: Der Circa-Hinweis steht auf dem Ergebnis, auch bei zugeklappter Zeile.
    func testClosedRowKeepsTheHint() throws {
        let de = try XCTUnwrap(strings("de")["gp382.accuracy.short"])
        for part in ["Aus dem Foto geschätzt", "nicht gewogen", "ein Viertel bis ein Drittel"] { XCTAssertTrue(de.contains(part), part) }
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let table = try strings(language)
            for key in ["title", "open", "short", "small"] {
                XCTAssertFalse((table["gp382.accuracy.\(key)"] ?? "").isEmpty, "\(language) \(key)")
            }
        }
    }

    func testFollowingCardStartsBelowTheButton() {
        XCTAssertEqual(MealResultView.foldGap(room: 544, used: 444), 100)
        XCTAssertEqual(MealResultView.foldGap(room: 544, used: 600), 0, "schon länger als das erste Bild")
        XCTAssertEqual(MealResultView.foldGap(room: 544, used: 0), 0, "noch nicht gemessen")
        XCTAssertEqual(MealResultView.foldGap(room: 1_100, used: 444), 0, "iPad: genug Platz, keine Lücke")
    }

    func testListMovesOnlyWhenTheButtonWouldCoverTheName() {
        // Name ganz über dem Knopf: nichts verschieben.
        XCTAssertEqual(Z2FirstMealRow.push(rowTop: 640, barTop: 768), 0)
        XCTAssertEqual(Z2FirstMealRow.push(rowTop: 721, barTop: 768), 0)
        // Name hinter dem Knopf: Die Zeile rückt so weit, dass er genau unter der Leiste beginnt.
        let push: CGFloat = Z2FirstMealRow.push(rowTop: 735, barTop: 768)
        XCTAssertEqual(push, 19)
        XCTAssertEqual(735 + push + Z2FirstMealRow.nameInset, 768)
        // Schon ganz unter der Leiste oder noch nicht gemessen.
        XCTAssertEqual(Z2FirstMealRow.push(rowTop: 760, barTop: 768), 0)
        XCTAssertEqual(Z2FirstMealRow.push(rowTop: 735, barTop: 0), 0)
    }
}
