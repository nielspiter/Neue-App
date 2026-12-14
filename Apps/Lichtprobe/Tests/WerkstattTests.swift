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

    func testBeispielbildHatBefund() {
        let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(Bildwerk.beispiel()))
        XCTAssertFalse(befunde.isEmpty, "Das Beispielbild für Bildschirmfotos soll etwas zu richten haben")
    }
}
