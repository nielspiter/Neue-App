import XCTest
import NetworkExtension
import SwiftUI
@testable import Heimtunnel

/// Runde 11 der Funktionsprüfung (L1 bis L4) und die Design-Aufgaben dazu.
@MainActor
final class Runde12Tests: XCTestCase {
    private let home = HomeTunnel(name: "Wien", art: .fritzIPSec, serverAdresse: "a.myfritz.net", konto: "x", gruppe: "x")

    override func setUp() {
        super.setUp()
        VerbindungsProtokoll.testAblage = [:]
        UserDefaults.standard.removeObject(forKey: AutoPause.speicherSchluessel)
        AnmeldeAusnahme.loeschen()
    }

    override func tearDown() {
        VerbindungsProtokoll.testAblage = nil
        UserDefaults.standard.removeObject(forKey: AppLanguageChoice.storageKey)
        super.tearDown()
    }

    private func zeigen<V: View>(_ v: V, breite: CGFloat, hoehe: CGFloat) -> UIWindow {
        let rahmen = CGRect(x: 0, y: 0, width: breite, height: hoehe)
        let szene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        // Ohne Szene nimmt ein Fenster keine Eingaben an.
        let fenster = szene.map { UIWindow(windowScene: $0) } ?? UIWindow(frame: rahmen)
        fenster.frame = rahmen
        fenster.rootViewController = UIHostingController(rootView: v)
        fenster.makeKeyAndVisible()
        fenster.layoutIfNeeded()
        warten(0.5)
        return fenster
    }

    private func warten(_ s: TimeInterval) { RunLoop.main.run(until: Date().addingTimeInterval(s)) }

    private func alle<V: UIView>(_ art: V.Type, in v: UIView) -> [V] {
        (v as? V).map { [$0] } ?? v.subviews.flatMap { alle(art, in: $0) }
    }

    // MARK: L1

    /// Passt die Seite ganz hin, bleibt der Titel oben, gleich wer rollt. Ist sie zu lang, darf sie rollen.
    func testSeiteDiePasstBleibtOben() throws {
        for (breite, hoehe) in [(320.0, 420.0), (375, 480), (393, 620)] as [(CGFloat, CGFloat)] {
            for zeilen in [3, 40] {
                let seite = HTSeite {
                    VStack(spacing: 0) { ForEach(0..<zeilen, id: \.self) { _ in Color.gray.frame(height: 44) } }
                } fuss: { Button("Weiter") {}.frame(height: 52) }
                let fenster = zeigen(seite, breite: breite, hoehe: hoehe)
                defer { fenster.isHidden = true }
                let rolle = try XCTUnwrap(alle(UIScrollView.self, in: fenster).first)
                let anfang = -rolle.adjustedContentInset.top
                // Der Aufbau muss echt sein: Neben dem Knopf bleibt Platz, und nur die kurze Seite passt hinein.
                let sichtbar = rolle.bounds.height - rolle.adjustedContentInset.top - rolle.adjustedContentInset.bottom
                XCTAssertGreaterThan(sichtbar, 132, "\(breite)")
                XCTAssertEqual(rolle.contentSize.height <= sichtbar + 1, zeilen == 3, "\(breite), \(zeilen) Zeilen")
                rolle.setContentOffset(CGPoint(x: 0, y: anfang + 70), animated: false)
                warten(0.3)
                XCTAssertEqual(rolle.contentOffset.y, zeilen == 3 ? anfang : anfang + 70, accuracy: 0.6, "\(breite), \(zeilen) Zeilen, Inhalt \(rolle.contentSize.height) in \(rolle.bounds.height), Rand \(rolle.adjustedContentInset), Wächter \(alle(RollWaechter.Fuehler.self, in: rolle).count)")
            }
        }
        XCTAssertNil(RollWaechter.ziel(inhalt: 400, sichtbar: 400, stelle: -20, anfang: -20))
        XCTAssertEqual(RollWaechter.ziel(inhalt: 400, sichtbar: 400, stelle: 48, anfang: 0), 0)
        XCTAssertNil(RollWaechter.ziel(inhalt: 440, sichtbar: 400, stelle: 48, anfang: 0))
    }

