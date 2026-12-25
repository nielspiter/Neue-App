import XCTest
import SwiftUI
import NetworkExtension
@testable import Heimtunnel

/// H1: Ein abgerissener Tunnel gibt das Internet nach einer Minute frei, und der Auto-Schutz stört es danach nicht dauernd.
final class AufgebenTests: XCTestCase {
    private let null = Date(timeIntervalSince1970: 1_800_000_000)
    private func um(_ s: Double) -> Date { null.addingTimeInterval(s) }

    /// Tunnel, der bis Sekunde 10 antwortet und danach bei laufendem Verkehr schweigt. Gibt zurück, wann er abriss und wann er aufgeben will.
    private func ablauf(bis ende: Int, netz: (Int) -> Bool = { _ in true }, antwort: (Int) -> Bool = { $0 <= 10 }) -> (ab: Int?, auf: Int?, w: HandschlagWaechter) {
        var w = HandschlagWaechter(beginn: um(0)), stand = WireGuardStand(handschlag: um(0), empfangen: 92, gesendet: 148)
        w.blick(stand, jetzt: um(0))
        var ab: Int?, auf: Int?
        for s in stride(from: 5, through: ende, by: 5) {
            stand.gesendet += 1_000
            if antwort(s) { stand.empfangen += 1_000 }
            w.blick(netz(s) ? stand : nil, jetzt: um(Double(s)))
            if w.lage == .abgerissen, ab == nil { ab = s }
            if w.sollAufgeben, auf == nil { auf = s }
        }
        return (ab, auf, w)
    }

    func testNachEinerMinuteMitNetzAufgeben() throws {
        let a = ablauf(bis: 300)
        let ab = try XCTUnwrap(a.ab), auf = try XCTUnwrap(a.auf)
        XCTAssertEqual(auf - ab, 60)
        XCTAssertEqual(a.w.lage, .abgerissen)
        XCTAssertEqual(a.w.letzteAntwort, um(10), "das Tagebuch endet mit der letzten Antwort")
        XCTAssertEqual(a.w.standDauer, 10)
    }

    func testAntwortNachVierzigSekundenHaeltDenTunnel() throws {
        let erst = try XCTUnwrap(ablauf(bis: 300).ab)
        let a = ablauf(bis: 300, antwort: { $0 <= 10 || $0 >= erst + 40 })
        XCTAssertEqual(a.ab, erst)
        XCTAssertNil(a.auf)
        XCTAssertEqual(a.w.lage, .steht)
    }

    func testOhneNetzWartenUndDanachNeuZaehlen() {
        XCTAssertNil(ablauf(bis: 3_600, netz: { $0 <= 10 }).auf, "ohne Netz gibt es nichts freizugeben")
        // Alle 40 s kurz ohne Netz (Zug): Die Minute beginnt jedes Mal neu.
        XCTAssertNil(ablauf(bis: 600, netz: { $0 % 40 >= 10 }).auf)
    }

    func testSchlafZaehltNicht() {
        var w = HandschlagWaechter(beginn: um(0)), stand = WireGuardStand(handschlag: um(0), empfangen: 92, gesendet: 148)
        w.blick(stand, jetzt: um(0))
        for s in stride(from: 5, through: 60, by: 5) {
            stand.gesendet += 1_000
            w.blick(stand, jetzt: um(Double(s)))
        }
        XCTAssertEqual(w.lage, .abgerissen)
        XCTAssertFalse(w.sollAufgeben)
        w.blick(stand, jetzt: um(4_000))
        XCTAssertFalse(w.sollAufgeben, "nach dem Aufwachen bekommt der Tunnel seine Minute")
        for s in stride(from: 4_005, through: 4_060, by: 5) { w.blick(stand, jetzt: um(Double(s))) }
        XCTAssertTrue(w.sollAufgeben)
    }

