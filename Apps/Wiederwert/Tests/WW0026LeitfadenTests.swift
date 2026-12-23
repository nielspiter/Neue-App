import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0026: kleine Behebungen aus den 30 Leitfaden-Fragen, nur neue Oberfläche (hinter `NewSurface.isOn`).
/// Antworten: `docs/qualitaet/wiederwert-leitfaden-30-fragen-neue-oberflaeche.md`.
final class WW0026LeitfadenTests: XCTestCase {
    // MARK: Frage 17: höchstens drei Eckenradien, keine Schatten auf Listen

    /// Die neue Oberfläche nutzt dieselben drei Radien wie der Kern (Karte 16, Taste 12, kleines Bild 8).
    func testAtMostThreeRadiiSharedWithCore() {
        // Seit 14.12.2026 gilt für den aktiven Grundstil „Preisauszeichner“ eine eigene Formensprache (ein Radius, 3 pt,
        // `testPriceTagSingleRadius`); die Kern-Radien gelten weiter für Stufe 1.
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            let surface: Set<CGFloat> = [style.cardRadius, style.buttonRadius, style.thumbnailRadius]
            let core: Set<CGFloat> = [PremiumMetrics.cardRadius, PremiumMetrics.buttonRadius, PremiumMetrics.tagRadius]
            XCTAssertTrue(surface.isSubset(of: core), "Radien \(surface) nicht aus \(core)")
            XCTAssertLessThanOrEqual(surface.union(core).count, 3)
            XCTAssertGreaterThanOrEqual(style.cardRadius, style.thumbnailRadius)
        }
    }

    /// „Preisauszeichner“: eine einzige Ecke für Karte, Taste und Bild (Etikett), höchstens drei Radien bleibt erfüllt.
    func testPriceTagSingleRadius() {
        let style = SurfaceStyle.priceTag
        XCTAssertEqual(Set([style.cardRadius, style.buttonRadius, style.thumbnailRadius]).count, 1)
    }

    /// „Orchidee“ (Projektstandard Design): Karte 20, Pillen-Knopf, Bild 12 – höchstens drei Radien, Karte runder als Bild.
    func testOrchidThreeRadii() {
        let style = SurfaceStyle.orchid
        XCTAssertLessThanOrEqual(Set([style.cardRadius, style.buttonRadius, style.thumbnailRadius]).count, 3)
        XCTAssertGreaterThanOrEqual(style.cardRadius, style.thumbnailRadius)
        XCTAssertTrue((16...24).contains(style.cardRadius))
    }

    /// Karten (auch die Stapel-Zeilen, eine Liste) tragen keinen Schatten, sondern einen feinen Rand.
    func testCardsWithoutShadow() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.orchid] {
            XCTAssertFalse(style.cardStyle.shadow)
            XCTAssertTrue(style.cardStyle.border)
        }
        // „Schaufenster“ (23.12.2026): ruhige Fläche, weder Schatten noch Rand.
        XCTAssertFalse(SurfaceStyle.current.cardStyle.shadow)
        XCTAssertFalse(SurfaceStyle.current.cardStyle.border)
    }

    // MARK: Frage 5: nach dem Ablegen sichtbar, mit „Rückgängig“

    /// Abgelegt, aber noch nicht übergeben (z. B. „Zurück und ändern“ in der Vorschau): Die Zeile erscheint.
    func testSavedNoteAfterPreviewBack() {
        XCTAssertTrue(ResultForm.showsSavedNote(saved: true, handedOver: false, autoSaved: false))
    }

    /// Nicht abgelegt, schon übergeben (dann zeigt die eigene Seite „Rückgängig“) oder beim Verlassen gesichert
    /// (eigene Zeile): keine zweite Zeile.
    func testNoSavedNoteOtherwise() {
        XCTAssertFalse(ResultForm.showsSavedNote(saved: false, handedOver: false, autoSaved: false))
        XCTAssertFalse(ResultForm.showsSavedNote(saved: true, handedOver: true, autoSaved: false))
        XCTAssertFalse(ResultForm.showsSavedNote(saved: true, handedOver: false, autoSaved: true))
    }

    /// Die Zeile nutzt vorhandene Texte, beide Sprachen gibt es schon.
    func testSavedNoteTextsExist() {
        for key in ["result.handedOver.done", "result.undo", "result.undo.hint", "result.undo.done"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    // MARK: Frage 15: nur die vier Textrollen

    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
    }

    /// Schriftgrößen außerhalb der vier Rollen (Titel 34, Kennzahl 32, Inhalt 17, Zusatz 13) gibt es in den Seiten der
    /// neuen Oberfläche nicht mehr (vorher Titel 2 mit 22, Titel 3 mit 20 und 15 pt).
    func testNewSurfacePagesUseOnlyTextRoles() throws {
        let files = ["Views/AfterSharePage.swift", "Views/ListingPreviewSheet.swift", "Views/SurfaceStackRow.swift"]
        let banned = [".font(.title2", ".font(.title3", ".font(.subheadline", ".font(.callout", ".font(.caption",
                      ".font(.title)", ".font(.title.", ".font(.system(size:"]
        for file in files {
            let text = try String(contentsOf: sourcesURL.appendingPathComponent(file), encoding: .utf8)
            for word in banned {
                XCTAssertFalse(text.contains(word), "\(file) nutzt \(word)")
            }
        }
    }
}
