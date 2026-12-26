import Network
import SwiftUI
import XCTest
@testable import Schaltpult

/// Nachgebaute Erlaubnis von iOS: je Zehntelsekunde, was die Leitung zeigt und ob die App vorn ist. Der letzte Eintrag gilt weiter.
private final class Lage: @unchecked Sendable {
    var folge: [(LocalAccess.Sight, Bool)]
    var schritt = -1
    var gewaehlt = 0
    init(_ folge: [(LocalAccess.Sight, Bool)]) { self.folge = folge }
    convenience init(_ sight: LocalAccess.Sight) { self.init([(sight, true)]) }
    var jetzt: (LocalAccess.Sight, Bool) { folge[max(0, min(schritt, folge.count - 1))] }
    func stelle(_ sight: LocalAccess.Sight) { folge = [(sight, true)]; schritt = -1 }
}

private final class Leitung: AccessLine {
    let lage: Lage
    init(_ lage: Lage) { self.lage = lage }
    var sight: LocalAccess.Sight { lage.jetzt.0 }
    func close() {}
}

@MainActor
private func richte(_ a: LocalAccess, _ lage: Lage, wlan: Bool = true) {
    a.neighbour = { wlan ? "192.0.2.254" : nil }
    a.dial = { _ in lage.gewaehlt += 1; return Leitung(lage) }
    a.isInFront = { lage.jetzt.1 }
    a.rest = { lage.schritt += 1; try? await Task.sleep(nanoseconds: 1_000_000) }
}

/// Fernseher zum Mitschreiben, erreichbar oder nicht, der auf Wunsch seinen Sender nennt.
private final class Geraet: TVClient, @unchecked Sendable {
    let device: TVDevice
    var erreichbar = true
    var keys: [TVKey] = []
    /// Was er auf die Frage nach dem Sender nacheinander sagt; der letzte Eintrag gilt weiter.
    var sender: [String?] = []
    init(_ device: TVDevice) { self.device = device }
    func connect(anew: Bool) async throws { if !erreichbar { throw TVError.notReachable } }
    func send(_ key: TVKey) async throws {
        if !erreichbar { throw TVError.notReachable }
        keys.append(key)
    }
    func type(_ text: String) async throws {}
    func station() async throws -> String? { sender.count > 1 ? sender.removeFirst() : sender.first ?? nil }
    func disconnect() {}
}

private final class Zahl: @unchecked Sendable { var n = 0 }
private func eigene() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

private func warte(_ bedingung: @escaping () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
    for _ in 0..<160 {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 50_000_000)
    }
    XCTFail("Bedingung nicht erfüllt", file: file, line: line)
}

