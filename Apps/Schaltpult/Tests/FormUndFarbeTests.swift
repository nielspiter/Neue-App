import XCTest
@testable import Schaltpult

/// Fernseher zum Mitschreiben: nimmt alles an oder wirft den vorgegebenen Fehler.
private final class Mitschrift: TVClient, @unchecked Sendable {
    let device: TVDevice
    var fehler: TVError?
    var keys: [TVKey] = []
    var stand: TVVolume? = TVVolume(level: 18, max: 100)
    init(_ device: TVDevice) { self.device = device }
    func connect(anew: Bool) async throws { if let fehler { throw fehler } }
    func send(_ key: TVKey) async throws { if let fehler { throw fehler }; keys.append(key) }
    func type(_ text: String) async throws {}
    func volume() async throws -> TVVolume? { stand }
    func disconnect() {}
}

private func eigene() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

private func warte(_ s: Double = 8, _ bedingung: @escaping () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
    for _ in 0..<Int(s * 20) {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 50_000_000)
    }
    XCTFail("Bedingung nicht erfüllt", file: file, line: line)
}

/// Alle Geräte und Schriftstufen: nichts überlappt, alles liegt auf dem Schirm, jede Tippfläche hat mindestens 44 pt.
final class MasseTests: XCTestCase {
    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [
        (375, 667, 20), (375, 700, 24), (375, 812, 50), (390, 844, 47), (393, 852, 59), (402, 874, 62), (430, 932, 59), (440, 956, 62), (820, 1180, 24)
    ]

    private func pruefe(_ felder: [(String, CGRect)], breite: CGFloat, hoehe: CGFloat, oben: CGFloat, _ was: String) {
        for (i, a) in felder.enumerated() {
            XCTAssertGreaterThanOrEqual(min(a.1.width, a.1.height), 44, "\(was) \(a.0)")
            XCTAssertTrue(a.1.minX >= 0 && a.1.maxX <= breite && a.1.minY >= oben && a.1.maxY <= hoehe, "\(was) \(a.0) liegt außerhalb: \(a.1)")
            for b in felder.dropFirst(i + 1) {
                XCTAssertFalse(a.1.insetBy(dx: 0.5, dy: 0.5).intersects(b.1.insetBy(dx: 0.5, dy: 0.5)), "\(was): \(a.0) \(a.1) liegt auf \(b.0) \(b.1)")
            }
        }
    }

    func testPult() {
        for (w, h, top) in schirme { for large in [false, true] {
            let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(w)x\(h) \(large ? "groß" : "")"
            let ecke = { (p: CGPoint) in CGRect(x: p.x - l.cornerSize.width / 2, y: p.y - 32, width: l.cornerSize.width, height: 64) }
            let kopf = CGRect(x: 24, y: l.headY - 22, width: l.width - 48, height: 44)
            let reihe = CGRect(x: 16, y: l.rowY - l.rowHeight / 2, width: l.width - 32, height: l.rowHeight)
            let ring = CGRect(x: l.ringMid.x - l.ring, y: l.ringMid.y - l.ring, width: 2 * l.ring, height: 2 * l.ring)
            let tv = CGRect(x: l.tv.minX, y: l.tv.minY, width: l.tv.width, height: l.tv.height * 1.1)
            let fest = [("Kopf", kopf), ("Sender", l.channel), ("Ton", l.volume), ("Fernseher", tv), ("Stumm", l.mute), ("Reihe", reihe)]
            pruefe(fest + [("Ring", ring)], breite: l.width, hoehe: h, oben: top, was)
            pruefe(fest + zip(["Quelle", "Ziffern", "Zurück", "Start"], l.corners.map(ecke)), breite: l.width, hoehe: h, oben: top, was)
            let farben = CGRect(x: 16, y: l.colorsY, width: l.width - 32, height: PultLayout.colorHeight)
            pruefe(fest + [("Zahlen", l.digits), ("Farben", farben)], breite: l.width, hoehe: h, oben: top, was)
            XCTAssertGreaterThanOrEqual(l.digits.height / 4, 44)
            // Die Ecktasten liegen neben dem runden Ring, nicht auf ihm.
            for e in l.corners.map(ecke) {
                let nah = CGPoint(x: min(max(l.ringMid.x, e.minX), e.maxX), y: min(max(l.ringMid.y, e.minY), e.maxY))
                XCTAssertGreaterThan(hypot(nah.x - l.ringMid.x, nah.y - l.ringMid.y), l.ring, was)
            }
            XCTAssertTrue(PillarMetrics.holdsNumberAndWord(l.pillarHeight), "\(was): „Ton“ steht immer unter der Zahl")
            // Ein Pfeil hat zwischen OK und Rand mindestens 44 pt.
            XCTAssertGreaterThanOrEqual(l.ring - l.ok, 44, was)
        } }
    }

