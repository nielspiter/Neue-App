import XCTest
@testable import Lichtprobe

final class BefundTests: XCTestCase {
    private func m(licht: LichtMass = .ausgewogen, horizont: Double? = nil, gesicht: (hell: Double, umgebung: Double)? = nil,
                   farbe: FarbMass = .neutral, kante: Double? = 0.2) -> Messung {
        Messung(licht: licht, farbe: farbe,
                horizont: horizont.map { Horizont(grad: $0, lage: 0.5, abschnitte: Array(repeating: true, count: 16)) },
                gesicht: gesicht.map { Messung.Gesicht(rahmen: .zero, helligkeit: $0.hell, umgebung: $0.umgebung) }, kantenbreite: kante)
    }

    private let dunkel = LichtMass(lichter: 0.23, median: 0.045, ausgefressen: 0, farbverlust: 0, zeichnung: 0.045)
    private let hell = LichtMass(lichter: 1, median: 0.7, ausgefressen: 0.5, farbverlust: 0.3, zeichnung: 0.5)

    private func farbe(_ v: Double, einig: Double = 1) -> FarbMass { FarbMass(blauRot: v, einig: einig, ausgleich: v, messbar: true) }

    func testGutesBildHatKeinenBefund() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m()).isEmpty)
    }

    func testSchieferHorizont() {
        let b = BefundRegeln.befunde(aus: m(horizont: 2.43))
        XCTAssertEqual(b.first?.art, .horizont)
        XCTAssertEqual(b.first?.wert ?? 0, 2.4, accuracy: 0.001)
    }

    func testKleineUndGrosseNeigungZaehlenNicht() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 0.9)).isEmpty)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 13)).isEmpty, "13° sieht nach Absicht aus")
    }

    func testZuDunkelNurSoWeitWieDieLichterReichen() {
        let b = BefundRegeln.befunde(aus: m(licht: dunkel))
        XCTAssertEqual(b.first, Befund(art: .dunkel, wert: 2))
        XCTAssertLessThanOrEqual(0.23 * pow(2, 2.0), 1, "danach läuft nichts aus")
    }

    /// Absichtlich dunkle und helle Motive: Es kommt auf die Lichter an, nicht auf den Durchschnitt.
    func testAbsichtlichDunkelOderHellIstKeinFehler() {
        let nacht = LichtMass(lichter: 0.9, median: 0.01, ausgefressen: 0.002, farbverlust: 0.002, zeichnung: 0.01)
        let papier = LichtMass(lichter: 0.87, median: 0.75, ausgefressen: 0, farbverlust: 0, zeichnung: 0.75)
        let weisserGrund = LichtMass(lichter: 1, median: 0.92, ausgefressen: 0.49, farbverlust: 0.02, zeichnung: 0.33)
        let schwarzerGrund = LichtMass(lichter: 0.25, median: 0, ausgefressen: 0, farbverlust: 0, zeichnung: 0)
        for l in [nacht, papier, weisserGrund, schwarzerGrund] { XCTAssertTrue(BefundRegeln.befunde(aus: m(licht: l)).isEmpty, "\(l)") }
    }

    func testZuHellIstBegrenzt() {
        let b = BefundRegeln.befunde(aus: m(licht: hell)).first
        XCTAssertEqual(b?.art, .hell)
        XCTAssertEqual(b?.wert ?? 0, 2, accuracy: 0.001)
        var extrem = hell
        extrem.zeichnung = 0.94
        XCTAssertEqual(extrem.zuHell, 2, "nie mehr als 2 Stufen dunkler")
    }

    /// Viel reines Weiß: Die App sagt, dass nur noch etwas zu retten ist, statt „abgedunkelt“ zu melden.
    func testAusgebranntWirdGenannt() throws {
        let b = try XCTUnwrap(BefundRegeln.befunde(aus: m(licht: hell)).first)
        XCTAssertTrue(b.ausgebrannt, "20 % reines Weiß")
        XCTAssertEqual(BefundText.ergebnisSatz([b], korrektur: Korrektur(belichtung: -2)), T("jetzt.ausgebrannt"))
        XCTAssertEqual(BefundText.grenze(b), T("befund.ausgebrannt"))
        var farbig = hell
        farbig.farbverlust = 0.45
        let nurFarbe = try XCTUnwrap(BefundRegeln.befunde(aus: m(licht: farbig)).first)
        XCTAssertFalse(nurFarbe.ausgebrannt, "5 % reines Weiß")
        XCTAssertNil(BefundText.grenze(nurFarbe))
        XCTAssertEqual(BefundText.ergebnisSatz([nurFarbe], korrektur: Korrektur(belichtung: -2)), T("jetzt.hell"))
    }

    func testSchattenStreifenBleibtBegrenzt() {
        let streifen = Korrektur.probestreifen(.gesichtImSchatten, vorschlag: 1.5)
        XCTAssertEqual(streifen.map(\.schatten), [0, 0.75, 1.5, 2.25, 3])
        XCTAssertEqual(Korrektur().mit(.gesichtImSchatten, 4).schatten, 3)
        XCTAssertEqual(Korrektur().mit(.gesichtImSchatten, -1).schatten, 0)
    }

    /// Unter den Streifen stehen Wörter, die mit der Wirkung wachsen; Zahlen nur beim Winkel und am Schieber.
    func testStreifenTragenWoerter() {
        XCTAssertEqual((0..<5).map { BefundText.streifen($0, art: .dunkel, vorschlag: 2) },
                       [T("streifen.original"), T("streifen.etwas.heller"), T("streifen.mitte"), T("streifen.noch.heller"), T("streifen.viel.heller")])
        XCTAssertEqual((0..<5).map { BefundText.streifen($0, art: .dunkel, vorschlag: 0) },
                       [T("streifen.viel.dunkler"), T("streifen.etwas.dunkler"), T("streifen.original"), T("streifen.etwas.heller"), T("streifen.viel.heller")])
        XCTAssertEqual(BefundText.streifen(1, art: .hell, vorschlag: -1), T("streifen.etwas.dunkler"))
        XCTAssertEqual(BefundText.streifen(3, art: .zuWarm, vorschlag: -20), T("streifen.noch.kuehler"))
        XCTAssertEqual(BefundText.zahl(-0.5, .hell), "−½")
        XCTAssertEqual(BefundText.zahl(40, .zuBlau), "+40\u{00A0}%")
        for staerke in ["etwas", "noch", "viel"] {
            for richtung in ["heller", "dunkler", "waermer", "kuehler"] {
                let key = "streifen.\(staerke).\(richtung)"
                XCTAssertNotEqual(T(key), key)
            }
        }
        XCTAssertEqual(BefundText.streifen(1, art: .horizont, vorschlag: -2.4), T("wert.grad", 1.2.oneDecimal))
        XCTAssertEqual(BefundText.streifen(4, art: .zuBlau, vorschlag: 20), T("streifen.viel.waermer"))
        XCTAssertEqual(BefundText.gewaehlt(1, art: .dunkel, vorschlag: 1), T("streifen.etwas.heller"))
        XCTAssertEqual(BefundText.gewaehlt(4, art: .dunkel, vorschlag: 1), T("streifen.viel.heller"))
        XCTAssertEqual(BefundText.gewaehlt(2, art: .horizont, vorschlag: -2.4), T("streifen.mitte") + ", " + T("wert.grad", 2.4.oneDecimal))
        XCTAssertEqual(BefundText.gewaehlt(0, art: .dunkel, vorschlag: 1), T("streifen.original"))
        XCTAssertEqual(BefundText.gewaehlt(2, art: .dunkel, vorschlag: 2), T("streifen.mitte"))
        XCTAssertEqual(BefundText.gewaehlt(2, art: .dunkel, vorschlag: 0), T("streifen.original"))
    }

    /// Streifen 1 ist das Original, 3 der Vorschlag, 5 das Doppelte. Ohne Vorschlag liegt das Original in der Mitte.
    func testStreifenBeginnenBeimOriginal() {
        for art in BefundArt.allCases where art != .unscharf {
            let streifen = Korrektur.probestreifen(art, vorschlag: 1)
            XCTAssertEqual(streifen.count, 5)
            XCTAssertEqual(streifen[0], Korrektur(), "\(art)")
            XCTAssertEqual(streifen[2].wert(art), 1, "\(art)")
            XCTAssertEqual(streifen[4].wert(art), 2, "\(art)")
            XCTAssertEqual(Korrektur.probestreifen(art, vorschlag: 0)[2], Korrektur(), "\(art)")
        }
        XCTAssertEqual(BefundText.streifen(2, art: .dunkel, vorschlag: 0), T("streifen.original"))
        XCTAssertEqual(BefundText.streifen(3, art: .dunkel, vorschlag: 0), T("streifen.etwas.heller"))
    }

    /// Eine Sache einzustellen lässt die anderen in Ruhe.
    func testEinzelneSacheAendern() {
        let k = Korrektur(drehungGrad: -2.4, belichtung: 2)
        XCTAssertEqual(k.mit(.dunkel, 1), Korrektur(drehungGrad: -2.4, belichtung: 1))
        XCTAssertEqual(k.anteil(0), Korrektur(drehungGrad: 0, belichtung: 0))
        XCTAssertEqual(k.anteil(0.5).belichtung, 1)
        XCTAssertEqual(k.anteil(1), k)
        let befunde = [Befund(art: .horizont, wert: 2.4), Befund(art: .hell, wert: 1.5)]
        XCTAssertEqual(StreifenSeite.vorschlag(.hell, befunde), -1.5)
        XCTAssertEqual(StreifenSeite.vorschlag(.horizont, befunde), -2.4)
        XCTAssertEqual(StreifenSeite.vorschlag(.zuBlau, befunde), 0)
        XCTAssertEqual(StreifenSeite.stelle(-1.5, .hell, -1.5), 2)
        XCTAssertEqual(StreifenSeite.stelle(0, .hell, -1.5), 0)
        XCTAssertNil(StreifenSeite.stelle(-0.4, .hell, -1.5), "Zwischenstufe")
    }

    /// Je Kombination ein fertiger Satz, in allen Sprachen vorhanden.
    func testJederBefundHatSeinenSatz() {
        let vorher = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(vorher, forKey: AppSprache.key) }
        let lichter: [BefundArt] = [.dunkel, .hell, .gesichtImSchatten]
        for sprache in AppSprache.supported {
            UserDefaults.standard.set(sprache, forKey: AppSprache.key)
            var saetze = [BefundText.satz([]), BefundText.satz([.horizont]), BefundText.satz([.unscharf]), BefundText.satz([.zuBlau]), BefundText.satz([.zuWarm])]
            for licht in lichter { saetze += [BefundText.satz([licht]), BefundText.satz([.horizont, licht])] }
            XCTAssertEqual(Set(saetze).count, saetze.count, sprache)
            let schief = Befund(art: .horizont, wert: 2)
            for licht in lichter {
                let b = Befund(art: licht, wert: 1), k = Korrektur.vorschlag(fuer: [schief, b])
                saetze += [BefundText.ergebnisSatz([b], korrektur: k), BefundText.ergebnisSatz([schief, b], korrektur: k), T("frage.\(licht.rawValue)"), T("punkt.\(licht.rawValue)")]
            }
            saetze += BefundArt.allCases.flatMap { [BefundText.handlung($0), BefundText.titel($0)] }
            let fehlt = saetze.filter { satz in satz.isEmpty || ["satz.", "jetzt.", "handlung.", "befund.", "frage.", "punkt."].contains { satz.hasPrefix($0) } }
            XCTAssertEqual(fehlt, [], sprache)
        }
    }

    func testArchivNenntDenHorizontKurz() {
        XCTAssertEqual(BefundText.archivTitel([.horizont]), T("befund.horizont"))
        XCTAssertEqual(BefundText.archivTitel([.horizont, .dunkel]), T("satz.dunkel.horizont"))
    }

    func testGesichtImSchattenNurBeiGegenlicht() {
        XCTAssertEqual(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.0375, umgebung: 0.4))).first, Befund(art: .gesichtImSchatten, wert: 1.5), "mehr als 1½ Stufen gibt Flecken")
        XCTAssertTrue(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.05, umgebung: 0.08))).isEmpty, "dunkle Haut vor dunklem Grund ist kein Fehler")
        XCTAssertTrue(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.1, umgebung: 0.4))).isEmpty, "dunkle Haut im Hellen ist kein Fehler")
    }

    func testFarbstich() {
        XCTAssertEqual(BefundRegeln.befunde(aus: m(farbe: farbe(1.2))).first?.art, .zuBlau)
        XCTAssertEqual(BefundRegeln.befunde(aus: m(farbe: farbe(0.8))).first?.art, .zuWarm)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(farbe: farbe(1.2, einig: 0.7))).isEmpty, "daneben gibt es neutrales Grau: kein Stich")
    }

    func testUnscharfIstEhrlichNichtReparierbar() {
        let b = BefundRegeln.befunde(aus: m(kante: 1.4))
        XCTAssertEqual(b.first?.art, .unscharf)
        XCTAssertEqual(b.first?.reparierbar, false)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(kante: nil)).isEmpty, "ohne Kanten kein Urteil")
    }

    func testVorschlagUndProbestreifen() {
        let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 2.4, farbe: farbe(1.2))))
        XCTAssertEqual(k.drehungGrad, -2.4, accuracy: 0.001)
        XCTAssertEqual(k.belichtung, 2)
        XCTAssertEqual(k.waerme, 20, accuracy: 0.001)
        let streifen = Korrektur.probestreifen(.dunkel, vorschlag: k.belichtung)
        XCTAssertEqual(streifen.map(\.belichtung), [0, 1, 2, 3, 4])
        XCTAssertEqual(streifen[2], Korrektur(belichtung: 2), "Mitte = Vorschlag, sonst nichts verändert")
    }

    func testAllesRichtenLaesstFarbstich() {
        let befunde = BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 2.4, farbe: farbe(1.2)))
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        XCTAssertEqual(k.waerme, 0, "Farbstich nur auf Wunsch")
        XCTAssertEqual(k.belichtung, 2)
        XCTAssertTrue(BefundArt.zuBlau.istFarbe)
        XCTAssertFalse(BefundArt.dunkel.istFarbe)
    }

    func testFarbeStehtImmerUnten() {
        let befunde = BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 1.0, farbe: farbe(1.4), kante: 1.4))
        XCTAssertEqual(befunde.last?.art, .zuBlau)
    }

    /// „Nichts zu richten“ darf nichts loben, was nicht gemessen wurde.
    func testSatzNenntNurGemessenes() {
        let ohne = m(horizont: nil, farbe: FarbMass(blauRot: 1, einig: 0, ausgleich: 1, messbar: false), kante: nil)
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(ohne), [.horizont, .farbe, .schaerfe])
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(m(horizont: 13)), [.horizont], "stark gekippt: kein Urteil, also auch kein Lob")
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(m(horizont: 0.2)), [])
        let satz = BefundText.unauffaellig(ohne)
        XCTAssertTrue(satz.contains(T("befund.keiner.offen", [T("messung.horizont"), T("messung.farbe"), T("messung.schaerfe")].joined(separator: ", "))), satz)
        XCTAssertFalse(BefundText.unauffaellig(m(horizont: 0.2)).contains(T("befund.keiner.offen", "")), satz)
    }
}