/// V1: Woran Zapuno erkennt, dass iOS es nicht ins lokale Netzwerk lässt, und wann es das nur vermutet.
@MainActor
final class ErlaubnisTests: XCTestCase {
    func testFalltabelle() async {
        let zu = LocalAccess.Sight.blocked, still = LocalAccess.Sight.pending, da = LocalAccess.Sight.through
        func mal(_ n: Int, _ s: LocalAccess.Sight, vorn: Bool = true) -> [(LocalAccess.Sight, Bool)] { Array(repeating: (s, vorn), count: n) }
        let zeilen: [(String, [(LocalAccess.Sight, Bool)], LocalAccess.Verdict, LocalAccess.Verdict)] = [
            ("abgelehnt", mal(1, zu), .denied, .denied),
            ("abgelehnt, die Leitung braucht erst einen Moment", mal(4, still) + mal(1, zu), .denied, .denied),
            ("noch nicht gefragt, dann erlaubt", mal(5, zu) + mal(80, zu, vorn: false) + mal(1, da), .freed, .open),
            ("noch nicht gefragt, dann erlaubt, der Nachbar schweigt", mal(5, zu) + mal(80, zu, vorn: false) + mal(1, still), .freed, .open),
            ("noch nicht gefragt, dann abgelehnt", mal(5, zu) + mal(80, zu, vorn: false) + mal(1, zu), .denied, .denied),
            ("die Frage bleibt offen", mal(5, zu) + mal(1, zu, vorn: false), .maybe, .maybe),
            ("erlaubt", mal(1, da), .open, .open),
            ("erlaubt, aber der Fernseher ist aus", mal(1, still), .open, .open),
            ("mal so, mal so", Array(repeating: mal(3, zu) + mal(3, still), count: 20).flatMap { $0 }, .maybe, .maybe)
        ]
        for (was, folge, antwort, danach) in zeilen {
            let a = LocalAccess()
            richte(a, Lage(folge))
            let sagt = await a.ask()
            XCTAssertEqual(sagt, antwort, was)
            XCTAssertEqual(a.verdict, danach, was)
            XCTAssertEqual(a.isClosed, danach != .open, was)
        }
        // Ohne WLAN sagt eine Leitung nichts: Es wird keine geöffnet und nichts behauptet.
        let a = LocalAccess(), lage = Lage(.blocked)
        richte(a, lage, wlan: false)
        let ohne = await a.ask()
        XCTAssertEqual(ohne, .open)
        XCTAssertEqual(lage.gewaehlt, 0)
    }

    /// Zwei Sekunden am Stück, keine Zehntelsekunde früher.
    func testNieVorschnellAbgelehnt() async {
        XCTAssertGreaterThanOrEqual(LocalAccess.hold, 20)
        let a = LocalAccess()
        richte(a, Lage(Array(repeating: (LocalAccess.Sight.blocked, true), count: LocalAccess.hold - 1) + [(.through, true)]))
        let sagt = await a.ask()
        XCTAssertEqual(sagt, .freed)
    }

    /// Was iOS an der Leitung meldet (TN3179: `waiting` mit `localNetworkDenied`).
    func testZustandDerLeitung() {
        let zeilen: [(String, NWConnection.State, NWPath.UnsatisfiedReason?, LocalAccess.Sight)] = [
            ("abgelehnt", .waiting(.posix(.ENETDOWN)), .localNetworkDenied, .blocked),
            ("Bonjour: PolicyDenied", .waiting(.dns(-65570)), nil, .blocked),
            ("kein WLAN", .waiting(.posix(.ENETDOWN)), .notAvailable, .pending),
            ("niemand da", .waiting(.posix(.ETIMEDOUT)), nil, .pending),
            ("Absage vom Gerät", .waiting(.posix(.ECONNREFUSED)), nil, .through),
            ("verbunden", .ready, nil, .through),
            ("im Aufbau", .preparing, nil, .pending)
        ]
        for (was, zustand, grund, sicht) in zeilen { XCTAssertEqual(LocalAccess.sight(zustand, grund), sicht, was) }
    }

    private func aufbau(_ lage: Lage) -> (TVStore, AppNav, Connector) {
        let s = TVStore(defaults: eigene()) { Geraet($0) }, n = AppNav()
        richte(s.access, lage)
        s.search = { _ in [] }
        let c = Connector(store: s, nav: n) { false }
        c.onWifi = { true }
        c.breath = 0.02
        return (s, n, c)
    }

    private let kueche = FoundTV(host: "192.0.2.7", brand: .roku, name: "Küche", model: "")

