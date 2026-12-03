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
