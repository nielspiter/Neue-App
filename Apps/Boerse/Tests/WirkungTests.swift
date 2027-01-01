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
        // 100 × 0,25 $ = 25 $, mit dem Kurs vom Beleg 20 €, weniger 3 € ergibt die 17 €, die ankamen: Das beweist sich selbst.
        let e = Entwurf(erkannt: r)
        XCTAssertEqual(e.offenePruefung, [])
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
        let r = DokumentLeser.parse(text: "Wertpapierabrechnung Kauf\nISIN IE00BK5BQT80\nStück 10\nKurs 100,00 EUR\nKurswert EUR 1.000,00\nAusmachender Betrag EUR 1.000,00", heim: "EUR")
        XCTAssertNil(r.datum)
        var e = Entwurf(erkannt: r)
        XCTAssertEqual(e.offenePruefung, [.datum])
        XCTAssertNil(e.datum, "kein heutiges Datum als Vorgabe")
        e.bestaetigt.insert(.datum)
        XCTAssertTrue(e.offenePruefung.isEmpty)
        XCTAssertFalse(e.kannSpeichern, "ohne Tag lässt sich nichts speichern, auch nicht bestätigt")
        XCTAssertEqual(e.wasFehlt, T("capture.needed", T("field.date.trade")))
        e.waehle(datum: tag(3, 15))
        XCTAssertTrue(e.kannSpeichern)
        XCTAssertNil(e.wasFehlt)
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
        XCTAssertEqual(MonatsBalken.anteil(erwartet, groesster: 74), MonatsBalken.anteil(erhalten, groesster: 74), accuracy: 0.0001)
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
    func testBandAndMonthBarsAreTrueToScale() {
        let b = DepotBand.breiten([40, 40, 20], gesamt: 304)
        XCTAssertEqual(b.reduce(0, +) + 4, 304, accuracy: 0.01)
        XCTAssertEqual(b[0] / b[2], 2, accuracy: 0.001)
        XCTAssertEqual(MonatsBalken.anteil(50, groesster: 100), 0.5, accuracy: 0.0001)
        XCTAssertEqual(MonatsBalken.anteil(16.8, groesster: 365.4), 16.8 / 365.4, accuracy: 0.0001, "auch ein Ausreißer staucht nichts")
        XCTAssertEqual(MonatsBalken.anteil(0, groesster: 100), 0)
    }

    /// Nur Monate mit Betrag, in der Reihenfolge des Jahres; Erhaltenes geht vor der Annahme.
    func testMonthBarsShowOnlyMonthsWithAmounts() {
        var werte = Array(repeating: 0.0, count: 12), moeglich = werte
        werte[3] = 16.8
        werte[6] = 365.4
        moeglich[6] = 80
        moeglich[9] = 30
        XCTAssertEqual(MonatsBalken.zeilen(werte: werte, moeglich: moeglich),
                       [MonatsBalken.Zeile(id: 3, betrag: 16.8, moeglich: false), MonatsBalken.Zeile(id: 6, betrag: 365.4, moeglich: false),
                        MonatsBalken.Zeile(id: 9, betrag: 30, moeglich: true)])
        XCTAssertTrue(MonatsBalken.zeilen(werte: [], moeglich: []).isEmpty)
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
            XCTAssertEqual(Eingabe.zahl(text, stellen: 2, locale: ort), 1000, kennung)
            XCTAssertEqual(Tausender.trenne(27_380.5.formatted(.number.precision(.fractionLength(2)).locale(ort)), locale: ort).filter(\.isNumber), "2738050", kennung)
        }
        let polnisch = Tausender.trenne(1000.0.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(Locale(identifier: "pl"))), locale: Locale(identifier: "pl"))
        XCTAssertTrue(polnisch.hasPrefix("1\u{00A0}000"), polnisch)
        XCTAssertEqual(Tausender.trenne("630,50 €", locale: Locale(identifier: "pl")), "630,50 €")
        XCTAssertEqual(Eingabe.zahl("1000,50", stellen: 2, locale: Locale(identifier: "de")), 1000.5)
        XCTAssertEqual(Eingabe.zahl("801.5", stellen: 2, locale: Locale(identifier: "en")), 801.5)
    }

    func testMarkerStaysUnderHalfTheDigits() {
        let r = Markerlage.rahmen(zeile: 44 * 1.26, breite: 200)
        XCTAssertEqual(r.height, 14, accuracy: 0.6)
        XCTAssertLessThan(r.height, 44 * 0.73 / 2)
        XCTAssertEqual(r.maxY, 44 * 0.97 + 1, accuracy: 0.01)
        XCTAssertEqual(r.width, 212, accuracy: 0.01, "je Seite 6 länger als die Zahl")
    }

    /// Das Band ist eine einzige Form: durchgehend von „Kurswert“ um die Blätter bis unter die Zahl.
    func testBandHasNoGap() {
        for mass in [BelegWirdDepot.Mass.voll, .kurz] {
            let form = mass.band, band = form.path(in: CGRect(x: 0, y: 0, width: 353, height: mass.hoehe))
            let oben = (form.oben.0 + form.oben.1) / 2, unten = (form.unten.0 + form.unten.1) / 2
            for x in stride(from: 15.0, through: 336, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: oben)), "oben \(x)") }
            for y in stride(from: form.oben.1 + 8, through: form.unten.0 - 8, by: 5) { XCTAssertTrue(band.contains(CGPoint(x: 346, y: y)), "rechts \(y)") }
            for x in stride(from: 15.0, through: 336, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: unten)), "unten \(x)") }
            XCTAssertFalse(band.contains(CGPoint(x: 100, y: (oben + unten) / 2)))
            XCTAssertEqual(band.boundingRect.maxX, 353, accuracy: 0.01)
            XCTAssertEqual(band.boundingRect.maxY, form.unten.1, accuracy: 0.01)
            // Hinter „Kurswert“ so hoch wie die ganze Zeile: kein Strich durch die Schrift.
            XCTAssertEqual(form.oben.1 - form.oben.0, 24, accuracy: 0.01)
            XCTAssertTrue(band.contains(CGPoint(x: 100, y: form.oben.0 + 1)))
            XCTAssertTrue(band.contains(CGPoint(x: 100, y: form.oben.1 - 1)))
            XCTAssertGreaterThan(form.oben.0, 0)
            XCTAssertLessThan(form.oben.1, Double(mass.beleg), "die Zeile liegt auf dem Beleg")
            XCTAssertLessThan(form.unten.1, Double(mass.hoehe), "die Zahl liegt auf dem Depotblatt")
        }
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

// MARK: Runde 7

