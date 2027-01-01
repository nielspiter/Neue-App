import XCTest
import NetworkExtension
import SwiftUI
@testable import Heimtunnel

/// Runde 10 der Funktionsprüfung (K1 bis K5) und die Design-Punkte dazu.
@MainActor
final class Runde11Tests: XCTestCase {
    /// Statt iOS: behält, was gespeichert ist, getrennt von dem, was die App gerade eingetragen hat. Lehnt auf Wunsch ab.
    private final class FalschesVPN: VPNKonfiguration {
        struct Stand {
            var an = true
            var auto = false
            var regeln: [NEOnDemandRule] = []
            var bremse = false
            var name: String?
        }

        var ios = Stand()
        var lehntAb = 0
        var laedtNicht = false
        /// iOS nimmt die Notbremse scheinbar an, behält sie aber nicht.
        var vergisstBremse = false
        var wireGuard = false
        private(set) var gesichert = 0
        private(set) var meisteZugleich = 0
        private var zugleich = 0

        var isEnabled = false
        var isOnDemandEnabled = false
        var onDemandRules: [NEOnDemandRule]?
        var protocolConfiguration: NEVPNProtocol?
        var localizedDescription: String?
        var connection: NEVPNConnection { NEVPNManager.shared().connection }

        private func warten() async {
            zugleich += 1
            meisteZugleich = max(meisteZugleich, zugleich)
            try? await Task.sleep(nanoseconds: 20_000_000)
            zugleich -= 1
        }

        func vonIOSLaden() async throws {
            await warten()
            if laedtNicht { throw NSError(domain: Fehlertexte.vpnDomain, code: 5) }
            isEnabled = ios.an
            isOnDemandEnabled = ios.auto
            onDemandRules = ios.regeln
            localizedDescription = ios.name
            let p: NEVPNProtocol = wireGuard ? NETunnelProviderProtocol() : NEVPNProtocolIPSec()
            p.includeAllNetworks = ios.bremse
            protocolConfiguration = p
        }

        func anIOSGeben() async throws {
            let neu = Stand(an: isEnabled, auto: isOnDemandEnabled, regeln: onDemandRules ?? [],
                            bremse: !vergisstBremse && protocolConfiguration?.includeAllNetworks == true, name: localizedDescription)
            await warten()
            if lehntAb > 0 {
                lehntAb -= 1
                throw NSError(domain: Fehlertexte.vpnDomain, code: 5)
            }
            gesichert += 1
            ios = neu
        }

        func ausIOSEntfernen() async throws { ios = Stand(an: false) }
    }

    private let home = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
    private let an = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"])

    override func setUp() {
        super.setUp()
        VerbindungsProtokoll.testAblage = [:]
        UserDefaults.standard.removeObject(forKey: AutoPause.speicherSchluessel)
        AnmeldeAusnahme.loeschen()
    }

    override func tearDown() {
        VerbindungsProtokoll.testAblage = nil
        super.tearDown()
    }

    /// Bei iOS liegt dieses Zuhause mit diesen Einstellungen, die App hat sie gelesen.
    private func eingerichtet(_ e: AutoSchutzEinstellungen, pausiert: Bool = false, wireGuard: Bool = false) async -> (FalschesVPN, TunnelController) {
        let vpn = FalschesVPN()
        vpn.wireGuard = wireGuard
        vpn.ios = FalschesVPN.Stand(an: true, auto: e.aktiv && !pausiert, regeln: AutoSchutzRegeln.regeln(e), bremse: e.notbremse, name: KonfigName.text(fuer: home))
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        XCTAssertEqual(tunnel.eingerichteteID, home.id)
        return (vpn, tunnel)
    }

    private func stand(_ tunnel: TunnelController) -> TunnelBedienung.AutoStand {
        TunnelBedienung.autoStand(plus: true, schalter: true, eingerichtet: tunnel.eingerichteteID, regelnAktiv: tunnel.regelnAktiv,
                                  pausiert: tunnel.autoPausiert, zustand: .aus)
    }