    /// Abgelehnt: Die Suche hört gleich auf und sagt, warum. Kommt die Erlaubnis in den Einstellungen dazu, sucht sie von selbst weiter.
    func testSucheNenntDenGrundUndSuchtDanachWeiter() async throws {
        let lage = Lage(.blocked), (s, _, c) = aufbau(lage), tv = kueche
        c.scan = { _, _ in lage.jetzt.0 == .blocked ? [] : [tv] }
        c.search()
        try await warte { await c.phase == .nothing }
        XCTAssertTrue(c.isBlocked)
        XCTAssertFalse(c.wasStopped)
        XCTAssertEqual(s.access.key(or: "devices.none"), "err.access")
        // Zurück, ohne etwas geändert zu haben: Es bleibt dabei.
        c.pause()
        await c.resume()
        XCTAssertEqual(c.phase, .nothing)
        XCTAssertTrue(c.isBlocked)
        lage.stelle(.through)
        c.pause()
        await c.resume()
        try await warte { await c.phase == .found }
        XCTAssertEqual(c.found, [tv])
        XCTAssertFalse(c.isBlocked)
    }

    /// Ist die Erlaubnis da, bleibt es beim bisherigen Satz.
    func testNichtsGefundenOhneFalschenVorwurf() async throws {
        for sicht in [LocalAccess.Sight.through, .pending] {
            let (s, _, c) = aufbau(Lage(sicht))
            c.patience = 0.3
            c.scan = { _, _ in [] }
            c.search()
            try await warte { await c.phase == .nothing }
            XCTAssertFalse(c.isBlocked)
            XCTAssertEqual(s.access.key(or: "devices.none"), "devices.none")
        }
    }

    func testAdresseVonHand() async throws {
        let lage = Lage(.blocked), (s, _, c) = aufbau(lage), tv = kueche
        c.identify = { _ in lage.jetzt.0 == .blocked ? nil : tv }
        c.openAddress()
        c.check(address: "192.0.2.7")
        try await warte { await c.fault != nil }
        XCTAssertEqual(c.fault, T("err.access"))
        XCTAssertEqual(c.blockedAddress, "192.0.2.7")
        lage.stelle(.through)
        await c.resume()
        try await warte { await s.devices.count == 1 }
        XCTAssertEqual(s.current?.name, "Küche")
        XCTAssertNil(c.blockedAddress)
        // Erlaubt, aber dort antwortet niemand: der bisherige Satz, kein Weg in die Einstellungen.
        let (_, _, d) = aufbau(Lage(.pending))
        d.identify = { _ in nil }
        d.openAddress()
        d.check(address: "192.0.2.9")
        try await warte { await d.fault != nil }
        XCTAssertEqual(d.fault, T("devices.manual.fail"))
        XCTAssertNil(d.blockedAddress)
    }

    func testVerbinden() async throws {
        let lage = Lage(.blocked), n = AppNav()
        let s = TVStore(defaults: eigene()) { d in
            let g = Geraet(d)
            g.erreichbar = lage.jetzt.0 != .blocked
            return g
        }
        richte(s.access, lage)
        let c = Connector(store: s, nav: n) { false }, tv = kueche
        c.start(tv)
        try await warte { await c.step == .failed(tv, .notReachable) }
        XCTAssertEqual(s.sentence(.notReachable), T("err.access"))
        XCTAssertEqual(s.sentence(.denied), T("err.denied"), "eine Absage des Fernsehers bleibt eine")
        lage.stelle(.through)
        await c.resume()
        try await warte { await s.devices.count == 1 }
        try await warte { await c.step == nil }
        XCTAssertEqual(s.sentence(.notReachable), T("err.reach"))
    }

