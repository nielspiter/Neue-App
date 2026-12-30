import XCTest
import SwiftData
import PhotoCore
@testable import Boerse

/// Nichts geht still verloren: Sichern, Verwerfen, Löschen und Rückgängig (Spitzenplan 30.12.2026).
@MainActor
final class SpitzenplanTests: XCTestCase {
    private struct Voll: Error {}

    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        Sicherungsmeldung.shared.zeigt = false
        Zuruecknahme.shared.vergiss()
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    private func daten(_ art: BuchungsArt, _ datum: Date, _ stueck: Double, _ kurs: Double) -> BuchungsDaten {
        BuchungsDaten(datum: datum, art: art, isin: isin, stueck: stueck, kurs: kurs, betrag: stueck * kurs)
    }

    private func buche(_ art: BuchungsArt, _ datum: Date, _ stueck: Double, _ kurs: Double) {
        XCTAssertTrue(Verbuchung.speichere(daten(art, datum, stueck, kurs), name: "Vanguard FTSE All-World", papierArt: .etf, quelle: .dokument,
                                           belegZeilen: "Stück \(Int(stueck))", darfNeuePosition: true, in: context))
    }

    private func positionen() throws -> [Position] { try context.fetch(FetchDescriptor<Position>()) }
    private func buchungen() throws -> [Buchung] { try context.fetch(FetchDescriptor<Buchung>()) }

    // MARK: Sichern

    func testFailedSaveIsNeverReportedAsSaved() throws {
        let ok = Verbuchung.speichere(daten(.kauf, tag(1, 5), 10, 100), name: "X", papierArt: .etf, quelle: .hand, darfNeuePosition: true, in: context,
                                      sichern: { _ in throw Voll() })
        XCTAssertFalse(ok)
        XCTAssertTrue(try positionen().isEmpty)
        XCTAssertTrue(try buchungen().isEmpty)
    }

