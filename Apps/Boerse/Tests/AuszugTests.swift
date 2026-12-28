import XCTest
import SwiftData
import PhotoCore
@testable import Boerse

/// Depotauszug als Bestand übernehmen und Vorschläge zu Land, Branche, Anbieter (28.12.2026).
@MainActor
final class AuszugTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    private func positionen() throws -> [Position] { try context.fetch(FetchDescriptor<Position>()) }
    private func buchungen() throws -> [Buchung] { try context.fetch(FetchDescriptor<Buchung>()) }
    private func daten() throws -> [BuchungsDaten] { try buchungen().map(\.daten) }

    private func buche(_ art: BuchungsArt, _ datum: Date, _ stueck: Double, _ kurs: Double) {
        XCTAssertTrue(Verbuchung.speichere(BuchungsDaten(datum: datum, art: art, isin: isin, stueck: stueck, kurs: kurs, betrag: stueck * kurs),
                                           name: "Vanguard FTSE All-World UCITS ETF", papierArt: .etf, quelle: .dokument, darfNeuePosition: true, in: context))
    }

    private func auszug(_ text: String) throws -> Depotauszug {
        try XCTUnwrap(DokumentLeser.auszug(text, heim: "EUR", heute: tag(12, 31)))
    }

    // MARK: Lesen

    /// Fünf Titel auf dem Auszug, fünf vollständige Zeilen: Ein Tipp übernimmt sie, keine ist ein Kauf, nirgends steht ein Gewinn.
    func testStatementBecomesFivePositionsWithoutProfit() throws {
        let a = try auszug(DemoDaten.auszugText)
        XCTAssertEqual(a.tag, tag(11, 30))
        XCTAssertEqual(a.zeilen.map(\.isin), ["IE00BK5BQT80", "IE00B4L5Y983", "DE0008404005", "DE0007236101", "DE0008430026"])
        XCTAssertEqual(a.zeilen.map(\.stueck), [85, 60, 15, 10, 4])
        XCTAssertEqual(a.zeilen.map(\.kurs), [110.2, 98.5, 268.4, 184.6, 492])
        XCTAssertEqual(a.zeilen.map(\.name), ["Vanguard FTSE All-World UCITS ETF", "iShares Core MSCI World UCITS ETF", "Allianz SE", "Siemens AG", "Münchener Rück AG"])

        let eintraege = a.zeilen.map { AuszugBlatt.Eintrag($0) }
        XCTAssertTrue(eintraege.allSatisfy { $0.dabei(.neu) }, "alles schon ausgewählt")
        let posten = eintraege.compactMap(\.posten)
        XCTAssertEqual(posten.map(\.art), [.etf, .etf, .aktie, .aktie, .aktie])
        Verbuchung.uebernimm(posten, tag: try XCTUnwrap(a.tag), in: context)

        let p = try positionen()
        XCTAssertEqual(p.count, 5)
        XCTAssertTrue(p.allSatisfy { $0.einstandUnbekannt && $0.einstand == 0 })
        XCTAssertTrue(try buchungen().allSatisfy { $0.art == .bestand && $0.betrag == 0 && $0.quelle == .dokument })
        XCTAssertEqual(Rechner.depotwert(p.map(\.daten)), 23_117, accuracy: 0.001)
        XCTAssertEqual(Rechner.gewinn(p.map(\.daten)), 0)
        XCTAssertNil(Rechner.gewinnProzent(p.map(\.daten)))
        XCTAssertNil(Depotblatt.unterschiedZumKaufpreis(positionen: p, buchungen: try buchungen()))
        // Ein Auszug ist ein Beleg, nicht fünf.
        XCTAssertEqual(DepotView.quellen(positionen: p, buchungen: try buchungen()).belege, 1)
        XCTAssertFalse(DepotView.quellen(positionen: p, buchungen: try buchungen()).eigene)
    }

    /// Alles in einer Zeile, Bankkürzel, Bruchstücke, ein einzelnes Stück; ein Kurs in Dollar bleibt offen.
    func testStatementWithOneLinePerSecurity() throws {
        let a = try auszug("""
        Depotauszug zum 31.12.2026
        Stück Bezeichnung ISIN Kurs Wert
        85,000 VANGUARD FTSE ALL-WORLD IE00BK5BQT80 110,20 EUR 9.367,00 EUR
        12,5873 ISHSIII-CORE MSCI WLD DLA IE00B4L5Y983 98,50 EUR 1.239,85 EUR
        1 Siemens AG DE0007236101 184,60 EUR 184,60 EUR
        10 Apple Inc. US0378331005 200,00 USD 2.000,00 USD
        """)
        XCTAssertEqual(a.zeilen.map(\.stueck), [85, 12.5873, 1, 10])
        XCTAssertEqual(a.zeilen.map(\.kurs), [110.2, 98.5, 184.6, nil])
        XCTAssertEqual(a.zeilen.map(\.name), ["VANGUARD FTSE ALL-WORLD", "ISHSIII-CORE MSCI WLD DLA", "Siemens AG", "Apple Inc."])
        XCTAssertNil(AuszugBlatt.Eintrag(a.zeilen[3]).posten, "ohne Kurs in Euro wird nichts übernommen")
        XCTAssertEqual(AuszugBlatt.Eintrag(a.zeilen[1]).art, .etf)
    }

    /// Steht auch ein Einstandskurs da, ist nicht bewiesen, welcher der Kurs ist: Das Feld bleibt leer.
    func testTwoPossiblePricesStayOpen() throws {
        let a = try auszug("""
        Depotübersicht Stand 30.11.2026
        Vanguard FTSE All-World
        ISIN IE00BK5BQT80
        Stück 85
        Einstandskurs 108,00 EUR
        Kurs je Stück 110,20 EUR
        Einstandswert 9.180,00 EUR
        Kurswert 9.367,00 EUR
        Allianz SE
        ISIN DE0008404005
        Stück 15
        Kurs je Stück 268,40 EUR
        Kurswert 4.026,00 EUR
        """)
        XCTAssertEqual(a.zeilen.map(\.stueck), [85, 15])
        XCTAssertEqual(a.zeilen.map(\.kurs), [nil, 268.4])
    }

    /// Ohne beweisbare Zeile oder ohne Titel eines Auszugs wird nichts vorgeschlagen; eine Steuerbescheinigung nennt keinen Bestand.
    func testNothingIsGuessed() {
        for text in ["Depotauszug zum 30.11.2026\nIE00BK5BQT80 Stück 85\nIE00B4L5Y983 Stück 60\nDE0008404005 Stück 15",
                     DemoDaten.auszugText.replacingOccurrences(of: "Depotauszug", with: "Erträge").replacingOccurrences(of: "Depotwert", with: "Summe"),
                     "Jahressteuerbescheinigung\n" + DemoDaten.auszugText] {
            XCTAssertNil(DokumentLeser.auszug(text, heim: "EUR", heute: tag(12, 31)))
        }
        // Zwei Tage im Titel: Den richtigen wählt der Nutzer.
        let zwei = DemoDaten.auszugText.replacingOccurrences(of: "per 30.11.2026", with: "vom 01.11.2026 bis 30.11.2026")
        XCTAssertNotNil(DokumentLeser.auszug(zwei, heim: "EUR", heute: tag(12, 31)))
        XCTAssertNil(DokumentLeser.auszug(zwei, heim: "EUR", heute: tag(12, 31))?.tag)
    }

    // MARK: Rechnen ohne Kaufpreis

    /// Verkauf aus einem Bestand ohne Kaufpreis: kein Ergebnis, nichts im Freibetrag, dafür der Hinweis auf den fehlenden Kauf.
    func testUnknownCostNeverReachesProfitOrTax() throws {
        buche(.bestand, tag(3, 1), 85, 100)
        buche(.verkauf, tag(5, 1), 10, 120)
        buche(.kauf, tag(6, 1), 5, 130)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(p.stueck, 80, accuracy: 0.0001)
        XCTAssertTrue(p.einstandUnbekannt, "ein späterer Kauf macht den Rest nicht bekannt")
        XCTAssertEqual(p.einstand, 0)
        XCTAssertTrue(Rechner.verkaeufe(try daten()).isEmpty)
        XCTAssertEqual(Rechner.realisierteGewinne(try daten(), jahr: 2026), 0)
        XCTAssertEqual(Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: try daten(), jahr: 2026).verbraucht, 0)
        XCTAssertEqual(Rechner.fehlendeKaeufe(try daten())[isin] ?? 0, 10, accuracy: 0.0001)
        let kennzahlen = Rechner.ausschuettungsKennzahlen([], positionen: [p.daten], stichtag: tag(12, 1))
        XCTAssertNil(kennzahlen.aufEinstand)
    }

    /// Werden alle Käufe nachgetragen, ist der Kaufpreis bekannt, egal in welcher Reihenfolge erfasst wurde.
    func testMissingPurchasesMakeTheCostKnown() throws {
        buche(.bestand, tag(11, 30), 85, 110)
        buche(.kauf, tag(2, 1), 80, 100)
        XCTAssertTrue(try XCTUnwrap(try positionen().first).einstandUnbekannt)
        XCTAssertEqual(try XCTUnwrap(try positionen().first).stueck, 85, accuracy: 0.0001)
        buche(.kauf, tag(4, 1), 5, 104)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertFalse(p.einstandUnbekannt)
        XCTAssertEqual(p.einstand, 8520, accuracy: 0.01)
        XCTAssertEqual(p.letzterKurs, 110, accuracy: 0.001, "der Kurs des Auszugs ist der jüngste")
    }

    /// Passt der Auszug zu den Belegen, ist er dabei; widerspricht er, erst mit einem Tipp; derselbe Auszug zählt nie zweimal.
    func testKnownSecuritiesAreNotOverwritten() throws {
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 85, tag: tag(11, 30), buchungen: []), .neu)
        buche(.kauf, tag(2, 1), 80, 100)
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 80, tag: tag(11, 30), buchungen: try daten()), .gleich)
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 85, tag: tag(11, 30), buchungen: try daten()), .anders(80))
        let e = AuszugBlatt.Eintrag(.init(isin: isin, name: "Vanguard", stueck: 85, kurs: 110))
        XCTAssertFalse(e.dabei(.anders(80)))
        buche(.bestand, tag(11, 30), 80, 110)
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 80, tag: tag(11, 30), buchungen: try daten()), .erfasst)
        XCTAssertFalse(e.dabei(.erfasst))
        XCTAssertEqual(try XCTUnwrap(try positionen().first).einstand, 8000, accuracy: 0.01, "der Kaufpreis bleibt")
    }

    /// Älterer Auszug zu einem Papier, das inzwischen ganz verkauft ist: Weicht er ab, warnt die Zeile und ist nicht vorausgewählt; das Ergebnis
    /// des Verkaufs bleibt.
    func testOlderStatementNeverRemovesASaleSilently() throws {
        buche(.kauf, tag(2, 1), 80, 100)
        buche(.verkauf, tag(12, 10), 80, 120)
        let gewinn = Rechner.realisierteGewinne(try daten(), jahr: 2026)
        XCTAssertGreaterThan(gewinn, 0)
        let e = AuszugBlatt.Eintrag(.init(isin: isin, name: "Vanguard", stueck: 85, kurs: 110))
        let anders = Verbuchung.lage(isin: isin, stueck: 85, tag: tag(11, 30), buchungen: try daten())
        XCTAssertEqual(anders, .anders(80))
        XCTAssertFalse(e.dabei(anders))
        // Vor dem ersten Beleg oder am Tag des Verkaufs passt der Auszug auch nicht zu den Belegen.
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 85, tag: tag(1, 15), buchungen: try daten()), .anders(0))
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 80, tag: tag(12, 10), buchungen: try daten()), .anders(0))
        // Gleiche Stückzahl: dabei, und das Ergebnis bleibt. Nach dem Verkauf wieder im Depot: neu, und auch dann bleibt es.
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 80, tag: tag(11, 30), buchungen: try daten()), .gleich)
        XCTAssertEqual(Verbuchung.lage(isin: isin, stueck: 85, tag: tag(12, 20), buchungen: try daten()), .neu)
        buche(.bestand, tag(11, 30), 80, 110)
        buche(.bestand, tag(12, 20), 85, 110)
        XCTAssertEqual(Rechner.realisierteGewinne(try daten(), jahr: 2026), gewinn, accuracy: 0.001)
    }

    func testStatementEntryKeepsItsKindWhenCorrected() throws {
        buche(.bestand, tag(11, 30), 85, 110)
        let b = try XCTUnwrap(try buchungen().first)
        let e = Entwurf(buchung: b, papierArt: .etf)
        XCTAssertEqual(e.buchung.art, .bestand)
        XCTAssertEqual(e.buchung.betrag, 0, "nie ein Betrag, der wie ein Kaufpreis aussieht")
        XCTAssertTrue(e.fehlend.isEmpty)
        XCTAssertFalse(BuchungsArt.waehlbar.contains(.bestand))
    }

    // MARK: Vorschläge

    /// Bekannte Fonds bekommen Anbieter, Welt und Branche als Vorschlag; Geändertes gilt als eigene Angabe und bleibt.
    func testKnownFundIsSuggestedAndChangeable() throws {
        buche(.kauf, tag(2, 1), 80, 100)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual([p.anbieter, p.land, p.branche], ["Vanguard", LandName.welt, Branche.breit.rawValue])
        XCTAssertTrue(Rechner.Merkmal.allCases.allSatisfy { p.istVorschlag($0) })
        p.anbieter = "Eigener"
        p.bestaetige(.anbieter)
        XCTAssertFalse(p.istVorschlag(.anbieter))
        XCTAssertTrue(p.istVorschlag(.land))
        buche(.kauf, tag(3, 1), 5, 100)
        XCTAssertEqual(try positionen().first?.anbieter, "Eigener")
    }

    func testOnlyProvableRules() {
        // Aktie: Sitz laut ISIN, keine geratene Branche.
        XCTAssertEqual(Vorschlag.angaben(isin: "DE0008404005", name: "Allianz SE", art: .aktie), .init(land: "DE"))
        // Fonds: Die Kennung sagt nur, wo der Fonds sitzt. Unbekanntes bleibt offen.
        XCTAssertEqual(Vorschlag.angaben(isin: "DE0008474008", name: "Muster Wachstumsfonds", art: .fonds), .init())
        XCTAssertNil(Vorschlag.land(isin: "IE00BK5BQT80", art: .aktie))
        XCTAssertEqual(Vorschlag.index("Xtrackers MSCI World Information Technology UCITS ETF").branche, Branche.technik.rawValue)
        XCTAssertNil(Vorschlag.index("MSCI World ex USA").land)
        XCTAssertNil(Vorschlag.index("MSCI World Utilities").branche)
        XCTAssertEqual(Vorschlag.index("iShares Core S&P 500 UCITS ETF").land, "US")
        XCTAssertNil(Vorschlag.index("Global Dividend Fund").land)
        XCTAssertEqual(Vorschlag.index("MSCI Emerging Markets IMI").branche, Branche.breit.rawValue)
        XCTAssertTrue(Vorschlag.fonds.keys.allSatisfy(DokumentLeser.istGueltigeISIN))
    }
}
