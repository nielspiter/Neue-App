import XCTest
@testable import Boerse

// Runde 15: Ein Kurs gilt nur für sein Währungspaar, die Warnung lässt sich von einem Cent nicht täuschen, und die Prüfseite stellt eine Frage
// nach der anderen, ohne eine Angabe zu verstecken. Alle Belege sind erfunden.

@MainActor
final class RundeFuenfzehnTests: XCTestCase {
    private func lies(_ text: String, heim: String = "EUR") -> Entwurf {
        let heute = DokumentLeser.kalender.date(from: DateComponents(year: 2027, month: 1, day: 15, hour: 12))!
        return Entwurf(erkannt: DokumentLeser.parse(text: text, heim: heim, heute: heute), quelltext: text)
    }

    private let euroDollar = """
    Dividendengutschrift
    APPLE INC.
    ISIN US0378331005
    Zahltag 25.11.2026
    Stück 75
    Dividende pro Stück USD 0,228
    Devisenkurs EUR/USD 1,09095
    Bruttobetrag EUR 15,67
    Quellensteuer EUR 2,36
    Ausmachender Betrag EUR 13,31
    """

    private let dollarFranken = """
    TRANSAKTIONSBELEG
    Dividende
    Muster ETF ISIN IE00B3RBWM25
    Valutadatum 25.11.2026
    Anzahl 40
    Dividende 0.33801 USD
    Betrag USD 13.52
    Total USD 13.52
    Wechselkurs USD / CHF : 0.94242
    """

    // MARK: K1

    /// Der Kurs Euro zu Dollar rechnet keine Franken aus: Die Felder bleiben leer, und die App fragt nach.
    func testRateOfAnotherPairIsNeverUsed() {
        for (beleg, heim) in [(euroDollar, "CHF"), (dollarFranken, "EUR")] {
            let e = lies(beleg, heim: heim)
            XCTAssertEqual(e.fremdwaehrung, heim == "CHF" ? "EUR" : "USD")
            for feld in [PruefFeld.betrag, .kurs, .quellensteuer] { XCTAssertNil(e.zahl(feld).flatMap { $0 == 0 ? nil : $0 }, "\(heim) \(feld)") }
            XCTAssertTrue(e.offenePruefung.contains(.betrag), heim)
            XCTAssertNil(e.gedruckterKurs, heim)
            XCTAssertNil(e.herleitung(.betrag), heim)
            XCTAssertNil(e.vorschlag(.betrag), heim)
            XCTAssertNotNil(e.wasFehlt, heim)
        }
    }

    /// Dieselben Belege in ihrer eigenen Heimatwährung werden gelesen wie bisher.
    func testRateOfTheRightPairStillCounts() throws {
        XCTAssertEqual(try XCTUnwrap(lies(euroDollar).zahl(.betrag)), 15.67, accuracy: 0.011)
        XCTAssertEqual(try XCTUnwrap(lies(dollarFranken, heim: "CHF").zahl(.betrag)), 12.74, accuracy: 0.011)
    }

    /// Steht auf einem Beleg nur Euro und Dollar, ist auch eine Zahl ohne Zeichen kein Frankenbetrag.
    func testUnmarkedNumberIsNotTakenAsHomeCurrency() {
        let beleg = """
        Dividendengutschrift
        ISIN US0378331005
        Stück 15
        Dividende pro Stück USD 2,65
        USD EUR
        Bruttoertrag 39,75 29,83
        Quellensteuer 5,96- 4,47-
        Umrechnungskurs USD zu EUR 1,3324
        Gutschrift mit Wert 18.02.2026 25,36
        """
        let e = lies(beleg, heim: "CHF")
        XCTAssertTrue(e.istLeer(.betrag))
        XCTAssertTrue(e.offenePruefung.contains(.betrag))
        // „Fr.“ sind Franken, auch wenn daneben Euro stehen.
        XCTAssertNil(DokumentLeser.fremdeOhneZeichen(["Kurswert Fr. 1'234.50", "Kurs 12,00 EUR"], heim: "CHF"))
        XCTAssertEqual(DokumentLeser.fremdeOhneZeichen(["Kurswert 1.234,50", "Kurs 12,00 EUR"], heim: "CHF"), "EUR")
        XCTAssertNil(DokumentLeser.fremdeOhneZeichen(["Kurswert 1.234,50", "Kurs 12,00"], heim: "CHF"))
        XCTAssertEqual(DokumentLeser.fremdeOhneZeichen(["ISIN FR0000120271", "Mo. - Fr. 8.30 - 16.00 Uhr", "Kurs 12,00 EUR"], heim: "CHF"), "EUR")
    }

    // MARK: K2

    /// 117,82 × 1,9667 sind 231,716, gedruckt steht 231,71: Der eine Cent schaltet die Warnung nicht ab.
    func testWarningAllowsForRounding() throws {
        let beleg = """
        Ertragsgutschrift
        ISIN CH0012032048
        Zahltag 25.11.2026
        Stück 117,82
        Ertrag je Stück 1,9667 CHF
        Devisenkurs EUR/CHF 0,9576
        """
        var e = lies(beleg)
        XCTAssertEqual(e.fremdwaehrung, "CHF")
        for falsch in [231.71, 231.72, 231.73] {
            e.setze(.betrag, falsch.feld())
            let warnung = try XCTUnwrap(e.inFremderWaehrung, "\(falsch)")
            XCTAssertEqual(warnung.feld, .betrag)
            XCTAssertEqual(warnung.waehrung, "CHF")
        }
        let richtig = 117.82 * 1.9667 / 0.9576
        for euro in [richtig - 0.02, richtig - 0.01, richtig, richtig + 0.01, richtig + 0.02, 250] {
            e.setze(.betrag, euro.feld())
            XCTAssertNil(e.inFremderWaehrung, "\(euro)")
        }
    }

