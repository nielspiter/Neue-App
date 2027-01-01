import XCTest
import UIKit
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
        XCTAssertFalse(e.istVertraut("Café Lindeneck"))
        XCTAssertFalse(e.istVertraut(nil))
    }
}

final class WLANBewertungTests: XCTestCase {
    func testOffenesCafeWLANIstRot() {
        let b = WLANBefund(name: "Café Lindeneck", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden)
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
        tb.hinzufuegen(TagebuchEintrag(beginn: Date(timeIntervalSince1970: 1_800_000_000), wlanName: "Café Lindeneck", dauer: 5_400, geschuetzt: true))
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
        XCTAssertTrue(KonfigName.text(fuer: home).hasPrefix("Homevia · "))
        XCTAssertEqual(KonfigName.id(aus: "Heimtunnel · Alt · \(home.id.uuidString)"), home.id)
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

/// Platz 1 „Statuslampen“: Herkunfts-Etiketten, Tagesbänder, Zählwerk, Besuche, Tabelle.
final class StatuslampenLogikTests: XCTestCase {
    private var utc: Calendar {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "UTC") ?? .current
        return k
    }

    func testHerkunftEhrlich() {
        let offen = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .vermutet, zuhause: .adresseGefunden)
        let z = WLANBewertung.zeugnis(offen)
        XCTAssertEqual(z.zeilen.map { WLANBewertung.herkunft($0, befund: offen) }, [.vonIOS, .vermutet, .adresseOk])
        let unbekannt = WLANBefund(name: nil, sicherheit: .unbekannt, anmeldeseite: .keine, zuhause: .nichtGeprueft)
        let z2 = WLANBewertung.zeugnis(unbekannt)
        XCTAssertEqual(z2.zeilen.map { WLANBewertung.herkunft($0, befund: unbekannt) }, [.nichtPruefbar, .gemessen, .nichtPruefbar])
        XCTAssertEqual(WLANBewertung.kurzKey(z.zeilen[0]), "check.enc.open.short")
        XCTAssertEqual(WLANBewertung.titelKey(.zuhause), "check.row.home")
    }

    func testTagesAbschnitteWerdenAmTagAbgeschnitten() {
        let tag = Date(timeIntervalSince1970: 86_400 * 10)          // 00:00 UTC
        let tb = Tagebuch(eintraege: [
            TagebuchEintrag(beginn: tag.addingTimeInterval(6 * 3_600), wlanName: "A", dauer: 6 * 3_600, geschuetzt: true),
            TagebuchEintrag(beginn: tag.addingTimeInterval(-3_600), wlanName: "B", dauer: 7_200, geschuetzt: true),
            TagebuchEintrag(beginn: tag.addingTimeInterval(18 * 3_600), wlanName: "C", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: tag.addingTimeInterval(-86_400), wlanName: "D", dauer: 60, geschuetzt: true)
        ])
        let a = tb.abschnitte(am: tag.addingTimeInterval(3_600), kalender: utc, mindestens: 1_800)
        XCTAssertEqual(a.count, 3)
        XCTAssertEqual(a[0], TagesAbschnitt(von: 0, bis: 1.0 / 24, geschuetzt: true))
        XCTAssertEqual(a[1], TagesAbschnitt(von: 0.25, bis: 0.5, geschuetzt: true))
        XCTAssertEqual(a[2].von, 0.75, accuracy: 0.0001)
        XCTAssertEqual(a[2].bis, 0.75 + 0.5 / 24, accuracy: 0.0001)
        XCTAssertFalse(a[2].geschuetzt)
    }