    func testTafel() {
        for (w, h, top) in schirme { for large in [false, true] where !(large && h < 750) {
            let l = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large)
            let zurueck = CGRect(x: l.width / 2 - 110, y: l.backY - 28, width: 220, height: 56)
            let kopf = CGRect(x: l.width - 24 - 110, y: l.headY - 22, width: 110, height: 44)
            pruefe([("Schloss", kopf), ("Fernseher", l.tv), ("Ton", l.volume), ("Sender", l.channel), ("Aus", l.power), ("Zurück", zurueck)]
                   + l.circles.enumerated().map { ("Kreis \($0)", $1) }, breite: l.width, hoehe: h, oben: top, "Tafel \(w)x\(h) \(large)")
        } }
    }

    func testVorgabeBei393() {
        let l = PultLayout(size: CGSize(width: 393, height: 852), safeTop: 59, large: false)
        XCTAssertEqual(l.channel, CGRect(x: 16, y: 112, width: 108, height: 300))
        XCTAssertEqual(l.volume.minX, 269)
        XCTAssertEqual(l.mute, CGRect(x: 142.5, y: 348, width: 108, height: 64))
        XCTAssertEqual(l.tv.width, 125)
        XCTAssertEqual(l.tv.minY, 177, accuracy: 1)
        XCTAssertEqual(l.ringMid, CGPoint(x: 196.5, y: 588))
    }
}

/// Passen die Wörter aller acht Sprachen auf ihre Tasten?
@MainActor
final class WortTests: XCTestCase {
    private func texte(_ sprache: String) throws -> Bundle {
        try XCTUnwrap(Bundle.main.path(forResource: sprache, ofType: "lproj").flatMap(Bundle.init(path:)), sprache)
    }