    /// Schlimmster Fall: iOS fragt jede Sekunde neu an, das Zuhause bleibt zwei Stunden weg, jeder Versuch dauert 15 s.
    func testAutoSchutzStoertDasInternetNichtDauernd() {
        var pause: Versuchspause? = Versuchspause.nachFehlversuch(nil, netz: "cafe", stand: 600, jetzt: um(0))
        var s = 0.0, gestoert = 0.0, abstaende: [Double] = [], letzter: Double?
        while s < 7_200 {
            s += 1
            if Versuchspause.ablehnen(pause, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(s)) { continue }
            if let letzter { abstaende.append(s - letzter) }
            s += 15
            gestoert += 15
            letzter = s
            pause = Versuchspause.nachFehlversuch(pause, netz: "cafe", stand: 0, jetzt: um(s))
        }
        XCTAssertEqual(Array(abstaende.prefix(5)), [15, 30, 60, 120, 120])
        // Runde 7, H10: höchstens 2 Minuten Pause, dafür rund ein Neuntel der Zeit ein Versuch.
        XCTAssertTrue(abstaende.dropFirst(3).allSatisfy { $0 == 120 }, "\(abstaende)")
        XCTAssertLessThan(gestoert / 7_200, 0.13)
    }

    func testErsterVersuchSofortUndAusnahmen() {
        let erster = Versuchspause.nachFehlversuch(nil, netz: "cafe", stand: 600, jetzt: um(0))
        XCTAssertFalse(Versuchspause.ablehnen(erster, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(0.2)), "zu Hause ist oft nur die Adresse neu")
        let viele = (1...9).reduce(erster) { p, i in Versuchspause.nachFehlversuch(p, netz: "cafe", stand: 0, jetzt: um(Double(i))) }
        XCTAssertEqual(viele.dauer, 120)
        XCTAssertTrue(Versuchspause.ablehnen(viele, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(60)))
        XCTAssertFalse(Versuchspause.ablehnen(viele, netz: "cafe", vonHand: true, notbremse: false, jetzt: um(60)), "ein Tipp gilt sofort")
        XCTAssertFalse(Versuchspause.ablehnen(viele, netz: "cafe", vonHand: false, notbremse: true, jetzt: um(60)), "mit Notbremse ist das Internet ohnehin angehalten")
        XCTAssertFalse(Versuchspause.ablehnen(viele, netz: "hotel", vonHand: false, notbremse: false, jetzt: um(60)), "anderes Netz")
        XCTAssertFalse(Versuchspause.ablehnen(viele, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(-500)), "Uhr zurückgestellt")
        XCTAssertFalse(Versuchspause.ablehnen(nil, netz: "cafe", vonHand: false, notbremse: false, jetzt: um(0)))
        // Ein Tunnel, der stand, und ein anderes Netz beginnen von vorn; einer, der nur kurz hielt, nicht.
        XCTAssertEqual(Versuchspause.nachFehlversuch(viele, netz: "cafe", stand: 600, jetzt: um(20)).fehlversuche, 1)
        XCTAssertEqual(Versuchspause.nachFehlversuch(viele, netz: "hotel", stand: 0, jetzt: um(20)).fehlversuche, 1)
        XCTAssertEqual(Versuchspause.nachFehlversuch(viele, netz: "cafe", stand: 0, jetzt: um(9_000)).fehlversuche, 1)
        XCTAssertEqual(Versuchspause.nachFehlversuch(erster, netz: "cafe", stand: 20, jetzt: um(20)).fehlversuche, 2)
    }

    /// In der Pause sagt die App weiter, was los ist, und flackert nicht bei jedem abgelehnten Versuch.
    @MainActor
    func testPauseIstRuhigUndErklaertSich() {
        XCTAssertEqual(Fehlertexte.schluessel(fuer: TunnelStartFehler.pause), "error.server.noanswer")
        XCTAssertTrue(TunnelController.erstAbwarten(.verbindet, vorher: .aus, fehlerKey: "error.server.noanswer"))
        XCTAssertFalse(TunnelController.erstAbwarten(.verbindet, vorher: .aus, fehlerKey: nil), "von Hand: sofort zeigen")
        XCTAssertFalse(TunnelController.erstAbwarten(.verbunden, vorher: .aus, fehlerKey: "error.server.noanswer"))
        XCTAssertFalse(TunnelController.erstAbwarten(.verbindet, vorher: .verbunden, fehlerKey: "error.server.noanswer"))
    }
}

