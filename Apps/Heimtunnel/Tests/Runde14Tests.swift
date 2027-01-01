import XCTest
import SwiftUI
import Combine
import NetworkExtension
import UserNotifications
@testable import Heimtunnel

/// Runde 13: Funktionsprüfung N1 bis N5 und Gestaltung E1 bis E4.
@MainActor
final class Runde14Tests: XCTestCase {
    /// Statt iOS, mit allem, was dort gespeichert ist: Name, Regeln und die Adresse des Zugangs.
    private final class IOSVPN: VPNKonfiguration {
        var name: String?
        var adresse: String?
        var auto = false
        var regeln: [NEOnDemandRule] = []
        var bremse = false
        var lehntAb = false
        var behaelt = false
        var gestartet = 0
        /// Wie iOS mit Auto-Schutz: Gleich nach dem Speichern steht der Tunnel, noch bevor die App zurückgelesen hat.
        var startetSelbst = false
        var ladeDauer: UInt64 = 2
        /// Wohin der laufende Tunnel führt.
        private(set) var tunnelAdresse: String?
        private(set) var status = NEVPNStatus.disconnected
        private(set) var seit: Date?

        var isEnabled = false
        var isOnDemandEnabled = false
        var onDemandRules: [NEOnDemandRule]?
        var protocolConfiguration: NEVPNProtocol?
        var localizedDescription: String?
        var connection: NEVPNConnection { NEVPNManager.shared().connection }
        var iosZustand: NEVPNStatus { status }
        var iosSeit: Date? { seit }

        init(_ home: HomeTunnel? = nil) {
            name = home.map { KonfigName.text(fuer: $0) }
            adresse = home?.serverAdresse
        }

        func setzen(_ neu: NEVPNStatus, seit neuSeit: Date? = nil) {
            status = neu
            seit = neuSeit
            tunnelAdresse = neu == .disconnected ? nil : adresse
            NotificationCenter.default.post(name: .NEVPNStatusDidChange, object: nil)
        }

        func starten() throws {
            gestartet += 1
            // Wie iOS: Läuft schon einer, ändert ein Start nichts.
            if status == .disconnected { setzen(.connected, seit: Date()) }
        }

        func beenden() { setzen(.disconnected) }

        func vonIOSLaden() async throws {
            try? await Task.sleep(nanoseconds: ladeDauer * 1_000_000)
            isEnabled = name != nil
            isOnDemandEnabled = auto
            onDemandRules = regeln
            localizedDescription = name
            let p = NEVPNProtocolIPSec()
            p.serverAddress = adresse
            p.includeAllNetworks = bremse
            protocolConfiguration = p
        }

        private func ablehnen() -> NSError {
            NSError(domain: Fehlertexte.vpnDomain, code: 5, userInfo: [NSLocalizedDescriptionKey: "permission denied"])
        }

        func anIOSGeben() async throws {
            if lehntAb { throw ablehnen() }
            auto = isOnDemandEnabled
            regeln = onDemandRules ?? []
            name = localizedDescription
            adresse = protocolConfiguration?.serverAddress
            bremse = protocolConfiguration?.includeAllNetworks == true
            guard startetSelbst, auto else { return }
            setzen(.connecting)
            setzen(.connected, seit: Date())
        }

        func ausIOSEntfernen() async throws {
            if behaelt { throw ablehnen() }
            name = nil
            adresse = nil
            auto = false
            bremse = false
            regeln = []
        }
    }

    private let wien = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
    private let hof = HomeTunnel(name: "Hof", art: .ikev2, serverAdresse: "b.example.org", konto: "y", gruppe: "")
    private let auto = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"])

    override func setUp() {
        super.setUp()
        aufraeumen()
        VerbindungsProtokoll.testAblage = [:]
    }

    override func tearDown() {
        aufraeumen()
        VerbindungsProtokoll.testAblage = nil
        super.tearDown()
    }

    private func aufraeumen() {
        VerbindungsUhr.loeschen()
        AnmeldeAusnahme.loeschen()
        for key in [AutoPause.speicherSchluessel, TunnelController.zugangSchluessel, AppLanguageChoice.storageKey, "plus"] { UserDefaults.standard.removeObject(forKey: key) }
    }

    private func neueDaten(_ homes: [HomeTunnel]) -> AppDaten {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        for home in homes { daten.aufnehmen(home) }
        daten.aktiveID = homes.first?.id
        return daten
    }

    private func neuerTunnel(_ vpn: IOSVPN) async -> TunnelController {
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        await ruhe()
        return tunnel
    }

    private func ruhe() async { try? await Task.sleep(nanoseconds: 200_000_000) }

    // MARK: N1