    func testTastenwoerterPassen() throws {
        for code in AppLang.codes {
            let b = try texte(code)
            let t = { (k: String) in b.localizedString(forKey: k, value: "FEHLT", table: nil) }
            func passt(_ keys: [String], _ breite: CGFloat, _ groesse: CGFloat, _ gewicht: UIFont.Weight, _ least: CGFloat = 0.8) {
                let worte = keys.map(t), s = Fit.size(worte, in: breite, groesse, least: least, weight: gewicht)
                for w in worte {
                    XCTAssertNotEqual(w, "FEHLT", "\(code) \(keys)")
                    XCTAssertLessThanOrEqual(Fit.width(w, s, gewicht), breite + 0.5, "\(code) „\(w)“ in \(breite)")
                }
            }
            let ecken = ["key.source", "pult.digits", "key.back", "key.home"], reihe = ["tab.apps", "tab.tafel", "key.keyboard"]
            passt(ecken, 80, 15, .medium); passt(ecken, 90, 19, .semibold)
            passt(reihe, (375 - 32) / 3 - 8, 15, .medium); passt(reihe, (375 - 32) / 3 - 8, 19, .semibold)
            passt(["pult.channel"], 98, 17, .semibold); passt(["pult.channel"], 98, 26, .semibold)
            passt(["pult.volume.short"], 98, 17, .semibold); passt(["pult.volume.short"], 98, 26, .semibold)
            passt(["key.mute"], 62, 16, .semibold, 0.7); passt(["key.unmute"], 62, 16, .semibold, 0.7)
            passt(["pult.pair"], 82, 17, .semibold, 0.6); passt(["check.open"], 82, 17, .semibold, 0.6)
            for k in ["key.power", "tafel.power"] where Fit.width(t(k), 19) > 100 {
                for w in t(k).split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(w, Fit.size([w], in: 92, 17)), 92.5, "\(code) „\(w)“") }
            }
            passt(["tab.tafel"], 111, 28, .semibold, 0.5)
        }
    }

    /// Kurze Fehler stehen zwischen Fernseher und Stumm-Taste: höchstens zwei Zeilen in 13 pt.
    func testKurzeFehlerPassenInZweiZeilen() throws {
        let fehler: [TVError] = [.unsupportedKey, .denied, .timeout, .protocolError("x")]
        for code in AppLang.codes {
            let b = try texte(code)
            for e in fehler {
                XCTAssertFalse(e.isLong)
                let s = b.localizedString(forKey: e.messageKey, value: "FEHLT", table: nil), font = UIFont.systemFont(ofSize: 13, weight: .medium)
                let h = (s as NSString).boundingRect(with: CGSize(width: 137, height: 500), options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
                XCTAssertLessThanOrEqual(h, 2 * font.lineHeight + 1, "\(code) „\(s)“")
            }
        }
        for e in [TVError.noField, .unsupportedModel, .powerOff] { XCTAssertTrue(e.isLong) }
    }

    func testAlleSaetzeSindDa() {
        let fehler: [TVError] = [.noTV, .notReachable, .denied, .needsPairing, .unsupportedKey, .unsupportedModel, .noField, .powerOff, .timeout, .protocolError("")]
        let keys = fehler.map(\.messageKey) + AppNav.shortcuts(for: .lg).map(\.titleKey) + TVBrand.allCases.flatMap(Guide.steps)
            + ["check.wifi.off", "check.wifi.other", "check.reach.fail", "check.allow.fail", "check.allow.pending", "check.speed.slow",
               "a11y.ok", "a11y.warn", "a11y.fail", "a11y.pending", "ds.device.3", "me.free", "conf.high", "conf.mid", "conf.low"]
        for k in keys { XCTAssertNotEqual(T(k), k) }
    }

    func testZeilenImFernseher() {
        XCTAssertEqual(EchoText("ARD", size: 40), EchoText("ARD", size: 40))
        XCTAssertEqual(EchoText("ARD", size: 40).size, 40)
        XCTAssertEqual(EchoText("ARD Mediathek", size: 40).lines, ["ARD", "Mediathek"])
        XCTAssertEqual(EchoText("ARD Mediathek", size: 40).size, 21)
        XCTAssertEqual(EchoText("Sender vor", size: 40).lines, ["Sender", "vor"])
        XCTAssertEqual(EchoText("Sender vor", size: 40).size, 24)
        XCTAssertEqual(EchoText("Dokumentation", size: 40).lines, ["Dokumentation"], "ein Wort wird nie getrennt")
    }
}

final class SchiebenTests: XCTestCase {
    func testSechzehnPunktSindEinSchritt() {
        var s = SlideSteps(start: 1)
        XCTAssertEqual(s.move(10), 0, "Wackeln beim Tippen zählt nicht")
        XCTAssertEqual(s.move(17), 0, "der erste Schritt kam schon beim Berühren")
        XCTAssertEqual(s.move(50), 2)
        XCTAssertEqual(s.move(33), -1)
    }

    func testGegenrichtungGleichtDenErstenSchrittAus() {
        var s = SlideSteps(start: -1)
        XCTAssertEqual(s.move(16), 2, "unten angefasst, nach oben geschoben: am Ende ein Schritt lauter")
    }

    func testNachFesthaltenZaehltEsAbHier() {
        var s = SlideSteps(start: 1)
        s.held()
        XCTAssertEqual(s.move(16), 0)
        XCTAssertEqual(s.move(32), 1)
    }
}

/// Was die App weiß und was sie nur gesendet hat.
@MainActor
final class EhrlichTests: XCTestCase {
    private func pult(_ brand: TVBrand) -> (TVStore, Mitschrift) {
        let d = TVDevice(name: "Wohnzimmer", brand: brand, host: "192.0.2.1"), c = Mitschrift(d)
        let s = TVStore(defaults: eigene()) { _ in c }
        s.search = { _ in [] }
        s.add(d)
        return (s, c)
    }