@MainActor
final class RundeSiebenTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func tag(_ monat: Int, _ t: Int, jahr: Int = 2026) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    private func positionen() throws -> [Position] { try context.fetch(FetchDescriptor<Position>()) }
    private func buchungen() throws -> [Buchung] { try context.fetch(FetchDescriptor<Buchung>()) }

    private let sprachen = AppSprache.supported + ["de_CH", "en_IE", "de_AT", "pt_PT", "en_DE", "fr_CH"]

    // B1: Was die App selbst ins Feld schreibt, liest sie genau so wieder, in jeder Sprache und mit jeder Tastatur.
    func testEveryPrefilledNumberSurvivesTheRoundTrip() {
        for kennung in sprachen {
            let ort = Locale(identifier: kennung)
            for tastatur in [ort, Locale(identifier: "de_DE"), Locale(identifier: "de_CH"), Locale(identifier: "en_US")] {
                for wert in [0.587, 10.125, 92.344, 0.5873, 118.42, 248.6733, 1000, 1234.5, 2960.5, 12_345.678, 0.21, 85, 1_234_567.89] {
                    let zahl = Eingabe.zahl(wert.genau(locale: ort), locale: ort, tastatur: tastatur)
                    XCTAssertEqual(zahl ?? -1, wert, accuracy: 0.000_000_1, "\(kennung) genau \(wert.genau(locale: ort))")
                    let feld = Eingabe.zahl(wert.feld(2...8, locale: ort), locale: ort, tastatur: tastatur)
                    XCTAssertEqual(feld ?? -1, wert, accuracy: 0.000_000_1, "\(kennung) feld \(wert.feld(2...8, locale: ort))")
                }
                for betrag in [1, 1000, 2000, 24.5, 801.55] {
                    let text = betrag.feld(0...2, locale: ort)
                    XCTAssertEqual(Eingabe.zahl(text, stellen: 2, locale: ort, tastatur: tastatur) ?? -1, betrag, accuracy: 0.001, "\(kennung) \(text)")
                }
            }
        }
    }

    // B1: Getippt wird mit dem Zeichen der Tastatur, das nicht zur Sprache der App passen muss.
    func testTypedNumbersFollowLanguageAndKeyboard() {
        func zahl(_ text: String, _ app: String, _ tastatur: String, stellen: Int = 8) -> Double? {
            Eingabe.zahl(text, stellen: stellen, locale: Locale(identifier: app), tastatur: Locale(identifier: tastatur))
        }
        XCTAssertEqual(zahl("0.587", "en", "en_US"), 0.587)
        XCTAssertEqual(zahl("92.344", "de_CH", "de_CH"), 92.344)
        XCTAssertEqual(zahl("102.345", "de", "de_CH"), 102.345, "App auf Deutsch, iPhone mit Region Schweiz")
        XCTAssertEqual(zahl("10,125", "en", "de_DE"), 10.125, "App auf Englisch, iPhone mit Region Deutschland")
        XCTAssertEqual(zahl("2.960", "de", "de_DE"), 2960)
        XCTAssertEqual(zahl("2,960", "en_IE", "en_IE"), 2960)
        XCTAssertEqual(zahl("1.234,56", "de", "de_DE"), 1234.56)
        XCTAssertEqual(zahl("1,234.56", "de", "de_DE"), 1234.56, "englisch eingefügt")
        XCTAssertEqual(zahl("1’234.50", "de_CH", "de_CH"), 1234.5)
        XCTAssertEqual(zahl("1\u{202F}234,5 €", "fr", "fr_FR"), 1234.5)
        XCTAssertEqual(zahl("1.234.567", "de", "de_DE"), 1_234_567)
        XCTAssertEqual(zahl("1,000", "en", "de_DE", stellen: 2), 1000, "Geldbeträge haben keine drei Nachkommastellen")
        XCTAssertEqual(zahl("1.00", "de", "de_DE", stellen: 2), 100, "aus „1.000“ eine Null gelöscht")
        XCTAssertEqual(zahl("118.42", "de", "de_DE"), 118.42)
        XCTAssertEqual(zahl("630,", "de", "de_DE"), 630)
        XCTAssertEqual(zahl(",5", "de", "de_DE"), 0.5)
        for unlesbar in ["", " ", "abc", "1,2,3", "-5", "1.2.3,4,5", ","] { XCTAssertNil(zahl(unlesbar, "de", "de_DE"), unlesbar) }
    }

    // B1: „Speichern“ ohne Änderung lässt Kurs, Datum und Herkunft in Ruhe.
    func testUntouchedPriceIsNeverChanged() {
        let en = Locale(identifier: "en")
        let text = 92.344.feld(2...8, locale: en)
        XCTAssertNil(PositionAngabenView.neuerKurs(text, vorher: text, locale: en))
        XCTAssertEqual(PositionAngabenView.neuerKurs("92.345", vorher: text, locale: en), 92.345)
        XCTAssertNil(PositionAngabenView.neuerKurs("", vorher: text, locale: en))
        XCTAssertNil(PositionAngabenView.neuerKurs("0", vorher: text, locale: en))
    }

    // B1: Eine Korrektur, bei der nichts geändert wurde, speichert genau dieselben Werte.
    func testCorrectionWithoutChangeKeepsEveryValue() {
        let b = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 0.587, kurs: 92.344, betrag: 1054.206, gebuehren: 1.505, steuern: 0, quelle: .dokument)
        let e = Entwurf(buchung: b, papierArt: .etf).buchung
        XCTAssertEqual(e.stueck, 0.587, accuracy: 0.000_000_1)
        XCTAssertEqual(e.kurs, 92.344, accuracy: 0.000_000_1)
        XCTAssertEqual(e.betrag, 1054.206, accuracy: 0.000_000_1)
        XCTAssertEqual(e.gebuehren, 1.505, accuracy: 0.000_000_1)
    }

    // D1: Das Währungszeichen steht, wo die Sprache es schreibt.
    func testCurrencySignSitsWhereTheLanguagePutsIt() {
        let de = Waehrungszeichen(code: "EUR", locale: Locale(identifier: "de_DE")), en = Waehrungszeichen(code: "EUR", locale: Locale(identifier: "en_US"))
        XCTAssertEqual([de.text, en.text], ["€", "€"])
        XCTAssertFalse(de.vorn)
        XCTAssertEqual(de.abstand, 4)
        XCTAssertTrue(en.vorn)
        XCTAssertEqual(en.abstand, 0)
    }

    func testUnreadableNumberBlocksSaving() {
        var e = Entwurf(quelle: .hand)
        XCTAssertEqual(e.fehlend, [.isin, .stueck, .datum])
        e.waehle(datum: tag(1, 5))
        e.isin = isin
        e.stueck = "5"
        e.kurs = "100"
        XCTAssertTrue(e.kannSpeichern)
        e.gebuehren = "1,5,2"
        XCTAssertFalse(e.kannSpeichern, "aus einem Tippfehler darf keine Null werden")
        XCTAssertEqual(e.fehlend, [.gebuehren])
    }

    // B1: Schweizer Belege schreiben den Punkt als Komma.
    func testSwissSlipReadsThreeDecimals() {
        let beleg = "Börsenabrechnung - Kauf\nNestlé SA Namenaktien\nISIN CH0038863350\nAnzahl 1'250\nKurs CHF 102.345\nKurswert CHF 127'931.25\n"
            + "Courtage CHF 25.50\nHandelstag 04.11.2026\nTotal CHF 127'956.75"
        let r = DokumentLeser.parse(text: beleg, heim: "CHF")
        XCTAssertEqual(r.stueck, 1250)
        XCTAssertEqual(r.kurs ?? 0, 102.345, accuracy: 0.000_01)
        XCTAssertEqual(r.kurswert ?? 0, 127_931.25, accuracy: 0.001)
        XCTAssertEqual(r.gebuehren ?? 0, 25.5, accuracy: 0.001)
        XCTAssertEqual(DokumentLeser.kalender.component(.day, from: r.datum ?? .distantPast), 4)
        XCTAssertFalse(Entwurf(erkannt: r, quelltext: beleg).unsicher.contains(.kurs))
        // Deutscher Beleg über ein Schweizer Papier: Kommas entscheiden, der Punkt trennt weiter Tausender.
        XCTAssertFalse(DokumentLeser.punktIstKomma("Kurs CHF 102,34\nKurswert CHF 2.960,00"))
        XCTAssertEqual(DokumentLeser.einheitlich("Kurswert EUR 2.960"), "Kurswert EUR 2.960")
        XCTAssertEqual(DokumentLeser.einheitlich("Valuta 22.04.2026\nTotal CHF 1'189.50"), "Valuta 22.04.2026\nTotal CHF 1189,50")
    }

    // B2: Österreich zählt auch die KESt aus Verkäufen, eigene Steuerbuchungen und Gutschriften aus dem Verlustausgleich.
    func testAustrianTaxIncludesSalesAndCredits() {
        let k = DokumentLeser.kalender
        var liste = [
            BuchungsDaten(datum: tag(1, 5), art: .kauf, isin: isin, stueck: 10, kurs: 100, betrag: 1000),
            BuchungsDaten(datum: tag(3, 2), art: .verkauf, isin: isin, stueck: 5, kurs: 172.73, betrag: 863.64, steuern: 100),
            BuchungsDaten(datum: tag(5, 4), art: .ausschuettung, isin: isin, stueck: 5, betrag: 100, steuern: 27.50),
            BuchungsDaten(datum: tag(5, 4, jahr: 2025), art: .ausschuettung, isin: isin, betrag: 100, steuern: 27.50)
        ]
        func at() -> Rechner.Freibetrag { Rechner.freibetrag(land: .at, gemeinsam: false, buchungen: liste, jahr: 2026, calendar: k) }
        XCTAssertEqual(at().einbehalten, 127.50, accuracy: 0.001)
        XCTAssertEqual(at().zaehlerWert, 127.50, accuracy: 0.001)
        XCTAssertEqual(at().gutgeschrieben, 0)
        // Deutschland und die Schweiz bleiben, wie sie waren.
        for land in [Steuerland.de, .ch] {
            XCTAssertEqual(Rechner.freibetrag(land: land, gemeinsam: false, buchungen: liste, jahr: 2026, calendar: k).einbehalten, 27.50, accuracy: 0.001)
        }
        // Verlust verkauft: Die Bank schreibt 41,25 € gut.
        liste.append(BuchungsDaten(datum: tag(9, 1), art: .verkauf, isin: isin, stueck: 1, kurs: 50, betrag: 50, steuern: -41.25))
        XCTAssertEqual(at().einbehalten, 86.25, accuracy: 0.001)
        XCTAssertEqual(at().gutgeschrieben, 41.25, accuracy: 0.001)
        // KESt auf thesaurierende Fonds kommt als eigene Steuerbuchung.
        liste.append(BuchungsDaten(datum: tag(10, 1), art: .steuer, isin: isin, betrag: 10))
        XCTAssertEqual(at().einbehalten, 96.25, accuracy: 0.001)
        let text = SteuerErklaerung(freibetrag: at(), jahr: 2026, bis: tag(10, 1)).herkunft.fuss
        XCTAssertTrue(text.contains(T("allowance.at.credit", 137.50.geld, 41.25.geld)), text)
        // Ohne die Belege der einbehaltenen Steuer nie unter null.
        liste = [BuchungsDaten(datum: tag(9, 1), art: .steuer, isin: isin, betrag: -5)]
        XCTAssertEqual(at().einbehalten, 0)
        XCTAssertEqual(at().gutgeschrieben, 5)
    }

    // B2: Die Gutschrift wird vom Beleg gelesen, zählt mit Vorzeichen und bleibt beim Korrigieren erhalten.
    func testTaxCreditOnASaleIsRead() throws {
        let beleg = DemoDaten.gutschriftText
        let r = DokumentLeser.parse(text: beleg, heim: "EUR")
        XCTAssertEqual(r.art, .verkauf)
        XCTAssertNil(r.kapitalertragsteuer)
        XCTAssertEqual(r.steuern, -41.25, accuracy: 0.001)
        XCTAssertTrue(r.summeBelegt)
        let e = Entwurf(erkannt: r, quelltext: beleg)
        XCTAssertTrue(e.steuerGutgeschrieben)
        XCTAssertEqual(e.titel(.steuern), T("field.taxes.credit"), "im Blatt steht, dass es eine Gutschrift ist")
        XCTAssertEqual(e.buchung.steuern, -41.25, accuracy: 0.001)
        let gebucht = Buchung(datum: try XCTUnwrap(e.datum), art: .verkauf, isin: e.isin, name: e.name, stueck: 50, kurs: 30, betrag: 1500, gebuehren: 10, steuern: e.buchung.steuern)
        XCTAssertEqual(Depotblatt.ausmachend(gebucht), 1531.25, accuracy: 0.001)
        XCTAssertEqual(Entwurf(buchung: gebucht, papierArt: .aktie).buchung.steuern, -41.25, accuracy: 0.001)
        // Einbehaltene KESt und ein gewöhnlicher Satz mit „Gutschrift nach Steuern“ sind keine Gutschrift.
        let gewinn = beleg.replacingOccurrences(of: "KESt-Gutschrift aus Verlustausgleich EUR 41,25", with: "KESt 27,5 % EUR 41,25\nGutschrift nach Steuern EUR 1.448,75")
        XCTAssertEqual(DokumentLeser.parse(text: gewinn, heim: "EUR").steuern, 41.25, accuracy: 0.001)
    }

    // B3: Ein französischer Beleg gibt nur Kennung und Namen her; das ist keine brauchbare Auslesung.
    func testForeignLanguageSlipIsNotAUsableScan() {
        let fremd = DokumentLeser.parse(text: "Avis d’opéré\nLVMH Moët Hennessy\nISIN FR0000121014\nAchat au comptant\nQuantité 3\nCours 612,40 EUR\nMontant net 1 842,10 EUR", heim: "EUR")
        XCTAssertNotNil(fremd.isin)
        XCTAssertFalse(fremd.brauchbar)
        XCTAssertTrue(DokumentLeser.parse(text: Beispielbeleg.text, heim: "EUR").brauchbar)
        XCTAssertFalse(ErkannteAbrechnung(art: .kauf, isin: isin).brauchbar)
    }

    // B4
    func testGermanNoteNamesWhatIsNotCounted() {
        func fuss(_ land: Steuerland) -> String {
            SteuerErklaerung(freibetrag: Rechner.freibetrag(land: land, gemeinsam: false, buchungen: [], jahr: 2026), jahr: 2026, bis: tag(1, 1), freistellung: 1000).herkunft.fuss
        }
        XCTAssertTrue(fuss(.de).hasSuffix(T("allowance.note.de")))
        XCTAssertTrue(fuss(.at).hasSuffix(T("allowance.note")))
    }

    // B5: Aus 1 wird einmal 1.000, aus 2 einmal 2.000; alles andere und jede spätere Eingabe bleibt.
    func testWronglyStoredAllowanceIsRepairedOnce() throws {
        for (alt, neu) in [(1.0, 1000.0), (2, 2000), (801, 801), (0, 0)] {
            let name = "bo7-" + UUID().uuidString
            let d = try XCTUnwrap(UserDefaults(suiteName: name))
            defer { d.removePersistentDomain(forName: name) }
            d.set(alt, forKey: DepotEinstellung.freistellungKey)
            DepotEinstellung.berichtigeFreistellung(d)
            XCTAssertEqual(d.double(forKey: DepotEinstellung.freistellungKey), neu)
            d.set(1.0, forKey: DepotEinstellung.freistellungKey)
            DepotEinstellung.berichtigeFreistellung(d)
            XCTAssertEqual(d.double(forKey: DepotEinstellung.freistellungKey), 1, "nur einmal")
        }
    }

    // B8: „Alle Daten löschen“ nimmt auch die Einstellungen mit.
    func testDeletingEverythingIncludesSettings() throws {
        let name = "bo7-" + UUID().uuidString
        let d = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { d.removePersistentDomain(forName: name) }
        for key in DepotEinstellung.alleKeys { d.set("x", forKey: key) }
        DepotEinstellung.loesche(d)
        for key in [Steuerland.key, DepotEinstellung.freistellungKey, DepotEinstellung.gemeinsamKey, DepotEinstellung.depotgebuehrKey, AppSprache.key] {
            XCTAssertNil(d.object(forKey: key), key)
        }
    }

    // B9: Die Schweizer Verrechnungssteuer fällt nur auf Schweizer Erträge an; im Beispieldepot ist keiner.
    func testSwissDemoHasNoWithholdingOnForeignIncome() {
        XCTAssertEqual(DemoDaten.steuersatz(.ch), 0)
        XCTAssertEqual(DemoDaten.steuersatz(.at), 0.275)
        XCTAssertFalse(DemoDaten.positionen.contains { $0.isin.hasPrefix("CH") })
    }

    // D1: Beträge mit zwei Stellen, Zeilen am richtigen Ort, nichts springt beim Bestätigen.
    func testCheckPageShowsFullAmountsAndPutsUncertainFieldsFirst() {
        let gelesen = Beispielbeleg.seite()
        var e = Entwurf(erkannt: DokumentLeser.parse(text: gelesen.text, heim: "EUR"), quelltext: gelesen.text, zeilen: gelesen.zeilen, seiten: gelesen.seiten)
        XCTAssertTrue(e.unsicher.isEmpty)
        XCTAssertEqual(e.kurs, 126.10.feld())
        XCTAssertEqual(e.betrag, 630.50.feld())
        XCTAssertEqual(e.gebuehren, 1.50.feld())
        XCTAssertEqual(e.name, Beispielbeleg.name)
        XCTAssertEqual(e.hauptfelder, [.name, .datum, .stueck, .kurs, .betrag, .gebuehren])
        XCTAssertEqual(e.weitereFelder, [.art, .isin, .steuern])
        XCTAssertEqual(e.rechenprobe?.passt, true)
        for (feld, anfang) in [(PruefFeld.name, "Vanguard "), (.datum, "Schlusstag"), (.stueck, "Stück"), (.kurs, "Kurs "), (.betrag, "Kurswert"), (.gebuehren, "Ordergebühr"), (.isin, "ISIN")] {
            XCTAssertEqual(e.belegStelle(feld)?.text.hasPrefix(anfang), true, "\(feld): \(e.belegStelle(feld)?.text ?? "–")")
        }
        // Kurs und Tag nicht gelesen: stehen oben, der Marker behauptet keine falsche Zeile.
        let luecke = Beispielbeleg.seite(verwischt: ["Kurs", "Schlusstag"])
        e = Entwurf(erkannt: DokumentLeser.parse(text: luecke.text, heim: "EUR"), quelltext: luecke.text, zeilen: luecke.zeilen, seiten: luecke.seiten)
        XCTAssertEqual(e.unsichereFelder, [.datum, .kurs])
        XCTAssertNil(e.belegStelle(.kurs))
        XCTAssertNil(e.belegStelle(.datum))
        XCTAssertNil(e.datum)
        XCTAssertEqual(e.beschrifteteZeile(.datum)?.text, "Schlusstag", "der Ausschnitt zeigt trotzdem die richtige Gegend")
        XCTAssertFalse(e.hauptfelder.contains(.kurs))
        XCTAssertNotNil(e.wasFehlt)
        e.setze(.kurs, "126,10")
        XCTAssertEqual(e.offenePruefung, [.datum])
        XCTAssertEqual(e.unsichereFelder, [.datum, .kurs], "die Zeile bleibt beim Tippen, wo sie ist")
        e.setze(.kurs, "")
        XCTAssertEqual(e.offenePruefung, [.datum, .kurs], "geleert ist wieder offen")
        // Von Hand: kein Beleg, dafür Buchung und Kennung im Blatt.
        let hand = Entwurf(quelle: .hand)
        XCTAssertNil(hand.belegStelle(.betrag))
        XCTAssertTrue(hand.seiten.isEmpty)
        XCTAssertEqual(hand.hauptfelder, [.art, .isin, .stueck, .datum, .kurs, .gebuehren, .name])
        XCTAssertEqual(hand.weitereFelder, [.betrag, .steuern], "den Kurswert rechnet die App aus, ändern lässt er sich weiter")
        // Jedes Feld steht genau einmal.
        for art in BuchungsArt.allCases {
            e.art = art
            let alle = e.unsichereFelder + e.hauptfelder + e.weitereFelder
            XCTAssertEqual(alle.count, Set(alle).count, art.rawValue)
        }
    }

    // D1: Die gewählte Zeile liegt im Fenster, die Seite füllt es ohne leere Ränder.
    func testCropKeepsTheChosenLineVisible() {
        let seite = CGSize(width: 1060, height: 1500), fenster = CGSize(width: 353, height: 140)
        let text = CGRect(x: 110, y: 300, width: 840, height: 480)
        for y in [0.0, 300, 700, 1460] {
            let zeile = CGRect(x: 110, y: y, width: 840, height: 34)
            let lage = Ausschnittlage.rechne(seite: seite, text: text, zeile: zeile, fenster: fenster)
            XCTAssertLessThanOrEqual(lage.seite.minX, 0.01)
            XCTAssertLessThanOrEqual(lage.seite.minY, 0.01)
            XCTAssertGreaterThanOrEqual(lage.seite.maxX, fenster.width - 0.01)
            XCTAssertGreaterThanOrEqual(lage.seite.maxY, fenster.height - 0.01)
            let marker = lage.marker ?? .zero
            XCTAssertGreaterThan(marker.height, 8, "\(y)")
            XCTAssertTrue(CGRect(origin: .zero, size: fenster).contains(marker), "\(y) \(marker)")
        }
        XCTAssertNil(Ausschnittlage.rechne(seite: seite, text: text, zeile: nil, fenster: fenster).marker)
        // Keine Zeile steht halb da: Was der Rand durchschnitte, ist ganz verdeckt, alles andere ganz zu sehen.
        let zeilen = (0..<12).map { CGRect(x: 110, y: 300 + CGFloat($0) * 56, width: 840, height: 34) }
        for gewaehlt in zeilen.indices {
            let lage = Ausschnittlage.rechne(seite: seite, text: text, zeile: zeilen[gewaehlt], alle: zeilen, fenster: fenster)
            let faktor = lage.seite.width / seite.width
            for z in zeilen {
                let oben = lage.seite.minY + z.minY * faktor, unten = lage.seite.minY + z.maxY * faktor
                XCTAssertTrue(unten <= lage.oben || oben >= lage.unten || (oben >= lage.oben - 0.01 && unten <= lage.unten + 0.01), "\(gewaehlt): \(oben)–\(unten)")
            }
            XCTAssertGreaterThan(lage.unten - lage.oben, 90)
        }
        // Ein schmaler Streifen steht mittig.
        XCTAssertEqual(Ausschnittlage.rechne(seite: CGSize(width: 1000, height: 100), text: CGRect(x: 0, y: 0, width: 1000, height: 100), zeile: nil, fenster: fenster).seite.midY, 70, accuracy: 0.01)
    }

    // D3
    func testSinglePositionShowsItsCalculation() throws {
        DemoDaten.ersterBeleg(in: context)
        let p = try XCTUnwrap(try positionen().first)
        XCTAssertEqual(DepotView.zeilenWert(p, einzige: true), 5.0.eingabe + " × " + 126.10.geld)
        XCTAssertEqual(DepotView.zeilenWert(p, einzige: false), 630.50.geld)
        XCTAssertEqual([0, 1, 2, 3, 9].map { Depotblatt.zeigtNaechsten(bewegungen: $0, beispiel: false) }, [true, true, true, false, false])
        XCTAssertFalse(Depotblatt.zeigtNaechsten(bewegungen: 1, beispiel: true))
    }

    // D5: Der Weg steht nur, wenn die sichtbaren Zeilen die Stückzahl wirklich ergeben.
    func testHoldingPathOnlyWhenTheRowsAddUp() {
        func kauf(_ monat: Int, _ st: Double) -> BuchungsDaten { BuchungsDaten(datum: tag(monat, 5), art: .kauf, isin: isin, stueck: st, kurs: 100, betrag: st * 100, gebuehren: 1) }
        func weg(_ liste: [BuchungsDaten], sichtbar: Int? = nil, stueck: Double? = nil) -> Depotblatt.Bestandsweg {
            // Neuester zuerst, wie auf der Seite.
            let schritte = Array(Rechner.bestandsEntstehung(liste, isin: isin).schritte.reversed())
            let p = Rechner.position(aus: liste, isin: isin, name: "", art: .etf)
            return Depotblatt.bestandsweg(schritte, sichtbar: sichtbar ?? schritte.count, stueck: stueck ?? p?.stueck ?? 0, einstand: p?.einstand ?? 0)
        }
        let drei = [kauf(1, 60), kauf(2, 20), kauf(3, 5)]
        XCTAssertEqual(weg(drei), Depotblatt.Bestandsweg(summe: true, betrag: 8503))
        XCTAssertEqual(weg([kauf(1, 60)]), Depotblatt.Bestandsweg(), "ein Kauf braucht keine Summe")
        XCTAssertEqual(weg(drei, sichtbar: 2), Depotblatt.Bestandsweg(), "gekürzte Liste")
        XCTAssertEqual(weg(drei, stueck: 90), Depotblatt.Bestandsweg(), "ein Beleg fehlt")
        // Teilverkauf: Der Anschaffungswert ist anteilig gekürzt und steht seit Runde 17 neben der Summe.
        let verkauf = BuchungsDaten(datum: tag(4, 5), art: .verkauf, isin: isin, stueck: 10, kurs: 120, betrag: 1200)
        XCTAssertTrue(weg(drei + [verkauf]).summe)
        XCTAssertEqual(weg(drei + [verkauf]).betrag ?? 0, 8503 * 75 / 85, accuracy: 0.01)
        // Mehr verkauft als gekauft: nichts behaupten.
        XCTAssertFalse(weg([kauf(1, 5), BuchungsDaten(datum: tag(2, 5), art: .verkauf, isin: isin, stueck: 10, betrag: 1000), kauf(3, 4)]).summe)
        // Split: Die Änderung steht als eigene Zeile da und zählt mit.
        XCTAssertEqual(weg([kauf(1, 10), BuchungsDaten(datum: tag(2, 5), art: .kapitalmassnahme, isin: isin, stueck: 30)]), Depotblatt.Bestandsweg(summe: true, betrag: nil))
        // Viele Käufe: gekürzt ohne, aufgeklappt mit Summe.
        let viele = (1...12).map { kauf($0, 1) }
        XCTAssertFalse(weg(viele, sichtbar: PositionView.zuerst(Array(1...12)).count).summe)
        XCTAssertEqual(weg(viele).betrag ?? 0, 1212, accuracy: 0.001)
    }

    // B6: Derselbe Verkauf nennt überall denselben Betrag.
    func testPartialSaleKeepsDepotConsistent() throws {
        let heute = tag(12, 23)
        DemoDaten.insert(into: context, heute: heute, alsBeispiel: false)
        DemoDaten.teilverkauf(in: context, heute: heute)
        let p = try XCTUnwrap(try positionen().first { $0.isin == isin })
        XCTAssertEqual(p.stueck, 75, accuracy: 0.0001)
        let verkauf = try XCTUnwrap(try buchungen().first { $0.art == .verkauf })
        XCTAssertEqual(Depotblatt.ausmachend(verkauf), 1267.10, accuracy: 0.001)
        XCTAssertNotNil(Herkunft.index(von: Depotblatt.ausmachend(verkauf), in: verkauf.belegZeilen.components(separatedBy: "\n")))
    }

    // D2: Der Marker einer kleinen Zeile deckt sie ganz, seine schräge Kante schneidet keinen Buchstaben.
    func testRowMarkerCoversTheWholeLine() {
        let hoehe = 18 + 2 * Markerlage.zeile.height
        XCTAssertEqual(hoehe, 24)
        XCTAssertLessThan(2 * hoehe * Markerstrich.neigung, Markerlage.zeile.width + 1)
    }
}