    // MARK: K2

    /// a) iOS lehnt beim „Trennen“ ab: Die Regeln gelten dort weiter, also ist nichts pausiert. Der zweite Tipp gelingt.
    func testTrennenAbgelehntHeisstNichtPausiert() async {
        let (vpn, tunnel) = await eingerichtet(AutoSchutzEinstellungen(aktiv: true, notbremse: true))
        XCTAssertTrue(tunnel.regelnAktiv && tunnel.notbremseAktiv)
        vpn.lehntAb = 1
        await tunnel.trennen()
        XCTAssertNotNil(tunnel.fehlerKey)
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertTrue(tunnel.regelnAktiv && tunnel.notbremseAktiv)
        XCTAssertEqual(stand(tunnel), .bereit)
        XCTAssertTrue(vpn.ios.auto)
        await tunnel.trennen()
        XCTAssertNil(tunnel.fehlerKey)
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertFalse(vpn.ios.auto)
        XCTAssertFalse(vpn.ios.regeln.isEmpty, "Pause, nicht gelöscht")
    }

    /// Lässt sich nach dem Fehler auch nicht neu lesen, bleibt stehen, was zuletzt belegt war, und der nächste Tipp schreibt wirklich.
    func testAbgelehntUndNichtLesbar() async {
        let (vpn, tunnel) = await eingerichtet(an)
        vpn.lehntAb = 1
        vpn.laedtNicht = true
        await tunnel.trennen()
        XCTAssertFalse(tunnel.autoPausiert)
        XCTAssertTrue(tunnel.regelnAktiv)
        vpn.laedtNicht = false
        await tunnel.trennen()
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertFalse(vpn.ios.auto)
    }

    /// b) iOS lehnt das Ende der Pause ab: Sie bleibt, und der zweite Tipp hält es nicht für erledigt.
    func testPauseBeendenAbgelehnt() async {
        let (vpn, tunnel) = await eingerichtet(an, pausiert: true)
        XCTAssertEqual(stand(tunnel), .pausiert)
        vpn.lehntAb = 1
        await tunnel.pauseBeenden(autoSchutz: an)
        XCTAssertEqual(stand(tunnel), .pausiert)
        XCTAssertNotNil(tunnel.fehlerKey)
        XCTAssertFalse(vpn.ios.auto)
        await tunnel.pauseBeenden(autoSchutz: an)
        XCTAssertNil(tunnel.fehlerKey)
        XCTAssertTrue(vpn.ios.auto)
        XCTAssertEqual(stand(tunnel), .bereit)
        // Ohne Pause oder ohne Auto-Schutz tut der Knopf nichts.
        let bisher = vpn.gesichert
        await tunnel.pauseBeenden(autoSchutz: an)
        await tunnel.trennen()
        await tunnel.pauseBeenden(autoSchutz: nil)
        XCTAssertEqual(vpn.gesichert, bisher + 1, "nur das Trennen hat geschrieben")
        XCTAssertTrue(tunnel.autoPausiert)
    }

    /// Dasselbe über „Nach Hause tunneln“: Der abgelehnte erste Tipp darf den zweiten nicht glauben lassen, es sei schon alles geschrieben.
    func testVerbindenNachAblehnung() async {
        let (vpn, tunnel) = await eingerichtet(an, pausiert: true)
        vpn.lehntAb = 1
        await tunnel.verbinden(autoSchutz: an)
        XCTAssertFalse(vpn.ios.auto)
        XCTAssertTrue(tunnel.autoPausiert)
        await tunnel.verbinden(autoSchutz: an)
        XCTAssertTrue(vpn.ios.auto)
        XCTAssertFalse(tunnel.autoPausiert)
    }

