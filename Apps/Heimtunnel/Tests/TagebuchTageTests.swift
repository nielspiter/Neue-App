import XCTest
@testable import Heimtunnel

/// Tagebuch nach Tagen (Astra 5-a): Gruppen je Kalendertag, Tunnel-Zeit je Tag, Zuhause, Startart, ältere Dateien laden weiter.
final class TagebuchTageTests: XCTestCase {
    private var kalender: Calendar {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        return k
    }

    func testGruppenJeTagNeuesterZuerst() {
        let k = kalender
        let tag = k.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 0)) ?? Date()
        let tb = Tagebuch(eintraege: [
            TagebuchEintrag(beginn: tag.addingTimeInterval(8 * 3_600), wlanName: "Zug", dauer: 1_680, geschuetzt: true,
                            zuhauseName: "Wien", automatisch: true),
            TagebuchEintrag(beginn: tag.addingTimeInterval(12 * 3_600), wlanName: "Café", dauer: 2_520, geschuetzt: true,
                            zuhauseName: "Wien", automatisch: false),
            TagebuchEintrag(beginn: tag.addingTimeInterval(13 * 3_600), wlanName: "Hotel", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: tag.addingTimeInterval(-5 * 3_600), wlanName: "Hotel", dauer: 3_180, geschuetzt: true,
                            zuhauseName: "Grado")
        ])
        let gruppen = tb.nachTagen(kalender: k)
        XCTAssertEqual(gruppen.count, 2)
        XCTAssertEqual(gruppen[0].tag, tag)
        XCTAssertEqual(gruppen[0].eintraege.map(\.wlanName), ["Hotel", "Café", "Zug"])
        // Nur Tunnel-Zeit zählt (42 + 28 Minuten), das ungeschützte WLAN nicht.
        XCTAssertEqual(gruppen[0].geschuetzteDauer, 4_200, accuracy: 0.1)
        XCTAssertEqual(gruppen[0].zuhauseNamen, ["Wien"])
        XCTAssertEqual(gruppen[1].zuhauseNamen, ["Grado"])
        XCTAssertTrue(Tagebuch().nachTagen(kalender: k).isEmpty)
    }

    func testStartArt() {
        XCTAssertEqual(Tagebuch.automatisch(vonHand: true, autoSchutzAn: true), false)
        XCTAssertEqual(Tagebuch.automatisch(vonHand: false, autoSchutzAn: true), true)
        XCTAssertNil(Tagebuch.automatisch(vonHand: false, autoSchutzAn: false))
    }

    func testAlterEintragOhneNeueFelderLaedt() throws {
        let json = #"{"eintraege":[{"id":"8D2A7A61-3C55-4F1B-9C55-1D2B3C4D5E6F","beginn":0,"wlanName":"Café","dauer":60,"geschuetzt":true}]}"#
        let tb = try JSONDecoder().decode(Tagebuch.self, from: Data(json.utf8))
        XCTAssertEqual(tb.eintraege.count, 1)
        XCTAssertNil(tb.eintraege[0].zuhauseName)
        XCTAssertNil(tb.eintraege[0].automatisch)
    }
}
