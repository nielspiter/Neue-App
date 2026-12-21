import XCTest
@testable import Heimtunnel

/// Tagebuch: echte Zeiten statt erfundener Dauer.
final class VerbindungsZeitenTests: XCTestCase {
    private let zehn = Date(timeIntervalSince1970: 1_800_000_000)   // steht für 10:00 Uhr
    private func um(_ minuten: Double) -> Date { zehn.addingTimeInterval(minuten * 60) }

    /// Tunnel endet 10:05, App öffnet 18:00: nicht 8 Stunden, sondern „Dauer unbekannt“.
    func testSpaeterGeoeffneteAppErfindetKeineDauer() {
        let id = UUID()
        var uhr = VerbindungsUhr()
        XCTAssertTrue(uhr.verbunden(seit: um(0), zuhauseID: id).neu)
        uhr.ergaenzen(wlan: "Café", vonHand: true)
        let ende = uhr.beendet(jetzt: um(480), gesehen: false)
        XCTAssertNil(ende?.dauer)
        XCTAssertEqual(ende?.wlan, "Café")
        XCTAssertEqual(ende?.zuhauseID, id)
        XCTAssertNil(uhr.beendet(jetzt: um(481), gesehen: true), "nur einmal melden")
    }

    func testMiterlebtesEndeHatEineDauer() {
        var uhr = VerbindungsUhr()
        _ = uhr.verbunden(seit: um(0), zuhauseID: nil)
        XCTAssertEqual(uhr.beendet(jetzt: um(5), gesehen: true)?.dauer, 300)
    }

    /// iOS verbindet zwischendurch neu: Der alte Beginn geht nicht verloren.
    func testNeuverbindungUeberschreibtDenAltenBeginnNicht() {
        var uhr = VerbindungsUhr()
        _ = uhr.verbunden(seit: um(0), zuhauseID: nil)
        XCTAssertFalse(uhr.verbunden(seit: um(0).addingTimeInterval(1), zuhauseID: nil).neu)
        let meldung = uhr.verbunden(seit: um(60), zuhauseID: nil)
        XCTAssertTrue(meldung.neu)
        XCTAssertEqual(meldung.vorige?.beginn, um(0))
        XCTAssertNil(meldung.vorige?.dauer)
        XCTAssertEqual(uhr.offen?.beginn, um(60))
    }

    func testUhrUeberlebtDasBeendenDerApp() {
        let d = UserDefaults(suiteName: "uhr-\(UUID().uuidString)")!
        var uhr = VerbindungsUhr()
        _ = uhr.verbunden(seit: um(0), zuhauseID: nil)
        uhr.sichern(d)
        XCTAssertEqual(VerbindungsUhr.laden(d).offen?.beginn, um(0))
    }

    /// Protokoll der Erweiterung: zwei Verbindungen bei beendeter App, die letzte läuft noch.
    func testProtokollDerErweiterung() {
        let id = UUID()
        var p = VerbindungsProtokoll.gestartet([], jetzt: um(0), zuhauseID: id.uuidString, vonHand: false)
        p = VerbindungsProtokoll.beendet(p, jetzt: um(5))
        p = VerbindungsProtokoll.gestartet(p, jetzt: um(30), zuhauseID: id.uuidString, vonHand: true)
        let teile = VerbindungsProtokoll.aufteilen(p, laeuft: true)
        XCTAssertEqual(teile.fertig.map(VerbindungsEnde.init), [VerbindungsEnde(beginn: um(0), dauer: 300, zuhauseID: id)])
        XCTAssertEqual(teile.rest.count, 1)
        // Läuft nichts mehr und fehlt das Ende (iPhone aus), bleibt die Dauer unbekannt.
        XCTAssertNil(VerbindungsProtokoll.aufteilen(p, laeuft: false).fertig.last.map(VerbindungsEnde.init)?.dauer)
        XCTAssertEqual(VerbindungsProtokoll.beendet([], jetzt: um(1)), [])
    }