    /// c) Zwei schnelle Schalter: nie zwei Schreibvorgänge zugleich, und der letzte gilt.
    func testSchreibtNacheinander() async {
        let (vpn, tunnel) = await eingerichtet(an)
        var mobil = an, beides = an
        mobil.mobilfunkSchuetzen = true
        beides.mobilfunkSchuetzen = true
        beides.notbremse = true
        let (erst, dann, ziel) = (mobil, beides, home)
        let a = Task { await tunnel.uebernehmen(ziel, autoSchutz: erst) }
        await Task.yield()
        let b = Task { await tunnel.uebernehmen(ziel, autoSchutz: dann) }
        await Task.yield()
        let c = Task { await tunnel.laden() }
        _ = await a.value
        _ = await b.value
        await c.value
        XCTAssertEqual(vpn.meisteZugleich, 1)
        XCTAssertEqual(vpn.gesichert, 2)
        XCTAssertEqual(RegelStand(vpn.ios.regeln, bremse: vpn.ios.bremse), RegelStand(beides, nurHeimnetz: false))
        XCTAssertTrue(tunnel.notbremseAktiv)
    }

    /// Beim Öffnen: „Auch im Mobilfunk“ kam nicht an. Die App schreibt es einmal nach, danach nicht mehr.
    func testBeimOeffnenNachschreiben() async {
        let (vpn, tunnel) = await eingerichtet(an)
        await tunnel.abgleichen(home, autoSchutz: an)
        XCTAssertEqual(vpn.gesichert, 0, "alles gleich: nichts schreiben")
        var mobil = an
        mobil.mobilfunkSchuetzen = true
        vpn.lehntAb = 1
        await tunnel.abgleichen(home, autoSchutz: mobil)
        XCTAssertEqual(vpn.gesichert, 0)
        XCTAssertEqual(vpn.lehntAb, 0, "ein Versuch je Öffnen")
        XCTAssertTrue(tunnel.regelnAktiv, "der alte Schutz bleibt")
        for _ in 0..<3 { await tunnel.abgleichen(home, autoSchutz: mobil) }
        XCTAssertEqual(vpn.gesichert, 1)
        XCTAssertTrue(AutoSchutzRegeln.verbindetImMobilfunk(vpn.ios.regeln))
        XCTAssertTrue(vpn.ios.auto)
    }

    /// Behält iOS etwas nicht, obwohl es zusagt, schreibt die App nicht bei jedem Öffnen neu.
    func testKeineEndlosschleife() async {
        let (vpn, tunnel) = await eingerichtet(an)
        vpn.vergisstBremse = true
        var bremse = an
        bremse.notbremse = true
        for _ in 0..<4 { await tunnel.abgleichen(home, autoSchutz: bremse) }
        XCTAssertEqual(vpn.gesichert, 1)
        XCTAssertFalse(tunnel.notbremseAktiv, "und behauptet nichts")
    }

    /// Das Vergleichen schaltet nie Schutz aus und beendet keine Pause.
    func testAbgleichSchaltetNichtsAus() async {
        let (vpn, tunnel) = await eingerichtet(AutoSchutzEinstellungen(aktiv: true, notbremse: true))
        await tunnel.abgleichen(home, autoSchutz: AutoSchutzEinstellungen())
        XCTAssertEqual(vpn.gesichert, 0)
        XCTAssertTrue(vpn.ios.auto && vpn.ios.bremse)
        // Ein anderes Zuhause oder eine andere VPN-App: nicht anfassen.
        let anderes = HomeTunnel(name: "Graz", art: .fritzIPSec, serverAdresse: "b.myfritz.net", konto: "x", gruppe: "x")
        await tunnel.abgleichen(anderes, autoSchutz: an)
        vpn.ios.an = false
        await tunnel.laden()
        await tunnel.abgleichen(home, autoSchutz: an)
        XCTAssertEqual(vpn.gesichert, 0)

        let (vpn2, tunnel2) = await eingerichtet(an, pausiert: true)
        var mobil = an
        mobil.mobilfunkSchuetzen = true
        await tunnel2.abgleichen(home, autoSchutz: mobil)
        XCTAssertEqual(vpn2.gesichert, 1)
        XCTAssertFalse(vpn2.ios.auto)
        XCTAssertTrue(tunnel2.autoPausiert)
    }