    func testZaehlwerkZaehltVerschiedeneWLANsDerLetzten7Tage() {
        let jetzt = Date(timeIntervalSince1970: 86_400 * 20 + 3_600)
        let tb = Tagebuch(eintraege: [
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-600), wlanName: "Café", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-300), wlanName: "Café", dauer: 300, geschuetzt: true),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 2), wlanName: "Zug", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 3), wlanName: nil, dauer: 600, geschuetzt: true),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 9), wlanName: "Alt", dauer: 600, geschuetzt: true)
        ])
        XCTAssertEqual(tb.zaehlwerk(bis: jetzt, tage: 7, kalender: utc), Zaehlwerk(geschuetzt: 1, gesamt: 2))
        XCTAssertEqual(Tagebuch().zaehlwerk(bis: jetzt, kalender: utc), Zaehlwerk(geschuetzt: 0, gesamt: 0))
    }

    func testAusreisserUndNachOrten() {
        let jetzt = Date(timeIntervalSince1970: 86_400 * 20 + 3_600)
        let tb = Tagebuch(eintraege: [
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-600), wlanName: "Café", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-300), wlanName: "Café", dauer: 300, geschuetzt: true),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 2), wlanName: "Zug", dauer: 1_200, geschuetzt: true),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 3), wlanName: nil, dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: jetzt.addingTimeInterval(-86_400 * 9), wlanName: "Alt", dauer: 0, geschuetzt: false)
        ])
        let aus = tb.ausreisser(bis: jetzt, kalender: utc)
        XCTAssertEqual(aus.map(\.wlanName), ["Café"])
        let orte = tb.nachOrten()
        XCTAssertEqual(orte.map(\.name), ["Café", "Alt", "Zug"])
        XCTAssertEqual(orte[0].besuche, 2)
        XCTAssertEqual(orte[0].geschuetzt, 1)
        XCTAssertEqual(orte[0].dauer, 300)
        XCTAssertFalse(orte[0].immerGeschuetzt)
        XCTAssertTrue(orte[2].immerGeschuetzt)
    }

    func testBesucheUndTabelle() {
        let tb = Tagebuch(eintraege: [
            TagebuchEintrag(beginn: Date(timeIntervalSince1970: 0), wlanName: "Café; Ecke", dauer: 1_800, geschuetzt: true),
            TagebuchEintrag(beginn: Date(timeIntervalSince1970: 60), wlanName: "Café; Ecke", dauer: 0, geschuetzt: false),
            TagebuchEintrag(beginn: Date(timeIntervalSince1970: 120), wlanName: nil, dauer: 90, geschuetzt: true)
        ])
        XCTAssertEqual(tb.besuche(wlan: "Café; Ecke"), Besuche(gesamt: 2, geschuetzt: 1))
        XCTAssertEqual(tb.besuche(wlan: "Zug"), Besuche(gesamt: 0, geschuetzt: 0))
        let csv = tb.tabelle(kopf: ["Beginn", "WLAN", "Minuten", "Mit Tunnel"], ja: "ja", nein: "nein", ohneWLAN: "Mobilfunk")
        let zeilen = csv.split(separator: "\n").map(String.init)
        XCTAssertEqual(zeilen.count, 4)
        XCTAssertEqual(zeilen[0], "Beginn;WLAN;Minuten;Mit Tunnel")
        XCTAssertEqual(zeilen[1], "1970-01-01T00:02:00Z;Mobilfunk;1;ja", "dieselben Minuten wie im Tagebuch")
        XCTAssertEqual(zeilen[3], "1970-01-01T00:00:00Z;\"Café; Ecke\";30;ja")
    }

    func testTabelleZeigtDieMinutenDerListeUndKeineFormeln() {
        let beginn = Date(timeIntervalSince1970: 0)
        for (dauer, minuten) in [(2_740.0, "45"), (20.0, "1")] {
            let e = TagebuchEintrag(beginn: beginn, wlanName: "Café", dauer: dauer, geschuetzt: true)
            XCTAssertEqual(String(e.minuten), minuten)
            let csv = Tagebuch(eintraege: [e]).tabelle(kopf: ["K"], ja: "ja", nein: "nein", ohneWLAN: "-")
            XCTAssertEqual(csv, "K\n1970-01-01T00:00:00Z;Café;\(minuten);ja\n")
        }
        for name in ["=1+1", "+49", "-frei", "@cafe"] {
            let e = TagebuchEintrag(beginn: beginn, wlanName: name, dauer: 60, geschuetzt: true)
            let csv = Tagebuch(eintraege: [e]).tabelle(kopf: ["K"], ja: "ja", nein: "nein", ohneWLAN: "Mobilfunk")
            XCTAssertEqual(csv, "K\n1970-01-01T00:00:00Z;'\(name);1;ja\n")
        }
    }
}

/// Nachbesserung mit 53 Videos (14.12.2026): Notbremse.
final class NotbremseTests: XCTestCase {
    func testOhnePlusOderAusNormal() {
        XCTAssertEqual(TunnelVerkehr.aus(nil), .normal)
        XCTAssertEqual(TunnelVerkehr.aus(AutoSchutzEinstellungen(aktiv: true)), .normal)
    }

    func testNotbremseSperrtAllesAusserLokalemNetz() {
        let v = TunnelVerkehr.aus(AutoSchutzEinstellungen(notbremse: true))
        XCTAssertTrue(v.allesDurchTunnel)
        XCTAssertTrue(v.lokalesNetzFrei)
        let p = NEVPNProtocolIKEv2()
        v.anwenden(auf: p)
        XCTAssertTrue(p.includeAllNetworks)
        XCTAssertTrue(p.excludeLocalNetworks)
        TunnelVerkehr.normal.anwenden(auf: p)
        XCTAssertFalse(p.includeAllNetworks)
    }

