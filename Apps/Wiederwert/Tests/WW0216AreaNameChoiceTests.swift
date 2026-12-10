import XCTest
@testable import Wiederwert

/// WW-0216: Namens-Kandidaten für den Bereich in der Vorschau. Ab Werk der bisherige Name; jeder Kandidat hat alle Wendungen.
final class WW0216AreaNameChoiceTests: XCTestCase {
    func testJederKandidatHatAlleWendungen() {
        XCTAssertEqual(AreaName.candidates.count, 6)
        XCTAssertEqual(Set(AreaName.candidates.map(\.id)).count, AreaName.candidates.count)
        for candidate in AreaName.candidates {
            for lang in ["de", "en"] {
                let expected = Set(AreaName.table[lang]?.keys.map { $0 } ?? [])
                let got = Set(candidate.forms[lang]?.keys.map { $0 } ?? [])
                XCTAssertEqual(got, expected, "\(candidate.id) \(lang)")
                XCTAssertFalse(candidate.forms[lang]?.values.contains { $0.isEmpty || $0.contains("{") } ?? true)
            }
        }
    }

    func testAbWerkUnveraendert() {
        XCTAssertEqual(AreaName.apply("{Area.in} ablegen", language: "de", choice: nil), AreaName.apply("{Area.in} ablegen", language: "de", choice: "gibt-es-nicht"))
        XCTAssertEqual(AreaName.forms("de", choice: nil), AreaName.table["de"])
    }

    func testWendungenPassen() {
        XCTAssertEqual(AreaName.apply("{Area.in} ablegen", language: "de", choice: "shelf"), "Im Regal ablegen")
        XCTAssertEqual(AreaName.apply("Teile in {area.your.dat}", language: "de", choice: "box"), "Teile in deiner Kiste")
        XCTAssertEqual(AreaName.apply("{Area.your}", language: "de", choice: "things"), "Deine Sachen")
        XCTAssertEqual(AreaName.apply("{Area}", language: "de", choice: "things"), "Meine Sachen")
        XCTAssertEqual(AreaName.apply("Back to {area.your}", language: "en", choice: "things"), "Back to your things")
        XCTAssertEqual(AreaName.apply("{Area.to}", language: "de", choice: "saleList"), "Zur Verkaufsliste")
    }

    func testSatzOhneEinzahlVerb() {
        // Mehrzahl-Kandidat („Meine Sachen“): kein „ist“ direkt nach dem Bereichsnamen.
        let de = AreaName.apply("Probier es später noch einmal; an {area.your.dat} ändert sich nichts.", language: "de", choice: "things")
        XCTAssertEqual(de, "Probier es später noch einmal; an deinen Sachen ändert sich nichts.")
    }
}
