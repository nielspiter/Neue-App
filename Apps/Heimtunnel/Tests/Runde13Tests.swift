import XCTest
import NetworkExtension
import UserNotifications
@testable import Heimtunnel

/// Runde 12 der Funktionsprüfung (M1 bis M6).
@MainActor
final class Runde13Tests: XCTestCase {
    /// Statt iOS: ein Platz für die Einstellungen und ein Tunnel, der dorthin führt, was beim Start eingestellt war. Überschreiben lässt ihn stehen.
    private final class StehendesVPN: VPNKonfiguration {
        var an = true
        var auto = false
        var regeln: [NEOnDemandRule] = []
        var name: String?
        var lehntAb = false
        var gestartet = 0
        var beendet = 0
        private(set) var fuehrtZu: UUID?
        private(set) var status = NEVPNStatus.disconnected
        private(set) var seit: Date?
        private static var naechster = Date(timeIntervalSinceNow: -100_000)

        var isEnabled = false
        var isOnDemandEnabled = false
        var onDemandRules: [NEOnDemandRule]?
        var protocolConfiguration: NEVPNProtocol?
        var localizedDescription: String?
        var connection: NEVPNConnection { NEVPNManager.shared().connection }
        var iosZustand: NEVPNStatus { status }
        var iosSeit: Date? { seit }

        init(_ home: HomeTunnel? = nil) { name = home.map { KonfigName.text(fuer: $0) } }

        /// Jeder Tunnel beginnt zu einer anderen Zeit, auch wenn der Test nur Sekunden dauert.
        func aufbauen(seit fest: Date? = nil) {
            Self.naechster += 100
            status = .connected
            seit = fest ?? Self.naechster
            fuehrtZu = KonfigName.id(aus: name)
            melden()
        }

        func abreissen() {
            status = .disconnected
            seit = nil
            fuehrtZu = nil
            melden()
        }

        private func melden() { NotificationCenter.default.post(name: .NEVPNStatusDidChange, object: nil) }

        func starten() throws {
            gestartet += 1
            // Wie iOS: Steht schon einer, ändert ein Start nichts.
            if status != .connected { aufbauen() }
        }

        func beenden() {
            beendet += 1
            abreissen()
        }

        func vonIOSLaden() async throws {
            try? await Task.sleep(nanoseconds: 5_000_000)
            isEnabled = an
            isOnDemandEnabled = auto
            onDemandRules = regeln
            localizedDescription = name
            protocolConfiguration = NEVPNProtocolIPSec()
        }

        func anIOSGeben() async throws {
            try? await Task.sleep(nanoseconds: 5_000_000)
            if lehntAb { throw NSError(domain: Fehlertexte.vpnDomain, code: 5, userInfo: [NSLocalizedDescriptionKey: "permission denied"]) }
            an = isEnabled
            auto = isOnDemandEnabled
            regeln = onDemandRules ?? []
            name = localizedDescription
        }

        func ausIOSEntfernen() async throws {
            an = false
            auto = false
            regeln = []
            name = nil
        }
    }

    private let wien = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
    private let eltern = HomeTunnel(name: "Eltern", art: .ikev2, serverAdresse: "b.example.org", konto: "y", gruppe: "")
    private let auto = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"])

    override func setUp() {
        super.setUp()
        VerbindungsProtokoll.testAblage = [:]
        VerbindungsUhr.loeschen()
        UserDefaults.standard.removeObject(forKey: AutoPause.speicherSchluessel)
        AnmeldeAusnahme.loeschen()
    }

    override func tearDown() {
        VerbindungsProtokoll.testAblage = nil
        VerbindungsUhr.loeschen()
        UserDefaults.standard.removeObject(forKey: AppLanguageChoice.storageKey)
        super.tearDown()
    }

    private func neueDaten(_ homes: [HomeTunnel]) -> AppDaten {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        for home in homes { daten.aufnehmen(home) }
        daten.aktiveID = homes.first?.id
        return daten
    }

    private func ruhe() async { try? await Task.sleep(nanoseconds: 200_000_000) }