    /// Gegenprobe: Ohne Wächter bleibt eine Seite, die ganz hinpasst, weggerollt stehen. Erst mit ihm kehrt sie zurück.
    func testOhneWaechterBliebeSieWeggerollt() throws {
        let rolle = UIScrollView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        rolle.contentInsetAdjustmentBehavior = .never
        let huelle = zeigen(Color.clear, breite: 375, hoehe: 480)
        defer { huelle.isHidden = true }
        try XCTUnwrap(huelle.rootViewController?.view).addSubview(rolle)
        rolle.contentSize = CGSize(width: 300, height: 200)
        rolle.setContentOffset(CGPoint(x: 0, y: 70), animated: false)
        warten(0.3)
        XCTAssertEqual(rolle.contentOffset.y, 70, accuracy: 0.6)
        rolle.addSubview(RollWaechter.Fuehler(frame: CGRect(x: 0, y: 0, width: 300, height: 200)))
        rolle.setContentOffset(CGPoint(x: 0, y: 71), animated: false)
        warten(0.3)
        XCTAssertEqual(rolle.contentOffset.y, 0, accuracy: 0.6)
        // Dasselbe in SwiftUI. Was es ohne Wächter tut, ist Sache von iOS: nur aufschreiben, im Protokoll nachzulesen.
        let blank = ScrollView { Color.gray.frame(height: 132) }.safeAreaInset(edge: .bottom) { Button("Weiter") {}.frame(height: 52) }
        let fenster = zeigen(blank, breite: 375, hoehe: 480)
        defer { fenster.isHidden = true }
        let frei = try XCTUnwrap(alle(UIScrollView.self, in: fenster).first), anfang = -frei.adjustedContentInset.top
        frei.setContentOffset(CGPoint(x: 0, y: anfang + 70), animated: false)
        warten(0.3)
        print("GEGENPROBE ohne Wächter: weggerollt um", frei.contentOffset.y - anfang)
    }

    // MARK: L2

    private final class FalschesVPN: VPNKonfiguration {
        var iosAuto = true
        var iosRegeln: [NEOnDemandRule] = []
        var iosName: String?

        var isEnabled = false
        var isOnDemandEnabled = false
        var onDemandRules: [NEOnDemandRule]?
        var protocolConfiguration: NEVPNProtocol?
        var localizedDescription: String?
        var connection: NEVPNConnection { NEVPNManager.shared().connection }

        func vonIOSLaden() async throws {
            try? await Task.sleep(nanoseconds: 20_000_000)
            isEnabled = true
            isOnDemandEnabled = iosAuto
            onDemandRules = iosRegeln
            localizedDescription = iosName
            protocolConfiguration = NEVPNProtocolIPSec()
        }

        func anIOSGeben() async throws {
            try? await Task.sleep(nanoseconds: 20_000_000)
            iosAuto = isOnDemandEnabled
            iosRegeln = onDemandRules ?? []
            iosName = localizedDescription
        }

        func ausIOSEntfernen() async throws { iosRegeln = [] }
    }

    private func eingerichtet(_ e: AutoSchutzEinstellungen) async -> (FalschesVPN, TunnelController) {
        let vpn = FalschesVPN()
        vpn.iosRegeln = AutoSchutzRegeln.regeln(e)
        vpn.iosName = KonfigName.text(fuer: home)
        let tunnel = TunnelController(eigenesVPN: vpn, wireGuard: { nil })
        await tunnel.laden()
        XCTAssertEqual(tunnel.eingerichteteID, home.id)
        return (vpn, tunnel)
    }