    func testDoppelteMeldungErgaenztStattZuVerdoppeln() {
        var t = Tagebuch()
        t.eintragenOderErgaenzen(TagebuchEintrag(beginn: um(0), wlanName: "Café", dauer: 0, geschuetzt: true, automatisch: false, dauerUnbekannt: true))
        t.eintragenOderErgaenzen(TagebuchEintrag(beginn: um(0).addingTimeInterval(3), wlanName: nil, dauer: 300, geschuetzt: true, zuhauseName: "Wien", automatisch: true))
        XCTAssertEqual(t.eintraege.count, 1)
        XCTAssertEqual(t.eintraege[0].dauer, 300)
        XCTAssertNil(t.eintraege[0].dauerUnbekannt)
        XCTAssertEqual(t.eintraege[0].wlanName, "Café")
        XCTAssertEqual(t.eintraege[0].zuhauseName, "Wien")
        XCTAssertEqual(t.eintraege[0].automatisch, false)
        t.eintragenOderErgaenzen(TagebuchEintrag(beginn: um(90), wlanName: nil, dauer: 60, geschuetzt: true))
        XCTAssertEqual(t.eintraege.count, 2)
    }
}

@MainActor
final class ZielUndHeimnetzTests: XCTestCase {
    private func konfig(_ netze: String) throws -> WireGuardKonfig {
        let key = Data(repeating: 7, count: 32).base64EncodedString()
        let text = "[Interface]\nPrivateKey = \(key)\nAddress = 192.168.178.201/24\n[Peer]\nPublicKey = \(key)\nAllowedIPs = \(netze)\nEndpoint = abc.myfritz.net:51820\n"
        return try WireGuardKonfig.lesen(text).get()
    }

    func testNurHeimnetzWirdGemerkt() throws {
        let nur = HomeTunnel.wireGuard(name: "Wien", ersatzName: "Z", konfig: try konfig("192.168.178.0/24"))
        XCTAssertEqual(nur.nurHeimnetz, true)
        XCTAssertEqual(HomeTunnel.wireGuard(name: "Wien", ersatzName: "Z", konfig: try konfig("0.0.0.0/0")).nurHeimnetz, false)
        let zurueck = try JSONDecoder().decode(HomeTunnel.self, from: JSONEncoder().encode(nur))
        XCTAssertEqual(zurueck.nurHeimnetz, true)
    }

    func testBearbeitenBehaeltDieKennung() {
        let alt = HomeTunnel(name: "Alt", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "anna", gruppe: "anna")
        let neu = alt.geaendert(mit: EinrichtungsEingabe(name: " Neu ", art: .fritzIPSec, serverAdresse: "https://B.myfritz.net/", konto: "ben",
                                                         kennwort: "x", gruppe: "", geheimnis: "y"))
        XCTAssertEqual(neu.id, alt.id)
        XCTAssertEqual(neu.name, "Neu")
        XCTAssertEqual(neu.serverAdresse, "b.myfritz.net")
        XCTAssertEqual(neu.gruppe, "ben")
        XCTAssertEqual(neu.passwortKonto, alt.passwortKonto)
    }

    func testAutoSchutzMitAnderemZielWirdErkannt() {
        let a = UUID(), b = UUID()
        XCTAssertTrue(TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: b, eingerichtet: a, autoAn: true))
        XCTAssertFalse(TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: a, eingerichtet: a, autoAn: true))
        XCTAssertFalse(TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: b, eingerichtet: a, autoAn: false))
        XCTAssertFalse(TunnelBedienung.autoSchutzZeigtAufAnderes(ziel: b, eingerichtet: nil, autoAn: true))
    }

    func testRoehreUndTitelFolgenDemZustand() {
        XCTAssertEqual(StreckeAnsicht.fuellung(.aus), 0)
        XCTAssertEqual(StreckeAnsicht.fuellung(.verbindet), 0.5)
        XCTAssertEqual(StreckeAnsicht.fuellung(.verbunden), 1)
        let offen = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: false)
        XCTAssertEqual(StartAnsicht.lageKey(offen), "start.title.open")
        XCTAssertEqual(StartAnsicht.lageKey(nil), "start.title.off")
    }

    /// D4: keine Schrift unter 13 pt im Quelltext der Stilwerte (Nebentext-Grau dunkler).
    func testNebentextIstKraeftigGenug() {
        XCTAssertEqual(HTStyle.aktiv.leise.hell, 0x5A636B)
    }
}