    func testAlteDateiOhneNotbremseLaedt() throws {
        let alt = #"{"aktiv":true,"vertrauteWLANs":["Zuhause"],"mobilfunkSchuetzen":true}"#.data(using: .utf8)!
        let e = try JSONDecoder().decode(AutoSchutzEinstellungen.self, from: alt)
        XCTAssertEqual(e, AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Zuhause"], mobilfunkSchuetzen: true, notbremse: false))
        let rund = try JSONDecoder().decode(AutoSchutzEinstellungen.self,
                                            from: JSONEncoder().encode(AutoSchutzEinstellungen(notbremse: true)))
        XCTAssertTrue(rund.notbremse)
    }
}

/// WireGuard Phase 2, Schritt 1: FRITZ!Box-Datei bzw. QR-Inhalt lesen.
final class WireGuardKonfigTests: XCTestCase {
    let priv = "/KYBVnXcGvbw2uGWUNsdHN7L+K9gV2sFdmyuc3NYlV0="
    let pub = "q8dX3gw3ebV7MqmF+8FJf8ytjR9Y93uh+mfcL3Hs3wg="
    let psk = "UefLyNqcx6B0qmy/m3keVyU4s/1KQF+yT3BGoZdfq2s="

    var fritz: String {
        """
        [Interface]
        PrivateKey = \(priv)
        Address = 192.168.178.201/24,fddd:1234::201/64
        DNS = 192.168.178.1,fddd:1234::1
        DNS = fritz.box

        [Peer]
        PublicKey = \(pub)
        PresharedKey = \(psk)
        AllowedIPs = 192.168.178.0/24,0.0.0.0/0,fddd:1234::/64,::/0
        Endpoint = k7m2x9q4w1.myfritz.net:58216
        PersistentKeepalive = 25
        """
    }

    func testFritzBoxDateiWirdGelesen() throws {
        let k = try WireGuardKonfig.lesen(fritz).get()
        XCTAssertEqual(k.schnittstelle.privaterSchluessel, priv)
        XCTAssertEqual(k.schnittstelle.adressen, ["192.168.178.201/24", "fddd:1234::201/64"])
        XCTAssertEqual(k.schnittstelle.dns, ["192.168.178.1", "fddd:1234::1", "fritz.box"])
        XCTAssertEqual(k.gegenstellen.count, 1)
        XCTAssertEqual(k.gegenstellen[0].gemeinsamerSchluessel, psk)
        XCTAssertEqual(k.gegenstellen[0].keepalive, 25)
        XCTAssertTrue(k.allesUeberZuhause)
        XCTAssertEqual(k.serverName, "k7m2x9q4w1.myfritz.net")
    }

    func testNurHeimnetzUndKommentareUndWindowsZeilen() throws {
        let text = "# von der FRITZ!Box\r\n[Interface]\r\nprivatekey = \(priv)\r\naddress = 10.0.0.2/32\r\n[Peer]\r\npublickey = \(pub)\r\nallowedips = 192.168.178.0/24 # nur Heimnetz\r\nendpoint = 203.0.113.7:51820\r\n"
        let k = try WireGuardKonfig.lesen(text).get()
        XCTAssertFalse(k.allesUeberZuhause)
        XCTAssertNil(k.gegenstellen[0].gemeinsamerSchluessel)
        XCTAssertEqual(k.serverName, "203.0.113.7")
    }

    func testHinUndZurueck() throws {
        let k = try WireGuardKonfig.lesen(fritz).get()
        XCTAssertEqual(try WireGuardKonfig.lesen(k.wgQuickText).get(), k)
    }

    func testFehler() {
        func f(_ t: String) -> WireGuardKonfig.Fehler? {
            if case .failure(let e) = WireGuardKonfig.lesen(t) { return e }
            return nil
        }
        XCTAssertEqual(f("  \n# nur Kommentar\n"), .leer)
        XCTAssertEqual(f("[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/0"), .keinInterface)
        XCTAssertEqual(f("[Interface]\nPrivateKey = \(priv)\nAddress = 10.0.0.2/32"), .keinPeer)
        XCTAssertEqual(f("[Interface]\nPrivateKey = kurz\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/0"), .privaterSchluessel)
        XCTAssertEqual(f("[Interface]\nPrivateKey = \(priv)\nAddress = 10.0.0.300/32\n[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/0"), .adresse)
        XCTAssertEqual(f("[Interface]\nPrivateKey = \(priv)\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/33"), .erlaubteIPs)
        XCTAssertEqual(f("[Interface]\nPrivateKey = \(priv)\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/0\nEndpoint = box.myfritz.net"), .endpunkt)
        XCTAssertEqual(f("[Interface]\nPrivateKey = \(priv)\nAddress = 10.0.0.2/32\nMTU = 99\n[Peer]\nPublicKey = \(pub)\nAllowedIPs = 0.0.0.0/0"), .zahl)
        XCTAssertEqual(f("Hallo Welt"), .unbekannteZeile)
    }