    /// Der Kern von M1: Was die App nennt, ist das Ziel des Tunnels, der gerade läuft.
    private func stimmt(_ daten: AppDaten, _ tunnel: TunnelController, _ vpn: StehendesVPN, _ wo: String) async {
        await ruhe()
        XCTAssertEqual(tunnel.zustand == .verbunden, vpn.status == .connected, wo)
        XCTAssertEqual(tunnel.laufendeID, vpn.fuehrtZu, wo)
        if vpn.fuehrtZu != nil { XCTAssertEqual(TunnelBedienung.ziel(daten: daten, tunnel: tunnel)?.id, vpn.fuehrtZu, wo) }
    }

    /// „Wien“ ist bei iOS eingerichtet, und der Tunnel dorthin steht.
    private func wienSteht() async -> (AppDaten, TunnelController, StehendesVPN) {
        let daten = neueDaten([wien]), vpn = StehendesVPN(wien)
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        vpn.aufbauen()
        await stimmt(daten, tunnel, vpn, "Wien steht")
        XCTAssertEqual(tunnel.laufendeID, wien.id)
        return (daten, tunnel, vpn)
    }

    private func anlegen(_ home: HomeTunnel, _ daten: AppDaten, _ tunnel: TunnelController,
                         _ e: AutoSchutzEinstellungen?) async -> (TunnelBedienung.Angelegt, Task<Void, Never>?) {
        let neu = await TunnelBedienung.neuesZuhause(daten: daten, tunnel: tunnel, autoSchutz: e) {
            daten.aufnehmen(home)
            return home
        }
        XCTAssertEqual(neu.home.id, home.id)
        return (neu.art, neu.versuch)
    }

    // MARK: M1

    func testNeuesZuhauseLaesstDenLaufendenTunnelInRuhe() async {
        let (daten, tunnel, vpn) = await wienSteht()
        let (art, versuch) = await anlegen(eltern, daten, tunnel, auto)
        XCTAssertEqual(art, .gespeichert)
        XCTAssertNil(versuch)
        XCTAssertEqual(KonfigName.id(aus: vpn.name), wien.id, "iOS behält Wien")
        XCTAssertEqual(tunnel.eingerichteteID, wien.id)
        XCTAssertEqual(daten.aktivesZuhause?.id, wien.id)
        XCTAssertEqual(daten.zuhause.map(\.id), [wien.id, eltern.id])
        XCTAssertEqual(vpn.beendet, 0)
        await stimmt(daten, tunnel, vpn, "angelegt")

        // Nur wählen kappt nichts und behauptet nichts.
        daten.aktiveID = eltern.id
        await stimmt(daten, tunnel, vpn, "gewählt")
        XCTAssertEqual(tunnel.laufendeID, wien.id)

        // Erst „Nach Hause tunneln“ wechselt, und dann wirklich.
        await TunnelBedienung.verbinden(eltern, autoSchutz: nil, tunnel: tunnel)
        await stimmt(daten, tunnel, vpn, "gewechselt")
        XCTAssertEqual(vpn.fuehrtZu, eltern.id)
        XCTAssertEqual(vpn.beendet, 1)
    }

    /// Lehnt iOS den Wechsel ab, bleibt der alte Tunnel, und die App nennt ihn.
    func testAbgelehnterWechselBleibtBeimAlten() async {
        let (daten, tunnel, vpn) = await wienSteht()
        daten.aufnehmen(eltern)
        vpn.lehntAb = true
        await TunnelBedienung.verbinden(eltern, autoSchutz: nil, tunnel: tunnel)
        await stimmt(daten, tunnel, vpn, "abgelehnt")
        XCTAssertEqual(tunnel.laufendeID, wien.id)
        XCTAssertEqual(tunnel.eingerichteteID, wien.id)
    }

