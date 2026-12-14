import XCTest
import NetworkExtension
@testable import Heimtunnel

final class AutoSchutzRegelnTests: XCTestCase {
    func testAusErgibtKeineRegeln() {
        let e = AutoSchutzEinstellungen(aktiv: false, vertrauteWLANs: ["Zuhause"], mobilfunkSchuetzen: true)
        XCTAssertEqual(AutoSchutzRegeln.beschreibung(e), [])
        XCTAssertTrue(AutoSchutzRegeln.regeln(e).isEmpty)
    }

    func testVertrauteZuerstDannWLANDannMobilfunkIgnorieren() {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: [" FRITZ!Box 7590 ", "", "Büro", "Büro"], mobilfunkSchuetzen: false)
        XCTAssertEqual(AutoSchutzRegeln.beschreibung(e),
                       [.trennenInWLANs(["FRITZ!Box 7590", "Büro"]), .verbindenImWLAN, .mobilfunkIgnorieren])
    }

    func testOhneVertrauteMitMobilfunk() {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: [], mobilfunkSchuetzen: true)
        XCTAssertEqual(AutoSchutzRegeln.beschreibung(e), [.verbindenImWLAN, .verbindenImMobilfunk])
    }

    func testNetworkExtensionRegelnPassenZurBeschreibung() {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Zuhause"], mobilfunkSchuetzen: false)
        let regeln = AutoSchutzRegeln.regeln(e)
        XCTAssertEqual(regeln.count, 3)
        XCTAssertTrue(regeln[0] is NEOnDemandRuleDisconnect)
        XCTAssertEqual(regeln[0].ssidMatch, ["Zuhause"])
        XCTAssertEqual(regeln[0].interfaceTypeMatch, .wiFi)
        XCTAssertTrue(regeln[1] is NEOnDemandRuleConnect)
        XCTAssertEqual(regeln[1].interfaceTypeMatch, .wiFi)
        XCTAssertTrue(regeln[2] is NEOnDemandRuleIgnore)
        XCTAssertEqual(regeln[2].interfaceTypeMatch, .cellular)
    }

    func testIstVertraut() {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Zuhause "], mobilfunkSchuetzen: false)
        XCTAssertTrue(e.istVertraut("Zuhause"))
        XCTAssertFalse(e.istVertraut("Café Hawelka"))
        XCTAssertFalse(e.istVertraut(nil))
    }
}

final class WLANBewertungTests: XCTestCase {
    func testOffenesCafeWLANIstRot() {
        let b = WLANBefund(name: "Café Hawelka", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden)
        let z = WLANBewertung.zeugnis(b)
        XCTAssertEqual(z.ampel, .rot)
        XCTAssertEqual(z.zeilen.map(\.thema), [.verschluesselung, .anmeldeseite, .zuhause])
        XCTAssertEqual(z.zeilen.map(\.ampel), [.rot, .gruen, .gruen])
        XCTAssertEqual(z.empfehlungKey, "check.advice.tunnelNow")
    }

    func testGesichertesWLANMitErreichbaremZuhauseIstGruen() {
        let b = WLANBefund(name: "Hotel", sicherheit: .wpaPersonal, anmeldeseite: .keine, zuhause: .erreichbar)
        let z = WLANBewertung.zeugnis(b)
        XCTAssertEqual(z.ampel, .gruen)
        XCTAssertEqual(z.empfehlungKey, "check.advice.tunnel")
    }

    func testAnmeldeseiteGehtVor() {
        let b = WLANBefund(name: "Hotel Gast", sicherheit: .offen, anmeldeseite: .vermutet, zuhause: .nichtGefunden)
        let z = WLANBewertung.zeugnis(b)
        XCTAssertEqual(z.ampel, .rot)
        XCTAssertEqual(z.zeilen[1].ampel, .gelb)
        XCTAssertEqual(z.empfehlungKey, "check.advice.portal")
    }

    func testKeinInternet() {
        let b = WLANBefund(name: "Zug", sicherheit: .wpaPersonal, anmeldeseite: .keinInternet, zuhause: .nichtGefunden)
        XCTAssertEqual(WLANBewertung.zeugnis(b).empfehlungKey, "check.advice.offline")
        XCTAssertEqual(WLANBewertung.zeugnis(b).ampel, .rot)
    }