    /// „Trennen“ und gleich danach ein Schalter: Die Pause gilt weiter, und der Schalter kommt trotzdem an.
    func testSchalterGleichNachTrennenBeendetDiePauseNicht() async {
        let an = AutoSchutzEinstellungen(aktiv: true, vertrauteWLANs: ["Daheim"])
        let (vpn, tunnel) = await eingerichtet(an)
        var mobil = an
        mobil.mobilfunkSchuetzen = true
        let (ziel, neu) = (home, mobil)
        let a = Task { await tunnel.trennen() }
        await Task.yield()
        let b = Task { await TunnelBedienung.regelnSchreiben(neu, zuhause: [ziel], tunnel: tunnel) }
        await a.value
        await b.value
        XCTAssertFalse(vpn.iosAuto, "iOS verbindet nicht von selbst")
        XCTAssertTrue(tunnel.autoPausiert)
        XCTAssertTrue(AutoSchutzRegeln.verbindetImMobilfunk(vpn.iosRegeln))
        // Ausdrücklich beendet: Ein Schalter danach macht keine Pause daraus.
        let c = Task { await tunnel.pauseBeenden(autoSchutz: neu) }
        await Task.yield()
        let d = Task { await TunnelBedienung.regelnSchreiben(an, zuhause: [ziel], tunnel: tunnel) }
        await c.value
        await d.value
        XCTAssertTrue(vpn.iosAuto)
        XCTAssertFalse(tunnel.autoPausiert)
        // Schalter aus: nichts mehr da, was pausieren könnte.
        await tunnel.trennen()
        await TunnelBedienung.regelnSchreiben(nil, zuhause: [ziel], tunnel: tunnel)
        XCTAssertTrue(vpn.iosRegeln.isEmpty)
        XCTAssertFalse(tunnel.autoPausiert)
    }

    // MARK: L3

    /// In jeder Lage und Sprache: Nennt der Rat einen Knopf, dann den, der wirklich darunter steht.
    func testRatNenntNurDenKnopfDerDaIst() {
        let knoepfe = ["start.button.on", "start.button.retry", "start.button.reconnect", "start.button.stopconnect", "start.button.stop", "start.button.end"]
        for sprache in AppLanguageChoice.supported {
            UserDefaults.standard.set(sprache, forKey: AppLanguageChoice.storageKey)
            for sicherheit in [WLANSicherheit.offen, .wep, .wpaPersonal, .wpaEnterprise] {
                for portal in [AnmeldeseitenBefund.keine, .vermutet, .keinInternet] {
                    let b = WLANBefund(name: "Café", sicherheit: sicherheit, anmeldeseite: portal, zuhause: .adresseGefunden, vertraut: false)
                    for zustand in [TunnelZustand.aus, .nichtEingerichtet, .verbindet, .verbunden, .trennt] {
                        for (unterbrochen, fehler) in [(false, false), (true, false), (false, true)] {
                            var da: Set<String> = []
                            switch zustand {
                            case .aus, .nichtEingerichtet: da = [TunnelWippe.startKey(fehler: fehler)]
                            case .verbindet: da = unterbrochen ? ["start.button.reconnect", "start.button.stop"] : ["start.button.stopconnect"]
                            case .verbunden: da = ["start.button.end"]
                            case .trennt: da = []
                            }
                            let rat = WLANAnsicht.rat(b, zustand: zustand, unterbrochen: unterbrochen, fehler: fehler)
                            for key in knoepfe where !da.contains(key) {
                                // Nur in Anführungszeichen ist es ein Knopf und kein gewöhnliches Wort.
                                let genannt = ["„\(T(key))“", "“\(T(key))”", "„\(T(key))”", "«\(T(key))»", "‘\(T(key))’", "« \(T(key)) »", "«\u{00A0}\(T(key))\u{00A0}»"]
                                for g in genannt { XCTAssertFalse(rat.contains(g), "\(sprache) \(zustand) \(fehler): \(rat)") }
                            }
                            XCTAssertFalse(rat.contains("check."), rat)
                        }
                    }
                    let schritt = WLANAnsicht.mitKnopf(T("check.portal.step3.text"), zustand: .aus, fehler: true)
                    XCTAssertTrue(schritt.contains(T("start.button.retry")), schritt)
                }
            }
            let b = WLANBefund(name: "Café", sicherheit: .wpaPersonal, anmeldeseite: .keine, zuhause: .adresseGefunden, vertraut: false)
            XCTAssertTrue(WLANAnsicht.rat(b, zustand: .aus).contains(T("start.button.on")), sprache)
            XCTAssertTrue(WLANAnsicht.rat(b, zustand: .aus, fehler: true).contains(T("start.button.retry")), sprache)
            XCTAssertEqual(WLANAnsicht.rat(b, zustand: .verbindet), T("check.advice.building"))
        }
    }

    // MARK: L4

    private final class Ablagefach: ObservableObject { @Published var text = "" }

    private struct Probe: View {
        @ObservedObject var fach: Ablagefach
        var body: some View {
            TextField("", text: $fach.text, axis: .vertical)
                .autocorrectionDisabled()
                .background { OhneErsetzung(aktiv: false) }
                .frame(width: 200)
        }
    }