/// D1 und H3: „Bin ich gerade geschützt?“ aus dem echten Zustand, jeder Fall einmal.
@MainActor
final class SchutzlageTests: XCTestCase {
    private func befund(_ s: WLANSicherheit, vertraut: Bool = false, portal: AnmeldeseitenBefund = .keine) -> WLANBefund {
        WLANBefund(name: "Café", sicherheit: s, anmeldeseite: portal, zuhause: .adresseGefunden, vertraut: vertraut)
    }

    private struct Fall {
        var z: TunnelZustand
        var unterbrochen = false
        var gescheitert = false
        var haelt = false
        var belegt = false
        var nurHeimnetz = false
        var netz = true
        var befund: WLANBefund?
        var ausgesetzt = false
        var soll: Schutzlage?
    }

    func testTabelle() {
        let offen = befund(.offen)
        let faelle: [Fall] = [
            // Kein Tunnel nach einem Fehlversuch: Das Internet geht, also zählt das Netz.
            Fall(z: .aus, gescheitert: true, befund: offen, soll: .offen),
            Fall(z: .aus, gescheitert: true, befund: befund(.wep), soll: .schwach),
            Fall(z: .aus, gescheitert: true, befund: befund(.wpaPersonal), soll: .kennwort),
            Fall(z: .aus, gescheitert: true, befund: befund(.wpaEnterprise), soll: .kennwort),
            Fall(z: .aus, gescheitert: true, befund: befund(.wpaPersonal, vertraut: true), soll: .vertraut),
            Fall(z: .aus, gescheitert: true, befund: befund(.offen, vertraut: true), soll: .offen),
            Fall(z: .aus, gescheitert: true, befund: befund(.keinWLAN), soll: .mobilfunk),
            Fall(z: .aus, gescheitert: true, befund: befund(.offen).imNetz(.kabel), soll: .kabel),
            Fall(z: .aus, gescheitert: true, befund: befund(.offen).imNetz(.keines), soll: .keinNetz),
            Fall(z: .aus, gescheitert: true, befund: befund(.unbekannt), soll: .ohne),
            Fall(z: .aus, gescheitert: true, befund: nil, soll: .ohne),
            Fall(z: .nichtEingerichtet, gescheitert: true, befund: offen, soll: .offen),
            Fall(z: .aus, gescheitert: true, netz: false, befund: offen, soll: .keinNetz),
            // Notbremse: angehalten, solange iOS den Tunnel aufbaut oder gleich aufbauen will.
            Fall(z: .aus, gescheitert: true, haelt: true, befund: offen, soll: .angehalten),
            Fall(z: .aus, haelt: true, befund: offen, soll: .angehalten),
            Fall(z: .verbindet, haelt: true, befund: offen, soll: .angehalten),
            Fall(z: .verbindet, unterbrochen: true, haelt: true, befund: offen, soll: .angehalten),
            Fall(z: .verbindet, unterbrochen: true, haelt: true, netz: false, befund: offen, soll: .keinNetz),
            // Tunnel hängt.
            Fall(z: .verbindet, unterbrochen: true, belegt: true, befund: offen, soll: .still),
            Fall(z: .verbindet, unterbrochen: true, befund: offen, soll: .unterbrochen),
            Fall(z: .verbindet, unterbrochen: true, nurHeimnetz: true, befund: offen, soll: .direkt),
            Fall(z: .verbindet, unterbrochen: true, belegt: true, netz: false, befund: offen, soll: .keinNetz),
            // Für die Anmeldeseite ausgesetzt: nichts hält an, es gibt keinen Tunnel (H2, Bild 1k).
            Fall(z: .aus, befund: offen, ausgesetzt: true, soll: .ausgesetzt),
            Fall(z: .aus, gescheitert: true, haelt: true, befund: offen, ausgesetzt: true, soll: .ausgesetzt),
            // Nichts gestört: Titel und Bild genügen.
            Fall(z: .aus, befund: offen, soll: nil),
            Fall(z: .verbindet, befund: offen, soll: nil),
            Fall(z: .verbunden, befund: offen, soll: nil),
            Fall(z: .verbunden, haelt: true, befund: offen, soll: nil),
            Fall(z: .trennt, befund: offen, soll: nil)
        ]
        for (nr, f) in faelle.enumerated() {
            XCTAssertEqual(Schutzlage.von(f.z, unterbrochen: f.unterbrochen, gescheitert: f.gescheitert, haelt: f.haelt, belegt: f.belegt,
                                          nurHeimnetz: f.nurHeimnetz, netzDa: f.netz, befund: f.befund, ausgesetzt: f.ausgesetzt), f.soll, "Fall \(nr + 1)")
        }
        XCTAssertEqual(Set(faelle.compactMap(\.soll)), Set(Schutzlage.allCases), "jede Lage kommt vor")
    }

