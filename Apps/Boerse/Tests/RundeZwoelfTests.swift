import XCTest
@testable import Boerse

// Runde 12: „vor Steuern“ beweist keine Steuer, und was nicht bewiesen ist, wird nicht vorgeschlagen. Alle Belege sind erfunden; nur ihr
// Aufbau folgt dem, was Banken drucken.

@MainActor
final class RundeZwoelfTests: XCTestCase {
    private func tag(_ jahr: Int, _ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    private func lies(_ text: String) -> Entwurf {
        Entwurf(erkannt: DokumentLeser.parse(text: text, heim: "EUR", heute: tag(2027, 1, 15)), quelltext: text)
    }

    private func gleicherTag(_ a: Date?, _ jahr: Int, _ monat: Int, _ t: Int, zeile: UInt = #line) {
        let teile = a.map { DokumentLeser.kalender.dateComponents([.year, .month, .day], from: $0) }
        XCTAssertEqual(teile, DateComponents(year: jahr, month: monat, day: t), line: zeile)
    }

    // MARK: G1

    /// Eine Commerzbank-artige Abrechnung: „vor Steuern“ steht in der Summenzeile.
    private let commerzVerkauf = """
    Wertpapierverkauf
    Geschäftstag 18.11.2026
    Siemens AG
    ISIN DE0007236101
    St. 20 EUR 221,30
    Kurswert EUR 4.426,00
    Provision EUR 9,90-
    Zu Ihren Gunsten vor Steuern
    20.11.2026 EUR 4.416,10
    """

    /// Eine comdirect-artige Abrechnung mit Verweis auf das zweite Schreiben.
    private let comdirectVerkauf = """
    Wertpapierabrechnung
    Verkauf
    Geschäftstag: 18.11.2026
    Siemens AG
    WKN/ISIN 723610 DE0007236101
    Stück 20
    Kurs 221,30 EUR
    Kurswert 4.426,00 EUR
    Provision 9,90 EUR
    Zu Ihren Gunsten vor Steuern: 4.416,10 EUR
    Den Endbetrag finden Sie auf der separaten Steuermitteilung.
    """

    private let dividende = """
    Dividendengutschrift
    Siemens AG
    ISIN DE0007236101
    Zahltag 18.11.2026
    Stück 100
    Dividende pro Stück EUR 2,00
    Bruttobetrag EUR 200,00
    Zu Ihren Gunsten vor Steuern EUR 200,00
    """

    private func steuerseite(_ was: String, isin: String = "DE0007236101", vor: String, kest: String, soli: String, nach: String) -> String {
        """

        Steuerliche Behandlung: \(was) vom 18.11.2026
        Stk. 20 SIEMENS AG , WKN / ISIN: 723610 / \(isin)
        Z u  I h r e n  G u n s t e n  v o r  S t e u e r n : EUR \(vor)
        Steuerbemessungsgrundlage (1) EUR 4 0 0 , 0 0
        K a p i t a l e r t r a g s t e u e r EUR \(kest)
        Solidaritätszuschlag EUR \(soli)
        Kirchensteuer EUR 0 , 0 0
        Zu Ihren Gunsten nach Steuern: EUR \(nach)
        """
    }

    /// Ohne Steuerseite wird bei Verkauf und Ausschüttung nach der Steuer gefragt, und nur nach ihr.
    func testBeforeTaxNeverProvesThatNoTaxWasTaken() {
        for beleg in [commerzVerkauf, comdirectVerkauf, dividende] {
            let e = lies(beleg)
            XCTAssertEqual(e.offenePruefung, [.steuern], beleg)
            XCTAssertTrue(e.istLeer(.steuern))
            XCTAssertTrue(e.vorSteuern)
            XCTAssertNil(e.vorschlag(.steuern))
        }
        XCTAssertTrue(lies(comdirectVerkauf).nenntSteuermitteilung)
        XCTAssertFalse(lies(commerzVerkauf).nenntSteuermitteilung, "der Beleg nennt sie nicht, also sagt es auch die App nicht")
        // Ein Kauf hat nichts zu versteuern, und „nach Steuern“ ist ein Beweis.
        XCTAssertEqual(lies("Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\nProvision EUR 5,00\nZu Ihren Lasten vor Steuern EUR 1.005,00").offenePruefung, [])
        XCTAssertEqual(lies(dividende.replacingOccurrences(of: "vor Steuern", with: "nach Steuern")).offenePruefung, [])
    }

    /// Die Steuerseite im selben Dokument: einbehalten oder erstattet, bei Verkauf und Dividende.
    func testTaxPageOfTheSameDocumentIsRead() {
        for beleg in [commerzVerkauf, comdirectVerkauf] {
            let e = lies(beleg + steuerseite("Verkauf Aktie", vor: "4 . 4 1 6 , 1 0", kest: "- 1 0 0 , 0 0", soli: "- 5 , 5 0", nach: "4 . 3 1 0 , 6 0"))
            XCTAssertEqual(e.offenePruefung, [])
            XCTAssertEqual(e.buchung.steuern, 105.50, accuracy: 0.001)
            XCTAssertEqual(e.buchung.gebuehren, 9.90, accuracy: 0.001)
            XCTAssertEqual(e.zahl(.betrag), 4426)
            let zurueck = lies(beleg + steuerseite("Verkauf Aktie", vor: "4.416,10", kest: "100,00", soli: "5,50", nach: "4.521,60"))
            XCTAssertEqual(zurueck.offenePruefung, [])
            XCTAssertEqual(zurueck.buchung.steuern, -105.50, accuracy: 0.001)
            XCTAssertTrue(zurueck.steuerGutgeschrieben)
        }
        let e = lies(dividende + steuerseite("Inländische Dividende", vor: "200,00", kest: "-50,00", soli: "-2,75", nach: "147,25"))
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, 52.75, accuracy: 0.001)
        XCTAssertEqual(Rechner.netto(e.buchung), 147.25, accuracy: 0.001)
        let zurueck = lies(dividende + steuerseite("Inländische Dividende", vor: "200,00", kest: "50,00", soli: "2,75", nach: "252,75"))
        XCTAssertEqual(zurueck.offenePruefung, [])
        XCTAssertEqual(Rechner.netto(zurueck.buchung), 252.75, accuracy: 0.001)
    }

