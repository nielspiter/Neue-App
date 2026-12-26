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
            for key in ["gp382.accuracy.short", "gp382.accuracy.small", "gp383.details.title", "gp383.details.plain", "gp383.below"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) \(key)")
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
        func push(_ rowTop: CGFloat, bar: CGFloat = 768) -> CGFloat {
            Z2FirstMealRow.push(rowTop: rowTop, titleHeight: 25, barTop: bar)
        }
        // Der deckende Fuß ist höher, als der Knopf über die Leiste ragt.
        XCTAssertGreaterThan(Z2FirstMealRow.solidFoot, Z2FirstMealRow.buttonLift)
        // Name ganz über dem Auslauf (ab 736): nichts verschieben.
        XCTAssertEqual(push(640), 0)
        XCTAssertEqual(push(700), 0)
        // Name im Auslauf: Die Zeile rückt hinab, die Überschrift endet genau über ihm, der Name liegt im deckenden Fuß.
        XCTAssertEqual(push(721), 23)
        XCTAssertEqual(push(735), 9)
        XCTAssertGreaterThanOrEqual(735 + push(735) + Z2FirstMealRow.nameInset, 768 - Z2FirstMealRow.solidFoot)
        // Die Überschrift selbst läge im Auslauf: Sie beginnt erst unter der Leiste.
        XCTAssertEqual(push(750), 51)
        // Schon ganz unter der Leiste oder noch nicht gemessen.
        XCTAssertEqual(push(820), 0)
        XCTAssertEqual(push(735, bar: 0), 0)
    }

    /// GP-0385: Der Abstand über der Liste bleibt beim Rollen gleich und zählt nur, solange die Kopfzeile zu sehen ist.
    func testDistanceAboveTheListIgnoresScrolling() {
        XCTAssertEqual(Z2FirstMealRow.drop(push: 0), 0)
        XCTAssertGreaterThan(Z2FirstMealRow.drop(push: 23), 0)
        let marks = Z2ListMarks()
        XCTAssertNil(marks.distance)
        marks.head = 8
        marks.eaten = 640
        XCTAssertEqual(marks.distance, 632)
        marks.head = 2
        marks.eaten = 634
        XCTAssertEqual(marks.distance, 632)
        marks.head = -10
        XCTAssertNil(marks.distance)
    }
}