// MARK: Runde 8

@MainActor
final class RundeAchtTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    /// Ein Beleg, dessen Zeilen so auf der Seite liegen, wie die Texterkennung sie liefert.
    private func entwurf(_ text: String, eingebettet: String? = nil) -> Entwurf {
        let zeilen = text.components(separatedBy: "\n").enumerated().map { i, zeile in
            DokumentLeser.GeleseneZeile(text: zeile, rahmen: CGRect(x: 0.1, y: 0.95 - Double(i) * 0.03, width: 0.8, height: 0.02), seite: 0)
        }
        let gelesen = eingebettet ?? text
        return Entwurf(erkannt: DokumentLeser.parse(text: gelesen), quelltext: gelesen, zeilen: zeilen, seiten: [UIImage()])
    }

    private func stellen(_ e: Entwurf, _ feld: PruefFeld) -> [String] { e.belegStellen(feld).map(\.text) }

    private let kauf = """
    Musterbank AG
    Datum 19.11.2026
    Wertpapierabrechnung Kauf
    Vanguard FTSE All-World
    ISIN IE00BK5BQT80
    Valuta 20.11.2026
    Schlusstag 18.11.2026
    Stück 5
    Kurs EUR 126,10
    Kurswert EUR 630,50
    Provision EUR 4,90
    Börsengebühr EUR 1,50
    Ausmachender Betrag EUR 636,90
    """

    // C1: Briefdatum, Valuta und Schlusstag stehen auf einem Beleg: Der Marker liegt auf dem, der gelesen wurde.
    func testMarkerSitsOnTheDateThatWasRead() throws {
        let e = entwurf(kauf)
        XCTAssertTrue(e.unsicher.isEmpty)
        XCTAssertTrue(DokumentLeser.kalender.isDate(try XCTUnwrap(e.datum), inSameDayAs: tag(11, 18)))
        XCTAssertEqual(stellen(e, .datum), ["Schlusstag 18.11.2026"])
        // Ohne Schlusstag gilt die Valuta, wieder nicht der Brief.
        let ohne = entwurf(kauf.replacingOccurrences(of: "\nSchlusstag 18.11.2026", with: ""))
        XCTAssertEqual(stellen(ohne, .datum), ["Valuta 20.11.2026"])
        // Der Tag steht erst in der nächsten Zeile.
        let versetzt = entwurf(kauf.replacingOccurrences(of: "Schlusstag 18.11.2026", with: "Schlusstag\n18.11.2026"))
        XCTAssertEqual(stellen(versetzt, .datum), ["18.11.2026"])
        XCTAssertEqual(versetzt.datum, e.datum)
    }

    // C1: Nennt der Beleg nur „Datum“ und noch einen anderen Tag, wird nachgefragt.
    func testUnlabelledDateAmongSeveralAsksBack() {
        let text = "Wertpapierabrechnung Kauf\nDatum 19.11.2026\nISIN IE00BK5BQT80\nStück 5\nKurs EUR 126,10\nKurswert EUR 630,50\nAusmachender Betrag EUR 630,50\nAuftrag vom 17.11.2026"
        let e = entwurf(text)
        XCTAssertEqual(e.offenePruefung, [.datum])
        // Seit Runde 12 steht ein unsicherer Tag nicht mehr im Feld, sondern daneben: Er war öfter falsch als richtig.
        XCTAssertTrue(e.istLeer(.datum))
        XCTAssertNotNil(e.andererTag)
        XCTAssertEqual(stellen(e, .datum), ["Datum 19.11.2026"])
        XCTAssertTrue(entwurf(text.replacingOccurrences(of: "\nAuftrag vom 17.11.2026", with: "")).offenePruefung.isEmpty)
    }

    // C1: Gebühren und Steuern sind Summen. Markiert sind genau die Zeilen, aus denen sie entstehen, nie die Berechnungsgrundlage.
    func testMarkerShowsEveryLineOfASum() {
        let e = entwurf(kauf)
        XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 6.40, accuracy: 0.001)
        XCTAssertEqual(stellen(e, .gebuehren), ["Provision EUR 4,90", "Börsengebühr EUR 1,50"])
        let dividende = entwurf("""
        Dividendengutschrift
        Datum 12.05.2026
        Allianz SE
        ISIN DE0008404005
        Stück 15
        Zahltag 11.05.2026
        Bruttobetrag EUR 231,00
        Berechnungsgrundlage für die Kapitalertragsteuer EUR 231,00
        Kapitalertragsteuer 25 % EUR 57,75
        Solidaritätszuschlag 5,5 % EUR 3,17
        Ausmachender Betrag EUR 170,08
        """)
        XCTAssertEqual(dividende.zahl(.steuern) ?? 0, 60.92, accuracy: 0.001)
        XCTAssertEqual(stellen(dividende, .steuern), ["Kapitalertragsteuer 25 % EUR 57,75", "Solidaritätszuschlag 5,5 % EUR 3,17"])
        XCTAssertEqual(stellen(dividende, .betrag), ["Bruttobetrag EUR 231,00"], "derselbe Betrag steht auch in der Berechnungsgrundlage")
        XCTAssertEqual(stellen(dividende, .datum), ["Zahltag 11.05.2026"])
    }

    // C1: Steht dieselbe Zahl in mehreren Zeilen, zählt die, die gelesen wurde. Errechnetes hat keine Stelle.
    func testSameAmountInSeveralLinesAndComputedValues() {
        let gleich = entwurf("Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nLimit EUR 100,00\nSchlusstag 18.11.2026\nStück 1\nKurs EUR 100,00\nKurswert EUR 100,00\nAusmachender Betrag EUR 100,00")
        XCTAssertEqual(stellen(gleich, .kurs), ["Kurs EUR 100,00"])
        XCTAssertEqual(stellen(gleich, .betrag), ["Kurswert EUR 100,00"])
        XCTAssertEqual(stellen(gleich, .stueck), ["Stück 1"])
        let errechnet = entwurf("Wertpapierabrechnung Kauf\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück 2\nKurs EUR 100,00\nAusmachender Betrag EUR 200,00")
        XCTAssertEqual(errechnet.zahl(.betrag), 200)
        XCTAssertFalse(errechnet.unsicher.contains(.betrag), "2 × 100 ergibt den ausmachenden Betrag")
        XCTAssertTrue(stellen(errechnet, .betrag).isEmpty, "der Kurswert ist gerechnet, nicht gelesen")
        // Von Hand gibt es nie eine Stelle, und nach einer Änderung verbindet kein Band mehr.
        XCTAssertTrue(Entwurf(quelle: .hand).belegStellen(.betrag).isEmpty)
        var geaendert = gleich
        XCTAssertTrue(geaendert.wieGelesen(.betrag))
        geaendert.setze(.betrag, "101")
        XCTAssertFalse(geaendert.wieGelesen(.betrag))
    }

    // C1: Auch das Blatt „Aus welchem Beleg“ markiert die Zeile, die der Leser nennt, und sonst keine.
    func testSavedSlipMarksTheRightLine() {
        let gleich = ["Stück 1", "Kurs EUR 100,00", "Kurswert EUR 100,00", "Ausmachender Betrag EUR 100,00"]
        XCTAssertEqual(Herkunft.index(von: 100, in: gleich), 2)
        XCTAssertEqual(Herkunft.index(von: 100, feld: .kurs, in: gleich), 1)
        XCTAssertEqual(Herkunft.index(von: 100, feld: nil, in: gleich), 3)
        let zwei = ["Kurswert EUR 1.100,00", "Provision EUR 4,90", "Börsengebühr EUR 1,50", "Ausmachender Betrag EUR 1.106,40"]
        XCTAssertNil(Herkunft.index(von: 6.40, in: zwei), "die Summe steht in keiner Zeile")
        XCTAssertEqual(Herkunft.index(von: 4.90, in: zwei), 1)
        XCTAssertNil(Herkunft.index(von: 999, in: zwei), "kein Marker statt eines falschen")
        // Umgerechnet: Die Zahl selbst steht nicht da, ihre Zeile kennt der Leser trotzdem.
        XCTAssertEqual(Herkunft.index(von: 20, in: ["Bruttobetrag USD 25,00", "Devisenkurs EUR/USD 1,2500", "Ausmachender Betrag EUR 17,00"]), 0)
    }

    // C1: Bei PDFs kommt der Wert aus dem eingebetteten Text, die Lage aus der Texterkennung. Nur wo beide dasselbe nennen, gibt es einen Marker.
    func testEmbeddedTextNeedsTheSameValueOnThePage() {
        let eingebettet = kauf.replacingOccurrences(of: "Kurswert EUR 630,50", with: "Kurswert\nEUR 630,50")
        let e = entwurf(kauf, eingebettet: eingebettet)
        XCTAssertEqual(stellen(e, .betrag), ["Kurswert EUR 630,50"])
        XCTAssertEqual(stellen(e, .gebuehren).count, 2)
        let verlesen = entwurf(kauf.replacingOccurrences(of: "Kurswert EUR 630,50", with: "Kurswert EUR 680,50"), eingebettet: eingebettet)
        XCTAssertEqual(verlesen.zahl(.betrag), 630.50)
        XCTAssertTrue(stellen(verlesen, .betrag).isEmpty, "auf der Seite wurde etwas anderes erkannt")
        XCTAssertEqual(stellen(verlesen, .kurs), ["Kurs EUR 126,10"])
    }

    // C1, D1: Alle Zeilen einer Summe liegen im Fenster, und das Band läuft ohne Lücke von dort in die Zeile des Blatts.
    func testBandRunsWithoutGapFromSlipToField() throws {
        let seite = CGSize(width: 660, height: 1100), fenster = CGSize(width: 321, height: 140)
        let zeilen = (0..<12).map { CGRect(x: 60, y: 190 + CGFloat($0) * 48, width: 540, height: 33) }
        let lage = Ausschnittlage.rechne(seite: seite, text: zeilen.reduce(zeilen[0]) { $0.union($1) }, zeile: zeilen[8], weitere: [zeilen[9]], alle: zeilen,
                                         fenster: fenster, bisRand: true)
        XCTAssertEqual(lage.alleMarker.count, 2)
        for m in lage.alleMarker {
            XCTAssertGreaterThan(m.maxX, fenster.width, "bis an den Rand")
            XCTAssertGreaterThanOrEqual(m.minY, 0)
            XCTAssertLessThanOrEqual(m.maxY, fenster.height)
        }
        let erste = try XCTUnwrap(lage.alleMarker.first), zweite = lage.alleMarker[1]
        let oben = BandAbgang(zeile: erste, weitere: [zweite], rand: 321, ende: 152).path(in: .zero)
        XCTAssertTrue(oben.contains(CGPoint(x: 325, y: erste.midY)))
        XCTAssertTrue(oben.contains(CGPoint(x: 325, y: zweite.midY)))
        // Zwischen Fenster (140) und Blatt (156) überdecken sich beide Teile.
        let unten = BandAnkunft(zeile: CGRect(x: 10, y: 200, width: 301, height: 24), rand: 321).path(in: .zero)
        for y in stride(from: erste.midY + 12, through: 356, by: 2) {
            XCTAssertTrue(oben.contains(CGPoint(x: 346, y: y)) || unten.contains(CGPoint(x: 346, y: y - 156)), "\(y)")
        }
        XCTAssertTrue(unten.contains(CGPoint(x: 330, y: 212)))
        XCTAssertTrue(unten.contains(CGPoint(x: 60, y: 212)))
        XCTAssertFalse(unten.contains(CGPoint(x: 325, y: 100)), "neben dem Blatt bleibt Luft")
        XCTAssertLessThanOrEqual(max(oben.boundingRect.maxX, unten.boundingRect.maxX), 353.01)
    }

    // D3: Bei größter Schrift ist eine Zeile auf dem Bild groß genug und der Wert im Fenster.
    func testLargestTypeEnlargesTheSlip() {
        let fenster = CGSize(width: 353, height: 112)
        for (breite, spalte) in [(660.0, 540.0), (1500, 1300)] {
            let zeile = CGRect(x: 60, y: 400, width: spalte, height: 33)
            let lage = Ausschnittlage.rechne(seite: CGSize(width: breite, height: breite * 1.5), text: zeile.insetBy(dx: 0, dy: -200), zeile: zeile, alle: [zeile],
                                             fenster: fenster, mindestens: 20.5)
            let faktor = lage.seite.width / breite
            XCTAssertGreaterThanOrEqual(33 * faktor, 20.4)
            let ende = lage.seite.minX + zeile.maxX * faktor
            XCTAssertLessThanOrEqual(ende, fenster.width)
            XCTAssertGreaterThan(ende, fenster.width - 40, "das Ende der Zeile mit dem Wert ist zu sehen")
        }
    }

    // D2: Aus Kurswert und Stückzahl ergibt sich der Kurs; angeboten wird er nur, wenn die Rechnung auf den Cent aufgeht.
    func testMissingPriceIsOfferedFromTheAmount() {
        var e = entwurf(kauf.replacingOccurrences(of: "Kurs EUR 126,10", with: "Kurs"))
        XCTAssertEqual(e.offenePruefung, [.kurs])
        XCTAssertTrue(e.istLeer(.kurs))
        XCTAssertEqual(e.kursVorschlag ?? 0, 126.10, accuracy: 0.000_01)
        XCTAssertEqual(e.wasFehlt, T("capture.needed", T("field.price")))
        e.setze(.kurs, 126.10.feld(2...4))
        XCTAssertNil(e.kursVorschlag)
        XCTAssertNil(e.wasFehlt)
        XCTAssertEqual(e.rechenprobe?.passt, true)
        XCTAssertNil(entwurf(kauf).kursVorschlag)
    }

    // D4: Von Hand sind genau Kennung, Stück und Tag nötig; der Kurswert ergibt sich als Rechnung.
    func testHandEntryAsksOnlyForWhatIsNeeded() {
        var e = Entwurf(quelle: .hand)
        XCTAssertNil(e.datum, "kein heutiges Datum als Vorgabe")
        XCTAssertFalse(e.begonnen)
        XCTAssertNil(e.rechenprobe)
        XCTAssertEqual(e.hauptfelder.filter { $0 != .datum && e.fehlend.contains($0) }, [.isin, .stueck])
        e.setze(.stueck, "5")
        XCTAssertTrue(e.begonnen)
        e.setze(.kurs, 126.10.feld())
        XCTAssertEqual(e.rechenprobe?.text, 5.0.eingabe + " × " + 126.10.kursGenau + " = " + 630.50.geldImmer)
        XCTAssertEqual(e.buchung.betrag, 630.50, accuracy: 0.001)
        e.setze(.isin, isin)
        XCTAssertFalse(e.kannSpeichern)
        e.waehle(datum: tag(11, 18))
        XCTAssertTrue(e.kannSpeichern)
        // Beim Korrigieren steht der gespeicherte Kurswert im Blatt.
        let b = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 5, kurs: 100, betrag: 500.01, quelle: .dokument)
        XCTAssertTrue(Entwurf(buchung: b, papierArt: .etf).hauptfelder.contains(.betrag))
    }

    // C3: Aus „1.234,50“ werden nur die Nachkommastellen gelöscht: Es bleiben 1234, bei jeder Sprache der App und jeder Region.
    func testDeletingDecimalsKeepsTheThousands() {
        for app in AppSprache.supported + ["de_CH", "de_AT", "en_IE"] {
            for region in ["de_DE", "de_CH", "en_US", "fr_FR", "de_AT"] {
                let ort = Locale(identifier: app), tastatur = Locale(identifier: region), komma = ort.decimalSeparator ?? ","
                let vorgabe = 1234.5.feld(locale: ort)
                // So steht der Text beim Bearbeiten da, und so bliebe er mit Tausenderzeichen: Beides gibt 1234.
                for text in [Eingabe.ungruppiert(vorgabe, locale: ort), vorgabe] {
                    let rest = String(text.components(separatedBy: komma)[0])
                    XCTAssertEqual(Eingabe.zahl(rest, stellen: 2, locale: ort, tastatur: tastatur), 1234, "\(app) \(region) \(rest)")
                }
                let offen = Eingabe.ungruppiert(vorgabe, locale: ort)
                XCTAssertEqual(offen, "1234" + komma + "50", "\(app)")
                XCTAssertEqual(Eingabe.zahl(offen, stellen: 2, locale: ort, tastatur: tastatur), 1234.5)
            }
        }
        XCTAssertEqual(Eingabe.ungruppiert("1.000", locale: Locale(identifier: "de")), "1000")
        XCTAssertEqual(Eingabe.ungruppiert("", locale: Locale(identifier: "de")), "")
        for feld in [PruefFeld.betrag, .gebuehren, .steuern, .quellensteuer] { XCTAssertEqual(feld.stellen, 2, feld.rawValue) }
        XCTAssertEqual(PruefFeld.kurs.stellen, 8)
    }

    // C3: Schreiben App und Tastatur verschieden, ist „1.234“ bei Stück und Kurs nicht eindeutig: Es wird gefragt, nicht geraten.
    func testAmbiguousNumberIsAskedNotGuessed() {
        func deutungen(_ text: String, _ app: String, _ region: String, stellen: Int = 8) -> [Double] {
            Eingabe.deutungen(text, stellen: stellen, locale: Locale(identifier: app), tastatur: Locale(identifier: region))
        }
        XCTAssertEqual(deutungen("1.234", "de", "de_CH"), [1234, 1.234])
        XCTAssertEqual(deutungen("10,125", "en", "de_DE"), [10125, 10.125])
        for (text, app, region) in [("1.234", "de", "de_DE"), ("1,234", "de", "de_CH"), ("1.23", "de", "de_CH"), ("0.587", "de", "de_CH"), ("1234", "de", "de_CH"),
                                    ("1.234,5", "de", "de_CH"), ("", "de", "de_CH"), ("1.234", "de_CH", "de_CH")] {
            XCTAssertTrue(deutungen(text, app, region).isEmpty, "\(text) \(app) \(region)")
        }
        XCTAssertTrue(deutungen("1.234", "de", "de_CH", stellen: 2).isEmpty, "Geldbeträge haben keine drei Nachkommastellen")
        // Die Antwort ist danach eindeutig.
        for wert in [1234, 1.234] {
            let text = wert.genau(locale: Locale(identifier: "de"))
            XCTAssertTrue(deutungen(text, "de", "de_CH").isEmpty, text)
            XCTAssertEqual(Eingabe.zahl(text, locale: Locale(identifier: "de"), tastatur: Locale(identifier: "de_CH")), wert)
        }
    }

    // C3: Antippen und wieder verlassen ändert weder Wert noch Bestätigung.
    func testTouchingAFieldChangesNothing() {
        let b = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 12.5, kurs: 1234.567, betrag: 15_432.09, gebuehren: 4.9, quelle: .dokument)
        var e = Entwurf(buchung: b, papierArt: .etf)
        let vorher = e.buchung, text = e.betrag
        for feld in PruefFeld.allCases {
            e.bearbeite(feld, an: true)
            XCTAssertEqual(e.buchung, vorher, feld.rawValue)
            e.bearbeite(feld, an: false)
        }
        XCTAssertEqual(e.betrag, text)
        XCTAssertEqual(e.buchung, vorher)
        XCTAssertTrue(e.bestaetigt.isEmpty)
    }

    // C4: Zwei Käufe am selben Tag, gleiche Stückzahl, anderer Kurs: Jede Zeile nennt ihren eigenen Betrag.
    func testTwoEqualPurchasesOnOneDayKeepTheirAmounts() throws {
        for kurs in [100.0, 110] {
            Verbuchung.speichere(BuchungsDaten(datum: tag(3, 2), art: .kauf, isin: isin, stueck: 5, kurs: kurs, betrag: 5 * kurs), name: "ETF", papierArt: .etf,
                                 quelle: .dokument, darfNeuePosition: true, in: context)
        }
        let alle = try context.fetch(FetchDescriptor<Buchung>())
        let schritte = Rechner.bestandsEntstehung(alle.map(\.daten), isin: isin).schritte
        XCTAssertEqual(schritte.count, 2)
        let betraege = schritte.compactMap { PositionView.buchung(zu: $0, in: alle)?.betrag }
        XCTAssertEqual(betraege.sorted(), [500, 550])
        for schritt in schritte { XCTAssertEqual(PositionView.buchung(zu: schritt, in: alle)?.betrag, schritt.betrag) }
    }

    // C8: Ein geleertes Feld heißt 0; was sich nicht lesen lässt, ändert nichts.
    func testEmptyAmountInSettingsMeansZero() {
        let de = Locale(identifier: "de")
        XCTAssertEqual(DepotEinstellung.betrag(ausFeld: "", locale: de, tastatur: de), 0)
        XCTAssertEqual(DepotEinstellung.betrag(ausFeld: "  ", locale: de, tastatur: de), 0)
        XCTAssertEqual(DepotEinstellung.betrag(ausFeld: "24,50", locale: de, tastatur: de), 24.5)
        XCTAssertEqual(DepotEinstellung.betrag(ausFeld: "1.000", locale: de, tastatur: Locale(identifier: "de_CH")), 1000)
        XCTAssertNil(DepotEinstellung.betrag(ausFeld: "12,3,4", locale: de, tastatur: de))
        XCTAssertNil(DepotEinstellung.betrag(ausFeld: "abc", locale: de, tastatur: de))
        XCTAssertTrue(DepotEinstellung.alleKeys.contains("core.positiveMoments"))
    }

    // C9: Ist die Art nicht zu lesen und wird „Steuer“ oder „Gebühr“ gewählt, sperren Stück, Kurs und Kennung das Speichern nicht mehr.
    func testChosenKindDecidesWhatMustBeChecked() {
        let text = "Mitteilung\nMuster Bank\nSchlusstag 18.11.2026"
        for art in [BuchungsArt.steuer, .gebuehr] {
            var e = entwurf(text)
            XCTAssertTrue(e.istLeer(.art), "keine Art behaupten")
            XCTAssertTrue(e.offenePruefung.contains(.stueck))
            e.waehle(art: art)
            XCTAssertFalse(e.istLeer(.art))
            XCTAssertEqual(e.offenePruefung, [.betrag], art.rawValue)
            e.setze(.betrag, "12,50")
            e.setze(.name, "Depotgebühr")
            XCTAssertTrue(e.offenePruefung.isEmpty)
            XCTAssertTrue(e.kannSpeichern, "\(art): \(e.fehlend)")
            let alle = e.unsichereFelder + e.hauptfelder + e.weitereFelder
            XCTAssertEqual(alle.count, Set(alle).count)
        }
        // Bei einer Ausschüttung gilt danach der Bruttobetrag, der schon auf dem Beleg steht.
        var brutto = entwurf("Mitteilung\nAllianz SE\nISIN DE0008404005\nStück 15\nZahltag 11.05.2026\nBruttobetrag EUR 231,00")
        XCTAssertTrue(brutto.istLeer(.betrag))
        brutto.waehle(art: .ausschuettung)
        XCTAssertEqual(brutto.zahl(.betrag), 231)
        XCTAssertEqual(stellen(brutto, .betrag), ["Bruttobetrag EUR 231,00"])
        XCTAssertEqual(brutto.offenePruefung, [.stueck, .betrag, .gebuehren, .steuern, .quellensteuer], "weder Summe noch Betrag je Stück: Nichts beweist sich")
    }

    // C9: Was mitgerechnet wird, steht auch zum Prüfen da: Quellensteuer eines Verkaufs. Was nicht zur Art gehört, wird nicht gebucht.
    func testWithholdingTaxOfASaleIsShownAndHiddenFieldsAreNotBooked() {
        var e = entwurf("Wertpapierabrechnung Verkauf\nMuster Inc.\nISIN US0378331005\nSchlusstag 18.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\nProvision EUR 5,00\nQuellensteuer EUR 15,00\nAusmachender Betrag EUR 980,00")
        XCTAssertTrue(e.hauptfelder.contains(.quellensteuer))
        XCTAssertEqual(e.buchung.quellensteuer, 15)
        XCTAssertEqual(stellen(e, .quellensteuer), ["Quellensteuer EUR 15,00"])
        e.waehle(art: .gebuehr)
        XCTAssertEqual([e.buchung.gebuehren, e.buchung.quellensteuer, e.buchung.stueck], [0, 0, 0], "sonst zählte die Gebühr doppelt")
        XCTAssertFalse(entwurf(kauf).hauptfelder.contains(.quellensteuer))
        // Früher gespeicherte Buchungen behalten beim Korrigieren jede Angabe und zeigen sie.
        let alt = Buchung(datum: tag(1, 5), art: .gebuehr, isin: isin, name: "ETF", stueck: 3, kurs: 0, betrag: 12, gebuehren: 1, quelle: .dokument)
        let korrektur = Entwurf(buchung: alt, papierArt: .etf)
        XCTAssertEqual(korrektur.buchung.stueck, 3)
        XCTAssertEqual(korrektur.buchung.gebuehren, 1)
        XCTAssertTrue(Set(korrektur.hauptfelder).isSuperset(of: [.stueck, .gebuehren]))
    }

    // C7: Der Grund für Datei-Zeitstempel steht in der App.
    func testPrivacyManifestNamesFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let gruende = (plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]] ?? []).reduce(into: [String: [String]]()) { liste, eintrag in
            if let art = eintrag["NSPrivacyAccessedAPIType"] as? String { liste[art] = eintrag["NSPrivacyAccessedAPITypeReasons"] as? [String] }
        }
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
    }

    // D5: Jede Zeile trägt die Farbe ihres Balkenstücks, alle ab der sechsten die des gemeinsamen.
    func testRowsShareTheColourOfTheirBarPiece() {
        let teile = DepotView.teile([8, 7, 6, 5, 4, 3, 2])
        for rang in 0..<7 { XCTAssertEqual(DepotView.farbe(rang), teile[min(rang, 5)].farbe, "\(rang)") }
        XCTAssertEqual(Set((0..<6).map { DepotView.farbe($0) }).count, 6)
    }

    // „+ 5 titres“ statt „Quantité : + 5“, und die Einzahl, wo die Sprache eine hat.
    func testPiecesReadLikeASentence() {
        XCTAssertEqual(Stueckzahl.text(-5, vorzeichen: "− "), T("position.pieces", "− " + 5.0.eingabe))
        XCTAssertEqual(Stueckzahl.text(1), T("position.piece", 1.0.eingabe))
        XCTAssertEqual(Stueckzahl.text(1.5, sprache: "fr"), T("position.piece", 1.5.eingabe))
        XCTAssertEqual("stan na 18.12.2026".satzanfang, "Stan na 18.12.2026")
        XCTAssertEqual("".satzanfang, "")
    }

    func testZoomOfTheWholeSlipStaysInRange() {
        XCTAssertEqual([0.2, 1, 2.5, 9].map { GanzerBeleg.begrenzt($0) }, [1, 1, 2.5, 4])
    }
}