    /// Gehört die Steuerseite zu einem anderen Beleg, oder geht sie nicht auf, zählt sie nicht: fragen.
    func testForeignOrBrokenTaxPageIsNotUsed() {
        let gut = steuerseite("Verkauf Aktie", vor: "4.416,10", kest: "-100,00", soli: "-5,50", nach: "4.310,60")
        for (alt, neu) in [("DE0007236101", "DE0007164600"), ("4.416,10", "4.410,10"), ("-100,00", "-190,00"), ("Solidaritätszuschlag EUR -5,50\n", ""), ("nach Steuern: EUR 4.310,60", "nach Steuern:")] {
            let e = lies(commerzVerkauf + gut.replacingOccurrences(of: alt, with: neu))
            XCTAssertEqual(e.offenePruefung, [.steuern], neu)
            XCTAssertTrue(e.istLeer(.steuern), neu)
        }
    }

    // MARK: G2

    /// Trade Republic: Punkt statt Komma, „Stücke“, zwei „GESAMT“ und ein Kurs, der „USD/EUR“ heißt und Dollar je Euro meint.
    func testDollarDividendWithPointDecimals() {
        let e = lies(DemoDaten.dollarText)
        XCTAssertLessThanOrEqual(e.offenePruefung.count, 1)
        XCTAssertEqual(e.art, .ausschuettung)
        XCTAssertEqual(e.zahl(.stueck), 12)
        XCTAssertEqual(e.name, "Apple Inc.")
        let andere = lies(DemoDaten.dollarText.replacingOccurrences(of: "Apple Inc.\nUS0378331005 12.000000 Stücke 2.1 USD\n25.20 USD", with: "Apple Inc. 25.20 USD\n12.000000 Stücke 2.1 USD\nUS0378331005"))
        XCTAssertEqual(andere.name, "Apple Inc.", "Kennung unter der Stückzahl, Betrag hinter dem Namen")
        XCTAssertEqual(e.zahl(.betrag) ?? 0, 23.49, accuracy: 0.011)
        XCTAssertEqual(e.buchung.quellensteuer, 3.52, accuracy: 0.011)
        gleicherTag(e.datum, 2026, 11, 25)
        XCTAssertEqual(e.gedruckterKurs?.zahl, 1.073)
        XCTAssertEqual(e.gedruckterKurs?.wert ?? 0, 1 / 1.073, accuracy: 0.0001, "die Richtung beweisen die Beträge")
        // Nennt der Beleg keinen Kurs, behauptet die App auch keinen.
        let ohne = lies(DemoDaten.dollarText.replacingOccurrences(of: "Zwischensumme 1.073 USD/EUR 19.97 EUR\n", with: "").replacingOccurrences(of: "GESAMT 19.97 EUR\n", with: ""))
        XCTAssertNil(ohne.gedruckterKurs)
        XCTAssertFalse(ohne.nenntKurs)
    }

