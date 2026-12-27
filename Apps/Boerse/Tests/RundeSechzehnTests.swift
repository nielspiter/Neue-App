import XCTest
@testable import Boerse

// Runde 16: Eine Stückzahl ist nie der Kurswert, ein Nennwert oder eine Ziffernfolge aus einer Kennung, und der Umrechnungskurs wird auch
// „EURUSD“ geschrieben gefunden. Alle Belege sind erfunden.

@MainActor
final class RundeSechzehnTests: XCTestCase {
    private func lies(_ text: String, heim: String = "EUR") -> Entwurf {
        let heute = DokumentLeser.kalender.date(from: DateComponents(year: 2027, month: 1, day: 15, hour: 12))!
        return Entwurf(erkannt: DokumentLeser.parse(text: text, heim: heim, heute: heute), quelltext: text)
    }

    private func abrechnung(_ verkauf: Bool, _ zeilen: String) -> String {
        """
        Wertpapierabrechnung \(verkauf ? "Verkauf" : "Kauf")
        Nr. 1234567/1 \(verkauf ? "Verkauf" : "Kauf") MUSTER AG (DE0007100000/710000)
        Valuta 03.11.2026
        \(zeilen)
        """
    }

    // MARK: M1

    /// Alle Schreibweisen von „Ausgeführt … St.  Kurswert …“, in jedem Land: Die Stückzahl steht vor „St.“, nie dahinter.
    func testPieceCountIsNeverTheMarketValue() {
        let faelle: [(zeilen: String, verkauf: Bool, stueck: Double, kurswert: Double)] = [
            ("Ausgeführt : 20 St.  Kurswert : 500,00 EUR\nKurs : 25,000000 EUR  Provision : 5,90 EUR\nEndbetrag : -505,90 EUR", false, 20, 500),
            ("Ausgeführt     20 St.        Kurswert     500,00 EUR\nKurs    25,000000 EUR   Provision    5,90 EUR\nEndbetrag   -505,90 EUR", false, 20, 500),
            ("Ausgeführt     12,345678 St.        Kurswert     EUR 1.000,00\nKurs    81,000000 EUR   Provision\nEndbetrag   EUR -1.000,00", false, 12.345678, 1000),
            ("Ausgeführt     0,008 St.        Kurswert     EUR 1,00\nKurs    125,000000 EUR   Provision\nEndbetrag   EUR 1,00", true, 0.008, 1),
            ("Ausgeführt : 4.400 St.  Kurswert : 55.000,00 EUR\nKurs : 12,500000 EUR  Provision : 5,90 EUR\nEndbetrag : 54.994,10 EUR", true, 4400, 55_000),
            ("Ausgeführt : 1.520 St.  Kurswert : 7.600,00 EUR\nKurs : 5,000000 EUR  Provision : 9,90 EUR\nEndbetrag : -7.609,90 EUR", false, 1520, 7600),
            ("Ausgeführt     10 St.\nKurs   4,500000 EUR   Kurswert    EUR 45,00\nEndbetrag   EUR -50,90", false, 10, 45),
        ]
        for f in faelle {
            for heim in ["EUR", "CHF"] {
                let e = lies(abrechnung(f.verkauf, f.zeilen), heim: heim)
                XCTAssertEqual(e.gelesenes?.stueck ?? 0, f.stueck, accuracy: 0.000_001, "\(heim) \(f.zeilen)")
                if let steht = e.zahl(.stueck), steht != 0 { XCTAssertEqual(steht, f.stueck, accuracy: 0.000_001, "\(heim) \(f.zeilen)") }
                if let v = e.fraglich(.stueck) { XCTAssertEqual(v, f.stueck.eingabe, "\(heim) \(f.zeilen)") }
                XCTAssertNotEqual(e.zahl(.stueck), f.kurswert, "\(heim) \(f.zeilen)")
            }
        }
    }

    /// Kennt der Leser die Schreibweise nicht und hält den Kurswert für die Stückzahl, bleibt das Feld leer: Die App fragt und schlägt nichts vor.
    func testUnprovenPieceCountIsAskedNotSuggested() {
        for heim in ["CHF", "EUR"] {
            var e = lies(abrechnung(false, "Stück Kurswert 500,00 EUR\nKurs 25,000000 EUR\nEndbetrag 505,90 EUR"), heim: heim)
            XCTAssertTrue(e.istLeer(.stueck), heim)
            XCTAssertTrue(e.offenePruefung.contains(.stueck), heim)
            XCTAssertNil(e.fraglich(.stueck), heim)
            guard heim == "CHF" else { continue }
            e.setze(.betrag, 465.0.feld())
            XCTAssertNil(e.vorschlag(.kurs))
            XCTAssertFalse(e.darfSpeichern)
        }
    }

    /// Nennwert einer Anleihe und Ziffern aus ISIN oder WKN sind keine Stückzahl.
    func testNominalAndIdentifiersAreNotPieceCounts() {
        for (zeile, ziffern) in [("Nominale ISIN: US91234QAS75 WKN: A0XYZM Kurs", 91_234.0), ("Nominale ISIN: USU5432TAE20 WKN: 123456 Kurs", 5432)] {
            let beleg = """
            Wertpapierabrechnung Kauf
            \(zeile)
            USD 1.000,00 6,75 % 104,00 %
            Muster Anleihe
            Kurswert Umrechnungskurs USD/EUR: 1,0800 EUR 962,96
            Zu Lasten Konto 1234 Valuta: 21.11.2026 EUR 962,96
            """
            for heim in ["EUR", "CHF"] {
                let e = lies(beleg, heim: heim)
                XCTAssertTrue(e.istLeer(.stueck), heim)
                XCTAssertTrue(e.offenePruefung.contains(.stueck), heim)
                XCTAssertNotEqual(e.gelesenes?.stueck, ziffern, heim)
                XCTAssertNotEqual(e.fraglich(.stueck), ziffern.eingabe, heim)
            }
        }
    }