    func testNachAusWirdNichtNochmalGesendet() async throws {
        let (s, c) = pult(.lg)
        s.press(.volumeUp)
        try await warte { await s.volume?.level == 18 }
        s.press(.power)
        try await warte { await s.echo == .off }
        XCTAssertNil(s.volume, "die Zahl ist weg")
        XCTAssertTrue(s.sentOff)
        await s.refreshVolume()
        XCTAssertNil(s.volume, "auch eine späte Meldung bringt sie nicht zurück")
        s.press(.power)
        XCTAssertEqual(s.sheet, .powerOn)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(c.keys.filter { $0 == .power }.count, 1, "nichts gesendet")
        // Jede andere Taste hebt das auf.
        s.sheet = nil
        s.press(.home)
        try await warte { c.keys.contains(.home) }
        s.press(.power)
        try await warte { c.keys.filter { $0 == .power }.count == 2 }
        XCTAssertNil(s.sheet)
    }

    func testWoEinschaltenGehtWirdImmerGesendet() async throws {
        let (s, c) = pult(.samsung)
        s.press(.power); s.press(.power)
        try await warte { c.keys == [.power, .power] }
        XCTAssertNil(s.sheet)
        XCTAssertEqual(s.shown, T("tafel.power"), "Zapuno weiß nicht, ob er an- oder ausging")
    }

    func testScheitertAusGiltEsNichtAlsAus() async throws {
        let (s, c) = pult(.philips)
        c.fehler = .notReachable
        s.press(.power)
        try await warte { await s.sheet == .error(.powerOff) }
        XCTAssertFalse(s.sentOff)
        XCTAssertNil(s.echo, "kein Echo, wenn nichts ankam")
        XCTAssertEqual(s.link, .silent)
    }

    func testTonAnNurWennGemeldet() async throws {
        let (s, c) = pult(.lg)
        c.stand = TVVolume(level: 18, max: 100, muted: true)
        s.press(.mute)
        try await warte { await s.volume?.muted == true }
        XCTAssertEqual(s.shown, T("key.mute"))
        let (r, stumm) = pult(.roku)
        stumm.stand = nil
        r.press(.mute)
        try await warte { await r.shown == T("key.mute") }
        XCTAssertNil(r.volume)
    }

    func testFehlerJeArt() async throws {
        let (s, c) = pult(.lg)
        c.fehler = .unsupportedKey
        s.press(.red)
        try await warte { await s.note == .unsupportedKey }
        XCTAssertEqual(s.link, .ready, "eine unbekannte Taste ist keine Störung")
        try await warte { await s.note == nil }
        c.fehler = .needsPairing
        s.press(.ok)
        try await warte { await s.link == .unpaired }
        XCTAssertNil(s.note)
        c.fehler = nil
        s.press(.ok)
        try await warte { await s.link == .ready }
        // LG lehnt einen Befehl ab, Samsung und Sony die ganze Verbindung.
        XCTAssertFalse(TVBrand.lg.asksPairing(after: .denied))
        XCTAssertTrue(TVBrand.samsung.asksPairing(after: .denied))
        XCTAssertTrue(TVBrand.sony.asksPairing(after: .denied))
    }

    /// S1: ohne Fernseher nie „nicht mehr gekoppelt“.
    func testOhneFernseher() async {
        let s = TVStore(defaults: eigene())
        s.press(.ok)
        XCTAssertEqual(s.lastError, .noTV)
        XCTAssertFalse(s.unpaired)
        let apps = await s.apps()
        XCTAssertEqual(apps, .failure(.noTV))
    }

    func testAbspielenKannAnhalten() {
        // Ein Befehl, der umschaltet …
        for b in [TVBrand.roku, .philips, .androidTV] { XCTAssertTrue(b.playToggles, b.rawValue); XCTAssertEqual(b.word(.play), T("key.play")) }
        XCTAssertEqual(Keymap.philips(.play), "PlayPause")
        XCTAssertEqual(Keymap.androidTV(.play), 85)
        XCTAssertEqual(Keymap.roku(.play), "Play")
        // … oder zwei getrennte Tasten, die genau das tun, was darauf steht.
        for b in [TVBrand.samsung, .lg, .sony] { XCTAssertFalse(b.playToggles, b.rawValue); XCTAssertEqual(b.word(.play), T("kb.play")) }
        XCTAssertEqual(Keymap.samsung(.pause), "KEY_PAUSE")
        XCTAssertEqual(Keymap.lgButton(.pause), "PAUSE")
        XCTAssertNotEqual(Keymap.sony(.pause), Keymap.sony(.play))
    }