    /// Scalable: „Berechtigte Anzahl“, eine Tabelle je Buchung, „Gesamt“ über „Gesamtbetrag“.
    func testDividendTableWithEntitledQuantity() {
        let e = lies("""
        Scalable Capital GmbH
        Datum 25.11.2026
        Dividende
        Berechtigtes Wertpapier Apple Inc.
        ISIN US0378331005
        Berechtigte Anzahl 50
        Ex Tag 17.11.2026
        Kontobewegung
        Buchung Wertstellung Typ Betrag / Stk. Berechtigte Anzahl Gesamt
        Wechselkurs
        25.11.2026 25.11.2026 Gutschrift 0,30 USD 50 12,50 EUR
        USD / EUR 1,2000
        Ausländische Quellensteuer -1,88 EUR
        Gesamtbetrag 10,62 EUR
        """)
        XCTAssertLessThanOrEqual(e.offenePruefung.count, 1, "\(e.offenePruefung)")
        XCTAssertEqual(e.zahl(.stueck), 50)
        XCTAssertEqual(e.zahl(.betrag), 12.50)
        XCTAssertEqual(e.buchung.quellensteuer, 1.88, accuracy: 0.001)
        gleicherTag(e.datum, 2026, 11, 25)
    }

    /// Ein nicht bewiesener Wert steht nie als Vorschlag da: Das Feld ist leer, der Tag vom Beleg wird nur daneben genannt.
    func testUnprovenValuesAreNotSuggested() {
        let e = lies("Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nValuta 20.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\nProvision EUR 5,00\nAusmachender Betrag EUR 1.009,00")
        XCTAssertEqual(e.offenePruefung, [.datum, .gebuehren])
        XCTAssertTrue(e.istLeer(.datum))
        gleicherTag(e.andererTag, 2026, 11, 20)
        XCTAssertTrue(e.istLeer(.gebuehren), "5,00 widerspricht der Summe")
        XCTAssertEqual(e.vorschlag(.gebuehren)?.wert, 9, "das ergibt die Summe des Belegs")
        let satz = e.wasFehlt ?? ""
        XCTAssertTrue(satz.contains(e.titel(.datum)) && satz.contains(e.titel(.gebuehren)), satz)
    }

    // MARK: G3, G4, G5

    func testImpossibleYearIsAsked() {
        for jahr in ["1025", "0024", "1899"] {
            let e = lies("Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.\(jahr)\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\nAusmachender Betrag EUR 1.000,00")
            XCTAssertEqual(e.offenePruefung, [.datum], jahr)
            XCTAssertNil(e.datum, jahr)
            XCTAssertNil(e.andererTag, jahr)
        }
    }

    /// Mehrere Käufe desselben Fonds auf einem Beleg: Das ist nicht eine Buchung.
    func testCollectiveSavingsPlanSlipIsRecognised() {
        let sammel = """
        Sammelabrechnung Sparplan
        Muster Weltfonds
        ISIN DE0007236101
        Kauf 04.01.2026 1,4985 100,10 EUR 150,00 EUR
        Kauf 04.02.2026 1,4493 103,50 EUR 150,00 EUR
        Kauf 04.03.2026 1,4003 107,12 EUR 150,00 EUR
        """
        XCTAssertTrue(DokumentLeser.istSammelabrechnung(sammel))
        for einzeln in [commerzVerkauf, comdirectVerkauf, dividende, DemoDaten.dollarText, DemoDaten.zweiSummenText, DemoDaten.zweiGebuehrenText] {
            XCTAssertFalse(DokumentLeser.istSammelabrechnung(einzeln), einzeln)
        }
    }

    /// Bei Centkursen rundet die Bank den Kurs so stark, dass fast jede Stückzahl passt.
    func testCentPriceNeedsAnExactMatch() {
        func beleg(_ stueck: String, _ kurs: String, _ wert: String) -> String {
            "Wertpapierabrechnung Kauf\nMuster AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück \(stueck)\nKurs EUR \(kurs)\nKurswert EUR \(wert)\nAusmachender Betrag EUR \(wert)"
        }
        XCTAssertEqual(lies(beleg("3.040", "0,001", "3,00")).offenePruefung, [.stueck])
        XCTAssertEqual(lies(beleg("5.904", "0,01", "59,00")).offenePruefung, [.stueck])
        XCTAssertEqual(lies(beleg("3.000", "0,001", "3,00")).offenePruefung, [])
        XCTAssertEqual(lies(beleg("5.904", "0,01", "59,04")).offenePruefung, [])
    }

