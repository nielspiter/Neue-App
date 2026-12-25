import XCTest
import SwiftUI
import NetworkExtension
@testable import Heimtunnel

/// WireGuard: „Verbunden“ nur mit belegter Antwort von zu Hause (`HandschlagWaechter`).
final class HandschlagTests: XCTestCase {
    private let null = Date(timeIntervalSince1970: 1_800_000_000)
    private func um(_ s: Double) -> Date { null.addingTimeInterval(s) }

    /// Ein Zuhause, das sich verhält wie WireGuard: Keepalive alle 25 s, neuer Handschlag nach 120 s, bei fehlender Antwort alle 5 s ein
    /// Anklopfen. `lebt` sagt je Sekunde, ob der Router antwortet.
    private struct Leitung {
        var stand = WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 0)
        var klopftAb: Int?

        mutating func sekunde(_ s: Int, zeit: Date, lebt: Bool, keepalive: Bool = true, daten: Bool = false) {
            var schickt = keepalive && s % 25 == 0
            if daten {
                schickt = true
                stand.gesendet += 200
                if lebt { stand.empfangen += 900 }
            } else if schickt {
                stand.gesendet += 32
            }
            let alt = stand.handschlag.map { zeit.timeIntervalSince($0) >= 120 } ?? true
            if schickt, alt, klopftAb == nil { klopftAb = s }
            if let ab = klopftAb, (s - ab) % 5 == 0 {
                stand.gesendet += 148
                if lebt {
                    stand.empfangen += 92
                    stand.handschlag = zeit
                    klopftAb = nil
                }
            }
        }
    }

    private func stehend(_ leitung: inout Leitung) -> HandschlagWaechter {
        var w = HandschlagWaechter(beginn: um(0))
        leitung.sekunde(0, zeit: um(0), lebt: true)
        XCTAssertEqual(w.blick(leitung.stand, jetzt: um(0.5)), .steht)
        return w
    }

    // Aufbau

    func testErstMitHandschlagVerbunden() {
        var w = HandschlagWaechter(beginn: um(0))
        XCTAssertEqual(w.lage, .aufbau)
        // Es gehen Pakete hinaus, aber niemand antwortet: nicht verbunden.
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 148), jetzt: um(1)), .aufbau)
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 444), jetzt: um(14)), .aufbau)
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: um(14), empfangen: 92, gesendet: 592), jetzt: um(14.5)), .steht)
    }

    func testOhneAntwortScheitertDerAufbau() {
        var w = HandschlagWaechter(beginn: um(0)), leitung = Leitung()
        for s in 0..<15 {
            leitung.sekunde(s, zeit: um(Double(s)), lebt: false, daten: true)
            XCTAssertEqual(w.blick(leitung.stand, jetzt: um(Double(s))), .aufbau)
        }
        XCTAssertEqual(w.blick(leitung.stand, jetzt: um(15)), .gescheitert)
        // Danach zählt nichts mehr: Der nächste Versuch beginnt neu.
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: um(16), empfangen: 92, gesendet: 1), jetzt: um(16)), .gescheitert)
    }

    func testAuskunftOhneNetzIstKeinHandschlag() {
        var w = HandschlagWaechter(beginn: um(0))
        XCTAssertEqual(w.blick(nil, jetzt: um(5)), .aufbau)
        XCTAssertEqual(w.blick(nil, jetzt: um(15)), .gescheitert)
    }

    // Ruhe ist kein Fehler

    /// Zehn Stunden ohne Verkehr und ohne Keepalive: WireGuard schweigt, der Handschlag ist uralt, der Tunnel steht trotzdem.
    func testRuhendeLeitungOhneKeepaliveMeldetNichts() {
        var leitung = Leitung()
        var w = stehend(&leitung)
        for s in stride(from: 5, through: 36_000, by: 5) { XCTAssertEqual(w.blick(leitung.stand, jetzt: um(Double(s))), .steht) }
    }

    /// Zwei Stunden nur Keepalive, in jeder Lage des Takts: nie ein falscher Alarm.
    func testRuhendeLeitungMitKeepaliveMeldetNichts() {
        for versatz in 0..<5 {
            var leitung = Leitung()
            var w = stehend(&leitung)
            for s in 1...7_200 {
                leitung.sekunde(s, zeit: um(Double(s)), lebt: true)
                if s % 5 == versatz { XCTAssertEqual(w.blick(leitung.stand, jetzt: um(Double(s))), .steht, "Sekunde \(s)") }
            }
        }
    }

    /// Schlechtes Netz: bis zu drei Anklopfversuche gehen verloren, dann kommt die Antwort.
    func testVerloreneVersucheSindNochKeinAbriss() {
        var leitung = Leitung()
        var w = stehend(&leitung)
        for s in 1...3_600 {
            // Alle zwei Minuten antwortet der Router 15 s lang nicht.
            leitung.sekunde(s, zeit: um(Double(s)), lebt: s % 125 >= 15)
            if s % 5 == 0 { XCTAssertEqual(w.blick(leitung.stand, jetzt: um(Double(s))), .steht, "Sekunde \(s)") }
        }
    }

    /// Nach acht Stunden Schlaf ist der Handschlag alt und die ersten Pakete sind noch ohne Antwort: Erst warten, dann urteilen.
    func testAufwachenIstKeinAbriss() {
        var leitung = Leitung()
        var w = stehend(&leitung)
        leitung.stand.gesendet += 5_000
        XCTAssertEqual(w.blick(leitung.stand, jetzt: um(28_800)), .steht)
        leitung.stand.empfangen += 92
        leitung.stand.handschlag = um(28_801)
        XCTAssertEqual(w.blick(leitung.stand, jetzt: um(28_805)), .steht)
    }

    // Abriss und Rückkehr

    func testRouterAusWirdErkannt() throws {
        for daten in [true, false] {
            var leitung = Leitung()
            var w = stehend(&leitung)
            var erkannt: Int?
            for s in 1...400 {
                leitung.sekunde(s, zeit: um(Double(s)), lebt: s < 60, daten: daten)
                if s % 5 == 0, w.blick(leitung.stand, jetzt: um(Double(s))) == .abgerissen, erkannt == nil { erkannt = s }
            }
            let sekunde = try XCTUnwrap(erkannt, "Daten \(daten)")
            // Mit Verkehr nach einer halben Minute, bei ruhender Leitung spätestens drei Minuten nach dem letzten Handschlag.
            XCTAssertLessThanOrEqual(sekunde, daten ? 95 : 190)
            XCTAssertGreaterThanOrEqual(sekunde, 80)
            // Der Router ist wieder da.
            var zurueck: Int?
            for s in 401...460 {
                leitung.sekunde(s, zeit: um(Double(s)), lebt: true, daten: daten)
                if s % 5 == 0, w.blick(leitung.stand, jetzt: um(Double(s))) == .steht, zurueck == nil { zurueck = s }
            }
            XCTAssertNotNil(zurueck, "Daten \(daten)")
            XCTAssertEqual(w.lage, .steht)
        }
    }

    func testLetzteAntwortIstDasEhrlicheEnde() {
        var leitung = Leitung()
        var w = stehend(&leitung)
        for s in 1...200 {
            leitung.sekunde(s, zeit: um(Double(s)), lebt: s <= 60, daten: true)
            if s % 5 == 0 { w.blick(leitung.stand, jetzt: um(Double(s))) }
        }
        XCTAssertEqual(w.lage, .abgerissen)
        XCTAssertEqual(w.letzteAntwort, um(60))
    }

    /// Kein Netz: WireGuard ist angehalten und gibt keine Auskunft. Danach zählt es wieder ab null.
    func testNetzwechselUndNeustart() {
        var leitung = Leitung()
        var w = stehend(&leitung)
        leitung.stand.empfangen += 50_000
        XCTAssertEqual(w.blick(leitung.stand, jetzt: um(5)), .steht)
        XCTAssertEqual(w.blick(nil, jetzt: um(10)), .steht, "ein kurzer Aussetzer")
        XCTAssertEqual(w.blick(nil, jetzt: um(15)), .abgerissen)
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 148), jetzt: um(20)), .abgerissen)
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: um(24), empfangen: 92, gesendet: 296), jetzt: um(25)), .steht)
        // Neustart ohne Aussetzer dazwischen: Bis zum Handschlag gibt es keinen Tunnel.
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 0), jetzt: um(30)), .abgerissen)
        XCTAssertEqual(w.blick(WireGuardStand(handschlag: um(34), empfangen: 92, gesendet: 148), jetzt: um(35)), .steht)
    }

    // Lesen und Weitergeben

    func testAuskunftWirdGelesen() {
        let text = "private_key=x\nlisten_port=1\npublic_key=a\nlast_handshake_time_sec=0\nlast_handshake_time_nsec=0\ntx_bytes=148\nrx_bytes=0\n"
        XCTAssertEqual(WireGuardStand(text), WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 148))
        let zwei = text + "public_key=b\nlast_handshake_time_sec=1800000000\ntx_bytes=2\nrx_bytes=92\n"
        XCTAssertEqual(WireGuardStand(zwei), WireGuardStand(handschlag: null, empfangen: 92, gesendet: 150))
        XCTAssertNil(WireGuardStand("").handschlag)
    }

    func testFehlerDerErweiterungWerdenVerstaendlich() {
        XCTAssertEqual(Fehlertexte.schluessel(fuer: TunnelStartFehler.keineAntwort), "error.server.noanswer")
        XCTAssertEqual(Fehlertexte.schluessel(fuer: TunnelStartFehler.adresse), "error.server.notfound")
        XCTAssertEqual(Fehlertexte.schluessel(fuer: TunnelStartFehler.schluesselbund), "error.config.invalid")
        // So kommt er an, wenn iOS ihn in einen eigenen Fehler packt.
        let verpackt = NSError(domain: Fehlertexte.verbindungDomain, code: 14, userInfo: [NSUnderlyingErrorKey: TunnelStartFehler.keineAntwort as NSError])
        XCTAssertEqual(Fehlertexte.schluessel(fuer: verpackt), "error.server.noanswer")
        XCTAssertNil(TunnelStartFehler.abgebrochen.textKey)
        for key in ["error.server.noanswer", "error.server.notfound", "error.config.invalid", "error.connection.failed"] { XCTAssertNotEqual(T(key), key) }
    }

    func testKeepaliveNurWoKeinesSteht() throws {
        let schluessel = Data(repeating: 7, count: 32).base64EncodedString()
        func konfig(_ zusatz: String) throws -> WireGuardKonfig {
            try WireGuardKonfig.lesen("[Interface]\nPrivateKey = \(schluessel)\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = \(schluessel)\nAllowedIPs = 0.0.0.0/0\nEndpoint = a.de:1\n" + zusatz).get()
        }
        XCTAssertEqual(try konfig("").mitKeepalive().gegenstellen[0].keepalive, 25)
        XCTAssertEqual(try konfig("PersistentKeepalive = 60\n").mitKeepalive().gegenstellen[0].keepalive, 60)
    }
}