    func testTastenSagenWasSieTun() {
        XCTAssertEqual(TVBrand.roku.word(.source), "HDMI 1")
        XCTAssertEqual(TVBrand.lg.word(.source), T("key.source"))
        XCTAssertEqual(TVBrand.lg.word(.power), T("key.power"))
        XCTAssertEqual(TVBrand.philips.word(.power), T("key.power"))
        XCTAssertEqual(TVBrand.sony.word(.power), T("tafel.power"))
        XCTAssertFalse(TVBrand.roku.hasColors)
    }

    func testTastgefuehl() {
        XCTAssertEqual(TVKey.ok.touch, .medium)
        XCTAssertEqual(TVKey.volumeUp.touch, .soft)
        XCTAssertEqual(TVKey.channelDown.touch, .rigid)
        XCTAssertEqual(TVKey.power.touch, .heavy)
        XCTAssertEqual(TVKey.digit5.touch, .light)
    }

    /// Das Wort „Abo“ steht nur bei dem, der eines hat.
    func testKaufzustand() {
        XCTAssertEqual(MeView.Plan(hasLifetime: true, isPremium: true, isTest: false), .once)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: true, isTest: false), .year)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: false, isTest: false), .free)
        XCTAssertEqual(MeView.Plan(hasLifetime: false, isPremium: false, isTest: true), .test)
        for k in ["me.once", "me.free", "me.free.left", "me.see", "me.restore"] { XCTAssertFalse(T(k).lowercased().contains("abo"), k) }
    }
}

