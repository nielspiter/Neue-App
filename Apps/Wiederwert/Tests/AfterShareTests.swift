import XCTest
@testable import Wiederwert

/// Lücken-Bericht 3.12.2026, Pflicht Nr. 8: Nach einem Plattformwechsel spricht die Karte nicht mehr vom „kopierten Text“,
/// und die Plattform öffnet sich nur, wenn das Foto wirklich gesichert ist.
final class AfterShareTests: XCTestCase {
    func testTextGiltNurFuerDieselbePlattform() {
        let id = UUID()
        let vinted: String = Selling.clipboardOwner(itemID: id, platform: .vinted)
        let ebay: String = Selling.clipboardOwner(itemID: id, platform: .ebay)
        XCTAssertTrue(AfterShare.textStillCopied(copiedFor: vinted, current: vinted))
        XCTAssertFalse(AfterShare.textStillCopied(copiedFor: vinted, current: ebay), "nach Plattformwechsel ist nichts mehr kopiert")
        XCTAssertFalse(AfterShare.textStillCopied(copiedFor: nil, current: vinted), "ohne Teilen ist nichts kopiert")
    }

    func testTextGiltNichtFuerEinAnderesTeil() {
        let first: String = Selling.clipboardOwner(itemID: UUID(), platform: .vinted)
        let second: String = Selling.clipboardOwner(itemID: UUID(), platform: .vinted)
        XCTAssertFalse(AfterShare.textStillCopied(copiedFor: first, current: second))
    }

    func testPlattformOeffnetNurNachGesichertemFoto() {
        XCTAssertEqual(AfterShare.afterSave(saved: true), .openPlatform)
        XCTAssertEqual(AfterShare.afterSave(saved: false), .reportMissing)
    }

    func testHinweisNenntKopiertenTextNurWennErDaIst() {
        XCTAssertEqual(AfterShare.hintKey(textCopied: true), "result.open.hint")
        XCTAssertEqual(AfterShare.hintKey(textCopied: false), "result.open.hint.photoOnly")
        // Beide Schlüssel sind übersetzt (ein fehlender Schlüssel käme als Schlüssel selbst zurück).
        for key in [AfterShare.hintKey(textCopied: true), AfterShare.hintKey(textCopied: false), "result.open.hint.switched",
                    "result.photo.missing", "result.open.withoutPhoto"] {
            XCTAssertNotEqual(T(key, "Vinted"), key)
        }
        XCTAssertFalse(T("result.open.hint.photoOnly", "Vinted").localizedCaseInsensitiveContains("kopiert"))
        XCTAssertFalse(T("result.open.hint.photoOnly", "Vinted").localizedCaseInsensitiveContains("copied"))
    }
}

/// Paket WW-0007: Die eigene Seite „Übergeben, noch nicht online“ (nur hinter `NewSurface.isOn`).
final class AfterSharePageTests: XCTestCase {
    func testDreiKnoepfeInDerRichtigenReihenfolge() {
        XCTAssertEqual(AfterShare.PageAction.allCases, [.isOnline, .nextOpen, .keepScanning])
        XCTAssertEqual(AfterShare.PageAction.allCases.map(\.titleKey), ["online.yes", "stack.nextOpen", "stack.keepScanning"])
        for action in AfterShare.PageAction.allCases {
            XCTAssertNotEqual(T(action.titleKey), action.titleKey, "Knopftext fehlt: \(action.titleKey)")
            XCTAssertFalse(action.systemImage.isEmpty)
        }
    }

    func testNurJaIstOnlineSetztOnline() {
        XCTAssertEqual(AfterShare.PageAction.allCases.filter(\.setsOnline), [.isOnline])
    }

    func testDieSeiteSagtNochNichtOnlineBisDerNutzerBestaetigt() {
        for stage in [SaleStage.valued, .priced] {
            XCTAssertTrue(AfterShare.canMarkOnline(stage: stage))
            XCTAssertEqual(AfterShare.titleKey(stage: stage), "afterShare.title")
            XCTAssertEqual(AfterShare.bodyKey(stage: stage), "afterShare.body")
        }
        for stage in [SaleStage.listed, .sold, .done] {
            XCTAssertFalse(AfterShare.canMarkOnline(stage: stage))
            XCTAssertEqual(AfterShare.titleKey(stage: stage), "afterShare.title.online")
        }
        XCTAssertFalse(AfterShare.canMarkOnline(stage: nil))
        XCTAssertTrue(T("afterShare.title").localizedCaseInsensitiveContains("noch nicht online") || T("afterShare.title").localizedCaseInsensitiveContains("not online"))
    }