    /// Jede Störung nennt den Schutz, in jedem Netz.
    func testBeiStoerungNieLeer() {
        for s in [WLANSicherheit.offen, .wep, .wpaPersonal, .wpaEnterprise, .keinWLAN, .unbekannt] {
            for haelt in [false, true] {
                for netz in [false, true] {
                    XCTAssertNotNil(Schutzlage.von(.aus, unterbrochen: false, gescheitert: true, haelt: haelt, belegt: false, nurHeimnetz: false, netzDa: netz, befund: befund(s)))
                    XCTAssertNotNil(Schutzlage.von(.verbindet, unterbrochen: true, gescheitert: false, haelt: haelt, belegt: false, nurHeimnetz: false, netzDa: netz, befund: befund(s)))
                }
            }
        }
        // Rot nur, wo etwas ungeschützt hinausgehen kann.
        XCTAssertEqual(Schutzlage.allCases.filter(\.istRot), [.ausgesetzt, .unterbrochen, .offen, .schwach])
        for lage in Schutzlage.allCases {
            XCTAssertNotEqual(T(lage.key), lage.key)
            XCTAssertNotEqual(T(lage.kurzKey), lage.kurzKey)
        }
    }

    func testNotbremseHaeltNurWennIOSVerbindenWill() {
        func haelt(_ z: TunnelZustand, _ a: TunnelBedienung.AutoStand, an: Bool = true, nur: Bool = false) -> Bool {
            Schutzlage.haelt(notbremse: an, nurHeimnetz: nur, zustand: z, auto: a)
        }
        XCTAssertTrue(haelt(.verbindet, .bereit))
        XCTAssertTrue(haelt(.aus, .startetGleich))
        XCTAssertTrue(haelt(.aus, .versucht))
        for a in [TunnelBedienung.AutoStand.pausiert, .aus, .vertraut, .nurWLAN, .nichtEingerichtet, .bereit] { XCTAssertFalse(haelt(.aus, a), "\(a)") }
        XCTAssertFalse(haelt(.verbindet, .bereit, an: false))
        XCTAssertFalse(haelt(.verbindet, .bereit, nur: true))
        XCTAssertFalse(haelt(.verbunden, .an))
    }

    /// H3: „Geschützt“ nur mit Beleg.
    func testGeschuetztNurMitBeleg() throws {
        let schluessel = Data(repeating: 7, count: 32).base64EncodedString()
        func home(_ wege: String, adresse: String = "10.0.0.2/32, fd00::2/128") throws -> HomeTunnel {
            let text = "[Interface]\nPrivateKey = \(schluessel)\nAddress = \(adresse)\n[Peer]\nPublicKey = \(schluessel)\nAllowedIPs = \(wege)\nEndpoint = a.de:1\n"
            return HomeTunnel.wireGuard(name: "Wien", ersatzName: "Z", konfig: try WireGuardKonfig.lesen(text).get())
        }
        XCTAssertTrue(StartAnsicht.istBelegt(try home("0.0.0.0/0, ::/0"), notbremseAktiv: false))
        XCTAssertTrue(StartAnsicht.istBelegt(try home("0.0.0.0/1, 128.0.0.0/1, ::/1, 8000::/1"), notbremseAktiv: false))
        XCTAssertFalse(StartAnsicht.istBelegt(try home("0.0.0.0/0"), notbremseAktiv: false), "IPv6 liefe daneben")
        XCTAssertFalse(StartAnsicht.istBelegt(try home("0.0.0.0/0, ::/0", adresse: "10.0.0.2/32"), notbremseAktiv: false), "keine IPv6-Adresse im Tunnel")
        XCTAssertTrue(StartAnsicht.istBelegt(try home("0.0.0.0/0"), notbremseAktiv: true))
        XCTAssertFalse(StartAnsicht.istBelegt(try home("192.168.178.0/24"), notbremseAktiv: true))
        XCTAssertEqual(try home("0.0.0.0/1, 128.0.0.0/1").nurHeimnetz, false)
        let fritz = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
        XCTAssertFalse(StartAnsicht.istBelegt(fritz, notbremseAktiv: false), "was der Router anbietet, erfährt die App nicht")
        XCTAssertTrue(StartAnsicht.istBelegt(fritz, notbremseAktiv: true))
        XCTAssertFalse(StartAnsicht.istBelegt(nil, notbremseAktiv: true))
        for s in [WLANSicherheit.offen, .wep, .wpaPersonal] {
            let zeile = StartAnsicht.pruefText(befund(s), verbunden: true, nurHeimnetz: false, belegt: false)
            let kurz = StartAnsicht.pruefText(befund(s), verbunden: true, nurHeimnetz: false, belegt: false, kurz: true)
            let laut = StartAnsicht.pruefVorlesen(befund(s), verbunden: true, nurHeimnetz: false, belegt: false)
            for text in [zeile, kurz, laut] { XCTAssertFalse(text.contains("geschützt") || text.contains("protected"), text) }
        }
        XCTAssertEqual(StartAnsicht.pruefText(befund(.offen), verbunden: true, nurHeimnetz: false, belegt: true), T("start.check.safe.open"))
    }