    func testZuhauseNichtGefunden() {
        let b = WLANBefund(name: "Büro", sicherheit: .wpaEnterprise, anmeldeseite: .keine, zuhause: .nichtGefunden)
        let z = WLANBewertung.zeugnis(b)
        XCTAssertEqual(z.zeilen[2].textKey, "check.home.notfound")
        XCTAssertEqual(z.empfehlungKey, "check.advice.home")
    }

    func testOhneZuhauseUndUnbekannteSicherheitGelb() {
        let b = WLANBefund(name: nil, sicherheit: .unbekannt, anmeldeseite: .keine, zuhause: .nichtGeprueft)
        let z = WLANBewertung.zeugnis(b)
        XCTAssertEqual(z.ampel, .gelb)
        XCTAssertEqual(z.empfehlungKey, "check.advice.setup")
    }

    func testVertrautesGesichertesWLAN() {
        let b = WLANBefund(name: "Zuhause", sicherheit: .wpaPersonal, anmeldeseite: .keine, zuhause: .erreichbar, vertraut: true)
        XCTAssertEqual(WLANBewertung.zeugnis(b).empfehlungKey, "check.advice.trusted")
    }

    func testWEPIstRot() {
        let b = WLANBefund(name: "Alt", sicherheit: .wep, anmeldeseite: .keine, zuhause: .erreichbar)
        XCTAssertEqual(WLANBewertung.zeugnis(b).zeilen[0].textKey, "check.enc.weak")
        XCTAssertEqual(WLANBewertung.zeugnis(b).ampel, .rot)
    }

    func testAnmeldeseiteDeuten() {
        XCTAssertEqual(WLANBewertung.deuteAnmeldeseite(status: 200, inhalt: "<HTML><BODY>Success</BODY></HTML>"), .keine)
        XCTAssertEqual(WLANBewertung.deuteAnmeldeseite(status: 200, inhalt: "<html>Bitte anmelden</html>"), .vermutet)
        XCTAssertEqual(WLANBewertung.deuteAnmeldeseite(status: 302, inhalt: nil), .vermutet)
        XCTAssertEqual(WLANBewertung.deuteAnmeldeseite(status: nil, inhalt: nil), .keinInternet)
    }

    func testSicherheitAusRohwert() {
        XCTAssertEqual(WLANPruefung.sicherheit(rohwert: 0), .offen)
        XCTAssertEqual(WLANPruefung.sicherheit(rohwert: 1), .wep)
        XCTAssertEqual(WLANPruefung.sicherheit(rohwert: 2), .wpaPersonal)
        XCTAssertEqual(WLANPruefung.sicherheit(rohwert: 3), .wpaEnterprise)
        XCTAssertEqual(WLANPruefung.sicherheit(rohwert: 4), .unbekannt)
        // Rohwerte gegen Apples Aufzählung absichern (falls Apple sie je ändert, fällt dieser Test).
        XCTAssertEqual(NEHotspotNetworkSecurityType.open.rawValue, 0)
        XCTAssertEqual(NEHotspotNetworkSecurityType.personal.rawValue, 2)
        XCTAssertEqual(NEHotspotNetworkSecurityType.enterprise.rawValue, 3)
        XCTAssertEqual(NEHotspotNetworkSecurityType.unknown.rawValue, 4)
    }
}

final class TagebuchTests: XCTestCase {
    private func eintrag(_ sekunden: Double, _ name: String? = "WLAN", geschuetzt: Bool = true) -> TagebuchEintrag {
        TagebuchEintrag(beginn: Date(timeIntervalSince1970: sekunden), wlanName: name, dauer: 60, geschuetzt: geschuetzt)
    }

    func testHoechstens500NeuesteZuerst() {
        var tb = Tagebuch()
        for i in 0..<520 { tb.hinzufuegen(eintrag(Double(i) * 100)) }
        XCTAssertEqual(tb.eintraege.count, Tagebuch.maximum)
        XCTAssertEqual(tb.eintraege.count, 500)
        XCTAssertEqual(tb.eintraege.first?.beginn, Date(timeIntervalSince1970: 519 * 100))
        XCTAssertEqual(tb.eintraege.last?.beginn, Date(timeIntervalSince1970: 20 * 100))
    }