    func testSeiteNurMitSchalterNachUebergabeUndBrauchbarerAuswertung() {
        XCTAssertTrue(AfterShare.showsOwnPage(surfaceOn: true, handedOver: true, usable: true, backToListing: false))
        // Schalter aus: immer die alte Fassung.
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: false, handedOver: true, usable: true, backToListing: false))
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: true, handedOver: false, usable: true, backToListing: false))
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: true, handedOver: true, usable: false, backToListing: false))
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: true, handedOver: true, usable: true, backToListing: true))
    }

    /// WW-0273 (Stufe A): ab Werk an, die eigene Seite erscheint; ohne Freigabe (Rückweg) wieder die alte Fassung.
    func testSchalterIstAbWerkAn() {
        let suite = "AfterSharePageTests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        XCTAssertTrue(AfterShare.showsOwnPage(surfaceOn: NewSurface.isOn(defaults: defaults), handedOver: true, usable: true, backToListing: false))
        XCTAssertFalse(AfterShare.showsOwnPage(surfaceOn: NewSurface.isOn(defaults: defaults, released: false), handedOver: true, usable: true, backToListing: false))
        defaults.removePersistentDomain(forName: suite)
    }

    func testNaechstesOffenesTeilNurWennEsEinsGibt() {
        XCTAssertTrue(AfterShare.showsNextOpen(hasNextOpen: true))
        XCTAssertFalse(AfterShare.showsNextOpen(hasNextOpen: false), "ohne Teil ausblenden, nicht ausgrauen")
    }

    func testHinweisFehlendeAngabeNurMitLuecke() {
        XCTAssertNil(AfterShare.gapHintKey(gaps: []))
        let key = AfterShare.gapHintKey(gaps: [.price])
        XCTAssertEqual(key, "stackitem.atPlatform.body")
        XCTAssertNotEqual(T(key!, "Vinted", "x"), key)
    }

    func testMangelFotoHinweisNurMitMangelUndZweitemFoto() {
        XCTAssertTrue(AfterShare.showsFlawPhotoHint(flawsText: "Knötchen", hasExtraPhoto: true))
        XCTAssertFalse(AfterShare.showsFlawPhotoHint(flawsText: "Knötchen", hasExtraPhoto: false))
        XCTAssertFalse(AfterShare.showsFlawPhotoHint(flawsText: "", hasExtraPhoto: true))
        XCTAssertNotEqual(T("handover.flawPhoto", "x", "Vinted"), "handover.flawPhoto")
        XCTAssertNotEqual(T("result.open.platform", "Vinted"), "result.open.platform")
    }

    func testNeueTexteSindUebersetzt() {
        for key in ["afterShare.title", "afterShare.title.online", "afterShare.body", "afterShare.body.online",
                    "afterShare.noNext", "afterShare.back"] {
            XCTAssertNotEqual(T(key, "Vinted"), key, key)
        }
    }
}

/// Bildfolgen echter Aufgaben (`-taskShot`): Jede Szene aus `screenshots.txt` ist bekannt und beschreibt den richtigen Stand.
final class TaskSceneTests: XCTestCase {
    func testJedeSzeneIstBekannt() {
        for name in TaskScene.names {
            XCTAssertNotNil(TaskScene.named(name), name)
        }
        XCTAssertNil(TaskScene.named(nil))
        XCTAssertNil(TaskScene.named("gibt-es-nicht"))
        XCTAssertEqual(TaskScene.named("start"), TaskScene())
    }

    func testAufgabeAHatPreisAufgabeBNicht() {
        XCTAssertEqual(TaskScene.named("a-stack")?.sharedPrice, TaskScene.ownPrice)
        XCTAssertEqual(TaskScene.named("a-item")?.opens, .item)
        XCTAssertNil(TaskScene.named("b-stack")?.sharedPrice)
        XCTAssertEqual(TaskScene.named("b-stack")?.addsSharedItem, true)
        // Offen bleibt offen (Messlatte Nr. 37): Online ist das Teil erst in den Szenen nach „Ja, ist online“.
        XCTAssertEqual(TaskScene.named("b-item")?.sharedOnline, false)
        XCTAssertEqual(TaskScene.named("b-online")?.sharedOnline, true)
    }

    func testVerkaufStehtErstNachDemEintragen() {
        for name in ["c-item", "c-plan", "c-sheet"] {
            XCTAssertEqual(TaskScene.named(name)?.sellsListed, false, name)
        }
        XCTAssertEqual(TaskScene.named("c-sold")?.sellsListed, true)
        XCTAssertEqual(TaskScene.named("c-earnings")?.sellsListed, true)
        XCTAssertEqual(TaskScene.named("d-saved")?.savesBargain, true)
    }
}
