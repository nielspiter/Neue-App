import XCTest
@testable import Boerse

// Runde 13: eine Rückfrage nach der anderen, gelesene Werte mit Fragezeichen, und was die Eingabe der Steuer auslöst. Alle Belege sind erfunden.

@MainActor
final class RundeDreizehnTests: XCTestCase {
    private func tag(_ jahr: Int, _ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    private func lies(_ text: String) -> Entwurf {
        Entwurf(erkannt: DokumentLeser.parse(text: text, heim: "EUR", heute: tag(2027, 1, 15)), quelltext: text)
    }

    /// Der Beleg nennt nur die Valuta, und die Gebühr ist verwischt.
    private let nachfrage = """
    Wertpapierabrechnung Kauf
    Siemens AG
    ISIN DE0007236101
    Valuta 20.11.2026
    Stück 5
    Kurs EUR 126,10
    Kurswert EUR 630,50
    Ordergebühr
    Ausmachender Betrag EUR 632,00
    """

    private let vorSteuern = """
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

    // MARK: Eine Rückfrage nach der anderen

    /// Immer genau eine Frage ist offen; die nächste kommt erst nach der Antwort. Eine andere offene Zeile lässt sich vorziehen.
    func testOneQuestionAtATime() {
        var e = lies(nachfrage)
        XCTAssertEqual(e.offenePruefung, [.datum, .gebuehren])
        XCTAssertEqual(e.frage(nil), .datum)
        XCTAssertEqual(e.frage(.gebuehren), .gebuehren, "angetippt")
        XCTAssertEqual(e.frage(.kurs), .datum, "Kurs ist bewiesen, die Frage bleibt")
        e.bestaetige(.datum)
        XCTAssertEqual(e.frage(.datum), .gebuehren, "beantwortet: die nächste")
        e.setze(.gebuehren, 1.5.feld())
        XCTAssertNil(e.frage(.gebuehren))
        XCTAssertTrue(e.kannSpeichern)
    }

    /// Nichts gilt als bestätigt, nur weil danach gefragt oder eine andere Zeile angetippt wurde.
    func testNothingIsConfirmedWithoutTheUser() {
        var e = lies(nachfrage)
        for feld in PruefFeld.allCases {
            _ = e.frage(feld)
            _ = e.fraglich(feld)
            e.bearbeite(feld, an: true)
            e.bearbeite(feld, an: false)
        }
        XCTAssertTrue(e.bestaetigt.isEmpty)
        XCTAssertNil(e.datum, "der Tag mit Fragezeichen zählt nicht")
        XCTAssertFalse(e.kannSpeichern)
        XCTAssertEqual(e.offenePruefung, [.datum, .gebuehren])
        // Was wirklich fehlt, lässt sich nicht bestätigen.
        e.bestaetige(.gebuehren)
        XCTAssertFalse(e.bestaetigt.contains(.gebuehren))
        XCTAssertEqual(e.offenePruefung, [.datum, .gebuehren])
        // Bewiesenes auch nicht: Danach wurde nie gefragt.
        e.bestaetige(.kurs)
        XCTAssertTrue(e.bestaetigt.isEmpty)
    }

    /// Ein gelesener, aber unsicherer Wert steht mit Fragezeichen da; „fehlt“ heißt nur, was nicht zu lesen war.
    func testReadValueIsShownAndMissingIsMissing() {
        let e = lies(nachfrage), valuta = tag(2026, 11, 20).local(date: .numeric, time: .omitted)
        XCTAssertEqual(e.fraglich(.datum), valuta)
        XCTAssertTrue(e.tagIstNebentag, "die Frage sagt, dass es die Valuta sein kann")
        XCTAssertNil(e.fraglich(.gebuehren), "verwischt")
        XCTAssertNil(e.fraglich(.kurs), "bewiesen")
        // Der Satz über „Speichern“ sagt nicht, dass der Tag fehlt.
        XCTAssertEqual(e.wasFehlt, T("open.left", e.titel(.datum) + ", " + e.titel(.gebuehren)))
        var zwei = e
        zwei.setze(.gebuehren, 1.5.feld())
        XCTAssertEqual(zwei.wasFehlt, T("confirm.left", e.titel(.datum)))
        zwei.bestaetige(.datum)
        XCTAssertNil(zwei.wasFehlt)
        XCTAssertTrue(DokumentLeser.kalender.isDate(zwei.datum ?? .distantPast, inSameDayAs: tag(2026, 11, 20)))
    }

    /// Eine Zahl, die der Summe widerspricht: Sie steht da, aber nicht im Feld. Erst die Bestätigung trägt sie ein, und der Widerspruch bleibt sichtbar.
    func testContradictedNumberCountsOnlyAfterConfirmation() {
        var e = lies(vorSteuern.replacingOccurrences(of: " vor Steuern: 4.416,10", with: ": 4.300,00").replacingOccurrences(of: "\nDen Endbetrag finden Sie auf der separaten Steuermitteilung.", with: ""))
        XCTAssertEqual(e.fraglich(.gebuehren), 9.9.geldImmer)
        XCTAssertTrue(e.istLeer(.gebuehren))
        XCTAssertEqual(e.buchung.gebuehren, 0)
        e.bestaetige(.gebuehren)
        XCTAssertNil(e.fraglich(.gebuehren))
        XCTAssertEqual(e.zahl(.gebuehren), 9.9)
        XCTAssertEqual(e.abgleich?.passt, false)
        XCTAssertEqual(e.offenePruefung, [.steuern])
    }

    // MARK: H1

    /// Die Summe des Belegs ist vor Steuern: Wer die Steuer richtig einträgt, bekommt keine Warnung, sondern den Betrag danach.
    func testEnteredTaxDoesNotContradictATotalBeforeTax() {
        var e = lies(vorSteuern)
        XCTAssertNil(e.nachSteuern)
        e.setze(.steuern, 105.5.feld())
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertTrue(e.abgleich?.passt != false)
        XCTAssertEqual(e.nachSteuern ?? 0, 4310.60, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 105.5, accuracy: 0.001)
        e.steuerGutgeschrieben = true
        XCTAssertTrue(e.abgleich?.passt != false)
        XCTAssertEqual(e.nachSteuern ?? 0, 4521.60, accuracy: 0.001)
        var keine = lies(vorSteuern)
        keine.keine(.steuern)
        XCTAssertNil(keine.nachSteuern)
        XCTAssertTrue(keine.abgleich?.passt != false)
        // Eine falsche Gebühr fällt weiter auf.
        e.setze(.gebuehren, "19,90")
        XCTAssertEqual(e.abgleich?.passt, false)
        XCTAssertNil(e.nachSteuern)
        // Nennt der Beleg die Summe nach Steuern, zählt die Steuer mit.
        var nach = lies(vorSteuern.replacingOccurrences(of: "vor Steuern: 4.416,10", with: "nach Steuern: 4.310,60").replacingOccurrences(of: "\nDen Endbetrag finden Sie auf der separaten Steuermitteilung.", with: ""))
        XCTAssertTrue(nach.offenePruefung.contains(.steuern))
        nach.setze(.steuern, 105.5.feld())
        XCTAssertEqual(nach.abgleich?.gerechnet ?? 0, nach.istLeer(.gebuehren) ? 4320.50 : 4310.60, accuracy: 0.001)
    }

    // MARK: Rechnung bis zum Betrag auf dem Konto

    /// Unter „Stück × Kurs“ führt eine zweite Zeile bis zu der Summe, die der Beleg nennt, aber erst, wenn nichts mehr offen ist und alles stimmt.
    func testSumLineEndsWithTheAmountOnTheSlip() {
        var kauf = lies(nachfrage)
        XCTAssertNil(kauf.summenzeile)
        kauf.bestaetige(.datum)
        XCTAssertNil(kauf.summenzeile, "die Gebühr fehlt noch")
        kauf.setze(.gebuehren, 1.5.feld())
        XCTAssertEqual(kauf.summenzeile, 630.5.geldImmer + " + " + 1.5.geldImmer + " = " + 632.0.geldImmer)
        kauf.setze(.gebuehren, "3")
        XCTAssertNil(kauf.summenzeile, "geht nicht auf: Dann steht da der Hinweis")
        XCTAssertEqual(lies(neobroker("Abwicklungspauschale")).summenzeile,
                       484.8.geldImmer + " − " + 1.0.geldImmer + " − " + 10.55.geldImmer + " = " + 473.25.geldImmer)
        // Der Beleg nennt nur die Summe vor Steuern: Bis dahin geht die Zeile, die Steuer steht im Satz darunter.
        var verkauf = lies(vorSteuern)
        verkauf.setze(.steuern, 105.5.feld())
        XCTAssertEqual(verkauf.summenzeile, 4426.0.geldImmer + " − " + 9.9.geldImmer + " = " + 4416.1.geldImmer)
        XCTAssertNil(lies(DemoDaten.dollarText).summenzeile, "umgerechnet steht sie so nicht auf dem Beleg")
    }

    // MARK: H2

    /// „Erstattung eintragen“ ohne Eingabe hinterlässt nichts, und an derselben Stelle geht es zurück.
    func testRefundCanBeTakenBack() {
        var e = lies(vorSteuern)
        e.bearbeite(.steuern, an: true)
        e.steuerGutgeschrieben = true
        e.bearbeite(.steuern, an: false)
        XCTAssertFalse(e.steuerGutgeschrieben)
        e.setze(.steuern, 105.5.feld())
        XCTAssertEqual(e.buchung.steuern, 105.5, accuracy: 0.001)
        // Mit Eingabe bleibt die Ansage bestehen.
        var zurueck = lies(vorSteuern)
        zurueck.steuerGutgeschrieben = true
        zurueck.setze(.steuern, 105.5.feld())
        zurueck.bearbeite(.steuern, an: false)
        XCTAssertEqual(zurueck.buchung.steuern, -105.5, accuracy: 0.001)
    }

    // MARK: H3

    private func neobroker(_ gebuehr: String) -> String {
        """
        WERTPAPIERABRECHNUNG
        Market-Order Verkauf am 18.11.2026, um 17:39 Uhr
        Siemens AG 4 Stk. 121,20 EUR 484,80 EUR
        ISIN DE0007236101
        GESAMT 484,80 EUR
        ABRECHNUNG
        \(gebuehr) -1,00 EUR
        Kapitalertragsteuer -10,00 EUR
        Solidaritätszuschlag -0,55 EUR
        GESAMT 473,25 EUR
        """
    }

    func testSettlementFlatFeeIsAFee() {
        let e = lies(neobroker("Abwicklungspauschale"))
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.gebuehren, 1, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 10.55, accuracy: 0.001)
    }

    /// Heißt die Gebühr anders als alles Bekannte, genügt sie allein: Geht die Summe mit der gelesenen Steuer auf, steht diese wieder da.
    func testEnteredFeeBringsTheTaxBack() {
        var e = lies(neobroker("Zauberkosten"))
        XCTAssertEqual(e.offenePruefung, [.gebuehren, .steuern])
        XCTAssertEqual(e.fraglich(.steuern), 10.55.geldImmer)
        e.setze(.gebuehren, "1")
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, 10.55, accuracy: 0.001)
        e.setze(.gebuehren, "12")
        XCTAssertEqual(e.offenePruefung, [.steuern], "12 passt nicht: Die Steuer ist wieder offen")
        XCTAssertTrue(e.istLeer(.steuern))
        e.setze(.gebuehren, 1.0.feld())
        XCTAssertEqual(e.offenePruefung, [])
        // Was der Nutzer selbst eingetragen hat, bleibt.
        e.setze(.steuern, "9")
        e.setze(.gebuehren, "2")
        XCTAssertEqual(e.zahl(.steuern), 9)
    }

    // MARK: H4

    /// Eine Steuerseite, die nicht aufgeht, und „vor Steuern“ unlesbar: trotzdem fragen.
    func testBrokenTaxPageAloneAsksForTheTax() {
        let beleg = vorSteuern.replacingOccurrences(of: " vor Steuern:", with: "").replacingOccurrences(of: "\nDen Endbetrag finden Sie auf der separaten Steuermitteilung.", with: "")
        XCTAssertEqual(lies(beleg).offenePruefung, [])
        let e = lies(beleg + "\nSteuerliche Behandlung: Verkauf Aktie vom 18.11.2026\nStk. 20 SIEMENS AG , WKN / ISIN: 723610 / DE0007236101\nZu Ihren Gunsten vor Steuern: EUR 4.416,10\nKapitalertragsteuer EUR -1O0,00\nZu Ihren Gunsten nach Steuern: EUR 4.310,60")
        XCTAssertEqual(e.offenePruefung, [.steuern])
        XCTAssertFalse(e.vorSteuern, "auf der Abrechnung steht es nicht zu lesen, also sagt es auch die App nicht")
        // Andere Banken erklären unter derselben Überschrift nur, was schon abgezogen ist.
        XCTAssertEqual(lies(beleg + "\nSTEUERLICHE BEHANDLUNG\nBruttogewinn 17,20 EUR\nSTEUERBEMESSUNGSGRUNDLAGE 0,00 EUR").offenePruefung, [])
    }

    /// Ein Betrag, der selbst mit dem Kurs umgerechnet ist, beweist dessen Richtung nicht.
    func testConvertedAmountDoesNotProveTheRate() {
        XCTAssertNotNil(lies(DemoDaten.dollarText).gedruckterKurs)
        let verlesen = lies(DemoDaten.dollarText.replacingOccurrences(of: "19.97 EUR", with: "79.91 EUR"))
        XCTAssertNil(verlesen.gedruckterKurs)
        XCTAssertTrue(verlesen.nenntKurs)
        XCTAssertNil(verlesen.fraglich(.betrag), "umgerechnet steht der Betrag nicht auf dem Beleg")
        XCTAssertTrue(verlesen.istLeer(.betrag))
    }
}