    /// Eine frühere Fassung hat die Einstellungen unter dem stehenden Tunnel ausgetauscht. Nach dem Neustart zählt, wohin er begann.
    func testNeustartKenntDasZielDesStehendenTunnels() async {
        let beginn = Date(timeIntervalSinceNow: -3_600)
        var uhr = VerbindungsUhr()
        _ = uhr.verbunden(seit: beginn, zuhauseID: wien.id)
        uhr.sichern()
        let daten = neueDaten([eltern, wien]), vpn = StehendesVPN(wien)
        vpn.aufbauen(seit: beginn)
        vpn.name = KonfigName.text(fuer: eltern)
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        await stimmt(daten, tunnel, vpn, "Neustart")
        XCTAssertEqual(tunnel.eingerichteteID, eltern.id, "danach zu gehen, nennte das falsche")
        XCTAssertEqual(tunnel.laufendeID, wien.id)
        await TunnelBedienung.verbinden(eltern, autoSchutz: nil, tunnel: tunnel)
        await stimmt(daten, tunnel, vpn, "neu verbunden")
        XCTAssertEqual(vpn.fuehrtZu, eltern.id)
        // Das Zuhause des laufenden Tunnels gibt es nicht mehr: Kein anderes steht dafür da.
        XCTAssertNil(TunnelBedienung.laufendesZiel([wien], gewaehlt: wien, eingerichtet: eltern.id, zustand: .verbunden))
    }

