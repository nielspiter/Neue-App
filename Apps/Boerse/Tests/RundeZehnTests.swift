import XCTest
import SwiftData
@testable import Boerse

// Runde 10. Alle Belege sind erfunden; nur ihr Aufbau folgt dem, was Banken drucken.

@MainActor
final class RundeZehnTests: XCTestCase {
    private let siemens = "DE0007236101"

    private func tag(_ jahr: Int, _ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    private func lies(_ text: String) -> Entwurf {
        // Gelesen wird am 15.01.2027, damit kein Tag dieser Belege in der Zukunft liegt.
        Entwurf(erkannt: DokumentLeser.parse(text: text, heim: "EUR", heute: tag(2027, 1, 15)), quelltext: text)
    }

    private func istTag(_ e: Entwurf, _ soll: Date) -> Bool {
        guard let datum = e.datum else { return false }
        return DokumentLeser.kalender.isDate(datum, inSameDayAs: soll)
    }

    /// Neobroker: „GESAMT“ steht vor den Gebühren und noch einmal danach.
    private func neobroker(_ art: String, _ abrechnung: String) -> String {
        let kopf = """
        NEOBANK GMBH
        Mia Beispiel DATUM 16.02.2022
        WERTPAPIERABRECHNUNG
        Market-Order ART am 15.02.2022, um 17:39 Uhr an der Musterbörse.
        POSITION ANZAHL KURS BETRAG
        Siemens AG 4 Stk. 121,20 EUR 484,80 EUR
        Namens-Aktien o.N.
        ISIN: DE0007236101
        GESAMT 484,80 EUR
        ABRECHNUNG
        POSITION BETRAG

        """
        return kopf.replacingOccurrences(of: "ART", with: art) + abrechnung
    }

    private func verkauf(_ tage: String) -> String {
        let text = """
        Wertpapierabrechnung Verkauf
        Siemens AG
        ISIN DE0007236101
        TAGE
        Stück 10
        Kurs EUR 100,00
        Kurswert EUR 1.000,00
        Provision EUR 5,00
        Ausmachender Betrag EUR 995,00
        """
        return text.replacingOccurrences(of: "TAGE", with: tage)
    }

    private func kauf(_ gebuehren: String) -> String {
        let text = """
        Wertpapierabrechnung Kauf
        Siemens AG
        ISIN DE0007236101
        Schlusstag 18.11.2026
        Stück 10
        Kurs EUR 100,00
        Kurswert EUR 1.000,00

        """
        return text + gebuehren
    }

    // MARK: E1

    // Der zweite „GESAMT“ ist der ausmachende Betrag: keine Warnung, keine Rückfrage, die Gebühr bleibt.
    func testSecondTotalIsThePaidAmount() {
        let e = lies(neobroker("Kauf", "Fremdkostenzuschlag -1,00 EUR\nGESAMT -485,80 EUR"))
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.gebuehren), 1)
        XCTAssertEqual(e.zahl(.betrag), 484.80)
        XCTAssertEqual(e.abgleich, DokumentLeser.Abgleich(gerechnet: 485.80, beleg: 485.80, passt: true))
        XCTAssertEqual(e.name, "Siemens AG", "nicht nur die Gattung darunter")
        XCTAssertTrue(istTag(e, tag(2022, 2, 15)))
    }

    func testSaleWithAndWithoutTaxNeedsNoAnswer() {
        let ohne = lies(neobroker("Verkauf", "Fremdkostenzuschlag -1,00 EUR\nGESAMT 483,80 EUR"))
        XCTAssertEqual(ohne.art, .verkauf)
        XCTAssertEqual(ohne.offenePruefung, [])
        XCTAssertNil(ohne.wasFehlt)
        XCTAssertEqual(ohne.buchung.gebuehren, 1)
        XCTAssertEqual(ohne.buchung.steuern, 0)

        let mit = lies(neobroker("Verkauf", "Fremdkostenzuschlag -1,00 EUR\nKapitalertragssteuer -30,63 EUR\nSolidaritätszuschlag -1,68 EUR\nGESAMT 451,49 EUR"))
        XCTAssertEqual(mit.offenePruefung, [])
        XCTAssertEqual(mit.buchung.steuern, 32.31, accuracy: 0.001)

        // „Optimierung“ ist zurückgegebene Steuer.
        let zurueck = lies(neobroker("Verkauf", "Fremdkostenzuschlag -1,00 EUR\nKapitalertragssteuer Optimierung 30,63 EUR\nGESAMT 514,43 EUR"))
        XCTAssertEqual(zurueck.offenePruefung, [])
        XCTAssertEqual(zurueck.buchung.steuern, -30.63, accuracy: 0.001)
    }

    // Kostet der Verkauf mehr, als er bringt, nennt der Beleg eine Belastung.
    func testSaleThatCostsMoreThanItBrings() {
        let text = "WERTPAPIERABRECHNUNG\nVerkauf am 25.01.2021, um 11:32 Uhr.\nMuster AG 16 Stk. 0,02 EUR 0,34 EUR\nISIN: DE0007236101\nGESAMT 0,34 EUR\n"
        let e = lies(text + "Fremdkostenzuschlag -1,00 EUR\nGESAMT -0,66 EUR")
        // 16 × 0,02 € sind 0,32 €, gedruckt sind 0,34 €: Bei Kursen unter 5 Cent wird seit Runde 12 nach der Stückzahl gefragt, sonst nach nichts.
        XCTAssertEqual(e.offenePruefung, [.stueck])
        XCTAssertFalse(e.istLeer(.stueck))
        XCTAssertEqual(e.buchung.gebuehren, 1)
    }

    // Eine Gebühr ohne lesbare Zahl wird nie still zu 0, auch wenn der erste „GESAMT“ ohne sie aufgeht.
    func testUnreadableFeeIsNotHiddenByTheFirstTotal() throws {
        var e = lies(neobroker("Kauf", "Fremdkostenzuschlag\nGESAMT -485,80 EUR"))
        XCTAssertEqual(e.offenePruefung, [.gebuehren])
        let vorschlag = try XCTUnwrap(e.vorschlag(.gebuehren))
        XCTAssertEqual(vorschlag.wert, 1, accuracy: 0.001)
        e.setze(.gebuehren, vorschlag.wert.feld())
        XCTAssertEqual(e.offenePruefung, [])

        // Der zweite „GESAMT“ fehlt auf dem Foto: Der erste ist kein Beweis und wird nicht als ausmachender Betrag genannt.
        let halb = lies(neobroker("Kauf", "Fremdkostenzuschlag"))
        XCTAssertEqual(halb.offenePruefung, [.gebuehren])
        XCTAssertNil(halb.abgleich)
        // Auch die gelesene Gebühr gilt ohne die zweite Summe nicht mehr ungefragt: Nichts beweist sie.
        let gelesen = lies(neobroker("Kauf", "Fremdkostenzuschlag -1,00 EUR"))
        XCTAssertEqual(gelesen.offenePruefung, [.gebuehren])
        XCTAssertEqual(gelesen.zahl(.gebuehren), 1)
        XCTAssertNil(gelesen.abgleich, "keine falsche Warnung")

        // Dasselbe für eine Steuer ohne Zahl.
        let steuer = verkauf("Schlusstag 18.11.2026").replacingOccurrences(of: "Ausmachender Betrag EUR 995,00", with: "Kapitalertragsteuer")
        XCTAssertEqual(lies(steuer).offenePruefung, [.gebuehren, .steuern], "ohne Summe ist beides unbelegt")
    }

    // „Berücksichtigte Ordergebühren“ stehen in der Steuerrechnung und sind keine Gebühr dieses Belegs.
    func testFeesInTheTaxPartAreNotCounted() {
        let text = """
        Wertpapierabrechnung
        Ausführung 30.12.2024 13:39:12 Geschäft 77
        Typ Wertpapier Anzahl Kurs Betrag
        Verkauf Muster MSCI World ETF 1,00 Stk. 9,585 EUR 9,59 EUR
        IE00BK5BQT80
        Ordergebühren -0,99 EUR
        Total 8,60 EUR
        Verkauf 1,00 Stk. Muster MSCI World ETF
        Ermittlung steuerrelevanter Erträge
        Gewinn oder Verlust -0,08 EUR
        Berücksichtigte Ordergebühren -1,98 EUR
        Zu versteuern 0,00 EUR
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 0.99, accuracy: 0.001)
        XCTAssertEqual(e.name, "Muster MSCI World ETF")
    }

    // Auf Seite 2 steht noch eine Steuererstattung mit eigener Summe: Der Betrag des Verkaufs steht auf Seite 1.
    func testSmallerTotalOnTheSecondPageDoesNotReplaceTheFirst() {
        let e = lies(verkauf("Schlusstag 18.11.2026") + "\nSeite 2\nKapitalertragsteuer 25 % auf EUR 0,00 EUR 0,00\nAusmachender Betrag EUR 56,57")
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.abgleich?.beleg, 995)
    }

    // MARK: E2

    func testNameNeverStaysInTheDayLine() {
        let text = """
        Wertpapier Abrechnung Kauf
        Nominale Wertpapierbezeichnung ISIN (WKN)
        Stück 10 MUSTER WORLD U.ETF DE0007236101 (723610)
        Schlusstag/-Zeit 07.11.2019 11:11:56 Auftraggeber Mia Beispiel
        Ausführungskurs 114,26 EUR Auftragserteilung/ -ort Online-Banking
        Kurswert 1.142,60- EUR
        Provision 1,00- EUR
        Fremde Abwicklungsgebühr für die Umschreibung 0,60- EUR
        Ausmachender Betrag 1.144,20- EUR
        Den Gegenwert buchen wir mit Valuta 11.11.2019 zu Lasten des Kontos 12345678
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.name, "MUSTER WORLD U.ETF")
        let soll: [String] = [
            "Stück 10 DE0007236101",
            "Schlusstag/-Zeit 07.11.2019 11:11:56",
            "Ausführungskurs 114,26 EUR",
            "Kurswert 1.142,60- EUR",
            "Provision 1,00- EUR",
            "Fremde Abwicklungsgebühr 0,60- EUR",
            "Ausmachender Betrag 1.144,20- EUR"
        ]
        XCTAssertEqual(DokumentLeser.belegZeilen(text, isin: siemens), soll)
    }

    /// Jede erlaubte Zeilenart, dahinter alles, was nie gespeichert werden darf.
    func testNoKindOfLineKeepsPersonalData() {
        let anfaenge: [String] = [
            "Schlusstag 18.11.2026", "Handelstag 18.11.2026", "Ausführung 18.11.2026 09:08:10", "Valuta 20.11.2026", "Zahltag 20.11.2026", "Kauf am 18.11.2026",
            "Wert 20.11.2026 EUR 25,00", "Stück 10", "STK 2,5", "Nominale 66,00 Stück", "Anzahl 600", "Kurs EUR 12,00", "Kurswert 1.950,00- EUR",
            "Provision EUR 5,00", "Fremdkostenzuschlag -1,00 EUR", "Börsenplatzgebühr EUR 2,95", "Kapitalertragsteuer 25,00 % EUR 5,91",
            "Solidaritätszuschlag 5,5 % auf 11,18 EUR 0,61- EUR", "Kirchensteuer EUR 0,89", "Quellensteuer USD 9,31", "Bruttobetrag CHF 1'830.00",
            "Dividende pro Stück 15,40 EUR", "Devisenkurs EUR/USD 1,0850", "Ausmachender Betrag EUR 632,00", "Gesamtbetrag zu Ihren Gunsten EUR 44,01",
            "GESAMT -485,80 EUR", "Total 8,60 EUR", "Gutschrift EUR 12,00", "Belastung 2,11 EUR", "ISIN DE0007236101"
        ]
        let privates: [String] = [
            "Auftraggeber Mia Beispiel", "Mia Beispiel", "Musterweg 5 12345 Berlin", "Konto 4711", "Kontonummer 1234567 40", "0815 081 508", "8022574001",
            "10/0000/000", "Depot-Nr. 123 456", "Depotnummer 500123451", "Kundennummer 51234561", "Steuernummer 216/5881/1238", "IBAN DE30 1203 0000 0012 3456 78",
            "DE12 5001 0517 1111 2222 33", "DE12500105171111222233", "Frau Mia Beispiel", "Depotinhaber: Mia Beispiel", "ADRESSZEILE1=Mia Beispiel", "Geschäft 36581526"
        ]
        for anfang in anfaenge {
            XCTAssertEqual(DokumentLeser.kuerze(anfang, isin: siemens), anfang)
            for geheim in privates {
                let zeile = anfang + "   " + geheim
                XCTAssertEqual(DokumentLeser.kuerze(zeile, isin: siemens), anfang, zeile)
            }
        }
        // Name und Straße links neben der Kennung.
        XCTAssertEqual(DokumentLeser.kuerze("Mia Beispiel   Musterweg 5   ISIN DE0007236101", isin: siemens), "ISIN DE0007236101")
        XCTAssertEqual(DokumentLeser.kuerze("Handelstag 15.08.2019 Kurswert EUR 149,01-", isin: siemens), "Handelstag 15.08.2019 Kurswert EUR 149,01-")
        XCTAssertNil(DokumentLeser.kuerze("Mia Beispiel 12345 Berlin", isin: siemens))
        XCTAssertNil(DokumentLeser.kuerze("Kurs Mia Beispiel 5", isin: siemens))
    }

    // Schon gespeicherte Zeilen werden einmal gekürzt; alles andere an der Buchung bleibt.
    func testSavedLinesAreShortenedOnce() throws {
        let container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let kennung = "bo10-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: kennung))
        defer { defaults.removePersistentDomain(forName: kennung) }

        let alt = "ISIN DE0007236101\nSchlusstag 06.03.2017 Auftraggeber Mia Beispiel\nKurswert 1.400,00- EUR\nProvision 10,00- EUR\nAusmachender Betrag 1.410,00- EUR"
        let b = Buchung(datum: tag(2017, 3, 6), art: .kauf, isin: siemens, name: "Siemens AG", stueck: 10, kurs: 140, betrag: 1400, gebuehren: 10, quelle: .dokument)
        b.belegZeilen = alt
        let hand = Buchung(datum: tag(2017, 3, 7), art: .kauf, isin: siemens, name: "Siemens AG", stueck: 1, kurs: 140, betrag: 140)
        context.insert(b)
        context.insert(hand)
        try context.save()
        let vorher = b.daten

        Verbuchung.kuerzeBelegzeilen(in: context, defaults: defaults)
        XCTAssertEqual(b.belegZeilen, alt.replacingOccurrences(of: " Auftraggeber Mia Beispiel", with: ""))
        XCTAssertEqual(b.daten, vorher)
        XCTAssertEqual(b.name, "Siemens AG")
        XCTAssertEqual(hand.belegZeilen, "")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Buchung>()), 2)
        XCTAssertEqual(Herkunft.von(b).markiert, 4, "der Beleg zeigt weiter seinen Betrag")

        b.belegZeilen = alt
        Verbuchung.kuerzeBelegzeilen(in: context, defaults: defaults)
        XCTAssertEqual(b.belegZeilen, alt, "nur einmal")
    }

    // Was die App im Beispieldepot zeigt, bleibt unverändert.
    func testCleanLinesStayAsTheyAre() {
        for text in [DemoDaten.zeilen(Beispielbeleg.daten, waehrung: "EUR"), DemoDaten.zweiGebuehrenText, DemoDaten.gutschriftText] {
            let e = DokumentLeser.parse(text: text, heim: "EUR")
            let gedruckt = Set(text.components(separatedBy: "\n"))
            let zeilen = DokumentLeser.belegZeilen(text, isin: e.isin ?? "")
            XCTAssertGreaterThanOrEqual(zeilen.count, 7, text)
            XCTAssertTrue(gedruckt.isSuperset(of: zeilen), "\(zeilen)")
        }
    }

    // MARK: E3 und „Kauf am“

    // Der Handelstag steht da, ist aber nicht zu lesen: Das Briefdatum gilt nicht ohne Frage.
    func testLetterDateNeverReplacesAnUnreadableTradeDay() {
        for zeile in ["Schlusstag 3O.12.2026", "Schlusstag 30.12.26", "Handelstag 30. Dezember 2026", "Schlusstag", "Ausführungstag / -zeit 3O.12.2026"] {
            var e = lies(verkauf("Datum: 04.01.2027\n" + zeile))
            XCTAssertEqual(e.offenePruefung, [.datum], zeile)
            XCTAssertTrue(e.tagIstNebentag, zeile)
            e.waehle(datum: tag(2026, 12, 30))
            XCTAssertEqual(e.offenePruefung, [], zeile)
        }
        // In einer Zeile: Der Tag gehört zur Valuta, nicht zum Schlusstag.
        XCTAssertEqual(lies(verkauf("Schlusstag   Valuta 04.01.2027")).offenePruefung, [.datum])
        // Ein einzelnes Datum ohne Handelstag daneben gilt weiter.
        XCTAssertEqual(lies(verkauf("Datum 30.12.2026")).offenePruefung, [])
    }

    func testPurchaseOnADayIsTheTradeDay() {
        let zeilen = ["Limit-Order Verkauf am 30.12.2026, um 17:39 Uhr an der Börse.\nDatum 04.01.2027", "VERKAUF AM 30.12.2026  UM 08:13:35 STUTTGART\nWert 04.01.2027"]
        for zeile in zeilen {
            let e = lies(verkauf(zeile))
            XCTAssertEqual(e.offenePruefung, [], zeile)
            XCTAssertTrue(istTag(e, tag(2026, 12, 30)), zeile)
        }
        // Auf einem Verkauf ist „Kauf am“ der Tag der Anschaffung.
        let anschaffung = lies(verkauf("Verkauf am 30.12.2026\nKauf am 02.01.2020"))
        XCTAssertTrue(istTag(anschaffung, tag(2026, 12, 30)))
        XCTAssertEqual(anschaffung.offenePruefung, [])
        // Zwei verschiedene Handelstage: fragen.
        XCTAssertEqual(lies(verkauf("Schlusstag 30.12.2026\nVerkauf am 29.12.2026")).offenePruefung, [.datum])
    }

    // MARK: E4

    func testNoFeeCanBeConfirmed() {
        var e = lies(DemoDaten.ohneSummeText)
        XCTAssertEqual(e.offenePruefung, [.gebuehren])
        XCTAssertTrue(e.istLeer(.gebuehren))
        XCTAssertNil(e.vorschlag(.gebuehren))
        XCTAssertTrue(e.kannEntfallen(.gebuehren))
        e.keine(.gebuehren)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.gebuehren), 0)
        XCTAssertEqual(e.gebuehren, 0.0.feld())
        XCTAssertTrue(e.kannSpeichern)
        XCTAssertEqual(e.buchung.gebuehren, 0)
        // Nur Gebühren und Steuern dürfen fehlen.
        e.keine(.kurs)
        XCTAssertEqual(e.zahl(.kurs), 220)
        XCTAssertFalse(e.kannEntfallen(.betrag))
        // Eine Gebühr in Dollar ohne Umrechnungskurs ist nicht „keine“.
        let usd = lies("Wertpapierabrechnung Kauf\nISIN US0378331005\nSchlusstag 14.05.2026\nStück 10\nKurs USD 100,00\nKurswert USD 1.000,00\nProvision USD 10,00")
        XCTAssertFalse(usd.kannEntfallen(.gebuehren))
    }

    func testAccruedInterestIsNotOfferedAsAFee() {
        let e = lies(kauf("Stückzinsen EUR 7,00\nProvision\nAusmachender Betrag EUR 1.011,90"))
        XCTAssertEqual(e.offenePruefung, [.gebuehren])
        XCTAssertNil(e.vorschlag(.gebuehren))
    }

    func testCommissionFreeIsNotAFeeLine() {
        for text in ["Provisionsfreier Handel", "Gebührenfrei kaufen", "Keine Ordergebühr"] {
            XCTAssertEqual(lies(kauf(text + "\nAusmachender Betrag EUR 1.000,00")).offenePruefung, [], text)
        }
        // Eine Gebühr in derselben Zeile zählt trotzdem.
        XCTAssertEqual(lies(kauf("Provisionsfrei, Fremde Spesen EUR 1,50")).zahl(.gebuehren), 1.50)
        // Die Summe unter den einzelnen Gebühren zählt nicht noch einmal.
        let summe = lies(kauf("Eigene Spesen EUR 4,90\nFremde Spesen EUR 1,50\nSumme Spesen EUR 6,40"))
        XCTAssertEqual(summe.zahl(.gebuehren) ?? 0, 6.40, accuracy: 0.001)
    }

    // MARK: Stille Fehler aus dem Vergleich mit Musterbelegen

    // Kleingedrucktes nennt „Verkaufsprospekt“, unsichtbare Felder sehen aus wie eine ISIN, Stück und Kurs stehen unter Spaltenköpfen.
    func testPurchaseWithSalesProspectStaysAPurchase() {
        let text = """
        Wertpapierabrechnung ADRESSZEILE1=Mia Beispiel
        Kauf ADRESSZEILE4=12345 Musterstadt
        SEITENNUMMER=1STEUERERSTATTUNG=N
        Wir haben für Sie gekauft
        Gattungsbezeichnung ISIN
        Siemens AG Namens-Aktien DE0007236101
        Nominal Kurs
        STK 16,000 EUR 120,4000
        Handelstag 29.09.2014 Kurswert EUR 1.926,40-
        Handelszeit 20:35 Orderentgelt EUR 1,48-
        Börse Stuttgart Börsengebühr EUR 2,29-
        Wert Konto-Nr. Betrag zu Ihren Lasten
        01.10.2014 10/0000/000 EUR 1.930,17
        im laufenden Jahr einbehaltene Kapitalertragsteuer EUR 11,59
        Zwischengewinn pro Anteil: EUR 0,8300
        Die Kosten sind dem Verkaufsprospekt zu entnehmen.
        """
        let e = lies(text)
        XCTAssertEqual(e.art, .kauf)
        XCTAssertEqual(e.isin, siemens)
        XCTAssertEqual(e.name, "Siemens AG Namens-Aktien")
        XCTAssertEqual(e.zahl(.kurs) ?? 0, 120.40, accuracy: 0.000_1)
        XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 3.77, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 0)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertFalse(DokumentLeser.istGueltigeISIN("ADRESSZEILE4"))
    }

    // „KAPST“, „KIST“, „SOLZ“ und „Grundgebühr“; der ausmachende Betrag steht hinter „Wert“ und dem Tag.
    func testShortTaxNamesAreRead() {
        let text = """
        ORDERABRECHNUNG
        VERKAUF AM 18.02.2015  UM 12:10:30 FRANKFURT NR. 12345678.001
        Wertpapier WKN ISIN
        SIEMENS AG NA 723610 DE0007236101
        Einheit Umsatz
        ST 100,00000
        Kurs 50,000000 EUR P.ST.
        Kurswert EUR 5.000,00
        Provision EUR 15,00
        Grundgebühr EUR 5,00
        KAPST 24,45% EUR 200,00
        KIST 9,00% EUR 18,00
        SOLZ 5,50% EUR 11,00
        Wert 20.02.2015 EUR 4.751,00
        KAPST-pflichtige Kapitalerträge EUR 810,13
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.stueck), 100)
        XCTAssertEqual(e.buchung.steuern, 229, accuracy: 0.001)
        XCTAssertEqual(e.buchung.gebuehren, 20, accuracy: 0.001)
        XCTAssertEqual(e.abgleich?.beleg, 4751)
    }

    // „Kapitalertragsteuerpflichtiger Zinsanteil“ ist keine einbehaltene Steuer.
    func testTaxableAmountIsNotTheTax() {
        let text = """
        Dividendengutschrift
        Stück 100 SIEMENS AG DE0007236101 (723610)
        Zahlbarkeitstag 07.12.2017 Dividende pro Stück 1,00 EUR
        Ex-Tag 30.11.2017
        Dividendengutschrift 100,00+ EUR
        Kapitalertragsteuerpflichtige Dividende 100,00 EUR
        Kapitalertragsteuer 25 % auf 100,00 EUR 25,00- EUR
        Solidaritätszuschlag 5,5 % auf 25,00 EUR 1,37- EUR
        Ausmachender Betrag 73,63+ EUR
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, 26.37, accuracy: 0.001)
        XCTAssertEqual(e.zahl(.betrag), 100)
        XCTAssertTrue(istTag(e, tag(2017, 12, 7)))
    }

    // „Umg. z. Dev.-Kurs“ ist der Umrechnungskurs und nicht der Betrag je Stück, „QuSt“ die Quellensteuer.
    func testForeignDividendWithShortLabels() {
        let text = """
        Dividendengutschrift
        ISIN (WKN) US0378331005 (865985)
        Nominale 100,00 Stück
        Zins-/Dividendensatz 1,00 USD
        Zahltag 15.12.2016
        Brutto USD 100,00
        QuSt 15,00 % (EUR 12,00) USD 15,00
        Umg. z. Dev.-Kurs (1,250000) EUR 68,00
        Kapitalertragsteuer 10,00% EUR 8,00
        Gesamtbetrag zu Ihren Gunsten EUR 60,00
        """
        let e = lies(text)
        // 100 × 1 $ = 100 $ = 80 €, weniger 12 € und 8 € ergibt die 60 €: Das beweist sich selbst.
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.betrag), 80)
        XCTAssertEqual(e.zahl(.kurs) ?? 0, 0.80, accuracy: 0.000_1)
        XCTAssertEqual(e.buchung.quellensteuer, 12, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 8, accuracy: 0.001)
        XCTAssertEqual(e.abgleich?.passt, true)
    }

    // Eine Order in zwei Teilen: Es gilt die Zusammenfassung, wenn sie den Kurswert ergibt, sonst wird gefragt.
    func testPartialExecutionsNeverGiveTheFirstPart() {
        let teile = "Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nSt. 5 EUR 86,00 EUR 430,00\nSt. 95 EUR 86,00 EUR 8.170,00\n"
        let e = lies(teile + "St. 100 EUR 86,00\nGesamtkurswert : EUR 8.600,00\nGesamtprovision : EUR 26,40\nBörsenplatzabhäng. Entgelt : EUR 1,50\nZu Ihren Lasten EUR 8.627,90")
        XCTAssertEqual(e.zahl(.stueck), 100)
        XCTAssertEqual(e.zahl(.kurs), 86)
        XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 27.90, accuracy: 0.001)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertTrue(lies(teile + "Gesamtkurswert : EUR 8.600,00").offenePruefung.contains(.stueck))
    }
}