    func testAeltererEintragWirdEinsortiert() {
        var tb = Tagebuch()
        tb.hinzufuegen(eintrag(1_000))
        tb.hinzufuegen(eintrag(3_000))
        tb.hinzufuegen(eintrag(2_000))
        XCTAssertEqual(tb.eintraege.map(\.beginn.timeIntervalSince1970), [3_000, 2_000, 1_000])
    }

    func testInitBegrenztAuch() {
        let tb = Tagebuch(eintraege: (0..<600).map { eintrag(Double($0)) })
        XCTAssertEqual(tb.eintraege.count, 500)
        XCTAssertEqual(tb.eintraege.first?.beginn.timeIntervalSince1970, 599)
    }

    func testSummen() {
        var tb = Tagebuch()
        tb.hinzufuegen(eintrag(1, "A"))
        tb.hinzufuegen(eintrag(2, "B"))
        tb.hinzufuegen(eintrag(3, "A"))
        tb.hinzufuegen(eintrag(4, "C", geschuetzt: false))
        XCTAssertEqual(tb.geschuetzteDauer, 180)
        XCTAssertEqual(tb.geschuetzteWLANs, 2)
        tb.leeren()
        XCTAssertTrue(tb.eintraege.isEmpty)
    }

    func testUngeschuetztNurEinmalJeStunde() {
        let jetzt = Date(timeIntervalSince1970: 10_000)
        let letzter = TagebuchEintrag(beginn: Date(timeIntervalSince1970: 9_000), wlanName: "Café", dauer: 0, geschuetzt: false)
        XCTAssertFalse(Tagebuch.sollUngeschuetztVermerken(name: "Café", letzter: letzter, jetzt: jetzt))
        XCTAssertTrue(Tagebuch.sollUngeschuetztVermerken(name: "Bahnhof", letzter: letzter, jetzt: jetzt))
        XCTAssertTrue(Tagebuch.sollUngeschuetztVermerken(name: "Café", letzter: letzter, jetzt: jetzt.addingTimeInterval(3_600)))
        XCTAssertTrue(Tagebuch.sollUngeschuetztVermerken(name: "Café", letzter: nil, jetzt: jetzt))
    }
}

final class ModellTests: XCTestCase {
    func testHomeTunnelKodierungOhneGeheimnisse() throws {
        let id = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
        let home = HomeTunnel(id: id, name: "FRITZ!Box Wien", art: .fritzIPSec, serverAdresse: "abc.myfritz.net",
                              konto: "anna", gruppe: "anna",
                              passwortRef: KeychainRef(account: "\(id.uuidString).passwort"),
                              geheimnisRef: KeychainRef(account: "\(id.uuidString).geheimnis"),
                              angelegt: Date(timeIntervalSince1970: 1_800_000_000))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(home)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        XCTAssertEqual(try decoder.decode(HomeTunnel.self, from: data), home)
        let json = String(data: data, encoding: .utf8) ?? ""
        XCTAssertTrue(json.contains("\"fritzIPSec\""))
        XCTAssertFalse(json.lowercased().contains("kennwort\":"))
        XCTAssertEqual(home.passwortKonto, "\(id.uuidString).passwort")
    }

