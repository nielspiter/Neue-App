import XCTest
@testable import Wiederwert

/// Paket WW-0003: Ergebnis als Inserat-Formular (nahe Fassung, hinter `NewSurface`). Reihenfolge ohne Oberfläche,
/// wie `ResultOrderTests`: `ItemResultView` zeigt genau die Abschnitte aus `ResultForm.sections`.
final class ResultFormTests: XCTestCase {
    private typealias S = ResultForm.Section

    /// Fotos → Titel und Beschreibung → Angaben → Preis → Versand; der Rest wie bisher am Ende.
    func testOrderWithoutChosenPrice() {
        let list = ResultForm.sections(showPrice: true, sizeQuestionOpen: false, shippingInPriceStep: false)
        XCTAssertEqual(list, [.photos, .status, .listing, .facts, .price, .shipping, .more])
    }

    /// Fehlt die Größe, steht die Rückfrage direkt vor den Angaben.
    func testSizeQuestionBeforeFacts() {
        let list = ResultForm.sections(showPrice: true, sizeQuestionOpen: true, shippingInPriceStep: false)
        XCTAssertEqual(list, [.photos, .status, .listing, .sizeQuestion, .facts, .price, .shipping, .more])
    }

    /// Mit gewähltem Preis steht der Versand im Preis-Schritt (wie bisher), also keine zweite Versand-Karte.
    func testShippingInsidePriceStep() {
        let list = ResultForm.sections(showPrice: true, sizeQuestionOpen: false, shippingInPriceStep: true)
        XCTAssertEqual(list, [.photos, .status, .listing, .facts, .price, .more])
    }

    /// Preis-Orientierung abgeschaltet: kein Preis-Schritt, der Versand steht trotzdem als eigene Karte da.
    func testWithoutPriceStep() {
        for inStep in [false, true] {
            let list = ResultForm.sections(showPrice: false, sizeQuestionOpen: false, shippingInPriceStep: inStep)
            XCTAssertEqual(list, [.photos, .status, .listing, .facts, .shipping, .more])
        }
    }

    /// In jeder Lage: Fotoleiste zuerst, jeder Abschnitt höchstens einmal, und die festen Abschnitte in dieser Reihenfolge.
    func testInvariantsInAllStates() {
        let fixed: [S] = [.photos, .listing, .facts, .price, .shipping, .more]
        for showPrice in [false, true] {
            for size in [false, true] {
                for inStep in [false, true] {
                    let list = ResultForm.sections(showPrice: showPrice, sizeQuestionOpen: size, shippingInPriceStep: inStep)
                    XCTAssertEqual(list.first, S.photos)
                    XCTAssertEqual(list.last, S.more)
                    XCTAssertEqual(Set(list).count, list.count, "kein Abschnitt doppelt")
                    let positions = fixed.compactMap { list.firstIndex(of: $0) }
                    XCTAssertEqual(positions, positions.sorted(), "\(list)")
                    // Versand ist immer irgendwo sichtbar: als eigene Karte oder im Preis-Schritt.
                    XCTAssertTrue(list.contains(.shipping) || (list.contains(.price) && inStep), "\(list)")
                }
            }
        }
    }

    /// Fotoleiste: zuerst das Foto für die Übergabe, dann Etikett und Mängel; nie mehr als drei.
    func testStripPhotos() {
        XCTAssertEqual(ResultForm.stripPhotos(main: "studio", all: ["teil", "etikett", "mangel"]), ["studio", "etikett", "mangel"])
        XCTAssertEqual(ResultForm.stripPhotos(main: "teil", all: ["teil"]), ["teil"])
        XCTAssertEqual(ResultForm.stripPhotos(main: "teil", all: [String]()), ["teil"], "ohne Fotoliste nur das Hauptfoto")
        XCTAssertEqual(ResultForm.stripPhotos(main: "a", all: ["a", "b", "c", "d", "e"]).count, ResultForm.maxPhotos)
    }

    /// Beschriftungen in der Reihenfolge der Kamera, so viele wie Fotos.
    func testPhotoLabels() {
        XCTAssertEqual(ResultForm.photoLabels(count: 3), [T("form.photo.item"), T("form.photo.label"), T("form.photo.flaw")])
        XCTAssertEqual(ResultForm.photoLabels(count: 1), [T("form.photo.item")])
        XCTAssertEqual(ResultForm.photoLabels(count: 0), [])
        XCTAssertEqual(ResultForm.photoLabels(count: 7).count, 3)
        for label in ResultForm.photoLabels(count: 3) {
            XCTAssertFalse(label.hasPrefix("form."), "Text fehlt: \(label)")
        }
    }

    /// WW-0273 (Stufe A): Ab Werk gilt die neue Fassung, der Schalter ist freigegeben (Rückweg: `released = false`).
    func testNewVersionByDefaultAfterRelease() {
        XCTAssertTrue(NewSurface.released)
    }
}
