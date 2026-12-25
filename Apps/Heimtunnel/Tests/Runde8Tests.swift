import XCTest
import Network
import NetworkExtension
@testable import Heimtunnel

/// I1 und I3: Während der Anmeldung ruht so wenig wie möglich, und es kommt sicher zurück.
@MainActor
final class AnmeldeAusnahmeTests: XCTestCase {
    private let null = Date(timeIntervalSince1970: 1_800_000_000)
    private func um(_ s: Double) -> Date { null.addingTimeInterval(s) }

    private func befund(_ name: String?, _ portal: AnmeldeseitenBefund) -> WLANBefund {
        WLANBefund(name: name, sicherheit: .offen, anmeldeseite: portal, zuhause: .adresseGefunden, vertraut: false, netz: .wlan)
    }

    private enum Tat: Equatable { case verbinden, trennen, nichts }

    /// Liest die echten Regeln so, wie Apple es beschreibt: der Reihe nach, die erste passende gilt. `frei`: Die Prüfseite antwortet.
    private func iOS(_ regeln: [NEOnDemandRule], _ art: NEOnDemandRuleInterfaceType, _ name: String?, frei: Bool) -> Tat {
        for r in regeln {
            if r.interfaceTypeMatch != .any, r.interfaceTypeMatch != art { continue }
            if let namen = r.ssidMatch, !namen.contains(name ?? "") { continue }
            if r.probeURL != nil, !frei { continue }
            if r is NEOnDemandRuleConnect { return .verbinden }
            if r is NEOnDemandRuleDisconnect { return .trennen }
            return .nichts
        }
        return .nichts
    }

    private func regeln(_ wlan: String?, mobil: Bool = false) -> [NEOnDemandRule] {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"], mobilfunkSchuetzen: mobil)
        return AutoSchutzRegeln.waehrendAnmeldung(e, wlan: wlan).map(AutoSchutzRegeln.onDemandRegel)
    }

    func testNurDiesesWLANRuht() {
        let r = regeln("Hotel")
        XCTAssertEqual(iOS(r, .wiFi, "Hotel", frei: false), .nichts, "die Anmeldeseite bleibt offen")
        XCTAssertEqual(iOS(r, .wiFi, "Café", frei: false), .verbinden, "überall sonst wie immer")
        XCTAssertEqual(iOS(r, .wiFi, "Café", frei: true), .verbinden)
        XCTAssertEqual(iOS(r, .wiFi, "Daheim", frei: true), .trennen)
        XCTAssertEqual(iOS(r, .cellular, nil, frei: true), .nichts)
        XCTAssertEqual(iOS(regeln("Hotel", mobil: true), .cellular, nil, frei: true), .verbinden)
        // Ein anderes Hotel mit demselben Namen: Ohne Anmeldeseite verbindet iOS, auch wenn Homevia nie wieder geöffnet wurde.
        XCTAssertEqual(iOS(r, .wiFi, "Hotel", frei: true), .verbinden)
    }

    /// iOS nennt den Namen nicht: Dann ruht jedes fremde WLAN mit Anmeldeseite, vertraute WLANs und Mobilfunk bleiben, wie sie sind.
    func testOhneNamen() {
        let r = regeln(nil, mobil: true)
        XCTAssertEqual(iOS(r, .wiFi, "Hotel", frei: false), .nichts)
        XCTAssertEqual(iOS(r, .wiFi, "Hotel", frei: true), .verbinden)
        XCTAssertEqual(iOS(r, .wiFi, "Daheim", frei: true), .trennen)
        XCTAssertEqual(iOS(r, .cellular, nil, frei: true), .verbinden)
        XCTAssertNil(AnmeldeAusnahme(wlan: "", jetzt: null, notbremse: false).wlan, "ein leerer Name ist keiner")
    }

    func testRegelnUndErkennung() {
        let e = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"], mobilfunkSchuetzen: false)
        XCTAssertEqual(AutoSchutzRegeln.waehrendAnmeldung(e, wlan: "Hotel"),
                       [.trennenInWLANs(["Daheim"]), .verbindenWennFrei(["Hotel"]), .ruhenImWLAN(["Hotel"]), .verbindenImWLAN, .mobilfunkIgnorieren])
        XCTAssertTrue(AutoSchutzRegeln.hatAusnahme(regeln("Hotel")))
        XCTAssertFalse(AutoSchutzRegeln.hatAusnahme(AutoSchutzRegeln.regeln(e)), "nach dem Zurückschreiben ist nichts übrig")
        XCTAssertFalse(AutoSchutzRegeln.hatAusnahme(nil))
        XCTAssertTrue(AutoSchutzRegeln.waehrendAnmeldung(AutoSchutzEinstellungen(aktiv: false), wlan: "Hotel").isEmpty, "Auto-Schutz aus: nichts einschalten")
        XCTAssertEqual(AutoSchutzRegeln.freiProbe?.scheme, "https", "eine Anmeldeseite kann die Antwort nicht vortäuschen")
    }

    /// Die Notbremse gehört zur ganzen Konfiguration, nicht zu einem WLAN: Sie geht auf beiden Wegen aus und mit den Einstellungen wieder an.
    func testNotbremseAufBeidenWegen() {
        let protokolle: [NEVPNProtocol] = [NEVPNProtocolIPSec(), NEVPNProtocolIKEv2(), NETunnelProviderProtocol()]
        let an = TunnelVerkehr.aus(AutoSchutzEinstellungen(aktiv: true, notbremse: true))
        for p in protokolle {
            an.anwenden(auf: p)
            XCTAssertTrue(p.includeAllNetworks)
            TunnelVerkehr.normal.anwenden(auf: p)
            XCTAssertFalse(p.includeAllNetworks, "sonst lädt Safari die Anmeldeseite nicht")
            an.anwenden(auf: p)
            XCTAssertTrue(p.includeAllNetworks)
        }
    }

    func testWannSieEndet() {
        let a = AnmeldeAusnahme(wlan: "Hotel", jetzt: um(0), notbremse: false)
        XCTAssertFalse(a.istVorbei(nil, jetzt: um(60)))
        XCTAssertFalse(a.istVorbei(befund("Hotel", .vermutet), jetzt: um(60)), "nur kurz zurückgeschaut")
        XCTAssertFalse(a.istVorbei(befund("Hotel", .keinInternet), jetzt: um(60)))
        XCTAssertFalse(a.istVorbei(befund(nil, .vermutet), jetzt: um(60)))
        XCTAssertTrue(a.istVorbei(befund("Hotel", .keine), jetzt: um(60)), "angemeldet")
        XCTAssertTrue(a.istVorbei(befund("Café", .vermutet), jetzt: um(60)), "anderes WLAN")
        XCTAssertTrue(a.istVorbei(befund("Hotel", .vermutet).imNetz(.mobilfunk), jetzt: um(60)), "WLAN verlassen")
        XCTAssertTrue(a.istVorbei(befund("Hotel", .vermutet).imNetz(.keines), jetzt: um(60)))
        XCTAssertTrue(a.istVorbei(befund("Hotel", .vermutet), jetzt: um(900)), "nie länger als 15 Minuten")
        XCTAssertTrue(a.istVorbei(nil, jetzt: um(900)))
        XCTAssertTrue(a.istVorbei(nil, jetzt: um(-7_200)), "Uhr zurückgestellt")
        XCTAssertTrue(AnmeldeAusnahme(wlan: nil, jetzt: .distantPast, notbremse: false).istVorbei(nil, jetzt: um(0)))
    }

