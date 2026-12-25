import XCTest
import SwiftUI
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

/// Nachprüfung 22.12.2026 (N1–N5).
@MainActor
final class NachpruefungTests: XCTestCase {
    private let zehn = Date(timeIntervalSince1970: 1_800_000_000)
    private func eintrag(_ von: TimeInterval, _ dauer: TimeInterval, unbekannt: Bool? = nil) -> TagebuchEintrag {
        TagebuchEintrag(beginn: zehn.addingTimeInterval(von), wlanName: nil, dauer: dauer, geschuetzt: true, dauerUnbekannt: unbekannt)
    }

    /// N1: Verbunden mit A (nur Heimnetz), dann B gewählt: Gesagt wird weiter A.
    func testStartNenntDasVerbundeneZuhause() {
        var a = HomeTunnel(name: "A", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        a.nurHeimnetz = true
        let b = HomeTunnel(name: "B", art: .ikev2, serverAdresse: "b.dyndns.org", konto: "x", gruppe: "")
        for zustand in [TunnelZustand.verbunden, .verbindet, .trennt] {
            let ziel = TunnelBedienung.laufendesZiel([a, b], gewaehlt: b, eingerichtet: a.id, zustand: zustand)
            XCTAssertEqual(ziel?.id, a.id)
            XCTAssertEqual(ziel?.nurHeimnetz, true)
        }
        XCTAssertEqual(TunnelBedienung.laufendesZiel([a, b], gewaehlt: b, eingerichtet: a.id, zustand: .aus)?.id, b.id)
        XCTAssertEqual(TunnelBedienung.laufendesZiel([a, b], gewaehlt: b, eingerichtet: nil, zustand: .verbunden)?.id, b.id)
    }

    /// N2: „an“ steht nur da, wenn iOS die Regeln wirklich hat.
    func testAutoSchutzSagtNurAnWennIOSIhnHat() {
        let id = UUID()
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: id, regelnAktiv: true, pausiert: false), .an)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: nil, regelnAktiv: true, pausiert: false), .nichtEingerichtet)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: id, regelnAktiv: false, pausiert: false), .nichtEingerichtet)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: id, regelnAktiv: false, pausiert: true), .pausiert)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: false, eingerichtet: id, regelnAktiv: false, pausiert: false), .aus)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: false, schalter: true, eingerichtet: id, regelnAktiv: false, pausiert: false), .aus)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: false, schalter: true, eingerichtet: nil, regelnAktiv: false, pausiert: false), .aus)
        // M1: Ausgeschaltet, aber iOS hat die Regeln noch: nicht „aus“ sagen.
        XCTAssertEqual(TunnelBedienung.autoStand(plus: true, schalter: false, eingerichtet: id, regelnAktiv: true, pausiert: false), .nochAn)
        XCTAssertNotEqual(T(TunnelBedienung.AutoStand.nichtEingerichtet.key), T(TunnelBedienung.AutoStand.an.key))
    }

    /// N3: 20 Sekunden und gleich darauf eine Stunde sind zwei Verbindungen.
    func testZweiKurzHintereinanderBleibenZwei() {
        var t = Tagebuch()
        t.eintragenOderErgaenzen(eintrag(0, 20))
        t.eintragenOderErgaenzen(eintrag(40, 3600))
        XCTAssertEqual(t.eintraege.count, 2)
        XCTAssertEqual(t.geschuetzteDauer, 3620)
        // Meldung ohne Ende, die mitten in einer bekannten Verbindung liegt, gehört dazu; eine danach nicht.
        t.eintragenOderErgaenzen(eintrag(50, 0, unbekannt: true))
        XCTAssertEqual(t.eintraege.count, 2)
        t.eintragenOderErgaenzen(eintrag(4000, 0, unbekannt: true))
        XCTAssertEqual(t.eintraege.count, 3)
    }

    /// N4: Netzwechsel während der Prüfung: Am Ende steht das zweite Netz, das erste erscheint nie.
    func testWechselWaehrendDerPruefungZaehlt() async throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")
        let daten = AppDaten(ablage: Ablage(ordner: ordner))
        var netz = "Erstes"
        var gemessen: [String] = []
        daten.messen = { _, _ in
            let name = netz
            gemessen.append(name)
            try? await Task.sleep(nanoseconds: 400_000_000)
            return WLANBefund(name: name, sicherheit: .offen, anmeldeseite: .keine, zuhause: .nichtGeprueft, vertraut: false)
        }
        let lauf = Task { await daten.wlanPruefen(tunnelAn: false, tagebuchAn: true) }
        try await Task.sleep(nanoseconds: 150_000_000)
        XCTAssertTrue(daten.pruefungLaeuft)
        netz = "Zweites"
        await daten.wlanPruefen(tunnelAn: false, tagebuchAn: true)
        XCTAssertNil(daten.letzterBefund, "das alte Ergebnis erscheint nicht")
        await lauf.value
        XCTAssertEqual(daten.letzterBefund?.name, "Zweites")
        XCTAssertEqual(gemessen, ["Erstes", "Zweites"])
        XCTAssertEqual(daten.tagebuch.eintraege.map(\.wlanName), ["Zweites"])
        XCTAssertFalse(daten.pruefungLaeuft)
    }

    /// N5: Die Notbremse gilt nicht, wo der Tunnel nur das Heimnetz annimmt (sonst kein Internet).
    func testNotbremseNichtBeiNurHeimnetz() {
        let e = AutoSchutzEinstellungen(notbremse: true)
        XCTAssertTrue(TunnelVerkehr.aus(e).allesDurchTunnel)
        XCTAssertFalse(TunnelVerkehr.aus(e, nurHeimnetz: true).allesDurchTunnel)
    }

    /// Titel und Grund versprechen nicht mehr, als der Tunnel tut.
    func testGrundPasstZumTunnel() {
        let offen = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: false)
        // H2: „kein Kennwort“ steht jetzt als Ergebnis in der Zeile „WLAN-Prüfung“, nicht mehr im Satz.
        XCTAssertEqual(StartAnsicht.ortZeile(offen), "Café")
        XCTAssertEqual(StartAnsicht.pruefWert(offen, verbunden: false, nurHeimnetz: false).key, "check.val.open")
        XCTAssertNil(StartAnsicht.grundKey(offen, nurHeimnetz: false), "steht schon in Titel und Ort")
        XCTAssertEqual(StartAnsicht.grundKey(offen, nurHeimnetz: true), "start.why.homeonly")
        XCTAssertNil(StartAnsicht.grundKey(nil, nurHeimnetz: false))
    }

    /// Jede Schrift wächst mit der Systemeinstellung bis zu ihrer Größe für die größte Schrift, auf jedem Gerät.
    func testSchriftenWachsenMit() {
        let alle: [HTRolle] = [.titel, .ziel, .nummer, .satz, .zustand, .verbunden, .zeile, .zeileStark, .frage, .tag, .zusatz, .kosten, .wort, .begriff,
                               .liste, .listeStark, .plus, .knopf, .textknopf, .antwort, .marke, .kopf, .abschnitt, .aussage, .wahl, .eingabe, .name, .stunde]
        for rolle in alle {
            for platz in [HTPlatz(), HTPlatz(klein: true), HTPlatz(klein: true, schmal: true)] {
                let normal = rolle.schrift(platz, gross: false, faktor: 1), groesser = rolle.schrift(platz, gross: false, faktor: 1.1)
                XCTAssertGreaterThanOrEqual(normal.punkt, 13, "\(rolle)")
                if rolle != .ziel || platz.klein { XCTAssertGreaterThan(groesser.punkt, normal.punkt, "\(rolle)") }
                XCTAssertGreaterThanOrEqual(rolle.schrift(platz, gross: true, faktor: 3).punkt, normal.punkt, "\(rolle)")
                // Zeilenhöhe wie im Entwurf: Schrift und Zusatz ergeben sie genau.
                XCTAssertEqual(UIFont.systemFont(ofSize: normal.punkt).lineHeight + normal.zusatz, normal.hoehe, accuracy: 0.01)
            }
        }
        XCTAssertEqual(HTRolle.satz.schrift(HTPlatz(), gross: false, faktor: 1).punkt, 17)
        XCTAssertEqual(HTRolle.satz.schrift(HTPlatz(), gross: true, faktor: 3).punkt, 28)
        XCTAssertEqual(HTRolle.titel.schrift(HTPlatz(klein: true), gross: true, faktor: 3).punkt, 34)
    }

    func testZeichenOhneFarbeLesbar() {
        let b = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .nichtGeprueft, vertraut: false)
        XCTAssertEqual(WLANBewertung.zeugnis(b).zeilen.map { Befundzeichen($0, befund: b) }, [.kreuz, .haken, .strich])
    }
}