    /// Gegenprobe: Geht Stück × Kurs in der gedruckten Währung auf, bleibt die Stückzahl ohne Frage stehen.
    func testProvenPieceCountInForeignCurrencyIsNotAsked() {
        let beleg = "Wertpapierabrechnung Kauf\nMuster Corp.\nISIN US0378331005\nHandelstag 03.11.2026\nStück 10\nKurs 100,00 USD\nKurswert 1.000,00 USD\nEndbetrag 1.000,00 USD"
        for heim in ["EUR", "CHF"] {
            let e = lies(beleg, heim: heim)
            XCTAssertEqual(e.zahl(.stueck), 10, heim)
            XCTAssertFalse(e.offenePruefung.contains(.stueck), heim)
        }
    }

    // MARK: M2 und K1

    private func dollarBeleg(_ kurszeile: String) -> String {
        "Dividendengutschrift\nMuster Corp.\nISIN US0378331005\nZahltag 25.11.2026\nStück 100\nDividende pro Stück USD 1,00\nBruttobetrag USD 100,00\nAusmachender Betrag USD 100,00\n\(kurszeile)\nKontowährung EUR"
    }

    /// „EURUSD“ ist dasselbe Paar wie „EUR/USD“, auch wenn anderswo auf dem Beleg Franken stehen.
    func testPairWithoutSlashIsRead() throws {
        for zeile in ["Devisenkurs EURUSD 1,0850", "Devisenkurs EUR/USD 1,0850"] {
            for hinweis in ["", "\nHinweis Kosten in CHF"] {
                let e = lies(dollarBeleg(zeile + hinweis))
                XCTAssertEqual(try XCTUnwrap(e.zahl(.betrag), zeile + hinweis), 92.17, accuracy: 0.011, zeile + hinweis)
            }
        }
        XCTAssertNil(lies(dollarBeleg("Devisenkurs EURCHF 0,9400")).gedruckterKurs)
    }

    /// Ein Kurs ohne Paar neben einer dritten Währung wird nicht verwendet, aber die App sagt auch nicht, er fehle.
    func testRateWithoutPairIsUnsureNotMissing() {
        let e = lies(dollarBeleg("Devisenkurs 1,0850\nHinweis Kosten in CHF"))
        XCTAssertTrue(e.istLeer(.betrag))
        XCTAssertTrue(e.offenePruefung.contains(.betrag))
        XCTAssertTrue(e.nenntKurs)
        XCTAssertFalse(e.ohneKurs(.betrag))
        let ohne = lies(dollarBeleg("Hinweis Kosten in CHF"))
        XCTAssertFalse(ohne.nenntKurs)
        XCTAssertTrue(ohne.ohneKurs(.betrag))
    }

    /// Mehrere Paare in einer Zeile: Jeder Kurs gehört zu seinem Paar, gleich ob er davor oder dahinter steht.
    func testEveryRateBelongsToItsOwnPair() throws {
        for zeile in ["Devisenkurse EUR/CHF 0,9400 EUR/USD 1,0850", "Devisenkurse EUR/USD 1,0850 EUR/CHF 0,9400",
                      "Devisenkurse 0,9400 EUR/CHF 1,0850 EUR/USD", "Devisenkurse 1,0850 EUR/USD 0,9400 EUR/CHF"] {
            let e = lies(dollarBeleg(zeile))
            XCTAssertEqual(try XCTUnwrap(e.gelesenes?.umrechnung, zeile), 1 / 1.085, accuracy: 0.000_01, zeile)
            XCTAssertEqual(try XCTUnwrap(e.zahl(.betrag), zeile), 92.17, accuracy: 0.011, zeile)
        }
        // Eine Zahl zu wenig: Welches Paar sie meint, bliebe geraten.
        XCTAssertNil(lies(dollarBeleg("Devisenkurse EUR/CHF EUR/USD 0,9400")).gedruckterKurs)
    }

    // MARK: K2

    /// Teilausführungen: Die Summenzeile nennt Stückzahl und fremden Betrag. Wer ihn als Euro einträgt, wird gewarnt.
    func testTotalOfPartialExecutionsWarns() throws {
        let beleg = """
        Wertpapierkauf
        Geschäftstag : 02.12.2026
        Muster Holdings PLC GB00B63H8491
        Handelszeit Nennwert Zum Kurs von Kurswert
         10:33 St. 1.000 GBP 7,12 GBP 7.120,00
         10:33 St. 5.000 GBP 7,12 GBP 35.600,00
         Summe St. 6.000 GBP 7,12 GBP 42.720,00
        Ausmachender Betrag GBP 42.948,67
        Umrechn. zum Dev. kurs 0,850000 vom 03.12.2026 : EUR 50.527,85
        """
        var e = lies(beleg)
        XCTAssertEqual(e.gelesenes?.stueck, 6000)
        e.setze(.betrag, 42_720.0.feld())
        let warnung = try XCTUnwrap(e.inFremderWaehrung)
        XCTAssertEqual(warnung.feld, .betrag)
        XCTAssertEqual(warnung.waehrung, "GBP")
    }
}
