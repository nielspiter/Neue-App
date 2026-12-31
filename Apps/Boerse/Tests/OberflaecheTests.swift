import XCTest
import SwiftUI
import SwiftData
@testable import Boerse

/// Regeln der neuen Oberfläche (Entwurf H2): Lesemoment, Band, Streifen nach dem Speichern, Rechnungen und Preiszeilen.
@MainActor
final class OberflaecheTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let isin = "IE00BK5BQT80"

    override func setUp() async throws {
        container = try ModelContainer(for: Position.self, Buchung.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func tag(_ monat: Int, _ t: Int) -> Date {
        DokumentLeser.kalender.date(from: DateComponents(year: 2026, month: monat, day: t, hour: 12))!
    }

    private func entwurf(_ d: DokumentLeser.GelesenesDokument) -> Entwurf {
        Entwurf(erkannt: DokumentLeser.parse(text: d.text, heim: "EUR"), quelltext: d.text, zeilen: d.zeilen, seiten: d.seiten)
    }

    // MARK: Lesemoment

    /// Hochkant und schief fotografiert: Der Ausschnitt ist gerade gerückt, zeigt die Zeilen mit den Angaben und ist breit genug zum Lesen.
    func testTiltedPhotoIsStraightenedAndCropped() throws {
        for grad in [CGFloat(-14), -4, 0, 7, 20, 90] {
            let foto = Beispielbeleg.schiefesFoto(grad: grad)
            let lage = try XCTUnwrap(Leseblick.lage(foto.zeilen), "\(grad)")
            XCTAssertEqual(lage.winkel * 180 / .pi, grad, accuracy: 0.2)
            XCTAssertEqual(lage.feld.width / lage.feld.height, Leseblick.groesse.width / Leseblick.groesse.height, accuracy: 0.01)
            let massstab = Leseblick.groesse.width / lage.feld.width
            let gerade = CGAffineTransform(rotationAngle: -lage.winkel)
            for zeile in foto.zeilen where Leseblick.istAngabe(zeile.text) {
                let links = zeile.links.applying(gerade), rechts = zeile.rechts.applying(gerade)
                XCTAssertGreaterThanOrEqual((links.x - lage.feld.minX) * massstab, 10, zeile.text)
                XCTAssertLessThanOrEqual((rechts.x - lage.feld.minX) * massstab, Leseblick.groesse.width - 10, zeile.text)
                XCTAssertEqual(links.y, rechts.y, accuracy: 2, "gerade")
            }
            // Die Schrift ist im Rahmen mindestens 12 Punkt hoch, und der Marker hat mehrere Zeilen, über die er läuft.
            let hoehe = foto.zeilen[2].links.applying(gerade).y - foto.zeilen[2].unten.applying(gerade).y
            XCTAssertGreaterThan(abs(hoehe) * massstab, 12)
            XCTAssertGreaterThanOrEqual(lage.zeilen.count, 5)
            XCTAssertEqual(lage.zeilen, lage.zeilen.sorted())
            let blick = Leseblick.blick(foto.bild, zeilen: foto.zeilen)
            XCTAssertEqual(blick.bild.size, Leseblick.groesse)
        }
        XCTAssertNil(Leseblick.lage([]))
        XCTAssertTrue(Leseblick.blick(UIImage(), zeilen: []).zeilen.isEmpty, "ohne erkannte Zeile keine erfundene")
    }

    /// Der Briefkopf mit Name und Anschrift ist im Lesemoment nicht der Anfang des Ausschnitts.
    func testCropStartsAtTheFiguresNotAtTheAddress() throws {
        func zeile(_ text: String, _ y: CGFloat) -> Leseblick.Zeile {
            Leseblick.Zeile(text: text, links: CGPoint(x: 100, y: y), rechts: CGPoint(x: 700, y: y), unten: CGPoint(x: 100, y: y + 30))
        }
        let lage = try XCTUnwrap(Leseblick.lage([zeile("Max Mustermann", 100), zeile("Musterweg 1", 150), zeile("ISIN DE0007236101", 900), zeile("Kurswert", 960)]))
        XCTAssertGreaterThan(lage.feld.minY, 800)
        XCTAssertLessThan(lage.feld.minY, 900)
    }

    // MARK: Prüfen

    func testBandLeadsToTheUnreadableLine() {
        var e = entwurf(Beispielbeleg.seite(verwischt: ["Schlusstag", "Kurs"]))
        XCTAssertEqual(e.offenePruefung, [.datum, .kurs])
        XCTAssertEqual(e.bandStellen(.datum).map(\.text), ["Schlusstag"])
        XCTAssertEqual(e.bandStellen(.betrag).count, 1, "Gelesenes wie bisher")
        // Eingetragen ist nicht gelesen: Dann verbindet kein Band mehr, und das nächste offene Feld ist dran.
        e.waehle(datum: tag(11, 18))
        XCTAssertTrue(e.bandStellen(.datum).isEmpty)
        XCTAssertEqual(e.offenePruefung.first, .kurs)
        XCTAssertEqual(e.bandStellen(.kurs).map(\.text), ["Kurs"])
        XCTAssertTrue(Entwurf(quelle: .hand).bandStellen(.kurs).isEmpty)
    }

    func testMissingFeeHasNoLineButASuggestion() {
        var e = entwurf(Beispielbeleg.zeichne(Beispielbeleg.text.replacingOccurrences(of: "\nOrdergebühr EUR 1,50", with: "")))
        XCTAssertEqual(e.offenePruefung, [.gebuehren])
        XCTAssertTrue(e.bandStellen(.gebuehren).isEmpty, "ohne Fundstelle kein Band")
        XCTAssertEqual(e.summenStelle(.gebuehren)?.text.hasPrefix("Ausmachender Betrag"), true, "gezeigt wird die Summe, die nicht aufgeht")
        XCTAssertNil(e.summenStelle(.kurs))
        XCTAssertEqual(e.vorschlag(.gebuehren)?.wert ?? 0, 1.5, accuracy: 0.001)
        e.keine(.gebuehren)
        XCTAssertEqual(e.zahl(.gebuehren), 0)
    }

    func testMissingTaxCanBeNone() {
        var e = entwurf(Beispielbeleg.zeichne(DemoDaten.steuerOffenText))
        // Der Beleg nennt keine Summe: Gebühren, Steuern und Quellensteuer sind alle unbelegt und werden einzeln beantwortet. Zuerst die Steuer, weil
        // „Kapitalertragsteuer“ auf dem Beleg steht (seit Runde 17).
        XCTAssertEqual(e.offenePruefung, [.steuern, .gebuehren, .quellensteuer])
        for feld in e.offenePruefung {
            XCTAssertTrue(e.kannEntfallen(feld))
            e.keine(feld)
        }
        XCTAssertEqual(e.offenePruefung, [])
        XCTAssertTrue(e.kannSpeichern)
    }

    /// Nur die markierten Zeilen des Belegs stehen kräftig da.
    func testLinesAroundTheMarkerStepBack() {
        var lage = Ausschnittlage(seite: .zero, marker: CGRect(x: 0, y: 36, width: 10, height: 24))
        XCTAssertEqual(lage.ringsum(hoehe: 95), [0...36, 60...95])
        lage.weitere = [CGRect(x: 0, y: 60, width: 10, height: 24)]
        XCTAssertEqual(lage.ringsum(hoehe: 95), [0...36, 84...95])
        lage.marker = nil
        lage.weitere = []
        XCTAssertEqual(lage.ringsum(hoehe: 95), [], "ohne Marker bleibt alles lesbar")
    }

    /// Größte Schrift: kurze Paare nebeneinander, lange untereinander.
    func testShortPairsShareALine() {
        XCTAssertTrue(PaarLayout.passt([110, 40], in: 320))
        XCTAssertFalse(PaarLayout.passt([170, 160], in: 320))
        XCTAssertFalse(PaarLayout.passt([170], in: 320))
    }

    /// Beide Blätter haben dieselben Kanten; geht das nicht, bleibt es bei der Mitte.
    func testSlipAndSheetShareTheirEdges() throws {
        let seite = CGSize(width: 660, height: 1100), text = CGRect(x: 60, y: 190, width: 540, height: 400), zeile = CGRect(x: 60, y: 300, width: 540, height: 33)
        for breite in [CGFloat(256), 311, 321, 353] {
            let lage = Ausschnittlage.rechne(seite: seite, text: text, zeile: zeile, fenster: CGSize(width: breite, height: 149))
            let faktor = lage.seite.width / seite.width
            XCTAssertEqual(lage.seite.minX + text.minX * faktor, 17, accuracy: 0.01)
            XCTAssertEqual(lage.seite.minX + text.maxX * faktor, breite - 17, accuracy: 0.01)
        }
        XCTAssertNil(Ausschnittlage.fluchtend(seite, text: CGRect(x: 0, y: 0, width: 660, height: 400), zeile: zeile, breite: 321), "kein Rand auf der Seite")
        XCTAssertNil(Ausschnittlage.fluchtend(seite, text: CGRect(x: 200, y: 0, width: 200, height: 40), zeile: zeile, breite: 321), "sonst würde die Zeile riesig")
    }

    // MARK: Depot

    func testStripNamesWhatWasAdded() throws {
        func buchung(_ art: BuchungsArt, _ stueck: Double, _ betrag: Double) -> Buchung {
            Buchung(datum: tag(11, 18), art: art, isin: isin, name: Beispielbeleg.name, stueck: stueck, kurs: 10, betrag: betrag, quelle: .dokument)
        }
        let namen = [isin: "Vanguard FTSE All-World"]
        XCTAssertNil(DepotView.streifen([], namen: namen))
        let kauf = try XCTUnwrap(DepotView.streifen([buchung(.kauf, 5, 630.5)], namen: namen))
        XCTAssertEqual(kauf.links, "Vanguard FTSE All-World")
        XCTAssertEqual(kauf.rechts, Stueckzahl.text(5, vorzeichen: "+ "))
        XCTAssertEqual(DepotView.streifen([buchung(.verkauf, 10, 100)], namen: namen)?.rechts, Stueckzahl.text(10, vorzeichen: "− "))
        XCTAssertEqual(DepotView.streifen([buchung(.ausschuettung, 85, 16.15)], namen: [:])?.rechts, 16.15.geld)
        // Das Band führt nur zum Depotwert, wenn der Beleg ihn ändert.
        XCTAssertTrue(kauf.imDepotwert)
        for art in [BuchungsArt.ausschuettung, .gebuehr, .steuer] { XCTAssertEqual(DepotView.streifen([buchung(art, 0, 10)], namen: [:])?.imDepotwert, false) }
        XCTAssertEqual(DepotView.streifen([buchung(.ausschuettung, 85, 16.15), buchung(.verkauf, 1, 1)], namen: [:])?.imDepotwert, true)
        let drei = try XCTUnwrap(DepotView.streifen([buchung(.kauf, 1, 1), buchung(.kauf, 2, 2), buchung(.kauf, 3, 3)], namen: namen))
        XCTAssertEqual(drei.links, Anzahl.text(3, "count.slips"))
        XCTAssertNil(drei.rechts)
    }

    /// Das Band vom Streifen läuft im Seitenrand an Summe und Positionen vorbei und endet in der Zeile der geänderten Position. Die Blätter bleiben
    /// so breit wie sonst; bis zum Rand des Bildschirms bleiben 4. `voll`: Breite des Inhalts, der Bildschirm ist auf beiden Seiten 20 breiter.
    func testStripBandCoversNoNumber() {
        let lage = DepotView.Bandlage.imRand
        XCTAssertEqual(lage.platz, 0, "das Blatt wird für das Band nicht schmaler")
        for voll in [CGFloat(362), 280] {
            let blatt = voll - lage.platz
            let zeile = CGRect(x: 17, y: 14, width: blatt - 34, height: 18), zahl = CGRect(x: 17, y: 98, width: blatt - 40, height: 55.44)
            let position = CGRect(x: 17, y: 230, width: blatt - 34, height: 38)
            let form = DepotView.band(zeile: zeile, position: position, zahl: zahl, rand: blatt, lage: lage).path(in: .zero)
            XCTAssertLessThanOrEqual(form.boundingRect.maxX, voll + 20 - 4 + 0.01)
            XCTAssertTrue(form.contains(CGPoint(x: 100, y: 23)))
            for y in stride(from: 50.0, through: 210, by: 5) {
                XCTAssertTrue(form.contains(CGPoint(x: blatt + lage.aussen - lage.breite / 2, y: y)), "\(y)")
                XCTAssertFalse(form.contains(CGPoint(x: blatt + 5, y: y)), "\(y): zu nah am Blatt")
            }
            XCTAssertTrue(form.contains(CGPoint(x: 100, y: position.midY)))
            XCTAssertEqual(form.boundingRect.maxY, position.maxY + 3, accuracy: 0.05)
        }
        let zeile = CGRect(x: 17, y: 14, width: 319, height: 18), zahl = CGRect(x: 17, y: 98, width: 310, height: 55.44)
        // Belege zu verschiedenen Papieren ändern keine einzelne Zeile: Dann endet es unter der Summe.
        let summe = DepotView.band(zeile: zeile, position: nil, zahl: zahl, rand: 353, lage: .imRand).path(in: .zero)
        XCTAssertEqual(summe.boundingRect.maxY, 98 + 44 * 0.97 + 1, accuracy: 0.05)
    }

    /// Was der Beleg am Bestand geändert hat.
    func testChangedPositionShowsItsSum() {
        func b(_ art: BuchungsArt, _ stueck: Double) -> BuchungsDaten { BuchungsDaten(datum: tag(11, 18), art: art, isin: isin, stueck: stueck, kurs: 10, betrag: 10) }
        XCTAssertEqual(DepotView.bestandsRechnung(b(.kauf, 5), danach: 85, alle: []), "80 + 5 = " + Stueckzahl.text(85))
        XCTAssertEqual(DepotView.bestandsRechnung(b(.verkauf, 10), danach: 75, alle: []), "85 − 10 = " + Stueckzahl.text(75))
        XCTAssertEqual(DepotView.bestandsRechnung(b(.kauf, 5), danach: 5, alle: []), Stueckzahl.text(5), "der erste Kauf")
        XCTAssertEqual(DepotView.bestandsRechnung(b(.kauf, 0.1), danach: 0.3, alle: []), (0.2).eingabe + " + " + (0.1).eingabe + " = " + Stueckzahl.text(0.3))
        XCTAssertNil(DepotView.bestandsRechnung(b(.kauf, 5), danach: 85, alle: [b(.kapitalmassnahme, 80)]), "nach einem Split ergibt die Rechnung nichts")
        XCTAssertNil(DepotView.bestandsRechnung(b(.ausschuettung, 85), danach: 85, alle: []))
        let kauf = Buchung(datum: tag(11, 18), art: .kauf, isin: isin, name: "x", stueck: 5, kurs: 10, betrag: 50, quelle: .dokument)
        let bestand = [PositionsDaten(isin: isin, name: "x", art: .etf, stueck: 85, einstand: 1, kurs: 1, kursStand: .now)]
        let streifen = DepotView.streifen([kauf], namen: [:], bestand: bestand)
        XCTAssertEqual(streifen?.isin, isin)
        XCTAssertEqual(streifen?.rechnung, "80 + 5 = " + Stueckzahl.text(85))
        let anderes = Buchung(datum: tag(11, 18), art: .kauf, isin: "DE0007236101", name: "y", stueck: 5, kurs: 10, betrag: 50, quelle: .dokument)
        XCTAssertNil(DepotView.streifen([kauf, anderes], namen: [:])?.isin)
        XCTAssertEqual(DepotView.streifen([kauf, kauf], namen: [:])?.isin, isin)
    }

    /// Der Titel nennt die große Zahl genau dann, wenn von ihr nichts mehr zu sehen ist: nie doppelt, nie gar nicht.
    func testTitleTakesOverOnlyWhenTheBigNumberIsGone() {
        XCTAssertFalse(Rollraum.verschwunden(60))
        XCTAssertFalse(Rollraum.verschwunden(1), "noch angeschnitten zu sehen")
        XCTAssertTrue(Rollraum.verschwunden(0))
        XCTAssertTrue(Rollraum.verschwunden(-30))
    }

    func testAmountsMoveBelowTheNamesOnlyWhenNeeded() {
        let euro = [(name: "Vanguard FTSE All-World", betrag: "10.914,00 €"), (name: "Münchener Rück AG", betrag: "2.192,00 €")]
        XCTAssertFalse(PositionsZeile.untereinander(euro, breite: 353, mitStrich: true))
        XCTAssertFalse(PositionsZeile.untereinander(euro, breite: 280, mitStrich: true))
        XCTAssertFalse(PositionsZeile.untereinander(euro, breite: 268, mitStrich: true), "auch auf dem schmaleren Blatt bleibt der Betrag daneben")
        let franken = euro + [(name: "Schweizerische Rückversicherung", betrag: "221.300,00 CHF")]
        XCTAssertFalse(PositionsZeile.untereinander(franken, breite: 353, mitStrich: true))
        XCTAssertTrue(PositionsZeile.untereinander(franken, breite: 280, mitStrich: true))
        // Gemessen wird mit den gleich breiten Ziffern der Zeile, sonst rutschen Beträge ohne Not nach unten.
        let ziffern = Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, 16))
        func weite(_ t: String) -> CGFloat { (t as NSString).size(withAttributes: [.font: ziffern]).width }
        XCTAssertEqual(weite("1111"), weite("0000"), accuracy: 0.01)
        // Auch auf dem schmaleren Blatt bricht der Name wie sonst: „Vanguard FTSE“, „All-World“.
        let blatt: CGFloat = 268
        let name = ("Vanguard FTSE" as NSString).size(withAttributes: [.font: Stil.uiSchrift(.figtree, .regular, 16)]).width
        let fest = 34 + 14 + PositionsZeile.luecke(blatt) + PositionsZeile.pfeilAbstand(blatt) + 12
        XCTAssertLessThanOrEqual(name + weite("10.914,00 €") + fest, blatt)
        // Mehr als zwei Zeilen Name neben dem Betrag: dann lieber darunter.
        let dreizeilig = [(name: "Vanguard FTSE All-World", betrag: "1.109.914,00 CHF")]
        XCTAssertTrue(PositionsZeile.untereinander(dreizeilig, breite: 280, mitStrich: true))
        XCTAssertFalse(PositionsZeile.untereinander(dreizeilig, breite: 353, mitStrich: true))
    }

    /// iPhone SE: Einen Punkt kleiner bleiben die Fondsnamen in einer Zeile; wo es ohnehin passt oder nichts hilft, bleibt die Größe.
    func testNamesStayOnOneLineOnSmallPhones() {
        let liste = [(name: "Vanguard FTSE All-World", betrag: "10.914,00 €"), (name: "iShares Core MSCI World", betrag: "6.534,00 €")]
        XCTAssertTrue(PositionsZeile.knapp(liste, breite: 335, mitStrich: true))
        XCTAssertFalse(PositionsZeile.knapp(liste, breite: 380, mitStrich: true))
        XCTAssertFalse(PositionsZeile.knapp(liste, breite: 280, mitStrich: true))
        XCTAssertFalse(PositionsZeile.knapp([(name: "Allianz SE", betrag: "5.527,50 €")], breite: 335, mitStrich: true))
    }

    func testFullNameBreaksBeforeItsSuffix() {
        XCTAssertEqual(Kurzname.voll("Vanguard FTSE All-World UCITS ETF (Dist)"),
                       "Vanguard FTSE All\u{2060}-\u{2060}World UCITS\u{00A0}ETF\u{00A0}(Dist)")
        XCTAssertEqual(Kurzname.voll("Allianz SE"), "Allianz SE")
    }

    func testAllowanceSheetIsACalculation() throws {
        func erklaerung(_ aus: Double, _ verkauf: Double, auftrag: Double = 1000) -> Herkunft {
            let f = Rechner.Freibetrag(land: .de, grenze: 1000, verbraucht: aus + verkauf, einbehalten: 0, ausAusschuettungen: aus, ausVerkaeufen: verkauf)
            return SteuerErklaerung(freibetrag: f, jahr: 2026, bis: tag(12, 15), freistellung: auftrag).herkunft
        }
        func rechts(_ h: Herkunft) -> [String] { h.zeilen.map { $0.rechts } }
        let ohne = erklaerung(479.95, 0)
        // Kein Schlüsselpfad in derselben Zeile wie Zahlen mit Punkt: Der Übersetzer liest sie sonst falsch.
        let tausend = (1000.0).geld, aus = "− " + (479.95).geld
        XCTAssertEqual(rechts(ohne), [tausend, aus, (520.05).geld])
        XCTAssertEqual(ohne.markiert, 2)
        XCTAssertEqual(ohne.summenlinie, 2)
        XCTAssertEqual(ohne.fuss, T("allowance.note.de"), "sagt sichtbar, dass es eine Schätzung ist")
        XCTAssertEqual(rechts(erklaerung(479.95, 187.10)), [tausend, aus, "− " + (187.10).geld, (332.95).geld])
        let ueber = erklaerung(1200, 0)
        XCTAssertEqual(ueber.zeilen.last?.rechts, 0.0.geld)
        XCTAssertTrue(ueber.fuss.hasPrefix(T("allowance.order.over", 1000.0.geld)))
    }

    // MARK: Namen und Beträge

    func testHyphenatedNamesStayTogether() {
        XCTAssertEqual("All-World".festeStriche, "All\u{2060}-\u{2060}World")
        XCTAssertEqual("Stand 18.12.2026".zusammen, "Stand\u{00A0}18.12.2026")
        // Das Zeichen steht nur in der Anzeige, nie im Namen selbst.
        XCTAssertFalse(Kurzname.teile(Beispielbeleg.name).name.contains("\u{2060}"))
    }

    func testStocksAreListedByTheirOwnName() {
        let teile = Rechner.streuung(DemoDaten.positionsDaten, nach: .anbieter).map(\.name)
        XCTAssertEqual(teile, ["Vanguard", "iShares", "Allianz SE", "Siemens AG", "Münchener Rück AG"])
        // Ohne Namen gilt weiter der Anbieter.
        let p = PositionsDaten(isin: "x", name: "", art: .aktie, stueck: 1, einstand: 1, kurs: 1, kursStand: .now, anbieter: "Allianz")
        XCTAssertEqual(Rechner.streuung([p], nach: .anbieter).first?.name, "Allianz")
    }

    /// Ein Kauf, ein Betrag: in der Belegliste, in der Position und unter „Angaben und Buchungen“ dasselbe, darunter, was darin steckt.
    func testBookingRowSaysWhatIsIncluded() {
        let kauf = Buchung(datum: tag(11, 18), art: .kauf, isin: isin, name: "x", stueck: 5, kurs: 126.1, betrag: 630.5, gebuehren: 1.5)
        XCTAssertEqual(Depotblatt.ausmachend(kauf), 632, accuracy: 0.001)
        XCTAssertEqual(BuchungsZeile.enthalten(kauf), T("booking.incl", 1.5.geld))
        let verkauf = Buchung(datum: tag(11, 18), art: .verkauf, isin: isin, name: "x", stueck: 5, kurs: 100, betrag: 500, gebuehren: 4.9, steuern: 10)
        XCTAssertEqual(BuchungsZeile.enthalten(verkauf), T("booking.incl", 4.9.geld) + "\u{00A0}· " + T("field.taxes") + " " + 10.0.geld)
        XCTAssertNil(BuchungsZeile.enthalten(Buchung(datum: tag(1, 1), art: .kauf, isin: isin, name: "x", stueck: 1, kurs: 1, betrag: 1)))
    }

    func testFiguresExplainNetAndGross() {
        let ohne = BuchungsDaten(datum: tag(5, 5), art: .ausschuettung, isin: isin, betrag: 100)
        let mit = BuchungsDaten(datum: tag(6, 5), art: .ausschuettung, isin: isin, betrag: 100, steuern: 27.5)
        XCTAssertTrue(AusschuettungenView.ohneAbzug([ohne], stichtag: tag(12, 23)))
        XCTAssertFalse(AusschuettungenView.ohneAbzug([ohne, mit], stichtag: tag(12, 23)))
    }

    // MARK: Bezahlseite

    func testPriceLinesNameDateAmountAndCancellation() throws {
        let tarife = Tarif.muster(AppRecipe.config.subscriptions)
        let jahr = Bezahlseite.preisZeilen(tarife[0], heute: tag(12, 23)), monat = Bezahlseite.preisZeilen(tarife[1], heute: tag(12, 23))
        XCTAssertEqual(jahr.count, 2)
        XCTAssertTrue(jahr[0].contains(tarife[0].preis))
        XCTAssertTrue(jahr[0].contains(tarife[0].zeitraum), "Zeitraum steht auch mit Test da")
        XCTAssertTrue(jahr[0].contains(tag(12, 30).formatted(Date.FormatStyle(date: .numeric, time: .omitted).locale(KassenStil.locale))))
        XCTAssertEqual(monat[0], T("pay.line", tarife[1].preis, tarife[1].zeitraum), "ohne Test kein Datum")
        XCTAssertEqual(jahr[1], T("pay.cancel"))
        XCTAssertEqual(monat[1], T("pay.cancel"))
        // Was gratis bleibt, steht in der Tabelle.
        XCTAssertEqual(AppRecipe.paywall.benefits.last?.freeValue, AppRecipe.haken)
        XCTAssertEqual(AppRecipe.gratisDokumente, 3, "der Satz „3 von 3“ nennt die Zahl fest")
    }

    /// Sehr große Schrift: Der Gratis-Test steht beim Tarif, solange ihn der Knopf nicht nennt.
    func testShortPlanLineNamesTheTrialOnce() throws {
        let tarife = Tarif.muster(AppRecipe.config.subscriptions)
        let jahr = try XCTUnwrap(tarife.first), monat = try XCTUnwrap(tarife.last)
        XCTAssertTrue(Bezahlseite.kurz(jahr, an: false).contains(T("pay.trial.note", jahr.testTage)))
        XCTAssertTrue(Bezahlseite.kurz(jahr, an: true).contains(try XCTUnwrap(jahr.proMonat)))
        XCTAssertEqual(Bezahlseite.kurz(monat, an: true), T("pay.month"))
    }

    /// Kein Block steht angeschnitten über dem festen Fuß.
    func testNoBlockIsCutAboveTheFoot() {
        XCTAssertEqual(WholeBlocks.tops([400, 60, 60, 80], viewport: 500).tops, [0, 400, 500, 560])
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "höher als der Ausschnitt")
    }

    // MARK: Überschriften

    /// Der Titel wird nur so schmal, wie die Zahl der Zeilen gleich bleibt.
    func testBalancedTitleKeepsItsLines() {
        // Drei Wörter zu je 100: bei 250 stehen zwei und eins, schmaler als 200 bräuchte es drei Zeilen.
        func hoehe(_ b: CGFloat) -> CGFloat { b >= 300 ? 35 : b >= 200 ? 70 : 105 }
        XCTAssertEqual(Ausgleich.schmalste(voll: 250, hoehe: hoehe), 200, accuracy: 1.5)
        XCTAssertGreaterThanOrEqual(Ausgleich.schmalste(voll: 250, hoehe: hoehe), 200)
        XCTAssertEqual(Ausgleich.schmalste(voll: 199, hoehe: { _ in 35 }), 99.5, accuracy: 0.01)
    }
}