    /// Der Satz vor dem Tipp nennt, was ruht: dieses WLAN oder jedes, mit oder ohne Notbremse.
    func testSatzNenntWasRuht() {
        func weg(_ wg: Bool, _ bremse: Bool, name: Bool = true, vertraut: Bool = false, laeuft: AnmeldeAusnahme? = nil) -> TunnelController.AnmeldeWeg {
            TunnelController.anmeldeWeg(regelnAktiv: true, wireGuard: wg, notbremse: bremse, nameBekannt: name, vertraut: vertraut, laeuft: laeuft)
        }
        XCTAssertEqual(weg(false, false).satzKey, "start.portal.back")
        XCTAssertEqual(weg(false, true).satzKey, "start.portal.back.brake")
        XCTAssertEqual(weg(false, false, name: false).satzKey, "start.portal.back.all")
        XCTAssertEqual(weg(true, true, name: false).satzKey, "start.portal.back.all.brake")
        XCTAssertEqual(weg(true, false, name: false), .wartet, "WireGuard braucht keinen Namen")
        XCTAssertEqual(weg(false, false, vertraut: true), .frei)
        // Zurück in der App, die Seite wartet noch: derselbe Satz, obwohl die Notbremse bei iOS gerade aus ist.
        let laeuft = AnmeldeAusnahme(wlan: "Hotel", jetzt: null, notbremse: true)
        XCTAssertEqual(weg(true, false, laeuft: laeuft).satzKey, "start.portal.back.brake")
        for key in ["start.portal.back", "start.portal.back.brake", "start.portal.back.all", "start.portal.back.all.brake", "start.brake.hotel", "start.portal.brake", "start.portal.text",
                    "portal.remind.title", "portal.remind.text", "portal.notif.body", "portal.notif.body.brake", "profile.killswitch.rests"] {
            XCTAssertNotEqual(T(key), key)
            if key.hasPrefix("start.") { XCTAssertLessThanOrEqual(T(key).count, StartAnsicht.zweiZeilen, key) }
        }
    }

    /// Statt iOS: merkt sich, was geschrieben würde.
    private final class Attrappe: RegelSchreiber {
        var eingerichteteID: UUID?
        var autoPausiert = false
        var anmeldung: AnmeldeAusnahme?
        var gelingt = true
        var geschrieben: [AutoSchutzEinstellungen?] = []
        func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool {
            geschrieben.append(autoSchutz)
            if gelingt { anmeldung = nil }
            return gelingt
        }
    }

    private func neueDaten() -> AppDaten {
        AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
    }

    /// Verdrahtet wie in `RootView`: Jede fertige Prüfung räumt auf.
    private func verbinde(_ daten: AppDaten, _ ios: Attrappe, _ e: AutoSchutzEinstellungen) -> HomeTunnel {
        let home = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        ios.eingerichteteID = home.id
        ios.anmeldung = AnmeldeAusnahme(wlan: "Hotel", jetzt: Date(), notbremse: true)
        daten.nachPruefung = { befund in
            await TunnelBedienung.anmeldungAbschliessen(autoSchutz: e, zuhause: [home], tunnel: ios, befund: befund)
        }
        return home
    }

    /// „Erneut prüfen“: erst wartet die Seite noch, dann ist das WLAN frei. Geschrieben wird genau einmal, mit Notbremse und allen Regeln.
    func testErneutPruefenBringtAllesZurueck() async {
        let daten = neueDaten(), ios = Attrappe(), e = AutoSchutzEinstellungen(aktiv: true, notbremse: true)
        _ = verbinde(daten, ios, e)
        var portal = AnmeldeseitenBefund.vermutet
        daten.messen = { _, _ in self.befund("Hotel", portal) }
        await daten.wlanPruefen(tunnelAn: false, tagebuchAn: false)
        XCTAssertTrue(ios.geschrieben.isEmpty)
        XCTAssertNotNil(ios.anmeldung)
        portal = .keine
        await daten.wlanPruefen(tunnelAn: false, tagebuchAn: false)
        XCTAssertEqual(ios.geschrieben, [e])
        XCTAssertNil(ios.anmeldung)
        await daten.wlanPruefen(tunnelAn: false, tagebuchAn: false)
        XCTAssertEqual(ios.geschrieben.count, 1)
    }

    /// Rückkehr, während schon eine Prüfung läuft: Der zweite Aufruf kehrt sofort zurück, die laufende misst noch einmal und räumt auf.
    func testRueckkehrMitLaufenderPruefung() async throws {
        let daten = neueDaten(), ios = Attrappe(), e = AutoSchutzEinstellungen(aktiv: true)
        _ = verbinde(daten, ios, e)
        var portal = AnmeldeseitenBefund.vermutet
        daten.messen = { _, _ in
            let jetzt = portal
            try? await Task.sleep(nanoseconds: 300_000_000)
            return self.befund("Hotel", jetzt)
        }
        let lauf = Task { await daten.wlanPruefen(tunnelAn: false, tagebuchAn: false) }
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertTrue(daten.pruefungLaeuft)
        portal = .keine
        await daten.wlanPruefen(tunnelAn: false, tagebuchAn: false)
        XCTAssertNotNil(ios.anmeldung, "noch nicht fertig gemessen")
        await lauf.value
        XCTAssertNil(ios.anmeldung)
        XCTAssertEqual(ios.geschrieben, [e])
    }

    /// Nimmt iOS die Regeln nicht an oder sind sie noch nicht geladen, bleibt die Ausnahme gemerkt und die nächste Prüfung versucht es wieder.
    func testFehlschlagVergisstNichts() async {
        let ios = Attrappe(), e = AutoSchutzEinstellungen(aktiv: true)
        let home = verbinde(neueDaten(), ios, e)
        func pruefung(_ auto: AutoSchutzEinstellungen?) async {
            await TunnelBedienung.anmeldungAbschliessen(autoSchutz: auto, zuhause: [home], tunnel: ios, befund: befund("Hotel", .keine))
        }
        ios.eingerichteteID = nil
        await pruefung(e)
        XCTAssertTrue(ios.geschrieben.isEmpty)
        ios.eingerichteteID = home.id
        await pruefung(nil)
        XCTAssertTrue(ios.geschrieben.isEmpty, "Plus noch nicht geladen: keine Regeln löschen")
        ios.gelingt = false
        await pruefung(e)
        XCTAssertNotNil(ios.anmeldung)
        ios.gelingt = true
        await pruefung(e)
        XCTAssertNil(ios.anmeldung)
        XCTAssertEqual(ios.geschrieben.count, 2)
    }