    // MARK: K1

    /// WireGuard, Notbremse und Auto-Schutz an, Tunnel steht. Danach schaltet jemand unter „Ich“ um; später gibt die Erweiterung auf. Es zählt,
    /// was dann bei iOS steht.
    func testBescheidNachDenSchalternVonJetzt() async {
        XCTAssertNil(Ausfallmeldung.schalter)
        let voll = AutoSchutzEinstellungen(aktiv: true, notbremse: true)
        let (vpn, tunnel) = await eingerichtet(voll, wireGuard: true)
        func haelt(_ netz: NetzArt) -> Bool? { Ausfallmeldung.schalter.map { Ausfallmeldung.haeltAn($0, netz: netz) } }
        XCTAssertEqual(haelt(.wlan), true)
        XCTAssertEqual(haelt(.mobilfunk), false)
        // Mobilfunk dazu.
        vpn.ios.regeln = AutoSchutzRegeln.regeln(AutoSchutzEinstellungen(aktiv: true, mobilfunkSchuetzen: true, notbremse: true))
        await tunnel.laden()
        XCTAssertEqual(haelt(.mobilfunk), true)
        // Auto-Schutz aus: Das Internet wird frei, also muss der Bescheid kommen.
        vpn.ios.regeln = []
        vpn.ios.auto = false
        await tunnel.laden()
        XCTAssertEqual(haelt(.wlan), false)
        // Abgelehnt: Bei iOS hält sie weiter an, und die Erweiterung weiß es.
        vpn.ios.regeln = AutoSchutzRegeln.regeln(voll)
        vpn.ios.auto = true
        await tunnel.laden()
        vpn.lehntAb = 1
        await tunnel.trennen()
        XCTAssertEqual(haelt(.wlan), true)
        await tunnel.trennen()
        XCTAssertEqual(haelt(.wlan), false, "Pause: nichts hält an")
    }

    func testIOSEigenesVPNLegtNichtsAb() async {
        _ = await eingerichtet(an)
        XCTAssertNil(Ausfallmeldung.schalter)
    }

    // MARK: K4