    /// „Prüfen“ und das Pult: der Grund statt „Bitte schalten Sie den Fernseher ein“, und es wird nicht vergeblich gesucht.
    func testPruefen() async throws {
        let lage = Lage(.blocked), suchen = Zahl()
        let s = TVStore(defaults: eigene()) { Geraet($0) }
        richte(s.access, lage)
        s.ownAddress = { "192.0.2.50" }
        s.isOpen = { _ in lage.jetzt.0 == .through }
        s.search = { _ in suchen.n += 1; return [] }
        s.add(TVDevice(name: "Küche", brand: .roku, host: "192.0.2.7"))
        await s.probe()
        XCTAssertEqual(s.link, .silent)
        XCTAssertEqual(s.silentSub, T("tv.access.sub"))
        let zu = await s.check()
        XCTAssertTrue(zu.needsSettings)
        XCTAssertEqual(zu.nextStepKey, "err.access")
        XCTAssertEqual(suchen.n, 0)
        lage.stelle(.through)
        await s.probe()
        XCTAssertEqual(s.link, .ready)
        let offen = await s.check()
        XCTAssertFalse(offen.needsSettings)
        XCTAssertFalse(s.access.isClosed)
        // Fernseher aus: der bisherige Satz.
        lage.stelle(.pending)
        let aus = await s.check()
        XCTAssertFalse(aus.needsSettings)
        XCTAssertEqual(aus.nextStepKey, "check.reach.fail")
        XCTAssertEqual(s.silentSub, T("tv.silent.sub"))
    }

    /// „Aus“ scheitert an der Erlaubnis: kein Blatt „Ist er ganz aus …“.
    func testAusOhneErlaubnis() async throws {
        let s = TVStore(defaults: eigene()) { d in
            let g = Geraet(d)
            g.erreichbar = false
            return g
        }
        richte(s.access, Lage(.blocked))
        s.add(TVDevice(name: "Küche", brand: .philips, host: "192.0.2.7"))
        s.press(.power)
        try await warte { await s.access.verdict == .denied }
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertNil(s.sheet)
        XCTAssertEqual(s.link, .silent)
    }

    func testTexteInAllenSprachen() throws {
        let namen = ["de": "Lokales Netzwerk", "en": "Local Network", "fr": "Réseau local", "es": "Red local", "it": "Rete locale", "pt": "Rede local", "nl": "Lokaal netwerk", "pl": "Sieć lokalna"]
        for code in AppLang.codes {
            let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
            for k in ["err.access", "err.access.maybe"] {
                let s = b.localizedString(forKey: k, value: "FEHLT", table: nil)
                XCTAssertTrue(s.contains(try XCTUnwrap(namen[code])), "\(code) \(k): so heißt der Schalter in iOS")
            }
            let kurz = b.localizedString(forKey: "tv.access.sub", value: "FEHLT", table: nil)
            XCTAssertLessThanOrEqual(Fit.width(kurz, 12, .medium), 2 * 131, "\(code): zwei Zeilen zwischen den Säulen")
            XCTAssertNotEqual(kurz, "FEHLT")
            let titel = b.localizedString(forKey: "search.access", value: "FEHLT", table: nil)
            XCTAssertLessThanOrEqual(Fit.width(titel, Fit.size([titel], in: 270, 26)), 270.5, "\(code) „\(titel)“")
        }
    }

    /// V2: Im Hintergrund, und solange iOS fragt, läuft die Zeit nicht. Zurück beginnt die Suche von vorn.
    func testSucheUeberlebtDenHintergrund() async throws {
        let lage = Lage(.through), (_, _, c) = aufbau(lage), runden = Zahl()
        c.patience = 0.6
        c.scan = { _, _ in runden.n += 1; return [] }
        c.search()
        try await warte { runden.n > 0 }
        c.pause()
        XCTAssertEqual(c.phase, .searching)
        XCTAssertEqual(c.progress(at: Date()), 0)
        try await Task.sleep(nanoseconds: 100_000_000)
        let stand = runden.n
        try await Task.sleep(nanoseconds: 900_000_000)
        XCTAssertEqual(c.phase, .searching, "„Nichts gefunden“ stünde da, obwohl nie gesucht wurde")
        XCTAssertLessThanOrEqual(runden.n, stand + 1, "im Hintergrund sucht nichts")
        await c.resume()
        XCTAssertLessThan(c.progress(at: Date()), 0.5, "die volle Zeit von vorn")
        try await warte { runden.n > stand + 1 }
        try await warte { await c.phase == .nothing }
        // Beendet oder abgebrochen: Die Rückkehr startet nichts.
        let danach = runden.n
        c.pause()
        await c.resume()
        XCTAssertEqual(c.phase, .nothing)
        XCTAssertEqual(runden.n, danach)
    }