    // MARK: Fußzeile

    /// Der Satz über „Speichern“ nennt alles, was offen ist, Fehlendes und zu Bestätigendes.
    func testFooterNamesEveryOpenField() {
        var e = lies("Wertpapierabrechnung Kauf\nMuster AG\nISIN DE0007236101\nStück 3.040\nKurs EUR 0,001\nKurswert EUR 3,00\nAusmachender Betrag EUR 3,00")
        XCTAssertEqual(e.offenePruefung, [.datum, .stueck])
        let satz = e.wasFehlt ?? ""
        XCTAssertTrue(satz.contains(e.titel(.datum)) && satz.contains(e.titel(.stueck)), satz)
        e.waehle(datum: tag(2026, 11, 18))
        XCTAssertEqual(e.wasFehlt, T("confirm.left", e.titel(.stueck)))
        e.bestaetigt.insert(.stueck)
        XCTAssertNil(e.wasFehlt)
    }

    // MARK: Oberfläche

    /// Der Ausschnitt ist so hoch wie seine Zeilen; oben und unten bleibt gleich viel Rand.
    func testExcerptIsAsHighAsItsLines() {
        let bild = CGSize(width: 660, height: 1100)
        let zeilen = (0..<9).map { CGRect(x: 60, y: 190 + CGFloat($0) * 48, width: 540, height: 33) }
        for gewaehlt in zeilen.indices {
            let voll = Ausschnittlage.rechne(seite: bild, text: zeilen.reduce(zeilen[0]) { $0.union($1) }, zeile: zeilen[gewaehlt], alle: zeilen, fenster: CGSize(width: 321, height: 95), bisRand: true)
            let (lage, hoehe) = voll.gestutzt(alle: zeilen, bild: bild, hoehe: 95)
            XCTAssertLessThanOrEqual(hoehe, 95)
            let faktor = lage.seite.width / bild.width
            let ganz = zeilen.map { (oben: lage.seite.minY + $0.minY * faktor, unten: lage.seite.minY + $0.maxY * faktor) }.filter { $0.oben >= lage.oben - 0.5 && $0.unten <= lage.unten + 0.5 }
            XCTAssertGreaterThanOrEqual(ganz.count, 2, "\(gewaehlt): mindestens eine Nachbarzeile")
            XCTAssertEqual(ganz[0].oben, hoehe - ganz[ganz.count - 1].unten, accuracy: 0.6, "\(gewaehlt): Rand oben und unten gleich")
            guard let marker = lage.marker else { XCTFail("\(gewaehlt)"); continue }
            XCTAssertGreaterThanOrEqual(marker.minY, lage.oben)
            XCTAssertLessThanOrEqual(marker.maxY, lage.unten)
        }
    }

    /// Schwarze Schrift (12 % Weiß) unter dem Schleier gegen weißes Papier: mindestens 4,5 zu 1.
    func testNeighbourLinesStayReadable() {
        let grau = 0.12 + (1 - 0.12) * Ausschnittlage.schleier
        let hell = pow((grau + 0.055) / 1.055, 2.4)
        XCTAssertGreaterThanOrEqual(1.05 / (hell + 0.05), 4.5)
    }

    /// Bei größter Schrift läuft das Band neben den Blättern, 4 vom Bildschirmrand, und überdeckt keinen Text.
    func testBandAtLargestTypeStaysInTheMargin() {
        let zeile = CGRect(x: 20, y: 30, width: 333, height: 30)
        let oben = BandAbgang(zeile: zeile, weitere: [], rand: 353, ende: 124, gross: true).path(in: .zero)
        let unten = BandAnkunft(zeile: CGRect(x: 11, y: 200, width: 200, height: 50), rand: 353, gross: true).path(in: .zero)
        XCTAssertEqual(oben.boundingRect.maxX, 369, accuracy: 0.01)
        XCTAssertEqual(unten.boundingRect.maxX, 369, accuracy: 0.01)
        XCTAssertFalse(unten.contains(CGPoint(x: 350, y: 100)))
        XCTAssertTrue(unten.contains(CGPoint(x: 363, y: 100)))
    }
}