    func testAblageSpeichertUndLaedt() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let ablage = Ablage(ordner: ordner)
        var tb = Tagebuch()
        tb.hinzufuegen(TagebuchEintrag(beginn: Date(timeIntervalSince1970: 1_800_000_000), wlanName: "Café Hawelka", dauer: 5_400, geschuetzt: true))
        XCTAssertTrue(ablage.speichern(tb, als: "tagebuch"))
        XCTAssertEqual(ablage.laden("tagebuch", als: Tagebuch.self), tb)
        XCTAssertNil(ablage.laden("fehlt", als: Tagebuch.self))
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Zuhause"], mobilfunkSchuetzen: true)
        XCTAssertTrue(ablage.speichern(e, als: "auto"))
        XCTAssertEqual(ablage.laden("auto", als: AutoSchutzEinstellungen.self), e)
    }

    func testAdresseBereinigenUndPruefen() {
        XCTAssertEqual(HomeTunnel.bereinigteAdresse("  https://ABC123.MyFritz.net/login "), "abc123.myfritz.net")
        XCTAssertTrue(HomeTunnel.adresseIstPlausibel("abc123.myfritz.net"))
        XCTAssertTrue(HomeTunnel.adresseIstPlausibel("84.112.3.9"))
        XCTAssertFalse(HomeTunnel.adresseIstPlausibel("fritzbox"))
        XCTAssertFalse(HomeTunnel.adresseIstPlausibel("abc..net"))
        XCTAssertFalse(HomeTunnel.adresseIstPlausibel("mein zuhause.de"))
    }

    func testEinrichtungsFehler() {
        var e = EinrichtungsEingabe()
        XCTAssertEqual(e.fehler(), [.nameFehlt, .adresseFehlt, .kontoFehlt, .kennwortFehlt, .geheimnisFehlt])
        e = EinrichtungsEingabe(name: "Wien", art: .fritzIPSec, serverAdresse: "abc.myfritz.net", konto: "anna",
                                kennwort: "geheim", gruppe: "", geheimnis: "schluessel")
        XCTAssertEqual(e.fehler(), [])
        XCTAssertEqual(e.wirksameGruppe, "anna")
        e.art = .ikev2
        e.geheimnis = ""
        XCTAssertEqual(e.fehler(), [])
        XCTAssertEqual(e.wirksameGruppe, "")
        e.serverAdresse = "keinpunkt"
        XCTAssertEqual(e.fehler(), [.adresseUngueltig])
    }

    func testKonfigNameEnthaeltID() {
        let home = HomeTunnel(name: "Ferienwohnung", art: .ikev2, serverAdresse: "x.dyndns.org", konto: "a", gruppe: "")
        XCTAssertEqual(KonfigName.id(aus: KonfigName.text(fuer: home)), home.id)
        XCTAssertNil(KonfigName.id(aus: "Anderes VPN"))
        XCTAssertNil(KonfigName.id(aus: nil))
    }

    func testFehlertexte() {
        XCTAssertEqual(Fehlertexte.schluessel(domain: "NEVPNErrorDomain", code: 5, nachricht: "permission denied"), "error.config.denied")
        XCTAssertEqual(Fehlertexte.schluessel(domain: "NEVPNErrorDomain", code: 1), "error.config.invalid")
        XCTAssertEqual(Fehlertexte.schluessel(domain: "NEVPNConnectionErrorDomain", code: 8), "error.auth")
        XCTAssertEqual(Fehlertexte.schluessel(domain: "NEVPNConnectionErrorDomain", code: 5), "error.server.notfound")
        XCTAssertEqual(Fehlertexte.schluessel(domain: "Anders", code: 1), "error.unknown")
        XCTAssertEqual(NEVPNError.Code.configurationReadWriteFailed.rawValue, 5)
    }
}

final class FreischaltungTests: XCTestCase {
    private func home(_ name: String, _ tage: Double) -> HomeTunnel {
        HomeTunnel(name: name, art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "a", gruppe: "a",
                   angelegt: Date(timeIntervalSince1970: tage * 86_400))
    }

    func testGratisGrenzen() {
        let f = Freischaltung(plus: false)
        XCTAssertTrue(f.erlaubt(.verbindenVonHand))
        XCTAssertTrue(f.erlaubt(.wlanPruefung))
        XCTAssertFalse(f.erlaubt(.autoSchutz))
        XCTAssertFalse(f.erlaubt(.mehrereZuhause))
        XCTAssertFalse(f.erlaubt(.tagebuch))
        XCTAssertTrue(f.darfZuhauseAnlegen(vorhanden: 0))
        XCTAssertFalse(f.darfZuhauseAnlegen(vorhanden: 1))
    }

    func testPlusSchaltetAllesFrei() {
        let f = Freischaltung(plus: true)
        XCTAssertTrue(Funktion.allCases.allSatisfy { f.erlaubt($0) })
        XCTAssertTrue(f.darfZuhauseAnlegen(vorhanden: 5))
    }

    func testGratisNutztNurDasErsteZuhause() {
        let a = home("Ferien", 20), b = home("Wien", 10), c = home("Büro", 30)
        XCTAssertEqual(Freischaltung(plus: false).nutzbar([a, b, c]), [b])
        XCTAssertEqual(Freischaltung(plus: true).nutzbar([a, b, c]), [a, b, c])
        XCTAssertEqual(Freischaltung(plus: false).nutzbar([]), [])
    }

    func testProduktID() {
        XCTAssertEqual(Produkt.plusID, "com.nielspiter.heimtunnel.plus")
    }
}