final class KopplungTests: XCTestCase {
    /// S2: Einmal Schweigen kann Aufwachen sein, erst das zweite Mal heißt „neu koppeln“.
    func testSamsungSchweigtErstNurLangsam() async throws {
        let tv = try FakeTV(.socket { _ in [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "localhost"), base: "ws://localhost:\(port)", secret: { _ in "alt" })
        var fehler: [TVError] = []
        for _ in 0..<2 { do { try await c.send(.ok) } catch { fehler.append(error as? TVError ?? .notReachable) } }
        XCTAssertEqual(fehler, [.timeout, .needsPairing])
    }

    /// S3: Neu koppeln übergeht den alten Schlüssel, statt ihn vorher zu löschen.
    func testNeuKoppelnUebergehtDenSchluessel() async throws {
        let tv = try FakeTV(.socket { $0.contains("register") ? [#"{"type":"registered","id":"register_0","payload":{}}"#] : [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = LGClient(device: TVDevice(name: "t", brand: .lg, host: "localhost"), base: "ws://localhost:\(port)", secret: { _ in "alt" })
        try await c.connect()
        try await c.connect(anew: true)
        let fragen = tv.received.filter { $0.contains("register") }
        XCTAssertEqual(fragen.count, 2)
        XCTAssertTrue(fragen[0].contains("client-key"))
        XCTAssertFalse(fragen[1].contains("client-key"))
        c.disconnect()
    }

    func testKommaWirdPunkt() {
        XCTAssertEqual(LocalNet.typed("192,168,178,40"), "192.168.178.40")
        XCTAssertTrue(LocalNet.isValidIPv4(LocalNet.typed("192,168,178,40")))
        XCTAssertEqual(LocalNet.typed(" 10.0.0.5\n"), "10.0.0.5")
        XCTAssertFalse(LocalNet.isValidIPv4(LocalNet.typed("192,168,178")))
    }
}

@MainActor
final class SucheTests: XCTestCase {
    private func aufbau() -> (TVStore, AppNav, Connector) {
        let s = TVStore(defaults: eigene()) { Mitschrift($0) }, n = AppNav()
        return (s, n, Connector(store: s, nav: n) { false })
    }

    func testNichtsGefundenErstNachEinerWeile() async throws {
        let (_, _, c) = aufbau()
        c.patience = 1
        c.scan = { _ in [] }
        c.search()
        try await Task.sleep(nanoseconds: 400_000_000)
        XCTAssertEqual(c.phase, .searching)
        // „Jetzt ist er an“: Die Suche beginnt sofort neu und die Zeit auch.
        c.search()
        try await Task.sleep(nanoseconds: 700_000_000)
        XCTAssertEqual(c.phase, .searching)
        try await warte { await c.phase == .nothing }
    }

    func testTrefferErscheintSofortUndMitDerErwartetenMarke() async throws {
        let (s, n, c) = aufbau()
        n.expectedBrand = .roku
        c.scan = { [FoundTV(host: "192.0.2.7", brand: $0 ?? .lg, name: "Küche", model: "")] }
        c.search()
        try await warte(3) { await c.phase == .found }
        XCTAssertEqual(c.found.map(\.brand), [.roku])
        n.path = [.devices, .search]
        c.start(c.found[0])
        try await warte { await s.devices.count == 1 }
        try await warte { await c.step == nil }
        XCTAssertEqual(s.current?.name, "Küche")
        XCTAssertEqual(n.path, [], "zurück am Pult")
    }

    func testBeispielKostetNichtsZweiterFuehrtZurBezahlseite() async throws {
        let (s, n, c) = aufbau()
        c.addDemo()
        try await warte { await s.devices.count == 1 }
        s.add(TVDevice(name: "Bad", brand: .roku, host: "192.0.2.8"))
        c.addNew(FoundTV(host: "192.0.2.9", brand: .philips, name: "Zwei", model: ""))
        XCTAssertEqual(n.path, [.full])
        XCTAssertEqual(s.devices.count, 2)
    }

    func testSonyFragtNachDemSchluessel() {
        let (_, _, c) = aufbau()
        let tv = FoundTV(host: "192.0.2.9", brand: .sony, name: "Sony Bravia", model: "")
        c.start(tv)
        XCTAssertEqual(c.step, .code(tv))
        c.cancel()
        XCTAssertNil(c.step)
    }

    func testSeitenLiegenUebereinander() {
        let n = AppNav()
        n.open(.devices); n.open(.me); n.open(.full)
        n.open(.me)
        XCTAssertEqual(n.path, [.devices, .me], "keine Seite liegt doppelt")
        n.close(.devices)
        XCTAssertEqual(n.path, [])
    }
}

/// Wer die App schon benutzt, verliert nichts: gespeichert mit der vorigen Fassung, gelesen mit dieser.
@MainActor
final class AlteDatenTests: XCTestCase {
    func testAllesBleibt() async throws {
        let d = eigene(), a = "7E1F0A52-3B3C-4E1E-9A54-0C7E8C0B7C11", b = "11111111-2222-3333-4444-555555555555"
        let liste = #"[{"id":"\#(a)","name":"Wohnzimmer","brand":"lg","host":"192.168.1.5","model":"OLED65C3","year":2023,"serial":"u1","ownName":"LG webOS","lastSeen":756000000},"#
            + #"{"id":"\#(b)","name":"Oma","brand":"samsung","host":"192.168.1.6","model":""}]"#
        d.set(Data(liste.utf8), forKey: "schaltpult.devices")
        d.set(b, forKey: "schaltpult.current")
        d.set(["x", "y"], forKey: "schaltpult.appOrder.\(b)")
        d.set("y", forKey: "schaltpult.lastApp.\(b)")
        let s = TVStore(defaults: d)
        XCTAssertEqual(s.devices.map(\.name), ["Wohnzimmer", "Oma"])
        XCTAssertEqual(s.devices.map(\.brand), [.lg, .samsung])
        XCTAssertEqual(s.devices[0].serial, "u1")
        let current = try XCTUnwrap(s.current)
        XCTAssertEqual(current.name, "Oma")
        // Unter dieser Kennung liegt der Kopplungs-Schlüssel im Schlüsselbund.
        XCTAssertEqual(current.id.uuidString, b)
        XCTAssertEqual(s.appOrder(for: current), ["x", "y"])
        XCTAssertEqual(s.lastApp(for: current), "y")
        XCTAssertEqual(Prefs.favouritesKey, "schaltpult.favourites")
        XCTAssertEqual(Favourite.list(from: "1|ARD,2|ZDF,").map(\.name), ["ARD", "ZDF", ""])
        XCTAssertEqual(Prefs.stageKey, "core.stage", "die Begrüßung erscheint nicht noch einmal")
        XCTAssertEqual(AppLang.key, "app.language")
    }

    func testKaeufeHeissenWieVorher() {
        let k = AppRecipe.config.subscriptions
        XCTAssertEqual(k.yearlyID, "schaltpult.voll.yearly")
        XCTAssertEqual(k.oneTime.lifetimeID, "schaltpult.voll.lifetime")
        XCTAssertEqual(AppRecipe.config.freeScans, 3)
        XCTAssertEqual(TVStore.freeDevices, 1)
    }
}