    /// Zu Hause und im Café hat der Router dieselbe Adresse. Der Name verrät es sofort.
    func testGleicheRouterAdresseAndererName() async {
        let daten = AppDaten(ablage: Ablage(ordner: FileManager.default.temporaryDirectory.appendingPathComponent("ht-\(UUID().uuidString)")))
        let zuHause = WLANBefund(name: "Daheim", sicherheit: .wpaPersonal, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: true, netz: .wlan)
        for (name, bleibt) in [("Daheim", true), ("Café", false), (nil, false)] as [(String?, Bool)] {
            daten.letzterBefund = zuHause
            daten.wlanName = { name }
            await daten.ortVergleichen()
            XCTAssertEqual(daten.letzterBefund == zuHause, bleibt, name ?? "ohne Namen")
            guard !bleibt else { continue }
            XCTAssertEqual(daten.letzterBefund?.vertraut, false)
            XCTAssertEqual(daten.letzterBefund?.sicherheit, .unbekannt)
            XCTAssertNil(StartLage(zustand: .aus, befund: daten.letzterBefund).satzKey, "kein „hier ist kein Tunnel nötig“")
        }
        // War die ganze Prüfung schneller, gilt sie.
        let cafe = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden, netz: .wlan)
        daten.letzterBefund = zuHause
        daten.wlanName = {
            daten.letzterBefund = cafe
            return "Café"
        }
        await daten.ortVergleichen()
        XCTAssertEqual(daten.letzterBefund, cafe)
    }

    // MARK: K5

    func testHakenGehoerenZumWeg() {
        let alle = [TunnelArt.fritzIPSec, .ikev2].flatMap { art in (1...3).map { EinrichtenAnsicht.punkt(art, $0) } }
        XCTAssertEqual(Set(alle).count, 6)
        XCTAssertTrue(EinrichtenAnsicht.angaben.isDisjoint(with: alle))
    }

    // MARK: Design

    /// Lange WLAN-Namen, in jeder Breite: höchstens zwei Zeilen, nichts ragt hinaus, getrennt nur an einer Fuge, und wenn etwas fehlt, dann das
    /// Ende. Kurze Namen bleiben ganz. (Seit der Prüfung vom 28.12.; vorher fehlte die Mitte.)
    func testLangeNamenBrechenNieImWort() {
        for name in ["WIFIonICE-Gastzugang_Bibliothek-Nord", "Donaudampfschifffahrtsgesellschaft", "Hotel Zur Goldenen Birne Gastzugang Nord", "Gast_Bibliothek", "Café Lindeneck"] {
            for weite in stride(from: 90.0, through: 300, by: 7) as StrideThrough<CGFloat> {
                let zeilen = NamenZeilen.von(name, weite: weite, punkt: 15), wo = "\(name) \(weite): \(zeilen)"
                XCTAssertTrue((1...2).contains(zeilen.count), wo)
                for z in zeilen { XCTAssertLessThanOrEqual(NamenZeilen.breite(z, 15), weite, wo) }
                let text = zeilen.joined().filter { $0 != " " }
                XCTAssertFalse(text.dropLast().contains("…"), wo)
                XCTAssertTrue(name.filter { $0 != " " }.hasPrefix(text.filter { $0 != "…" }), wo)
                if zeilen.count == 2 {
                    let erste = zeilen[0], danach = name.dropFirst(erste.count).first
                    XCTAssertTrue(erste.hasSuffix("-") || erste.hasSuffix("_") || danach == " ", wo)
                }
            }
        }
        XCTAssertEqual(NamenZeilen.von("Café Lindeneck", weite: 140, punkt: 15), ["Café Lindeneck"])
    }

    /// Der Umbruch eines mehrzeiligen Felds kommt nie ins Kennwort und heißt „Weiter“.
    func testSichtbaresKennwortBleibtEinzeilig() {
        var wert = "alt", weiter = 0
        let feld = EinrichtenAnsicht.einzeilig(Binding(get: { wert }, set: { wert = $0 })) { weiter += 1 }
        feld.wrappedValue = "geheim 1"
        XCTAssertEqual([wert, String(weiter)], ["geheim 1", "0"])
        feld.wrappedValue = "geheim 1\n"
        XCTAssertEqual([wert, String(weiter)], ["geheim 1", "1"])
        XCTAssertNotEqual(T("setup.reveal", "x"), T("setup.hide", "x"))
        // Schritt 1 und Schritt 3 nennen denselben Namen zuerst.
        XCTAssertTrue(T("setup.access.secret").hasPrefix(T("setup.secret.name")))
        XCTAssertTrue(T("setup.access.secret").lowercased().contains(T("setup.term.secret").lowercased()))
    }

    /// Vor dem ersten Schritt steht, wo man ihn am besten macht; mit dem Namen des WLANs bleibt es bei zwei Zeilen über der Röhre.
    func testHinweisVorDemErstenSchritt() {
        XCTAssertEqual(StartLage(zustand: .aus, hatZuhause: false).satzKey, "start.sub.nohome")
        XCTAssertLessThanOrEqual(("Café Lindeneck. " + T("start.sub.nohome")).count, StartAnsicht.zweiZeilen)
        for key in ["start.sub.nohome", "setup.pick.lead", "pause.end"] { XCTAssertNotEqual(T(key), key) }
    }
}
