import XCTest
@testable import Boerse

// Runde 14: umgerechnete Beträge sagen, woher sie kommen, Abzüge passen zur Summe, und neben dem Band rutscht kein Betrag unter den Namen.
// Alle Belege sind erfunden.

@MainActor
final class RundeVierzehnTests: XCTestCase {
    private func lies(_ text: String, heim: String = "EUR") -> Entwurf {
        let heute = DokumentLeser.kalender.date(from: DateComponents(year: 2027, month: 1, day: 15, hour: 12))!
        return Entwurf(erkannt: DokumentLeser.parse(text: text, heim: heim, heute: heute), quelltext: text)
    }

    private let verkauf = """
    Wertpapier Abrechnung Verkauf
    Siemens AG
    ISIN DE0007236101
    Schlusstag 18.11.2026
    Stück 75
    Ausführungskurs 27,80 EUR
    Kurswert 2.085,00 EUR
    Provision 10,00- EUR
    Abwicklungskosten Börse 0,06- EUR
    Transaktionsentgelt Börse 1,55- EUR
    Maklercourtage 0,0800 % vom Kurswert 1,67- EUR
    Kapitalertragsteuer 25,00% auf 78,53 EUR 19,63- EUR
    Solidaritätszuschlag 5,50% auf 19,63 EUR 1,07- EUR
    Ausmachender Betrag 2.051,02 EUR
    """

    // MARK: J1

    /// Auch die Summe steht nur in Dollar da: Die Seite nennt Rechnung, Kurs und die Zahl, die auf dem Beleg steht.
    func testConvertedAmountSaysWhereItComesFrom() throws {
        let e = lies(DemoDaten.dollarOffenText)
        XCTAssertEqual(e.fremdwaehrung, "USD")
        XCTAssertTrue(e.offenePruefung.contains(.betrag))
        XCTAssertFalse(e.istLeer(.betrag))
        XCTAssertNil(e.gedruckterKurs, "die Richtung ist nicht bewiesen, also behauptet die App sie nicht")
        let h = try XCTUnwrap(e.herleitung(.betrag))
        XCTAssertEqual(h.original, 30.0.feld() + " USD")
        XCTAssertEqual(h.kurs, 1.1348.feld(2...8))
        XCTAssertEqual(h.rechnung, 30.0.feld() + " USD ÷ " + 1.1348.feld(2...8) + " = " + 26.44.geldImmer)
        let quelle = try XCTUnwrap(e.herleitung(.quellensteuer))
        XCTAssertEqual(quelle.rechnung, 4.5.feld() + " USD ÷ " + 1.1348.feld(2...8) + " = " + 3.97.geldImmer)
        XCTAssertTrue(e.zeigtUmgerechnetes)
        XCTAssertNil(e.inFremderWaehrung)
    }

    /// Wer die Dollar abschreibt, wird gewarnt, beim Betrag, bei den Abzügen und auch bei der Summe.
    func testForeignNumberIsNotTakenForEuros() throws {
        var e = lies(DemoDaten.dollarOffenText)
        for falsch in [30.0, 25.5] {
            e.setze(.betrag, falsch.feld())
            let warnung = try XCTUnwrap(e.inFremderWaehrung)
            XCTAssertEqual(warnung.feld, .betrag)
            XCTAssertEqual(warnung.wert, falsch.feld())
            XCTAssertEqual(warnung.waehrung, "USD")
            XCTAssertNil(e.herleitung(.betrag), "das hat die App nicht gerechnet")
        }
        e.setze(.betrag, 26.44.feld())
        XCTAssertNil(e.inFremderWaehrung)
        e.setze(.quellensteuer, 4.5.feld())
        XCTAssertEqual(e.inFremderWaehrung?.feld, .quellensteuer)
        e.setze(.quellensteuer, 3.97.feld())
        XCTAssertNil(e.inFremderWaehrung)
        // Auch ohne Umrechnungskurs, wo die Felder leer bleiben.
        var ohne = lies(DemoDaten.dollarOffenText.replacingOccurrences(of: "Devisenkurs EUR/USD 1,1348\n", with: ""))
        XCTAssertTrue(ohne.istLeer(.betrag))
        XCTAssertNil(ohne.herleitung(.betrag))
        ohne.setze(.betrag, 30.0.feld())
        XCTAssertEqual(ohne.inFremderWaehrung?.feld, .betrag)
        // Auch wenn der Bruttobetrag nirgends einzeln steht.
        var gerechnet = lies(DemoDaten.dollarOffenText.replacingOccurrences(of: "Bruttobetrag 30,00 USD\n", with: ""))
        XCTAssertEqual(gerechnet.herleitung(.betrag)?.original, 12.0.eingabe + " × " + 2.5.feld() + " USD")
        gerechnet.setze(.betrag, 30.0.feld())
        XCTAssertEqual(gerechnet.inFremderWaehrung?.feld, .betrag)
        // Steht dieselbe Zahl auch in Euro da oder ist der Beleg in Euro, warnt nichts.
        var euro = lies(verkauf)
        euro.setze(.betrag, 2085.0.feld())
        XCTAssertNil(euro.inFremderWaehrung)
    }

