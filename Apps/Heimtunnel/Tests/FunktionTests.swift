import XCTest
import NetworkExtension
@testable import Heimtunnel

/// Funktion FM1 bis FM3: Einrichten ohne Namensseite, Messwerte bei WireGuard, Kurzbefehle.
@MainActor
final class FunktionTests: XCTestCase {
    /// Statt iOS: merkt sich Name und Regeln, startet und beendet auf Zuruf.
    private final class IOSVPN: VPNKonfiguration {
        var name: String?
        var auto = false
        var regeln: [NEOnDemandRule] = []
        var gestartet = 0
        /// Antwort des Routers: Kommt keine, bleibt es beim Versuch.
        var antwortet = true
        /// „get“-Antwort der WireGuard-Erweiterung; nil wie beim iOS-eigenen VPN.
        var laufzeit: String?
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

        init(_ home: HomeTunnel?) { name = home.map { KonfigName.text(fuer: $0) } }

        func setzen(_ neu: NEVPNStatus, seit neuSeit: Date? = nil) {
            status = neu
            seit = neuSeit
            NotificationCenter.default.post(name: .NEVPNStatusDidChange, object: nil)
        }

        func starten() throws {
            gestartet += 1
            guard status == .disconnected else { return }
            if antwortet { setzen(.connected, seit: Date()) } else { setzen(.connecting) }
        }

        func beenden() { setzen(.disconnected) }

        func vonIOSLaden() async throws {
            isEnabled = name != nil
            isOnDemandEnabled = auto
            onDemandRules = regeln
            localizedDescription = name
            protocolConfiguration = NEVPNProtocolIPSec()
        }

        func anIOSGeben() async throws {
            auto = isOnDemandEnabled
            regeln = onDemandRules ?? []
            name = localizedDescription
        }

        func ausIOSEntfernen() async throws { name = nil }

        func laufzeitText() async -> String? { status == .connected ? laufzeit : nil }
    }