    /// H1: Der Satz zu „Unterbrochen“ sagt, ob das Internet geht. H4: Eine Anmeldeseite geht vor, aber nur ohne Tunnel.
    func testSatzZurStoerung() {
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: true, haelt: false, wireGuard: true, nurHeimnetz: false), "start.lost.release")
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: true, haelt: false, wireGuard: false, nurHeimnetz: false), "start.lost.ios")
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: true, haelt: true, wireGuard: true, nurHeimnetz: false), "start.sentence.lost")
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: true, haelt: false, wireGuard: true, nurHeimnetz: true), "start.sentence.lost")
        XCTAssertEqual(StartAnsicht.unterbrochenKey(netzDa: false, haelt: true, wireGuard: true, nurHeimnetz: false), "start.lost.nonet")
        XCTAssertTrue(StartAnsicht.anmeldenZuerst(.aus, befund: befund(.offen, portal: .vermutet)))
        XCTAssertFalse(StartAnsicht.anmeldenZuerst(.aus, befund: befund(.offen)))
        XCTAssertFalse(StartAnsicht.anmeldenZuerst(.verbunden, befund: befund(.offen, portal: .vermutet)))
        XCTAssertFalse(StartAnsicht.anmeldenZuerst(.verbindet, befund: befund(.offen, portal: .vermutet)))
    }

    /// H2: Apples Vorgabe fragt nur alle zehn Minuten nach dem Zuhause.
    func testIKEv2FragtJedeMinuteNach() throws {
        let home = HomeTunnel(name: "Ferien", art: .ikev2, serverAdresse: "b.dyndns.org", konto: "x", gruppe: "")
        let p = try XCTUnwrap(TunnelController().protokoll(fuer: home) as? NEVPNProtocolIKEv2)
        XCTAssertEqual(p.deadPeerDetectionRate, .high)
    }
}

/// D2 bis D6 und H6.
@MainActor
final class Runde6Tests: XCTestCase {
    /// D2: Die Röhre liegt in allen Zuständen gleich. Gemessen an der echten Ansicht auf zwei Gerätegrößen.
    func testTextUeberDerRoehreHatFestenPlatz() {
        for klein in [false, true] {
            XCTAssertGreaterThanOrEqual(StartAnsicht.textHoehe(HTPlatz(klein: klein), mass: 1), klein ? 112 : 122)
        }
        // Höchstens ein Text von zwei Zeilen steht oben.
        XCTAssertEqual(StartAnsicht.aufteilen(["kurz", "zwei"]).oben, "kurz")
        XCTAssertEqual(StartAnsicht.aufteilen(["kurz", "zwei"]).unten, ["zwei"])
        let lang = String(repeating: "a", count: StartAnsicht.zweiZeilen + 1)
        XCTAssertNil(StartAnsicht.aufteilen([lang]).oben)
        XCTAssertEqual(StartAnsicht.aufteilen([lang]).unten, [lang])
        XCTAssertNil(StartAnsicht.aufteilen([]).oben)
        // Die Sätze jeder Störung haben oben Platz.
        for key in ["start.lost.release", "start.lost.nonet", "start.portal.text", "start.portal.free", "start.portal.back", "start.portal.brake", "start.brake.hotel", "start.fail.noanswer.why", "start.fail.noanswer.wg",
                    "start.fail.noanswer.retry"] {
            XCTAssertLessThanOrEqual(T(key).count, StartAnsicht.zweiZeilen, key)
        }
    }