    /// I3: Die Pause für die Anmeldung ist kein Fehlversuch und übersteht einen kurzen Blick in die App.
    func testAnmeldungIstKeinFehlversuch() {
        let warten = Versuchspause.fuerAnmeldung(netz: "hotel", jetzt: um(0))
        let zurueck = Versuchspause.beimOeffnen(warten, tunnelAus: true, regelnAktiv: true, jetzt: um(40))
        XCTAssertFalse(zurueck.fehler)
        XCTAssertFalse(zurueck.loeschen)
        XCTAssertTrue(Versuchspause.beimOeffnen(warten, tunnelAus: true, regelnAktiv: true, jetzt: um(400)).loeschen, "veraltet")
        let echt = Versuchspause.nachFehlversuch(nil, netz: "hotel", stand: 0, jetzt: um(0))
        XCTAssertTrue(Versuchspause.beimOeffnen(echt, tunnelAus: true, regelnAktiv: true, jetzt: um(10)).fehler)
        XCTAssertTrue(Versuchspause.beimOeffnen(echt, tunnelAus: true, regelnAktiv: true, jetzt: um(10)).loeschen)
        XCTAssertFalse(Versuchspause.beimOeffnen(echt, tunnelAus: false, regelnAktiv: true, jetzt: um(10)).fehler)
        XCTAssertEqual(Versuchspause.nachFehlversuch(warten, netz: "hotel", stand: 0, jetzt: um(130)).fehlversuche, 1, "der erste echte Versuch zählt als erster")
        XCTAssertNil(TunnelStartFehler.anmeldung.textKey, "abgelehnt wegen der Anmeldung: nichts zu melden")
        XCTAssertTrue(TunnelController.erstAbwarten(.verbindet, vorher: .aus, fehlerKey: nil, anmeldung: true), "kein Flackern")
    }