    /// Umgerechnet, aber die Summe in Euro widerspricht: Der Kurs bleibt unbehauptet, das Feld leer.
    func testContradictedConversionStaysEmpty() {
        let e = lies(DemoDaten.dollarText.replacingOccurrences(of: "19.97 EUR", with: "79.91 EUR"))
        XCTAssertNil(e.gedruckterKurs)
        XCTAssertNil(e.herleitung(.betrag))
        XCTAssertTrue(e.brauchtUmrechnung)
    }

    // MARK: J2

    func testSettlementCostsAreFees() {
        let e = lies(verkauf)
        XCTAssertEqual(e.zahl(.gebuehren) ?? 0, 13.28, accuracy: 0.001)
        XCTAssertEqual(e.offenePruefung, [])
    }

    /// Eine Gebühr, die die App nicht kennt: Die Rückfrage sagt gleich, dass es mit den gelesenen Zahlen nicht aufgeht.
    func testQuestionNamesTheContradiction() throws {
        var e = lies(verkauf.replacingOccurrences(of: "Abwicklungskosten Börse", with: "Sonstiges"))
        XCTAssertEqual(e.fraglich(.gebuehren), 13.22.geldImmer)
        let a = try XCTUnwrap(e.widerspruch(.gebuehren))
        XCTAssertEqual(a.gerechnet, 2051.08, accuracy: 0.001)
        XCTAssertEqual(a.beleg, 2051.02, accuracy: 0.001)
        XCTAssertEqual(e.abgleichSatz, "check.sum.off")
        e.setze(.gebuehren, 13.28.feld())
        XCTAssertNil(e.widerspruch(.steuern), "jetzt geht es auf")
    }

    /// Kauf mit einer unbekannten Gebühr: Zeile und Taste nennen nicht zwei verschiedene Zahlen.
    func testSuggestionAndReadValueNeverContradict() {
        let e = lies("""
        Wertpapierabrechnung Kauf
        Siemens AG
        ISIN DE0007236101
        Schlusstag 18.11.2026
        Stück 5
        Kurs EUR 126,10
        Kurswert EUR 630,50
        Provision EUR 5,00
        Sonstiges EUR 3,00
        Ausmachender Betrag EUR 638,50
        """)
        XCTAssertEqual(e.vorschlag(.gebuehren)?.wert ?? 0, 8, accuracy: 0.001)
        XCTAssertNil(e.fraglich(.gebuehren))
        for feld in PruefFeld.allCases { XCTAssertFalse(e.vorschlag(feld) != nil && e.fraglich(feld) != nil, feld.rawValue) }
    }

    // MARK: J3

