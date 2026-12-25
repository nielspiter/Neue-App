import XCTest
@testable import Boerse

// Runde 11: Ein Betrag gilt nur, wenn er sich selbst beweist. Alle Belege sind erfunden; nur ihr Aufbau folgt dem, was Banken drucken.

@MainActor
final class RundeElfTests: XCTestCase {
    private let sap = "DE0007164600"

    private func tag(_ jahr: Int, _ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: jahr, month: monat, day: t, hour: 12))!
    }

    private func lies(_ text: String, heute: Date? = nil) -> Entwurf {
        Entwurf(erkannt: DokumentLeser.parse(text: text, heim: "EUR", heute: heute ?? tag(2027, 1, 15)), quelltext: text)
    }

    private func verkauf(_ abzuege: String) -> String {
        """
        ORDERABRECHNUNG
        VERKAUF AM 25.08.2026 UM 09:25:18 MUSTERBÖRSE
        SIEMENS AG 723610 DE0007236101
        ST 20,00000
        Preis pro Anteil 100,000000 EUR
        Kurswert 2.000,00 EUR
        abzgl. Grundgebühr 4,00 EUR

        """ + abzuege + "\nValuta 27.08.2026"
    }

    private func kauf(_ zusatz: String) -> String {
        "Wertpapierabrechnung Kauf\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\n" + zusatz
    }

    // MARK: F1

    /// Zwei Inhaber: Jede Steuer steht zweimal da, und nur alle vier Zeilen ergeben die Summe „zugunsten Konto-Nr.“.
    func testTaxPerHolderIsAddedUp() {
        let steuern = "abzgl. Kapitalertragssteuer anteilig 50,00% 25,00% 200,00 EUR 50,00 EUR\nabzgl. Solidaritätszuschlag 5,50% 50,00 EUR 2,75 EUR\n"
        let e = lies(verkauf(steuern + steuern + "zugunsten Konto-Nr. 0123456789 1.890,50 EUR"))
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, 105.50, accuracy: 0.001)
        XCTAssertEqual(e.buchung.gebuehren, 4, accuracy: 0.001)
        // Dieselben Zeilen ohne lesbare Summe: Nichts wird still gespeichert.
        let ohne = lies(verkauf(steuern + steuern))
        XCTAssertEqual(ohne.offenePruefung, [.gebuehren, .steuern])
        XCTAssertNotNil(ohne.wasFehlt)
    }

    /// Eine Gebühr mit unbekanntem Namen: Die Summe verrät sie.
    func testKnownAndUnknownFeeNames() {
        let bekannt = lies(verkauf("abzgl. Handelsplatzkosten 2,00 EUR\nzugunsten Konto-Nr. 0123456789 1.994,00 EUR"))
        XCTAssertEqual(bekannt.offenePruefung, [])
        XCTAssertEqual(bekannt.buchung.gebuehren, 6, accuracy: 0.001)
        var fremd = lies(verkauf("abzgl. Zauberkosten 2,00 EUR\nzugunsten Konto-Nr. 0123456789 1.994,00 EUR"))
        XCTAssertEqual(fremd.offenePruefung, [.gebuehren, .steuern])
        fremd.setze(.gebuehren, 6.0.feld())
        XCTAssertEqual(fremd.offenePruefung, [], "sobald es aufgeht, ist beides bewiesen")
        // Auch wenn die Summe selbst anders heißt als alles, was die App kennt.
        let ohneNamen = lies(verkauf("abzgl. Zauberkosten 2,00 EUR\nEs bleiben 1.994,00 EUR"))
        XCTAssertEqual(ohneNamen.offenePruefung, [.gebuehren, .steuern])
    }

    /// „USD / EUR“ gemeint als Dollar je Euro. Alle Beträge stehen auch in Euro da: Es gelten die gedruckten, und nichts bleibt offen.
    func testForeignDividendUsesThePrintedEuroAmounts() {
        let text = """
        Dividendengutschrift
        APPLE INC. 865985 US0378331005
        25 Stück
        Dividende pro Stück 0,60 USD Schlusstag 17.12.2025
        Brutto in USD 15,00 USD
        abzgl. Quellensteuer 15,00 % von 15,00 USD 2,25 USD
        Zwischensumme in USD 12,75 USD
        Devisenkurs 1,200000 USD / EUR
        Brutto in EUR 12,50 EUR
        Quellensteuer in EUR 1,88 EUR
        abzgl. Kapitalertragsteuer 25,00 % von 5,00 EUR 1,25 EUR
        abzgl. Solidaritätszuschlag 5,50 % von 1,25 EUR 0,06 EUR
        Netto zugunsten IBAN DE00 0000 0000 0000 0000 00 9,31 EUR
        Valuta 09.01.2026 BIC MUSTDEXXX
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.betrag), 12.50)
        XCTAssertEqual(e.buchung.quellensteuer, 1.88, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 1.31, accuracy: 0.001)
        XCTAssertEqual(e.zahl(.kurs) ?? 0, 0.50, accuracy: 0.001)
        XCTAssertEqual(e.umrechnung ?? 0, 1 / 1.2, accuracy: 0.0001, "angezeigt in der Richtung, die passt")
    }

    /// „Zu Gunsten IBAN“, ausländische KESt in Dollar, die übrige in Euro, dazu Umsatzsteuer auf die Provision.
    func testAustrianDividendWithTwoTaxesAndVat() {
        let text = """
        Wir haben für Sie am 15.04.2026 unten angeführtes Geschäft abgerechnet:
        Dividendengutschrift
        200 Stk
        Titel: IE00BK5BQT80 Muster World ETF
        Ertrag: 0,50 USD
        Bruttoertrag: 100,00 USD
        KESt ausländische Dividende: -1,25 USD
        98,75 USD
        Devisenkurs: 1,2500 (09.04.2026) 79,00 EUR
        KESt: -9,00 EUR
        Inkassogebühr: -1,50 EUR
        Umsatzsteuer: -0,30 EUR
        Zu Gunsten IBAN AT00 0000 0000 0000 0000 68,20 EUR
        Valuta 15.04.2026
        """
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.zahl(.betrag) ?? 0, 80, accuracy: 0.001)
        XCTAssertEqual(e.buchung.steuern, 10, accuracy: 0.001)
        XCTAssertEqual(e.buchung.gebuehren, 1.80, accuracy: 0.001)
        // Fehlt die KESt in Euro auf dem Foto, stimmt die Summe nicht mehr: fragen.
        let luecke = lies(text.replacingOccurrences(of: "KESt: -9,00 EUR\n", with: ""))
        XCTAssertTrue(Set(luecke.offenePruefung).isSuperset(of: [.gebuehren, .steuern, .quellensteuer]))
    }

    /// Kein Beleg ohne Summe wird ohne Frage nach den Abzügen gespeichert.
    func testWithoutATotalEveryDeductionIsAsked() {
        XCTAssertEqual(lies(kauf("Provision EUR 5,00")).offenePruefung, [.gebuehren])
        XCTAssertEqual(lies(kauf("")).offenePruefung, [.gebuehren])
        XCTAssertEqual(lies(kauf("Provision EUR 5,00").replacingOccurrences(of: "Kauf", with: "Verkauf")).offenePruefung, [.gebuehren, .steuern])
        let dividende = "Dividendengutschrift\nSiemens AG\nISIN DE0007236101\nStück 10\nDividende pro Stück EUR 2,00\nZahltag 18.11.2026\nBruttobetrag EUR 20,00\nKapitalertragsteuer EUR 5,00"
        XCTAssertEqual(lies(dividende).offenePruefung, [.gebuehren, .steuern, .quellensteuer])
        XCTAssertEqual(lies(dividende + "\nZu Ihren Gunsten EUR 15,00").offenePruefung, [])
    }

    /// Eine Zwischensumme ist kein Beweis: Dahinter steht noch eine Gebühr oder eine andere Summe.
    func testSubtotalProvesNothing() {
        XCTAssertEqual(lies(kauf("Gesamt EUR 1.000,00\nProvision EUR 5,00")).offenePruefung, [.gebuehren])
        XCTAssertEqual(lies(kauf("Gesamt EUR 1.000,00\nEndbetrag EUR 1.005,00")).offenePruefung, [.gebuehren])
        // Eine Kontonummer hinter der Beschriftung ist keine Summe.
        XCTAssertNil(lies(kauf("Zu Lasten Konto-Nr. 0123 456 789")).abgleich)
    }

    /// Ein verlesener Kurswert fällt auf, auch wenn er nur um Cents danebenliegt.
    func testMisreadAmountIsAsked() {
        let e = lies(kauf("Ausmachender Betrag EUR 1.000,00").replacingOccurrences(of: "Kurswert EUR 1.000,00", with: "Kurswert EUR 1.000,03"))
        XCTAssertTrue(e.offenePruefung.contains(.betrag))
        // Ein auf zwei Stellen gedruckter Kurs darf den Kurswert um so viel verfehlen, wie er gerundet ist.
        XCTAssertTrue(DokumentLeser.ergibt(stueck: 16, kurs: 0.02, betrag: 0.34))
        XCTAssertFalse(DokumentLeser.ergibt(stueck: 16, kurs: 0.02, betrag: 0.34, genau: true))
        XCTAssertFalse(DokumentLeser.ergibt(stueck: 0.5, kurs: 100, betrag: 50.03))
    }

    /// Steuerausgleich auf Seite 2 mit eigener Gutschrift: Beides kam an. Ohne die zweite Summe wird nach der Steuer gefragt.
    func testLossCompensationAfterTheTotal() {
        let text = kauf("Provision EUR 5,00\nAusmachender Betrag EUR 995,00\nSteuerliche Ausgleichrechnung\nKapitalertragsteuer 25 % auf 40,00 EUR 10,00 EUR")
            .replacingOccurrences(of: "Kauf", with: "Verkauf")
        let e = lies(text + "\nSolidaritätszuschlag 5,5 % auf 10,00 EUR 0,55 EUR\nAusmachender Betrag EUR 10,55")
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, -10.55, accuracy: 0.001)
        XCTAssertTrue(e.steuerGutgeschrieben)
        XCTAssertEqual(e.abgleich?.passt, true)
        XCTAssertEqual(lies(text).offenePruefung, [.steuern])
    }

    /// Ein Rabatt mindert die Gebühr. Ein Nachlass auf den Kurs lässt sich nicht zuordnen: fragen.
    func testDiscounts() {
        let rabatt = lies(kauf("Provision EUR 9,00\nProvisions-Rabatt EUR -4,00\nAusmachender Betrag EUR 1.005,00"))
        XCTAssertEqual(rabatt.offenePruefung, [])
        XCTAssertEqual(rabatt.buchung.gebuehren, 5, accuracy: 0.001)
        XCTAssertEqual(lies(kauf("Preisnachlass EUR -5,00\nAusmachender Betrag EUR 995,00")).offenePruefung, [.betrag, .gebuehren])
    }

    /// War nur der Kurs nicht zu lesen, prüft ihn die Eingabe gegen Stück und Kurswert; passt es nicht, ist auch die Stückzahl offen.
    func testEnteredPriceChecksThePieces() {
        var e = lies(kauf("Ausmachender Betrag EUR 1.000,00").replacingOccurrences(of: "Kurs EUR 100,00\n", with: ""))
        XCTAssertEqual(e.offenePruefung, [.kurs])
        e.setze(.kurs, 125.0.feld())
        XCTAssertEqual(e.offenePruefung, [.stueck])
        e.setze(.stueck, "8")
        XCTAssertEqual(e.offenePruefung, [])
        // Verlesene Stückzahl berichtigt: Der Kurs ist damit auch bewiesen.
        var zwei = lies(kauf("Ausmachender Betrag EUR 1.000,00").replacingOccurrences(of: "Stück 10", with: "Stück 18"))
        XCTAssertEqual(zwei.offenePruefung, [.stueck, .kurs])
        zwei.setze(.stueck, "10")
        XCTAssertEqual(zwei.offenePruefung, [])
    }

    /// Die gewählte Art entscheidet, was zählt: Der Beleg wird damit neu gelesen und neu geprüft.
    func testChosenKindReadsTheSlipAgain() {
        var e = lies("Muster Bank\nSiemens AG\nISIN DE0007236101\nSchlusstag 18.11.2026\nStück 10\nKurs EUR 100,00\nKurswert EUR 1.000,00\nProvision EUR 5,00\nKapitalertragsteuer EUR 20,00\nAusmachender Betrag EUR 975,00")
        XCTAssertTrue(e.istLeer(.art))
        e.waehle(art: .verkauf)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertEqual(e.buchung.steuern, 20)
        // „Zu Ihren Gunsten“ passt nicht zu einem Kauf, und geht es nur als Verkauf auf, ist die Art fraglich.
        XCTAssertTrue(lies(kauf("Zu Ihren Gunsten EUR 1.000,00")).offenePruefung.contains(.art))
        XCTAssertTrue(lies(kauf("Provision EUR 5,00\nEndbetrag EUR 995,00")).offenePruefung.contains(.art))
    }

    /// Gespeicherte Zeilen nennen die Art nicht: Brutto und Umrechnung werden trotzdem erkannt, damit das Belegblatt die richtige Zeile markiert.
    func testLinesWithoutAKindStillNameTheirAmounts() {
        let e = DokumentLeser.parse(text: "Bruttobetrag USD 25,00\nDevisenkurs EUR/USD 1,2500\nAusmachender Betrag EUR 17,00", heim: "EUR")
        XCTAssertNil(e.art)
        XCTAssertEqual(e.bruttobetrag ?? 0, 20, accuracy: 0.001)
        XCTAssertEqual(e.zeileBrutto, 0)
        XCTAssertEqual(e.zeileAusmachend, 2)
    }

    // MARK: F2

    private func zweiter(_ stueck: Int = 3) -> String {
        "Wertpapierabrechnung Kauf\nSAP SE\nISIN DE0007164600\nSchlusstag 19.11.2026\nStück \(stueck)\nKurs EUR 200,00\nKurswert EUR \(stueck * 200),00\nProvision EUR 5,00\nAusmachender Betrag EUR \(stueck * 200 + 5),00"
    }

    private func dokument(_ seiten: [String]) -> DokumentLeser.GelesenesDokument {
        var d = DokumentLeser.GelesenesDokument(text: seiten.joined(separator: "\n"), seitentexte: seiten)
        for (nummer, seite) in seiten.enumerated() {
            d.seiten.append(UIImage())
            d.zeilen += seite.components(separatedBy: "\n").map { DokumentLeser.GeleseneZeile(text: $0, rahmen: .zero, seite: nummer) }
        }
        return d
    }

    /// Zwei Belege nacheinander gescannt: Es werden zwei, jeder mit seinen Zeilen.
    func testTwoSlipsInOneScanBecomeTwo() {
        let erster = kauf("Provision EUR 5,00\nAusmachender Betrag EUR 1.005,00")
        let belege = DokumentLeser.belege(in: dokument([erster, "Seite 2\nHinweise zur Abrechnung", zweiter()]), heim: "EUR")
        XCTAssertEqual(belege.count, 2)
        XCTAssertEqual(belege.map { lies($0.text).isin }, ["DE0007236101", sap])
        XCTAssertEqual(belege[0].seitentexte.count, 2, "die Rückseite bleibt beim ersten")
        XCTAssertEqual(lies(belege[1].text).buchung.stueck, 3)
        XCTAssertEqual(belege[1].zeilen.map(\.text), zweiter().components(separatedBy: "\n"))
        // Zweimal dasselbe Papier, aber zwei Käufe.
        XCTAssertEqual(DokumentLeser.gruppen(seiten: [zweiter(3), zweiter(4)], heim: "EUR"), [[0], [1]])
    }

    /// Eine Abrechnung über zwei Seiten bleibt eine, auch wenn die zweite Kennung, Steuern und eine kleine Erstattung nennt.
    func testOneSlipOverTwoPagesStaysOne() {
        let seite1 = kauf("Provision EUR 5,00\nAusmachender Betrag EUR 1.005,00")
        for seite2 in ["Seite 2\nISIN DE0007236101\nKapitalertragsteuer EUR 0,00\nAusmachender Betrag EUR 12,00", "Verrechnungstöpfe 2026\nNachher 0,00 0,00", seite1] {
            XCTAssertEqual(DokumentLeser.gruppen(seiten: [seite1, seite2], heim: "EUR"), [[0, 1]], seite2)
        }
        let einer = dokument([seite1])
        XCTAssertEqual(DokumentLeser.belege(in: einer, heim: "EUR").count, 1)
    }

    /// Zwei Belege auf einem Foto lassen sich nicht trennen: Die App sagt es, statt einen zu verschlucken.
    func testTwoSlipsOnOnePageAreReported() {
        let beide = kauf("Provision EUR 5,00\nAusmachender Betrag EUR 1.005,00") + "\n" + zweiter()
        XCTAssertTrue(DokumentLeser.mehrereBelege(beide))
        XCTAssertFalse(DokumentLeser.mehrereBelege(zweiter()))
        XCTAssertFalse(DokumentLeser.mehrereBelege("Depotauszug\nISIN DE0007236101 10 Stück\nISIN DE0007164600 3 Stück"))
    }

    // MARK: F5

    /// Den 31.02. gibt es nicht, und gehandelt wird nicht in der Zukunft.
    func testImpossibleAndFutureDaysAreAsked() {
        let summe = "Ausmachender Betrag EUR 1.000,00"
        let unmoeglich = lies(kauf(summe).replacingOccurrences(of: "18.11.2026", with: "31.02.2026"))
        XCTAssertEqual(unmoeglich.offenePruefung, [.datum])
        XCTAssertNil(unmoeglich.datum, "nicht still der 3. März")
        XCTAssertEqual(lies(kauf(summe), heute: tag(2026, 11, 10)).offenePruefung, [.datum])
        XCTAssertEqual(lies(kauf(summe), heute: tag(2026, 11, 18)).offenePruefung, [])
        // Ein Zahltag in den nächsten Tagen ist üblich.
        let dividende = "Dividendengutschrift\nSiemens AG\nISIN DE0007236101\nStück 10\nDividende pro Stück EUR 2,00\nZahltag 18.11.2026\nBruttobetrag EUR 20,00\nZu Ihren Gunsten EUR 20,00"
        XCTAssertEqual(lies(dividende, heute: tag(2026, 11, 15)).offenePruefung, [])
        XCTAssertEqual(lies(dividende, heute: tag(2026, 5, 15)).offenePruefung, [.datum])
    }

    /// Ein Storno ist kein neuer Kauf.
    func testReversalAsksForTheKind() {
        var e = lies("Storno der " + kauf("Ausmachender Betrag EUR 1.000,00"))
        XCTAssertEqual(e.offenePruefung, [.art])
        XCTAssertTrue(e.storno)
        e.bestaetigt.insert(.art)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertFalse(lies(kauf("Ausmachender Betrag EUR 1.000,00\nBei Stornierung ist die Bank verpflichtet, die Bescheinigung zurückzufordern.")).storno)
    }

    /// „2026-01-21“ und die Valuta unter einem Spaltenkopf.
    func testDayUnderAColumnHead() {
        let text = "Dividende mit dem Ex-Tag 15.01.2026.\nPOSITION ANZAHL ERTRÄGNIS BETRAG\nSiemens AG 10 Stk. 2,00 EUR 20,00 EUR\nISIN: DE0007236101\nGESAMT 20,00 EUR\nVERRECHNUNGSKONTO VALUTA BETRAG\nXX 2026-01-21 20,00 EUR"
        let e = lies(text)
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertTrue(DokumentLeser.kalender.isDate(e.datum ?? .distantPast, inSameDayAs: tag(2026, 1, 21)))
    }
}