    func testPauseEndetMitFreiemWLAN() throws {
        VerbindungsProtokoll.testAblage = [:]
        defer { VerbindungsProtokoll.testAblage = nil }
        let tunnel = TunnelController()
        Versuchspause.fuerAnmeldung(netz: "hotel", jetzt: Date()).sichern()
        XCTAssertTrue(Versuchspause.anmeldungLaeuft(Versuchspause.laden(), jetzt: Date()))
        tunnel.anmeldepauseLoesen(befund("Hotel", .vermutet))
        XCTAssertNotNil(Versuchspause.laden())
        tunnel.anmeldepauseLoesen(befund("Hotel", .keine))
        XCTAssertNil(Versuchspause.laden())
        // Ein echter Fehlversuch bleibt davon unberührt; ältere Merkzettel ohne das Feld lassen sich weiter lesen.
        Versuchspause.nachFehlversuch(nil, netz: "hotel", stand: 0, jetzt: Date()).sichern()
        tunnel.anmeldepauseLoesen(befund("Hotel", .keine))
        XCTAssertNotNil(Versuchspause.laden())
        let alt = try JSONDecoder().decode(Versuchspause.self, from: Data(#"{"fehlversuche":2,"zuletzt":0,"netz":"x"}"#.utf8))
        XCTAssertNil(alt.anmeldung)
    }

    /// I4: Führte der Tunnel nur ins Heimnetz, war das Surfen nie geschützt.
    func testMitteilungBeiNurHeimnetz() {
        let voll = TunnelController.bescheidText(nurHeimnetz: false), heim = TunnelController.bescheidText(nurHeimnetz: true)
        XCTAssertNotEqual(voll.satz, heim.satz)
        XCTAssertEqual(heim.satz, T("lost.notif.body.homeonly"))
        for key in ["lost.notif.body.homeonly", "lost.ask.title.homeonly", "lost.row.homeonly", "limit.notice"] { XCTAssertNotEqual(T(key), key) }
    }
}

/// I2: Das Netz wird gemessen, vom Anschluss bis zum Satz auf dem Bildschirm.
@MainActor
final class NetzMessungTests: XCTestCase {
    func testAnschluesse() {
        XCTAssertEqual(NetzArt.aus([.wifi, .cellular]), .wlan)
        XCTAssertEqual(NetzArt.aus([.other, .cellular]), .mobilfunk, "der eigene Tunnel zählt nicht")
        XCTAssertEqual(NetzArt.aus([.cellular, .wifi]), .mobilfunk, "das WLAN trägt gerade nichts")
        XCTAssertEqual(NetzArt.aus([.wiredEthernet]), .kabel)
        XCTAssertEqual(NetzArt.aus([.other, .loopback]), .keines)
        // Die Notbremse hält alles an, und iOS nennt keinen Anschluss: Das WLAN ist trotzdem da.
        XCTAssertEqual(NetzArt.aus([], geraete: ["lo0", "en0", "pdp_ip0"]), .wlan)
        XCTAssertEqual(NetzArt.aus([], geraete: ["lo0", "pdp_ip0"]), .mobilfunk)
        XCTAssertEqual(NetzArt.aus([], geraete: ["lo0", "awdl0"]), .keines)
        XCTAssertEqual(NetzArt.aus([.cellular], geraete: ["en0"]), .mobilfunk)
        XCTAssertTrue(NetzArt.geraeteMitAdresse().contains("lo0"), "die Abfrage selbst geht")
    }

    private func gemessen(_ netz: NetzArt, _ portal: AnmeldeseitenBefund = .keine, name: String? = "Daheim") -> WLANBefund {
        WLANBefund.gemessen(netz: netz, name: name, sicherheit: .offen, anmeldeseite: portal, zuhause: .adresseGefunden,
                            einstellungen: AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"]))
    }

    func testBefundAusDerMessung() {
        XCTAssertTrue(gemessen(.wlan).vertraut)
        for netz in [NetzArt.mobilfunk, .kabel, .keines] {
            let b = gemessen(netz, .keinInternet)
            XCTAssertEqual(b.sicherheit, .keinWLAN)
            XCTAssertEqual(b.netz, netz)
            XCTAssertNil(b.name)
            XCTAssertFalse(b.vertraut)
        }
        XCTAssertEqual(gemessen(.mobilfunk, .vermutet).anmeldeseite, .keinInternet, "im Mobilfunk gibt es keine Anmeldung beim WLAN")
        XCTAssertEqual(gemessen(.keines, .keine).sicherheit, .unbekannt, "Internet geht, also gibt es ein Netz")
        XCTAssertEqual(Set([NetzArt.mobilfunk, .kabel, .keines].map { StartAnsicht.lageKey(gemessen($0, .keinInternet)) }).count, 3)
    }

    /// Mobilfunk, Notbremse an, Mobilfunk-Schalter aus, Fehlversuch: Das Internet läuft frei, und genau das steht da.
    func testMobilfunkMitNotbremseSagtDieWahrheit() {
        let b = WLANBefund.gemessen(netz: NetzArt.aus([.other, .cellular]), name: nil, sicherheit: .unbekannt, anmeldeseite: .keine,
                                    zuhause: .adresseGefunden, einstellungen: AutoSchutzEinstellungen(aktiv: true, notbremse: true))
        let auto = TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: UUID(), regelnAktiv: true, pausiert: false,
                                             zustand: .aus, befund: b, mobilfunk: false, fehler: true)
        let lage = StartLage(zustand: .aus, fehlerKey: "error.server.noanswer", belegt: true, notbremse: true, befund: b, auto: auto)
        XCTAssertEqual(lage.schutz, .mobilfunk)
        XCTAssertFalse(lage.hotel)
        XCTAssertEqual(lage.schutz.map { T($0.key) }, T("schutz.mobilfunk"))
        // H2: ein Satz statt zwei, er steht jetzt oben.
        XCTAssertEqual(lage.satzKey, "start.auto.wifi", "nicht „versucht es weiter“")
        XCTAssertEqual(lage.kopfKey, "route.phone.autowifi")
        XCTAssertFalse(lage.alleKeys.contains("schutz.angehalten"))
    }

    /// Gleich nach dem Netzwechsel, noch vor der neuen Prüfung, steht nichts mehr vom alten Ort da.
    func testNetzwechselLoeschtDenAltenOrt() {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        daten.netzGewechselt(.mobilfunk)
        XCTAssertNil(daten.letzterBefund)
        daten.letzterBefund = gemessen(.wlan)
        daten.netzGewechselt(.wlan)
        XCTAssertEqual(daten.letzterBefund?.name, "Daheim")
        daten.netzGewechselt(.mobilfunk)
        XCTAssertNil(daten.letzterBefund?.name)
        XCTAssertEqual(StartAnsicht.lageKey(daten.letzterBefund), "start.place.cellular")
        daten.netzGewechselt(.wlan)
        XCTAssertEqual(daten.letzterBefund?.sicherheit, .unbekannt, "neues WLAN, noch nicht geprüft")
    }

    /// Vorgelesen wird im Mobilfunk nie „Problem in diesem WLAN“.
    func testVorlesenOhneWLAN() {
        XCTAssertEqual(StartAnsicht.pruefText(gemessen(.keines, .keinInternet), verbunden: false, nurHeimnetz: false), T("check.portal.offline.short"))
    }
}

/// I5: Verbindungen über Mitternacht und die Zeitumstellung.
@MainActor
final class MitternachtTests: XCTestCase {
    private var wien: Calendar {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        return k
    }

    private func zeit(_ monat: Int, _ tag: Int, _ stunde: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(wien.date(from: DateComponents(year: 2026, month: monat, day: tag, hour: stunde, minute: minute)))
    }

    private func treffer(_ g: TagesGruppe, _ x: CGFloat, breite: CGFloat = 240) -> UUID? {
        Tagesstrahl.eintrag(bei: CGPoint(x: x, y: breite), in: g, kalender: wien)
    }

    /// 22.12. 23:00 bis 23.12. 1:30: eine Stunde gehört zum 22., anderthalb zum 23.
    func testUeberMitternachtGeteilt() throws {
        let nacht = TagebuchEintrag(beginn: try zeit(12, 22, 23), wlanName: "Hotel", dauer: 9_000, geschuetzt: true, zuhauseName: "Wien")
        let rot = TagebuchEintrag(beginn: try zeit(12, 22, 23, 50), wlanName: "Bar", dauer: 0, geschuetzt: false)
        let gruppen = Tagebuch(eintraege: [nacht, rot]).nachTagen(kalender: wien)
        XCTAssertEqual(gruppen.map(\.tag), [try zeit(12, 23, 0), try zeit(12, 22, 0)])
        XCTAssertEqual(gruppen.map(\.geschuetzteDauer), [5_400, 3_600])
        XCTAssertEqual(gruppen[0].eintraege.map(\.beginn), [try zeit(12, 23, 0)])
        XCTAssertEqual(gruppen[0].eintraege.map(\.wlanName), ["Hotel"])
        XCTAssertEqual(gruppen[0].zuhauseNamen, ["Wien"])
        // Balken und Liste haben dieselben Stücke; ein Eintrag ohne Dauer steht nur an seinem Tag.
        let balken = gruppen[0].abschnitte(kalender: wien)
        XCTAssertEqual(balken, [TagesAbschnitt(von: 0, bis: 1.5 / 24, geschuetzt: true)])
        XCTAssertNil(TagebuchAnsicht.rotText(gruppen[0]))
        XCTAssertEqual(gruppen[1].eintraege.count, 2)
        XCTAssertEqual(gruppen[1].abschnitte(kalender: wien).last?.geschuetzt, false)
        XCTAssertEqual(gruppen[1].abschnitte(kalender: wien).first?.bis ?? 0, 1, accuracy: 0.0001)
        // Der Tipp trifft an jedem Tag das Stück dieses Tages, und beide lassen sich in der Liste unterscheiden.
        let heute = try XCTUnwrap(treffer(gruppen[0], 5))
        XCTAssertEqual(heute, gruppen[0].eintraege[0].id)
        XCTAssertNotEqual(heute, nacht.id)
        XCTAssertEqual(gruppen[1].eintraege.last?.id, nacht.id)
        XCTAssertEqual(TagebuchEintrag.stueckID(nacht.id, 1), heute, "bei jedem Zeichnen dieselbe Kennung")
        XCTAssertNil(treffer(gruppen[0], 200))
    }

    /// Gespeichert und geteilt wird weiter die eine Verbindung.
    func testEintragSelbstBleibtGanz() throws {
        let tb = Tagebuch(eintraege: [TagebuchEintrag(beginn: try zeit(12, 22, 23), wlanName: "Hotel", dauer: 9_000, geschuetzt: true)])
        XCTAssertEqual(tb.eintraege.count, 1)
        XCTAssertEqual(tb.geschuetzteDauer, 9_000)
        XCTAssertEqual(tb.nachOrten().first?.besuche, 1)
    }

    func testMehrereTageUndKurzerRest() throws {
        let lang = TagebuchEintrag(beginn: try zeit(12, 20, 12), wlanName: nil, dauer: 60 * 3_600, geschuetzt: true)
        let stuecke = lang.jeTag(kalender: wien)
        XCTAssertEqual(stuecke.map(\.dauer), [12 * 3_600, 24 * 3_600, 24 * 3_600])
        XCTAssertEqual(Set(stuecke.map(\.id)).count, 3)
        let knapp = TagebuchEintrag(beginn: try zeit(12, 22, 23), wlanName: nil, dauer: 3_620, geschuetzt: true)
        XCTAssertEqual(knapp.jeTag(kalender: wien).map(\.dauer), [3_600], "20 Sekunden machen keinen neuen Tag auf")
        var offen = lang
        offen.dauerUnbekannt = true
        XCTAssertEqual(offen.jeTag(kalender: wien), [offen])
    }

    /// 29.3.2026: 23 Stunden. Um 2 Uhr springt die Uhr auf 3, 6 Uhr ist also nach fünf Stunden.
    func testFruehjahr() throws {
        let e = TagebuchEintrag(beginn: try zeit(3, 28, 23), wlanName: "Zug", dauer: 4 * 3_600, geschuetzt: true)
        let g = try XCTUnwrap(Tagebuch(eintraege: [e]).nachTagen(kalender: wien).first)
        XCTAssertEqual(g.tag, try zeit(3, 29, 0))
        XCTAssertEqual(g.geschuetzteDauer, 3 * 3_600)
        XCTAssertEqual(g.abschnitte(kalender: wien).first?.bis ?? 0, 3.0 / 23, accuracy: 0.0001)
        XCTAssertEqual(g.eintraege.first.map { $0.beginn.addingTimeInterval($0.dauer) }, try zeit(3, 29, 4), "in der Liste: 0:00 – 4:00")
        let soll: [Double] = [0, 5.0 / 23, 11.0 / 23, 17.0 / 23, 1]
        for (zahl, uhr) in zip(soll, Tagesstrahl.uhrzeiten(g, kalender: wien)) { XCTAssertEqual(uhr.stelle, zahl, accuracy: 0.0001, "\(uhr.stunde) Uhr") }
        XCTAssertEqual(treffer(g, 25, breite: 230), g.eintraege.first?.id)
        // H2: Ein Tipp trifft bis 22 pt daneben (vorher 16).
        XCTAssertEqual(treffer(g, 50, breite: 230), g.eintraege.first?.id)
        XCTAssertNil(treffer(g, 55, breite: 230))
        // Ein Stück am Abend: Zeichnung und Tipp liegen an derselben Stelle.
        let abend = TagebuchEintrag(beginn: try zeit(3, 29, 18), wlanName: "Café", dauer: 3_600, geschuetzt: true)
        let g2 = try XCTUnwrap(Tagebuch(eintraege: [abend]).nachTagen(kalender: wien).first)
        XCTAssertEqual(g2.abschnitte(kalender: wien).first?.von ?? 0, 17.0 / 23, accuracy: 0.0001)
        XCTAssertEqual(treffer(g2, 175, breite: 230), abend.id)
    }

    /// 25.10.2026: 25 Stunden.
    func testHerbst() throws {
        let e = TagebuchEintrag(beginn: try zeit(10, 24, 22), wlanName: "Zug", dauer: 28 * 3_600, geschuetzt: true)
        let gruppen = Tagebuch(eintraege: [e]).nachTagen(kalender: wien)
        XCTAssertEqual(gruppen.map(\.geschuetzteDauer), [3_600, 25 * 3_600, 2 * 3_600])
        XCTAssertEqual(gruppen[1].abschnitte(kalender: wien), [TagesAbschnitt(von: 0, bis: 1, geschuetzt: true)])
        XCTAssertEqual(gruppen[1].stelle(stunde: 6, kalender: wien), 7.0 / 25, accuracy: 0.0001)
        XCTAssertEqual(gruppen[1].stelle(stunde: 24, kalender: wien), 1)
    }
}

/// Alle Kombinationen von Weg, Auto-Schutz, Notbremse, Netz und Zustand: Jeder Satz auf „Unterwegs“ muss stimmen.
@MainActor
final class KombinationenTests: XCTestCase {
    enum Weg: CaseIterable { case ipsec, wireGuard, nurHeim }
    enum Auto: CaseIterable { case aus, an, anAuchMobil, pausiert }
    enum Ort: CaseIterable { case offen, kennwort, vertraut, portal, ohneInternet, mobilfunk, kabel, keines }
    enum Stand: CaseIterable { case aus, gescheitert, verbindet, unterbrochen, verbunden, trennt }

    struct Fall {
        var weg: Weg = .wireGuard
        var auto: Auto = .an
        var bremse = false
        var ort: Ort = .offen
        var stand: Stand = .aus
        /// Die Ausnahme für die Anmeldeseite läuft.
        var ruht = false
        var name = true

        // Was wirklich gilt, unabhängig von der App gerechnet.
        func ist(_ orte: Ort...) -> Bool { orte.contains(ort) }
        var imWLAN: Bool { !ist(.mobilfunk, .kabel, .keines) }
        var regeln: Bool { auto == .an || auto == .anAuchMobil }
        /// iOS baut hier von selbst einen Tunnel auf.
        var iOSVerbindet: Bool {
            guard regeln, !ruht else { return false }
            return (imWLAN && ort != .vertraut) || (ort == .mobilfunk && auto == .anAuchMobil)
        }
        /// So steht es bei iOS.
        var bremseAn: Bool { bremse && weg != .nurHeim && !ruht }
        var tunnelFehlt: Bool { stand != .verbunden && stand != .trennt }
        var angehalten: Bool { bremseAn && iOSVerbindet && tunnelFehlt }
        var belegt: Bool { weg == .wireGuard || (weg == .ipsec && bremseAn) }
        var ohneVersuch: Bool { stand == .aus || stand == .gescheitert }
    }

    /// Aus der Messung wie in der App: Anschluss, Name und Prüfseite, dann Auto-Schutz-Stand, dann die Sätze.
    private func lage(_ f: Fall) -> StartLage {
        let anschluss: [NWInterface.InterfaceType]
        switch f.ort {
        case .mobilfunk: anschluss = [.cellular]
        case .kabel: anschluss = [.wiredEthernet]
        case .keines: anschluss = []
        case .offen, .kennwort, .vertraut, .portal, .ohneInternet: anschluss = [.wifi, .cellular]
        }
        let portal: AnmeldeseitenBefund = f.ort == .portal ? .vermutet : (f.ort == .ohneInternet || f.ort == .keines ? .keinInternet : .keine)
        let sicher: WLANSicherheit = f.ort == .kennwort || f.ort == .vertraut ? .wpaPersonal : .offen
        let name: String? = f.imWLAN && f.name ? (f.ort == .vertraut ? "Daheim" : "Hotel") : nil
        let e = AutoSchutzEinstellungen(aktiv: f.auto != .aus, vertrauteWLANs: ["Daheim"], mobilfunkSchuetzen: f.auto == .anAuchMobil, notbremse: f.bremse)
        let b = WLANBefund.gemessen(netz: NetzArt.aus(anschluss), name: name, sicherheit: sicher, anmeldeseite: portal, zuhause: .adresseGefunden, einstellungen: e)
        let zustand: TunnelZustand
        switch f.stand {
        case .aus, .gescheitert: zustand = .aus
        case .verbindet, .unterbrochen: zustand = .verbindet
        case .verbunden: zustand = .verbunden
        case .trennt: zustand = .trennt
        }
        let fehler: String? = f.stand == .gescheitert ? "error.server.noanswer" : nil
        let auto = TunnelBedienung.autoStand(plus: true, schalter: e.aktiv, eingerichtet: UUID(), regelnAktiv: f.regeln, pausiert: f.auto == .pausiert,
                                             zustand: zustand, befund: b, mobilfunk: e.mobilfunkSchuetzen, fehler: fehler != nil, ruht: f.ruht)
        let ausnahme = f.ruht ? AnmeldeAusnahme(wlan: name, jetzt: Date(), notbremse: f.bremse && f.weg != .nurHeim) : nil
        let weg = TunnelController.anmeldeWeg(regelnAktiv: f.regeln, wireGuard: f.weg != .ipsec, notbremse: f.bremseAn, nameBekannt: name != nil,
                                              vertraut: b.vertraut, laeuft: ausnahme)
        return StartLage(zustand: zustand, unterbrochen: f.stand == .unterbrochen, fehlerKey: fehler, wireGuard: f.weg != .ipsec,
                         nurHeimnetz: f.weg == .nurHeim, belegt: f.belegt, notbremse: f.bremseAn, netzDa: f.ort != .keines, befund: b,
                         auto: auto, weg: weg, bremseGewaehlt: f.bremse, ausnahme: ausnahme)
    }

    /// Stimmt dieser Satz in dieser Lage? nil: Der Satz ist hier nicht vorgesehen, dann schlägt der Test fehl.
    private func wahr(_ key: String, _ f: Fall) -> Bool? {
        switch key {
        case "schutz.angehalten": return f.angehalten
        case "schutz.still": return f.stand == .unterbrochen && f.belegt && !f.angehalten
        case "schutz.unterbrochen": return f.stand == .unterbrochen && !f.belegt && f.weg == .ipsec
        case "schutz.direkt": return f.weg == .nurHeim && f.stand == .unterbrochen && f.ort != .keines
        // H2: Vor der Anmeldeseite steht die Schutz-Zeile auch ohne Fehlversuch da.
        case "schutz.offen": return f.ist(.offen, .portal, .ohneInternet) && (f.stand == .gescheitert || (f.ort == .portal && f.ohneVersuch)) && !f.angehalten
        case "schutz.ausgesetzt": return f.ruht && f.bremse && f.weg != .nurHeim && f.ohneVersuch
        case "start.brake.title": return f.angehalten
        case "start.brake.wait": return f.angehalten && (f.stand == .aus || f.stand == .unterbrochen)
        case "start.brake.hotel", "start.brake.cost": return f.angehalten && f.imWLAN && f.stand == .gescheitert
        case "start.fail.noanswer.retry": return f.iOSVerbindet && f.stand == .gescheitert
        case "start.portal.brake": return f.ort == .portal && f.ruht && f.bremse && f.weg != .nurHeim
        case "schutz.kennwort": return f.ort == .kennwort && f.stand == .gescheitert && !f.angehalten
        case "schutz.vertraut": return f.ort == .vertraut && f.stand == .gescheitert
        case "schutz.mobilfunk": return f.ort == .mobilfunk && f.stand == .gescheitert && !f.angehalten
        case "schutz.kabel": return f.ort == .kabel && f.stand == .gescheitert
        case "schutz.keinNetz", "start.lost.nonet", "start.place.none": return f.ort == .keines
        case "start.place.cellular": return f.ort == .mobilfunk
        case "start.place.cable": return f.ort == .kabel
        case "start.title.open": return f.ist(.offen, .portal, .ohneInternet) && f.stand == .aus
        case "start.title.locked": return f.ist(.kennwort, .vertraut) && f.stand == .aus
        case "start.title.on": return f.stand == .verbunden
        case "start.sentence.on": return f.stand == .verbunden && f.belegt
        case "start.sentence.tunnel": return f.stand == .verbunden && !f.belegt
        case "start.title.lost": return f.stand == .unterbrochen
        case "start.state.connecting", "start.title.sub.connecting": return f.stand == .verbindet
        case "start.state.disconnecting": return f.stand == .trennt
        case "start.auto.soon": return f.iOSVerbindet && f.stand == .aus && f.ort != .ohneInternet
        case "start.auto.retry": return f.iOSVerbindet && f.stand == .gescheitert
        case "start.auto.wifi": return f.ort == .mobilfunk && f.auto == .an
        case "start.auto.cable": return f.ort == .kabel && f.regeln
        case "start.auto.rests": return f.ruht
        case "start.sentence.trusted": return f.ort == .vertraut
        case "start.sentence.encrypted": return f.ort == .kennwort
        case "start.why.homeonly": return f.weg == .nurHeim && f.ort != .keines
        case "start.sentence.lost": return f.stand == .unterbrochen && (f.angehalten || f.weg == .nurHeim)
        case "start.lost.release": return f.stand == .unterbrochen && f.weg == .wireGuard && !f.angehalten
        case "start.lost.ios": return f.stand == .unterbrochen && f.weg == .ipsec && !f.angehalten
        case "start.fail.noanswer": return f.stand == .gescheitert
        case "start.fail.noanswer.wg": return f.stand == .gescheitert && f.weg != .ipsec
        case "start.fail.noanswer.why": return f.stand == .gescheitert && f.weg == .ipsec
        case "check.portal.first": return f.ort == .portal && f.ohneVersuch
        case "start.portal.free": return f.ort == .portal && !f.regeln
        case "start.portal.text": return f.ort == .portal && f.regeln && f.weg != .ipsec && !f.bremseAn && !f.ruht
        case "start.portal.back": return f.ort == .portal && f.regeln && f.name && (f.weg == .ipsec || f.ruht) && !f.bremseAn
        case "start.portal.back.brake": return f.ort == .portal && f.regeln && f.name && f.bremse && f.weg != .nurHeim
        case "start.portal.back.all": return f.ort == .portal && f.regeln && !f.name && (f.weg == .ipsec || f.ruht) && !f.bremseAn
        case "start.portal.back.all.brake": return f.ort == .portal && f.regeln && !f.name && f.bremse && f.weg != .nurHeim
        default: return nil
        }
    }

    /// Dasselbe für „Ich“ und „Wann greift er nicht?“: auch diese Sätze gegen das, was iOS in dieser Lage wirklich tut.
    private func wahrIch(_ key: String, _ f: Fall) -> Bool? {
        let bremseMoeglich = f.bremse && f.weg != .nurHeim
        switch key {
        // Auto-Schutz
        case "profile.auto.paused": return f.auto == .pausiert && !f.iOSVerbindet && !f.angehalten
        case "profile.auto.rests": return f.ruht
        case "profile.auto.homeonly", "profile.killswitch.homeonly", "limit.home.sub.homeonly": return f.weg == .nurHeim
        case "profile.auto.warn.brake": return f.regeln && f.bremseAn
        case "profile.auto.warn": return f.regeln && !f.bremseAn && f.weg != .nurHeim && !f.ruht
        // Notbremse
        case "profile.killswitch.now": return f.angehalten
        case "profile.killswitch.needsauto": return !f.regeln && f.auto == .aus && !f.angehalten
        case "profile.killswitch.paused": return f.auto == .pausiert && bremseMoeglich && !f.angehalten
        case "profile.killswitch.rests": return f.ruht && bremseMoeglich && !f.angehalten
        case "profile.killswitch.one": return f.auto != .aus && f.weg != .nurHeim && !f.angehalten && !(f.ruht && f.bremse) && !(f.auto == .pausiert && f.bremse)
        // Bescheid
        case "lost.row.sub.brake": return f.bremseAn && f.regeln
        case "lost.row.sub": return !(f.bremseAn && f.regeln)
        // Wann greift er nicht?
        case "limit.home.sub": return f.weg != .nurHeim
        case "limit.portal.sub.brake": return bremseMoeglich
        case "limit.portal.sub.wg": return f.weg != .ipsec && !bremseMoeglich
        case "limit.portal.sub": return f.weg == .ipsec && !bremseMoeglich
        case "limit.trusted.sub", "limit.pause.sub": return true
        case "limit.cell.sub": return f.auto != .anAuchMobil
        default: return nil
        }
    }

    /// J1 bis J3: „Ich“ und „Unterwegs“ reden in jeder Lage gleich, und die Mitteilung fehlt nur, wo wirklich angehalten wird.
    func testIchSagtDasselbeWieUnterwegs() {
        var gesehen: Set<String> = []
        for f in alle() {
            let l = lage(f), ich = l.ichKeys(auchMobil: f.auto == .anAuchMobil)
            for key in ich {
                gesehen.insert(key)
                if wahrIch(key, f) != true { XCTFail("Ich: \(key) stimmt nicht: \(f)") }
            }
            XCTAssertEqual(ich.count, Set(ich).count, "nichts doppelt: \(f)")
            // Hält „Unterwegs“ das Internet an, sagt es „Ich“ auch, und umgekehrt.
            let unterwegs = l.alleKeys.contains("start.brake.title") || l.alleKeys.contains("schutz.angehalten")
            XCTAssertEqual(unterwegs, ich.contains("profile.killswitch.now"), "\(f)")
            XCTAssertEqual(unterwegs, f.angehalten, "\(f)")
            // Hotel: Was das Freigeben kostet, steht nur, wo es etwas freizugeben gibt.
            if l.kostenKey != nil { XCTAssertTrue(ich.contains("limit.portal.sub.brake") && f.angehalten, "\(f)") }
            // Ruht die Notbremse, sagt es „Unterwegs“ vor der Anmeldeseite und „Ich“ überall.
            if l.schutz == .ausgesetzt { XCTAssertTrue(ich.contains("profile.killswitch.rests"), "\(f)") }
            // Gibt die Erweiterung auf: Bescheid genau dann, wenn danach ungeschützt gesurft wird.
            if f.weg != .ipsec, f.ort != .vertraut {
                let netz: NetzArt = f.imWLAN ? .wlan : (f.ort == .mobilfunk ? .mobilfunk : (f.ort == .kabel ? .kabel : .keines))
                XCTAssertEqual(Ausfallmeldung.haeltAn(notbremse: f.bremseAn, automatisch: f.regeln && !f.ruht, auchMobil: f.auto == .anAuchMobil, netz: netz),
                               f.bremseAn && f.iOSVerbindet, "\(f)")
            }
            // „Startet gleich von selbst“ und ein auffordernder Knopf stehen nie zusammen.
            XCTAssertEqual(l.startetVonSelbst, l.alleKeys.contains("start.auto.soon"), "\(f)")
        }
        for key in gesehen { XCTAssertNotEqual(T(key), key, "Text fehlt") }
        for key in ["profile.killswitch.now", "profile.killswitch.needsauto", "profile.killswitch.paused", "profile.killswitch.rests", "profile.killswitch.one",
                    "profile.auto.paused", "profile.auto.warn.brake", "lost.row.sub.brake", "limit.portal.sub.brake"] {
            XCTAssertTrue(gesehen.contains(key), key)
        }
    }

    /// J1, die beiden Abläufe des Prüfers und was sonst nicht greift: Nirgends steht, das Internet sei angehalten.
    func testNotbremseOhneAutoSchutz() {
        for weg in [Weg.ipsec, .wireGuard] {
            for stand in Stand.allCases {
                XCTAssertEqual(lage(Fall(weg: weg, auto: .aus, bremse: true, ort: .offen, stand: stand)).bremsSatzKey, "profile.killswitch.needsauto")
                let pause = lage(Fall(weg: weg, auto: .pausiert, bremse: true, ort: .offen, stand: stand))
                XCTAssertEqual([pause.autoSatzKey, pause.bremsSatzKey], ["profile.auto.paused", "profile.killswitch.paused"])
            }
        }
        // Eingeschaltet, aber bei iOS nicht angekommen: Das steht da, außer während die App gerade schreibt.
        var l = StartLage(zustand: .aus, auto: .bereit, bremseGewaehlt: true)
        XCTAssertEqual(l.bremsSatzKey, "profile.killswitch.missing")
        l.schreibt = true
        XCTAssertEqual(l.bremsSatzKey, "profile.killswitch.one")
        l.auto = .nichtEingerichtet
        XCTAssertEqual([l.autoSatzKey, l.bremsSatzKey], ["profile.auto.missing", "profile.killswitch.missing"])
        for key in ["profile.killswitch.missing", "profile.auto.missing"] { XCTAssertNotEqual(T(key), key) }
    }

    private func alle() -> [Fall] {
        var faelle: [Fall] = []
        for weg in Weg.allCases {
            for auto in Auto.allCases {
                for bremse in [false, true] {
                    for ort in Ort.allCases {
                        for stand in Stand.allCases {
                            let f = Fall(weg: weg, auto: auto, bremse: bremse, ort: ort, stand: stand)
                            faelle.append(f)
                            var ohne = f
                            ohne.name = false
                            if ort == .portal { faelle.append(ohne) }
                            // Die Ausnahme gibt es nur mit eingeschalteten Regeln und wo noch eine Anmeldung aussteht.
                            guard f.regeln, ort == .portal || ort == .ohneInternet else { continue }
                            var ruht = f
                            ruht.ruht = true
                            faelle.append(ruht)
                        }
                    }
                }
            }
        }
        return faelle
    }

    func testJederSatzStimmt() {
        let faelle = alle()
        XCTAssertGreaterThan(faelle.count, 1_152)
        var gesehen: Set<String> = []
        for f in faelle {
            let l = lage(f)
            for key in l.alleKeys {
                gesehen.insert(key)
                if wahr(key, f) != true { XCTFail("\(key) stimmt nicht: \(f)") }
            }
            // Umgekehrt: Hält die Notbremse das Internet an, steht es auch da, und jede Störung nennt den Schutz.
            if f.angehalten {
                XCTAssertEqual(l.schutz, .angehalten, "\(f)")
                XCTAssertTrue(l.alleKeys.contains("start.brake.title") || l.alleKeys.contains("schutz.angehalten"), "\(f)")
            }
            // Das Bild behauptet nichts anderes als die Sätze: Deckel nur, wo angehalten ist, Grün nur mit Tunnel.
            XCTAssertEqual(l.art.istGruen, f.stand == .verbunden, "\(f)")
            if l.art.hatDeckel { XCTAssertTrue(f.angehalten, "\(f)") }
            // „Auto-Schutz an“ steht nie neben einem Satz, der ihn ruhen lässt.
            if l.kopfKey == "route.phone.autoon" { XCTAssertFalse((l.satzKey ?? "").hasPrefix("start.portal.back"), "\(f)") }
            if f.stand == .gescheitert || f.stand == .unterbrochen { XCTAssertNotNil(l.schutz, "\(f)") }
            XCTAssertEqual(l.alleKeys.count, Set(l.alleKeys).count, "nichts doppelt: \(f)")
        }
        for key in gesehen { XCTAssertNotEqual(T(key), key, "Text fehlt") }
        for key in ["schutz.angehalten", "schutz.mobilfunk", "schutz.kabel", "schutz.keinNetz", "schutz.ausgesetzt", "start.auto.rests", "start.brake.wait", "start.brake.hotel",
                    "start.brake.cost", "start.portal.brake", "start.portal.back.all.brake"] {
            XCTAssertTrue(gesehen.contains(key), key)
        }
    }

    /// Die Tabelle zum Lesen: Lage links, Sätze rechts, von oben nach unten.
    func testTabelle() {
        // H2 (25.12.2026): „Internet angehalten“ steht im Titel statt in einer zweiten Zeile, nach einem Fehlversuch sagt ein Satz alles, und vor der
        // Anmeldeseite steht die Schutz-Zeile immer.
        let nein = "start.fail.noanswer", wg = "start.fail.noanswer.wg", nochmal = "start.fail.noanswer.retry"
        let bremse = "start.brake.title", hotel = ["start.brake.title", "start.brake.hotel", "start.brake.cost"]
        func pruefe(_ fall: Fall, _ soll: [String], zeile: UInt = #line) {
            XCTAssertEqual(lage(fall).alleKeys, soll, "\(fall)", line: zeile)
        }
        // WireGuard, Auto-Schutz an, ohne Notbremse
        pruefe(Fall(ort: .offen), ["start.title.open", "start.auto.soon"])
        pruefe(Fall(ort: .offen, stand: .gescheitert), [nein, "schutz.offen", nochmal])
        pruefe(Fall(auto: .aus, ort: .offen, stand: .gescheitert), [nein, "schutz.offen", wg])
        pruefe(Fall(ort: .portal), ["check.portal.first", "schutz.offen", "start.portal.text"])
        pruefe(Fall(ort: .vertraut), ["start.title.locked", "start.sentence.trusted"])
        pruefe(Fall(ort: .mobilfunk), ["start.place.cellular", "start.auto.wifi"])
        pruefe(Fall(ort: .mobilfunk, stand: .gescheitert), [nein, "schutz.mobilfunk", "start.auto.wifi"])
        pruefe(Fall(ort: .mobilfunk, stand: .unterbrochen), ["start.title.lost", "schutz.still", "start.lost.release"])
        pruefe(Fall(ort: .kabel), ["start.place.cable", "start.auto.cable"])
        pruefe(Fall(ort: .keines), ["start.place.none"])
        pruefe(Fall(ort: .keines, stand: .unterbrochen), ["start.title.lost", "schutz.keinNetz", "start.lost.nonet"])
        // mit Notbremse
        pruefe(Fall(bremse: true, ort: .offen), [bremse, "start.brake.wait"])
        pruefe(Fall(bremse: true, ort: .offen, stand: .verbindet), ["start.state.connecting", "schutz.angehalten", "start.title.sub.connecting"])
        pruefe(Fall(bremse: true, ort: .offen, stand: .unterbrochen), [bremse, "start.brake.wait"])
        pruefe(Fall(bremse: true, ort: .offen, stand: .gescheitert), hotel)
        pruefe(Fall(bremse: true, ort: .mobilfunk, stand: .gescheitert), [nein, "schutz.mobilfunk", "start.auto.wifi"])
        pruefe(Fall(bremse: true, ort: .mobilfunk, stand: .unterbrochen), ["start.title.lost", "schutz.still", "start.lost.release"])
        pruefe(Fall(auto: .anAuchMobil, bremse: true, ort: .mobilfunk, stand: .gescheitert), [nein, "schutz.angehalten", nochmal])
        pruefe(Fall(bremse: true, ort: .vertraut, stand: .gescheitert), [nein, "schutz.vertraut", wg])
        pruefe(Fall(bremse: true, ort: .keines, stand: .gescheitert), [nein, "schutz.keinNetz", wg])
        pruefe(Fall(auto: .pausiert, bremse: true, ort: .offen, stand: .gescheitert), [nein, "schutz.offen", wg])
        pruefe(Fall(bremse: true, ort: .portal, ruht: true), ["check.portal.first", "schutz.ausgesetzt", "start.portal.brake"])
        pruefe(Fall(bremse: true, ort: .ohneInternet, ruht: true), ["start.title.open", "schutz.ausgesetzt", "start.auto.rests"])
        // iOS-eigenes VPN
        pruefe(Fall(weg: .ipsec, ort: .portal), ["check.portal.first", "schutz.offen", "start.portal.back"])
        pruefe(Fall(weg: .ipsec, ort: .portal, name: false), ["check.portal.first", "schutz.offen", "start.portal.back.all"])
        pruefe(Fall(weg: .ipsec, auto: .aus, ort: .portal), ["check.portal.first", "schutz.offen", "start.portal.free"])
        pruefe(Fall(weg: .ipsec, ort: .offen, stand: .unterbrochen), ["start.title.lost", "schutz.unterbrochen", "start.lost.ios"])
        pruefe(Fall(weg: .ipsec, bremse: true, ort: .mobilfunk, stand: .gescheitert), [nein, "schutz.mobilfunk", "start.auto.wifi"])
        pruefe(Fall(weg: .ipsec, ort: .offen, stand: .verbunden), ["start.title.on", "start.sentence.tunnel"])
        pruefe(Fall(weg: .ipsec, bremse: true, ort: .offen, stand: .verbunden), ["start.title.on", "start.sentence.on"])
        // WireGuard, nur ins Heimnetz (Notbremse wirkt dort nicht)
        pruefe(Fall(weg: .nurHeim, bremse: true, ort: .offen, stand: .unterbrochen), ["start.title.lost", "schutz.direkt", "start.sentence.lost"])
        pruefe(Fall(weg: .nurHeim, bremse: true, ort: .offen, stand: .verbunden), ["start.title.on", "start.sentence.tunnel"])
    }
}