    /// Das sichtbare Kennwort ersetzt keine Zeichen, auch nicht nach dem Antippen, und kommt genau so an.
    func testSichtbaresKennwortOhneErsetzung() throws {
        let fach = Ablagefach()
        let fenster = zeigen(Probe(fach: fach), breite: 320, hoehe: 400)
        defer { fenster.isHidden = true }
        let feld = try XCTUnwrap(OhneErsetzung.Fuehler.felder(in: fenster).first)
        func pruefen(_ wo: String) {
            let t = feld as? UITextInputTraits
            XCTAssertEqual(t?.smartQuotesType, .no, wo)
            XCTAssertEqual(t?.smartDashesType, .no, wo)
            XCTAssertEqual(t?.smartInsertDeleteType, .no, wo)
        }
        pruefen("gleich")
        XCTAssertTrue(feld.becomeFirstResponder())
        warten(0.3)
        let eingabe = try XCTUnwrap(feld as? UITextInput)
        for z in "a\"b'c--d" { eingabe.insertText(String(z)) }
        warten(0.3)
        XCTAssertEqual(fach.text, "a\"b'c--d")
        pruefen("beim Schreiben")
        feld.resignFirstResponder()
    }

    /// Halb getippt, App verlassen, zurück, weiterschreiben: Das Feld geht wieder auf, sonst leerte iOS es beim ersten Buchstaben.
    func testKlartextNachDemZurueckkommen() {
        var k = Klartext<Int>()
        k.aufdecken(1)
        k.verlassen()
        XCTAssertTrue(k.offen.isEmpty, "in der App-Übersicht steht kein Kennwort")
        XCTAssertFalse(k.weiterschreiben(2, leer: false))
        XCTAssertTrue(k.weiterschreiben(1, leer: false))
        XCTAssertEqual(k.offen, [1])
        // Von Hand verdeckt bleibt verdeckt.
        k.verdecken(1)
        k.verlassen()
        XCTAssertFalse(k.weiterschreiben(1, leer: false))
        // Leer gibt es nichts zu verlieren.
        k.aufdecken(1)
        k.verlassen()
        XCTAssertFalse(k.weiterschreiben(1, leer: true))
        XCTAssertTrue(k.offen.isEmpty)
    }

    // MARK: Tür

    /// Offen und rot nur vor einer Anmeldeseite ohne Schutz. Hält die Notbremse, ist die Tür zu.
    func testTuerOffenNurOhneSchutz() {
        func lage(_ s: WLANSicherheit, _ notbremse: Bool, _ auto: TunnelBedienung.AutoStand) -> StartLage {
            StartLage(zustand: .aus, notbremse: notbremse,
                      befund: WLANBefund(name: "Hotel", sicherheit: s, anmeldeseite: .vermutet, zuhause: .adresseGefunden, vertraut: false), auto: auto)
        }
        XCTAssertEqual(lage(.offen, false, .aus).art, .tuer)
        XCTAssertEqual(lage(.offen, false, .aus).schutz?.istRot, true)
        XCTAssertEqual(lage(.wpaPersonal, false, .aus).schutz?.istRot, false)
        XCTAssertEqual(lage(.offen, true, .startetGleich).schutz, .angehalten)
        XCTAssertEqual(lage(.offen, true, .startetGleich).schutz?.istRot, false)
        for groesse in RoehrenGroesse.allCases where groesse != .bau && groesse != .mini {
            let m = groesse.masse, t = TuerSpalt(masse: m, anfang: 100)
            XCTAssertGreaterThan(t.punkt, 1, "\(groesse)")
            XCTAssertGreaterThan(t.mitte - t.punkt, 100 + m.strich / 2, "\(groesse)")
            XCTAssertLessThan(t.mitte + t.punkt, t.kante - m.strich / 2, "\(groesse)")
            XCTAssertLessThan(t.griff + m.punkt * 0.8, 100 + m.tuerBreite - m.strich / 2, "\(groesse)")
        }
        XCTAssertEqual(TuerSpalt(masse: RoehrenGroesse.gross.masse, anfang: 0).punkt, 6, "12 pt")
    }

    // MARK: Blick durch den Tunnel