/// Fehler, Pause, Mitternacht und Anzeige.
@MainActor
final class Runde5Tests: XCTestCase {
    private func befund(_ s: WLANSicherheit, name: String? = "Café", vertraut: Bool = false) -> WLANBefund {
        WLANBefund(name: name, sicherheit: s, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: vertraut)
    }

    /// P1: Meldet die Erweiterung einen Abriss, ist nichts mehr grün und nirgends steht „verbunden“ oder „geschützt“.
    func testUnterbrochenIstNichtVerbunden() {
        let zustand = TunnelZustand(NEVPNStatus.reasserting)
        XCTAssertEqual(zustand, .verbindet)
        XCTAssertFalse(RoehrenArt.von(zustand, fehler: false).istGruen)
        XCTAssertNotEqual(StartAnsicht.pruefStand(befund(.offen), verbunden: zustand == .verbunden, nurHeimnetz: false).farbe, .gruen)
        XCTAssertNotEqual(TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: UUID(), regelnAktiv: true, pausiert: false, zustand: zustand), .an)
        XCTAssertNotEqual(T("start.title.lost"), T("start.title.on"))
        XCTAssertEqual(TunnelZustand(NEVPNStatus.connecting), .verbindet)
        XCTAssertEqual(TunnelZustand(NEVPNStatus.connected), .verbunden)
    }

    /// P2: Fehler, dann steht der Tunnel: kein Fehlertext mehr, auch nicht nach dem späteren Trennen.
    func testAlterFehlerVerschwindetMitDerVerbindung() {
        let tunnel = TunnelController()
        tunnel.zustandSetzen(.aus)
        tunnel.fehlerMelden("error.server.noanswer")
        XCTAssertTrue(StartAnsicht.istGescheitert(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: true))
        tunnel.zustandSetzen(.verbindet)
        XCTAssertNil(StartAnsicht.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: true), "kein roter Satz während des Aufbaus")
        tunnel.zustandSetzen(.verbunden, seit: Date())
        XCTAssertNil(tunnel.fehlerKey)
        tunnel.zustandSetzen(.trennt)
        tunnel.zustandSetzen(.aus)
        XCTAssertNil(tunnel.fehlerKey)
        XCTAssertFalse(StartAnsicht.istGescheitert(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: true))
    }

    /// P2: Die Antwort „warum getrennt?“ kommt verspätet, während schon ein neuer Versuch läuft oder steht.
    func testSpaeterFehlerStoertDenNeuenVersuchNicht() {
        let tunnel = TunnelController()
        for zustand in [TunnelZustand.verbindet, .verbunden, .trennt] {
            tunnel.zustandSetzen(zustand, seit: Date())
            tunnel.fehlerMelden("error.auth")
            XCTAssertNil(tunnel.fehlerKey, "\(zustand)")
            XCTAssertNil(StartAnsicht.roteZeile(zustand, fehlerKey: "error.auth", hatZuhause: false))
        }
        tunnel.zustandSetzen(.aus)
        tunnel.fehlerMelden(nil)
        XCTAssertNil(tunnel.fehlerKey, "selbst abgebrochen: nichts zu melden")
        tunnel.fehlerMelden("error.auth")
        XCTAssertEqual(StartAnsicht.roteZeile(tunnel.zustand, fehlerKey: tunnel.fehlerKey, hatZuhause: false), "error.auth")
    }

    /// P2: Im nächsten Netz gilt der Fehler des vorigen nicht mehr; läuft gerade ein Versuch, bleibt alles, wie es ist.
    func testNetzwechselLoeschtDenAltenFehler() {
        let tunnel = TunnelController()
        tunnel.zustandSetzen(.aus)
        tunnel.fehlerMelden("error.server.noanswer")
        tunnel.zustandSetzen(.verbindet)
        tunnel.netzGewechselt()
        XCTAssertEqual(tunnel.fehlerKey, "error.server.noanswer")
        tunnel.zustandSetzen(.aus)
        tunnel.netzGewechselt()
        XCTAssertNil(tunnel.fehlerKey)
    }

    private final class Attrappe: RegelSchreiber {
        var eingerichteteID: UUID?
        var autoPausiert = false
        var geschrieben: [(name: String, pausiert: Bool)] = []
        func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool {
            geschrieben.append((name: home.name, pausiert: pausiert))
            return true
        }
    }

    /// P3: Wer in der Pause nur den Namen ändert, bleibt in der Pause.
    func testBearbeitenBeendetDiePauseNicht() async {
        var home = HomeTunnel(name: "Alt", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        let ios = Attrappe(), an = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: [], mobilfunkSchuetzen: false)
        ios.eingerichteteID = home.id
        ios.autoPausiert = true
        home.name = "Neu"
        await TunnelBedienung.aenderungSchreiben(home, autoSchutz: an, tunnel: ios)
        XCTAssertEqual(ios.geschrieben.last?.name, "Neu")
        XCTAssertEqual(ios.geschrieben.last?.pausiert, true)
        ios.autoPausiert = false
        await TunnelBedienung.aenderungSchreiben(home, autoSchutz: an, tunnel: ios)
        XCTAssertEqual(ios.geschrieben.last?.pausiert, false)
        ios.eingerichteteID = UUID()
        await TunnelBedienung.aenderungSchreiben(home, autoSchutz: an, tunnel: ios)
        XCTAssertEqual(ios.geschrieben.count, 2, "ein anderes Zuhause ist eingerichtet: nichts schreiben")
    }

    /// P4: Über Mitternacht wird aus „Heute“ „Gestern“.
    func testTagebuchKenntDenNeuenTag() throws {
        let kalender = Calendar.current
        let abend = try XCTUnwrap(kalender.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 23, minute: 50)))
        let tag = kalender.startOfDay(for: abend), danach = abend.addingTimeInterval(1_200)
        XCTAssertTrue(TagebuchAnsicht.tagTitel(tag, heute: abend).hasPrefix(T("diary.today")))
        XCTAssertTrue(TagebuchAnsicht.tagTitel(tag, heute: danach).hasPrefix(T("diary.yesterday")))
        XCTAssertEqual(TagebuchAnsicht.naehe(tag, heute: abend.addingTimeInterval(2 * 86_400)), .frueher)
        let g = TagesGruppe(tag: tag, eintraege: [TagebuchEintrag(beginn: abend, wlanName: "Café", dauer: 600, geschuetzt: true, zuhauseName: "Wien")])
        XCTAssertEqual(TagebuchAnsicht.dauerTitel(g, heute: abend), T("diary.protected.today"))
        XCTAssertEqual(TagebuchAnsicht.dauerTitel(g, heute: danach), T("diary.protected.yesterday"))
        var nur = g.eintraege[0]
        nur.nurHeimnetz = true
        XCTAssertEqual(TagebuchAnsicht.dauerTitel(TagesGruppe(tag: tag, eintraege: [nur]), heute: abend), T("diary.day.connected"), "nur Heimnetz: kein „geschützt“")
    }

    /// D6: Der Zielname steht nur, wo er etwas unterscheidet; die Zahl hat eine Einheit.
    func testTagebuchNenntDasZielNurBeiMehreren() {
        func gruppe(_ namen: [String]) -> TagesGruppe {
            TagesGruppe(tag: Date(), eintraege: namen.map { TagebuchEintrag(beginn: Date(), wlanName: nil, dauer: 60, geschuetzt: true, zuhauseName: $0) })
        }
        XCTAssertFalse(TagebuchAnsicht.zeigtZiel(gruppe(["Wien", "Wien"]), neuester: gruppe(["Wien"])))
        XCTAssertTrue(TagebuchAnsicht.zeigtZiel(gruppe(["Wien", "Graz"]), neuester: gruppe(["Wien"])))
        XCTAssertTrue(TagebuchAnsicht.zeigtZiel(gruppe(["Graz"]), neuester: gruppe(["Wien"])))
        XCTAssertEqual((TimeInterval(2 * 3_600 + 15 * 60)).dauerKurz, "2:15 " + T("unit.hours"))
        XCTAssertEqual((TimeInterval(42 * 60)).dauerKurz, (TimeInterval(42 * 60)).dauerText)
    }

    /// D1: Alle Maße der Röhre gerechnet, vom kleinsten bis zum größten iPhone, groß und klein.
    func testRoehreBeruehrtNichts() {
        for breite in [320.0, 375, 393, 402, 440] as [CGFloat] {
            // H2: feste Größen statt einer Höhe; gezeichnet wird in der Breite des Inhalts, der Rand von 20 gehört der Seite.
            for groesse in [RoehrenGroesse.gross, .halbgross, .mittel, .kompakt, .klein] {
                let m = groesse.masse, feld = breite - 2 * HTStyle.Mass.rand, wo = "\(breite) × \(groesse)"
                // Bündig mit der Überschrift, samt Strichstärke; oben Luft für die Punkte, unten nichts abgeschnitten.
                XCTAssertEqual(m.links - m.halbBreit - m.strich / 2, 0, accuracy: 0.01, wo)
                XCTAssertEqual(m.rechts(feld) + m.halbBreit + m.strich / 2, feld, accuracy: 0.01, wo)
                XCTAssertGreaterThanOrEqual(m.oben - m.kante * 1.6 - 2, 0, wo)
                XCTAssertLessThanOrEqual(m.unten + m.strich / 2, groesse.hoehe + 0.01, wo)
                let luft: CGFloat = groesse == .gross || groesse == .halbgross ? 10 : 6
                // iPhone: seine vier Ecken. Haus: Dachkanten, First, Wände.
                let t = m.telefon, s = m.haus / 34
                for (x, y) in [(-1.0, -1.0), (1, -1), (-1, 1), (1, 1)] as [(CGFloat, CGFloat)] {
                    XCTAssertGreaterThanOrEqual(m.luft(x: m.links + x * t.width / 2, y: m.mitte + y * t.height / 2, um: m.links), luft, "iPhone \(wo)")
                }
                for (x, y) in [(-17, -1), (17, -1), (0, -17), (-13, 17), (13, 17)] as [(CGFloat, CGFloat)] {
                    XCTAssertGreaterThanOrEqual(m.luft(x: m.rechts(feld) + x * s, y: m.mitte + y * s, um: m.rechts(feld)), luft, "Haus \(wo)")
                }
                XCTAssertGreaterThanOrEqual(m.halbHoch - t.height / 2, 10, wo)
                // Punkte: 12 pt neben jeder Öffnung, und durch den Riss, ohne die Kanten zu streifen.
                XCTAssertEqual(m.ersterPunkt - m.punkt - (m.links + m.halbBreit), 12, accuracy: 0.01, wo)
                XCTAssertEqual(m.rechts(feld) - m.halbBreit - (m.letzterPunkt(feld) + m.punkt), 12, accuracy: 0.01, wo)
                XCTAssertGreaterThan(feld / 2 - m.ersterPunkt, 20, wo)
                XCTAssertGreaterThanOrEqual(m.riss - m.kante - m.punkt - 1.25, 4, wo)
            }
        }
    }

    /// Die Größe der Röhre hängt an Gerät und Schrift, nicht am Zustand. Runde 9: noch einmal größer (291 statt 219), damit unter ihr kein Loch
    /// klafft; wo unten statt der einen Zeile mehr steht (Bescheid-Frage, Hotel, Pause), macht sie eine Stufe Platz.
    func testRoehreMachtPlatzAufDemKleinenIPhone() {
        let normal = HTPlatz(), klein = HTPlatz(klein: true), schmal = HTPlatz(klein: true, schmal: true)
        for steht in [false, true] {
            XCTAssertEqual(RoehrenGroesse.start(normal, gross: false, mehrDarunter: false, steht: steht), .gross)
            XCTAssertEqual(RoehrenGroesse.start(normal, gross: true, mehrDarunter: false, steht: steht), .kompakt)
            XCTAssertEqual(RoehrenGroesse.start(klein, gross: false, mehrDarunter: false, steht: steht), .mittel)
            XCTAssertEqual(RoehrenGroesse.start(klein, gross: true, mehrDarunter: false, steht: steht), .winzig)
            XCTAssertEqual(RoehrenGroesse.start(schmal, gross: false, mehrDarunter: false, steht: steht), .klein)
            XCTAssertEqual(RoehrenGroesse.start(normal, gross: false, mehrDarunter: true, steht: steht), .halbgross)
            XCTAssertEqual(RoehrenGroesse.start(klein, gross: false, mehrDarunter: true, steht: steht), .kompakt)
        }
        XCTAssertEqual(RoehrenGroesse.start(schmal, gross: false, mehrDarunter: true, steht: true), .mini)
        XCTAssertEqual(RoehrenGroesse.start(normal, gross: true, mehrDarunter: true, steht: true), .klein)
        XCTAssertEqual(RoehrenGroesse.gross.hoehe, 291, accuracy: 1.5)
        XCTAssertEqual(RoehrenGroesse.halbgross.hoehe, 219, accuracy: 1.5)
        // iPhone SE und mini klein, ab 6,1 Zoll groß (gemessen von oben bis zur Menüleiste).
        for hoehe in [590.0, 671] as [CGFloat] { XCTAssertTrue(StartAnsicht.istKlein(hoehe)) }
        for hoehe in [702.0, 721, 800] as [CGFloat] { XCTAssertFalse(StartAnsicht.istKlein(hoehe)) }
    }

    /// D2: Das Licht geht erst an, wenn das Grün das Haus erreicht hat, und braucht 0,4 s.
    func testLichtGehtZuletztAn() {
        XCTAssertEqual(TunnelBild.stand(0).licht, 0)
        XCTAssertEqual(TunnelBild.stand(CGFloat(0.9 / TunnelBild.dauer)).zu, 1, accuracy: 0.001)
        XCTAssertEqual(TunnelBild.stand(CGFloat(0.9 / TunnelBild.dauer)).licht, 0, accuracy: 0.001)
        XCTAssertEqual(TunnelBild.stand(1).zu, 1)
        XCTAssertEqual(TunnelBild.stand(1).licht, 1, accuracy: 0.001)
        // Das Fenster liegt ganz im Haus.
        let mitte = CGPoint(x: 50, y: 50)
        XCTAssertTrue(HausForm.umriss(mitte, breite: 34).boundingRect.contains(HausForm.fenster(mitte, breite: 34)))
    }

    /// D3: Lage und was jetzt passiert in einem Satz; oben rechts steht nur an, aus oder pausiert.
    func testStartSagtAllesEinmal() {
        let ort = StartAnsicht.ortZeile(befund(.offen))
        XCTAssertEqual(StartAnsicht.lageZeile(ort: ort, autoKey: nil), ort)
        XCTAssertEqual(StartAnsicht.lageZeile(ort: ort, autoKey: "start.auto.soon"), "Café. " + T("start.auto.soon"), "H2: ohne „kein Kennwort“, das steht in der Prüf-Zeile")
        XCTAssertEqual(StartAnsicht.lageZeile(ort: nil, autoKey: "start.auto.wifi"), T("start.auto.wifi"))
        for stand in [TunnelBedienung.AutoStand.startetGleich, .versucht, .vertraut, .bereit, .an] {
            XCTAssertEqual(stand.kopfKey, "route.phone.autoon")
        }
        // H2, Bild 1l: Im Mobilfunk nennt der Kopf gleich die Grenze.
        XCTAssertEqual(TunnelBedienung.AutoStand.nurWLAN.kopfKey, "route.phone.autowifi")
        for stand in [TunnelBedienung.AutoStand.aus, .nochAn, .pausiert, .nichtEingerichtet] {
            XCTAssertNotEqual(stand.kopfKey, "route.phone.autoon")
            XCTAssertNil(stand.grundKey)
        }
        XCTAssertEqual(TunnelWippe.startKey(fehler: false, kommtVonSelbst: true), "start.button.now")
        XCTAssertEqual(TunnelWippe.startKey(fehler: false, kommtVonSelbst: false), "start.button.on")
        XCTAssertEqual(TunnelWippe.startKey(fehler: true, kommtVonSelbst: true), "start.button.retry")
        // Nach einem Fehler bei WireGuard ist von keinem Benutzer die Rede: Den gibt es dort nicht.
        XCTAssertNotEqual(StartAnsicht.fehlerTexte("error.server.noanswer", wireGuard: true).satz, StartAnsicht.fehlerTexte("error.server.noanswer").satz)
    }
}
