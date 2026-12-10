import XCTest
@testable import Wiederwert

/// Paket WW-0047: Ergebnis-Kopf, „Ablegen“ oben, Mehr-Menü; dazu die Werte für die Seite nach der Übergabe (WW-0048).
final class WW0047ResultHeadTests: XCTestCase {
    func testTexteSindUebersetzt() {
        for key in [ResultHead.headingKey, ResultHead.putAwayShortKey, ResultHead.putAwayA11yKey,
                    ResultHead.moreKey, ResultHead.moreA11yKey] {
            XCTAssertNotEqual(T(key), key, key)
        }
        XCTAssertEqual(T(ResultHead.putAwayA11yKey), T("result.next"), "VoiceOver sagt dasselbe wie der Knopf unten")
    }

    func testAblegenObenNurMitSchalterBrauchbarUndVorDerUebergabe() {
        XCTAssertTrue(ResultHead.showsTopPutAway(surfaceOn: true, usable: true, handedOver: false))
        XCTAssertFalse(ResultHead.showsTopPutAway(surfaceOn: false, usable: true, handedOver: false))
        XCTAssertFalse(ResultHead.showsTopPutAway(surfaceOn: true, usable: false, handedOver: false))
        XCTAssertFalse(ResultHead.showsTopPutAway(surfaceOn: true, usable: true, handedOver: true))
    }

    func testKarteImMenuUndUeberschriftNurMitSchalter() {
        XCTAssertTrue(ResultHead.sharesCardInMenu(surfaceOn: true, usable: true))
        XCTAssertFalse(ResultHead.sharesCardInMenu(surfaceOn: false, usable: true))
        XCTAssertFalse(ResultHead.sharesCardInMenu(surfaceOn: true, usable: false))
        XCTAssertTrue(ResultHead.showsHeading(surfaceOn: true))
        XCTAssertFalse(ResultHead.showsHeading(surfaceOn: false))
    }

    /// WW-0273 (Stufe A): ab Werk freigegeben, also neue Kopfzeile; ohne Freigabe (Rückweg) wieder die alte Oberfläche.
    func testSchalterAbWerkAnAlsoNeueOberflaeche() {
        let suite = "WW0047ResultHeadTests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let on = NewSurface.isOn(defaults: defaults)
        XCTAssertTrue(ResultHead.showsHeading(surfaceOn: on))
        XCTAssertTrue(ResultHead.showsTopPutAway(surfaceOn: on, usable: true, handedOver: false))
        XCTAssertTrue(ResultHead.sharesCardInMenu(surfaceOn: on, usable: true))
        let back = NewSurface.isOn(defaults: defaults, released: false)
        XCTAssertFalse(ResultHead.showsHeading(surfaceOn: back))
        XCTAssertFalse(ResultHead.showsTopPutAway(surfaceOn: back, usable: true, handedOver: false))
        XCTAssertFalse(ResultHead.sharesCardInMenu(surfaceOn: back, usable: true))
        defaults.removePersistentDomain(forName: suite)
    }

    /// Mit echten Werten greifen die neuen Teile der Seite nach der Übergabe (sonst wären sie unsichtbar).
    func testSeiteNachUebergabeBekommtEchteWerte() {
        let input = ResultHead.afterShareInput(platform: .vinted, gaps: [.price], flawsText: "Knötchen am Ärmel", photoCount: 3)
        XCTAssertEqual(input.platform, .vinted)
        XCTAssertNotNil(AfterShare.gapHintKey(gaps: input.gaps))
        XCTAssertTrue(AfterShare.showsFlawPhotoHint(flawsText: input.flawsText, hasExtraPhoto: input.hasExtraPhoto))
    }

    func testOhneZusatzfotoOderMangelKeinHinweis() {
        let single = ResultHead.afterShareInput(platform: .vinted, gaps: [], flawsText: "Knötchen", photoCount: 1)
        XCTAssertFalse(single.hasExtraPhoto)
        XCTAssertNil(AfterShare.gapHintKey(gaps: single.gaps))
        XCTAssertFalse(AfterShare.showsFlawPhotoHint(flawsText: single.flawsText, hasExtraPhoto: single.hasExtraPhoto))
        let none = ResultHead.afterShareInput(platform: .vinted, gaps: [], flawsText: "", photoCount: 2)
        XCTAssertFalse(AfterShare.showsFlawPhotoHint(flawsText: none.flawsText, hasExtraPhoto: none.hasExtraPhoto))
    }

    /// Die Quelle gibt die neuen Parameter wirklich an `AfterSharePage` weiter (Schutz gegen versehentliches Entfernen).
    func testItemResultViewGibtWerteAnAfterSharePage() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ItemResultView.swift")
        let text = try String(contentsOf: file, encoding: .utf8)
        for part in ["platform: platform,", "gaps: gaps,", "flawsText: Selling.flawsText(current),", "hasExtraPhoto: photos.count > 1"] {
            XCTAssertTrue(text.contains(part), part)
        }
    }
}