    func testBlickDurchDenTunnel() {
        for (b, h) in [(280.0, 88.0), (335, 112), (353, 160), (400, 160)] as [(CGFloat, CGFloat)] {
            let o = BlickBild.ovale(CGSize(width: b, height: h))
            XCTAssertEqual(o.count, 4)
            for (aussen, innen) in zip(o, o.dropFirst()) { XCTAssertTrue(aussen.insetBy(dx: 3, dy: 2).contains(innen), "\(b) × \(h)") }
            XCTAssertGreaterThanOrEqual(o[0].minY, 1)
            XCTAssertLessThanOrEqual(o[0].maxY, h - 1)
        }
        XCTAssertEqual(BlickBild.ovale(CGSize(width: 353, height: 160))[3].width, 72, accuracy: 0.5)
        // Getrennt weder Grün noch Licht; von außen nach innen; das Licht erst, wenn alle geschlossen sind.
        for n in 0..<4 { XCTAssertEqual(BlickBild.zu(n, zeit: 0), 0); XCTAssertEqual(BlickBild.zu(n, zeit: 1), 1) }
        XCTAssertEqual(BlickBild.licht(0), 0)
        XCTAssertEqual(BlickBild.licht(1), 1, accuracy: 0.001)
        for i in 0...50 {
            let z = CGFloat(i) / 50
            XCTAssertGreaterThanOrEqual(BlickBild.zu(0, zeit: z), BlickBild.zu(3, zeit: z))
            if BlickBild.licht(z) > 0 { XCTAssertEqual(BlickBild.zu(3, zeit: z), 1, accuracy: 0.001) }
        }
    }

    // MARK: Licht an

    /// „Verbunden“ steht nur da, wenn der Tunnel steht und zu diesem Zuhause führt.
    func testErstesLichtNurWennEsStimmt() {
        for zustand in [TunnelZustand.aus, .nichtEingerichtet, .verbindet, .verbunden, .trennt] {
            for fehler in [false, true] {
                for vorbei in [false, true] {
                    XCTAssertEqual(ErstesLicht.von(zustand, fehler: fehler, liefSchon: false, vorbei: vorbei) == .steht, zustand == .verbunden)
                    XCTAssertEqual(ErstesLicht.von(zustand, fehler: fehler, liefSchon: true, vorbei: vorbei), .nurEingerichtet)
                }
            }
        }
        XCTAssertEqual(ErstesLicht.von(.aus, fehler: false, liefSchon: false, vorbei: false), .versucht)
        XCTAssertEqual(ErstesLicht.von(.aus, fehler: true, liefSchon: false, vorbei: false), .nichtJetzt)
        XCTAssertEqual(ErstesLicht.von(.aus, fehler: false, liefSchon: false, vorbei: true), .nichtJetzt)
        for l in ErstesLicht.allCases {
            XCTAssertEqual(l.titelKey == "setup.done.on", l == .steht)
            for key in [l.titelKey, l.satzKey].compactMap({ $0 }) { XCTAssertNotEqual(T(key), key) }
        }
        XCTAssertNil(EinrichtenAnsicht.stand(.fertig, bearbeiten: false))
    }

    // MARK: Erinnerung

    func testErinnerungAmAbend() throws {
        var k = Calendar(identifier: .gregorian)
        k.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        func zeit(_ tag: Int, _ stunde: Int, _ minute: Int) throws -> Date {
            try XCTUnwrap(k.date(from: DateComponents(year: 2026, month: 12, day: tag, hour: stunde, minute: minute)))
        }
        XCTAssertEqual(HeimErinnerung.zeitpunkt(ab: try zeit(27, 9, 0), kalender: k), try zeit(27, 19, 0))
        XCTAssertEqual(HeimErinnerung.zeitpunkt(ab: try zeit(27, 18, 50), kalender: k), try zeit(28, 19, 0), "nicht in zehn Minuten")
        XCTAssertEqual(HeimErinnerung.zeitpunkt(ab: try zeit(27, 22, 15), kalender: k), try zeit(28, 19, 0))
        for key in ["setup.remind", "setup.remind.off", "setup.remind.notif", "common.done"] { XCTAssertNotEqual(T(key), key) }
        XCTAssertTrue(T("setup.remind.on", "19:00").contains("19:00"))
    }
}