    /// Die App war zu, inzwischen wurde in iOS gewechselt: Die Uhr kennt noch den alten Tunnel.
    func testDieUhrGiltNurFuerDenselbenTunnel() async {
        let beginn = Date(timeIntervalSinceNow: -3_600)
        for (seit, ziel) in [(Date(timeIntervalSinceNow: -600), hof.id), (beginn, wien.id)] {
            var uhr = VerbindungsUhr()
            _ = uhr.verbunden(seit: beginn, zuhauseID: wien.id)
            uhr.sichern()
            let vpn = IOSVPN(hof)
            vpn.setzen(.reasserting, seit: seit)
            let tunnel = await neuerTunnel(vpn)
            XCTAssertTrue(tunnel.unterbrochen)
            XCTAssertEqual(tunnel.laufendeID, ziel)
            vpn.setzen(.connected, seit: seit)
            await ruhe()
            XCTAssertEqual(tunnel.zustand, .verbunden)
            XCTAssertEqual(tunnel.laufendeID, ziel)
        }
    }

    // MARK: N2

    func testLoeschenInDerPauseLaesstDiePauseStehen() async throws {
        let ende = Date(timeIntervalSinceNow: 1_800)
        UserDefaults.standard.set(ende, forKey: AutoPause.speicherSchluessel)
        let daten = neueDaten([wien, hof]), vpn = IOSVPN(wien)
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        let tunnel = await neuerTunnel(vpn)
        XCTAssertTrue(tunnel.autoPausiert)
        await TunnelBedienung.loeschen(wien, daten: daten, tunnel: tunnel, autoSchutz: auto)
        await ruhe()
        XCTAssertEqual(KonfigName.id(aus: vpn.name), hof.id)
        XCTAssertFalse(vpn.regeln.isEmpty)
        XCTAssertFalse(vpn.auto, "iOS verbindet in der Pause nicht")
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertEqual(try XCTUnwrap(tunnel.pauseBis).timeIntervalSince(ende), 0, accuracy: 1)
        XCTAssertEqual(vpn.gestartet, 0)
        XCTAssertNil(tunnel.fehlerKey)
    }

    /// Die App bleibt offen, bis die gewählte Zeit um ist: Der Auto-Schutz greift dann von selbst wieder.
    func testDiePauseEndetAuchBeiOffenerApp() async {
        UserDefaults.standard.set(Date(timeIntervalSinceNow: 1.5), forKey: AutoPause.speicherSchluessel)
        let vpn = IOSVPN(wien)
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        let tunnel = await neuerTunnel(vpn)
        XCTAssertTrue(tunnel.autoPausiert)
        let einstellungen = auto
        await tunnel.pauseAbwarten { einstellungen }
        XCTAssertTrue(vpn.auto)
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertNil(tunnel.pauseBis)
    }

    /// Die Pause lief ab, während die App beendet war: Vor dem Laden ist sie noch unbekannt, danach endet sie beim Start.
    func testDieAbgelaufenePauseEndetBeimKaltstart() async {
        UserDefaults.standard.set(Date(timeIntervalSinceNow: -60), forKey: AutoPause.speicherSchluessel)
        let vpn = IOSVPN(wien)
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        let einstellungen = auto
        await tunnel.pauseAbwarten { einstellungen }
        XCTAssertFalse(vpn.auto, "vor dem Laden weiß die App nichts von der Pause")
        await tunnel.laden()
        XCTAssertTrue(tunnel.autoPausiert)
        await tunnel.pauseBeendenWennVorbei(autoSchutz: einstellungen)
        XCTAssertTrue(vpn.auto)
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertNil(tunnel.pauseBis)
    }

