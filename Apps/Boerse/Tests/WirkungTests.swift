import XCTest
import SwiftUI
import SwiftData
import PhotoCore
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

    // N1: Geteilte Belege bleiben nie liegen.
    private func eingang() throws -> Eingang {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let e = Eingang(ordner: basis.appendingPathComponent("Inbox", isDirectory: true), export: basis.appendingPathComponent("Belego.csv"))
        try FileManager.default.createDirectory(at: e.ordner, withIntermediateDirectories: true)
        return e
    }

    private func dateien(_ e: Eingang) -> Int { (try? FileManager.default.contentsOfDirectory(atPath: e.ordner.path).count) ?? 0 }

    func testSharedFileIsDeletedAsSoonAsItArrives() async throws {
        let e = try eingang()
        let pdf = e.ordner.appendingPathComponent("Abrechnung.pdf")
        let papier = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 400, height: 400)).pdfData { kontext in
            kontext.beginPage()
            ("Wertpapierabrechnung Kauf\nISIN IE00BK5BQT80\nStück 10" as NSString).draw(at: CGPoint(x: 20, y: 20))
        }
        try papier.write(to: pdf)
        XCTAssertEqual(dateien(e), 1)
        let geteilt = try XCTUnwrap(e.hole(pdf))
        XCTAssertEqual(dateien(e), 0, "Kopie muss schon vor dem Lesen weg sein (auch bei Abbruch oder ohne freien Zugang)")
        XCTAssertTrue(geteilt.istPDF)
        let gelesen = await geteilt.lies()
        XCTAssertTrue(gelesen.text.contains("IE00BK5BQT80"), gelesen.text)
        // Eine Datei des Nutzers außerhalb des Eingangsordners bleibt unberührt.
        let fremd = e.ordner.deletingLastPathComponent().appendingPathComponent("meins.pdf")
        try papier.write(to: fremd)
        XCTAssertNotNil(e.hole(fremd))
        XCTAssertTrue(FileManager.default.fileExists(atPath: fremd.path))
    }

    func testDeleteAllEmptiesInboxAndExport() throws {
        let e = try eingang()
        try Data("x".utf8).write(to: e.ordner.appendingPathComponent("a.jpg"))
        try Data("x".utf8).write(to: e.export)
        e.leere()
        XCTAssertEqual(dateien(e), 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: e.export.path))
    }

    // N2: Belege nennen nur den Tag. Kauf von Hand um 18 Uhr, Verkauf per Beleg (12 Uhr) am selben Tag.
    func testSameDayPurchaseCountsBeforeSale() throws {
        let start = Calendar.current.startOfDay(for: tag(5, 4))
        let kauf = BuchungsDaten(datum: start.addingTimeInterval(18 * 3600), art: .kauf, isin: isin, stueck: 10, kurs: 100, betrag: 1000)
        let verkauf = BuchungsDaten(datum: start.addingTimeInterval(12 * 3600), art: .verkauf, isin: isin, stueck: 10, kurs: 110, betrag: 1100)
        for liste in [[kauf, verkauf], [verkauf, kauf]] {
            XCTAssertNil(Rechner.position(aus: liste, isin: isin, name: "", art: .etf))
            XCTAssertEqual(Rechner.verkaeufe(liste).first?.ergebnis ?? 0, 100, accuracy: 0.001)
            XCTAssertTrue(Rechner.fehlendeKaeufe(liste).isEmpty)
        }
        // Nur ausdrücklich gesetzte Uhrzeiten zählen.
        var frueh = verkauf, spaet = kauf
        frueh.mitUhrzeit = true
        spaet.mitUhrzeit = true
        XCTAssertEqual(Rechner.position(aus: [frueh, spaet], isin: isin, name: "", art: .etf)?.stueck, 10)
        XCTAssertEqual(Rechner.fehlendeKaeufe([frueh, spaet])[isin] ?? 0, 10, accuracy: 0.0001)
    }

    /// M1: morgens 10 für 1.100 € verkauft, nachmittags 10 für 1.200 € gekauft, Bestand vorher 10 zu 1.000 € → 100 € Gewinn,
    /// auch wenn am selben Tag eine Ausschüttung eines anderen Papiers ohne Uhrzeit gebucht ist.
    func testSaleAndRepurchaseOnOneDay() throws {
        let alt = BuchungsDaten(datum: tag(3, 2), art: .kauf, isin: isin, stueck: 10, kurs: 100, betrag: 1000)
        let start = Calendar.current.startOfDay(for: tag(5, 4))
        var verkauf = BuchungsDaten(datum: start.addingTimeInterval(9 * 3600), art: .verkauf, isin: isin, stueck: 10, kurs: 110, betrag: 1100)
        var kauf = BuchungsDaten(datum: start.addingTimeInterval(15 * 3600), art: .kauf, isin: isin, stueck: 10, kurs: 120, betrag: 1200)
        let fremd = BuchungsDaten(datum: start.addingTimeInterval(12 * 3600), art: .ausschuettung, isin: "DE0008404005", stueck: 15, kurs: 1, betrag: 15)
        var eigene = fremd
        eigene.isin = isin
        // Ohne Uhrzeiten ist die Reihenfolge offen: fragen.
        XCTAssertEqual(Rechner.offeneReihenfolgen([alt, kauf, verkauf, fremd]).map(\.isin), [isin])
        verkauf.mitUhrzeit = true
        XCTAssertEqual(Rechner.offeneReihenfolgen([alt, kauf, verkauf, fremd]).count, 1, "eine Uhrzeit allein reicht nicht")
        kauf.mitUhrzeit = true
        for liste in [[alt, verkauf, kauf, fremd, eigene], [fremd, eigene, kauf, verkauf, alt]] {
            XCTAssertTrue(Rechner.offeneReihenfolgen(liste).isEmpty)
            XCTAssertEqual(Rechner.verkaeufe(liste).map(\.ergebnis), [100])
            let p = try XCTUnwrap(Rechner.position(aus: liste, isin: isin, name: "", art: .etf))
            XCTAssertEqual(p.stueck, 10, accuracy: 0.0001)
            XCTAssertEqual(p.einstand, 1200, accuracy: 0.001)
        }
        // Ohne früheren Bestand kann nur der Kauf zuerst gewesen sein: keine Frage.
        kauf.mitUhrzeit = false
        XCTAssertTrue(Rechner.offeneReihenfolgen([kauf, verkauf]).isEmpty)
    }

    /// M1: Die Antwort auf die Frage ändert Ergebnis und Bestand wirklich.
    func testAnswerToOrderQuestionCounts() throws {
        buche(.kauf, tag(3, 2), 10, 100)
        buche(.kauf, tag(5, 4), 10, 120)
        buche(.verkauf, tag(5, 4), 10, 110)
        let offen = try XCTUnwrap(Rechner.offeneReihenfolgen(try buchungen().map(\.daten)).first)
        Verbuchung.ordne(offen, verkaufZuerst: true, in: context)
        XCTAssertTrue(Rechner.offeneReihenfolgen(try buchungen().map(\.daten)).isEmpty)
        XCTAssertEqual(Rechner.verkaeufe(try buchungen().map(\.daten)).map(\.ergebnis), [100])
        XCTAssertEqual(try positionen().first?.einstand ?? 0, 1200, accuracy: 0.001)
        Verbuchung.ordne(offen, verkaufZuerst: false, in: context)
        XCTAssertEqual(Rechner.verkaeufe(try buchungen().map(\.daten)).map(\.ergebnis), [0])
        XCTAssertEqual(try positionen().first?.einstand ?? 0, 1100, accuracy: 0.001)
    }

    /// D1: Der Stand steht einmal oben und nur bei Abweichung noch einmal in der Zeile; die Zeilen ergeben die Summe.
    func testCalculationSheetNamesTheDateOnce() {
        func p(_ name: String, _ stueck: Double, _ kurs: Double, _ stand: Date) -> Position {
            Position(isin: name, name: name, art: .aktie, stueck: stueck, einstand: 1, letzterKurs: kurs, kursStand: stand)
        }
        let h = Herkunft.summe([p("A", 10, 20, tag(5, 4)), p("B", 5, 10, tag(5, 4)), p("C", 1, 5, tag(3, 2))])
        XCTAssertEqual(h.kopf, T("source.asof", tag(5, 4).local(date: .numeric, time: .omitted)))
        XCTAssertEqual(h.zeilen.count, 4)
        XCTAssertEqual(h.markiert, 3)
        XCTAssertEqual(h.zeilen[3].rechts, 255.0.geld)
        XCTAssertFalse(h.zeilen[0].klein?.contains("·") ?? true)
        XCTAssertTrue(h.zeilen[2].klein?.contains(tag(3, 2).local(date: .numeric, time: .omitted)) ?? false)
        XCTAssertTrue(h.fuss.isEmpty)
    }

    func testSellingMoreThanHeldIsReported() {
        let kauf = BuchungsDaten(datum: tag(1, 5), art: .kauf, isin: isin, stueck: 4, kurs: 100, betrag: 400)
        let verkauf = BuchungsDaten(datum: tag(2, 5), art: .verkauf, isin: isin, stueck: 10, kurs: 110, betrag: 1100)
        XCTAssertEqual(Rechner.fehlendeKaeufe([kauf, verkauf])[isin] ?? 0, 6, accuracy: 0.0001)
        // Ergebnis nur für die 4 Stück mit bekanntem Kauf: 440 − 400.
        XCTAssertEqual(Rechner.verkaeufe([kauf, verkauf]).first?.ergebnis ?? 0, 40, accuracy: 0.001)
    }

    // N3
    private func kaufUSD(_ zusatz: String) -> String {
        "Wertpapierabrechnung Kauf\nISIN US0378331005\nStück 10\nKurs USD 100,00\nKurswert USD 1.000,00\nProvision USD 10,00\nSchlusstag 14.05.2026" + zusatz
    }

    func testForeignFeeIsConverted() {
        let r = DokumentLeser.parse(text: kaufUSD("\nDevisenkurs EUR/USD 1,2500\nAusmachender Betrag EUR 808,00"), heim: "EUR")
        XCTAssertEqual(r.gebuehren ?? 0, 8, accuracy: 0.001)
        XCTAssertEqual(r.kurswert ?? 0, 800, accuracy: 0.001)
        XCTAssertFalse(r.umrechnungUnsicher)
        XCTAssertFalse(Entwurf(erkannt: r).offenePruefung.contains(.gebuehren))
    }

    func testForeignFeeWithoutRateBlocksSaving() {
        let r = DokumentLeser.parse(text: kaufUSD(""), heim: "EUR")
        XCTAssertNil(r.gebuehren)
        var e = Entwurf(erkannt: r)
        XCTAssertEqual(e.gebuehren, "")
        XCTAssertTrue(e.offenePruefung.contains(.gebuehren))
        e.betrag = "800"
        e.bestaetigt = [.betrag, .kurs, .stueck]
        XCTAssertEqual(e.offenePruefung, [.gebuehren])
    }

    func testForeignTaxWithoutRateStaysEmpty() {
        let r = DokumentLeser.parse(text: "Dividendengutschrift\nISIN US0378331005\nZahltag 14.05.2026\nBruttobetrag USD 25,00\nKapitalertragsteuer USD 5,00", heim: "EUR")
        XCTAssertEqual(r.steuern, 0)
        XCTAssertTrue(Entwurf(erkannt: r).offenePruefung.contains(.steuern))
    }

    func testSwappedCurrencyPairAsksBack() {
        let beleg = "Dividendengutschrift\nISIN US0378331005\nStück 100\nZahltag 14.05.2026\nBruttobetrag USD 25,00\n"
            + "Umrechnungskurs USD/EUR 1,0850\nQuellensteuer 15,00 % USD 3,75\nAusmachender Betrag EUR 19,58"
        let r = DokumentLeser.parse(text: beleg, heim: "EUR")
        XCTAssertEqual(r.bruttobetrag ?? 0, 23.04, accuracy: 0.01)
        XCTAssertTrue(r.umrechnungUnsicher)
        XCTAssertTrue(Set(Entwurf(erkannt: r).offenePruefung).isSuperset(of: [.betrag, .quellensteuer]))
    }

    // N4
    func testCorrectingNameAndTypeReachesThePosition() throws {
        buche(.kauf, tag(1, 5), 10, 100, papier: .aktie)
        buche(.kauf, tag(2, 5), 1, 100, papier: .aktie)
        let b = try XCTUnwrap(try buchungen().first)
        Verbuchung.aendere(b, auf: b.daten, name: "Richtiger Name", papierArt: .etf, in: context)
        XCTAssertEqual(try positionen().first?.name, "Richtiger Name")
        XCTAssertEqual(try positionen().first?.art, .etf)
        XCTAssertTrue(try buchungen().allSatisfy { $0.name == "Richtiger Name" })
        Verbuchung.benenne(try XCTUnwrap(try positionen().first), "Noch besser", in: context)
        XCTAssertEqual(try positionen().first?.name, "Noch besser")
    }

    // N6: Dieselbe Gutschrift ist in beiden Jahren gleich hoch.
    func testExpectedPayoutIsNetLikeReceivedOnes() {
        let alt = BuchungsDaten(datum: DokumentLeser.kalender.date(from: DateComponents(year: 2025, month: 9, day: 20, hour: 12))!, art: .ausschuettung,
                                isin: isin, betrag: 100, steuern: 26)
        var neu = alt
        neu.datum = tag(9, 20)
        let k = DokumentLeser.kalender
        let erwartet = Rechner.erwartetProMonat([alt], jahr: 2026, stichtag: tag(6, 30), calendar: k)[8]
        let erhalten = Rechner.ausschuettungsJahr([neu], jahr: 2026, calendar: k).monate[8].reduce(0) { $0 + Rechner.netto($1) }
        XCTAssertEqual(erwartet, 74, accuracy: 0.001)
        XCTAssertEqual(JahresSaeulen.hoehe(erwartet, groesster: 74), JahresSaeulen.hoehe(erhalten, groesster: 74))
    }

    // D1: Belegzeile
    func testOnlyFigureLinesAreKept() {
        let beleg = "Max Mustermann\nMusterstraße 1\nIBAN DE02120300000000202051\nDepotnummer 123456\nWertpapierabrechnung Kauf\nISIN IE00BK5BQT80\n"
            + "Stück 5\nKurs EUR 126,10\nKurswert EUR 630,50\nOrdergebühr EUR 1,50\nGutschrift auf Konto 4711\nAusmachender Betrag EUR 632,00"
        let zeilen = DokumentLeser.belegZeilen(beleg, isin: "IE00BK5BQT80")
        XCTAssertEqual(zeilen, ["ISIN IE00BK5BQT80", "Stück 5", "Kurs EUR 126,10", "Kurswert EUR 630,50", "Ordergebühr EUR 1,50", "Ausmachender Betrag EUR 632,00"])
        XCTAssertEqual(Herkunft.index(von: 630.5, in: zeilen), 3)
        XCTAssertEqual(Herkunft.index(von: 632, in: zeilen), 5)
        XCTAssertEqual(Herkunft.teile("Kurswert EUR 630,50"), Herkunft.Zeile(links: "Kurswert", rechts: "EUR 630,50"))
    }

    func testHandEntryNeverShowsPaper() {
        let hand = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 1, kurs: 100, betrag: 100, quelle: .hand)
        XCTAssertTrue(Herkunft.von(hand, wert: 100).zeilen.isEmpty)
        let beleg = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 1, kurs: 100, betrag: 100, quelle: .dokument)
        beleg.belegZeilen = "Stück 1\nKurswert EUR 100,00"
        XCTAssertEqual(Herkunft.von(beleg, wert: 100).markiert, 1)
    }

    // D1: Titel oben, Rechnung nur, wenn sie wirklich aufgeht.
    func testSheetNamesSlipAndShowsOnlyTrueSums() {
        let kauf = Buchung(datum: tag(11, 18), art: .kauf, isin: isin, name: "FTSE All-World", stueck: 5, kurs: 126.10, betrag: 630.50, quelle: .dokument)
        kauf.belegZeilen = "Stück 5\nKurs EUR 126,10\nKurswert EUR 630,50\nAusmachender Betrag EUR 632,00"
        let h = Herkunft.von(kauf, wert: 630.50)
        XCTAssertEqual(h.titel, T("source.from", T("booking.buy"), tag(11, 18).local(date: .numeric, time: .omitted)))
        XCTAssertEqual(h.kopf, "FTSE All-World")
        XCTAssertTrue(h.fuss.isEmpty, "Datum steht nur im Titel")
        XCTAssertEqual(h.rechnung, 5.0.eingabe + " × " + 126.10.geld + " = " + 630.50.geld)
        // Anderer Betrag desselben Belegs, krummer Kurs, gerundeter Betrag: keine Rechnung.
        XCTAssertNil(Herkunft.von(kauf, wert: 632).rechnung)
        kauf.kurs = 126.1004
        XCTAssertNil(Herkunft.von(kauf, wert: 630.50).rechnung)
        kauf.kurs = 126.10
        kauf.betrag = 630.51
        XCTAssertNil(Herkunft.von(kauf, wert: 630.51).rechnung)
    }

    // D2, D6: Einzahl, Mehrzahl und die polnische Form für 2 bis 4.
    func testCountsUseTheRightWord() {
        XCTAssertEqual(Anzahl.form(1, sprache: "de"), "one")
        XCTAssertEqual(Anzahl.form(0, sprache: "de"), "many")
        XCTAssertEqual(Anzahl.form(0, sprache: "fr"), "one")
        XCTAssertEqual([1, 2, 4, 5, 12, 14, 22, 25, 112].map { Anzahl.form($0, sprache: "pl") },
                       ["one", "few", "few", "many", "many", "many", "few", "many", "many"])
        XCTAssertEqual(Anzahl.form(3, sprache: "en"), "many")
        for key in ["depot.from", "depot.from.mixed", "count.positions", "count.slips"] {
            for form in ["one", "few", "many"] { XCTAssertNotEqual(T(key + "." + form, "3"), key + "." + form) }
        }
    }

    func testDepotSourceSaysWhereTheValueComesFrom() throws {
        func quelle(_ n: Int, _ eigene: Bool) -> String { DepotView.quelle(belege: n, eigene: eigene) }
        XCTAssertEqual(quelle(16, false), Anzahl.text(16, "depot.from"))
        XCTAssertEqual(quelle(1, true), Anzahl.text(1, "depot.from.mixed"))
        XCTAssertEqual(quelle(0, true), T("depot.from.hand"))
        // Das Beispieldepot zählt wie ein echtes: neun Belege, Kurse von Hand.
        DemoDaten.insert(into: context)
        let q = DepotView.quellen(positionen: try positionen(), buchungen: try buchungen())
        XCTAssertEqual(q.belege, 9)
        XCTAssertTrue(q.eigene)
    }

    // Beispieldaten: Jede Ausschüttung passt zur Stückzahl an ihrem Tag, Betrag = Stück × Betrag je Stück, kein Wochenende.
    func testDemoPayoutsMatchHoldings() throws {
        DemoDaten.insert(into: context)
        let alle = try buchungen()
        for b in alle {
            XCTAssertFalse(Calendar.current.isDateInWeekend(b.datum))
            XCTAssertEqual(b.betrag, b.stueck * b.kurs, accuracy: 0.011, b.name)
            guard b.art == .ausschuettung else { continue }
            let bestand = alle.filter { $0.isin == b.isin && $0.art == .kauf && $0.datum < b.datum }.reduce(0) { $0 + $1.stueck }
            XCTAssertEqual(b.stueck, bestand, b.name)
            XCTAssertNotNil(Herkunft.index(von: Rechner.netto(b.daten), in: b.belegZeilen.components(separatedBy: "\n")))
        }
    }

    // Einstieg und Bezahlseite
    func testSamplePlansAreConsistent() {
        let tarife = Tarif.muster(AppRecipe.config.subscriptions)
        XCTAssertEqual(tarife.count, 2)
        XCTAssertTrue(tarife[0].guenstiger)
        XCTAssertEqual(tarife[0].testTage, 7)
        XCTAssertEqual(AppRecipe.fragen.map(\.id), ["land"])
    }

    // D1/D3
    func testBandAndColumnsAreTrueToScale() {
        let b = DepotBand.breiten([40, 40, 20], gesamt: 304)
        XCTAssertEqual(b.reduce(0, +) + 4, 304, accuracy: 0.01)
        XCTAssertEqual(b[0] / b[2], 2, accuracy: 0.001)
        XCTAssertEqual(JahresSaeulen.hoehe(50, groesster: 100), JahresSaeulen.voll / 2)
        XCTAssertEqual(JahresSaeulen.hoehe(0, groesster: 100), 2)
    }

    // O1: Gemischtes Depot: Nur Belege zählen, aus denen der heutige Bestand entstand; Eingaben von Hand werden genannt.
    func testDepotSourceCountsOnlySlipsBehindTheHoldings() {
        func position(_ isin: String, vonHand: Bool = false) -> Position {
            let p = Position(isin: isin, name: isin, art: .aktie, stueck: 1, einstand: 100, letzterKurs: 100, kursStand: tag(1, 5))
            p.kursVonHand = vonHand
            return p
        }
        func buchung(_ isin: String, _ art: BuchungsArt, _ quelle: Erfassung) -> Buchung {
            Buchung(datum: tag(1, 5), art: art, isin: isin, name: isin, stueck: 1, kurs: 100, betrag: 100, quelle: quelle)
        }
        let a = "DE0008404005", b = "DE0007236101", weg = "DE0008430026"
        // Ein Beleg für A; dazu eine Ausschüttung und ein ganz verkauftes Papier, beides aus Belegen.
        let belege = [buchung(a, .kauf, .dokument), buchung(a, .ausschuettung, .dokument), buchung(weg, .kauf, .dokument), buchung(weg, .verkauf, .dokument)]
        var q = DepotView.quellen(positionen: [position(a)], buchungen: belege)
        XCTAssertEqual(q.belege, 1)
        XCTAssertFalse(q.eigene)
        // B kommt von Hand dazu.
        q = DepotView.quellen(positionen: [position(a), position(b)], buchungen: belege + [buchung(b, .kauf, .hand)])
        XCTAssertEqual(q.belege, 1)
        XCTAssertTrue(q.eigene)
        // Auch ein selbst eingetragener Kurs ist eine eigene Eingabe.
        XCTAssertTrue(DepotView.quellen(positionen: [position(a, vonHand: true)], buchungen: belege).eigene)
        // Alles von Hand: kein Beleg.
        XCTAssertEqual(DepotView.quellen(positionen: [position(b)], buchungen: [buchung(b, .kauf, .hand)]).belege, 0)
    }

    // Kurze Fondsnamen verlieren keine Unterscheidung.
    func testShortNamesKeepTheShareClass() {
        var k = Kurzname.teile("Vanguard FTSE All-World UCITS ETF (Dist)")
        XCTAssertEqual(k.name, "Vanguard FTSE All-World")
        XCTAssertEqual(k.klasse, "Dist")
        k = Kurzname.teile("iShares Core MSCI World UCITS ETF USD Hedged (Acc)")
        XCTAssertEqual(k.name, "iShares Core MSCI World USD Hedged")
        XCTAssertEqual(k.klasse, "Acc")
        k = Kurzname.teile("Alphabet Inc. (Class A)")
        XCTAssertEqual(k.name, "Alphabet Inc. (Class A)")
        XCTAssertNil(k.klasse)
        XCTAssertEqual(Kurzname.teile("Allianz SE").name, "Allianz SE")
        XCTAssertEqual(Kurzname.teile("").name, "")
    }

    // Der Marker bleibt ohne Rand im Feld, beide Kanten schräg.
    func testMarkerIsASlantedStroke() {
        let feld = CGRect(x: 0, y: 0, width: 120, height: 12), strich = Markerstrich().path(in: feld)
        XCTAssertEqual(strich.boundingRect, feld)
        XCTAssertTrue(strich.contains(CGPoint(x: 60, y: 6)))
        XCTAssertFalse(strich.contains(CGPoint(x: 0.5, y: 0.5)), "links oben schräg")
        XCTAssertFalse(strich.contains(CGPoint(x: 119.5, y: 11.5)), "rechts unten schräg")
    }

    // Lange Wörter trennen an der richtigen Stelle, mit Bindestrich.
    func testExemptionBreaksAtTheSyllable() {
        guard AppSprache.code == "de" else { return }
        XCTAssertEqual(T("profile.exemption").components(separatedBy: "\u{00AD}"), ["Freistellungs", "auftrag"])
    }

    // MARK: Runde 6

    private func beispieldepot() throws -> (positionen: [Position], buchungen: [Buchung]) {
        DemoDaten.insert(into: context, heute: DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12))!, alsBeispiel: false)
        return (try positionen(), try buchungen())
    }

    /// Alle Summen der Beispieldaten gehen auf: Positionen = Depotwert, Belege = Kaufpreis, Gutschriften = 479,95 €.
    func testDemoSumsAddUp() throws {
        let d = try beispieldepot()
        XCTAssertEqual(Rechner.depotwert(d.positionen.map(\.daten)), 27_380.50, accuracy: 0.001)
        let belege = Depotblatt.bewegungen(positionen: d.positionen, buchungen: d.buchungen)
        XCTAssertEqual(belege.count, 9)
        XCTAssertEqual(belege.reduce(0) { $0 + Depotblatt.ausmachend($1) }, 22_155.00, accuracy: 0.001)
        XCTAssertEqual(Depotblatt.unterschiedZumKaufpreis(positionen: d.positionen, buchungen: d.buchungen) ?? 0, 5_225.50, accuracy: 0.001)
        let gutschriften = d.buchungen.filter { $0.art == .ausschuettung }
        XCTAssertEqual(gutschriften.count, 7)
        XCTAssertEqual(gutschriften.reduce(0) { $0 + Rechner.netto($1.daten) }, 479.95, accuracy: 0.001)
        // Der neueste Kauf ist der Beispielbeleg der ganzen App.
        XCTAssertEqual(belege.first?.betrag, Beispielbeleg.kurswert)
        XCTAssertTrue(Calendar.current.isDate(belege[0].datum, inSameDayAs: Beispielbeleg.datum))
    }

    /// Der Unterschied zum Kaufpreis steht nur da, wenn jede Bedingung erfüllt ist.
    func testDifferenceNeedsCompleteSlipsAndNewerPrices() {
        func position(_ isin: String, stueck: Double = 10, einstand: Double = 1000, kurs: Double = 120, stand: Date? = nil) -> Position {
            Position(isin: isin, name: isin, art: .aktie, stueck: stueck, einstand: einstand, letzterKurs: kurs, kursStand: stand ?? tag(6, 1))
        }
        func buchung(_ isin: String, _ art: BuchungsArt, _ datum: Date, _ stueck: Double, _ quelle: Erfassung = .dokument) -> Buchung {
            Buchung(datum: datum, art: art, isin: isin, name: isin, stueck: stueck, kurs: 100, betrag: stueck * 100, quelle: quelle)
        }
        func wert(_ p: [Position], _ b: [Buchung]) -> Double? { Depotblatt.unterschiedZumKaufpreis(positionen: p, buchungen: b) }
        let a = "DE0008404005", b = "DE0007236101"
        let kaufA = buchung(a, .kauf, tag(1, 5), 10), kaufB = buchung(b, .kauf, tag(2, 5), 10)
        XCTAssertEqual(wert([position(a)], [kaufA]) ?? 0, 200, accuracy: 0.001)
        XCTAssertEqual(wert([position(a, kurs: 80)], [kaufA]) ?? 0, -200, accuracy: 0.001)
        XCTAssertNil(wert([], []), "leer")
        XCTAssertNil(wert([position(a)], []), "keine Buchung")
        XCTAssertNil(wert([position(a)], [buchung(a, .kauf, tag(1, 5), 10, .hand)]), "Kauf von Hand")
        XCTAssertNil(wert([position(a), position(b)], [kaufA, buchung(b, .kauf, tag(2, 5), 10, .hand)]), "eine von zwei von Hand")
        XCTAssertNil(wert([position(a, stueck: 12)], [kaufA]), "Belege ergeben nicht die Stückzahl")
        XCTAssertNil(wert([position(a, einstand: 0)], [kaufA]), "kein Kaufpreis")
        XCTAssertNil(wert([position(a)], [kaufA, buchung(b, .verkauf, tag(3, 1), 5)]), "fehlender Kauf")
        // Kauf und Verkauf an einem Tag, Reihenfolge offen.
        let offen = [buchung(a, .kauf, tag(1, 5), 10), buchung(a, .kauf, tag(3, 5), 5), buchung(a, .verkauf, tag(3, 5), 5)]
        XCTAssertNil(wert([position(a)], offen), "offene Reihenfolge")
        // Nach dem ersten Beleg kommt der Kurs aus dem Beleg selbst.
        XCTAssertNil(wert([position(a, stand: tag(1, 5))], [kaufA]), "Kurs vom Kaufbeleg")
        // Ein einziger jüngerer Kurs genügt.
        XCTAssertNotNil(wert([position(a), position(b, stand: tag(2, 5))], [kaufA, kaufB]))
        XCTAssertNil(wert([position(a, stand: tag(1, 5)), position(b, stand: tag(2, 5))], [kaufA, kaufB]))
        // Nach einem Verkauf zählt der Kaufpreis nur noch anteilig.
        XCTAssertEqual(wert([position(a, stueck: 5, einstand: 500)], [kaufA, buchung(a, .verkauf, tag(3, 1), 5)]) ?? 0, 100, accuracy: 0.001)
    }

    func testFirstSlipShowsNoDifference() throws {
        DemoDaten.ersterBeleg(in: context)
        let p = try positionen(), b = try buchungen()
        XCTAssertEqual(p.count, 1)
        XCTAssertEqual(Rechner.depotwert(p.map(\.daten)), 630.50, accuracy: 0.001)
        XCTAssertNil(Depotblatt.unterschiedZumKaufpreis(positionen: p, buchungen: b))
        XCTAssertEqual(DepotView.quelle(belege: 1, eigene: DepotView.quellen(positionen: p, buchungen: b).eigene), Anzahl.text(1, "depot.from"))
        XCTAssertEqual(Blattkanten.blaetter(1), 0)
    }

    /// Den Freistellungsauftrag gibt es nur in Deutschland; Österreich und die Schweiz haben ihre eigene Steuer in der Auswertung.
    func testTaxLineOnlyForGermany() throws {
        XCTAssertEqual(Steuerland.allCases.filter { DepotView.zeigtSteuer($0) }, [.de])
        let d = try beispieldepot()
        func titel(_ land: Steuerland) -> String {
            SteuerErklaerung(freibetrag: Rechner.freibetrag(land: land, gemeinsam: false, buchungen: d.buchungen.map(\.daten), jahr: 2026),
                             jahr: 2026, bis: tag(12, 23), freistellung: land == .de ? 1000 : 0).titel
        }
        XCTAssertEqual(titel(.de), T("depot.exemption"))
        XCTAssertEqual(titel(.at), T("allowance.at.short"))
        XCTAssertEqual(titel(.ch), T("allowance.ch.short"))
    }

    func testBalanceBarMatchesTheRows() {
        let teile = DepotView.teile([10_914, 6_534, 5_527.5, 2_213, 2_192])
        let breiten = DepotBand.breiten(teile.map(\.wert), gesamt: 319)
        for (ist, soll) in zip(breiten, [124.1, 74.3, 62.8, 25.2, 24.9]) { XCTAssertEqual(Double(ist), soll, accuracy: 0.5) }
        // Ab der sechsten Position ein gemeinsamer Abschnitt, nichts geht verloren.
        let viele = DepotView.teile([8, 7, 6, 5, 4, 3, 2, 1])
        XCTAssertEqual(viele.count, 6)
        XCTAssertEqual(viele.last?.wert, 6)
        XCTAssertEqual(viele.reduce(0) { $0 + $1.wert }, 36)
    }

    func testStackShowsAtMostThreeSheets() {
        XCTAssertEqual([0, 1, 2, 3, 4, 9, 40].map { Blattkanten.blaetter($0) }, [0, 0, 1, 2, 3, 3, 3])
    }

    /// Land und Art zusammen: Keine Gruppe überschneidet sich, zusammen sind es alle Positionen und 100 Punkte.
    func testCountryGroupsDoNotOverlap() {
        func p(_ art: PapierArt, _ land: String?, _ wert: Double) -> PositionsDaten {
            PositionsDaten(isin: UUID().uuidString, name: "x", art: art, stueck: 1, einstand: 1, kurs: wert, kursStand: .now, land: land)
        }
        let depot = [p(.etf, LandName.welt, 40), p(.fonds, LandName.welt, 10), p(.etf, "DE", 10), p(.aktie, "DE", 20), p(.anleihe, "DE", 15), p(.etf, nil, 5)]
        let gruppen = Rechner.landgruppen(depot)
        XCTAssertEqual(gruppen.reduce(0) { $0 + $1.wert }, 100, accuracy: 0.001)
        XCTAssertEqual(Set(gruppen.map(\.name)).count, gruppen.count)
        XCTAssertEqual(gruppen.map(\.name), [T("analysis.group.world"), T("analysis.group.stocks", LandName.titel("DE")),
                                             T("analysis.group.bonds", LandName.titel("DE")), T("analysis.group.funds", LandName.titel("DE")), ""])
        XCTAssertEqual(Rechner.jeHundert(gruppen).reduce(0) { $0 + $1.euro }, 100)
    }

    /// Tausender auch bei vier Stellen, in jeder Sprache, und die Eingabe versteht sie wieder.
    func testThousandsAreAlwaysSeparated() {
        for (kennung, soll) in [("de", "1.000"), ("en", "1,000"), ("fr", "1\u{00A0}000"), ("es", "1.000"), ("it", "1.000"), ("pl", "1\u{00A0}000"), ("nl", "1.000")] {
            let ort = Locale(identifier: kennung)
            let text = Tausender.trenne(1000.0.formatted(.number.locale(ort)), locale: ort)
            XCTAssertEqual(text, soll, kennung)
            XCTAssertEqual(ProfilView.betrag(text, locale: ort), 1000, kennung)
            XCTAssertEqual(Tausender.trenne(27_380.5.formatted(.number.precision(.fractionLength(2)).locale(ort)), locale: ort).filter(\.isNumber), "2738050", kennung)
        }
        let polnisch = Tausender.trenne(1000.0.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(Locale(identifier: "pl"))), locale: Locale(identifier: "pl"))
        XCTAssertTrue(polnisch.hasPrefix("1\u{00A0}000"), polnisch)
        XCTAssertEqual(Tausender.trenne("630,50 €", locale: Locale(identifier: "pl")), "630,50 €")
        XCTAssertEqual(ProfilView.betrag("1000,50", locale: Locale(identifier: "de")), 1000.5)
        XCTAssertEqual(ProfilView.betrag("801.5", locale: Locale(identifier: "en")), 801.5)
    }

    func testMarkerStaysUnderHalfTheDigits() {
        let r = Markerlage.rahmen(zeile: 44 * 1.26, breite: 200)
        XCTAssertEqual(r.height, 14, accuracy: 0.6)
        XCTAssertLessThan(r.height, 44 * 0.73 / 2)
        XCTAssertEqual(r.maxY, 44 * 0.97 + 1, accuracy: 0.01)
        XCTAssertEqual(r.width, 210, accuracy: 0.01)
    }

    /// Das Band ist eine einzige Form: durchgehend von „Kurswert“ um die Blätter bis unter die Zahl.
    func testBandHasNoGap() {
        let band = Belegband().path(in: CGRect(x: 0, y: 0, width: 353, height: 230))
        for x in stride(from: 14.0, through: 338, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: 67.5)), "oben \(x)") }
        for y in stride(from: 80.0, through: 188, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: 345, y: y)), "rechts \(y)") }
        for x in stride(from: 14.0, through: 340, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: 200)), "unten \(x)") }
        XCTAssertFalse(band.contains(CGPoint(x: 100, y: 120)))
        XCTAssertEqual(band.boundingRect.maxX, 350, accuracy: 0.01)
        XCTAssertEqual(band.boundingRect.maxY, 207, accuracy: 0.01)
    }

    func testSlipsAreGroupedByYear() throws {
        let d = try beispieldepot()
        let jahre = BelegeView.jahre(Depotblatt.bewegungen(positionen: d.positionen, buchungen: d.buchungen))
        XCTAssertEqual(jahre.map(\.jahr), [2026, 2025])
        XCTAssertEqual(jahre.map(\.belege.count), [4, 5])
        XCTAssertEqual(jahre[0].belege[0].betrag, 630.50)
        XCTAssertNotNil(BelegeView.kurssatz(d.positionen))
        d.positionen.forEach { $0.kursVonHand = false }
        XCTAssertNil(BelegeView.kurssatz(d.positionen))
        // „Ich“ nennt dieselbe Belegzahl wie das Depot.
        XCTAssertTrue(ProfilView.bestandsSatz(positionen: d.positionen, buchungen: d.buchungen).contains(Anzahl.text(9, "count.slips")))
    }

    /// Zwei Anteilsklassen desselben Fonds bleiben auf dem Blatt unterscheidbar.
    func testTwoShareClassesKeepTheirSuffix() {
        func p(_ isin: String, _ name: String) -> Position {
            Position(isin: isin, name: name, art: .etf, stueck: 1, einstand: 1, letzterKurs: 1, kursStand: tag(1, 5))
        }
        let namen = Depotblatt.namen([p("A", "Vanguard FTSE All-World UCITS ETF (Dist)"), p("B", "Vanguard FTSE All-World UCITS ETF (Acc)"), p("C", "Allianz SE")])
        XCTAssertEqual(namen["A"], "Vanguard FTSE All-World (Dist)")
        XCTAssertEqual(namen["B"], "Vanguard FTSE All-World (Acc)")
        XCTAssertEqual(namen["C"], "Allianz SE")
        XCTAssertEqual(Kurzname.zusatz("Vanguard FTSE All-World UCITS ETF (Dist)"), "UCITS ETF (Dist)")
        XCTAssertNil(Kurzname.zusatz("Allianz SE"))
    }

    func testLongHistoryStartsWithThree() {
        XCTAssertEqual(PositionView.zuerst([1, 2, 3, 4]).count, 4)
        XCTAssertEqual(PositionView.zuerst([1, 2, 3, 4, 5]), [1, 2, 3])
    }

    func testPayoutListAddsUpToTheYear() throws {
        let d = try beispieldepot()
        let jahr = Rechner.ausschuettungsJahr(d.buchungen.map(\.daten), jahr: 2026)
        XCTAssertEqual(jahr.neuesteZuerst.count, 7)
        XCTAssertEqual(jahr.neuesteZuerst.map(\.datum), jahr.neuesteZuerst.map(\.datum).sorted(by: >))
        XCTAssertEqual(jahr.neuesteZuerst.reduce(0) { $0 + Rechner.netto($1) }, jahr.netto, accuracy: 0.001)
    }

    /// Der Beispielbeleg wird von der echten Texterkennung fehlerfrei gelesen.
    func testSampleSlipIsReadCompletely() {
        let e = Entwurf(erkannt: DokumentLeser.parse(text: Beispielbeleg.text), quelltext: Beispielbeleg.text)
        XCTAssertEqual(e.buchung.stueck, 5)
        XCTAssertEqual(e.buchung.betrag, 630.50, accuracy: 0.001)
        XCTAssertEqual(e.buchung.gebuehren, 1.50, accuracy: 0.001)
        XCTAssertTrue(e.offenePruefung.isEmpty)
    }

    /// Der Tag auf der Bezahlseite und der Tag der Mitteilung sind derselbe, zwei Tage vor dem Ende.
    func testTrialReminderDayMatchesTheNotification() throws {
        let jahr = try XCTUnwrap(Tarif.muster(AppRecipe.config.subscriptions).first)
        XCTAssertEqual(jahr.erinnerungsTag, 5)
        let kauf = Date()
        let mitteilung = try XCTUnwrap(jahr.erinnerung(ab: kauf))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: kauf, to: mitteilung).day, 5)
        XCTAssertGreaterThan(jahr.ersteAbbuchung(ab: kauf).timeIntervalSince(mitteilung), 86_400, "vor der Kündigungsgrenze von 24 Stunden")
        XCTAssertNil(Tarif.muster(AppRecipe.config.subscriptions).last?.erinnerungsTag)
        // Der Text nennt den Weg zum Kündigen.
        XCTAssertTrue(T("pay.notification").contains(T("tab.me")))
        XCTAssertTrue(T("pay.notification").contains(T("profile.sub.manage")))
    }

    /// Nach Mitternacht, beim Zurückkommen und in einer anderen Zeitzone stellt sich die Uhr, und die Seiten zeichnen neu:
    /// Aus Silvester wird das neue Steuerjahr.
    func testClockRedrawsAfterMidnightAndTimeZoneChange() async throws {
        let zentrale = NotificationCenter()
        let silvester = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 23, minute: 50)))
        var stand = silvester
        let uhr = Tagesuhr(zentrale: zentrale) { stand }
        let gutschrift = BuchungsDaten(datum: tag(12, 15), art: .ausschuettung, isin: isin, betrag: 100)
        func verbraucht() -> Double {
            Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: [gutschrift], jahr: Calendar.current.component(.year, from: uhr.jetzt)).verbraucht
        }
        XCTAssertEqual(verbraucht(), 100)
        for name in Tagesuhr.anlaesse {
            stand = silvester
            uhr.stelle()
            let gezeichnet = Merker()
            withObservationTracking { _ = uhr.jetzt } onChange: { gezeichnet.an = true }
            stand = silvester.addingTimeInterval(20 * 60)
            zentrale.post(name: name, object: nil)
            for _ in 0..<50 where uhr.jetzt != stand { try await Task.sleep(for: .milliseconds(10)) }
            XCTAssertTrue(gezeichnet.an, name.rawValue)
            XCTAssertEqual(uhr.jetzt, stand, name.rawValue)
            XCTAssertEqual(verbraucht(), 0, name.rawValue)
        }
    }
}

private final class Merker: @unchecked Sendable { var an = false }