    /// V2: Beim Wechsel des WLANs fehlt die Adresse nur kurz: Die Suche geht weiter.
    func testKurzOhneWlan() async throws {
        let (_, _, c) = aufbau(Lage(.through)), runden = Zahl(), fragen = Zahl(), tv = kueche
        c.onWifi = { fragen.n += 1; return fragen.n > 1 }
        c.scan = { _, _ in runden.n += 1; return runden.n > 2 ? [tv] : [] }
        c.search()
        try await warte { await c.phase == .found }
        XCTAssertEqual(runden.n, 3)
    }

    /// V3: „Abbrechen“ und „Nochmal suchen“ liegen übereinander. Der zweite Tipp eines Doppeltipps zählt nicht.
    func testDoppeltippHebtSichNichtAuf() async throws {
        let (_, _, c) = aufbau(Lage(.through))
        c.scan = { _, _ in [] }
        XCTAssertTrue(c.mayTap())
        c.search()
        XCTAssertFalse(c.mayTap())
        XCTAssertFalse(c.mayTap(now: Date().addingTimeInterval(0.3)))
        XCTAssertTrue(c.mayTap(now: Date().addingTimeInterval(0.7)))
        try await Task.sleep(nanoseconds: 700_000_000)
        XCTAssertTrue(c.mayTap())
        c.cancelSearch()
        XCTAssertFalse(c.mayTap(), "sonst begänne die Suche gleich wieder")
        XCTAssertTrue(c.mayTap(now: Date().addingTimeInterval(0.7)))
    }
}

/// Runde 12, 7: Umschalten ist zu sehen, aber nur, was der Fernseher selbst gemeldet hat.
@MainActor
final class SenderwechselTests: XCTestCase {
    private func pult(_ brand: TVBrand, _ sender: [String?]) async -> (TVStore, Geraet) {
        let d = TVDevice(name: "Küche", brand: brand, host: "192.0.2.1"), g = Geraet(d)
        g.sender = sender
        let s = TVStore(defaults: eigene()) { _ in g }
        s.search = { _ in [] }
        s.isOpen = { _ in true }
        s.zapPause = 0.05
        s.add(d)
        await s.probe()
        return (s, g)
    }