// MARK: Runde 9

@MainActor
final class RundeNeunTests: XCTestCase {
    private let isin = "IE00BK5BQT80"

    private func tag(_ monat: Int, _ t: Int, jahr: Int = 2026) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    /// Gelesen wird am 15.01.2027, damit kein Tag dieser Belege in der Zukunft liegt.
    private func lies(_ text: String) -> Entwurf { Entwurf(erkannt: DokumentLeser.parse(text: text, heim: "EUR", heute: tag(1, 15, jahr: 2027)), quelltext: text) }

    private func istTag(_ e: Entwurf, _ soll: Date) -> Bool { e.datum.map { DokumentLeser.kalender.isDate($0, inSameDayAs: soll) } ?? false }

    /// Verkauf mit frei wählbaren Tageszeilen und Gebühren.
    private func verkauf(_ tage: String, _ gebuehren: String = "Provision EUR 5,00", ende: String = "995,00") -> String {
        "Wertpapierabrechnung Verkauf\nSiemens AG\nISIN DE0007236101\n" + tage + "\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\n" + gebuehren
            + "\nAusmachender Betrag EUR " + ende
    }

    private func kauf(_ gebuehren: String, ende: String?) -> String {
        "Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\n" + gebuehren
            + (ende.map { "\nAusmachender Betrag EUR " + $0 } ?? "")
    }

