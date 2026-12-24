import XCTest
@testable import Boerse

final class BoerseTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func teile(_ date: Date?) -> DateComponents? {
        date.map { calendar.dateComponents([.year, .month, .day], from: $0) }
    }

    // MARK: Parser

    private let kaufETF = """
    Musterbank AG · Postfach 10 10 10 · 60311 Frankfurt am Main
    Wertpapierabrechnung Kauf
    Depot-Nr. 1234567890
    Schlusstag 15.03.2026   Handelszeit 09:04:12
    Valuta 17.03.2026
    Wertpapier   Vanguard FTSE All-World U.ETF Registered Shares USD Dis.oN
    ISIN IE00BK5BQT80   WKN A2PKXG
    Stück 25   Ausführungskurs 118,42 EUR
    Kurswert EUR 2.960,50
    Provision EUR 4,90
    Fremde Spesen EUR 1,50
    Ausmachender Betrag EUR 2.966,90 zu Lasten Konto 1234567890
    """

    private let dividendeAllianz = """
    Musterbank AG
    Dividendengutschrift
    Allianz SE vink.Namens-Aktien o.N.
    ISIN DE0008404005   WKN 840400
    Stück 15
    Dividende pro Stück 15,40 EUR
    Ex-Tag 07.05.2026   Zahltag 11.05.2026
    Bruttobetrag EUR 231,00
    Kapitalertragsteuer 25,00 % EUR 57,75
    Solidaritätszuschlag 5,50 % EUR 3,17
    Ausmachender Betrag EUR 170,08 zu Gunsten Konto 1234567890
    """

    func testParserReadsETFPurchaseWithFees() {
        let r = DokumentLeser.parse(text: kaufETF)
        XCTAssertEqual(r.art, .kauf)
        XCTAssertEqual(r.isin, "IE00BK5BQT80")
        XCTAssertEqual(r.name, "Vanguard FTSE All-World U.ETF Registered Shares USD Dis.oN")
        XCTAssertEqual(r.stueck, 25)
        XCTAssertEqual(r.kurs ?? 0, 118.42, accuracy: 0.001)
        XCTAssertEqual(r.kurswert ?? 0, 2960.50, accuracy: 0.001)
        XCTAssertEqual(r.gebuehren ?? 0, 6.40, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 2966.90, accuracy: 0.001)
        XCTAssertNil(r.kapitalertragsteuer)
        XCTAssertEqual(r.steuern, 0)
        XCTAssertEqual(r.betrag ?? 0, 2960.50, accuracy: 0.001)
        XCTAssertEqual(r.papierArt, .etf)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 3, day: 15))
    }

    func testParserReadsAllianzDividendWithTaxes() {
        let r = DokumentLeser.parse(text: dividendeAllianz)
        XCTAssertEqual(r.art, .ausschuettung)
        XCTAssertEqual(r.isin, "DE0008404005")
        XCTAssertEqual(r.name, "Allianz SE vink.Namens-Aktien o.N.")
        XCTAssertEqual(r.stueck, 15)
        XCTAssertEqual(r.kurs ?? 0, 15.40, accuracy: 0.001)
        XCTAssertEqual(r.bruttobetrag ?? 0, 231.00, accuracy: 0.001)
        XCTAssertEqual(r.kapitalertragsteuer ?? 0, 57.75, accuracy: 0.001)
        XCTAssertEqual(r.solidaritaetszuschlag ?? 0, 3.17, accuracy: 0.001)
        XCTAssertNil(r.kirchensteuer)
        XCTAssertEqual(r.steuern, 60.92, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 170.08, accuracy: 0.001)
        XCTAssertEqual(r.betrag ?? 0, 231.00, accuracy: 0.001)
        XCTAssertEqual(r.papierArt, .aktie)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 5, day: 11))
    }

    // Freigabetest Beleg-Leser: weitere Belegarten (Neobroker-Sparplan, Österreich, Schweiz). Erfundene Musterbelege.

    private let sparplan = """
    Neobroker Bank GmbH · Musterstraße 1 · 10115 Berlin
    WERTPAPIERABRECHNUNG SPARPLAN
    DATUM 02.12.2026
    Sparplanausführung am 02.12.2026 an der Musterbörse.
    POSITION ANZAHL DURCHSCHNITTSKURS BETRAG
    iShares Core MSCI World USD (Acc) 0,5873 Stk. 102,16 EUR 60,00 EUR
    ISIN: IE00B4L5Y983
    GESAMT -60,00 EUR
    """

    private let kaufOesterreich = """
    Muster Sparkasse AG
    Wertpapier-Abrechnung Kauf
    Depot 123-45678
    Handelstag 04.11.2026 Handelszeit 10:15
    Wertpapier: Erste Group Bank AG Aktien o.N.
    ISIN AT0000652011
    Nominale/Stück 40 Kurs 58,20 EUR
    Kurswert EUR 2.328,00
    Eigene Spesen EUR 12,00
    Fremde Spesen EUR 3,50
    Zu Ihren Lasten EUR 2.343,50
    Valuta 06.11.2026
    """

    private let dividendeOesterreich = """
    Muster Sparkasse AG
    Ertragsgutschrift
    Wertpapier: OMV AG Aktien o.N.
    ISIN AT0000743059
    Stück 50
    Ertrag pro Stück EUR 3,05
    Bruttobetrag EUR 152,50
    KESt 27,5 % EUR 41,94
    Zu Ihren Gunsten EUR 110,56
    Zahltag 09.06.2026
    """

    private let dividendeSchweiz = """
    Musterbank Schweiz AG
    Dividendenauszahlung
    Valor 3886335   ISIN CH0038863350
    Nestlé SA Namenaktien
    Anzahl 600
    Dividende pro Stück CHF 3.05
    Bruttobetrag CHF 1'830.00
    Verrechnungssteuer 35 % CHF 640.50
    Gutschrift CHF 1'189.50
    Valuta 22.04.2026
    """

    func testParserReadsNeobrokerSavingsPlanRow() {
        let r = DokumentLeser.parse(text: sparplan, heim: "EUR")
        XCTAssertEqual(r.art, .kauf)
        XCTAssertEqual(r.isin, "IE00B4L5Y983")
        XCTAssertEqual(r.name, "iShares Core MSCI World USD (Acc)")
        XCTAssertEqual(r.stueck ?? 0, 0.5873, accuracy: 0.00001)
        XCTAssertEqual(r.kurs ?? 0, 102.16, accuracy: 0.001)
        XCTAssertEqual(r.kurswert ?? 0, 60.00, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 60.00, accuracy: 0.001)
        XCTAssertNil(r.gebuehren)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 12, day: 2))
        // Rechenprobe passt (0,5873 × 102,16 ≈ 60,00): nichts muss extra bestätigt werden.
        XCTAssertTrue(Entwurf(erkannt: r, quelltext: sparplan).unsicher.isEmpty)
    }

    func testParserReadsAustrianPurchaseWithOwnAndForeignCharges() {
        let r = DokumentLeser.parse(text: kaufOesterreich)
        XCTAssertEqual(r.art, .kauf)
        XCTAssertEqual(r.isin, "AT0000652011")
        XCTAssertEqual(r.name, "Erste Group Bank AG Aktien o.N.")
        XCTAssertEqual(r.stueck, 40)
        XCTAssertEqual(r.kurs ?? 0, 58.20, accuracy: 0.001)
        XCTAssertEqual(r.kurswert ?? 0, 2328.00, accuracy: 0.001)
        XCTAssertEqual(r.gebuehren ?? 0, 15.50, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 2343.50, accuracy: 0.001)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 11, day: 4))
        XCTAssertTrue(Entwurf(erkannt: r, quelltext: kaufOesterreich).unsicher.isEmpty)
    }

    func testParserReadsAustrianDividendWithKESt() {
        let r = DokumentLeser.parse(text: dividendeOesterreich)
        XCTAssertEqual(r.art, .ausschuettung)
        XCTAssertEqual(r.name, "OMV AG Aktien o.N.")
        XCTAssertEqual(r.stueck, 50)
        XCTAssertEqual(r.kurs ?? 0, 3.05, accuracy: 0.001)
        XCTAssertEqual(r.bruttobetrag ?? 0, 152.50, accuracy: 0.001)
        XCTAssertEqual(r.kapitalertragsteuer ?? 0, 41.94, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 110.56, accuracy: 0.001)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 6, day: 9))
    }

    func testParserReadsSwissDividendWithWithholdingTaxAndApostrophes() {
        let r = DokumentLeser.parse(text: dividendeSchweiz, heim: "CHF")
        XCTAssertEqual(r.art, .ausschuettung)
        XCTAssertEqual(r.isin, "CH0038863350")
        XCTAssertEqual(r.name, "Nestlé SA Namenaktien")
        XCTAssertEqual(r.stueck, 600)
        XCTAssertEqual(r.kurs ?? 0, 3.05, accuracy: 0.001)
        XCTAssertEqual(r.bruttobetrag ?? 0, 1830.00, accuracy: 0.001)
        XCTAssertEqual(r.kapitalertragsteuer ?? 0, 640.50, accuracy: 0.001)
        XCTAssertEqual(r.ausmachenderBetrag ?? 0, 1189.50, accuracy: 0.001)
        XCTAssertEqual(teile(r.datum), DateComponents(year: 2026, month: 4, day: 22))
        XCTAssertEqual(DokumentLeser.zahlen(in: "Bruttobetrag CHF 1'830.00"), [1830.00])
    }

    func testGermanNumbersAndISINCheckDigit() {
        XCTAssertEqual(DokumentLeser.zahl("1.234,56"), 1234.56)
        XCTAssertEqual(DokumentLeser.zahl("0,22"), 0.22)
        XCTAssertEqual(DokumentLeser.zahl("2.960"), 2960)
        XCTAssertEqual(DokumentLeser.zahl("118.42"), 118.42)
        // Eine führende Null trennt nie Tausender. „2.960“ bleibt auf deutschem Belegtext 2960; Schweizer Belege: testSwissSlipReadsThreeDecimals.
        XCTAssertEqual(DokumentLeser.zahl("0.587"), 0.587)
        XCTAssertNil(DokumentLeser.zahl(""))
        for isin in ["IE00BK5BQT80", "IE00B4L5Y983", "DE0008404005", "DE0007236101", "DE0008430026"] {
            XCTAssertTrue(DokumentLeser.istGueltigeISIN(isin), isin)
        }
        XCTAssertFalse(DokumentLeser.istGueltigeISIN("DE0008404006"))
        XCTAssertEqual(DokumentLeser.zahlen(in: "Kapitalertragsteuer 25 % EUR 46,20 am 11.05.2026"), [46.20])
    }

    func testTextPiecesAreJoinedIntoRows() {
        let stuecke = [
            DokumentLeser.TextStueck(rahmen: CGRect(x: 0.6, y: 0.80, width: 0.2, height: 0.02), text: "EUR 2.960,50"),
            DokumentLeser.TextStueck(rahmen: CGRect(x: 0.1, y: 0.805, width: 0.2, height: 0.02), text: "Kurswert"),
            DokumentLeser.TextStueck(rahmen: CGRect(x: 0.1, y: 0.90, width: 0.3, height: 0.02), text: "Wertpapierabrechnung Kauf")
        ]
        XCTAssertEqual(DokumentLeser.zeilenText(stuecke), "Wertpapierabrechnung Kauf\nKurswert   EUR 2.960,50")
    }

    // MARK: Rechner

    private func position(_ isin: String, art: PapierArt, wert: Double, einstand: Double = 0, ter: Double? = nil,
                          land: String? = nil, branche: String? = nil, anbieter: String? = nil) -> PositionsDaten {
        PositionsDaten(isin: isin, name: isin, art: art, stueck: 1, einstand: einstand, kurs: wert, kursStand: date(2026, 12, 1),
                       ter: ter, land: land, branche: branche, anbieter: anbieter)
    }

    func testValueCostAndGain() {
        let depot = [position("A", art: .etf, wert: 6000, einstand: 5000), position("B", art: .aktie, wert: 4000, einstand: 4500)]
        XCTAssertEqual(Rechner.depotwert(depot), 10000)
        XCTAssertEqual(Rechner.einstand(depot), 9500)
        XCTAssertEqual(Rechner.gewinn(depot), 500)
        XCTAssertEqual(Rechner.gewinnProzent(depot) ?? 0, 5.263, accuracy: 0.001)
        XCTAssertNil(Rechner.gewinnProzent([]))
    }

    func testCostsPerYear() {
        let depot = [position("ETF", art: .etf, wert: 10000, ter: 0.20), position("AKTIE", art: .aktie, wert: 5000)]
        let stichtag = date(2026, 12, 14)
        let buchungen = [
            BuchungsDaten(datum: date(2026, 11, 14), art: .kauf, isin: "ETF", stueck: 5, kurs: 100, betrag: 500, gebuehren: 4.90),
            BuchungsDaten(datum: date(2025, 11, 1), art: .kauf, isin: "ETF", stueck: 5, kurs: 90, betrag: 450, gebuehren: 9.90),
            BuchungsDaten(datum: date(2026, 6, 1), art: .gebuehr, isin: "", betrag: 2.50)
        ]
        let kosten = Rechner.kostenImJahr(positionen: depot, buchungen: buchungen, depotgebuehr: 12, stichtag: stichtag, calendar: calendar)
        XCTAssertEqual(kosten.ordergebuehren, 7.40, accuracy: 0.001)
        XCTAssertEqual(kosten.depotgebuehr, 12)
        XCTAssertEqual(kosten.fondskosten, 20, accuracy: 0.001)
        // Laufende Kosten im Jahr ohne Ordergebühren (die stehen getrennt als einmalige Gebühren).
        XCTAssertEqual(kosten.laufend, 32, accuracy: 0.001)
        XCTAssertEqual(kosten.anteil(am: 16000) ?? 0, 0.2, accuracy: 0.0001)
    }

    func testAllowanceGermanyAustriaSwitzerland() {
        let buchungen = [
            BuchungsDaten(datum: date(2026, 5, 11), art: .ausschuettung, isin: "DE0008404005", betrag: 231, steuern: 63.53),
            BuchungsDaten(datum: date(2026, 3, 20), art: .ausschuettung, isin: "IE00BK5BQT80", betrag: 51, steuern: 14.03),
            BuchungsDaten(datum: date(2025, 12, 20), art: .ausschuettung, isin: "IE00BK5BQT80", betrag: 100),
            BuchungsDaten(datum: date(2026, 3, 15), art: .kauf, isin: "IE00BK5BQT80", stueck: 25, kurs: 118.42, betrag: 2960.50)
        ]
        let de = Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: buchungen, jahr: 2026, calendar: calendar)
        XCTAssertEqual(de.grenze, 1000)
        XCTAssertEqual(de.verbraucht, 282, accuracy: 0.001)
        XCTAssertEqual(de.rest ?? 0, 718, accuracy: 0.001)
        XCTAssertEqual(de.anteil ?? 0, 0.282, accuracy: 0.0001)
        XCTAssertEqual(de.zaehlerWert, 282, accuracy: 0.001)
        let gemeinsam = Rechner.freibetrag(land: .de, gemeinsam: true, buchungen: buchungen, jahr: 2026, calendar: calendar)
        XCTAssertEqual(gemeinsam.grenze, 2000)
        XCTAssertEqual(gemeinsam.rest ?? 0, 1718, accuracy: 0.001)
        let at = Rechner.freibetrag(land: .at, gemeinsam: false, buchungen: buchungen, jahr: 2026, calendar: calendar)
        XCTAssertNil(at.grenze)
        XCTAssertEqual(at.einbehalten, 77.56, accuracy: 0.001)
        XCTAssertEqual(at.zaehlerWert, 77.56, accuracy: 0.001)
        let ch = Rechner.freibetrag(land: .ch, gemeinsam: false, buchungen: buchungen, jahr: 2026, calendar: calendar)
        XCTAssertNil(ch.grenze)
        XCTAssertEqual(ch.zaehlerWert, ch.einbehalten)
        let voll = Rechner.freibetrag(land: .de, gemeinsam: false,
                                      buchungen: [BuchungsDaten(datum: date(2026, 1, 5), art: .ausschuettung, isin: "X", betrag: 1500)],
                                      jahr: 2026, calendar: calendar)
        XCTAssertEqual(voll.rest, 0)
        XCTAssertEqual(voll.anteil, 1)
    }

    func testAllowanceCountsRealisedGains() {
        let buchungen = [
            BuchungsDaten(datum: date(2025, 2, 1), art: .kauf, isin: "DE0007164600", stueck: 10, kurs: 100, betrag: 1000, gebuehren: 10),
            BuchungsDaten(datum: date(2025, 8, 1), art: .kauf, isin: "DE0007164600", stueck: 10, kurs: 120, betrag: 1200, gebuehren: 10),
            // Durchschnitt 111 € je Stück; 5 Stück für 150 € = 750 € minus 5 € Gebühr = 745 €, Einstand 555 € → +190 €.
            BuchungsDaten(datum: date(2026, 4, 2), art: .verkauf, isin: "de0007164600", stueck: 5, kurs: 150, betrag: 750, gebuehren: 5),
            // Verlust bei einem anderen Papier: Einstand 500 €, Erlös 440 € → -60 €.
            BuchungsDaten(datum: date(2026, 1, 10), art: .kauf, isin: "X1", stueck: 5, kurs: 100, betrag: 500),
            BuchungsDaten(datum: date(2026, 6, 10), art: .verkauf, isin: "X1", stueck: 5, kurs: 88, betrag: 440),
            // Verkauf ohne erfassten Kauf: zählt nicht.
            BuchungsDaten(datum: date(2026, 6, 11), art: .verkauf, isin: "UNBEKANNT", stueck: 1, kurs: 50, betrag: 50),
            BuchungsDaten(datum: date(2026, 5, 11), art: .ausschuettung, isin: "DE0007164600", betrag: 100)
        ]
        let verkaeufe = Rechner.verkaeufe(buchungen)
        XCTAssertEqual(verkaeufe.count, 2)
        XCTAssertEqual(verkaeufe.first?.ergebnis ?? 0, 190, accuracy: 0.001)
        XCTAssertEqual(Rechner.realisierteGewinne(buchungen, jahr: 2026, calendar: calendar), 130, accuracy: 0.001)
        let de = Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: buchungen, jahr: 2026, calendar: calendar)
        XCTAssertEqual(de.verbraucht, 230, accuracy: 0.001)
        XCTAssertEqual(de.ausVerkaeufen, 130, accuracy: 0.001)
        XCTAssertEqual(de.ausAusschuettungen, 100, accuracy: 0.001)
        // Nur Verluste: der Zähler sinkt nicht unter die Ausschüttungen.
        let nurVerlust = Rechner.freibetrag(land: .de, gemeinsam: false, buchungen: Array(buchungen[3...4]), jahr: 2026, calendar: calendar)
        XCTAssertEqual(nurVerlust.verbraucht, 0, accuracy: 0.001)
    }

    func testExpectedPayoutsAndFigures() {
        let buchungen = [
            BuchungsDaten(datum: date(2025, 3, 20), art: .ausschuettung, isin: "A", betrag: 50),
            BuchungsDaten(datum: date(2025, 9, 20), art: .ausschuettung, isin: "A", betrag: 60),
            BuchungsDaten(datum: date(2026, 3, 20), art: .ausschuettung, isin: "A", betrag: 55)
        ]
        let stichtag = date(2026, 6, 30)
        let erwartet = Rechner.erwartetProMonat(buchungen, jahr: 2026, stichtag: stichtag, calendar: calendar)
        XCTAssertEqual(erwartet[2], 0)       // März liegt schon zurück
        XCTAssertEqual(erwartet[8], 60)      // September wie im Vorjahr
        XCTAssertEqual(Rechner.erwartetProMonat(buchungen, jahr: 2025, stichtag: stichtag, calendar: calendar).reduce(0, +), 0)
        let depot = [PositionsDaten(isin: "A", name: "A", art: .etf, stueck: 10, einstand: 2300, kurs: 250, kursStand: stichtag)]
        let zahlen = Rechner.ausschuettungsKennzahlen(buchungen, positionen: depot, stichtag: stichtag, calendar: calendar)
        XCTAssertEqual(zahlen.letzte12, 115, accuracy: 0.001)
        XCTAssertEqual(zahlen.proMonat, 115.0 / 12, accuracy: 0.001)
        XCTAssertEqual(zahlen.aufEinstand ?? 0, 5, accuracy: 0.001)
    }

    func testSpreadByCountry() {
        let depot = [
            position("A", art: .etf, wert: 6000, land: LandName.welt, anbieter: "Vanguard"),
            position("B", art: .aktie, wert: 3000, land: "DE", anbieter: "Allianz"),
            position("C", art: .aktie, wert: 1000, land: nil, anbieter: "Siemens")
        ]
        let land = Rechner.streuung(depot, nach: .land)
        XCTAssertEqual(land.map(\.name), [LandName.welt, "DE", ""])
        XCTAssertEqual(land.map(\.prozent), [60, 30, 10])
        XCTAssertEqual(Rechner.streuung(depot, nach: .anbieter).first?.name, "Vanguard")
        XCTAssertEqual(Rechner.streuung([], nach: .branche), [])
    }

    func testClustersAreStatementsAboveLimits() {
        let depot = [
            position("ETF", art: .etf, wert: 5000, land: LandName.welt),
            position("ALV", art: .aktie, wert: 2500, land: "DE"),
            position("SIE", art: .aktie, wert: 1500, land: "DE"),
            position("MUV", art: .aktie, wert: 1000, land: "DE")
        ]
        // ETF 50 % ist kein Einzelwert; Allianz 25 % schon; DE 50 % liegt unter 60 %.
        XCTAssertEqual(Rechner.klumpen(depot), [.einzelwert(name: "ALV", prozent: 25)])
        let deutsch = [
            position("ALV", art: .aktie, wert: 2000, land: "DE"),
            position("SIE", art: .aktie, wert: 2000, land: "DE"),
            position("MUV", art: .aktie, wert: 2000, land: "DE"),
            position("SAP", art: .aktie, wert: 1500, land: "DE"),
            position("ETF", art: .etf, wert: 2500, land: LandName.welt)
        ]
        XCTAssertEqual(Rechner.klumpen(deutsch), [.land(code: "DE", prozent: 75)])
        XCTAssertEqual(Rechner.klumpen([]), [])
    }

    func testPayoutsPerMonth() {
        let buchungen = [
            BuchungsDaten(datum: date(2026, 5, 11), art: .ausschuettung, isin: "A", betrag: 231, steuern: 60.92),
            BuchungsDaten(datum: date(2026, 5, 20), art: .ausschuettung, isin: "B", betrag: 80),
            BuchungsDaten(datum: date(2026, 12, 2), art: .ausschuettung, isin: "C", betrag: 16.15),
            BuchungsDaten(datum: date(2025, 5, 2), art: .ausschuettung, isin: "C", betrag: 99)
        ]
        let monate = Rechner.ausschuettungenProMonat(buchungen, jahr: 2026, calendar: calendar)
        XCTAssertEqual(monate.count, 12)
        XCTAssertEqual(monate[4], 311, accuracy: 0.001)
        XCTAssertEqual(monate[11], 16.15, accuracy: 0.001)
        XCTAssertEqual(monate[0], 0)
        XCTAssertEqual(Rechner.steuernAufAusschuettungen(buchungen, jahr: 2026, calendar: calendar), 60.92, accuracy: 0.001)
    }

    func testPayoutYearListsNetPerMonthWithoutForecast() {
        let buchungen = [
            BuchungsDaten(datum: date(2026, 5, 20), art: .ausschuettung, isin: "B", betrag: 80),
            BuchungsDaten(datum: date(2026, 5, 11), art: .ausschuettung, isin: "A", betrag: 231, steuern: 60.92),
            BuchungsDaten(datum: date(2026, 9, 25), art: .ausschuettung, isin: "C", betrag: 84, steuern: 10),
            BuchungsDaten(datum: date(2025, 11, 2), art: .ausschuettung, isin: "C", betrag: 99),
            BuchungsDaten(datum: date(2026, 6, 1), art: .kauf, isin: "C", stueck: 1, kurs: 50, betrag: 50, gebuehren: 1)
        ]
        let jahr = Rechner.ausschuettungsJahr(buchungen, jahr: 2026, calendar: calendar)
        XCTAssertEqual(jahr.monate.count, 12)
        XCTAssertEqual(jahr.anzahl, 3)
        XCTAssertEqual(jahr.monate[4].map(\.isin), ["A", "B"])
        XCTAssertEqual(jahr.monate[8].count, 1)
        XCTAssertTrue(jahr.monate[10].isEmpty)
        XCTAssertTrue(jahr.monate[11].isEmpty)
        XCTAssertEqual(jahr.brutto, 395, accuracy: 0.001)
        XCTAssertEqual(jahr.steuer, 70.92, accuracy: 0.001)
        XCTAssertEqual(jahr.netto, 324.08, accuracy: 0.001)
        XCTAssertEqual(teile(jahr.letzte), DateComponents(year: 2026, month: 9, day: 25))
        XCTAssertEqual(Rechner.netto(buchungen[1]), 170.08, accuracy: 0.001)
        XCTAssertEqual(Rechner.ausschuettungsJahr(buchungen, jahr: 2024, calendar: calendar).anzahl, 0)
    }

    func testHoldingHistoryPerISIN() {
        let buchungen = [
            BuchungsDaten(datum: date(2026, 2, 12), art: .kauf, isin: "IE00B3RBWM25", stueck: 40, kurs: 130, betrag: 5200, gebuehren: 4.90),
            BuchungsDaten(datum: date(2026, 1, 8), art: .kauf, isin: "ie00b3rbwm25", stueck: 80, kurs: 125, betrag: 10000, gebuehren: 4.90),
            BuchungsDaten(datum: date(2026, 3, 1), art: .ausschuettung, isin: "IE00B3RBWM25", betrag: 50),
            BuchungsDaten(datum: date(2026, 1, 9), art: .kauf, isin: "ANDERE", stueck: 5, kurs: 10, betrag: 50)
        ]
        let entstehung = Rechner.bestandsEntstehung(buchungen, isin: "IE00B3RBWM25")
        XCTAssertEqual(entstehung.schritte.count, 2)
        XCTAssertEqual(entstehung.schritte.map(\.aenderung), [80, 40])
        XCTAssertEqual(entstehung.schritte.map(\.bestand), [80, 120])
        XCTAssertEqual(entstehung.schritte[0].betrag, 10004.90, accuracy: 0.001)
        XCTAssertEqual(entstehung.schritte[0].gebuehr, 4.90, accuracy: 0.001)
        XCTAssertEqual(entstehung.bestand, 120)
        XCTAssertEqual(entstehung.gebuehrenImEinstand, 9.80, accuracy: 0.001)
        // Verkauf der Hälfte kürzt die Gebühren im Anschaffungswert anteilig; Split setzt den Bestand neu.
        let mehr = buchungen + [
            BuchungsDaten(datum: date(2026, 4, 1), art: .verkauf, isin: "IE00B3RBWM25", stueck: 60, kurs: 140, betrag: 8400, gebuehren: 5),
            BuchungsDaten(datum: date(2026, 5, 1), art: .kapitalmassnahme, isin: "IE00B3RBWM25", stueck: 120)
        ]
        let danach = Rechner.bestandsEntstehung(mehr, isin: "IE00B3RBWM25")
        XCTAssertEqual(danach.schritte.map(\.art), [.kauf, .kauf, .verkauf, .kapitalmassnahme])
        XCTAssertEqual(danach.schritte[2].aenderung, -60)
        XCTAssertEqual(danach.schritte[2].betrag, 8395, accuracy: 0.001)
        XCTAssertEqual(danach.schritte[3].aenderung, 60)
        XCTAssertEqual(danach.bestand, 120)
        XCTAssertEqual(danach.gebuehrenImEinstand, 4.90, accuracy: 0.001)
    }

    func testReceivedPayoutsAndDistributingPerISIN() {
        let buchungen = [
            BuchungsDaten(datum: date(2026, 3, 26), art: .ausschuettung, isin: "IE00BK5BQT80", betrag: 60, steuern: 6),
            BuchungsDaten(datum: date(2025, 9, 25), art: .ausschuettung, isin: "ie00bk5bqt80", betrag: 84, steuern: 10),
            BuchungsDaten(datum: date(2026, 5, 12), art: .ausschuettung, isin: "DE0008404005", betrag: 300, steuern: 30)
        ]
        let erhalten = Rechner.erhalteneAusschuettungen(buchungen, isin: "IE00BK5BQT80")
        XCTAssertEqual(erhalten.anzahl, 2)
        XCTAssertEqual(erhalten.brutto, 144, accuracy: 0.001)
        XCTAssertEqual(erhalten.netto, 128, accuracy: 0.001)
        XCTAssertEqual(teile(erhalten.von), DateComponents(year: 2025, month: 9, day: 25))
        XCTAssertEqual(teile(erhalten.bis), DateComponents(year: 2026, month: 3, day: 26))
        XCTAssertEqual(Rechner.erhalteneAusschuettungen(buchungen, isin: "LEER").anzahl, 0)
        XCTAssertTrue(Rechner.ausschuettend(name: "Irgendein ETF", art: .etf, isin: "IE00BK5BQT80", buchungen: buchungen))
        XCTAssertTrue(Rechner.ausschuettend(name: "Vanguard FTSE All-World U.ETF Registered Shares USD Dis.oN", art: .etf,
                                            isin: "X", buchungen: []))
        XCTAssertTrue(Rechner.ausschuettend(name: "Vanguard FTSE All-World UCITS ETF (Dist)", art: .etf, isin: "X", buchungen: []))
        XCTAssertFalse(Rechner.ausschuettend(name: "iShares Core MSCI World UCITS ETF (Acc)", art: .etf, isin: "X", buchungen: []))
        XCTAssertFalse(Rechner.ausschuettend(name: "Allianz SE", art: .aktie, isin: "DE0008404005", buchungen: buchungen))
    }

    func testBuyThenSellHalf() {
        let kauf = BuchungsDaten(datum: date(2026, 3, 15), art: .kauf, isin: "ie00bk5bqt80", stueck: 20, kurs: 100, betrag: 2000, gebuehren: 5)
        let nachKauf = Rechner.nachBuchung(nil, kauf, name: "Vanguard", art: .etf)
        XCTAssertEqual(nachKauf?.isin, "IE00BK5BQT80")
        XCTAssertEqual(nachKauf?.stueck, 20)
        XCTAssertEqual(nachKauf?.einstand, 2005)
        let verkauf = BuchungsDaten(datum: date(2026, 6, 1), art: .verkauf, isin: "IE00BK5BQT80", stueck: 10, kurs: 120, betrag: 1200, gebuehren: 5)
        let nachVerkauf = Rechner.nachBuchung(nachKauf, verkauf, name: "Vanguard", art: .etf)
        XCTAssertEqual(nachVerkauf?.stueck, 10)
        XCTAssertEqual(nachVerkauf?.einstand ?? 0, 1002.50, accuracy: 0.001)
        XCTAssertEqual(nachVerkauf?.kurs, 120)
        let alles = BuchungsDaten(datum: date(2026, 7, 1), art: .verkauf, isin: "IE00BK5BQT80", stueck: 10, kurs: 125, betrag: 1250)
        XCTAssertNil(Rechner.nachBuchung(nachVerkauf, alles, name: "Vanguard", art: .etf))
    }

    func testCorporateActionKeepsCostAndValue() {
        let kauf = BuchungsDaten(datum: date(2026, 1, 5), art: .kauf, isin: "US0000000001", stueck: 10, kurs: 300, betrag: 3000)
        let position = Rechner.nachBuchung(nil, kauf, name: "Beispiel", art: .aktie)
        // Split 1:3 → 30 Stück, Einstand bleibt 3000 €, Kurs je Stück 100 €, Wert bleibt 3000 €.
        let split = BuchungsDaten(datum: date(2026, 2, 1), art: .kapitalmassnahme, isin: "US0000000001", stueck: 30)
        let danach = Rechner.nachBuchung(position, split, name: "Beispiel", art: .aktie)
        XCTAssertEqual(danach?.stueck, 30)
        XCTAssertEqual(danach?.einstand, 3000)
        XCTAssertEqual(danach?.wert ?? 0, 3000, accuracy: 0.001)
        // Ausbuchung (Bestand danach 0) entfernt die Position.
        XCTAssertNil(Rechner.nachBuchung(danach, BuchungsDaten(datum: date(2026, 3, 1), art: .kapitalmassnahme, isin: "US0000000001"),
                                         name: "Beispiel", art: .aktie))
        // Verkauf nach dem Split rechnet mit dem alten Einstand: 15 Stück à 120 € = 1800 €, Einstand 1500 € → +300 €.
        let verkauf = BuchungsDaten(datum: date(2026, 4, 1), art: .verkauf, isin: "US0000000001", stueck: 15, kurs: 120, betrag: 1800)
        XCTAssertEqual(Rechner.verkaeufe([kauf, split, verkauf]).first?.ergebnis ?? 0, 300, accuracy: 0.001)
        XCTAssertEqual(DokumentLeser.art("mitteilung über eine kapitalmaßnahme: aktiensplit 1:3"), .kapitalmassnahme)
    }

    func testDemoDepotIsConsistent() {
        let demo = DemoDaten.positionsDaten
        XCTAssertEqual(demo.count, 5)
        for p in demo { XCTAssertTrue(DokumentLeser.istGueltigeISIN(p.isin), p.isin) }
        XCTAssertGreaterThan(Rechner.depotwert(demo), 20000)
        // Das Beispiel-Depot zeigt genau eine Klumpen-Feststellung (Allianz knapp über 20 %).
        XCTAssertEqual(Rechner.klumpen(demo).count, 1)
        XCTAssertTrue(Rechner.csv(positionen: demo, buchungen: []).hasPrefix("Typ;Datum;ISIN"))
    }

    // MARK: Von je 100 €

    func testPerHundredSumsToExactly100() {
        let anteile = [Rechner.Anteil(name: "US", wert: 1, prozent: 33.4),
                       Rechner.Anteil(name: "DE", wert: 1, prozent: 33.3),
                       Rechner.Anteil(name: "", wert: 1, prozent: 33.3)]
        let euro = Rechner.jeHundert(anteile)
        XCTAssertEqual(euro.map(\.euro).reduce(0, +), 100)
        XCTAssertEqual(euro.first?.name, "US")
        XCTAssertEqual(euro.first?.euro, 34)
        XCTAssertEqual(euro.last?.name, "")
        XCTAssertTrue(Rechner.jeHundert([]).isEmpty)
    }

    func testOpenShareCountsPositionsWithoutData() {
        let stand = date(2026, 3, 1)
        let mit = PositionsDaten(isin: "A", name: "A", art: .etf, stueck: 1, einstand: 75, kurs: 75, kursStand: stand, land: "US")
        let ohne = PositionsDaten(isin: "B", name: "B", art: .aktie, stueck: 1, einstand: 25, kurs: 25, kursStand: stand)
        XCTAssertEqual(Rechner.offenProzent([mit, ohne], nach: .land), 25, accuracy: 0.001)
        XCTAssertEqual(Rechner.offenProzent([mit], nach: .land), 0)
    }

    // MARK: Prüfmaske

    func testCleanContractNoteNeedsNoExtraConfirmation() {
        let entwurf = Entwurf(erkannt: DokumentLeser.parse(text: kaufETF), quelltext: kaufETF)
        XCTAssertTrue(entwurf.unsicher.isEmpty)
        XCTAssertTrue(entwurf.offenePruefung.isEmpty)
        XCTAssertEqual(entwurf.originalZeile(.stueck)?.hasPrefix("Stück 25"), true)
    }

    func testVisionFrameConvertsToPixelCrop() {
        let groesse = CGSize(width: 1000, height: 2000)
        // Vision: Ursprung unten links. Zeile bei y 0.75…0.875 liegt im Bild (Ursprung oben links) bei 250…500 px.
        let normiert = CGRect(x: 0.125, y: 0.75, width: 0.5, height: 0.125)
        let pixel = DokumentLeser.pixelRahmen(normiert, bildgroesse: groesse)
        XCTAssertEqual(pixel.minX, 125, accuracy: 0.001)
        XCTAssertEqual(pixel.minY, 250, accuracy: 0.001)
        XCTAssertEqual(pixel.width, 500, accuracy: 0.001)
        XCTAssertEqual(pixel.height, 250, accuracy: 0.001)
        // Rand: oben/unten 40 % der Zeilenhöhe (100 px), links/rechts 2 % der Breite (20 px); ganze Pixel.
        let ausschnitt = DokumentLeser.ausschnittRahmen(normiert, bildgroesse: groesse)
        XCTAssertEqual(ausschnitt?.minX ?? -1, 105, accuracy: 1)
        XCTAssertEqual(ausschnitt?.minY ?? -1, 150, accuracy: 1)
        XCTAssertEqual(ausschnitt?.maxX ?? -1, 645, accuracy: 1)
        XCTAssertEqual(ausschnitt?.maxY ?? -1, 600, accuracy: 1)
        // Am Rand wird auf das Bild begrenzt.
        let oben = DokumentLeser.ausschnittRahmen(CGRect(x: 0, y: 0.875, width: 1, height: 0.125), bildgroesse: groesse)
        XCTAssertEqual(oben?.minX ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(oben?.minY ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(oben?.maxX ?? -1, 1000, accuracy: 0.001)
        XCTAssertEqual(oben?.maxY ?? -1, 350, accuracy: 1)
        // Ganz außerhalb: kein Ausschnitt.
        XCTAssertNil(DokumentLeser.ausschnittRahmen(CGRect(x: 2, y: 2, width: 0.1, height: 0.1), bildgroesse: groesse))
    }

    func testManualDraftHasNoImageCrop() {
        let entwurf = Entwurf(erkannt: DokumentLeser.parse(text: kaufETF), quelltext: kaufETF)
        XCTAssertNil(entwurf.originalAusschnitt(.stueck))
    }

    func testMismatchMarksFieldsUntilEachIsConfirmed() {
        var erkannt = DokumentLeser.parse(text: kaufETF)
        erkannt.kurswert = 3000
        var entwurf = Entwurf(erkannt: erkannt, quelltext: kaufETF)
        XCTAssertEqual(entwurf.offenePruefung, [.stueck, .kurs, .betrag])
        entwurf.bestaetigt.insert(.stueck)
        entwurf.bestaetigt.insert(.kurs)
        XCTAssertEqual(entwurf.offenePruefung, [.betrag])
        entwurf.bestaetigt.insert(.betrag)
        XCTAssertTrue(entwurf.offenePruefung.isEmpty)
    }
}