    func testFailedDeleteKeepsTheBooking() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let b = try XCTUnwrap(try buchungen().first)
        XCTAssertTrue(Verbuchung.loesche([b], in: context, sichern: { _ in throw Voll() }).isEmpty, "Kein „Rückgängig“ für etwas, das nicht gelöscht ist")
        XCTAssertTrue(Sicherungsmeldung.shared.zeigt)
        let frisch = ModelContext(container)
        XCTAssertEqual(try frisch.fetchCount(FetchDescriptor<Buchung>()), 1)
        XCTAssertEqual(try frisch.fetchCount(FetchDescriptor<Position>()), 1)
    }

    func testStatementIsSavedCompletelyOrNotAtAll() throws {
        let posten = [Auszugsposten(isin: isin, name: "A", art: .etf, stueck: 5, kurs: 100, beleg: ""),
                      Auszugsposten(isin: "DE0008404005", name: "B", art: .aktie, stueck: 2, kurs: 200, beleg: "")]
        XCTAssertFalse(Verbuchung.uebernimm(posten, tag: tag(3, 1), in: context, sichern: { _ in throw Voll() }))
        XCTAssertTrue(try positionen().isEmpty)
        XCTAssertTrue(Verbuchung.uebernimm(posten, tag: tag(3, 1), in: context))
        XCTAssertEqual(try positionen().count, 2)
    }

    // MARK: Angaben bleiben

    func testWrongSaleDoesNotEraseWhatTheUserEntered() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let p = try XCTUnwrap(try positionen().first)
        p.laufendeKostenProzent = 0.22
        p.anbieter = "Mein Anbieter"
        p.land = "US"
        buche(.verkauf, tag(2, 5), 10, 110)
        XCTAssertTrue(try positionen().isEmpty)
        let verkauf = try XCTUnwrap(try buchungen().first { $0.art == .verkauf })
        XCTAssertEqual(Verbuchung.papierArt(zu: verkauf, in: context), .etf)
        Verbuchung.loesche([verkauf], in: context)
        let wieder = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(wieder.stueck, 10)
        XCTAssertEqual(wieder.einstand, 1000, accuracy: 0.001)
        XCTAssertEqual(wieder.laufendeKostenProzent, 0.22)
        XCTAssertEqual(wieder.anbieter, "Mein Anbieter")
        XCTAssertEqual(wieder.land, "US")
        XCTAssertEqual(wieder.art, .etf, "Aus dem ETF darf keine Aktie werden")
        XCTAssertTrue(try buchungen().allSatisfy(\.angaben.isEmpty))
    }

    func testOwnPriceGivesWayToANewerSlip() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let p = try XCTUnwrap(try positionen().first)
        p.letzterKurs = 150
        p.kursStand = tag(3, 1)
        p.kursVonHand = true
        buche(.verkauf, tag(2, 5), 10, 110)
        buche(.kauf, tag(4, 5), 1, 120)
        XCTAssertEqual(try positionen().first?.letzterKurs ?? 0, 120, accuracy: 0.001)
    }

    // MARK: Rückgängig

    func testUndoBringsBackExactlyTheSameNumbers() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        buche(.kauf, tag(2, 5), 5, 110)
        let zweite = try XCTUnwrap(try buchungen().first { $0.stueck == 5 })
        Zuruecknahme.shared.biete("x", Verbuchung.loesche([zweite], in: context))
        XCTAssertEqual(try positionen().first?.stueck, 10)
        Zuruecknahme.shared.holeZurueck(in: context)
        XCTAssertNil(Zuruecknahme.shared.angebot)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(p.stueck, 15)
        XCTAssertEqual(p.einstand, 1550, accuracy: 0.001)
        XCTAssertEqual(try buchungen().first { $0.stueck == 5 }?.belegZeilen, "Stück 5")
    }

    func testUndoBringsBackAWholePosition() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let p = try XCTUnwrap(try positionen().first)
        p.laufendeKostenProzent = 0.22
        let kopien = Verbuchung.loesche(p, in: context)
        XCTAssertTrue(try positionen().isEmpty)
        XCTAssertTrue(Verbuchung.stelleWiederHer(kopien, in: context))
        XCTAssertEqual(try positionen().first?.stueck, 10)
        XCTAssertEqual(try positionen().first?.laufendeKostenProzent, 0.22)
        XCTAssertEqual(try buchungen().count, 1)
    }

    // MARK: Jede Buchung ist zu finden

    func testEveryBookingWithoutAHoldingIsListed() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        XCTAssertTrue(WeitereBuchungenView.liste(positionen: try positionen(), buchungen: try buchungen()).isEmpty)
        let gebuehr = BuchungsDaten(datum: tag(3, 1), art: .gebuehr, isin: "", betrag: 9.9)
        XCTAssertTrue(Verbuchung.speichere(gebuehr, name: "Bank", papierArt: .aktie, quelle: .hand, darfNeuePosition: true, in: context))
        XCTAssertEqual(WeitereBuchungenView.liste(positionen: try positionen(), buchungen: try buchungen()).map(\.art), [.gebuehr])
        buche(.verkauf, tag(4, 5), 10, 110)
        XCTAssertEqual(WeitereBuchungenView.liste(positionen: try positionen(), buchungen: try buchungen()).count, 3)
        let verkauf = try XCTUnwrap(Rechner.verkaeufe(try buchungen().map(\.daten)).first)
        XCTAssertEqual(verkauf.kennung, try buchungen().first { $0.art == .verkauf }?.persistentModelID)
    }

    // MARK: Entwurf und Kalender

    func testOnlyRealChangesAskBeforeClosing() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let b = try XCTUnwrap(try buchungen().first)
        let vorher = Entwurf(buchung: b, papierArt: .etf)
        var e = vorher
        XCTAssertEqual(e.fingerabdruck, vorher.fingerabdruck)
        e.setze(.stueck, "11")
        XCTAssertNotEqual(e.fingerabdruck, vorher.fingerabdruck)
        e = vorher
        e.papierArt = .aktie
        XCTAssertNotEqual(e.fingerabdruck, vorher.fingerabdruck)
    }

    /// Steuerjahr und Freibetrag zählen gregorianisch, gleich welchen Kalender das iPhone führt.
    func testYearsAreAlwaysGregorian() {
        XCTAssertEqual(Calendar.app.identifier, .gregorian)
        for art in [Calendar.Identifier.islamicUmmAlQura, .buddhist, .japanese] {
            let c = TextLanguage.calendar(device: Calendar(identifier: art))
            XCTAssertEqual(c.component(.year, from: tag(6, 15)), 2026)
        }
        var stil = Date.FormatStyle.dateTime.year(.defaultDigits)
        stil.calendar = Calendar(identifier: .buddhist)
        XCTAssertTrue(tag(6, 15).local(stil).contains("2026"), tag(6, 15).local(stil))
    }
}