    // F-D1: „Ausführungstag“ ist der Handelstag. Verkauft am 30.12., Geld am 4.1.: Der Verkauf zählt ins alte Jahr.
    func testExecutionDayIsTheTradeDayAcrossNewYear() {
        for wort in ["Ausführungstag / -zeit 30.12.2026 14:05", "Ausführungsdatum: 30.12.2026", "Ausführung am 30.12.2026", "Handelsdatum 30.12.2026", "Ausführungstag\n30.12.2026"] {
            for text in [verkauf(wort + "\nValuta 04.01.2027"), verkauf("Valuta 04.01.2027\n" + wort)] {
                let e = lies(text)
                XCTAssertTrue(istTag(e, tag(12, 30)), text)
                XCTAssertTrue(e.offenePruefung.isEmpty, text)
                XCTAssertTrue(DokumentLeser.belegZeilen(text, isin: "DE0007236101").contains { $0.lowercased().contains("30.12.2026") }, text)
                let alt = BuchungsDaten(datum: tag(1, 5), art: .kauf, isin: "DE0007236101", stueck: 10, kurs: 80, betrag: 800)
                func verbraucht(_ jahr: Int) -> Double { Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: [alt, e.buchung], jahr: jahr, calendar: DokumentLeser.kalender).verbraucht }
                XCTAssertEqual(verbraucht(2026), 195, accuracy: 0.001)
                XCTAssertEqual(verbraucht(2027), 0)
            }
        }
        // „Ausführung Ihres Auftrags vom“ nennt den Auftrag, nicht den Handelstag.
        XCTAssertTrue(lies(verkauf("Ausführung Ihres Auftrags vom 28.12.2026")).offenePruefung.contains(.datum))
    }

    // F-D1: Nur Valuta, ein Nebentag oder eine unbekannte Bezeichnung: Bei Kauf und Verkauf wird immer gefragt.
    func testOtherDaysAreAlwaysAsked() {
        for tage in ["Valuta 04.01.2027", "Geschäftsabschluss 30.12.2026\nValuta 04.01.2027", "Wertstellung 04.01.2027", "Geschäftsabschluss 30.12.2026",
                     "Buchungsdatum 04.01.2027", "Zahltag 04.01.2027"] {
            var e = lies(verkauf(tage))
            XCTAssertEqual(e.offenePruefung, [.datum], tage)
            XCTAssertTrue(e.tagIstNebentag, tage)
            XCTAssertEqual(e.titel(.datum), T("field.date.trade"))
            e.waehle(datum: tag(12, 29))
            XCTAssertTrue(e.offenePruefung.isEmpty)
            XCTAssertFalse(e.tagIstNebentag)
        }
        // Bei einer Ausschüttung ist die Valuta der Tag, der zählt.
        var dividende = lies("Dividendengutschrift\nAllianz SE\nISIN DE0008404005\nStück 15\nDividende pro Stück EUR 15,40\nEx-Tag 07.05.2026\nValuta 11.05.2026\nBruttobetrag EUR 231,00\nAusmachender Betrag EUR 231,00")
        XCTAssertTrue(istTag(dividende, tag(5, 11)))
        XCTAssertTrue(dividende.offenePruefung.isEmpty)
        XCTAssertEqual(dividende.titel(.datum), T("field.date.pay"))
        // Als Verkauf berichtigt, zählt der Handelstag: fragen.
        dividende.waehle(art: .verkauf)
        XCTAssertTrue(dividende.offenePruefung.contains(.datum))
    }

    // F-D3: Zwei Tage unter zwei Spaltenköpfen oder unbeschriftet nebeneinander: fragen. Jeder mit eigenem Wort davor: eindeutig.
    func testSeveralDaysInOneRowAreAsked() {
        for tage in ["Valuta   Schlusstag\n20.11.2026   18.11.2026", "Schlusstag   Valuta\n18.11.2026   20.11.2026", "Valuta   Schlusstag   20.11.2026   18.11.2026"] {
            XCTAssertEqual(lies(verkauf(tage)).offenePruefung, [.datum], tage)
        }
        for tage in ["Schlusstag 18.11.2026   Valuta 20.11.2026", "Valuta 20.11.2026   Schlusstag 18.11.2026"] {
            let e = lies(verkauf(tage))
            XCTAssertTrue(e.offenePruefung.isEmpty, tage)
            XCTAssertTrue(istTag(e, tag(11, 18)), tage)
        }
    }

    // F-D2: Die Zahl in der nächsten Zeile zählt, dieselbe Gebühr auf zwei Seiten nur einmal.
    func testFeesAreNeitherLostNorDoubled() {
        XCTAssertEqual(lies(kauf("Provision\nEUR 4,90", ende: "1.004,90")).zahl(.gebuehren), 4.90)
        let zweiSeiten = lies(kauf("Provision EUR 4,90\nSeite 2\nProvision 4,90 EUR", ende: "1.004,90"))
        XCTAssertEqual(zweiSeiten.zahl(.gebuehren), 4.90)
        XCTAssertTrue(zweiSeiten.offenePruefung.isEmpty)
        // Zwei echte Gebühren mit gleichem Betrag bleiben zwei, mit und ohne ausmachenden Betrag. Ohne ihn beweist sie nichts, also wird gefragt.
        for ende in ["1.009,80", nil] {
            let e = lies(kauf("Orderentgelt EUR 4,90\nBörsenentgelt EUR 4,90", ende: ende))
            XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 9.80, accuracy: 0.001)
            XCTAssertEqual(e.offenePruefung, ende == nil ? [.gebuehren] : [])
        }
        // Auch gleich benannt, wenn der ausmachende Betrag beide enthält.
        XCTAssertEqual(lies(kauf("Provision EUR 4,90\nProvision EUR 4,90", ende: "1.009,80")).zahl(.gebuehren) ?? 0, 9.80, accuracy: 0.001)
        // Entscheidet nichts, wird gefragt.
        XCTAssertEqual(lies(kauf("Provision EUR 4,90\nProvision EUR 4,90", ende: nil)).offenePruefung, [.gebuehren])
    }

    // F-D2: Geht die Probe nicht auf, bleibt die Gebühr offen, bis die Summe stimmt. Nie still 0.
    func testMissingFeeIsAskedUntilTheSumFits() throws {
        for text in [kauf("Provision", ende: "1.004,90"), kauf("Umschreibekosten EUR 4,90", ende: "1.004,90")] {
            var e = lies(text)
            XCTAssertEqual(e.offenePruefung, [.gebuehren])
            XCTAssertTrue(e.istLeer(.gebuehren))
            XCTAssertEqual(e.abgleich, DokumentLeser.Abgleich(gerechnet: 1000, beleg: 1004.90, passt: false))
            let v = try XCTUnwrap(e.vorschlag(.gebuehren))
            XCTAssertEqual(v.wert, 4.90, accuracy: 0.001)
            XCTAssertEqual(v.rechnung, "\((1004.90).geldImmer) − \((1000.0).geldImmer)")
            e.setze(.gebuehren, v.wert.feld())
            XCTAssertTrue(e.offenePruefung.isEmpty)
            XCTAssertEqual(e.abgleich?.passt, true)
        }
        XCTAssertEqual(lies(kauf("Provision", ende: nil)).offenePruefung, [.gebuehren], "Gebühr genannt, aber keine Zahl")
        XCTAssertTrue(lies(kauf("Provision", ende: "1.000,00")).offenePruefung.isEmpty, "der ausmachende Betrag belegt: keine Gebühr")
        // Beim Verkauf können Gebühr oder Steuer fehlen; sobald die Summe aufgeht, ist beides erledigt.
        var v = lies(verkauf("Schlusstag 18.11.2026", "Abgeltung EUR 26,38", ende: "973,62"))
        XCTAssertEqual(v.offenePruefung, [.gebuehren, .steuern])
        v.setze(.steuern, 26.38.feld())
        XCTAssertTrue(v.offenePruefung.isEmpty)
        // Umgerechnet um Cents daneben: Es gilt der abgebuchte Betrag.
        let usd = DokumentLeser.parse(text: "Wertpapierabrechnung Kauf\nISIN US0378331005\nSchlusstag 14.05.2026\nStück 10\nKurs USD 100,00\nKurswert USD 1.000,00\nProvision USD 10,00\n"
            + "Devisenkurs EUR/USD 1,0850\nAusmachender Betrag EUR 930,90", heim: "EUR")
        XCTAssertTrue(usd.summeBelegt)
        XCTAssertEqual((usd.kurswert ?? 0) + (usd.gebuehren ?? 0), 930.90, accuracy: 0.001)
    }

    // F-D5: Beim Korrigieren sagt die App, wenn Stück × Kurs nicht zum Kurswert passt, und sperrt nicht.
    func testCorrectionNamesAMismatchWithoutBlocking() {
        let b = Buchung(datum: tag(1, 5), art: .kauf, isin: isin, name: "ETF", stueck: 5, kurs: 100, betrag: 500, quelle: .dokument)
        var e = Entwurf(buchung: b, papierArt: .etf)
        XCTAssertEqual(e.rechenprobe?.passt, true)
        e.setze(.stueck, "6")
        XCTAssertEqual(e.rechenprobe?.passt, false)
        XCTAssertEqual(e.rechenprobe?.text, T("check.math.entered", 600.0.geldImmer, 500.0.geldImmer))
        XCTAssertTrue(e.kannSpeichern)
        XCTAssertTrue(e.offenePruefung.isEmpty)
    }

    // Boerse-D1: Der Betrag aus der Liste ist im Blatt genau einmal markiert und das Ergebnis der letzten Rechenzeile.
    func testSheetMarksTheTappedAmountAndTheSumEndsThere() throws {
        func gelesen(_ text: String) throws -> (Buchung, Herkunft) {
            let e = lies(text), d = e.buchung
            let b = Buchung(datum: d.datum, art: d.art, isin: d.isin, name: e.name, stueck: d.stueck, kurs: d.kurs, betrag: d.betrag, gebuehren: d.gebuehren,
                            steuern: d.steuern, quellensteuer: d.quellensteuer, quelle: .dokument)
            b.belegZeilen = e.belegZeilen
            let h = Herkunft.von(b)
            XCTAssertEqual(h.zeilen.indices.filter { h.istMarkiert($0) }.count, 1, text)
            return (b, h)
        }
        func zeile(_ h: Herkunft) -> String { h.markiert.map { h.zeilen[$0].links + " " + h.zeilen[$0].rechts } ?? "" }
        var (b, h) = try gelesen(kauf("Provision EUR 4,90", ende: "1.004,90 zu Lasten Konto 1234567890"))
        XCTAssertEqual(zeile(h), "Ausmachender Betrag EUR 1.004,90", "die Kontonummer wird nie gespeichert")
        XCTAssertEqual(h.rechnungen, ["\((10.0).eingabe) × \((100.0).geld) = \((1000.0).geld)", "\((1000.0).geld) + \((4.90).geld) = \((1004.90).geld)"])
        XCTAssertEqual(Depotblatt.ausmachend(b), 1004.90, accuracy: 0.001)
        // Ohne Abzüge nur eine Zeile.
        (b, h) = try gelesen(kauf("", ende: "1.000,00"))
        XCTAssertEqual(h.rechnungen.count, 1)
        XCTAssertEqual(zeile(h), "Ausmachender Betrag EUR 1.000,00")
        // Verkauf mit Steuer und Verkauf mit Steuergutschrift.
        (b, h) = try gelesen(verkauf("Schlusstag 18.11.2026", "Provision EUR 5,00\nKapitalertragsteuer EUR 25,00\nSolidaritätszuschlag EUR 1,38", ende: "968,62"))
        XCTAssertEqual(zeile(h), "Ausmachender Betrag EUR 968,62")
        XCTAssertEqual(h.rechnungen.last, "\((1000.0).geld) − \((5.0).geld) − \((26.38).geld) = \((968.62).geld)")
        (b, h) = try gelesen(DemoDaten.gutschriftText)
        XCTAssertEqual(zeile(h), "Zu Ihren Gunsten EUR 1.531,25")
        XCTAssertEqual(h.rechnungen.last, "\((1500.0).geld) − \((10.0).geld) + \((41.25).geld) = \((1531.25).geld)")
        // Ausschüttung mit Steuer.
        (b, h) = try gelesen("Dividendengutschrift\nAllianz SE\nISIN DE0008404005\nStück 15\nDividende pro Stück 15,40 EUR\nZahltag 11.05.2026\nBruttobetrag EUR 231,00\n"
            + "Kapitalertragsteuer EUR 57,75\nSolidaritätszuschlag EUR 3,17\nAusmachender Betrag EUR 170,08")
        XCTAssertEqual(zeile(h), "Ausmachender Betrag EUR 170,08")
        XCTAssertEqual(h.rechnungen, ["\((15.0).eingabe) × \((15.40).geld) = \((231.0).geld)", "\((231.0).geld) − \((60.92).geld) = \((170.08).geld)"])
        // Fremdwährung: Stück × Kurs steht so nicht auf dem Beleg, die Summe in Heimatwährung geht auf.
        (b, h) = try gelesen("Wertpapierabrechnung Kauf\nISIN US0378331005\nSchlusstag 14.05.2026\nStück 10\nKurs USD 100,00\nKurswert USD 1.000,00\nProvision USD 10,00\n"
            + "Devisenkurs EUR/USD 1,2500\nAusmachender Betrag EUR 808,00")
        XCTAssertEqual(zeile(h), "Ausmachender Betrag EUR 808,00")
        XCTAssertEqual(h.rechnungen, ["\((800.0).geld) + \((8.0).geld) = \((808.0).geld)"])
        XCTAssertEqual(b.betrag, 800, accuracy: 0.001)
        // Geht es nicht auf den Cent auf, steht keine Rechnung da.
        XCTAssertTrue(Herkunft.rechnungen(b, wert: 807.99).isEmpty)
        XCTAssertNil(Herkunft.produkt(3, 33.333, 100))
    }

    // Boerse-D1: Eine Gebühr aus zwei Zeilen markiert beide und zählt sie zusammen.
    func testFeeSumMarksBothLines() {
        let b = Buchung(datum: tag(11, 18), art: .kauf, isin: isin, name: "ETF", stueck: 5, kurs: 220, betrag: 1100, gebuehren: 6.40, quelle: .dokument)
        b.belegZeilen = "Kurswert EUR 1.100,00\nProvision EUR 4,90\nBörsengebühr EUR 1,50\nAusmachender Betrag EUR 1.106,40"
        let h = Herkunft.von(b, wert: 6.40, feld: .gebuehren)
        XCTAssertEqual(h.zeilen.indices.filter { h.istMarkiert($0) }, [1, 2])
        XCTAssertEqual(h.rechnungen, ["\((4.90).geld) + \((1.50).geld) = \((6.40).geld)"])
    }

    // „Netto erhalten“ ist, was ankam: Auch eine Gebühr auf die Dividende geht ab, in der Liste wie in der Summe.
    func testPayoutNetIncludesFees() {
        let g = BuchungsDaten(datum: tag(5, 11), art: .ausschuettung, isin: isin, betrag: 100, gebuehren: 5, steuern: 25)
        XCTAssertEqual(Rechner.netto(g), 70, accuracy: 0.001)
        XCTAssertEqual(Rechner.ausschuettungsJahr([g], jahr: 2026, calendar: DokumentLeser.kalender).netto, 70, accuracy: 0.001)
    }

    // Boerse-D2: Das Band der Begrüßung läuft ohne Lücke von der Gebühr außen hinunter bis unter die Frage.
    func testWelcomeBandHasNoGap() {
        let band = Belegband(oben: (190, 212), senkrecht: (339, 353), unten: (290, 304), links: 10, linksUnten: -5, aussen: 20, innen: 6).path(in: CGRect(x: 0, y: 0, width: 353, height: 320))
        for x in stride(from: 14.0, through: 330, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: 201)), "oben \(x)") }
        for y in stride(from: 214.0, through: 284, by: 5) { XCTAssertTrue(band.contains(CGPoint(x: 346, y: y)), "rechts \(y)") }
        for x in stride(from: 0.0, through: 340, by: 6) { XCTAssertTrue(band.contains(CGPoint(x: x, y: 297)), "unten \(x)") }
        XCTAssertFalse(band.contains(CGPoint(x: 100, y: 250)))
        XCTAssertLessThanOrEqual(band.boundingRect.maxX, 353.01)
    }

    // Boerse-D4, D5: Der Vorschlag nennt seine Rechnung, der zweite Betrag sagt, dass er bezahlt ist.
    func testSuggestedPriceAndPaidAmountExplainThemselves() throws {
        let e = lies(kauf("Provision EUR 4,90", ende: "1.004,90").replacingOccurrences(of: "Kurs EUR 100,00", with: "Kurs"))
        let v = try XCTUnwrap(e.vorschlag(.kurs))
        XCTAssertEqual(v.rechnung, "\((1000.0).geldImmer) ÷ \((10.0).eingabe)")
        XCTAssertEqual(v.wert, 100, accuracy: 0.000_1)
        XCTAssertNil(e.vorschlag(.stueck))
        XCTAssertEqual(PositionView.bezahlt(11.30), T("position.paid.sum", 11.30.geld))
        XCTAssertEqual(PositionView.bezahlt(0), T("position.paid.only"))
    }

    // Fehlersuche: Ein Beleg von heute (12 Uhr) zählt auch am Vormittag, der Tag vor genau einem Jahr nicht mehr.
    func testTwelveMonthsCountWholeDays() {
        let heute = tag(6, 15), morgens = heute.addingTimeInterval(-3 * 3600)
        let kauf = BuchungsDaten(datum: heute, art: .kauf, isin: isin, stueck: 1, kurs: 100, betrag: 100, gebuehren: 4.90)
        let kosten = Rechner.kostenImJahr(positionen: [], buchungen: [kauf], depotgebuehr: 0, stichtag: morgens, calendar: DokumentLeser.kalender)
        XCTAssertEqual(kosten.ordergebuehren, 4.90, accuracy: 0.001)
        let gutschrift = BuchungsDaten(datum: heute, art: .ausschuettung, isin: isin, betrag: 30, steuern: 5)
        let zahlen = Rechner.ausschuettungsKennzahlen([gutschrift], positionen: [], stichtag: morgens, calendar: DokumentLeser.kalender)
        XCTAssertEqual(zahlen.letzte12, 30, accuracy: 0.001)
        XCTAssertFalse(AusschuettungenView.ohneAbzug([gutschrift], stichtag: morgens, calendar: DokumentLeser.kalender))
        let vorEinemJahr = DokumentLeser.kalender.date(byAdding: .year, value: -1, to: heute)!
        XCTAssertFalse(Rechner.inLetzten12Monaten(vorEinemJahr, stichtag: morgens, calendar: DokumentLeser.kalender))
        XCTAssertFalse(Rechner.inLetzten12Monaten(tag(6, 16), stichtag: heute, calendar: DokumentLeser.kalender))
    }

    // Fehlersuche: Nach einer Ausbuchung auf null ist der neue Kauf bekannt, es fehlt kein Beleg.
    func testPurchaseAfterWriteOffIsNotMissing() {
        let auszug = BuchungsDaten(datum: tag(1, 5), art: .bestand, isin: isin, stueck: 10)
        let ausbuchung = BuchungsDaten(datum: tag(2, 5), art: .kapitalmassnahme, isin: isin, stueck: 0)
        let kauf = BuchungsDaten(datum: tag(3, 5), art: .kauf, isin: isin, stueck: 5, kurs: 100, betrag: 500)
        let verkauf = BuchungsDaten(datum: tag(4, 5), art: .verkauf, isin: isin, stueck: 5, kurs: 110, betrag: 550)
        XCTAssertTrue(Rechner.fehlendeKaeufe([auszug, ausbuchung, kauf, verkauf]).isEmpty)
    }

    // Fehlersuche: Zweimal „Löschen“ getippt: Der zweite Durchgang liest nichts Gelöschtes und ändert nichts.
    func testDeletingTwiceIsHarmless() throws {
        buche(.kauf, tag(1, 5), 10, 100)
        buche(.kauf, tag(2, 5), 5, 110)
        let zweite = try XCTUnwrap(try buchungen().first { $0.stueck == 5 })
        XCTAssertEqual(Verbuchung.loesche([zweite], in: context).count, 1)
        XCTAssertTrue(Verbuchung.loesche([zweite], in: context).isEmpty)
        XCTAssertEqual(try buchungen().count, 1)
        XCTAssertEqual(try positionen().first?.stueck, 10)
    }

    // Fehlersuche: Ohne Verbindung steht nicht „Kein aktives Abo“ da, nach dem Abbrechen gar nichts.
    func testRestoreSaysWhatHappened() {
        let offen = CoreText.current("paywall.restore.unreachable")
        XCTAssertEqual(ProfilView.wiederherstellText(.unreachable), offen)
        XCTAssertEqual(ProfilView.wiederherstellText(.notFound), T("profile.restore.none"))
        XCTAssertEqual(ProfilView.wiederherstellText(.restored), T("profile.restore.ok"))
        XCTAssertNil(ProfilView.wiederherstellText(.cancelled))
        XCTAssertEqual(Bezahlseite.wiederherstellMeldung(.unreachable)?.text, offen)
        XCTAssertEqual(Bezahlseite.wiederherstellMeldung(.notFound)?.text, T("pay.restore.none.message"))
        XCTAssertNil(Bezahlseite.wiederherstellMeldung(.restored))
        XCTAssertNil(Bezahlseite.wiederherstellMeldung(.cancelled))
    }

    // Fehlersuche: Excel erkennt Umlaute nur mit der Kennung am Dateianfang.
    func testExportFileStartsWithByteOrderMark() {
        let datei = ProfilView.tabellenDatei("Münchener")
        XCTAssertEqual(Array(datei.prefix(3)), [0xEF, 0xBB, 0xBF])
        XCTAssertEqual(String(decoding: datei.dropFirst(3), as: UTF8.self), "Münchener")
    }

    // Ließ sich die Tabelle nicht schreiben, stand da „Noch nichts zu exportieren“.
    func testFailedExportIsNoticed() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let ziel = ordner.appendingPathComponent("Belego.csv")
        XCTAssertNil(ProfilView.schreibe("a;b", nach: ziel))
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        XCTAssertEqual(ProfilView.schreibe("a;b", nach: ziel), ziel)
        XCTAssertEqual(try Data(contentsOf: ziel), ProfilView.tabellenDatei("a;b"))
    }
}

private final class Merker: @unchecked Sendable { var an = false }
