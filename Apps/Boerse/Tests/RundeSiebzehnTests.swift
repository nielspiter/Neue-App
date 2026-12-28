import XCTest
import SwiftUI
import SwiftData
@testable import Boerse

// Runde 17: Eine Zahl in der falschen Währung wird dort gelöst, wo sie steht; der Hauptknopf nennt, was fehlt; dieselbe Position hat überall
// dieselbe Farbe; die Stückzahl kommt nie aus einer Adresse, einer Order oder einem Fondsnamen. Alle Belege sind erfunden.

@MainActor
final class RundeSiebzehnTests: XCTestCase {
    private func lies(_ text: String, heim: String = "EUR") -> Entwurf {
        let heute = DokumentLeser.kalender.date(from: DateComponents(year: 2027, month: 1, day: 15, hour: 12))!
        let zeilen = text.components(separatedBy: "\n").map { DokumentLeser.GeleseneZeile(text: $0, rahmen: .zero, seite: 0) }
        return Entwurf(erkannt: DokumentLeser.parse(text: text, heim: heim, heute: heute), quelltext: text, zeilen: zeilen)
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    // MARK: E1

    /// Der Dollarbetrag steht als Euro da: Die App kennt den richtigen Wert vom Beleg, bietet genau ihn an, und gespeichert wird bis dahin nicht.
    func testWrongCurrencyIsSolvedAtTheField() throws {
        var e = lies(DemoDaten.dollarOffenText)
        for feld in e.offenePruefung where feld != .betrag { e.bestaetige(feld) }
        e.setze(.betrag, 30.0.feld())
        XCTAssertEqual(e.inFremderWaehrung?.feld, .betrag)
        XCTAssertEqual(e.frage(nil), .betrag, "die falsche Zahl ist die offene Frage")
        XCTAssertFalse(e.darfSpeichern)
        XCTAssertGreaterThan(e.offeneZahl, 0)
        XCTAssertEqual(e.bandStellen(.betrag).first?.text.contains("30,00 USD"), true)
        let richtig = try XCTUnwrap(e.richtigerWert(.betrag))
        XCTAssertEqual(richtig, 26.44, accuracy: 0.001)
        e.setze(.betrag, richtig.feld())
        XCTAssertNil(e.inFremderWaehrung)
        XCTAssertNil(e.richtigerWert(.betrag))
        XCTAssertTrue(e.darfSpeichern)
    }

    /// Ohne Umrechnungskurs auf dem Beleg weiß die App den richtigen Betrag nicht: Sie nennt keinen.
    func testUnknownAmountIsNeverOffered() {
        var e = lies(DemoDaten.dollarOffenText.replacingOccurrences(of: "Devisenkurs EUR/USD 1,1348\n", with: ""))
        e.setze(.betrag, 30.0.feld())
        XCTAssertEqual(e.inFremderWaehrung?.feld, .betrag)
        XCTAssertNil(e.richtigerWert(.betrag))
        XCTAssertFalse(e.darfSpeichern)
    }

    /// Wer bei seiner Zahl bleibt, sagt es ausdrücklich. Danach ist Ruhe, bis er sie wieder ändert.
    func testUserCanInsistOnTheAmount() {
        var e = lies(DemoDaten.dollarOffenText)
        for feld in e.offenePruefung where feld != .betrag { e.bestaetige(feld) }
        e.setze(.betrag, 30.0.feld())
        e.bleibtBei(.betrag)
        XCTAssertNil(e.inFremderWaehrung)
        XCTAssertTrue(e.darfSpeichern)
        e.setze(.betrag, 31.0.feld())
        e.setze(.betrag, 30.0.feld())
        XCTAssertEqual(e.inFremderWaehrung?.feld, .betrag, "neu eingetragen wird neu geprüft")
    }

    // MARK: E2

    /// Der Knopf nennt die Angabe, nicht nur „Eintragen“, und jede in einem eigenen Satz.
    func testButtonNamesWhatIsMissing() {
        let e = lies(DemoDaten.steuerOffenText)
        XCTAssertEqual(e.eintragen(.steuern), T("open.enter.taxes"))
        XCTAssertEqual(e.eintragen(.datum), T("open.date"))
        let texte = [PruefFeld.isin, .stueck, .kurs, .betrag, .gebuehren, .steuern, .quellensteuer].map(e.eintragen)
        XCTAssertEqual(Set(texte).count, texte.count)
        XCTAssertFalse(texte.contains { $0.hasPrefix("open.") })
        XCTAssertEqual(e.aendern(.betrag), T("open.fix.sum"))
    }

    /// Gefragt wird zuerst nach dem Abzug, der auf dem Beleg eine Zeile hat; die Reihenfolge bleibt beim Antworten stehen.
    func testDeductionsOnTheSlipComeFirst() {
        var e = lies(DemoDaten.steuerOffenText)
        let abzuege = e.offenePruefung.filter(\.istAbzug)
        XCTAssertEqual(abzuege.first, .steuern, "\(abzuege)")
        let vorher = e.unsichereFelder
        e.setze(.steuern, 5.0.feld())
        XCTAssertEqual(e.unsichereFelder, vorher)
        // Ohne jede Zeile auf dem Beleg bleibt es bei der gewohnten Reihenfolge.
        let ohne = lies(DemoDaten.dollarOffenText.replacingOccurrences(of: "Quellensteuer 4,50 USD\n", with: ""))
        let rest = ohne.offenePruefung.filter(\.istAbzug)
        XCTAssertEqual(rest, PruefFeld.allCases.filter { rest.contains($0) })
    }

    // MARK: E3

    func testHeaderTurnsOpaqueAsSoonAsThePageMoves() {
        XCTAssertFalse(Rollraum.gerollt(0))
        XCTAssertFalse(Rollraum.gerollt(30), "nach unten gezogen ist nicht gerollt")
        XCTAssertTrue(Rollraum.gerollt(-2))
    }

    // MARK: E4

    /// Nach einem Teilverkauf stehen der Erlös mit Plus und die Summe mit ihrem Betrag da, und er ist der des Rechenkerns.
    func testPathAfterSaleShowsProceedsAndCost() throws {
        let isin = "IE00BK5BQT80"
        let liste = [BuchungsDaten(datum: tag(1, 5), art: .kauf, isin: isin, stueck: 80, kurs: 100, betrag: 8000, gebuehren: 10),
                     BuchungsDaten(datum: tag(2, 5), art: .kauf, isin: isin, stueck: 5, kurs: 126.10, betrag: 630.50, gebuehren: 1.30),
                     BuchungsDaten(datum: tag(3, 5), art: .verkauf, isin: isin, stueck: 10, kurs: 127, betrag: 1270, gebuehren: 2.90),
                     BuchungsDaten(datum: tag(4, 5), art: .kauf, isin: isin, stueck: 3, kurs: 120, betrag: 360, gebuehren: 1)]
        let p = try XCTUnwrap(Rechner.position(aus: liste, isin: isin, name: "", art: .etf))
        // Neuester zuerst, wie auf der Seite.
        let schritte = Array(Rechner.bestandsEntstehung(liste, isin: isin).schritte.reversed())
        let weg = Depotblatt.bestandsweg(schritte, sichtbar: schritte.count, stueck: p.stueck, einstand: p.einstand)
        XCTAssertTrue(weg.summe)
        XCTAssertEqual(try XCTUnwrap(weg.betrag), p.einstand)
        XCTAssertNil(Depotblatt.bestandsweg(schritte, sichtbar: schritte.count, stueck: p.stueck, einstand: p.einstand + 1).betrag, "passt es nicht, steht nichts da")
        XCTAssertEqual(PositionView.schrittBetrag(.verkauf, 1267.10), "+ " + 1267.10.geld)
        XCTAssertEqual(PositionView.schrittBetrag(.kauf, 631.80), 631.80.geld)
        XCTAssertNil(PositionView.schrittBetrag(.kapitalmassnahme, 0))
        XCTAssertTrue(PositionView.mitVerkauf(schritte))
        XCTAssertEqual(PositionView.bezahlt(9.97, nachVerkauf: true), T("position.cost.sum", 9.97.geld))
        XCTAssertEqual(PositionView.bezahlt(9.97), T("position.paid.sum", 9.97.geld))
    }

    // MARK: E5

    /// Die Zahl in der Zeile ist die der Auswertung; fehlt zu einem Fonds die Angabe, steht keine da.
    func testAnalysisRowShowsRealCosts() throws {
        var fonds = PositionsDaten(isin: "IE00BK5BQT80", name: "Welt", art: .etf, stueck: 100, einstand: 10_000, kurs: 100, kursStand: tag(12, 1))
        fonds.ter = 0.22
        let kosten = Rechner.kostenImJahr(positionen: [fonds], buchungen: [], depotgebuehr: 15, stichtag: tag(12, 20)).laufend
        XCTAssertEqual(kosten, 37, accuracy: 0.001)
        XCTAssertEqual(Depotblatt.kostenImJahr([fonds], buchungen: [], depotgebuehr: 15, stichtag: tag(12, 20)), T("depot.costs.year", kosten.geldGanz))
        fonds.ter = 0.02
        XCTAssertEqual(Depotblatt.kostenImJahr([fonds], buchungen: [], depotgebuehr: 0, stichtag: tag(12, 20)), T("depot.costs.year", 2.0.geld), "kleine Beträge mit Cent")
        fonds.ter = nil
        XCTAssertNil(Depotblatt.kostenImJahr([fonds], buchungen: [], depotgebuehr: 15, stichtag: tag(12, 20)))
        // Nur Aktien: ohne eingetragene Depotgebühr keine Zahl, mit einer die Gebühr.
        let aktie = PositionsDaten(isin: "DE0007100000", name: "Muster AG", art: .aktie, stueck: 10, einstand: 500, kurs: 50, kursStand: tag(12, 1))
        XCTAssertNil(Depotblatt.kostenImJahr([aktie], buchungen: [], depotgebuehr: 0, stichtag: tag(12, 20)))
        XCTAssertEqual(Depotblatt.kostenImJahr([aktie], buchungen: [], depotgebuehr: 15, stichtag: tag(12, 20)), T("depot.costs.year", 15.0.geldGanz))
        XCTAssertNil(Depotblatt.kostenImJahr([], buchungen: [], depotgebuehr: 15, stichtag: tag(12, 20)))
    }

    // MARK: E6

    /// Jede Gruppe trägt die Farbe ihrer größten Position im Depot.
    func testGroupsKeepTheColourOfTheirLargestHolding() {
        func p(_ name: String, _ wert: Double, _ branche: String) -> PositionsDaten {
            var p = PositionsDaten(isin: name, name: name, art: .aktie, stueck: 1, einstand: wert, kurs: wert, kursStand: tag(12, 1))
            p.branche = branche
            return p
        }
        let daten = [p("C", 100, "Y"), p("A", 500, "X"), p("B", 300, "Y"), p("D", 50, "Z")]
        let raenge = Depotblatt.raenge(daten) { Rechner.gruppe($0, nach: .branche) }
        XCTAssertEqual(raenge, ["X": 0, "Y": 1, "Z": 3])
        XCTAssertEqual(Set(raenge.keys), Set(Rechner.streuung(daten, nach: .branche).map(\.name)))
    }

    /// Benachbarte Farben unterscheiden sich in der Helligkeit, hell wie dunkel: Das hilft auch, wer Farben schlecht unterscheidet.
    func testBandColoursDifferInBrightness() {
        func helligkeit(_ farbe: Color, _ stil: UIUserInterfaceStyle) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(farbe).resolvedColor(with: UITraitCollection(userInterfaceStyle: stil)).getRed(&r, green: &g, blue: &b, alpha: &a)
            func linear(_ w: CGFloat) -> Double { w <= 0.03928 ? Double(w) / 12.92 : pow((Double(w) + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b) + 0.05
        }
        for aussehen in [UIUserInterfaceStyle.light, .dark] {
            let werte = stil.band.map { helligkeit($0, aussehen) }
            for (a, b) in zip(werte, werte.dropFirst()) { XCTAssertGreaterThan(max(a, b) / min(a, b), 1.15) }
        }
    }

    /// Zwischen zwei Gruppen bleibt eine sichtbare Lücke, und jede Reihe reicht von Rand zu Rand.
    func testDotsLeaveAGapBetweenGroups() {
        XCTAssertEqual(Punktefeld.grenzen([64, 36]), [64])
        XCTAssertEqual(Punktefeld.grenzen([50, 0, 30]), [50, 80], "der helle Rest beginnt auch mit einer Lücke")
        XCTAssertEqual(Punktefeld.grenzen([100]), [])
        let lage = Punktefeld.lagen([64, 36], breite: 353)
        XCTAssertEqual(lage.x.count, 100)
        for reihe in 0..<5 {
            XCTAssertEqual(lage.x[reihe * 20], 0, accuracy: 0.001)
            XCTAssertEqual(lage.x[reihe * 20 + 19] + lage.punkt, 353, accuracy: 0.001)
        }
        func abstand(_ i: Int) -> CGFloat { lage.x[i] - lage.x[i - 1] - lage.punkt }
        XCTAssertEqual(abstand(64) - abstand(63), Punktefeld.luecke, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(abstand(63), Punktefeld.abstand - 0.001)
    }

    // MARK: E7

    func testNextSlipButtonIsNeverCutByTheTabBar() {
        XCTAssertFalse(DepotView.knopfFest(klein: false, schrift: .large))
        XCTAssertTrue(DepotView.knopfFest(klein: true, schrift: .large))
        XCTAssertTrue(DepotView.knopfFest(klein: false, schrift: .xxLarge))
        XCTAssertTrue(DepotView.knopfFest(klein: true, schrift: .accessibility5))
    }

    /// „5 × 126,10 €“ sagt die Stückzahl schon.
    func testPieceCountIsNotRepeated() {
        let zeile = Stueckzahl.text(5)
        XCTAssertNil(Depotblatt.bestandsZeile(zeile, stueck: 5, betrag: 5.0.eingabe + " × " + 126.10.geld))
        XCTAssertEqual(Depotblatt.bestandsZeile(zeile, stueck: 5, betrag: 630.50.geld), zeile)
        XCTAssertEqual(Depotblatt.bestandsZeile("2 + 3 = " + zeile, stueck: 5, betrag: 5.0.eingabe + " × " + 126.10.geld), "2 + 3 = " + zeile)
        XCTAssertNil(Depotblatt.bestandsZeile(nil, stueck: 5, betrag: ""))
    }

    // MARK: E8

    /// Mit „Bewegung reduzieren“ steht der Marker vom ersten Bild an da, sonst erst, wenn er gezogen ist.
    func testMarkerIsVisibleWithoutMotion() {
        XCTAssertTrue(MarkenZug.sichtbar(gezogen: false, ruhig: true, foto: false))
        XCTAssertTrue(MarkenZug.sichtbar(gezogen: false, ruhig: false, foto: true))
        XCTAssertFalse(MarkenZug.sichtbar(gezogen: false, ruhig: false, foto: false))
        XCTAssertTrue(MarkenZug.sichtbar(gezogen: true, ruhig: false, foto: false))
    }

    // MARK: N1

    /// „St. Leonhardstrasse 25“ ist eine Adresse. Die Stückzahl steht unter „Wir haben für Sie … gekauft“, oder das Feld bleibt leer.
    func testStreetNumberIsNeverAPieceCount() {
        for heim in ["EUR", "CHF"] {
            let adresse = "Muster Kantonalbank AG\nSt. Leonhardstrasse 25\n9001 St. Gallen\n"
            let fuss = "ISIN DE0007100000\nWährung Betrag\nKurs \(heim) 10.00 \(heim) 5'000.00\nTotal \(heim) 5'000.00\n"
            let mit = lies(adresse + "Abrechnung: Ihr Kauf\nWir haben für Sie am 3. November 2026 gekauft:\n500 N-Akt Muster AG\n" + fuss, heim: heim)
            XCTAssertEqual(mit.gelesenes?.stueck, 500, heim)
            let ohne = lies(adresse + "Abrechnung: Ihr Kauf\nMuster AG\n" + fuss, heim: heim)
            XCTAssertNil(ohne.gelesenes?.stueck, heim)
            XCTAssertNil(ohne.fraglich(.stueck), heim)
        }
    }

    // MARK: N2

    func testUnitDefinitionIsNotAPieceCount() {
        for heim in ["EUR", "CHF"] {
            let e = lies("Kauf Marktplatz vom 03.11.2026\nDE0007100000 MUSTER ZERTIFIKAT\nWährung/STK Nennwert/Stückzahl Kurs Kurswert\n"
                         + "STK 45,000 EUR 20,000000 900,00 EUR\n1 STK = NOM 100,000\n", heim: heim)
            XCTAssertEqual(e.gelesenes?.stueck, 45, heim)
        }
    }

    // MARK: N3

    private func order(_ schluss: String) -> String {
        """
        Wertpapierteilabrechnung zum Mischkurs
        Orderart Kauf Börsenplatz Musterbörse
        Wertpapierart ETP Stück 2.600
        ISIN DE0007100000
        Stück ausgeführt 600
        Ausführungskurs 20,0000 EUR
        Stück ausgeführt 600
        Ausführungskurs 20,0000 EUR
        Stück ausgeführt 360
        Ausführungskurs 20,0000 EUR
        Handelstag 03.11.2026
        \(schluss)
        Kurswert 31.200,00 EUR
        Ausmachender Betrag 31.200,00 EUR
        """
    }

    /// Bestellt waren 2.600 Stück, gekauft wurden 1.560: genannt oder aus den Teilausführungen zusammengezählt.
    func testExecutedPiecesCountNotTheOrder() {
        for schluss in ["Daraus ergibt sich ein Mischkurs von 20,0000 EUR für insgesamt 1.560 Stück.", ""] {
            XCTAssertEqual(lies(order(schluss)).gelesenes?.stueck, 1560, schluss)
        }
    }

    /// Mehrere Verkäufe auf einem Blatt: Weder ein Betrag noch eine Zahl aus dem Fondsnamen wird zur Stückzahl.
    func testSeveralBookingsLeaveThePieceCountEmpty() {
        let e = lies("""
        Fondsabrechnung
        Transaktion Fondsname Betrag Preis Anteile
        Verkauf MUSTER STABLE 883,62 EUR 16,4300 EUR -53,781
        2525653390 LU0227384020 03.11.2026 53,781
        Verkauf MUSTER ST. A DIST 776,84 EUR 17,9300 EUR -43,326
        2525653392 LU0325074333 03.11.2026 43,326
        Verkauf MUSTER ST. EUROPE 600 694,58 EUR 14,0500 EUR -49,436
        2525653393 LU0289228842 03.11.2026 49,436
        """)
        XCTAssertNil(e.gelesenes?.stueck)
        XCTAssertNil(e.fraglich(.stueck))
        XCTAssertTrue(e.offenePruefung.contains(.stueck))
    }

    // MARK: N5, N6

    /// Ein Tag unter „Wir haben für Sie gekauft“ ist keine Stückzahl.
    func testDateBelowTheHeadlineIsNotAPieceCount() {
        for tag in ["3. November 2026", "3 Nov. 2026", "03.11.2026 Musterstadt", "3.11.2026 Musterstadt"] {
            for heim in ["EUR", "CHF"] {
                let e = lies("Wir haben für Sie gekauft\n\(tag)\nStück 5\nISIN DE0007100000\nKurswert \(heim) 500,00", heim: heim)
                XCTAssertEqual(e.gelesenes?.stueck, 5, "\(heim) \(tag)")
            }
        }
    }

    /// Der Bestand nach dem Kauf ist nicht das Gekaufte, auch wenn sonst keine Stückzahl dasteht.
    func testHoldingIsNotTheTradedAmount() {
        for bestand in ["Ihr Bestand beträgt insgesamt 120 Stück", "Neuer Gesamtbestand\n120 Stück", "Bestand 120 Stk.", "Bisher insgesamt 120 Stück"] {
            let e = lies("Wertpapierabrechnung Kauf\nISIN DE0007100000\nStück 5\n\(bestand)\nKurswert EUR 500,00")
            XCTAssertEqual(e.gelesenes?.stueck, 5, bestand)
            let ohne = lies("Wertpapierabrechnung Kauf\nISIN DE0007100000\n\(bestand)\nKurswert EUR 500,00")
            XCTAssertNil(ohne.gelesenes?.stueck, bestand)
            XCTAssertNil(ohne.fraglich(.stueck), bestand)
        }
        // Bei einer Ausschüttung zählt gerade der Bestand.
        XCTAssertEqual(lies("Dividendengutschrift\nISIN DE0007100000\nBestand 120 Stück\nBruttobetrag EUR 60,00").gelesenes?.stueck, 120)
    }

    // MARK: N4

    /// Unter „Wechselkurs … fehlt“ steht eine Auftragsnummer, kein Kurs. Der gedruckte Devisenkurs weiter unten gilt.
    func testOrderNumberIsNotAnExchangeRate() throws {
        let e = lies("""
        Wertpapierabrechnung Verkauf Fonds/Zertifikate
        Wechselkurs des Bruttowertes fehlt (Buchungswährung EUR und Wertpapierwährung USD)
        Auftragsnummer 220519338/1
        Nr.220519338/1 Verkauf MUSTER FONDS (DE0007100000/710000)
        Handelstag 03.11.2026
        Ausgeführt : 80 St. Kurswert : 4.216,61 EUR
        Kurs : 55,080000 USD Provision : 0,00 EUR
        Devisenkurs : 1,045010 Eigene Spesen : 0,00 EUR
        Endbetrag : 4.216,61 EUR
        """)
        XCTAssertEqual(try XCTUnwrap(e.gelesenes?.umrechnung), 1 / 1.04501, accuracy: 0.0001)
        XCTAssertEqual(e.gelesenes?.stueck, 80)
        XCTAssertEqual(try XCTUnwrap(e.gelesenes?.kurs), 52.7076, accuracy: 0.001)
    }
}
