import XCTest
import PhotoCore
@testable import Fundwert

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, das größere Stück und der Hinweis auf das fehlende Foto.
@MainActor
final class NeueGestaltungTests: XCTestCase {
    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Loeschen.ownKeys.contains(LookVariant.storageKey))
    }

    /// Das Stück ist in der neuen Gestaltung nie kleiner als bisher und auf hohen Bildschirmen größer.
    func testPieceIsAtLeastAsLarge() {
        for schirm in [667, 812, 852, 912, 956] as [CGFloat] {
            let bisher: CGFloat = Brettvergleich.hoehe(gross: false, bildschirm: schirm)
            XCTAssertGreaterThanOrEqual(Brettvergleich.grosseHoehe(bildschirm: schirm), bisher, "\(schirm)")
        }
        XCTAssertEqual(Brettvergleich.grosseHoehe(bildschirm: 667), 120)
        XCTAssertEqual(Brettvergleich.grosseHoehe(bildschirm: 912), 220)
    }

    /// Fehlt die Marke, sagt der Hinweis, dass sie gesucht wird, und nicht nur, wo.
    func testPhotoHintNamesTheMark() throws {
        let analysis = try demo()
        let mark = try XCTUnwrap(analysis.checklist.first { $0.id == "maker_mark" })
        let hint = Valuation.recommendation(for: analysis, asking: 0)
        XCTAssertEqual(hint, .takePhoto(mark.place, mark: true))
        XCTAssertEqual(hint.title, T("rec.photo.maker", mark.place))
        XCTAssertNotEqual(hint.title, T("rec.photo", mark.place))
    }

    /// Die Zeile in der neuen Gestaltung: kurzer Titel, darunter nur der Ort bis zum ersten Komma; vorgelesen wird der ganze.
    func testPhotoRowIsShort() throws {
        let wunsch = Valuation.fotowunsch(for: try demo())
        XCTAssertEqual(wunsch.titel, T("rec.photo.row.maker_mark"))
        XCTAssertEqual(wunsch.ort, "Unterseite des Fußes")
        XCTAssertTrue(wunsch.ganzerOrt.hasPrefix("Unterseite des Fußes, "))
    }

    func testPhotoRowNamesWhatIsMissing() throws {
        var item = try XCTUnwrap(demo().checklist.first)
        for id in ["maker_mark", "signature", "hallmark"] {
            item.id = id
            XCTAssertEqual(Valuation.fotowunsch(item).titel, T("rec.photo.row.\(id)"))
            XCTAssertNotEqual(Valuation.fotowunsch(item).titel, "rec.photo.row.\(id)", "Text fehlt")
        }
        item.id = "wear"
        XCTAssertEqual(Valuation.fotowunsch(item).titel, T("rec.photo.row.other"))
        item.place = ""
        XCTAssertEqual(Valuation.fotowunsch(item).ort, item.title, "ohne Ort nennt der Titel der Prüfung, worum es geht")
        item.id = "signature"
        XCTAssertEqual(Valuation.fotowunsch(item).ort, "")
    }

    /// Anderes bleibt beim allgemeinen Hinweis; ohne Ort nennt der Titel der Prüfung schon die Marke.
    func testOtherPhotosAreNotCalledMarks() throws {
        var item = try XCTUnwrap(demo().checklist.first)
        item.id = "wear"
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.place))
        item.id = "signature"
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.place, mark: true))
        item.place = ""
        XCTAssertEqual(Valuation.fotohinweis(item), .takePhoto(item.title))
    }
}