    func testEndpunkte() {
        XCTAssertEqual(WireGuardKonfig.endpunktTeile("[2001:db8::1]:51820")?.port, 51820)
        XCTAssertEqual(WireGuardKonfig.endpunktTeile("Box.MyFritz.net:1")?.host, "box.myfritz.net")
        XCTAssertNil(WireGuardKonfig.endpunktTeile("box.myfritz.net:0"))
        XCTAssertNil(WireGuardKonfig.endpunktTeile("2001:db8::1:51820"))
        XCTAssertTrue(WireGuardKonfig.istCIDR("::/0"))
        XCTAssertFalse(WireGuardKonfig.istCIDR("1:2:3:4:5:6:7:8:9/64"))
    }
}

/// Pause mit Zeitwahl (Katalog B10).
final class AutoPauseTests: XCTestCase {
    func testWahlUndEnde() {
        XCTAssertEqual(AutoPause.wahl, [900, 3_600, 86_400])
        let jetzt = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(AutoPause.ende(ab: jetzt, dauer: 900), Date(timeIntervalSince1970: 1_900))
        XCTAssertEqual(AutoPause.ende(ab: jetzt, dauer: 5), Date(timeIntervalSince1970: 1_060))
    }

    func testVorbei() {
        let bis = Date(timeIntervalSince1970: 2_000)
        XCTAssertFalse(AutoPause.istVorbei(bis: nil, jetzt: .distantFuture))
        XCTAssertFalse(AutoPause.istVorbei(bis: bis, jetzt: Date(timeIntervalSince1970: 1_999)))
        XCTAssertTrue(AutoPause.istVorbei(bis: bis, jetzt: bis))
    }

    func testPausiertNachNeustart() {
        XCTAssertTrue(AutoPause.istPausiert(regelnVorhanden: true, eingeschaltet: false))
        XCTAssertFalse(AutoPause.istPausiert(regelnVorhanden: true, eingeschaltet: true))
        XCTAssertFalse(AutoPause.istPausiert(regelnVorhanden: false, eingeschaltet: false))
    }
}

/// Regeln 22:55/23:00: aktiver Grundstil leicht, Hintergrund nicht beige/creme, Schriften eingebunden.
final class GrundstilTests: XCTestCase {
    private func istBeige(_ hex: UInt32) -> Bool {
        let r = CGFloat((hex >> 16) & 0xFF) / 255, g = CGFloat((hex >> 8) & 0xFF) / 255, b = CGFloat(hex & 0xFF) / 255
        var h: CGFloat = 0, s: CGFloat = 0, v: CGFloat = 0, a: CGFloat = 0
        UIColor(red: r, green: g, blue: b, alpha: 1).getHue(&h, saturation: &s, brightness: &v, alpha: &a)
        return h * 360 >= 20 && h * 360 <= 60 && s >= 0.03 && v >= 0.85
    }

    func testAktiverStilIstLeichtUndNichtBeige() {
        let s = HTStyle.aktiv
        XCTAssertTrue(s.leicht)
        XCTAssertLessThanOrEqual(s.rahmen, 1)
        XCTAssertEqual(s.unterkante, 0)
        XCTAssertFalse(istBeige(s.grund.hell))
        XCTAssertFalse(istBeige(s.feld.hell))
    }

    func testSchriftenDesAktivenStilsVorhanden() {
        let s = HTStyle.aktiv
        // „System-…“ = bewusst iOS-Systemschrift (SF Pro, Projektstandard Design); alle anderen müssen als Datei vorliegen.
        for name in [s.titelFett, s.textNormal, s.textMittel, s.monoNormal] + (s.zahlLeicht.map { [$0] } ?? []) where !name.hasPrefix("System-") {
            XCTAssertNotNil(UIFont(name: name, size: 12), name)
        }
    }

    /// Projektstandard Design (14.12. 23:25): Markenfarbe nicht Grün, Braun, Rot, Ocker, Oliv; Hintergrund Weiß oder kühles Hellgrau.
    func testMarkenfarbeErlaubt() {
        let s = HTStyle.aktiv
        let hex = s.akzent.hell
        let r = CGFloat((hex >> 16) & 0xFF) / 255, g = CGFloat((hex >> 8) & 0xFF) / 255, b = CGFloat(hex & 0xFF) / 255
        var h: CGFloat = 0, sat: CGFloat = 0, v: CGFloat = 0, a: CGFloat = 0
        UIColor(red: r, green: g, blue: b, alpha: 1).getHue(&h, saturation: &sat, brightness: &v, alpha: &a)
        let grad = h * 360
        let bunt = sat > 0.2 && v > 0.2
        XCTAssertFalse(bunt && (grad < 60 || (grad > 75 && grad < 165) || grad > 345), "Markenfarbe \(String(hex, radix: 16))")
        XCTAssertEqual(s.grund.hell, 0xFFFFFF)
    }
}