    /// In den iOS-Einstellungen auf ein anderes Homevia-VPN gewechselt und dort verbunden.
    func testWechselInDenEinstellungenVonIOS() async {
        let daten = neueDaten([wien, eltern]), vpn = StehendesVPN(wien), zweites = StehendesVPN(eltern)
        var gewaehlt: StehendesVPN?
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { gewaehlt })
        await tunnel.laden()
        vpn.aufbauen()
        await stimmt(daten, tunnel, vpn, "Wien")
        gewaehlt = zweites
        vpn.abreissen()
        zweites.aufbauen()
        await tunnel.laden()
        await stimmt(daten, tunnel, zweites, "Eltern")
        XCTAssertEqual(tunnel.laufendeID, eltern.id)
        XCTAssertEqual(daten.aktivesZuhause?.id, wien.id)
    }

    func testLoeschenDesLaufendenZuhausesBeendetDenTunnel() async {
        let (daten, tunnel, vpn) = await wienSteht()
        daten.aufnehmen(eltern)
        await TunnelBedienung.loeschen(wien, daten: daten, tunnel: tunnel, plus: PlusStore())
        await ruhe()
        XCTAssertGreaterThan(vpn.beendet, 0)
        XCTAssertNil(tunnel.laufendeID)
        XCTAssertNotEqual(tunnel.zustand, .verbunden)
        XCTAssertNotEqual(vpn.fuehrtZu, wien.id)
    }

    /// Ein neuer Name stört den Tunnel nicht, ein neuer Zugang beginnt ihn neu. Eine Pause bleibt dabei eine.
    func testBearbeitenDesLaufendenZuhauses() async {
        let (daten, tunnel, vpn) = await wienSteht()
        var neu = wien
        neu.name = "Wien 2"
        await TunnelBedienung.geaendert(neu, zugangNeu: false, autoSchutz: nil, tunnel: tunnel)
        XCTAssertEqual(vpn.beendet, 0)
        await stimmt(daten, tunnel, vpn, "Name")
        await TunnelBedienung.geaendert(neu, zugangNeu: true, autoSchutz: nil, tunnel: tunnel)
        XCTAssertEqual(vpn.beendet, 1)
        XCTAssertEqual(vpn.gestartet, 1)
        await stimmt(daten, tunnel, vpn, "Zugang")

        vpn.auto = false
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        await tunnel.laden()
        XCTAssertTrue(tunnel.autoPausiert)
        await TunnelBedienung.geaendert(neu, zugangNeu: true, autoSchutz: auto, tunnel: tunnel)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertFalse(vpn.auto)

        let alt = EinrichtungsEingabe(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", kennwort: "k", gruppe: "x", geheimnis: "g")
        var e = alt
        e.name = "Anders"
        e.gruppe = ""
        XCTAssertFalse(e.andererZugang(als: alt), "leer heißt: wie das Konto")
        for aendern in [{ $0.serverAdresse = "c.myfritz.net" }, { $0.konto = "z" }, { $0.kennwort = "n" }, { $0.geheimnis = "h" }] as [(inout EinrichtungsEingabe) -> Void] {
            var f = alt
            aendern(&f)
            XCTAssertTrue(f.andererZugang(als: alt))
        }
    }

    // MARK: Die erste Verbindung

    func testErsteVerbindungVonSelbst() async {
        let daten = neueDaten([]), vpn = StehendesVPN()
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        // „Nicht erlauben“: kein Versuch, das Zuhause bleibt.
        vpn.lehntAb = true
        let (nein, keiner) = await anlegen(wien, daten, tunnel, nil)
        XCTAssertEqual(nein, .abgelehnt)
        XCTAssertNil(keiner)
        XCTAssertEqual(vpn.gestartet, 0)
        XCTAssertEqual(daten.aktivesZuhause?.id, wien.id)
        XCTAssertEqual(tunnel.fehlerKey, "error.config.denied")
        // Erlaubt: genau ein Versuch, und erst was iOS meldet, zählt.
        vpn.lehntAb = false
        daten.entfernen(wien)
        let (ja, versuch) = await anlegen(eltern, daten, tunnel, nil)
        XCTAssertEqual(ja, .probiert)
        await versuch?.value
        XCTAssertEqual(vpn.gestartet, 1)
        await stimmt(daten, tunnel, vpn, "erste Verbindung")
        XCTAssertEqual(tunnel.laufendeID, eltern.id)
        XCTAssertEqual(ErsterVersuch().licht(tunnel.zustand, ja), .steht)
    }

    // MARK: M2

    func testAbschlussSeiteNenntDenGrund() {
        let netze: [NetzArt?] = [.wlan, .mobilfunk, .kabel, .keines, nil]
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            let wlanSatz = T("setup.done.notyet")
            for netz in netze {
                XCTAssertEqual(ErsterVersuch.warum("error.auth", netz: netz, wireGuard: false, haelt: false), T("error.auth"))
                for grund in [nil, "error.auth", "error.net.none", "error.server.noanswer", "error.server.notfound", "error.negotiation"] as [String?] {
                    for wireGuard in [false, true] {
                        let satz = ErsterVersuch.warum(grund, netz: netz, wireGuard: wireGuard, haelt: false)
                        XCTAssertEqual(satz == wlanSatz, grund == "error.server.noanswer" && netz == .wlan, "\(sprache) \(grund ?? "-")")
                        XCTAssertFalse(satz.contains("setup.") || satz.contains("error.") || satz.contains("start.fail"), satz)
                        XCTAssertTrue(ErsterVersuch.warum(grund, netz: netz, wireGuard: wireGuard, haelt: true).hasSuffix(T("setup.done.brake")))
                    }
                }
            }
            for key in ["saved", "paused", "nonet", "brake", "ended"] { XCTAssertNotEqual(T("setup.done." + key), "setup.done." + key) }
        }
    }

    /// Der Rat schickt in ein anderes Netz: Ein falsches Kennwort ist dort immer noch falsch.
    func testFalschesKennwortBleibtNachDemNetzwechsel() {
        let tunnel = TunnelController(eigenesVPN: StehendesVPN(), wireGuard: { nil })
        tunnel.zustandSetzen(.aus)
        tunnel.fehlerMelden("error.auth")
        tunnel.netzGewechselt()
        XCTAssertEqual(tunnel.fehlerKey, "error.auth")
    }

    // MARK: M3

    func testNeuesZuhauseBeendetDiePauseNicht() async {
        let daten = neueDaten([wien]), vpn = StehendesVPN(wien)
        vpn.auto = true
        vpn.regeln = AutoSchutzRegeln.regeln(auto)
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        await tunnel.trennen()
        XCTAssertTrue(tunnel.autoPausiert)
        let (art, versuch) = await anlegen(eltern, daten, tunnel, auto)
        XCTAssertEqual(art, .pausiert)
        XCTAssertNil(versuch)
        XCTAssertEqual(vpn.gestartet, 0)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertFalse(vpn.auto)
        XCTAssertFalse(vpn.regeln.isEmpty)
        XCTAssertEqual(tunnel.eingerichteteID, eltern.id)
        XCTAssertEqual(ErsterVersuch().licht(tunnel.zustand, art), .pausiert)
    }

    // MARK: M4

    func testWiederGetrenntIstNichtNieZustandeGekommen() {
        var v = ErsterVersuch()
        v.zustand(.aus, .aus)
        XCTAssertEqual(v.licht(.aus, .probiert), .versucht)
        v.zustand(.aus, .verbindet)
        XCTAssertEqual(v.licht(.verbindet, .probiert), .versucht)
        v.zustand(.verbindet, .verbunden)
        XCTAssertEqual(v.licht(.verbunden, .probiert), .steht)
        v.zustand(.verbunden, .aus)
        v.fehler("error.server.noanswer")
        XCTAssertEqual(v.licht(.aus, .probiert), .wiederGetrennt)
        XCTAssertEqual(v.licht(.aus, .probiert).satzKey, "setup.done.ended")
        // Nie gestanden: Dann stimmt der andere Satz.
        var nie = ErsterVersuch()
        nie.zustand(.aus, .verbindet)
        nie.zustand(.verbindet, .aus)
        nie.fehler("error.auth")
        nie.fehler(nil)
        XCTAssertEqual(nie.licht(.aus, .probiert), .nichtJetzt)
        XCTAssertEqual(nie.grund, "error.auth", "bleibt stehen, auch wenn „Unterwegs“ ihn vergisst")
        XCTAssertEqual(nie.licht(.verbunden, .gespeichert), .nurEingerichtet)
    }

    // MARK: M5, M6

    private final class Zentrale: Mitteilungszentrale {
        var erlaubt = true
        var nimmtAn = true
        var liste: [UNNotificationRequest] = []
        func erlaubnisFragen() async -> Bool { erlaubt }
        func anlegen(_ r: UNNotificationRequest) async throws {
            if !nimmtAn { throw NSError(domain: UNErrorDomain, code: 1) }
            liste.append(r)
        }
        func offene() async -> [UNNotificationRequest] { liste }
    }

    func testErinnerungNenntDenRichtigenGrund() async {
        let z = Zentrale()
        z.erlaubt = false
        let verboten = await HeimErinnerung.planen(zentrale: z)
        XCTAssertEqual(verboten, .nichtErlaubt)
        XCTAssertEqual(verboten.hinweisKey, "lost.blocked")
        z.erlaubt = true
        z.nimmtAn = false
        let abgelehnt = await HeimErinnerung.planen(zentrale: z)
        XCTAssertEqual(abgelehnt, .nichtAngenommen)
        XCTAssertNotEqual(abgelehnt.hinweisKey, "lost.blocked")
        z.nimmtAn = true
        let gut = await HeimErinnerung.planen(zentrale: z)
        guard case .geplant(let zeit) = gut else { return XCTFail("\(gut)") }
        XCTAssertGreaterThan(zeit, Date())
        XCTAssertNil(gut.hinweisKey)
        XCTAssertEqual(z.liste.count, 1)
    }

    func testErinnerungNurOhneZuhause() {
        XCTAssertTrue(HeimErinnerung.wirdAngeboten(vorhanden: 0, bearbeitet: false))
        XCTAssertFalse(HeimErinnerung.wirdAngeboten(vorhanden: 1, bearbeitet: false))
        XCTAssertFalse(HeimErinnerung.wirdAngeboten(vorhanden: 0, bearbeitet: true))
    }

    // MARK: Datenschutz-Dateien

    /// Jedes Bündel mit eigenem Programm meldet, was dieses benutzt: die App ihre Einstellungen, die Erweiterung, was die Go-Laufzeit braucht.
    func testDatenschutzDateienLiegenBei() throws {
        func gruende(_ b: Bundle) throws -> [String: [String]] {
            let url = try XCTUnwrap(b.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"), b.bundlePath)
            let inhalt = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any]
            let arten = try XCTUnwrap(inhalt?["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
            return Dictionary(uniqueKeysWithValues: arten.compactMap { a in
                (a["NSPrivacyAccessedAPIType"] as? String).map { ($0, a["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []) }
            })
        }
        XCTAssertEqual(try gruende(.main), ["NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1", "1C8F.1"]])
        let ordner = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
        let tunnel = try XCTUnwrap(try FileManager.default.contentsOfDirectory(at: ordner, includingPropertiesForKeys: nil)
            .first { $0.pathExtension == "appex" }.flatMap { Bundle(url: $0) })
        XCTAssertEqual(try gruende(tunnel), ["NSPrivacyAccessedAPICategoryFileTimestamp": ["C617.1"],
                                             "NSPrivacyAccessedAPICategorySystemBootTime": ["35F9.1"]])
    }
}