/// Bei der größten iPhone-Schrift muss die Bezahlseite stehen, statt endlos zu rechnen (leeres Bild 10c, 22.12.2026).
@MainActor
final class GroessteSchriftTests: XCTestCase {
    func testBezahlseiteStehtBeiGroessterSchrift() {
        let werte = UserDefaults.standard
        let vorher = werte.object(forKey: "seedDemo")
        werte.set(true, forKey: "seedDemo")
        defer { werte.set(vorher, forKey: "seedDemo") }
        let start = Date()
        for breite in [320.0, 393.0] {
            let seite = UIHostingController(rootView: BezahlAnsicht()
                .environmentObject(PlusStore())
                .environment(\.dynamicTypeSize, .accessibility5))
            let fenster = UIWindow(frame: CGRect(x: 0, y: 0, width: breite, height: 852))
            fenster.rootViewController = seite
            fenster.isHidden = false
            fenster.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.5))
            XCTAssertEqual(seite.view.bounds.width, breite, accuracy: 0.5)
            fenster.isHidden = true
        }
        XCTAssertLessThan(Date().timeIntervalSince(start), 15)
    }
}

/// Lauf 3, 23.12.2026: Auto-Schutz ausschalten, Röhre, Tagesstrahl.
@MainActor
final class Lauf3Tests: XCTestCase {
    private func befund(_ s: WLANSicherheit, name: String? = "Café", vertraut: Bool = false) -> WLANBefund {
        WLANBefund(name: name, sicherheit: s, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: vertraut)
    }

