import XCTest
@testable import Lichtprobe

final class WerkstattTests: XCTestCase {
    private func frischeDefaults() -> UserDefaults {
        let name = "lichtprobe.test.\(UUID().uuidString)"
        return UserDefaults(suiteName: name)!
    }

    private func datum(_ tag: Int) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c.date(from: DateComponents(year: 2026, month: 12, day: tag, hour: 12))!
    }

    func testFuenfGratisProWoche() {
        let k = WochenKontingent(defaults: frischeDefaults())
        let montag = datum(14)
        XCTAssertEqual(k.uebrig(montag), 5)
        for _ in 0..<5 { k.zaehle(montag) }
        XCTAssertEqual(k.uebrig(montag), 0)
        XCTAssertEqual(k.uebrig(datum(18)), 0, "gleiche Woche")
    }

    func testNeueWocheBeginntBeiNull() {
        let k = WochenKontingent(defaults: frischeDefaults())
        for _ in 0..<5 { k.zaehle(datum(14)) }
        XCTAssertEqual(k.uebrig(datum(21)), 5)
        k.zaehle(datum(21))
        XCTAssertEqual(k.uebrig(datum(21)), 4)
    }

    func testStufenText() {
        XCTAssertEqual(0.5.stufe, "½")
        XCTAssertEqual(1.0.stufe, "1")
        XCTAssertEqual(1.5.stufe, "1½")
        XCTAssertEqual(2.0.stufe, "2")
    }

    func testProbestreifenHatFuenfStufenUmDenVorschlag() {
        let befunde = [Befund(art: .dunkel, wert: 1.5)]
        let k = Korrektur.vorschlag(fuer: befunde)
        let stufen = Korrektur.probestreifen(k, art: .dunkel)
        XCTAssertEqual(stufen.map(\.belichtung), [0.5, 1.0, 1.5, 2.0, 2.5])
    }

    func testBeispielfotoHatBefund() {
        let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(Bildwerk.beispiel()))
        XCTAssertTrue(befunde.contains { $0.art == .dunkel }, "Das Beispielfoto ist absichtlich zu dunkel: \(befunde)")
        XCTAssertTrue(befunde.contains { $0.art == .horizont }, "Das Beispielfoto ist absichtlich schief: \(befunde)")
        XCTAssertFalse(befunde.contains { $0.art == .unscharf }, "Das Beispielfoto ist scharf: \(befunde)")
    }

    func testErgebnisZeileSagtNurWasPassiertIst() {
        let dunkel = Befund(art: .dunkel, wert: 1)
        XCTAssertTrue(BefundText.gerichtet(.dunkel, Korrektur(belichtung: 1)))
        XCTAssertFalse(BefundText.gerichtet(.dunkel, Korrektur(belichtung: 0)))
        XCTAssertNotEqual(BefundText.ergebnis(dunkel, korrektur: Korrektur()), BefundText.erledigt(dunkel))
    }
}
