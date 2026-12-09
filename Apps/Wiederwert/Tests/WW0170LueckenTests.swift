import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0170: Lücken der Bewertung 23:38 als Verhalten geprüft (Ein- und Ausgabe statt Wortsuche im Quelltext).
final class WW0170LueckenTests: XCTestCase {
    private let suiteName = "WW0170LueckenTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
        _ = ReturnSpeech.take()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        _ = ReturnSpeech.take()
        super.tearDown()
    }

    private func core(_ key: String) -> String { "<\(key)>" }

    // Nr. 1: Fehler- und Ablehnungsseite werden angesagt, mit dem sichtbaren Titel.

    func testFehlerseiteMitSichtbaremTitel() throws {
        let text = try XCTUnwrap(FailureAnnounce.text(reason: .analysis(.offline), coreText: core))
        XCTAssertTrue(text.hasPrefix("<failure.title>. "))
        // WW-0173: wie sichtbar – Titel, Grund des Kerns, „zählt nicht“.
        XCTAssertTrue(text.contains(try XCTUnwrap(AnalysisError.offline.errorDescription)))
        XCTAssertTrue(text.hasSuffix("<failure.notCounted>"))
    }

    func testAblehnungWirdAngesagt() throws {
        let ohneTitel = try XCTUnwrap(FailureAnnounce.text(reason: .rejected(ScanRejection(tip: "Fotografiere nur ein Teil.")), coreText: core))
        XCTAssertEqual(ohneTitel, "<rejection.title>. Fotografiere nur ein Teil.")
        let mitTitel = try XCTUnwrap(FailureAnnounce.text(reason: .rejected(ScanRejection(title: "Kein Kleidungsstück.", tip: "Tipp.")), coreText: core))
        XCTAssertEqual(mitTitel, "Kein Kleidungsstück. Tipp.", "kein doppelter Punkt")
    }

    func testOhneZustimmungStill() {
        XCTAssertNil(FailureAnnounce.text(reason: .analysis(.consentMissing), coreText: core))
    }

    // Nr. 2: Der Zähler zählt je abgelegtem Teil einmal, egal ob aus dem Ergebnis oder aus dem Stapel.

    func testZaehlerJeAbgelegtemTeil() {
        let teil = UUID()
        BoerseSetup.noteHandover(item: teil, defaults: defaults)   // erster Tipp im Ergebnis (nach dem Ablegen)
        BoerseSetup.noteHandover(item: teil, defaults: defaults)   // zweiter Tipp im Ergebnis
        BoerseSetup.noteHandover(item: teil, defaults: defaults)   // später aus dem Stapel
        XCTAssertEqual(BoerseSetup.handovers(defaults: defaults), 1)
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults))
    }

    // Nr. 6: Sätze ohne doppelten Punkt; „App fehlt“ wartet auf die Rückkehr.

    func testSaetzeOhneDoppeltenPunkt() {
        XCTAssertEqual(Announce.sentences(["Fotos nicht abgelegt.", "Vinted öffnete im Browser."]),
                       "Fotos nicht abgelegt. Vinted öffnete im Browser.")
        XCTAssertEqual(Announce.sentences(["A", nil, " ", "B"]), "A. B")
        XCTAssertEqual(Announce.sentences([nil, ""]), "")
        XCTAssertFalse(BoerseAssistantAnnounce.text(notice: "Hinweis.", opening: .failed, boerse: "Vinted")?.contains("..") ?? true)
    }

    func testAppFehltSprichtBeiRueckkehr() throws {
        let fehlt = try XCTUnwrap(ShareFailure.appMissing.notice(platformName: "Vinted", surfaceOn: true))
        XCTAssertTrue(fehlt.speaksOnReturn)
        XCTAssertFalse(try XCTUnwrap(ShareFailure.openFailed.notice(platformName: "Vinted", surfaceOn: true)).speaksOnReturn,
                       "nichts geöffnet: die App bleibt vorn, also sofort ansagen")
    }

    func testWartendeAnsageEinmalUndVerfaellt() {
        let start = Date(timeIntervalSince1970: 1_000)
        ReturnSpeech.hold("App fehlt", now: start)
        XCTAssertEqual(ReturnSpeech.take(now: start.addingTimeInterval(30)), "App fehlt")
        XCTAssertNil(ReturnSpeech.take(now: start.addingTimeInterval(31)), "nur einmal")
        ReturnSpeech.hold("alt", now: start)
        XCTAssertNil(ReturnSpeech.take(now: start.addingTimeInterval(ReturnSpeech.maxAge + 1)))
        ReturnSpeech.hold("  ", now: start)
        XCTAssertNil(ReturnSpeech.take(now: start))
    }

    // Nr. 10: Hinweis nur, solange der Artikel in der Liste steht, mit seiner Nummer.

    func testHinweisNurSolangeArtikelDa() {
        let list = (0..<3).map { PhotoStack.Entry(id: UUID(), photos: [Data([UInt8($0)])], uncertain: false) }
        let kaputt = list[1].id
        let text = PhotoStack.unreadableNotice(kaputt, in: list)
        XCTAssertEqual(text, T("photoStack.unreadable", 2))
        XCTAssertTrue(text?.contains("2") ?? false)
        let ohne = PhotoStack.removingWithUndo(kaputt, from: list).entries
        XCTAssertNil(PhotoStack.unreadableNotice(kaputt, in: ohne), "nach „Entfernen“ weg")
        XCTAssertNil(PhotoStack.unreadableNotice(nil, in: list))
    }
}
