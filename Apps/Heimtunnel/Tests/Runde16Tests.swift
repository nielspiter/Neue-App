import SwiftUI
import XCTest
@testable import Heimtunnel

/// Runde 16: neue Gestaltung vor dem ersten Einrichten und bei „Zuhause antwortet nicht“.
@MainActor
final class Runde16Tests: XCTestCase {
    private func zuhause(_ art: TunnelArt) -> HomeTunnel {
        HomeTunnel(name: "Zuhause", art: art, serverAdresse: "abc.myfritz.net", konto: "anna", gruppe: "anna")
    }

    private func befund(_ sicherheit: WLANSicherheit, anmeldeseite: AnmeldeseitenBefund = .keine) -> WLANBefund {
        WLANBefund(name: "Café", sicherheit: sicherheit, anmeldeseite: anmeldeseite, zuhause: .adresseGefunden)
    }

    func testAppStoreZeigtImmerDieBisherige() {
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("unbekannt", testBuild: true), .classic)
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false))
    }

    func testAbgehaktIstNurWasDiePruefungGefundenHat() {
        let home = zuhause(.fritzIPSec)
        let gefunden = StartHilfe.keineAntwort(home, befund: .adresseGefunden)
        XCTAssertEqual(gefunden.map(\.titelKey), ["check.home.found.short", "fail.router", "fail.vpn"])
        XCTAssertEqual(StartHilfe.nummern(gefunden), [nil, 1, 2])
        for stand in [ZuhauseBefund.nichtGefunden, .nichtGeprueft, nil] as [ZuhauseBefund?] {
            let punkte = StartHilfe.keineAntwort(home, befund: stand)
            XCTAssertEqual(punkte.first?.titelKey, "fail.address")
            XCTAssertEqual(StartHilfe.nummern(punkte), [1, 2, 3])
        }
        XCTAssertEqual(StartHilfe.nummern(StartHilfe.keineAntwort(home, befund: .erreichbar)), [nil, nil, 1])
    }

    /// Der Hauptknopf passt zum ersten offenen Schritt, und die Überschriften trennen, was die App geprüft hat, vom Rest.
    func testKnopfUndUeberschriftPassenZumSchritt() {
        let home = zuhause(.fritzIPSec)
        let offen = StartHilfe.keineAntwort(home, befund: nil)
        let gefunden = StartHilfe.keineAntwort(home, befund: .adresseGefunden)
        let erreicht = StartHilfe.keineAntwort(home, befund: .erreichbar)
        XCTAssertTrue(StartHilfe.zugangZuerst(offen), "Die Adresse ändert man in der App")
        XCTAssertFalse(StartHilfe.zugangZuerst(gefunden), "Der Router steht zu Hause")
        XCTAssertFalse(StartHilfe.zugangZuerst(erreicht))
        func koepfe(_ punkte: [HilfePunkt]) -> [String?] { punkte.indices.map { StartHilfe.abschnittKey(punkte, $0) } }
        XCTAssertEqual(koepfe(offen), ["fail.byyou", nil, nil], "Ungeprüftes gilt nie als geprüft")
        XCTAssertEqual(koepfe(gefunden), ["fail.byapp", "fail.byyou", nil])
        XCTAssertEqual(koepfe(erreicht), ["fail.byapp", nil, "fail.byyou"])
        XCTAssertEqual(gefunden.map(\.bild), [.iphone, .haus, .roehre])
        for key in ["fail.byapp", "fail.byyou", "start.fail.access", "start.button.retry"] { XCTAssertNotEqual(T(key), key) }
    }

    func testDerLetzteSchrittPasstZurArt() {
        XCTAssertEqual(StartHilfe.keineAntwort(zuhause(.wireGuard), befund: nil).last?.titelKey, "fail.vpn.wg")
        XCTAssertEqual(StartHilfe.keineAntwort(zuhause(.ikev2), befund: nil).last?.titelKey, "fail.vpn.ike")
        var ohneAdresse = zuhause(.wireGuard)
        ohneAdresse.serverAdresse = " "
        XCTAssertEqual(StartHilfe.keineAntwort(ohneAdresse, befund: .adresseGefunden).count, 2)
    }

    func testNurKeineAntwortBekommtDieNeueSeite() {
        func lage(_ fehler: String?, zustand: TunnelZustand = .aus, _ b: WLANBefund? = nil, netzDa: Bool = true) -> StartLage {
            StartLage(zustand: zustand, fehlerKey: fehler, netzDa: netzDa, befund: b)
        }
        let key = "error.server.noanswer"
        XCTAssertTrue(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(nil, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage("error.other", befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, zustand: .verbindet, befund(.offen))))
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen, anmeldeseite: .vermutet))), "Die Anmeldeseite geht vor")
        XCTAssertFalse(StartHilfe.zeigtKeineAntwort(lage(key, befund(.offen), netzDa: false)))
    }

    func testOffenesWLANStehtAuchOhneZuhauseDa() {
        XCTAssertEqual(StartHilfe.schutzOhneZuhause(befund(.offen)), .offen)
        XCTAssertEqual(StartHilfe.schutzOhneZuhause(befund(.wep)), .schwach)
        XCTAssertNil(StartHilfe.schutzOhneZuhause(befund(.wpaPersonal)))
        XCTAssertNil(StartHilfe.schutzOhneZuhause(nil))
    }

    func testAlleTexteSindDa() {
        let arten: [HilfePunkt] = TunnelArt.allCases.flatMap { art -> [HilfePunkt] in
            StartHilfe.keineAntwort(zuhause(art), befund: nil) + StartHilfe.keineAntwort(zuhause(art), befund: .erreichbar)
        }
        for punkt in StartHilfe.ersterStart + arten {
            XCTAssertNotEqual(T(punkt.titelKey), punkt.titelKey)
            if let key = punkt.satzKey { XCTAssertNotEqual(punkt.satz, key) }
        }
    }

    // MARK: Warnung und Weg auf „Unterwegs“

    func testWarnungNurOhneTunnelImUnsicherenWLAN() {
        func lage(_ b: WLANBefund?, _ z: TunnelZustand = .aus, auto: TunnelBedienung.AutoStand = .aus, fehler: String? = nil) -> StartLage {
            StartLage(zustand: z, fehlerKey: fehler, befund: b, auto: auto)
        }
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen))), ["start.warn.open", "check.advice.bank"])
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen), auto: .startetGleich)), ["start.warn.open", "check.advice.notyet"])
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.wep))), ["check.advice.bank"])
        for z in [TunnelZustand.verbindet, .verbunden, .trennt] { XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen), z)), []) }
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.wpaPersonal))), [])
        XCTAssertEqual(StartHilfe.warnung(lage(nil)), [])
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen), fehler: "error.other")), [], "Bei einer Störung sagt es die Schutzlage")
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen, anmeldeseite: .vermutet))), [], "Die Anmeldeseite geht vor")
        for key in ["start.warn.open", "check.advice.bank", "check.advice.notyet", "check.val.open", "check.val.weak", "start.title.unsafe",
                    "start.auto.line", "homes.details", "fail.find", "start.since", "route.phone.autoretry"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    /// „Zuhause antwortet nicht“: eine Warnung, und was der Auto-Schutz tut, steht nur an einer Stelle.
    func testKeineAntwortSagtNichtsDoppelt() {
        let key = "error.server.noanswer"
        let offen = lage(.aus, befund(.offen), fehler: key, auto: .versucht)
        XCTAssertEqual(StartHilfe.saetzeKeineAntwort(offen, autoUnten: true), ["check.advice.notyet"])
        XCTAssertEqual(StartHilfe.autoZeile(offen), "route.phone.autoretry")
        XCTAssertEqual(StartHilfe.saetzeKeineAntwort(offen, autoUnten: false), ["check.advice.notyet", "start.auto.retry"])
        let ohneAuto = lage(.aus, befund(.wpaPersonal), fehler: key)
        XCTAssertEqual(StartHilfe.saetzeKeineAntwort(ohneAuto, autoUnten: true), [])
        XCTAssertEqual(StartHilfe.autoZeile(ohneAuto), ohneAuto.kopfKey)
        let mobil = lage(.aus, befund(.keinWLAN), fehler: key, auto: .nurWLAN)
        XCTAssertEqual(StartHilfe.saetzeKeineAntwort(mobil, autoUnten: true), ["start.auto.wifi"])
        XCTAssertEqual(StartHilfe.autoZeile(lage(.aus, befund(.offen), auto: .startetGleich)), "start.auto.line")
        XCTAssertNotEqual(StartHilfe.autoZeile(lage(.aus, befund(.offen), fehler: "error.other", auto: .versucht)), "route.phone.autoretry")
    }

    // MARK: Der Raum mit der Röhre

    private func lage(_ z: TunnelZustand, _ b: WLANBefund?, fehler: String? = nil, unterbrochen: Bool = false, belegt: Bool = false, heim: Bool = false,
                      bremse: Bool = false, netzDa: Bool = true, auto: TunnelBedienung.AutoStand = .aus) -> StartLage {
        StartLage(zustand: z, unterbrochen: unterbrochen, fehlerKey: fehler, nurHeimnetz: heim, belegt: belegt, notbremse: bremse, netzDa: netzDa,
                  befund: b, auto: auto)
    }

    func testRaumIstNurRotWoDatenOffenSind() {
        let offen = RaumLage.von(lage(.aus, befund(.offen)))
        XCTAssertEqual(offen, RaumLage(art: .offen, gefahr: true, zeichen: .schlossOffen, schmal: false))
        XCTAssertTrue(offen.offeneDaten)
        XCTAssertTrue(RaumLage.von(lage(.aus, befund(.wep))).gefahr)
        let baut = RaumLage.von(lage(.verbindet, befund(.offen)))
        XCTAssertTrue(baut.gefahr, "Noch steht kein Tunnel")
        XCTAssertFalse(baut.offeneDaten)
        for sicher in [befund(.wpaPersonal), befund(.keinWLAN), nil] as [WLANBefund?] {
            let bild = RaumLage.von(lage(.aus, sicher))
            XCTAssertFalse(bild.gefahr)
            XCTAssertFalse(bild.bewegt)
            XCTAssertEqual(bild.zeichen, .netz(NetzBild.von(sicher)), "Ohne Tunnel nie ein geschlossenes Schloss")
        }
        let gebremst = RaumLage.von(lage(.verbindet, befund(.offen), unterbrochen: true, bremse: true, auto: .versucht))
        XCTAssertEqual(gebremst, RaumLage(art: .gesperrt, gefahr: false, zeichen: .pause, schmal: false))
        XCTAssertTrue(RaumLage.von(lage(.verbindet, befund(.offen), unterbrochen: true)).offeneDaten)
        let ohneNetz = RaumLage.von(lage(.verbindet, befund(.offen), unterbrochen: true, netzDa: false))
        XCTAssertFalse(ohneNetz.gefahr)
        XCTAssertEqual(ohneNetz.zeichen, .netz(.keines))
        XCTAssertTrue(RaumLage.von(lage(.aus, befund(.offen), fehler: "error.other")).gefahr)
        XCTAssertTrue(RaumLage.von(lage(.aus, befund(.offen), fehler: "error.other")).offeneDaten, "Auch nach dem Fehlversuch ist hier alles offen")
        XCTAssertFalse(RaumLage.von(lage(.aus, befund(.wpaPersonal), fehler: "error.other")).bewegt)
    }

    /// Nur ein stehender oder gerade entstehender Tunnel führt als ganze Röhre bis ans Haus.
    func testOhneVerbindungFuehrtKeineRoehreNachHause() {
        XCTAssertEqual(RoehrenArt.allCases.filter { RaumWeg.von($0) == .ganz }, [.baut, .steht])
        XCTAssertEqual(RaumWeg.von(RaumLage.von(lage(.aus, befund(.offen))).art), .keiner)
        XCTAssertEqual(RaumWeg.von(RaumLage.von(lage(.aus, befund(.offen), fehler: "error.other")).art), .keiner)
        XCTAssertEqual(RaumWeg.von(RaumLage.von(lage(.verbindet, befund(.offen), unterbrochen: true)).art), .abgerissen)
        XCTAssertEqual(RaumWeg.von(RaumLage.von(lage(.verbunden, befund(.offen))).art), .ganz)
    }

    func testSchlossIstNurZuWennAllesBelegtIst() {
        XCTAssertEqual(RaumLage.von(lage(.verbunden, befund(.offen), belegt: true)).zeichen, .schlossZu)
        XCTAssertEqual(RaumLage.von(lage(.verbunden, befund(.offen))).zeichen, .haken)
        let heim = RaumLage.von(lage(.verbunden, befund(.offen), heim: true))
        XCTAssertEqual(heim, RaumLage(art: .steht, gefahr: true, zeichen: .schlossOffen, schmal: true), "Das Internet läuft daneben offen")
        XCTAssertEqual(RaumLage.von(lage(.verbunden, befund(.wpaPersonal), heim: true)).zeichen, .netz(.wlan))
    }

    func testSchildSagtNichtsDoppelt() {
        XCTAssertEqual(RaumLage.schildKey(nil, zustandsZeile: false), "check.start")
        XCTAssertEqual(RaumLage.schildKey(befund(.offen), zustandsZeile: false), "check.val.open")
        XCTAssertEqual(RaumLage.schildKey(befund(.wep), zustandsZeile: false), "check.val.weak")
        XCTAssertEqual(RaumLage.schildKey(befund(.offen), zustandsZeile: true), "start.check.view")
        XCTAssertEqual(RaumLage.schildKey(befund(.wpaPersonal), zustandsZeile: false), "start.check.view")
        XCTAssertEqual(StartHilfe.titelKey(lage(.aus, befund(.offen))), "start.title.unsafe")
        XCTAssertEqual(StartHilfe.titelKey(lage(.aus, befund(.offen), heim: true)), "start.title.open")
        XCTAssertEqual(StartHilfe.titelKey(lage(.aus, befund(.wep))), "start.title.weak")
    }

    /// Die Entwarnung am Raum gibt es nur mit stehendem Tunnel, der auch das Internet trägt, und „geschützt“ nur, wo es belegt ist.
    func testEntwarnungNurWennSieStimmt() {
        func key(_ b: WLANBefund?, verbunden: Bool = true, heim: Bool = false, belegt: Bool = false) -> String? {
            RaumLage.entwarnungKey(b, verbunden: verbunden, nurHeimnetz: heim, belegt: belegt)
        }
        XCTAssertEqual(key(befund(.offen)), "start.check.safe.open.tunnel")
        XCTAssertEqual(key(befund(.offen), belegt: true), "start.check.safe.open")
        XCTAssertEqual(key(befund(.wep)), "start.check.safe.weak.tunnel")
        XCTAssertNil(key(befund(.offen), verbunden: false))
        XCTAssertNil(key(befund(.offen), heim: true))
        XCTAssertNil(key(befund(.wpaPersonal)))
        XCTAssertNil(key(nil))
    }

    /// iPhone im Raum, die Öffnung in der Wand, das Haus draußen mit sichtbarer Röhre davor; kein Punkt berührt Wand, Röhre oder Namen.
    func testBildPasstInJederGroesse() {
        for breite in [CGFloat(280), 335, 353, 362, 400] {
            for hoehe in [CGFloat(96), 112, 128, 150, 200, 292, 360, 420] {
                for halb in [CGFloat(0), 24, min(54, RaumMasse.zielWeite(breite) / 2), RaumMasse.zielWeite(breite) / 2] {
                    let m = RaumMasse(breite: breite, hoehe: hoehe, hochstens: RaumMasse.hochstens(klein: breite < 340), zielHalb: halb)
                    let wo = "\(breite) × \(hoehe), \(halb)"
                    XCTAssertGreaterThan(m.telefonX - m.telefon.width / 2, 12, wo)
                    XCTAssertGreaterThan(m.links - m.halbBreit - m.telefonX - m.telefon.width / 2, 12, wo)
                    XCTAssertEqual(m.links, m.wand, "Die Öffnung sitzt in der Wand: \(wo)")
                    XCTAssertGreaterThan(m.ankunft - m.wand - m.halbBreit, 18, "Draußen ist die Röhre zu sehen: \(wo)")
                    XCTAssertLessThanOrEqual(m.rechts + m.hausHalb + 1.5, breite + 0.01, wo)
                    XCTAssertLessThan(m.halbHoch, m.hausWand - 5, "Die Röhre trifft die Hauswand, nicht das Dach: \(wo)")
                    XCTAssertGreaterThanOrEqual(m.mitte - m.hausWand - m.dach, 2, wo)
                    XCTAssertLessThanOrEqual(m.mitte + m.telefon.height / 2 + 1.4, hoehe, wo)
                    XCTAssertGreaterThanOrEqual(m.ruhePunkte.count, 3, wo)
                    for x in m.ruhePunkte { XCTAssertGreaterThan(abs(abs(x - m.wand) - m.halbBreit), m.punkt + 1.5, "\(x), \(wo)") }
                    XCTAssertGreaterThanOrEqual(m.telefonOben, 20, wo)
                    for strahl in -1...1 {
                        let p = m.strahl(strahl, CGFloat(m.reihen - 1))
                        XCTAssertGreaterThanOrEqual(p.x - m.punkt, 3, wo)
                        XCTAssertGreaterThanOrEqual(p.y - m.punkt, 0, wo)
                        XCTAssertLessThan(p.x + m.punkt, m.links, wo)
                    }
                }
            }
        }
    }

    /// Die Entwarnung passt in jeder Sprache in zwei Zeilen neben den Pfeil.
    func testEntwarnungPasstInZweiZeilen() {
        defer { UserDefaults.standard.removeObject(forKey: AppLanguageChoice.storageKey) }
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            for key in ["start.check.safe.open", "start.check.safe.weak", "start.check.safe.open.tunnel", "start.check.safe.weak.tunnel"] {
                let teile = T(key).components(separatedBy: ", ")
                XCTAssertEqual(teile.count, 2, "\(sprache) \(key)")
                for teil in teile {
                    let weite = RaumMasse.ortWeite(335) - RaumMasse.pfeil - 2
                    XCTAssertLessThanOrEqual(HTMessung.breite(teil, punkt: 15, gewicht: .semibold) * 1.06, weite, "\(sprache) \(teil)")
                }
            }
        }
    }

    func testKeinWortBrichtImBild() {
        for text in ["offen, kein Kennwort", "alte Verschlüsselung", "ouvert, sans mot de passe", "aberto, sem palavra-passe"] {
            for breite in [CGFloat(280), 335, 353] {
                let weite = RaumMasse.ortWeite(breite) - RaumMasse.pfeil - 2
                let punkt = RaumSchrift.passend(text, punkt: 20, weite: weite, gewicht: .regular)
                XCTAssertLessThanOrEqual(HTMessung.laengstesWort(text, punkt: punkt, gewicht: .regular), weite, "\(text) \(breite)")
            }
        }
    }

    // MARK: „Zuhause“

    func testAussageVersprichtNichtsUngeprueftes() {
        func a(_ z: TunnelZustand, hier: Bool = true, _ b: ZuhauseBefund?, nutzbar: Bool = true, heim: Bool = false) -> [String?] {
            let r = ZuhauseAnsicht.aussage(nutzbar: nutzbar, hier: hier, zustand: z, befund: b, nurHeimnetz: heim)
            return [r.wortKey, r.satzKey]
        }
        XCTAssertEqual(a(.aus, .adresseGefunden), ["start.title.off", "check.home.found"])
        XCTAssertEqual(a(.aus, .erreichbar), ["start.title.off", "check.home.ok"])
        XCTAssertEqual(a(.aus, nil), ["start.title.off", "homes.state.unchecked"])
        XCTAssertEqual(a(.aus, .nichtGefunden), [nil, nil])
        XCTAssertEqual(a(.verbunden, .adresseGefunden), [nil, "start.sentence.tunnel"])
        XCTAssertEqual(a(.verbunden, .adresseGefunden, heim: true), [nil, "start.sentence.homeonly"])
        XCTAssertEqual(a(.verbunden, hier: false, .adresseGefunden), [nil, "check.home.found"], "Der Tunnel steht zu einem anderen Zuhause")
        XCTAssertEqual(a(.aus, .erreichbar, nutzbar: false), [nil, nil])
        XCTAssertEqual(ZuhauseAnsicht.ohneTechnik("Eigener Server (IKEv2)"), "Eigener Server")
        XCTAssertEqual(ZuhauseAnsicht.ohneTechnik("WireGuard"), "WireGuard")
    }
}