    private let wien = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")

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
        TunnelBedienung.vonHandGestartet = false
        for key in [AutoPause.speicherSchluessel, TunnelController.zugangSchluessel, AppLanguageChoice.storageKey, "plus"] { UserDefaults.standard.removeObject(forKey: key) }
    }

    private func neueDaten(_ homes: [HomeTunnel]) -> AppDaten {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        for home in homes { daten.aufnehmen(home) }
        daten.aktiveID = homes.first?.id
        return daten
    }

    private func ruhe() async { try? await Task.sleep(nanoseconds: 200_000_000) }

    // MARK: FM1

    func testNeuesZuhauseFragtNichtNachDemNamen() {
        XCTAssertEqual(EinrichtenAnsicht.naechste(.anleitung, bearbeiten: false), .adresse)
        XCTAssertEqual(EinrichtenAnsicht.naechste(.adresse, bearbeiten: false), .zugang)
        XCTAssertNil(EinrichtenAnsicht.naechste(.zugang, bearbeiten: false), "danach wird angelegt")
        // Beim Bearbeiten steht der Name weiter da.
        XCTAssertEqual(EinrichtenAnsicht.naechste(.zugang, bearbeiten: true), .name)
        XCTAssertNil(EinrichtenAnsicht.naechste(.name, bearbeiten: true))
    }

    func testVorgeschlagenerNameIstNieDoppelt() {
        XCTAssertEqual(EinrichtenAnsicht.namensVorschlag(.fritzIPSec), "FRITZ!Box")
        XCTAssertEqual(EinrichtenAnsicht.namensVorschlag(.fritzIPSec, vorhanden: ["Wien"]), "FRITZ!Box")
        XCTAssertEqual(EinrichtenAnsicht.namensVorschlag(.fritzIPSec, vorhanden: ["fritz!box "]), "FRITZ!Box 2")
        XCTAssertEqual(EinrichtenAnsicht.namensVorschlag(.fritzIPSec, vorhanden: ["FRITZ!Box", "FRITZ!Box 2"]), "FRITZ!Box 3")
        XCTAssertEqual(EinrichtenAnsicht.namensVorschlag(.ikev2, vorhanden: [T("route.home")]), T("route.home") + " 2")
    }

    // MARK: FM2

    func testWireGuardZeigtMengeUndHandschlag() async throws {
        let vpn = IOSVPN(wien)
        vpn.setzen(.connected, seit: Date(timeIntervalSinceNow: -600))
        vpn.laufzeit = "public_key=abc\nrx_bytes=2000000\ntx_bytes=300000\nlast_handshake_time_sec=1700000000\npublic_key=def\nrx_bytes=1000000\ntx_bytes=0\n"
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        await ruhe()
        XCTAssertNil(tunnel.messwerte, "vor der ersten Antwort steht nichts da")
        await tunnel.messwerteLesen()
        XCTAssertEqual(tunnel.messwerte, WireGuardStand(handschlag: Date(timeIntervalSince1970: 1_700_000_000), empfangen: 3_000_000, gesendet: 300_000))
        XCTAssertTrue(tunnel.misst)
        let zeilen = StartAnsicht.messZeilen(tunnel.messwerte)
        XCTAssertEqual(zeilen.count, 2)
        XCTAssertTrue(try XCTUnwrap(zeilen.first).contains("3") && zeilen[0].contains("300"), zeilen[0])
        // Ohne Handschlag behauptet die Seite keinen.
        XCTAssertEqual(StartAnsicht.messZeilen(WireGuardStand("rx_bytes=0\ntx_bytes=148\nlast_handshake_time_sec=0\n")).count, 1)
        // Antwortet die Erweiterung nicht mehr, bleibt kein alter Wert stehen.
        vpn.laufzeit = ""
        await tunnel.messwerteLesen()
        XCTAssertNil(tunnel.messwerte)
        vpn.laufzeit = "rx_bytes=1\ntx_bytes=1\n"
        await tunnel.messwerteLesen()
        XCTAssertNotNil(tunnel.messwerte)
        vpn.setzen(.disconnected)
        await ruhe()
        XCTAssertNil(tunnel.messwerte, "ohne Tunnel keine Werte")
        XCTAssertFalse(tunnel.misst)
    }

    func testIPSecZeigtKeineMesswerte() async {
        let vpn = IOSVPN(wien)
        vpn.setzen(.connected, seit: Date())
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        await ruhe()
        await tunnel.messwerteLesen()
        XCTAssertEqual(tunnel.zustand, .verbunden)
        XCTAssertNil(tunnel.messwerte)
        XCTAssertFalse(tunnel.misst)
        XCTAssertTrue(StartAnsicht.messZeilen(tunnel.messwerte).isEmpty)
    }

    // MARK: FM3

    func testKurzbefehlVerbindetUndTrennt() async {
        let vpn = IOSVPN(wien), daten = neueDaten([wien]), plus = PlusStore()
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        // Die App lag zu: Der Kurzbefehl liest den Stand selbst.
        let an = await Kurzbefehl.verbinden(daten: daten, tunnel: tunnel, plus: plus, frist: 3, vorne: { false })
        XCTAssertEqual(an, .steht("Wien"))
        XCTAssertEqual(vpn.gestartet, 1)
        XCTAssertTrue(tunnel.imHintergrund, "was danach endet, hat die App nicht gesehen")
        XCTAssertNotNil(tunnel.beiVerbindungsende, "das Tagebuch hängt auch ohne Fenster am Tunnel")
        let nochmal = await Kurzbefehl.verbinden(daten: daten, tunnel: tunnel, plus: plus, frist: 3, vorne: { true })
        XCTAssertEqual(nochmal, .standSchon("Wien"))
        XCTAssertEqual(vpn.gestartet, 1, "ein stehender Tunnel beginnt nicht neu")
        XCTAssertFalse(tunnel.imHintergrund)
        let aus = await Kurzbefehl.trennen(daten: daten, tunnel: tunnel, plus: plus, vorne: { true })
        XCTAssertEqual(aus, .getrennt(pausiert: false))
        XCTAssertEqual(vpn.iosZustand, .disconnected)
        let leer = await Kurzbefehl.trennen(daten: daten, tunnel: tunnel, plus: plus, vorne: { true })
        XCTAssertEqual(leer, .keinTunnel)
    }

    func testKurzbefehlTrennenPausiertDenAutoSchutz() async {
        let vpn = IOSVPN(wien), daten = neueDaten([wien])
        vpn.auto = true
        vpn.regeln = AutoSchutzRegeln.regeln(AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"]))
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        // Läuft nichts, bleibt der Auto-Schutz an.
        let leer = await Kurzbefehl.trennen(daten: daten, tunnel: tunnel, plus: PlusStore(), vorne: { true })
        XCTAssertEqual(leer, .keinTunnel)
        XCTAssertTrue(vpn.auto)
        vpn.setzen(.connected, seit: Date())
        await ruhe()
        let aus = await Kurzbefehl.trennen(daten: daten, tunnel: tunnel, plus: PlusStore(), vorne: { true })
        XCTAssertEqual(aus, .getrennt(pausiert: true))
        XCTAssertFalse(vpn.auto)
        XCTAssertTrue(tunnel.autoPausiert)
    }

    func testKurzbefehlSagtNurWasStimmt() async {
        // Kein Zuhause und keines bei iOS: kein Start, ein Satz, was zu tun ist.
        let leer = IOSVPN(nil)
        let ohne = await Kurzbefehl.verbinden(daten: neueDaten([]), tunnel: TunnelController(eigenesVPN: leer, wireGuard: { nil }), plus: PlusStore(), vorne: { true })
        XCTAssertEqual(ohne, .fehler("intent.error.nohome"))
        let unerlaubt = await Kurzbefehl.verbinden(daten: neueDaten([wien]), tunnel: TunnelController(eigenesVPN: leer, wireGuard: { nil }), plus: PlusStore(), vorne: { true })
        XCTAssertEqual(unerlaubt, .fehler("intent.error.open"))
        XCTAssertEqual(leer.gestartet, 0)
        // Der Router antwortet nicht: kein „steht“.
        let stumm = IOSVPN(wien)
        stumm.antwortet = false
        let warte = await Kurzbefehl.verbinden(daten: neueDaten([wien]), tunnel: TunnelController(eigenesVPN: stumm, wireGuard: { nil }), plus: PlusStore(), frist: 0.6, vorne: { true })
        XCTAssertEqual(warte, .verbindet("Wien"))
        XCTAssertTrue(ohne.istFehler && unerlaubt.istFehler)
        XCTAssertFalse(warte.istFehler)
        for e in [Kurzbefehl.Ergebnis.steht("Wien"), .standSchon("Wien"), warte] { XCTAssertTrue(e.text.contains("Wien")) }
        for e in [ohne, unerlaubt, .getrennt(pausiert: true), .getrennt(pausiert: false), .keinTunnel, .fehler("intent.error.stop")] { XCTAssertFalse(e.text.hasPrefix("intent."), e.text) }
    }
}
