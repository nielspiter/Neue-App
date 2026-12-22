import XCTest
import SwiftUI
import SwiftData
@testable import Boerse

@MainActor
final class WirkungTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    private func buche(_ art: BuchungsArt, _ datum: Date, _ stueck: Double, _ kurs: Double, papier: PapierArt = .etf) {
        XCTAssertTrue(Verbuchung.speichere(BuchungsDaten(datum: datum, art: art, isin: isin, stueck: stueck, kurs: kurs, betrag: stueck * kurs),
                                           name: "Vanguard FTSE All-World", papierArt: papier, quelle: .dokument, darfNeuePosition: true, in: context))
    }

    private func positionen() throws -> [Position] { try context.fetch(FetchDescriptor<Position>()) }
    private func buchungen() throws -> [Buchung] { try context.fetch(FetchDescriptor<Buchung>()) }

    // P2
    func testSaleEnteredBeforePurchase() throws {
        buche(.verkauf, tag(3, 1), 4, 120)
        XCTAssertTrue(try positionen().isEmpty)
        buche(.kauf, tag(1, 5), 10, 100)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(p.stueck, 6, accuracy: 0.0001)
        XCTAssertEqual(p.einstand, 600, accuracy: 0.01)
        XCTAssertEqual(p.letzterKurs, 120, accuracy: 0.001)
    }

    func testDeletingBookingChangesHolding() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        buche(.kauf, tag(2, 5), 5, 110)
        try positionen().first?.laufendeKostenProzent = 0.22
        let zweite = try XCTUnwrap(try buchungen().first { $0.stueck == 5 })
        XCTAssertTrue(Verbuchung.bleibtBestand(isin, ohne: [zweite], in: context))
        Verbuchung.loesche([zweite], in: context)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(p.stueck, 10)
        XCTAssertEqual(p.einstand, 1000, accuracy: 0.01)
        XCTAssertEqual(p.letzterKurs, 100, accuracy: 0.001)
        XCTAssertEqual(p.laufendeKostenProzent, 0.22)
        let rest = try buchungen()
        XCTAssertFalse(Verbuchung.bleibtBestand(isin, ohne: rest, in: context))
        Verbuchung.loesche(rest, in: context)
        XCTAssertTrue(try positionen().isEmpty)
    }

    func testCorrectingBookingRecalculates() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        let b = try XCTUnwrap(try buchungen().first)
        var neu = b.daten
        neu.stueck = 0.5873
        neu.betrag = 58.73
        Verbuchung.aendere(b, auf: neu, name: b.name, papierArt: .etf, in: context)
        XCTAssertEqual(try positionen().first?.stueck ?? 0, 0.5873, accuracy: 0.000001)
        XCTAssertEqual(try positionen().first?.einstand ?? 0, 58.73, accuracy: 0.001)
    }

    func testDeletingPositionRemovesItsBookings() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        Verbuchung.loesche(try XCTUnwrap(try positionen().first), in: context)
        XCTAssertTrue(try positionen().isEmpty)
        XCTAssertTrue(try buchungen().isEmpty)
    }

    func testDuplicateIsRecognised() {
        buche(.kauf, tag(1, 5), 10, 100)
        var gleich = BuchungsDaten(datum: tag(1, 5), art: .kauf, isin: isin, stueck: 10, kurs: 100, betrag: 1000)
        XCTAssertTrue(Verbuchung.istDublette(gleich, in: context))
        gleich.stueck = 11
        XCTAssertFalse(Verbuchung.istDublette(gleich, in: context))
    }

    // P3
    func testMissingFundCostsAreCounted() {
        let etf = PositionsDaten(isin: "A", name: "ETF", art: .etf, stueck: 1, einstand: 1, kurs: 100, kursStand: .now)
        var mit = etf
        mit.ter = 0.2
        let aktie = PositionsDaten(isin: "B", name: "Aktie", art: .aktie, stueck: 1, einstand: 1, kurs: 100, kursStand: .now)
        XCTAssertEqual(Rechner.terFehlt([etf, mit, aktie]).fehlt, 1)
        XCTAssertEqual(Rechner.terFehlt([etf, mit, aktie]).fonds, 2)
        XCTAssertEqual(Vorschlag.land(isin: "DE0008404005", art: .aktie), "DE")
        XCTAssertNil(Vorschlag.land(isin: "IE00BK5BQT80", art: .etf))
        XCTAssertNil(Vorschlag.land(isin: "XS0000000009", art: .anleihe))
    }

    // P4
    private let dividendeUSD = """
    Dividendengutschrift
    Apple Inc. Registered Shares o.N.
    ISIN US0378331005
    Stück 100
    Dividende pro Stück 0,25 USD
    Zahltag 14.05.2026
    Bruttobetrag USD 25,00
    Devisenkurs EUR/USD 1,2500
    Quellensteuer 15,00 % USD 3,75
    Ausmachender Betrag EUR 17,00
    """

    func testDollarDividendIsConverted() {
        let r = DokumentLeser.parse(text: dividendeUSD, heim: "EUR")
        XCTAssertEqual(r.fremdwaehrung, "USD")
        XCTAssertEqual(r.umrechnung ?? 0, 0.8, accuracy: 0.0001)
        XCTAssertEqual(r.bruttobetrag ?? 0, 20, accuracy: 0.001)
        XCTAssertEqual(r.quellensteuer ?? 0, 3, accuracy: 0.001)
        XCTAssertEqual(r.steuern, 0)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 17, accuracy: 0.001)
        let e = Entwurf(erkannt: r)
        XCTAssertTrue(e.offenePruefung.contains(.betrag))
        XCTAssertEqual(e.buchung.quellensteuer, 3, accuracy: 0.001)
        XCTAssertEqual(Rechner.netto(e.buchung), 17, accuracy: 0.001)
    }

    func testDollarWithoutRateStaysEmpty() {
        let ohne = """
        Dividendengutschrift
        ISIN US0378331005
        Stück 100
        Zahltag 14.05.2026
        Bruttobetrag USD 25,00
        """
        let r = DokumentLeser.parse(text: ohne, heim: "EUR")
        XCTAssertNil(r.bruttobetrag)
        XCTAssertEqual(r.fremdwaehrung, "USD")
        let e = Entwurf(erkannt: r)
        XCTAssertEqual(e.betrag, "")
        XCTAssertFalse(e.kannSpeichern)
    }

    // P5
    func testMissingDateMustBeConfirmed() {
        let r = DokumentLeser.parse(text: "Wertpapierabrechnung Kauf\nISIN IE00BK5BQT80\nStück 10\nKurs 100,00 EUR\nKurswert EUR 1.000,00", heim: "EUR")
        XCTAssertNil(r.datum)
        var e = Entwurf(erkannt: r)
        XCTAssertEqual(e.offenePruefung, [.datum])
        e.bestaetigt.insert(.datum)
        XCTAssertTrue(e.offenePruefung.isEmpty)
        XCTAssertTrue(Entwurf(erkannt: ErkannteAbrechnung()).unsicher.isSuperset(of: [.art, .datum]))
    }

    func testPortfolioStatementIsNotAPurchase() {
        let auszug = "Depotauszug zum 30.11.2026\nIE00BK5BQT80 Stück 85\nIE00B4L5Y983 Stück 60\nDE0008404005 Stück 15"
        XCTAssertTrue(DokumentLeser.istAuszug(auszug))
        XCTAssertFalse(DokumentLeser.istAuszug(dividendeUSD))
    }

    // P6
    func testJointAssessmentDoublesAllowance() {
        XCTAssertEqual(DepotEinstellung.freistellung(nachUmschalten: true, bisher: 1000), 2000)
        XCTAssertEqual(DepotEinstellung.freistellung(nachUmschalten: false, bisher: 2000), 1000)
        XCTAssertEqual(DepotEinstellung.freistellung(nachUmschalten: true, bisher: 300), 300)
    }

    func testNumberWithNarrowSpaces() {
        XCTAssertEqual(DokumentLeser.zahl("1\u{202F}000"), 1000)
        XCTAssertEqual(DokumentLeser.zahl("1\u{00A0}234,50"), 1234.5)
    }

    // P7
    func testExportKeepsFractions() {
        let p = PositionsDaten(isin: isin, name: "ETF", art: .etf, stueck: 0.5873, einstand: 60, kurs: 102.1635, kursStand: .now)
        let zeile = Rechner.csv(positionen: [p], buchungen: []).split(separator: "\n")[1]
        XCTAssertTrue(zeile.contains(";0,5873;102,1635;"), String(zeile))
    }

    func testDemoIsMarkedConsistentAndDisappears() throws {
        DemoDaten.insert(into: context)
        let demo = try positionen()
        XCTAssertEqual(demo.count, 5)
        XCTAssertTrue(demo.allSatisfy(\.beispiel))
        let daten = try buchungen().map(\.daten)
        for p in demo {
            let r = try XCTUnwrap(Rechner.position(aus: daten, isin: p.isin, name: p.name, art: p.art))
            XCTAssertEqual(r.stueck, p.stueck, accuracy: 0.0001, p.name)
            XCTAssertEqual(r.einstand, p.einstand, accuracy: 0.05, p.name)
        }
        buche(.kauf, tag(1, 5), 10, 100)
        XCTAssertEqual(try positionen().count, 1)
        XCTAssertEqual(try buchungen().count, 1)
        XCTAssertEqual(try positionen().first?.stueck, 10)
    }

    // P8: Die Sperre liegt in einem eigenen Fenster über der App.
    func testLockCoversEverythingInBackground() {
        let s = SperrStand()
        s.wechsel(.background, aktiv: false)
        XCTAssertFalse(s.gesperrt)
        s.wechsel(.background, aktiv: true)
        XCTAssertTrue(s.gesperrt)
        XCTAssertTrue(s.istAbgedeckt)
        s.wechsel(.active, aktiv: false)
        XCTAssertFalse(s.istAbgedeckt)
    }

    // D1/D3
    func testBandAndColumnsAreTrueToScale() {
        let b = DepotBand.breiten([40, 40, 20], gesamt: 304)
        XCTAssertEqual(b.reduce(0, +) + 4, 304, accuracy: 0.01)
        XCTAssertEqual(b[0] / b[2], 2, accuracy: 0.001)
        XCTAssertEqual(JahresSaeulen.hoehe(50, groesster: 100), 48)
        XCTAssertEqual(JahresSaeulen.hoehe(0, groesster: 100), 2)
    }
}
