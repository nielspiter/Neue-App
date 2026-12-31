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
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen)))?.satzKeys, ["start.warn.open", "check.advice.bank"])
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.offen), auto: .startetGleich))?.satzKeys, ["start.warn.open", "check.advice.notyet"])
        XCTAssertEqual(StartHilfe.warnung(lage(befund(.wep)))?.kopfKey, "check.val.weak")
        for z in [TunnelZustand.verbindet, .verbunden, .trennt] { XCTAssertNil(StartHilfe.warnung(lage(befund(.offen), z))) }
        XCTAssertNil(StartHilfe.warnung(lage(befund(.wpaPersonal))))
        XCTAssertNil(StartHilfe.warnung(lage(nil)))
        XCTAssertNil(StartHilfe.warnung(lage(befund(.offen), fehler: "error.other")), "Bei einer Störung sagt es die Schutzlage")
        XCTAssertNil(StartHilfe.warnung(lage(befund(.offen, anmeldeseite: .vermutet))), "Die Anmeldeseite geht vor")
        for key in ["start.warn.open", "check.advice.bank", "check.advice.notyet", "check.val.open", "check.val.weak", "route.role.device",
                    "route.role.net", "homes.details"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    func testPunkteEndenVorDemNetz() {
        let paare: [(RoehrenGroesse, CGFloat)] = [(.sehrGross, 380), (.gross, 335), (.halbgross, 335), (.mittel, 335), (.kompakt, 335), (.klein, 280), (.winzig, 280)]
        for (groesse, breite) in paare {
            let m = groesse.masse
            XCTAssertGreaterThanOrEqual(m.netzPunkt(breite / 2), m.ersterPunkt, "\(groesse)")
            XCTAssertTrue((1...3).contains(m.netzPunkte(breite / 2)))
        }
        XCTAssertEqual(NetzBild.von(nil), .wlan)
        XCTAssertEqual(NetzBild.von(befund(.offen)), .wlan)
        XCTAssertEqual(NetzBild.von(befund(.keinWLAN)), .mobilfunk)
    }

    func testRollenStossenNichtAneinander() {
        for breite in [CGFloat(280), 335, 353] {
            for woerter in [("Gerät", "WLAN", "Dein Ziel"), ("Urządzenie", "Wi-Fi", "Twój cel"), ("Dispositivo", "Rete", "La tua destinazione")] {
                let rollen = NamenRollen(telefon: woerter.0, ort: woerter.1, ziel: woerter.2, punkt: 13)
                for ort in ["A", "Café Hawelka", "Hotel-Gastzugang_2024"] {
                    let p = NamenPlan.von(telefon: "iPhone", ort: ort, ziel: "FRITZ!Box Wien", breite: breite, pfeil: 12, punkt: 15, rollen: rollen)
                    let links: CGFloat = p.mitTelefon ? max(NamenZeilen.breite("iPhone", 15), rollen.breite(rollen.telefon)) + 12 : 0
                    let ortName: CGFloat = p.ort.map { NamenZeilen.breite($0, 15) }.max() ?? 0
                    let zielName: CGFloat = p.ziel.map { NamenZeilen.breite($0, 15) }.max() ?? 0
                    let mitte: CGFloat = max(ortName, rollen.breite(rollen.ort))
                    let rechts: CGFloat = max(zielName, rollen.breite(rollen.ziel)) + 12
                    XCTAssertLessThanOrEqual(links + mitte + 12 + rechts, breite + 1, "\(breite) \(ort) \(woerter)")
                }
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