    func testMitteilungenKommenAuchBeiOffenerApp() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OffeneAppMitteilungen.shared)
        XCTAssertTrue(OffeneAppMitteilungen.zeigt(HeimErinnerung.mitteilungsID).contains(.banner))
        XCTAssertTrue(OffeneAppMitteilungen.zeigt(Ausfallmeldung.kennung).contains(.banner))
        XCTAssertTrue(OffeneAppMitteilungen.zeigt(AutoPause.mitteilungsID).isEmpty)
        XCTAssertTrue(OffeneAppMitteilungen.zeigt(AnmeldeAusnahme.mitteilungsID).isEmpty)
    }

    // MARK: N3

    func testDerFehlerBleibtBeiSeinemZuhause() async {
        let daten = neueDaten([wien, hof]), tunnel = await neuerTunnel(IOSVPN(wien)), plus = PlusStore()
        tunnel.fehlerMelden("error.auth")
        XCTAssertEqual(tunnel.fehlerKey, "error.auth")
        await TunnelBedienung.zielWaehlen(wien, daten: daten, tunnel: tunnel, plus: plus)
        XCTAssertEqual(tunnel.fehlerKey, "error.auth", "dasselbe noch einmal gewählt")
        await TunnelBedienung.zielWaehlen(hof, daten: daten, tunnel: tunnel, plus: plus)
        XCTAssertNil(tunnel.fehlerKey)
        tunnel.fehlerMelden("error.auth")
        await TunnelBedienung.loeschen(hof, daten: daten, tunnel: tunnel, autoSchutz: nil)
        XCTAssertNil(tunnel.fehlerKey)
        XCTAssertEqual(tunnel.eingerichteteID, wien.id)
        tunnel.fehlerMelden("error.auth")
        await TunnelBedienung.loeschen(wien, daten: daten, tunnel: tunnel, autoSchutz: nil)
        await ruhe()
        XCTAssertNil(tunnel.fehlerKey)
        XCTAssertNil(tunnel.eingerichteteID)
    }

    // MARK: N4

    /// Der Auto-Schutz probiert es alle paar Sekunden: Das ist kein Tunnel, der bleiben müsste.
    func testEinBlosserVersuchHaeltDasNeueZuhauseNichtAuf() async {
        let daten = neueDaten([wien]), vpn = IOSVPN(wien)
        vpn.setzen(.connecting)
        let tunnel = await neuerTunnel(vpn)
        tunnel.fehlerKey = "error.server.noanswer"
        XCTAssertEqual(tunnel.zustand, .verbindet)
        XCTAssertFalse(tunnel.stehtEiner)
        let neu = await TunnelBedienung.neuesZuhause(daten: daten, tunnel: tunnel, autoSchutz: nil) {
            daten.aufnehmen(hof)
            return hof
        }
        XCTAssertEqual(neu.art, .probiert)
        await neu.versuch?.value
        await ruhe()
        XCTAssertEqual(KonfigName.id(aus: vpn.name), hof.id)
        XCTAssertEqual(vpn.tunnelAdresse, hof.serverAdresse)
        XCTAssertEqual(tunnel.laufendeID, hof.id)
        // Stellt iOS einen wieder her, bleibt er.
        vpn.setzen(.reasserting, seit: Date())
        await ruhe()
        XCTAssertTrue(tunnel.stehtEiner)
        let belegt = await tunnel.uebernehmenWennFrei(wien, autoSchutz: nil)
        XCTAssertEqual(belegt, .belegt)
    }

    // MARK: N5

    func testAbgelehnterZugangWirdVorDemVerbindenNachgeschrieben() async {
        let vpn = IOSVPN(wien)
        vpn.setzen(.connected, seit: Date(timeIntervalSinceNow: -300))
        let vorher = await neuerTunnel(vpn)
        XCTAssertEqual(vorher.laufendeID, wien.id)
        var neu = wien
        neu.serverAdresse = "neu.myfritz.net"
        vpn.lehntAb = true
        await TunnelBedienung.geaendert(neu, zugangNeu: true, autoSchutz: nil, tunnel: vorher)
        XCTAssertEqual(vpn.adresse, "a.myfritz.net")
        XCTAssertEqual(vpn.gestartet, 0, "der stehende Tunnel bleibt")
        XCTAssertNotNil(vorher.fehlerKey)
        // Auch nach einem Neustart der App weiß sie es noch.
        let tunnel = await neuerTunnel(vpn)
        XCTAssertEqual(tunnel.zugangOffen, wien.id)
        vpn.lehntAb = false
        await TunnelBedienung.verbinden(neu, autoSchutz: nil, tunnel: tunnel)
        await ruhe()
        XCTAssertEqual(vpn.adresse, "neu.myfritz.net")
        XCTAssertEqual(vpn.tunnelAdresse, "neu.myfritz.net")
        XCTAssertNil(tunnel.zugangOffen)
        XCTAssertNil(tunnel.fehlerKey)
    }

    // MARK: E1

    /// „Fertig“, das ganze Rohr und „verbunden“ gibt es nur, wenn der Tunnel steht.
    func testAbschlussSagtNurWasStimmt() {
        for l in ErstesLicht.allCases {
            for zugang in [false, true] {
                let k = l.knoepfe(liegtAmZugang: zugang)
                XCTAssertEqual(k.haupt == "common.done", l == .steht, "\(l)")
                XCTAssertNotEqual(k.neben, "common.done")
                XCTAssertTrue(k.haupt != nil || k.neben != nil)
            }
            for haelt in [false, true] { XCTAssertEqual(l.bild(haelt: haelt) == .steht, l == .steht, "\(l)") }
        }
        XCTAssertEqual(ErstesLicht.versucht.bild(haelt: false), .baut)
        XCTAssertEqual(ErstesLicht.nichtJetzt.bild(haelt: false), .fehler)
        XCTAssertEqual(ErstesLicht.nichtJetzt.bild(haelt: true), .hotel)
        XCTAssertEqual(ErstesLicht.wiederGetrennt.bild(haelt: true), .gesperrt)

        XCTAssertEqual(ErsterVersuch.titelKey("error.auth", netz: .wlan), "setup.done.auth")
        XCTAssertEqual(ErsterVersuch.titelKey("error.server.noanswer", netz: .wlan), "start.fail.noanswer")
        XCTAssertEqual(ErsterVersuch.titelKey("error.server.noanswer", netz: .keines), "schutz.keinNetz")
        XCTAssertEqual(ErsterVersuch.titelKey(nil, netz: .wlan), "start.fail.title")
        XCTAssertTrue(ErsterVersuch.liegtAmZugang("error.auth", netz: .wlan))
        XCTAssertFalse(ErsterVersuch.liegtAmZugang("error.server.noanswer", netz: .wlan))
        XCTAssertFalse(ErsterVersuch.liegtAmZugang("error.server.notfound", netz: .keines))
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            for key in ["auth", "stored", "over", "later", "background", "trying"] { XCTAssertNotEqual(T("setup.done." + key), "setup.done." + key, sprache) }
            XCTAssertFalse(T("setup.done.trying").contains("…"), sprache)
        }
    }

    /// Probiert der Auto-Schutz es weiter, bleibt der Grund stehen, bis der Tunnel steht oder jemand selbst neu beginnt.
    func testDerGrundWechseltNichtUnterDemFinger() {
        var v = ErsterVersuch()
        v.zustand(.aus, .verbindet)
        XCTAssertEqual(v.licht(.verbindet, .probiert), .versucht)
        v.zustand(.verbindet, .aus)
        v.fehler("error.auth")
        v.zustand(.aus, .verbindet)
        XCTAssertEqual(v.licht(.verbindet, .probiert), .nichtJetzt)
        XCTAssertEqual(v.grund, "error.auth")
        v.zustand(.verbindet, .verbunden)
        XCTAssertEqual(v.licht(.verbunden, .probiert), .steht)
    }

    /// „Zugang prüfen“ ändert das gespeicherte Zuhause und probiert es gleich mit den neuen Angaben.
    func testNachgebesserterZugangWirdGleichProbiert() async {
        let vpn = IOSVPN(wien), tunnel = await neuerTunnel(vpn)
        tunnel.fehlerMelden("error.auth")
        var neu = wien
        neu.serverAdresse = "neu.myfritz.net"
        let (art, versuch) = await TunnelBedienung.nachgebessert(neu, autoSchutz: nil, tunnel: tunnel)
        XCTAssertEqual(art, .probiert)
        await versuch?.value
        await ruhe()
        XCTAssertEqual(vpn.tunnelAdresse, "neu.myfritz.net")
        XCTAssertEqual(tunnel.laufendeID, wien.id)
        XCTAssertNil(tunnel.fehlerKey)
    }

    // MARK: E2

    func testWLANPruefungNenntDenVersuch() {
        XCTAssertNil(WLANAnsicht.status(.aus))
        XCTAssertNil(WLANAnsicht.status(.verbunden))
        XCTAssertNil(WLANAnsicht.status(.aus, fehlerKey: "error.server.noanswer", hatZuhause: false))
        XCTAssertNil(WLANAnsicht.status(.aus, fehlerKey: "error.net.none"))
        let baut = WLANAnsicht.status(.verbindet), fehler = WLANAnsicht.status(.aus, fehlerKey: "error.server.noanswer")
        XCTAssertEqual(baut?.key, "check.state.building")
        XCTAssertEqual(baut?.rot, false)
        XCTAssertEqual(fehler?.key, "start.fail.noanswer")
        XCTAssertEqual(fehler?.rot, true)
        XCTAssertEqual(WLANAnsicht.status(.aus, fehlerKey: "error.auth")?.key, "setup.done.auth")
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            XCTAssertNotEqual(T("check.state.building"), "check.state.building")
            XCTAssertTrue(WLANAnsicht.ersetztRat(T("check.advice.bank")))
            XCTAssertFalse(WLANAnsicht.ersetztRat(T("check.advice.portal")))
        }
    }

    // MARK: E3

    /// 16 Zeichen stehen auf allen drei Breiten und bei jeder Schriftgröße in einer Zeile, verdeckt ohne „…“.
    func testSchluesselPasstInEineZeile() {
        let geraete: [(HTPlatz, CGFloat)] = [(HTPlatz(klein: true, schmal: true), 320), (HTPlatz(klein: true), 375), (HTPlatz(), 390)]
        for (platz, breite) in geraete {
            let weite = EinrichtenAnsicht.wertBreite(platz, anteil: nil)
            XCTAssertLessThanOrEqual(weite, breite - 2 * HTStyle.Mass.rand - HTStyle.Mass.minZiel)
            for (gross, faktor) in [(false, 1), (false, 1.35), (true, 1)] as [(Bool, CGFloat)] {
                let rolle = HTRolle.zeile.schrift(platz, gross: gross, faktor: faktor).punkt
                let punkt = EinrichtenAnsicht.klartextPunkt(rolle, zeichen: 16, weite: weite)
                XCTAssertGreaterThanOrEqual(punkt, min(rolle, 17))
                XCTAssertLessThanOrEqual(EinrichtenAnsicht.festeBreite("Beispiel27Muster", punkt: punkt), weite + 0.5, "\(breite) \(gross)")
            }
            // Verdeckt, auch neben dem Wort (offene Tastatur).
            for platzImFeld in [weite, EinrichtenAnsicht.wertBreite(platz, anteil: 0.42)] {
                for zeichen in [16, 24] {
                    let punkt = EinrichtenAnsicht.punkteGroesse(28, zeichen: zeichen, weite: platzImFeld)
                    XCTAssertLessThan(HTMessung.breite(String(repeating: "•", count: zeichen), punkt: punkt, gewicht: .medium), platzImFeld)
                }
            }
        }
        XCTAssertTrue(EinrichtenAnsicht.schluesselGestapelt(eng: false, offen: false))
        XCTAssertTrue(EinrichtenAnsicht.schluesselGestapelt(eng: false, offen: true), "beim Aufdecken springt nichts")
        XCTAssertTrue(EinrichtenAnsicht.schluesselGestapelt(eng: true, offen: true))
    }

    // MARK: E4

    func testAntwortTastenSindTasten() {
        for key in ["lost.ask.yes", "lost.ask.no", "pause.end"] {
            let schmal = UIHostingController(rootView: Button(T(key)) {}.buttonStyle(HTAntwortKnopf(breit: false))).sizeThatFits(in: CGSize(width: 280, height: 400))
            XCTAssertGreaterThanOrEqual(schmal.height, 44)
            XCTAssertLessThan(schmal.width, 240)
            let breit = UIHostingController(rootView: Button(T(key)) {}.buttonStyle(HTAntwortKnopf())).sizeThatFits(in: CGSize(width: 136, height: 400))
            XCTAssertEqual(breit.width, 136, accuracy: 1)
        }
    }

    // MARK: Belegbilder

    /// Wechselt der Simulator beim Start das Netz, bleibt auf dem Bild, was der Schalter sagt.
    func testBelegbilderUebergehenDenNetzwechsel() {
        let werte = UserDefaults.standard, vorher = ["seedDemo", "demoZustand"].map { ($0, werte.object(forKey: $0)) }
        defer { vorher.forEach { werte.set($0.1, forKey: $0.0) } }
        werte.set(true, forKey: "seedDemo")
        werte.set("fehler", forKey: "demoZustand")
        let tunnel = TunnelController(eigenesVPN: IOSVPN(), wireGuard: { nil })
        XCTAssertEqual(tunnel.fehlerKey, "error.server.noanswer")
        tunnel.netzGewechselt()
        XCTAssertEqual(tunnel.fehlerKey, "error.server.noanswer")
    }

    // MARK: - Prüfung vom 28.12.

    // MARK: O1

    /// Während „Verbindet …“ nach Wien wird Hof gewählt: Was in Wien scheitert, steht nicht bei Hof.
    func testFehlerEinesLaufendenVersuchsBleibtBeiSeinemZuhause() async {
        let daten = neueDaten([wien, hof]), vpn = IOSVPN(wien), plus = PlusStore()
        vpn.setzen(.connecting)
        let tunnel = await neuerTunnel(vpn)
        XCTAssertEqual(tunnel.versuchID, wien.id)
        await TunnelBedienung.zielWaehlen(hof, daten: daten, tunnel: tunnel, plus: plus)
        vpn.setzen(.disconnected)
        await ruhe()
        tunnel.fehlerMelden("error.auth")
        XCTAssertNil(tunnel.fehlerKey)
        // Ein eigener Versuch dorthin sagt seinen Fehler, und zurück in Wien gilt auch dessen wieder.
        tunnel.fehlerMelden("error.auth", von: hof.id)
        XCTAssertEqual(tunnel.fehlerKey, "error.auth")
        await TunnelBedienung.zielWaehlen(wien, daten: daten, tunnel: tunnel, plus: plus)
        XCTAssertNil(tunnel.fehlerKey)
        tunnel.fehlerMelden("error.auth", von: wien.id)
        XCTAssertEqual(tunnel.fehlerKey, "error.auth")
    }

    // MARK: O2

    func testZugangPruefenOeffnetDieSeiteMitDemFehler() {
        for art in [TunnelArt.fritzIPSec, .ikev2] {
            XCTAssertEqual(EinrichtenAnsicht.pruefSeite("error.auth", art: art), .zugang)
            XCTAssertEqual(EinrichtenAnsicht.pruefSeite("error.server.notfound", art: art), .adresse)
            XCTAssertEqual(EinrichtenAnsicht.pruefSeite(nil, art: art), .zugang)
        }
        XCTAssertEqual(EinrichtenAnsicht.pruefSeite("error.server.notfound", art: .wireGuard), .gelesen)
    }

    // MARK: O3

    func testNachgeschriebenerZugangGiltAuchFuerDenStehendenTunnel() async {
        let vpn = IOSVPN(wien)
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        vpn.auto = true
        vpn.setzen(.connected, seit: Date(timeIntervalSinceNow: -300))
        let tunnel = await neuerTunnel(vpn)
        var neu = wien
        neu.serverAdresse = "neu.myfritz.net"
        vpn.lehntAb = true
        await TunnelBedienung.geaendert(neu, zugangNeu: true, autoSchutz: auto, tunnel: tunnel)
        XCTAssertEqual(vpn.tunnelAdresse, "a.myfritz.net")
        vpn.lehntAb = false
        await tunnel.abgleichen(neu, autoSchutz: auto)
        await ruhe()
        XCTAssertEqual(vpn.tunnelAdresse, "neu.myfritz.net")
        XCTAssertEqual(tunnel.zustand, .verbunden)
        XCTAssertNil(tunnel.zugangOffen)
        // Beim nächsten Öffnen ist nichts mehr zu tun: Der Tunnel bleibt.
        let starts = vpn.gestartet
        await tunnel.abgleichen(neu, autoSchutz: auto)
        XCTAssertEqual(vpn.gestartet, starts)
    }

    // MARK: O4

    /// iOS nimmt das Löschen nicht an: Das nächste Zuhause kommt trotzdem an dieselbe Stelle, die Pause bleibt.
    func testAbgelehntesLoeschenLaesstNichtDasAlteStehen() async throws {
        let ende = Date(timeIntervalSinceNow: 1_800)
        UserDefaults.standard.set(ende, forKey: AutoPause.speicherSchluessel)
        let daten = neueDaten([wien, hof]), vpn = IOSVPN(wien)
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        vpn.behaelt = true
        let tunnel = await neuerTunnel(vpn)
        await TunnelBedienung.loeschen(wien, daten: daten, tunnel: tunnel, autoSchutz: auto)
        await ruhe()
        XCTAssertEqual(KonfigName.id(aus: vpn.name), hof.id)
        XCTAssertEqual(tunnel.eingerichteteID, hof.id)
        XCTAssertFalse(vpn.auto)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertEqual(try XCTUnwrap(tunnel.pauseBis).timeIntervalSince(ende), 0, accuracy: 1)
        XCTAssertEqual(vpn.gestartet, 0)
        XCTAssertNil(tunnel.fehlerKey)
        // Nimmt iOS gar nichts an, sagt es der Fehler, und die Pause bleibt samt ihrem Ende.
        vpn.lehntAb = true
        await tunnel.ersetzen(durch: wien, autoSchutz: auto)
        XCTAssertNotNil(tunnel.fehlerKey)
        XCTAssertEqual(tunnel.eingerichteteID, hof.id)
        XCTAssertFalse(vpn.auto)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertEqual(try XCTUnwrap(tunnel.pauseBis).timeIntervalSince(ende), 0, accuracy: 1)
    }

    // MARK: P1

    /// iOS verbindet von selbst, bevor die App zurückgelesen hat. Nie steht der Name des vorigen Zuhauses da.
    func testSelbstVerbundenerTunnelBekommtNieDenAltenNamen() async {
        for eigenerPlatz in [true, false] {
            VerbindungsUhr.loeschen()
            let vorher = IOSVPN(wien), vpn = eigenerPlatz ? IOSVPN() : vorher
            // Eigener Platz: „Wien“ steht wie WireGuard in einer zweiten Einrichtung, bis „Hof“ sie ablöst.
            let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { eigenerPlatz && vpn.name == nil ? vorher : nil })
            await tunnel.laden()
            XCTAssertEqual(tunnel.eingerichteteID, wien.id)
            vpn.startetSelbst = true
            vpn.ladeDauer = 60
            var genannt: [UUID?] = []
            let beobachtet = tunnel.$laufendeID.sink { genannt.append($0) }
            let wechsel = await tunnel.uebernehmenWennFrei(hof, autoSchutz: auto)
            await ruhe()
            beobachtet.cancel()
            XCTAssertEqual(wechsel, .angenommen(pausiert: false))
            XCTAssertEqual(tunnel.eingerichteteID, hof.id)
            XCTAssertFalse(genannt.contains(wien.id), "eigener Platz: \(eigenerPlatz)")
            if eigenerPlatz {
                XCTAssertEqual(tunnel.zustand, .verbunden)
                XCTAssertEqual(tunnel.laufendeID, hof.id)
                XCTAssertEqual(VerbindungsUhr.laden().offen?.zuhauseID, hof.id, "auch nach einem Neustart")
            }
        }
    }

    /// In den iOS-Einstellungen gewechselt: Während die App liest, meldet iOS schon den neuen Tunnel.
    func testWechselInIOSBekommtBeimLesenNichtDenAltenNamen() async {
        let vpn = IOSVPN(), erstes = IOSVPN(wien), zweites = IOSVPN(hof)
        var gewaehlt = erstes
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { gewaehlt })
        await tunnel.laden()
        XCTAssertEqual(tunnel.eingerichteteID, wien.id)
        gewaehlt = zweites
        zweites.ladeDauer = 80
        let lesen = Task { await tunnel.laden() }
        try? await Task.sleep(nanoseconds: 20_000_000)
        zweites.setzen(.connected, seit: Date())
        await lesen.value
        await ruhe()
        XCTAssertEqual(tunnel.zustand, .verbunden)
        XCTAssertEqual(tunnel.laufendeID, hof.id)
    }

    // MARK: P2

    func testWahlWaehrendEinesVersuchsGibtIOSDasNeueZiel() async {
        UserDefaults.standard.set(true, forKey: "plus")
        let plus = PlusStore()
        let daten = neueDaten([wien, hof]), vpn = IOSVPN(wien)
        daten.autoSchutz = auto
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        vpn.auto = true
        vpn.setzen(.connecting)
        let tunnel = await neuerTunnel(vpn)
        XCTAssertEqual(tunnel.zustand, .verbindet)
        await TunnelBedienung.zielWaehlen(hof, daten: daten, tunnel: tunnel, plus: plus)
        await ruhe()
        XCTAssertEqual(KonfigName.id(aus: vpn.name), hof.id)
        XCTAssertEqual(tunnel.eingerichteteID, hof.id)
        XCTAssertTrue(vpn.auto)

        // Einen stehenden Tunnel kappt die Wahl weiterhin nicht.
        vpn.setzen(.connected, seit: Date())
        await ruhe()
        await TunnelBedienung.zielWaehlen(wien, daten: daten, tunnel: tunnel, plus: plus)
        XCTAssertEqual(vpn.status, .connected)
        XCTAssertEqual(KonfigName.id(aus: vpn.name), hof.id)
    }

    /// Versucht iOS noch ein anderes Zuhause, heißt es weder „startet gleich“ noch „versucht es weiter“; die Notbremse hält trotzdem an.
    func testStartetGleichNurZumGewaehltenZuhause() {
        let offen = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: false)
        func stand(_ gewaehlt: UUID, fehler: Bool = false) -> TunnelBedienung.AutoStand {
            TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: wien.id, regelnAktiv: true, pausiert: false, zustand: .aus,
                                      befund: offen, fehler: fehler, gewaehlt: gewaehlt)
        }
        XCTAssertEqual(stand(wien.id), .startetGleich)
        XCTAssertEqual(stand(wien.id, fehler: true), .versucht)
        for fehler in [false, true] {
            let anderes = stand(hof.id, fehler: fehler)
            XCTAssertEqual(anderes, .zuAnderem)
            XCTAssertNil(anderes.grundKey)
            XCTAssertTrue(Schutzlage.haelt(notbremse: true, nurHeimnetz: false, zustand: .aus, auto: anderes))
            XCTAssertFalse(StartLage(zustand: .aus, befund: offen, auto: anderes).startetVonSelbst)
        }
    }

    /// Das gewählte Zuhause gelöscht: Beim übrigen gelten seine Fehler wieder.
    func testNachDemLoeschenZaehltDerFehlerDesUebrigen() async {
        let daten = neueDaten([wien, hof]), vpn = IOSVPN(wien)
        vpn.setzen(.connecting)
        let tunnel = await neuerTunnel(vpn)
        await TunnelBedienung.zielWaehlen(hof, daten: daten, tunnel: tunnel, plus: PlusStore())
        vpn.setzen(.disconnected)
        await ruhe()
        await TunnelBedienung.loeschen(hof, daten: daten, tunnel: tunnel, autoSchutz: nil)
        XCTAssertEqual(daten.aktivesZuhause?.id, wien.id)
        tunnel.fehlerMelden("error.auth", von: wien.id)
        XCTAssertEqual(tunnel.fehlerKey, "error.auth")
    }

    // MARK: P3

    func testTrennenWaehrendDesNeubeginnsBleibtGetrennt() async {
        for pause in [10, 90, 170] as [UInt64] {
            aufraeumen()
            let vpn = IOSVPN(wien)
            vpn.regeln = AutoSchutzRegeln.regeln(auto)
            vpn.auto = true
            vpn.setzen(.connected, seit: Date(timeIntervalSinceNow: -300))
            let tunnel = await neuerTunnel(vpn)
            var neu = wien
            neu.serverAdresse = "neu.myfritz.net"
            tunnel.zugangMerken(wien.id)
            vpn.ladeDauer = 60
            let oeffnen = Task { await tunnel.abgleichen(neu, autoSchutz: auto) }
            try? await Task.sleep(nanoseconds: pause * 1_000_000)
            await tunnel.trennen()
            await oeffnen.value
            await ruhe()
            XCTAssertEqual(vpn.status, .disconnected, "\(pause)")
            XCTAssertEqual(tunnel.zustand, .aus, "\(pause)")
            XCTAssertTrue(tunnel.autoPausiert, "\(pause)")
        }
    }

    // MARK: Notbremse nach dem Löschen

    /// „Trennen“ nach dem Löschen des einzigen Zuhauses legte es bei iOS wieder an, mit Notbremse, und die App wusste nichts davon.
    func testTrennenLegtKeinGeloeschtesZuhauseWiederAn() async {
        var mitBremse = auto
        mitBremse.notbremse = true
        let daten = neueDaten([wien]), vpn = IOSVPN(wien)
        let tunnel = await neuerTunnel(vpn)
        await tunnel.uebernehmen(wien, autoSchutz: mitBremse)
        XCTAssertTrue(tunnel.notbremseAktiv)
        await TunnelBedienung.loeschen(wien, daten: daten, tunnel: tunnel, autoSchutz: mitBremse)
        await tunnel.trennen()
        XCTAssertNil(vpn.name)
        XCTAssertNil(tunnel.eingerichteteID)
        XCTAssertFalse(tunnel.notbremseAktiv)
    }

    // MARK: E1 und E3, größte Schrift

    func testGroessteSchriftZeigtWegUndWeitereZuhause() {
        let normal = HTPlatz(), klein = HTPlatz(klein: true), schmal = HTPlatz(klein: true, schmal: true)
        for platz in [normal, klein, schmal] { XCTAssertFalse(StartAnsicht.erklaertBescheid(platz, gross: true)) }
        XCTAssertTrue(StartAnsicht.erklaertBescheid(normal, gross: false))
        XCTAssertTrue(StartAnsicht.erklaertBescheid(klein, gross: false))
        XCTAssertLessThanOrEqual(ZuhauseAnsicht.blickHoehe(klein, gross: true), 72)
        XCTAssertEqual(ZuhauseAnsicht.blickHoehe(klein, gross: false), 112)
        // Der Zielwechsel steht an der Zeile, außer wo ein Tipp etwas anderes tut.
        XCTAssertTrue(ZuhauseAnsicht.zeigtWahl(nutzbar: true, trennen: false))
        XCTAssertFalse(ZuhauseAnsicht.zeigtWahl(nutzbar: false, trennen: false))
        XCTAssertFalse(ZuhauseAnsicht.zeigtWahl(nutzbar: true, trennen: true))
    }

    // MARK: E2

    func testLangerWLANNameStehtGanzUnterDerRoehre() {
        let wlan = "WIFIonICE-Gastzugang_Bibliothek-Nord", ziel = "Ferienwohnung Attersee Südufer"
        for (breite, punkt) in [(335, 15), (350, 15), (400, 15), (280, 13)] as [(CGFloat, CGFloat)] {
            let p = NamenPlan.von(telefon: "iPhone", ort: wlan, ziel: ziel, breite: breite, pfeil: 12, punkt: punkt)
            XCTAssertFalse(p.mitTelefon)
            XCTAssertEqual(p.ziel.joined(separator: " "), ziel, "\(breite)")
            if breite > 300 { XCTAssertEqual(p.ort, ["WIFIonICE-Gastzugang_", "Bibliothek-Nord"], "\(breite)") }
            let links = p.ort.map { NamenZeilen.breite($0, punkt) }.max() ?? 0, rechts = p.ziel.map { NamenZeilen.breite($0, punkt) }.max() ?? 0
            XCTAssertLessThanOrEqual(links + 12 + rechts + 12, breite, "\(breite)")
            let kurz = NamenPlan.von(telefon: "iPhone", ort: "Café Lindeneck", ziel: "FRITZ!Box Wien", breite: breite, pfeil: 12, punkt: punkt)
            XCTAssertTrue(kurz.mitTelefon)
            XCTAssertEqual(kurz.ort.joined(separator: " "), "Café Lindeneck")
        }
        XCTAssertEqual("Gast WIFIonICE-Gastzugang_Nord".unterRoehre.filter { $0 == "\u{200B}" }.count, 2, "auch mit Leerzeichen im Namen")
    }

    // MARK: E4 und E6

    func testRatUndKnopfPassenZusammen() {
        XCTAssertTrue(TunnelWippe.istAbkuerzung(vonSelbst: true, fehler: false))
        XCTAssertFalse(TunnelWippe.istAbkuerzung(vonSelbst: true, fehler: true))
        XCTAssertFalse(TunnelWippe.istAbkuerzung(vonSelbst: false, fehler: false))
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            for key in ["start.button.now", "homes.choose", "check.advice.notyet", "check.advice.router", "setup.pick.lead"] { XCTAssertNotEqual(T(key), key, sprache) }
            let bank = T("check.advice.bank"), bald = T("start.auto.soon")
            // Gescheitert: Ursache rot, darunter der Rat.
            let rot = WLANAnsicht.zeilen(status: (key: "start.fail.noanswer", rot: true), rat: bank, fehlerKey: "error.server.noanswer", startetVonSelbst: false)
            XCTAssertEqual(rot.kopf?.key, "start.fail.noanswer")
            XCTAssertEqual(rot.rat, T("check.advice.notyet") + " " + T("check.advice.router"))
            let kennwort = WLANAnsicht.zeilen(status: (key: "setup.done.auth", rot: true), rat: bank, fehlerKey: "error.auth", startetVonSelbst: false)
            XCTAssertEqual(kennwort.rat, T("check.advice.notyet"))
            // Startet gleich: Das steht da, und der Rat zur Bank wartet weiter auf den stehenden Tunnel.
            let gleich = WLANAnsicht.zeilen(status: nil, rat: bank, fehlerKey: nil, startetVonSelbst: true)
            XCTAssertEqual(gleich.kopf?.key, "start.auto.soon")
            XCTAssertEqual(gleich.rat, bank)
            XCTAssertNil(WLANAnsicht.zeilen(status: nil, rat: bald, fehlerKey: nil, startetVonSelbst: true).rat, "nicht zweimal")
            let ruhig = WLANAnsicht.zeilen(status: nil, rat: bank, fehlerKey: nil, startetVonSelbst: false)
            XCTAssertNil(ruhig.kopf)
            XCTAssertEqual(ruhig.rat, bank)
            // Knopf und Hinweis der Frage stehen in einer Zeile.
            XCTAssertLessThanOrEqual(HTMessung.breite(T("start.button.now"), punkt: 18, gewicht: .semibold), 335 - 32, sprache)
            XCTAssertLessThanOrEqual(HTMessung.breite(T("start.button.now"), punkt: 16, gewicht: .semibold), 280 - 16, sprache)
            XCTAssertLessThanOrEqual(HTMessung.breite(T("setup.pick.lead"), punkt: 15, gewicht: .regular), 335, sprache)
        }
    }
}