    /// M1: Eingerichtet ist A, gewählt B. Ausschalten schreibt A ohne Regeln, nicht nichts und nicht B.
    func testAusschaltenTrifftDasEingerichteteZuhause() {
        let a = HomeTunnel(name: "A", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        let b = HomeTunnel(name: "B", art: .ikev2, serverAdresse: "b.dyndns.org", konto: "x", gruppe: "")
        XCTAssertEqual(TunnelBedienung.regelZiel([a, b], eingerichtet: a.id)?.id, a.id)
        XCTAssertNil(TunnelBedienung.regelZiel([a, b], eingerichtet: nil))
        XCTAssertNil(TunnelBedienung.regelZiel([b], eingerichtet: a.id), "gelöschtes Zuhause")
        var e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: [], mobilfunkSchuetzen: false)
        XCTAssertFalse(AutoSchutzRegeln.regeln(e).isEmpty)
        e.aktiv = false
        XCTAssertTrue(AutoSchutzRegeln.regeln(e).isEmpty)
    }

    /// D1: Ohne Tunnel steht oben nie „an“, sondern der Grund.
    func testOhneTunnelNieAn() {
        let id = UUID()
        func stand(_ z: TunnelZustand, _ b: WLANBefund?, mobilfunk: Bool = false, fehler: Bool = false) -> TunnelBedienung.AutoStand {
            TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: id, regelnAktiv: true, pausiert: false,
                                      zustand: z, befund: b, mobilfunk: mobilfunk, fehler: fehler)
        }
        XCTAssertEqual(stand(.verbunden, befund(.offen)), .an)
        XCTAssertEqual(stand(.aus, befund(.offen)), .startetGleich)
        XCTAssertEqual(stand(.aus, befund(.offen), fehler: true), .versucht)
        XCTAssertEqual(stand(.aus, befund(.wpaPersonal, vertraut: true)), .vertraut)
        XCTAssertEqual(stand(.aus, befund(.keinWLAN, name: nil)), .nurWLAN)
        XCTAssertEqual(stand(.aus, befund(.keinWLAN, name: nil), mobilfunk: true), .startetGleich)
        XCTAssertEqual(stand(.aus, nil), .bereit)
        XCTAssertEqual(stand(.verbindet, befund(.offen)), .bereit)
        let alle: [TunnelBedienung.AutoStand] = [.aus, .nochAn, .pausiert, .nichtEingerichtet, .an, .startetGleich, .versucht, .vertraut, .nurWLAN, .bereit]
        XCTAssertEqual(Set(alle.map { T($0.key) }).count, alle.count, "jeder Stand hat ein eigenes Wort")
    }

    func testOrtZeile() {
        // H2: Ohne Namen bleibt der Satz ohne Ort, und ein sehr langer Name steht nur unter der Röhre.
        XCTAssertNil(StartAnsicht.ortZeile(befund(.offen, name: nil)))
        XCTAssertNil(StartAnsicht.ortZeile(befund(.offen, name: String(repeating: "a", count: 23))))
        XCTAssertEqual(StartAnsicht.ortZeile(befund(.wpaPersonal)), "Café")
        XCTAssertNil(StartAnsicht.ortZeile(befund(.keinWLAN, name: nil)))
        XCTAssertNil(StartAnsicht.ortZeile(nil))
    }

    /// D4: Verbunden ist nichts rot; ohne Tunnel und bei „nur Heimnetz“ steht kein „geschützt“.
    func testPruefzeile() {
        let offen = befund(.offen)
        XCTAssertEqual(StartAnsicht.pruefStand(offen, verbunden: true, nurHeimnetz: false).farbe, .gruen)
        XCTAssertEqual(StartAnsicht.pruefStand(offen, verbunden: true, nurHeimnetz: false).key, "start.check.safe.open")
        XCTAssertEqual(StartAnsicht.pruefStand(offen, verbunden: false, nurHeimnetz: false).farbe, .rot)
        XCTAssertEqual(StartAnsicht.pruefStand(offen, verbunden: true, nurHeimnetz: true).key, "start.check.view")
        XCTAssertNotEqual(StartAnsicht.pruefStand(offen, verbunden: true, nurHeimnetz: true).farbe, .gruen)
    }

    /// D5: Grün heißt „geschützt“. Ohne Tunnel ist nichts grün, auch nicht in einem unauffälligen WLAN.
    func testGruenNurMitTunnel() {
        for s in [WLANSicherheit.offen, .wep, .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt] {
            XCTAssertNotEqual(StartAnsicht.pruefStand(befund(s), verbunden: false, nurHeimnetz: false).farbe, .gruen, "\(s)")
        }
        XCTAssertEqual(StartAnsicht.pruefText(befund(.offen), verbunden: false, nurHeimnetz: false), T("start.check.problem.one"))
        for z in [TunnelZustand.nichtEingerichtet, .aus, .verbindet, .verbunden, .trennt] {
            for fehler in [false, true] {
                XCTAssertEqual(RoehrenArt.von(z, fehler: fehler).istGruen, z == .verbunden, "\(z) \(fehler)")
            }
        }
        XCTAssertEqual(RoehrenArt.allCases.filter(\.istGruen), [.steht])
    }

    /// D2: Nach einem Fehlversuch sind Bild, Titel und Satz andere als beim Start; läuft ein neuer Versuch, ist der alte Fehler weg.
    func testFehlerfallIstKeinStart() {
        XCTAssertTrue(StartAnsicht.istGescheitert(.aus, fehlerKey: "error.server.noanswer", hatZuhause: true))
        XCTAssertFalse(StartAnsicht.istGescheitert(.aus, fehlerKey: nil, hatZuhause: true))
        for z in [TunnelZustand.verbindet, .verbunden, .trennt] {
            XCTAssertFalse(StartAnsicht.istGescheitert(z, fehlerKey: "error.auth", hatZuhause: true))
        }
        XCTAssertEqual(RoehrenArt.von(.aus, fehler: true), .fehler)
        XCTAssertNotEqual(RoehrenArt.von(.aus, fehler: true), RoehrenArt.von(.aus, fehler: false))
        for key in ["error.server.noanswer", "error.auth", "error.net.none"] {
            let texte = StartAnsicht.fehlerTexte(key)
            XCTAssertNotEqual(T(texte.titel), T("start.title.open"))
            XCTAssertNotEqual(T(texte.titel), texte.titel, "Text fehlt")
            XCTAssertNotEqual(T(texte.satz), texte.satz, "Text fehlt")
        }
    }

    /// T2: Vorgelesen wird dasselbe wie der Punkt zeigt. Geschützt in einem WLAN mit Kennwort: kein „Mit Vorsicht“.
    func testVorlesenPasstZumPunkt() {
        for s in [WLANSicherheit.wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt] {
            XCTAssertEqual(StartAnsicht.pruefStand(befund(s), verbunden: true, nurHeimnetz: false).farbe, .gruen)
            XCTAssertEqual(StartAnsicht.pruefVorlesen(befund(s), verbunden: true, nurHeimnetz: false), T("start.check.safe"))
        }
        XCTAssertEqual(StartAnsicht.pruefVorlesen(befund(.offen), verbunden: true, nurHeimnetz: true), T(WLANBewertung.zeugnis(befund(.offen)).ampel.textKey))
        XCTAssertEqual(StartAnsicht.pruefVorlesen(befund(.offen), verbunden: false, nurHeimnetz: false), "", "die Zeile sagt es schon")
    }

    /// Statt iOS: merkt sich, was geschrieben würde.
    private final class Attrappe: RegelSchreiber {
        var eingerichteteID: UUID?
        var autoPausiert = false
        var geschrieben: [(id: UUID, regeln: Int, pausiert: Bool)] = []
        func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool {
            geschrieben.append((id: home.id, regeln: autoSchutz.map { AutoSchutzRegeln.regeln($0).count } ?? 0, pausiert: pausiert))
            return true
        }
    }

    /// T3: Ausschalten schreibt wirklich, und zwar das eingerichtete Zuhause A mit 0 Regeln, obwohl B gewählt ist.
    func testAusschaltenSchreibtNullRegeln() async {
        let a = HomeTunnel(name: "A", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        let b = HomeTunnel(name: "B", art: .ikev2, serverAdresse: "b.dyndns.org", konto: "x", gruppe: "")
        let ios = Attrappe()
        ios.eingerichteteID = a.id
        var e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: [], mobilfunkSchuetzen: false)
        await TunnelBedienung.regelnSchreiben(e, zuhause: [b, a], tunnel: ios)
        XCTAssertEqual(ios.geschrieben.last?.id, a.id)
        XCTAssertGreaterThan(ios.geschrieben.last?.regeln ?? 0, 0)
        // In einer Pause bleibt eine Änderung pausiert, Ausschalten beendet sie.
        ios.autoPausiert = true
        await TunnelBedienung.regelnSchreiben(e, zuhause: [b, a], tunnel: ios)
        XCTAssertEqual(ios.geschrieben.last?.pausiert, true)
        e.aktiv = false
        await TunnelBedienung.regelnSchreiben(e, zuhause: [b, a], tunnel: ios)
        XCTAssertEqual(ios.geschrieben.last?.id, a.id)
        XCTAssertEqual(ios.geschrieben.last?.regeln, 0)
        XCTAssertEqual(ios.geschrieben.last?.pausiert, false)
        // Ohne eingerichtetes Zuhause wird nichts geschrieben; ohne Plus, aber mit Regeln bei iOS, sagt die App nicht „aus“.
        ios.eingerichteteID = nil
        await TunnelBedienung.regelnSchreiben(e, zuhause: [b, a], tunnel: ios)
        XCTAssertEqual(ios.geschrieben.count, 3)
        XCTAssertEqual(TunnelBedienung.autoStand(plus: false, schalter: true, eingerichtet: a.id, regelnAktiv: true, pausiert: false), .nochAn)
    }

    /// T1: Auto-Schutz in der Pause ausgeschaltet: Das Ende der Pause ist gelöscht (und mit ihm die geplante Mitteilung).
    func testAusschaltenInDerPauseLoeschtIhrEnde() {
        let werte = UserDefaults.standard, vorher = werte.object(forKey: AutoPause.speicherSchluessel)
        defer { werte.set(vorher, forKey: AutoPause.speicherSchluessel) }
        werte.set(Date(timeIntervalSinceNow: 3_600), forKey: AutoPause.speicherSchluessel)
        let tunnel = TunnelController()
        tunnel.pauseAbgleichen(regelnVorhanden: true, eingeschaltet: false)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertNotNil(tunnel.pauseBis, "eine laufende Pause behält ihr Ende")
        tunnel.pauseAbgleichen(regelnVorhanden: false, eingeschaltet: false)
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertNil(tunnel.pauseBis)
        XCTAssertNil(werte.object(forKey: AutoPause.speicherSchluessel))
    }

    /// D6: Gleiche Dauer ist gleich lang, an der echten Uhrzeit; kurze Verbindungen bleiben im Bild.
    func testTagesstrahl() {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let tag = utc.date(from: DateComponents(year: 2026, month: 12, day: 22))!
        func strahl(_ stunde: Double, _ dauer: Double, geschuetzt: Bool = true) -> (x: CGFloat, laenge: CGFloat) {
            let tb = Tagebuch(eintraege: [TagebuchEintrag(beginn: tag.addingTimeInterval(stunde * 3_600), wlanName: "X", dauer: dauer * 3_600, geschuetzt: geschuetzt)])
            return Tagesstrahl.lage(tb.abschnitte(am: tag, kalender: utc, mindestens: 60)[0], breite: 240)
        }
        XCTAssertEqual(strahl(6, 1.5).laenge, 15, accuracy: 0.01)
        XCTAssertEqual(strahl(6, 2.5).laenge, 25, accuracy: 0.01)
        XCTAssertEqual(strahl(18, 1.5).x, 180, accuracy: 0.01)
        XCTAssertEqual(strahl(18, 1.5).laenge, strahl(6, 1.5).laenge, accuracy: 0.01)
        let spaet = strahl(23.9, 0, geschuetzt: false)
        XCTAssertLessThanOrEqual(spaet.x + spaet.laenge, 240)
    }

    /// D5: Ein abweichender Gruppenname versteckt sich beim Ändern nicht.
    func testGruppennameNurVerstecktWennErPasst() {
        var e = EinrichtungsEingabe(name: "", art: .fritzIPSec, serverAdresse: "a", konto: "anna", kennwort: "", gruppe: "anna", geheimnis: "")
        XCTAssertFalse(EinrichtenAnsicht.zeigtMehr(e))
        e.gruppe = ""
        XCTAssertFalse(EinrichtenAnsicht.zeigtMehr(e))
        e.gruppe = "vpn"
        XCTAssertTrue(EinrichtenAnsicht.zeigtMehr(e))
    }
}