    /// Steht die Null schon da, bestätigt „Keine Quellensteuer“ sie.
    func testNoTaxConfirmsAZeroThatIsAlreadyThere() {
        var e = lies("""
        Wertpapierabrechnung Verkauf
        Siemens AG
        ISIN DE0007236101
        Schlusstag 18.11.2026
        Stück 10
        Kurs 200,00 EUR
        Kurswert 2.000,00 EUR
        Provision 9,90 EUR
        Sonstiges 1,10 EUR
        Kapitalertragsteuer 20,00 EUR
        Quellensteuer 0,00 EUR
        """)
        XCTAssertEqual(e.text(.quellensteuer), 0.0.feld())
        XCTAssertTrue(e.offenePruefung.contains(.quellensteuer))
        e.keine(.quellensteuer)
        XCTAssertFalse(e.offenePruefung.contains(.quellensteuer))
        XCTAssertEqual(e.zahl(.quellensteuer), 0)
    }

    // MARK: J4

    /// Die Steuer zählt nicht mit, also spricht der Satz auch nicht von ihr, selbst wenn „vor Steuern“ nicht zu lesen war.
    func testSentenceMatchesWhatWasCounted() {
        var e = lies("""
        Wertpapierabrechnung
        Verkauf
        Geschäftstag: 18.11.2026
        Siemens AG
        WKN/ISIN 723610 DE0007236101
        Stück 20
        Kurs 221,30 EUR
        Kurswert 4.426,00 EUR
        Provision 9,90 EUR
        Zu Ihren Gunsten 4.416,10 EUR
        Steuerliche Behandlung: Verkauf Aktie vom 18.11.2026
        Stk. 20 SIEMENS AG , WKN / ISIN: 723610 / DE0007236101
        Zu Ihren Gunsten vor Steuern: EUR 4.416,10
        Kapitalertragsteuer EUR -1O0,00
        Zu Ihren Gunsten nach Steuern: EUR 4.310,60
        """)
        XCTAssertFalse(e.vorSteuern)
        e.setze(.steuern, 105.5.feld())
        e.setze(.gebuehren, 19.9.feld())
        XCTAssertEqual(e.abgleich?.passt, false)
        XCTAssertEqual(e.abgleich?.gerechnet ?? 0, 4406.10, accuracy: 0.001, "ohne die Steuer gerechnet")
        XCTAssertEqual(e.abgleichSatz, "check.sum.before")
    }

    // MARK: Zeile neben dem Band

    /// Neben dem Band ist der Platz für Name und Betrag nie kleiner als ohne: Kein Betrag springt nach unten, wenn das Band kommt, egal wie lang er ist.
    func testRowHasRoomToSpareNextToTheBand() {
        let voll: CGFloat = 280, neben = voll - DepotView.Bandlage.schmal.platz
        func fest(_ b: CGFloat) -> CGFloat { PositionsZeile.rand + PositionsZeile.rechterRand(b) + 14 + PositionsZeile.luecke(b) + PositionsZeile.pfeilAbstand(b) + 12 }
        XCTAssertGreaterThanOrEqual(neben - fest(neben), voll - fest(voll))
        func weite(_ t: String, _ s: UIFont) -> CGFloat { (t as NSString).size(withAttributes: [.font: s]).width }
        let bedarf = weite("Vanguard FTSE", Stil.uiSchrift(.figtree, .regular, 16)) + weite("10.914,00 €", Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, 16)))
        XCTAssertGreaterThanOrEqual(neben - fest(neben) - bedarf, 4, "Luft für andere Schriftglättung")
        for betrag in ["9,00 €", "914,00 €", "10.914,00 €", "110.914,00 €", "1.110.914,00 €", "10.914,00 CHF", "110.914,00 CHF"] {
            for name in ["Vanguard FTSE All-World", "Münchener Rück AG", "Siemens", "Schweizerische Rückversicherung", "iShares Core MSCI World"] {
                let zeile = [(name: name, betrag: betrag)]
                if !PositionsZeile.untereinander(zeile, breite: voll, mitStrich: true) {
                    XCTAssertFalse(PositionsZeile.untereinander(zeile, breite: neben, mitStrich: true), name + " " + betrag)
                }
            }
        }
    }
}