    func testZeigtGemeldeteSender() async throws {
        // Erst nennt er noch den alten, dann den neuen.
        let (s, g) = await pult(.philips, ["ARD", "ARD", "ZDF"])
        XCTAssertEqual(s.station, "ARD")
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "ARD", to: "ZDF", up: true) }
        XCTAssertEqual(s.tint, .channel)
        XCTAssertEqual(s.shown, "ZDF")
        XCTAssertEqual(s.said, "ZDF", "VoiceOver nennt den Sender")
        XCTAssertEqual(s.station, "ZDF")
        g.sender = ["ARD"]
        s.press(.channelDown)
        try await warte { await s.echo == .station(from: "ZDF", to: "ARD", up: false) }
        XCTAssertEqual(g.keys, [.channelUp, .channelDown], "gefragt, nichts zusätzlich gesendet")
    }

    func testNichtsErfinden() async throws {
        // Er verrät ihn nicht, oder es bleibt derselbe: „Sender vor“, keine Bewegung.
        for sender in [[nil], ["ARD"]] as [[String?]] {
            let (s, _) = await pult(.philips, sender)
            s.press(.channelUp)
            try await warte { await s.echo == .text(TVBrand.philips.word(.channelUp)) }
            try await Task.sleep(nanoseconds: 500_000_000)
            XCTAssertEqual(s.echo, .text(TVBrand.philips.word(.channelUp)))
        }
        // Marken ohne Auskunft werden nicht gefragt.
        let (r, _) = await pult(.roku, ["ARD", "ZDF"])
        XCTAssertNil(r.station)
        // War vorher keiner bekannt, wird der neue nur gemerkt.
        let (t, g) = await pult(.philips, [nil])
        g.sender = ["ZDF"]
        t.press(.channelUp)
        try await warte { await t.station == "ZDF" }
        XCTAssertEqual(t.echo, .text(TVBrand.philips.word(.channelUp)))
        // Nach Ziffern, Apps oder einer Pause kann er gewechselt haben.
        t.press(.digit1)
        try await warte { await t.station == nil }
        let (u, _) = await pult(.philips, ["ARD"])
        u.pause()
        XCTAssertNil(u.station)
    }

    /// Eine andere Taste geht vor: Die späte Meldung überdeckt ihre Antwort nicht.
    func testAndereTasteGehtVor() async throws {
        let (s, _) = await pult(.philips, ["ARD", "ZDF"])
        s.zapPause = 0.3
        s.press(.channelUp)
        try await warte { await s.echo != nil }
        s.press(.volumeUp)
        try await warte { await s.tint == .tone }
        try await warte { await s.station == "ZDF" }
        XCTAssertEqual(s.tint, .tone)
    }

    /// Am Ende der Bewegung und ohne sie steht genau der neue Name da, der alte und der Strich sind ganz draußen.
    func testWegDerNamen() {
        for up in [true, false] { for h in [CGFloat(56), 96, 138] {
            let ruhe = StationSlide<EmptyView>.offsets(1, height: h, up: up), los = StationSlide<EmptyView>.offsets(0, height: h, up: up), halb = StationSlide<EmptyView>.offsets(0.5, height: h, up: up)
            XCTAssertEqual(ruhe.new, 0)
            XCTAssertEqual(abs(ruhe.old), h)
            XCTAssertGreaterThanOrEqual(abs(ruhe.line), h / 2 + 1)
            XCTAssertEqual(los.old, 0)
            XCTAssertEqual(halb.line, 0)
            XCTAssertEqual(abs(halb.old - halb.new), h, accuracy: 0.01, "nie übereinander")
            XCTAssertEqual(halb.old < 0, up, "„vor“ schiebt nach oben")
        } }
        XCTAssertEqual(ShotArgs.way, 1)
    }

    func testBeispielSchaltetUm() async throws {
        let c = DemoClient(device: DemoClient.device)
        let name = { (n: Int) in T("pult.channel") + " \(n)" }
        for (tasten, n) in [([TVKey.channelUp], 2), ([.channelDown, .channelDown], 99), ([.digit1, .digit2, .ok], 12), ([.ok], 12)] {
            for t in tasten { try await c.send(t) }
            let sagt = try await c.station()
            XCTAssertEqual(sagt, name(n))
        }
    }

    func testAntwortenDerMarken() async throws {
        XCTAssertEqual(StationName.of(" ZDF HD ", number: "2"), "ZDF HD")
        XCTAssertEqual(StationName.of("", number: "2"), "2")
        XCTAssertEqual(StationName.of(nil, number: 7), "7")
        XCTAssertNil(StationName.of(nil, number: nil))
        for (antwort, name) in [(#"{"result":[{"source":"tv:dvbt","title":"Das Erste","dispNum":"001"}],"id":1}"#, "Das Erste"),
                                (#"{"result":[{"source":"extInput:hdmi","title":"HDMI 1"}],"id":1}"#, nil)] as [(String, String?)] {
            let tv = try FakeTV(.http { _, _ in (200, antwort) })
            let port = try await tv.start()
            defer { tv.stop() }
            let sagt = try await SonyClient(device: TVDevice(name: "t", brand: .sony, host: "localhost"), psk: "0", base: "http://localhost:\(port)").station()
            XCTAssertEqual(sagt, name)
        }
        let philips = try FakeTV(.http { request, _ in request.contains("activities/tv") ? (200, #"{"channel":{"preset":"2","name":"ZDF"}}"#) : (200, #"{"name":"TV"}"#) })
        let port = try await philips.start()
        defer { philips.stop() }
        let sagt = try await PhilipsClient(device: TVDevice(name: "t", brand: .philips, host: "localhost"), base: "http://localhost:\(port)").station()
        XCTAssertEqual(sagt, "ZDF")
    }
}

/// Runde 12: Größte Schrift, „Große Tasten“ und die kleinen iPhones, gerechnet in allen Sprachen.
@MainActor
final class Runde12MasseTests: XCTestCase {
    private func texte(_ code: String) throws -> (String) -> String {
        let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
        return { b.localizedString(forKey: $0, value: "FEHLT", table: nil) }
    }

    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (440, 956, 62)]

    /// 3: Auf 320 × 568 stehen in größter Schrift beide Preise ganz da, und darunter ist die erste Zeile des ersten Vorteils zu lesen.
    func testBeidePreiseUndDerErsteVorteil() {
        let k = PriceCard(CGSize(width: 320, height: 568), large: true)
        XCTAssertLessThanOrEqual(1.2 * (k.price + k.period), k.height - 16, "Betrag und Zeitraum passen hinein")
        // Kreuz, Titel (44 pt), zwei Preise; unten Preiszeile und Knopf mit ihren Rändern.
        let vorteil = 4 + 44 + 53 + 12 + 2 * k.height + PriceCard.gap(large: true) + 24
        let fuss: CGFloat = 10 + 41 + 8 + 74 + 4
        XCTAssertLessThanOrEqual(vorteil + 46, 568 - 20 - fuss - SoftBottom.height)
        for (w, h, _) in schirme { for large in [false, true] {
            let k = PriceCard(CGSize(width: w, height: h), large: large)
            XCTAssertGreaterThanOrEqual(k.height / 2, k.radius - 10)
            XCTAssertGreaterThanOrEqual(k.height, 84)
        } }
    }

    /// 4: Jedes Wort auf den Wippen ist größer als der Gerätename (20 pt), passt in seine Hälfte und mit dem Zeichen in ihre Höhe.
    func testWoerterAufDenGrossenTasten() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme { for large in [false, true] {
                let l = TafelLayout(size: CGSize(width: w, height: h), safeTop: top, large: large)
                let room = CGSize(width: l.volume.width / 2 - 28, height: l.volume.height - (l.small ? 44 : 60))
                for worte in [["tafel.quieter", "tafel.louder"], ["tafel.prev", "tafel.next"]] {
                    let look = RockerText.fit(worte.map(t), in: room, large: large), was = "\(code) \(w)x\(h) \(large) \(worte)"
                    XCTAssertGreaterThanOrEqual(look.size, l.small ? 19 : 20.5, was)
                    XCTAssertLessThanOrEqual(look.size * (look.two ? 2.4 : 1.2), room.height + 0.1, was)
                    for teil in worte.map(t).flatMap({ look.two ? $0.split(separator: " ").map(String.init) : [$0] }) {
                        XCTAssertLessThanOrEqual(Fit.width(teil, look.size), room.width + 0.5, "\(was) „\(teil)“")
                    }
                }
                // „Sender ändern“ ganz, wo es passt, sonst „Ändern“; nie abgeschnitten und nie auf dem Fernseher.
                let platz = TafelEdit.room(l), size: CGFloat = large ? 19 : 17
                let wort = TafelEdit.title(t("tafel.edit"), short: t("tafel.edit.short"), size: size, width: platz)
                XCTAssertLessThanOrEqual(Fit.width(wort, size), platz + 0.5, "\(code) \(w) „\(wort)“")
                for k in ["common.done", "tafel.lock.how"] { XCTAssertLessThanOrEqual(Fit.width(t(k), Fit.size([t(k)], in: platz, size, least: 0.65)), platz + 0.5, "\(code) \(k)") }
            } }
        }
    }

    /// Farbe und Namen bleiben im Rahmen des Fernsehers, auch wenn sie den ganzen Bildschirm füllen.
    func testNichtsRagtUeberDenRahmen() throws {
        let s = TVStore(defaults: eigene())
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        for e in [TVStore.Echo.volume(TVVolume(level: 100, max: 100)), .volume(TVVolume(level: 50, max: 100)), .station(from: "ARD", to: "ZDF", up: true), .text("ARD")] {
            s.show(e, .channel)
            if case .volume = e { s.show(e, .tone) }
            let bild = ImageRenderer(content: TVFace(size: CGSize(width: 125, height: 96), echo: 40, mark: 34).environment(s).padding(20))
            bild.scale = 1
            let cg = try XCTUnwrap(bild.cgImage)
            let c = try XCTUnwrap(CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            c.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
            let punkte = try XCTUnwrap(c.data).assumingMemoryBound(to: UInt8.self), zeile = (cg.height / 2 + 20) * cg.width * 4
            let deckt = { (x: Int) -> UInt8 in punkte[zeile + x * 4 + 3] }
            XCTAssertEqual(cg.width, 165)
            for x in [16, 17, 147, 148] { XCTAssertEqual(deckt(x), 0, "\(e) bei \(x)") }
            for x in [24, 140] { XCTAssertGreaterThan(deckt(x), 200, "\(e): der Schirm ist gefüllt") }
        }
    }

    /// 5: Alle Wörter der Reihe unter der Wischfläche sind gleich groß, keines wird kleiner gemacht, keines berührt das nächste.
    func testUntereReiheGleichGross() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for reihe in [["key.back", "key.home", "key.mute", "kb.play", "key.pause"], ["key.back", "key.home", "key.mute", "key.play"]] {
                for w in [CGFloat(304), 359, 377, 424] { for (base, weight) in [(CGFloat(16), UIFont.Weight.medium), (19, .semibold)] {
                    let worte = reihe.map(t), k = KeyColumns(worte, in: w, base, weight: weight), was = "\(code) \(w) \(base)"
                    XCTAssertGreaterThanOrEqual(k.size, 13, was)
                    XCTAssertLessThanOrEqual(k.widths.reduce(0, +), w + 0.5, was)
                    for (wort, breite) in zip(worte, k.widths) {
                        XCTAssertGreaterThanOrEqual(breite, 44, was)
                        for teil in wort.split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(teil, k.size, weight), breite - 5, "\(was) „\(teil)“") }
                    }
                } }
            }
        }
    }

    /// 5: Zimmer in den Fernsehern der Bezahlseite: drei verschiedene Namen, einzeilig, mindestens 14 pt. „Hallo“ passt zwischen die Säulen.
    func testNamenInDenFernsehern() throws {
        for code in AppLang.codes {
            let t = try texte(code), namen = Trio.rooms.map(t)
            XCTAssertEqual(Set(namen).count, 3, code)
            for w in [CGFloat(375), 393, 440] {
                let hoch = Trio.height(in: w - 50), punkte = try XCTUnwrap(Trio.points(namen, height: hoch))
                XCTAssertGreaterThanOrEqual(punkte, 14, "\(code) \(w)")
                for n in namen { XCTAssertLessThanOrEqual(Fit.width(n, punkte), hoch * 4 / 3 - 15.5, "\(code) „\(n)“") }
            }
            XCTAssertNil(Trio.points(namen, height: 36), "neben dem Kreuz ist kein Platz")
            for w in [CGFloat(168), 112] {
                let p = HelloTV.points(t("welcome.hello"), w)
                XCTAssertGreaterThanOrEqual(p, 14, "\(code) \(w)")
                XCTAssertLessThanOrEqual(Fit.width(t("welcome.hello"), p), w - 2 * HelloTV.pillar(w) - 15.5, code)
            }
        }
    }
}