    private final class Messwert { var lage: CGFloat? }
    private struct Datei: Encodable {
        let zuhause: [HomeTunnel]
        let aktiveID: UUID
        let autoSchutz: AutoSchutzEinstellungen
    }

    /// Baut die echte Startseite in jedem Zustand auf und misst, wo die Röhre liegt.
    func testRoehreLiegtInJedemZustandGleich() throws {
        for (breite, hoehe) in [(320.0, 490.0), (375, 590), (393, 702)] as [(CGFloat, CGFloat)] {
            var lagen: [String: CGFloat] = [:]
            for (name, zustand, seit, fehler) in [("aus", TunnelZustand.aus, false, false), ("verbindet", .verbindet, false, false),
                                                  ("verbunden", .verbunden, true, false), ("fehler", .aus, false, true)] as [(String, TunnelZustand, Bool, Bool)] {
                let tunnel = TunnelController()
                tunnel.zustandSetzen(.aus)
                if fehler { tunnel.fehlerMelden("error.server.noanswer") } else { tunnel.zustandSetzen(zustand, seit: seit ? Date(timeIntervalSinceNow: -2_520) : nil) }
                let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                defer { try? FileManager.default.removeItem(at: ordner) }
                let home = HomeTunnel(name: "FRITZ!Box Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")
                Ablage(ordner: ordner).speichern(Datei(zuhause: [home], aktiveID: home.id, autoSchutz: AutoSchutzEinstellungen()), als: "daten")
                let daten = AppDaten(ablage: Ablage(ordner: ordner))
                XCTAssertNotNil(daten.aktivesZuhause)
                daten.letzterBefund = WLANBefund(name: "Café", sicherheit: .offen, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: false)
                let gemessen = Messwert()
                let seite = StartAnsicht(zeigePruefung: .constant(false), zeigeEinrichten: {}, zeigeBezahlseite: {}, zeigeZuhause: {},
                                         zeigeZugang: { _ in }, zeigeEinstellungen: {}, netzDa: true)
                    .environment(\.roehrenLage) { gemessen.lage = $0 }
                    .environmentObject(daten).environmentObject(tunnel).environmentObject(PlusStore())
                    .environment(\.dynamicTypeSize, .large)
                let halter = UIHostingController(rootView: seite)
                let fenster = UIWindow(frame: CGRect(x: 0, y: 0, width: breite, height: hoehe))
                fenster.rootViewController = halter
                fenster.isHidden = false
                fenster.layoutIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.4))
                lagen[name] = try XCTUnwrap(gemessen.lage, "\(name) \(breite)")
                fenster.isHidden = true
            }
            let werte = Set(lagen.values.map { ($0 * 2).rounded() / 2 })
            XCTAssertEqual(werte.count, 1, "\(breite): \(lagen)")
        }
    }

    /// Alle Größen der Röhre: nichts berührt eine Linie.
    func testRoehreInAllenGroessen() {
        for breite in [320.0, 375, 393, 440] as [CGFloat] {
            for groesse in RoehrenGroesse.allCases {
                // Die größte gibt es nur auf Plus und Pro Max.
                if groesse == .sehrGross, breite < 430 { continue }
                let m = groesse.masse, feld = breite - 2 * HTStyle.Mass.rand, wo = "\(breite) × \(groesse)", s = m.haus / 34, t = m.telefon
                // „bau“ und „mini“ zeigen nie die undichte Röhre; dort braucht es keine Luft für Punkte.
                let undicht = groesse != .bau && groesse != .mini
                if undicht { XCTAssertGreaterThanOrEqual(m.oben - m.kante * 1.6 - 2, 0, wo) }
                XCTAssertLessThanOrEqual(m.unten + m.strich / 2, groesse.hoehe + 0.01, wo)
                if undicht { XCTAssertGreaterThanOrEqual(m.riss - m.kante - m.punkt - 1.25, 4, wo) }
                // H2 gibt für die kleinen Röhren ein größeres Haus vor: Dort sind es 3 statt 6 pt Luft, ohne die Linie zu berühren.
                let luft: CGFloat = [.winzig, .bau, .mini].contains(groesse) ? 3 : 6
                for (x, y) in [(-17, -1), (17, -1), (0, -17), (-13, 17), (13, 17)] as [(CGFloat, CGFloat)] {
                    XCTAssertGreaterThanOrEqual(m.luft(x: m.rechts(feld) + x * s, y: m.mitte + y * s, um: m.rechts(feld)), luft, "Haus \(wo)")
                }
                for (x, y) in [(-1, -1), (1, -1), (-1, 1), (1, 1)] as [(CGFloat, CGFloat)] {
                    XCTAssertGreaterThanOrEqual(m.luft(x: m.links + x * t.width / 2, y: m.mitte + y * t.height / 2, um: m.links), luft, "iPhone \(wo)")
                }
                // Die Lücke des unterbrochenen Tunnels liegt frei zwischen beiden Öffnungen, die Deckel der Notbremse ebenso.
                XCTAssertGreaterThan(feld / 2 - m.halbeLuecke - (m.links + m.halbBreit), 20, wo)
                // Diese drei gibt es nur ab 375 Breite.
                if [.gross, .halbgross, .mittel].contains(groesse), breite < 375 { continue }
                XCTAssertGreaterThan(feld / 2 - m.deckelAbstand - m.deckel - (m.links + m.halbBreit), 10, wo)
                // Die gestauten Punkte stehen zwischen Öffnung und Kante, ohne eine zu berühren.
                let stau = (0..<3).map { TunnelBild.stauPunkt($0, m, loch: feld / 2) }
                if undicht {
                    XCTAssertGreaterThan((stau.min() ?? 0) - m.punkt, m.links + m.halbBreit, wo)
                    XCTAssertLessThan((stau.max() ?? 0) + m.punkt, feld / 2 - m.halbeLuecke, wo)
                }
            }
        }
    }

    /// D1: Verbindet, unterbrochen und gescheitert sind drei Bilder, keines ist grün.
    func testStoerungenSehenVerschiedenAus() {
        let arten: [RoehrenArt] = [RoehrenArt.von(.verbindet, fehler: false), .von(.verbindet, fehler: false, unterbrochen: true), .von(.aus, fehler: true), .von(.aus, fehler: false)]
        XCTAssertEqual(Set(arten.map { "\($0)" }).count, 4)
        XCTAssertFalse(arten.contains(where: \.istGruen))
        XCTAssertEqual(RoehrenArt.von(.verbunden, fehler: false, unterbrochen: true), .steht)
    }

    /// D5: Rot ist benannt; eine Dauer steht überall gleich da.
    func testTagebuchNenntDasRote() {
        func eintrag(_ geschuetzt: Bool) -> TagebuchEintrag { TagebuchEintrag(beginn: Date(), wlanName: "X", dauer: 600, geschuetzt: geschuetzt) }
        XCTAssertNil(TagebuchAnsicht.rotText(TagesGruppe(tag: Date(), eintraege: [eintrag(true)])))
        XCTAssertEqual(TagebuchAnsicht.rotText(TagesGruppe(tag: Date(), eintraege: [eintrag(false), eintrag(true)])), T("diary.unprotected"))
        XCTAssertEqual(TagebuchAnsicht.rotText(TagesGruppe(tag: Date(), eintraege: [eintrag(false), eintrag(false)])), "2\u{00A0}× " + T("diary.unprotected"))
        for minuten in [1.0, 45, 60, 90, 150, 1_439] { XCTAssertFalse((minuten * 60).dauerKurz.contains(","), "\(minuten)") }
        XCTAssertEqual(TimeInterval(5_400).dauerKurz, "1:30 " + T("unit.hours"))
        let tag = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(TagebuchAnsicht.tagKurz(tag).contains(T("diary.yesterday")))
        XCTAssertTrue(TagebuchAnsicht.tagTitel(tag, heute: tag).contains(TagebuchAnsicht.tagKurz(tag)))
    }

    /// D6: Namen brechen nur am Leerzeichen.
    func testNamenBrechenNurAmLeerzeichen() {
        let name = "FRITZ!Box Wien".nurAmLeerzeichen
        XCTAssertEqual(name.replacingOccurrences(of: "\u{2060}", with: ""), "FRITZ!Box Wien")
        XCTAssertTrue(name.contains("!\u{2060}B"))
        XCTAssertFalse(name.contains("\u{2060} ") || name.contains(" \u{2060}"))
        XCTAssertEqual("".nurAmLeerzeichen, "")
    }

    /// D4: Der Name ist schon ausgefüllt.
    func testNameIstVorausgefuellt() {
        for art in [TunnelArt.fritzIPSec, .ikev2] {
            var e = EinrichtungsEingabe(name: EinrichtenAnsicht.namensVorschlag(art), art: art, serverAdresse: "a.b.de", konto: "x", kennwort: "y", geheimnis: "z")
            XCTAssertTrue(e.fehler().isEmpty)
            e.name = ""
            XCTAssertEqual(e.fehler(), [.nameFehlt])
        }
    }

    /// H6: „Tagebuch leeren“ löscht jeden Merkzettel über Verbindungen. Was bleibt, steht in der Rückfrage.
    func testTagebuchLeerenLoeschtAlleMerkzettel() throws {
        VerbindungsProtokoll.testAblage = [:]
        defer { VerbindungsProtokoll.testAblage = nil }
        let name = "Runde6-" + UUID().uuidString, merker = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { merker.removePersistentDomain(forName: name) }
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let daten = AppDaten(ablage: Ablage(ordner: ordner))
        daten.vertrautHinzufuegen("Zuhause-WLAN")
        func fuellen() throws {
            daten.eintragen(TagebuchEintrag(beginn: Date(), wlanName: "Café", dauer: 60, geschuetzt: true))
            VerbindungsProtokoll.sichern([ProtokollEintrag(beginn: Date(timeIntervalSinceNow: -900), ende: Date(timeIntervalSinceNow: -600), zuhauseID: nil, vonHand: true),
                                          ProtokollEintrag(beginn: Date(timeIntervalSinceNow: -60), ende: nil, zuhauseID: nil, vonHand: false)])
            TunnelStartFehler.keineAntwort.merken()
            Versuchspause.nachFehlversuch(nil, netz: "cafe", stand: 0, jetzt: Date()).sichern()
            var uhr = VerbindungsUhr()
            _ = uhr.verbunden(seit: Date(), zuhauseID: nil)
            uhr.sichern(merker)
            merker.set("de", forKey: "bleibt")
        }
        try fuellen()
        XCTAssertEqual(Set(try XCTUnwrap(VerbindungsProtokoll.testAblage).keys), [VerbindungsProtokoll.konto, TunnelStartFehler.konto, Versuchspause.konto])
        daten.tagebuchLeeren(laeuft: false, merker: merker)
        XCTAssertEqual(VerbindungsProtokoll.testAblage?.isEmpty, true)
        XCTAssertEqual(Set((merker.persistentDomain(forName: name) ?? [:]).keys), ["bleibt"])
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: ordner.path), ["daten.json"])
        XCTAssertTrue(daten.tagebuch.eintraege.isEmpty)
        XCTAssertEqual(AppDaten(ablage: Ablage(ordner: ordner)).autoSchutz.vertrauteWLANs, ["Zuhause-WLAN"], "Einstellungen bleiben")
        // Während ein Tunnel steht, bleibt nur sein Beginn.
        try fuellen()
        daten.tagebuchLeeren(laeuft: true, merker: merker)
        XCTAssertEqual(Set(try XCTUnwrap(VerbindungsProtokoll.testAblage).keys), [VerbindungsProtokoll.konto])
        XCTAssertEqual(VerbindungsProtokoll.laden().count, 1)
        XCTAssertNil(VerbindungsProtokoll.laden().first?.ende)
        XCTAssertNotNil(VerbindungsUhr.laden(merker).offen)
    }
}