    // MARK: Prüfseite

    /// Alle offenen Angaben werden gezählt und beim Namen genannt, bis die letzte beantwortet ist; erst dann lässt sich speichern.
    func testEveryOpenFieldIsCountedUntilAnswered() throws {
        var e = lies(DemoDaten.steuerOffenText)
        var rest = Set(e.offenePruefung).count
        XCTAssertGreaterThan(rest, 1)
        while let feld = e.offenePruefung.first {
            XCTAssertEqual(e.offeneZahl, rest)
            let satz = try XCTUnwrap(e.wasFehlt)
            for offen in e.offenePruefung { XCTAssertTrue(satz.contains(e.titel(offen)), "\(offen)") }
            XCTAssertFalse(e.darfSpeichern)
            if e.istLeer(feld) { e.setze(feld, 0.0.feld()) } else { e.bestaetige(feld) }
            rest -= 1
            if rest < 0 { return XCTFail("eine Antwort muss die Frage schließen") }
        }
        XCTAssertEqual(e.offeneZahl, 0)
        XCTAssertNil(e.wasFehlt)
        XCTAssertTrue(e.darfSpeichern)
    }

    /// Die Taste zum Bestätigen nennt den Wert, um den es geht; wo keiner steht, gibt es nichts zu bestätigen.
    func testConfirmationNamesItsValue() {
        let e = lies(DemoDaten.dollarOffenText)
        XCTAssertEqual(e.wertText(.betrag), 26.44.geldImmer)
        XCTAssertNil(lies(DemoDaten.steuerOffenText).wertText(.steuern))
    }

    /// Nach der Antwort steht der Dollarbetrag als Euro da: Nichts ist mehr offen, die Warnung bleibt.
    func testWarningStaysWhenNothingIsOpen() {
        var e = lies(DemoDaten.dollarOffenText)
        e.setze(.betrag, 30.0.feld())
        XCTAssertNil(e.wasFehlt)
        XCTAssertEqual(e.inFremderWaehrung?.feld, .betrag)
    }

    // MARK: Lesemoment

    /// Nur, was gelesen ist und nicht mehr geprüft werden muss; Umgerechnetes steht so nicht auf dem Beleg.
    func testOnlyRecognisedValuesAppearWhileReading() {
        for text in [DemoDaten.steuerOffenText, DemoDaten.dollarOffenText, euroDollar] {
            let e = lies(text)
            XCTAssertFalse(e.gefunden.isEmpty)
            XCTAssertLessThanOrEqual(e.gefunden.count, 3)
            for zeile in e.gefunden {
                XCTAssertFalse(e.offenePruefung.contains(zeile.feld))
                XCTAssertEqual(zeile.wert, e.wertText(zeile.feld))
                if e.fremdwaehrung != nil { XCTAssertFalse(zeile.feld.istGeld, "\(zeile.feld)") }
            }
        }
        XCTAssertTrue(lies("Guten Tag").gefunden.isEmpty)
        XCTAssertTrue(Entwurf(quelle: .hand).gefunden.isEmpty, "von Hand ist nichts gelesen")
    }

    /// Neben dem Papier ist kein dunkler Tisch zu sehen, und vom Text geht nichts verloren.
    func testDarkTableIsCutOffBesideThePaper() {
        let lage = Leseblick.Lage(winkel: 0, feld: CGRect(x: 100, y: 200, width: 1000, height: 724), zeilen: [0.2, 0.5], textLinks: 0.2, textRechts: 0.85)
        let hell = [[UInt8]](repeating: [UInt8](repeating: 250, count: 100), count: 72)
        XCTAssertEqual(Leseblick.ohneKanten(lage, hell), lage)
        let mitTisch = hell.map { zeile in zeile.indices.map { $0 < 8 || $0 > 94 ? UInt8(90) : 250 } }
        let ohne = Leseblick.ohneKanten(lage, mitTisch)
        XCTAssertGreaterThanOrEqual(ohne.feld.minX, 100 + 80)
        XCTAssertLessThanOrEqual(ohne.feld.maxX, 100 + 950)
        XCTAssertLessThanOrEqual(ohne.feld.minX, 100 + 200, "der Text beginnt bei 0,2")
        XCTAssertGreaterThanOrEqual(ohne.feld.maxX, 100 + 850)
        XCTAssertEqual(ohne.feld.width / ohne.feld.height, lage.feld.width / lage.feld.height, accuracy: 0.001)
        // Der Marker bleibt auf denselben Zeilen.
        XCTAssertEqual(ohne.feld.minY + ohne.zeilen[0] * ohne.feld.height, 200 + 0.2 * 724, accuracy: 0.01)
    }

    // MARK: Belegausschnitt

    /// Jede Zeile des Beispielbelegs vor Steuern steht in derselben Schriftgröße, auch der Hinweis auf die Steuermitteilung.
    func testNoteOnTheTaxLetterIsAsLargeAsTheOtherLines() throws {
        let zeilen = Beispielbeleg.zeichne(DemoDaten.vorSteuernText).zeilen.dropFirst(2)
        let hoehen = zeilen.map(\.rahmen.height)
        XCTAssertEqual(try XCTUnwrap(hoehen.min()), try XCTUnwrap(hoehen.max()), accuracy: 0.0005)
        XCTAssertTrue(lies(DemoDaten.vorSteuernText).nenntSteuermitteilung)
    }
}
