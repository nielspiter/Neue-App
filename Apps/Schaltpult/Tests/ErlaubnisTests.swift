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
    a.home = { wlan ? HomeNet(own: "192.0.2.50") : nil }
    a.dial = { _, _ in lage.gewaehlt += 1; return Leitung(lage) }
    a.watch = { lage.gewaehlt += 1; return Leitung(lage) }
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
    /// Nennt nach jedem Umschalten sofort den nächsten aus dieser Liste; leer: es gilt `sender`.
    var programm: [String] = []
    /// So lange braucht er für die Antwort auf die Frage nach dem Sender.
    var bedenkzeit: Double = 0
    /// So oft wurde er nach dem Sender gefragt.
    var gefragt = 0
    init(_ device: TVDevice) { self.device = device }
    func connect(anew: Bool) async throws { if !erreichbar { throw TVError.notReachable } }
    func send(_ key: TVKey) async throws {
        if !erreichbar { throw TVError.notReachable }
        keys.append(key)
        if [.channelUp, .channelDown].contains(key) && programm.count > 1 { programm.removeFirst() }
    }
    func type(_ text: String) async throws {}
    func launch(_ id: String) async throws { if !erreichbar { throw TVError.notReachable } }
    func station() async throws -> String? {
        gefragt += 1
        if bedenkzeit > 0 { try await Task.sleep(nanoseconds: UInt64(bedenkzeit * 1_000_000_000)) }
        if let jetzt = programm.first { return jetzt }
        return sender.count > 1 ? sender.removeFirst() : sender.first ?? nil
    }
    func disconnect() {}
}

private final class Zahl: @unchecked Sendable { var n = 0 }
private final class Rufe: @unchecked Sendable { var hosts: [String] = [] }
private func eigene() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

private func warte(_ bedingung: @escaping () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
    for _ in 0..<160 {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 50_000_000)
    }
    XCTFail("Bedingung nicht erfüllt", file: file, line: line)
}

/// So oft fragt ein Umschalten nach dem Sender: einmal vorher, viermal danach.
private let runde = 5

/// Was über die nachgebauten Leitungen ging.
private actor Leitungsbuch {
    private(set) var aufbauten = 0
    private(set) var gesendet: [String] = []
    func baut() { aufbauten += 1 }
    func sendet(_ text: String) { gesendet.append(text) }
}

/// Leitung zum LG, deren Aufbau 1 s dauert und sich wie die echte nicht abbrechen lässt.
private actor ZaeheLeitung: TVLine {
    private let buch: Leitungsbuch
    private var steht = false
    private var antworten: [TVMessage] = []
    init(_ buch: Leitungsbuch) { self.buch = buch }
    var isOpen: Bool { steht }
    func start() async throws {
        await buch.baut()
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in DispatchQueue.global().asyncAfter(deadline: .now() + 1) { c.resume() } }
        steht = true
    }
    func alive() async -> Bool { steht }
    func send(_ text: String) async throws {
        await buch.sendet(text)
        let o = TVMessage(text: text).object, id = o["id"] as? String ?? ""
        let art = o["type"] as? String == "register" ? "registered" : "response"
        antworten.append(TVMessage(text: #"{"type":"\#(art)","id":"\#(id)","payload":{"returnValue":true,"channelName":"ZDF"}}"#))
    }
    func wait(seconds: Double, _ match: @escaping @Sendable (TVMessage) -> Bool) async throws -> TVMessage {
        guard !Task.isCancelled, let i = antworten.firstIndex(where: match) else { throw TVError.timeout }
        return antworten.remove(at: i)
    }
    nonisolated func close() {}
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
        // Dieselben Fälle am Fernseher selbst, an einem Fernseher unter .1, an den Leitungen der Suche und an ein paar Nachbarn.
        let ziele: [LocalAccess.Target] = [.tv(host: "192.0.2.7", port: 8060), .tv(host: "192.0.2.1", port: 8060), .search, .neighbours]
        for ziel in ziele { for (fall, folge, antwort, danach) in zeilen {
            let a = LocalAccess(), was = "\(fall) \(ziel)"
            richte(a, Lage(folge))
            let sagt = await a.ask(ziel)
            XCTAssertEqual(sagt, antwort, was)
            XCTAssertEqual(a.verdict, danach, was)
            XCTAssertEqual(a.isClosed, danach != .open, was)
            XCTAssertEqual(a.isProven, folge.last?.0 == .through, was)
        } }
        // Ohne WLAN sagt eine Leitung nichts: Es wird keine geöffnet und nichts behauptet.
        let a = LocalAccess(), lage = Lage(.blocked)
        richte(a, lage, wlan: false)
        for ziel in ziele {
            let ohne = await a.ask(ziel)
            XCTAssertEqual(ohne, .open)
        }
        XCTAssertEqual(lage.gewaehlt, 0)
    }

    /// Eine Welt aus einzelnen Geräten: was die Leitung zu jeder Adresse zeigt; alle übrigen zeigen `rest`.
    private func welt(_ geraete: [String: LocalAccess.Sight], rest: LocalAccess.Sight, router: Set<String> = []) -> (LocalAccess, () -> [String]) {
        let a = LocalAccess(), gerufen = Rufe()
        a.home = { HomeNet(own: "192.0.2.50", exempt: router) }
        a.dial = { host, _ in gerufen.hosts.append(host); return Leitung(Lage(geraete[host] ?? rest)) }
        a.isInFront = { true }
        a.rest = { try? await Task.sleep(nanoseconds: 1_000_000) }
        return (a, { gerufen.hosts })
    }

    /// W1: Der Router ist meist auch der DNS-Server und von der Erlaubnis ausgenommen (TN3179). Kommt die Leitung zu ihm durch oder bleibt sie
    /// stumm, während die Nachbarn gesperrt sind, fehlt die Erlaubnis.
    func testRouterBeweistNichts() async {
        let fernseher = LocalAccess.Target.tv(host: "192.0.2.7", port: 3001), alsRouter = LocalAccess.Target.tv(host: "192.0.2.1", port: 3001)
        for router in [LocalAccess.Sight.through, .pending] {
            for ziel in [fernseher, alsRouter, .neighbours] {
                let (a, gerufen) = welt(["192.0.2.1": router], rest: .blocked), sagt = await a.ask(ziel)
                XCTAssertEqual(sagt, .denied, "Router \(router), gefragt \(ziel)")
                XCTAssertFalse(a.isProven)
                XCTAssertTrue(ziel == alsRouter || !gerufen().contains("192.0.2.1"), "der Router wird gar nicht erst gefragt")
            }
        }
        // Nur der Router ist im Netz, die Erlaubnis ist da: nicht abgelehnt, aber auch nicht bewiesen.
        for ziel in [fernseher, alsRouter, .neighbours] {
            let (a, _) = welt(["192.0.2.1": .through], rest: .pending), sagt = await a.ask(ziel)
            XCTAssertEqual(sagt, .open)
            XCTAssertFalse(a.isProven, "\(ziel)")
        }
        // Der Fernseher steht unter .1, ein Nachbar antwortet: bewiesen.
        let (b, _) = welt([:], rest: .through), sagt = await b.ask(alsRouter)
        XCTAssertEqual(sagt, .open)
        XCTAssertTrue(b.isProven)
        // Ein eigener DNS-Server unter fremder Adresse kommt durch: Eine einzige gesperrte Leitung zählt trotzdem.
        let (c, _) = welt(["192.0.2.51": .through], rest: .blocked), dns = await c.ask(.neighbours)
        XCTAssertEqual(dns, .denied)
        // Gemeint ist immer der Fernseher selbst, mit seinem Anschluss.
        let (d, gerufen) = welt([:], rest: .pending)
        await d.ask(fernseher)
        XCTAssertEqual(gerufen(), ["192.0.2.7"])
    }

    func testWerDieErlaubnisBeweist() {
        let netz = HomeNet(own: "192.168.178.23", exempt: ["192.168.178.9"])
        for (host, ja) in [("192.168.178.40", true), ("192.168.178.1", false), ("192.168.178.254", false), ("192.168.178.9", false), ("192.168.178.23", false), ("192.168.1.40", false), ("localhost", false)] {
            XCTAssertEqual(netz.proves(host), ja, host)
        }
        XCTAssertEqual(netz.sample.count, 6)
        XCTAssertTrue(netz.sample.allSatisfy(netz.proves))
        XCTAssertTrue(HomeNet(own: "10.0.0.1").sample.allSatisfy(netz.proves) == false)
        XCTAssertEqual(Set(HomeNet(own: "10.0.0.2").sample), ["10.0.0.3", "10.0.0.4", "10.0.0.5", "10.0.0.6", "10.0.0.7", "10.0.0.8"])
        // Antwortet der Fernseher selbst, zählt dieselbe Regel.
        let a = LocalAccess()
        a.home = { netz }
        a.opened("192.168.178.1")
        XCTAssertFalse(a.isProven)
        a.opened("192.168.178.40")
        XCTAssertTrue(a.isProven)
    }

    /// Die Leitungen der Suche: Sie baut in 6 s zu allen Nachbarn auf, und jede schreibt mit.
    func testLeitungenDerSuche() async throws {
        let l = SearchLines(), netz = HomeNet(own: "192.0.2.50")
        l.begin(netz)
        XCTAssertEqual(l.sight, .pending)
        l.note("192.0.2.1", .through)
        XCTAssertEqual(l.sight, .pending, "der Router")
        l.note("192.0.2.3", .blocked)
        l.note("192.0.2.5", .through)
        XCTAssertEqual(l.sight, .blocked, "ausgenommen, während andere gesperrt sind")
        XCTAssertFalse(l.isProven)
        l.note("192.0.2.1", .pending, ended: true)
        l.note("192.0.2.4", .pending)
        XCTAssertEqual(l.sight, .blocked)
        // Erlaubt: Die nächste Leitung geht ohne Sperre zu Ende, eine andere kommt durch.
        l.note("192.0.2.4", .pending, ended: true)
        XCTAssertEqual(l.sight, .pending)
        l.note("192.0.2.5", .through)
        XCTAssertEqual(l.sight, .through)
        XCTAssertTrue(l.isProven)
        // Eine neue Suche vergisst die Lage, nicht den Beweis; eine Sperre widerlegt ihn.
        l.begin(netz)
        XCTAssertEqual(l.sight, .pending)
        XCTAssertTrue(l.isProven)
        l.note("192.0.2.3", .blocked)
        XCTAssertFalse(l.isProven)
        // Eine echte Leitung schreibt mit; unter .1 beweist sie nichts.
        let tv = try FakeTV(.silent), port = try await tv.start(), m = SearchLines()
        defer { tv.stop() }
        m.begin(HomeNet(own: "127.0.0.9"))
        let offen = await TVFinder.isOpen(host: "127.0.0.1", port: port, timeout: 2, lines: m)
        XCTAssertTrue(offen)
        XCTAssertFalse(m.isProven)
    }

    /// Zwei Sekunden am Stück, keine Zehntelsekunde früher.
    func testNieVorschnellAbgelehnt() async {
        XCTAssertGreaterThanOrEqual(LocalAccess.hold, 20)
        let a = LocalAccess()
        richte(a, Lage(Array(repeating: (LocalAccess.Sight.blocked, true), count: LocalAccess.hold - 1) + [(.through, true)]))
        let sagt = await a.ask(.search)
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
            // Hat kein Gerät geantwortet, ist die Erlaubnis nicht bewiesen: Sie steht als mögliche Ursache dabei.
            XCTAssertEqual(c.hintsAccess, sicht == .pending)
        }
        // Ohne WLAN liegt es daran, und wer selbst abbricht, bekommt keinen Rat.
        let (_, _, ohne) = aufbau(Lage(.pending))
        ohne.onWifi = { false }
        ohne.scan = { _, _ in [] }
        ohne.search()
        try await warte { await ohne.phase == .nothing }
        XCTAssertFalse(ohne.hintsAccess)
        let (_, _, ab) = aufbau(Lage(.pending))
        ab.scan = { _, _ in [] }
        ab.search()
        ab.cancelSearch()
        XCTAssertFalse(ab.hintsAccess)
    }

    /// W1: Der Weg in die Einstellungen steht auch da, wenn nichts erkannt wurde. Zurück beginnt die Suche von selbst, sonst nicht.
    func testHinweisFuehrtInDieEinstellungen() async throws {
        let (_, _, c) = aufbau(Lage(.pending)), tv = kueche, da = Zahl()
        c.patience = 0.3
        c.scan = { _, _ in da.n > 0 ? [tv] : [] }
        c.search()
        try await warte { await c.phase == .nothing }
        XCTAssertTrue(c.hintsAccess)
        da.n = 1
        c.pause()
        await c.resume()
        XCTAssertEqual(c.phase, .nothing, "nur kurz weg gewesen")
        XCTAssertFalse(c.leavesForSettings(), "zweiter Tipp eines Doppeltipps")
        try await Task.sleep(nanoseconds: 700_000_000)
        XCTAssertTrue(c.leavesForSettings())
        c.pause()
        await c.resume()
        try await warte { await c.phase == .found }
        XCTAssertFalse(c.hintsAccess)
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
            for k in ["err.access", "err.access.maybe", "search.hint", "search.access.how"] {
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
        s.zapRush = 0
        // Ein stockender Mac verpasste die 0,3 s, und der alte Sender fehlte. Die Frist selbst prüft `testTasteWartetNichtAufDenNamen`.
        s.zapAsk = 60
        // Anzeigen bleiben stehen, bis eine neue kommt: Wie lange sie wirklich dauern, prüft `testSenderVorStehtGenau`.
        s.fadeSleep = { _ in try await Task.sleep(for: .seconds(600)) }
        s.add(d)
        await s.probe()
        return (s, g)
    }

    /// Es blieb bei „Sender vor“, zu sehen und gesagt.
    private func nurGesendet(_ s: TVStore, _ warum: String = "", line: UInt = #line) {
        let wort = TVBrand.philips.word(.channelUp)
        XCTAssertEqual(s.echo, .text(wort), warum, line: line)
        XCTAssertEqual(s.said, T("a11y.sent", wort), warum, line: line)
    }

    func testZeigtGemeldeteSender() async throws {
        // Er nennt immer den, der läuft, egal wie oft gefragt wird. Eine Liste einzelner Antworten verschöbe sich um eine, wenn beim zweiten
        // Druck noch eine Nachfrage vom ersten unterwegs ist.
        let (s, g) = await pult(.philips, ["ARD"])
        g.programm = ["ARD", "ZDF", "ARD"]
        XCTAssertEqual(s.station, "ARD")
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "ARD", to: "ZDF", up: true) }
        XCTAssertEqual(s.tint, .channel)
        XCTAssertEqual(s.shown, "ZDF")
        XCTAssertEqual(s.said, "ZDF", "VoiceOver nennt den Sender")
        XCTAssertEqual(s.station, "ZDF")
        s.press(.channelDown)
        try await warte { await s.echo == .station(from: "ZDF", to: "ARD", up: false) }
        XCTAssertEqual(g.keys, [.channelUp, .channelDown], "gefragt, nichts zusätzlich gesendet")
    }

    /// E1: Solange eine App läuft, die Zapuno gestartet hat, liegt beim Steuern „Pause“, danach „Abspielen“. Nur Befehle, die die Marke hat.
    func testPauseSolangeEineAppLaeuft() async throws {
        for brand in [TVBrand.samsung, .lg, .roku, .sony, .philips, .androidTV] {
            let (s, g) = await pult(brand, [nil])
            XCTAssertNil(s.pauseKey, "\(brand): Fernsehbild")
            let an = await s.launch(TVApp(id: "1", name: "Mediathek"))
            XCTAssertTrue(an, "\(brand)")
            XCTAssertEqual(s.playback, .playing, "\(brand)")
            // Wo es nur einen Befehl für beides gibt, ist es immer derselbe.
            let erste: TVKey = brand.playToggles ? .play : .pause
            XCTAssertEqual(s.pauseKey, erste, "\(brand)")
            s.press(erste)
            try await warte { await g.keys.count == 1 }
            try await warte { await s.pauseKey == .play }
            s.press(.play)
            try await warte { await g.keys.count == 2 }
            try await warte { await s.playback == .playing }
            XCTAssertEqual(g.keys, [erste, .play], "\(brand)")
            XCTAssertEqual(s.pauseKey, erste, "\(brand)")
            // Zurück zum Fernsehbild oder auf die Startseite: wieder Ziffern bzw. „Info“.
            for ende in [TVKey.source, .home] {
                _ = await s.launch(TVApp(id: "1", name: "Mediathek"))
                XCTAssertNotNil(s.pauseKey, "\(brand)")
                s.press(ende)
                try await warte { await s.pauseKey == nil }
                XCTAssertNil(s.playback, "\(brand) \(ende)")
            }
            s.pause()
        }
        // Z3: Mit einzelnen Ziffern gibt man in der App die PIN eines Profils ein: „Pause“ bleibt. Ein Lieblingssender beendet sie.
        let (s, g) = await pult(.samsung, [nil])
        _ = await s.launch(TVApp(id: "1", name: "Mediathek"))
        s.press(.digit1)
        s.press(.digit2)
        try await warte { await g.keys.count == 2 }
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertEqual(s.pauseKey, .pause)
        s.tune("7", name: "KiKA")
        try await warte { await s.pauseKey == nil }
        try await warte { await g.keys.count == 4 }
        // Umschalten oder ein anderer Fernseher beendet sie auch.
        _ = await s.launch(TVApp(id: "1", name: "Mediathek"))
        s.press(.channelUp)
        try await warte { await s.pauseKey == nil }
        _ = await s.launch(TVApp(id: "1", name: "Mediathek"))
        XCTAssertNotNil(s.pauseKey)
        let zweiter = TVDevice(name: "Bad", brand: .samsung, host: "192.0.2.2")
        s.add(zweiter)
        s.select(zweiter.id)
        XCTAssertNil(s.pauseKey)
        s.pause()
    }

    func testNichtsErfinden() async throws {
        // Er verrät ihn nicht, oder es bleibt derselbe: „Sender vor“, keine Bewegung.
        for sender in [[nil], ["ARD"]] as [[String?]] {
            let (s, _) = await pult(.philips, sender)
            s.press(.channelUp)
            try await warte { await s.echo == .text(TVBrand.philips.word(.channelUp)) }
            try await Task.sleep(nanoseconds: 500_000_000)
            nurGesendet(s)
        }
        // Marken ohne Auskunft werden nicht gefragt.
        let (r, _) = await pult(.roku, ["ARD", "ZDF"])
        XCTAssertNil(r.station)
        // War vorher keiner bekannt, wird der neue nur gemerkt, und erst, wenn der Fernseher sicher umgeschaltet hat.
        let (t, g) = await pult(.philips, [nil])
        t.zapLate = 0.2
        g.sender = ["ZDF"]
        t.press(.channelUp)
        try await warte { await t.station == "ZDF" }
        nurGesendet(t)
        // Nach Ziffern, Apps oder einer Pause kann er gewechselt haben.
        t.press(.digit1)
        try await warte { await t.station == nil }
        let (u, _) = await pult(.philips, ["ARD"])
        u.pause()
        XCTAssertNil(u.station)
    }

    /// W2: Schnell durchgeschaltet: Welchen Sender er gerade nennt, ist nicht sicher. „Sender vor“ bleibt stehen, der letzte wird gemerkt.
    func testSchnellesZappen() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        s.zapRush = 2.5
        // Stockt der Mac, klärt erst das späte Nachsehen, was läuft.
        s.zapLate = 1.5
        let start = Date()
        s.press(.channelUp, now: start)
        try await warte { await s.echo != nil }
        g.sender = ["ZDF", "ZDF", "3sat"]
        s.press(.channelUp, now: start.addingTimeInterval(0.6))
        try await warte { await s.station == "3sat" }
        nurGesendet(s, "„ARD → ZDF“ wäre falsch, es läuft 3sat")
        XCTAssertNotEqual(s.said, "ZDF")
        // Danach in Ruhe: wieder mit beiden Namen.
        g.programm = ["3sat", "KiKA"]
        s.press(.channelUp, now: start.addingTimeInterval(9))
        try await warte { await s.echo == .station(from: "3sat", to: "KiKA", up: true) }
    }

    /// W2: Ein langsamer Fernseher nennt erst noch den alten Sender. Nennt er bis zuletzt keinen anderen, ist der neue unbekannt.
    func testLangsamerFernseher() async throws {
        let (s, _) = await pult(.philips, ["ARD", "ARD", "ARD", "ARD", "ZDF"])
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "ARD", to: "ZDF", up: true) }
        let (t, g) = await pult(.philips, ["ARD"])
        var bisher = g.gefragt
        t.press(.channelUp)
        try await warte { [bisher] in g.gefragt >= bisher + runde }
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertNil(t.station, "sonst stünde beim nächsten Druck der Sender davor da")
        // Ein einzelner Name genügt nicht: Er muss ihn zweimal nennen.
        g.sender = ["ARD", "ZDF", "3sat", "KiKA", "arte"]
        bisher = g.gefragt
        t.press(.channelUp)
        try await warte { [bisher] in g.gefragt >= bisher + runde }
        try await Task.sleep(nanoseconds: 100_000_000)
        nurGesendet(t)
        XCTAssertNil(t.station)
    }

    /// W2: Zwischendurch hat jemand mit der alten Fernbedienung auf RTL geschaltet.
    func testMitDerAltenFernbedienungUmgeschaltet() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        g.sender = ["RTL", "RTL", "SAT.1"]
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "RTL", to: "SAT.1", up: true) }
        XCTAssertEqual(s.said, "SAT.1")
        // Er nennt RTL sogar zweimal, bevor er umschaltet: Das wird berichtigt.
        let (t, h) = await pult(.philips, ["ARD"])
        h.sender = ["RTL", "RTL", "RTL", "SAT.1"]
        t.press(.channelUp)
        try await warte { await t.echo == .station(from: "RTL", to: "SAT.1", up: true) }
        XCTAssertEqual(t.station, "SAT.1")
        // Nach einer halben Minute gilt der gemerkte Name nicht mehr.
        XCTAssertEqual(t.stationLife, 30)
        t.stationLife = 0.05
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertNil(t.station)
        h.sender = ["VOX"]
        let bisher = h.gefragt
        t.press(.channelUp)
        try await warte { h.gefragt >= bisher + runde }
        try await Task.sleep(nanoseconds: 100_000_000)
        nurGesendet(t)
    }

    /// X1: Der alte Sender ist nicht bekannt, und der Fernseher braucht länger als vier Nachfragen. „ARD“ kann noch der alte sein: Er wird
    /// weder gezeigt noch gemerkt, auch nicht beim nächsten Druck. Später wird in Ruhe einmal nachgesehen.
    func testUnbekannterAlterSender() async throws {
        let (s, g) = await pult(.philips, [nil])
        XCTAssertEqual(s.zapLate, 6)
        for sender in ["ARD", "ZDF"] {
            g.sender = [sender]
            let bisher = g.gefragt
            s.press(.channelUp)
            try await warte { g.gefragt >= bisher + runde }
            try await Task.sleep(nanoseconds: 300_000_000)
            XCTAssertNil(s.station)
            nurGesendet(s, "nie „ARD → ZDF“, es läuft schon 3sat")
        }
        s.zapLate = 0.3
        g.sender = ["ZDF", "ZDF", "ZDF", "ZDF", "ZDF", "3sat"]
        s.press(.channelUp)
        try await warte { await s.station == "3sat" }
        nurGesendet(s, "nur gemerkt")
        g.sender = ["3sat", "KiKA"]
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "3sat", to: "KiKA", up: true) }
    }

    /// Y1: Kein Name ist mehr gemerkt, der Fernseher nennt den neuen Sender sofort, und das späte Nachsehen käme nach dem nächsten Druck.
    /// Trotzdem stehen beide Namen da: Zapuno fragt vor dem Umschalten nach dem laufenden.
    func testNamenBeimGewoehnlichenZappen() async throws {
        let (s, g) = await pult(.philips, [nil])
        XCTAssertNil(s.station)
        s.zapLate = 5
        g.programm = ["ARD", "ZDF", "3sat", "KiKA"]
        for name in ["ZDF", "3sat"] {
            s.press(.channelUp)
            try await warte { await s.station == name }
        }
        s.press(.channelUp)
        try await warte { await s.echo == .station(from: "3sat", to: "KiKA", up: true) }
        XCTAssertEqual(s.said, "KiKA")
        XCTAssertEqual(g.keys, [.channelUp, .channelUp, .channelUp], "gefragt, nichts zusätzlich gesendet")
    }

    /// Z7: Die Leitung zum LG ist zu, und ihr Aufbau dauert 1 s. Die Frage nach dem Sender baut keine eigene auf: genau ein Aufbau je Druck.
    func testFrageBautKeineLeitungAuf() async throws {
        let d = TVDevice(name: "Küche", brand: .lg, host: "192.0.2.1"), merkt = eigene(), buch = Leitungsbuch()
        StationRight.given.save(d, merkt)
        let c = LGClient(device: d, secret: { _ in "alt" }, line: { _ in ZaeheLeitung(buch) }, defaults: merkt)
        let zu = await c.isReady()
        XCTAssertFalse(zu)
        let s = TVStore(defaults: eigene()) { _ in c }
        s.search = { _ in [] }
        s.isOpen = { _ in true }
        s.add(d)
        s.press(.channelUp)
        try await warte { await buch.gesendet.contains { $0.contains("channelUp") } }
        let aufbauten = await buch.aufbauten
        XCTAssertEqual(aufbauten, 1)
        // Steht sie, fragt Zapuno beim nächsten Druck vorher.
        let offen = await c.isReady()
        XCTAssertTrue(offen)
        s.pause()
        c.disconnect()
    }

    /// Was im Ablauf der Regel nacheinander geschieht.
    private enum Schritt { case vor, liebling, ok, pfeil, pause }

    /// Z4, A2: Die Regel für sich, mit festen Zeiten: Ein Fernseher, der jeden Wechsel erst `verzug` Sekunden später nennt.
    private func zappen(_ ablauf: [(Double, Schritt)], verzug: Double, antwort: Double = 0.05) -> (paare: Int, falsch: [String]) {
        var regel = StationTrail(), paare = 0, falsch: [String] = [], zuletzt = -100.0
        // Was wirklich läuft, und seit wann.
        var sender: [(seit: Double, name: String)] = [(-1000, "S0")]
        let null = Date(timeIntervalSince1970: 1_000_000)
        func frage(_ t: Double) -> StationTrail.Answer {
            let name = sender.last { $0.seit + verzug <= t + antwort / 2 }?.name ?? "S0"
            return StationTrail.Answer(name: name, asked: null + t, came: null + t + antwort)
        }
        func pruefe(_ soll: String) {
            if let m = regel.named, m.name != soll { falsch.append("\(ablauf) \(verzug): gemerkt \(m.name), es läuft \(soll)") }
        }
        regel.opened("S0", at: null, rest: 6)
        for (i, (t, schritt)) in ablauf.enumerated() {
            let bis: Double = i + 1 < ablauf.count ? ablauf[i + 1].0 : .infinity
            let davor = sender.last?.name ?? ""
            switch schritt {
            case .liebling:
                for ziffer in [0, 0.25, 0.5] { regel.disturbed(at: null + t + ziffer, rest: 6, life: 30) }
                sender.append((t + 0.5, "L\(i)"))
            case .ok: regel.disturbed(at: null + t, rest: 6, life: 30)
            case .pfeil: regel.moved()
            case .pause:
                regel.paused()
                let a = frage(t + 0.2)
                regel.opened(a.name, at: a.came, rest: 6)
                pruefe(davor)
            case .vor:
                let schnell = t - zuletzt < 2.5, soll = "S\(i + 1)"
                zuletzt = t
                let vorher = schnell ? nil : frage(t), los = schnell ? t : t + antwort
                sender.append((los, soll))
                regel.pressed(at: null + los, isQuick: schnell, answer: vorher, rest: 6, life: 30)
                var uhr = los
                for n in 0..<5 {
                    uhr += n < 4 ? 0.45 : 6
                    guard uhr + antwort < bis else { break }
                    let a = frage(uhr)
                    uhr += antwort
                    if n == 4 { regel.rested(a) } else if let p = regel.heard(a, isLast: n == 3) {
                        paare += 1
                        if p.from != davor || p.to != soll { falsch.append("\(ablauf) \(verzug): \(p.from) → \(p.to), es läuft \(soll)") }
                    }
                    pruefe(soll)
                }
            }
        }
        return (paare, falsch)
    }

    func testLangsamerFernseherHinktNieEinenSenderNach() {
        // 3 s Verzug, alle 3 s gedrückt: Lauf 15 zeigte ab dem dritten Druck den falschen Sender.
        for (abstand, verzug) in [(3.0, 3.0), (2.6, 2.7), (3.0, 2.9), (2.55, 4.0), (4.0, 4.5)] {
            XCTAssertEqual(zappen((0..<6).map { (1 + Double($0) * abstand, .vor) }, verzug: verzug).falsch, [])
        }
        // Ein flotter Fernseher nennt bei jedem Druck beide Namen.
        for verzug in [0.1, 0.5, 1.0] {
            let folge = zappen([(1, .vor), (6, .vor), (11, .vor), (16, .vor)], verzug: verzug)
            XCTAssertEqual(folge.falsch, [])
            XCTAssertEqual(folge.paare, 4, "\(verzug)")
        }
        // A2: Lieblingssender und 1 s später „Sender vor“; „Sender vor“, OK, „Sender vor“; dasselbe mit einer Pause.
        for verzug in [1.1, 1.5, 2.0, 2.5, 3.0, 3.5] {
            for ablauf in [[(1, .liebling), (2.5, .vor)], [(1, .vor), (3, .ok), (4, .vor)], [(1, .vor), (2, .pause), (3.6, .vor)]] as [[(Double, Schritt)]] {
                XCTAssertEqual(zappen(ablauf, verzug: verzug).falsch, [], "\(verzug)")
            }
        }
        // In Ruhe gedrückt stehen die Namen auch nach einem Lieblingssender wieder da.
        XCTAssertEqual(zappen([(1, .liebling), (9, .vor)], verzug: 0.8).paare, 1)
        // B1: Eine Taste von vor einer Minute hält nichts mehr auf: Beim zügigen Umschalten danach stehen die Namen wieder da.
        func zehnmal(ab los: Double, alle abstand: Double, nach davor: [(Double, Schritt)]) -> [(Double, Schritt)] {
            davor + (0..<10).map { (los + Double($0) * abstand, Schritt.vor) }
        }
        let nachOk = zappen(zehnmal(ab: 60, alle: 4, nach: [(0, .ok), (58, .ok)]), verzug: 0.3)
        XCTAssertGreaterThanOrEqual(nachOk.paare, 9)
        XCTAssertEqual(nachOk.falsch, [])
        // 7 s mit Pfeilen im Menü, 2 s später weitergeschaltet: Pfeile wechseln keinen Sender.
        let menue: [(Double, Schritt)] = (0..<15).map { (Double($0) * 0.5, Schritt.pfeil) }
        for abstand in [4.0, 5.0] { for verzug in [0.3, 1.0] {
            let nachMenue = zappen(zehnmal(ab: 9, alle: abstand, nach: menue), verzug: verzug)
            XCTAssertEqual(nachMenue.paare, 10, "\(abstand) \(verzug)")
            XCTAssertEqual(nachMenue.falsch, [])
        } }
        // Zufällige Folgen, immer dieselben: Nie steht ein falsches Paar da, nie wird ein falscher Sender gemerkt.
        var zufall: UInt64 = 20_261_227
        func wahl(_ n: Int) -> Int { zufall = zufall &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407; return Int((zufall >> 33) % UInt64(n)) }
        let abstaende: [Double] = [0.4, 0.6, 1, 1.5, 2, 2.6, 3, 4, 5, 8, 12]
        for (arten, mindestens) in [([.vor], 2400), ([.vor, .vor, .liebling, .ok, .pause], 800), ([.vor, .vor, .liebling, .ok, .pause, .pfeil, .pfeil], 700)] as [([Schritt], Int)] {
            var paare = 0
            for _ in 0..<3000 {
                var t = 1.0, ablauf: [(Double, Schritt)] = []
                for _ in 0..<8 {
                    let schritt = arten[wahl(arten.count)]
                    ablauf.append((t, schritt))
                    t += abstaende[wahl(abstaende.count)] + ([.liebling, .pause].contains(schritt) ? 0.5 : 0)
                }
                let verzug = 0.1 + Double(wahl(49)) / 10, antwort = wahl(2) == 0 ? 0.05 : 0.2
                let folge = zappen(ablauf, verzug: verzug, antwort: antwort)
                paare += folge.paare
                if let erster = folge.falsch.first { XCTFail(erster); return }
            }
            XCTAssertGreaterThan(paare, mindestens)
        }
    }

    /// „Sender vor“ steht 2,8 s da, nicht kürzer und nicht länger. Die Uhr ist gestellt.
    func testSenderVorStehtGenau() async throws {
        let (s, _) = await pult(.philips, [nil]), uhr = GestellteUhr()
        s.fadeSleep = { try await uhr.schlafe($0) }
        s.press(.channelUp)
        try await warte { await uhr.verlangt == [2.8] }
        await uhr.vor(2.7)
        try await Task.sleep(nanoseconds: 100_000_000)
        nurGesendet(s)
        await uhr.vor(0.1)
        try await warte { await s.echo == nil }
        s.pause()
    }

    /// Y1: Antwortet er nicht gleich, wartet die Taste höchstens 0,3 s. Dann gilt wieder die strenge Regel.
    func testTasteWartetNichtAufDenNamen() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        let frist = TVStore(defaults: eigene()).zapAsk
        XCTAssertEqual(frist, 0.3)
        s.zapAsk = frist
        g.bedenkzeit = 5
        let start = ContinuousClock.now
        s.press(.channelUp)
        for _ in 0..<400 where g.keys.isEmpty { try await Task.sleep(nanoseconds: 5_000_000) }
        let dauer = ContinuousClock.now - start
        XCTAssertEqual(g.keys, [.channelUp])
        XCTAssertLessThan(dauer, .seconds(2), "und nicht erst nach seiner Antwort")
        try await warte { await s.echo == .text(TVBrand.philips.word(.channelUp)) }
        s.pause()
    }

    /// Y2 a: ARD ist gemerkt, zweimal schnell gedrückt, und der langsame Fernseher nennt nur den Sender dazwischen. Er wird nicht gemerkt;
    /// erst das späte Nachsehen kennt den richtigen.
    func testSchnellesZappenMerktKeinenZwischensender() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        let uhr = GestellteUhr()
        s.zapRush = 2.5
        s.zapSleep = { try await uhr.schlafe($0) }
        XCTAssertEqual(s.zapLate, 6)
        let start = Date()
        s.press(.channelUp, now: start)
        try await warte { await uhr.verlangt.count == 1 }
        g.sender = ["ZDF"]
        let bisher = g.gefragt
        s.press(.channelUp, now: start.addingTimeInterval(0.6))
        try await warte { await uhr.verlangt.count == 2 }
        // Schnell gedrückt fragt es nur danach, viermal.
        try await warte {
            await uhr.vor(0.05)
            let leer = await s.station == nil
            XCTAssertTrue(leer, "ZDF kann der Sender dazwischen sein")
            return g.gefragt >= bisher + 4
        }
        // Dann erst nach 6 s wieder, genau einmal.
        try await warte { await uhr.verlangt.last == 6 }
        nurGesendet(s, "nur gemerkt")
        g.sender = ["3sat"]
        await uhr.vor(5.9)
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertNil(s.station)
        XCTAssertEqual(g.gefragt, bisher + 4)
        await uhr.vor(0.1)
        try await warte { await s.station == "3sat" }
        nurGesendet(s, "nur gemerkt")
        XCTAssertEqual(g.gefragt, bisher + 5)
    }

    /// Y2 b: ARD ist gemerkt, mit der alten Fernbedienung läuft RTL, und der Fernseher braucht für den neuen Namen länger als alle Nachfragen.
    /// „ARD → RTL“ steht nie da.
    func testAlteFernbedienungUndSehrLangsam() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        s.zapLate = 5
        g.sender = ["RTL"]
        s.press(.channelUp)
        try await warte { await s.echo != nil }
        try await Task.sleep(nanoseconds: 700_000_000)
        nurGesendet(s)
        XCTAssertNil(s.station)
    }

    /// X1: Gemerkt ist ARD, mit der alten Fernbedienung läuft RTL, und der Fernseher schaltet langsam um. „ARD → RTL“ steht nie da.
    func testLangsamNachDerAltenFernbedienung() async throws {
        let (s, g) = await pult(.philips, ["ARD"])
        s.zapLate = 0.3
        g.sender = ["RTL", "RTL", "RTL", "RTL", "RTL", "SAT.1"]
        s.press(.channelUp)
        try await warte { await s.station == "SAT.1" }
        nurGesendet(s)
    }

    /// Eine andere Taste geht vor: Die späte Meldung überdeckt ihre Antwort nicht.
    func testAndereTasteGehtVor() async throws {
        let (s, _) = await pult(.philips, ["ARD", "ARD", "ZDF"])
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

    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (430, 932, 59), (440, 956, 62)]

    /// Größte Schrift, ohne Rollen, in jeder Sprache und auf jedem iPhone: „Ein Fernseher bleibt gratis.“, beide Preise mit Zeitraum und
    /// Bedingung („Kein Abo“, „Jederzeit kündbar“), beide Vorteile ganz, und „Wiederherstellen“ ist zu erkennen.
    func testPreiseBedingungenUndBeideVorteile() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme {
                let k = PriceCard(CGSize(width: w, height: h), large: true), was = "\(code) \(w)x\(h)", platz = min(w, 480) - 48
                var hoch: CGFloat = 0
                for (preis, zeit, satz) in [("19,99 €", "plus.per.once", "plus.once.note"), ("4,99 €", "plus.per.year", "plus.year.note")] {
                    let note = k.noteLines(t(satz), screen: w), zeitraum = k.periodLook(preis, t(zeit), screen: w)
                    XCTAssertEqual(zeitraum.beside, k.isShort, was)
                    let breit: CGFloat = Fit.width(preis, k.price) + (zeitraum.beside ? 8 + Fit.width(t(zeit), zeitraum.size, .medium) : 0)
                    XCTAssertLessThanOrEqual(breit, k.room(w) + 0.5, was)
                    XCTAssertGreaterThanOrEqual(zeitraum.size, 14, was)
                    XCTAssertGreaterThanOrEqual(note.size, 13.5, was)
                    for z in note.lines { XCTAssertLessThanOrEqual(Fit.width(z, note.size, .regular), k.room(w) + 0.5, "\(was) „\(z)“") }
                    let text: CGFloat = k.price + (zeitraum.beside ? 0 : zeitraum.size) + CGFloat(note.lines.count) * note.size
                    hoch += max(k.height, 12 + 1.2 * text)
                }
                let gratis = Fit.size([t("plus.free.short")], in: platz, k.free, least: 0.7)
                XCTAssertNotEqual(t("plus.free.short"), "FEHLT", code)
                XCTAssertLessThanOrEqual(Fit.width(t("plus.free.short"), gratis), platz + 0.5, was)
                func hoehe(_ key: String) -> CGFloat {
                    (t(key) as NSString).boundingRect(with: CGSize(width: platz - 32, height: 900), options: [.usesLineFragmentOrigin], attributes: [.font: UIFont.systemFont(ofSize: k.benefit)], context: nil).height
                }
                // Kreuz und Titel in einer Zeile, darunter der Gratis-Satz; unten der Knopf mit seinen Rändern.
                let kopf: CGFloat = 52 + 1.2 * gratis + 8, preise: CGFloat = hoch + PriceCard.gap(large: true) + PriceCard.below
                let vorteile: CGFloat = kopf + preise + hoehe("plus.b1") + PriceCard.between + hoehe("plus.b2")
                let unten: CGFloat = h > 680 ? 34 : 0, frei: CGFloat = h - top - unten - 74
                XCTAssertLessThanOrEqual(vorteile, frei - SoftBottom.height, was)
                // Die Zeile „Wiederherstellen“ ist 44 pt hoch: Ihre Schrift endet, bevor sie ganz ausgeblendet ist.
                let schrift: CGFloat = vorteile + PriceCard.toRestore + 22 + 0.4 * k.small
                XCTAssertLessThanOrEqual(schrift, frei - 0.3 * SoftBottom.height, "\(was): Wiederherstellen")
                // Der Knopf nennt den Preis in einer Zeile.
                for (key, preis) in [("plus.buy.once.price", "19,99 €"), ("plus.buy.year.price", "4,99 €")] {
                    let satz = String(format: t(key), preis), punkte = Fit.size([satz], in: MainButton.room(w), k.buy, least: 0.6)
                    XCTAssertTrue(satz.contains(preis), was)
                    XCTAssertLessThanOrEqual(Fit.width(satz, punkte), MainButton.room(w) + 0.5, "\(was) „\(satz)“")
                    XCTAssertGreaterThanOrEqual(punkte, 18, was)
                }
                let titel = Fit.size([t("paywall.headline")], in: FullView.headlineRoom(w), 44, least: 0.5)
                XCTAssertLessThanOrEqual(Fit.width(t("paywall.headline"), titel), FullView.headlineRoom(w) + 0.5, was)
                XCTAssertGreaterThanOrEqual(titel, k.benefit, "\(was): der Titel ist größer als der Text")
            }
        }
        for (w, h, _) in schirme { for large in [false, true] {
            let k = PriceCard(CGSize(width: w, height: h), large: large)
            XCTAssertGreaterThanOrEqual(k.height / 2, k.radius - 10)
            XCTAssertGreaterThanOrEqual(k.height, k.isShort ? 76 : 84)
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
                // „Sender ändern“ neben dem Schloss ganz, wo es passt, sonst „Ändern“; nie abgeschnitten und nie auf dem Fernseher.
                let platz = TafelEdit.room(l), size: CGFloat = large ? 19 : 17
                let wort = TafelEdit.title(t("tafel.edit"), short: t("tafel.edit.short"), size: size, width: platz)
                XCTAssertLessThanOrEqual(Fit.width(wort.word, wort.size) + TafelEdit.lock, platz + 0.5, "\(code) \(w) „\(wort)“")
                XCTAssertGreaterThanOrEqual(wort.size, 13, "\(code) \(w) „\(wort)“")
                XCTAssertLessThanOrEqual(Fit.width(t("common.done"), Fit.size([t("common.done")], in: platz, size, least: 0.65)), platz + 0.5, code)
                // E1: „Gedrückt halten“ steht an derselben Stelle, ganz zu lesen und nicht höher als die Taste.
                let halten = TafelEdit.hold(t("tafel.hold"), size: size, width: platz)
                XCTAssertNotEqual(t("tafel.hold"), "FEHLT", code)
                XCTAssertEqual(halten.lines.joined(separator: " "), t("tafel.hold"), code)
                XCTAssertGreaterThanOrEqual(halten.size, 13, "\(code) \(w) „\(halten)“")
                XCTAssertLessThanOrEqual(1.2 * halten.size * CGFloat(halten.lines.count), 44, "\(code) \(w)")
                for zeile in halten.lines { XCTAssertLessThanOrEqual(Fit.width(zeile, halten.size), platz + 0.5, "\(code) \(w) „\(zeile)“") }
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
            for reihe in [true, false].map({ schaltet in KeyPlan.keys(toggles: schaltet).map { $0.2 } }) {
                for w in [CGFloat(288), 343, 361, 408] { for (base, weight, large) in [(CGFloat(16), UIFont.Weight.medium, false), (19, .semibold, true)] {
                    let worte = reihe.map(t), was = "\(code) \(w) \(base)", rows = KeyColumns.rows(worte, in: w, base, weight: weight, large: large)
                    XCTAssertEqual(rows.flatMap { $0 }, Array(worte.indices), was)
                    for row in rows {
                        let k = rows.count == 1 ? KeyColumns(worte, in: w, base, weight: weight) : KeyColumns.thirds(worte, in: w, base, weight: weight)
                        XCTAssertGreaterThanOrEqual(k.size, large ? 16.5 : 13, was)
                        XCTAssertLessThanOrEqual(k.widths.reduce(0, +), w + 0.5, was)
                        // E2: Alle Spalten sind gleich breit.
                        XCTAssertEqual(Set(k.widths).count, 1, was)
                        for (i, breite) in zip(row, k.widths) {
                            XCTAssertGreaterThanOrEqual(breite, 44, was)
                            // Mindestens 10 pt Luft bis zum nächsten Wort.
                            for teil in worte[i].split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(teil, k.size, weight), breite - 9.9, "\(was) „\(teil)“") }
                        }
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

/// Runde 13: größte Schrift, die Scheibe in der Wischfläche und „Große Tasten“, gerechnet in allen Sprachen.
@MainActor
final class Runde13MasseTests: XCTestCase {
    private func texte(_ code: String) throws -> (String) -> String {
        let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
        return { b.localizedString(forKey: $0, value: "FEHLT", table: nil) }
    }

    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (430, 932, 59), (440, 956, 62)]

    private func hoehe(_ s: String, _ breite: CGFloat, _ punkte: CGFloat, _ gewicht: UIFont.Weight) -> CGFloat {
        (s as NSString).boundingRect(with: CGSize(width: breite, height: 2000), options: [.usesLineFragmentOrigin], attributes: [.font: UIFont.systemFont(ofSize: punkte, weight: gewicht)], context: nil).height
    }

    /// 6: „Große Tasten“ steht ganz unter seinem Zeichen, wenn nötig in zwei Zeilen, und alle drei Wörter sind gleich groß.
    func testUntereReiheDesPults() throws {
        XCTAssertEqual(AppNav.Page.tafel.titleKey, "tafel.title")
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme { for large in [false, true] {
                let l = PultLayout(size: CGSize(width: w, height: h), safeTop: top, large: large), was = "\(code) \(w)x\(h) \(large)"
                for keys in [["tab.apps", "tafel.title", "key.keyboard"], ["tafel.title", "key.keyboard"], ["key.back", "pult.arrows", "key.home"]] {
                    let worte = keys.map(t), room = (l.width - 32) / CGFloat(keys.count) - 8
                    let look = RowWords(worte, in: room, large: large, height: l.rowHeight)
                    XCTAssertGreaterThanOrEqual(look.size, 13.5, was)
                    XCTAssertLessThanOrEqual(look.height, l.rowHeight + 0.1, was)
                    for z in worte.flatMap(look.lines) { XCTAssertLessThanOrEqual(Fit.width(z, look.size, large ? .semibold : .medium), room + 0.5, "\(was) „\(z)“") }
                    for wort in worte { XCTAssertLessThanOrEqual(look.lines(wort).count, 2, "\(was) „\(wort)“") }
                    // Runde 14: unter dem letzten Wort mindestens 12 pt bis zum Rand, über dem Zeichen mindestens 12 pt bis „Zurück“ und „Start“.
                    XCTAssertGreaterThanOrEqual(h - l.rowY - look.height / 2, 11.9, "\(was): Rand")
                    let ecke: CGFloat = 30 + 1.2 * (large ? 19 : 15), reihe: CGFloat = l.rowY - look.height / 2
                    XCTAssertGreaterThanOrEqual(reihe - l.corners[2].y - ecke / 2, 12, "\(was): zwei Gruppen")
                    XCTAssertTrue(worte.map(look.lines).contains { $0.joined(separator: " ") == t(keys[1]) }, "das ganze Wort")
                }
            } }
        }
    }

    /// 5: Die Scheibe in der Wischfläche ist so groß wie auf dem Pult, wo Platz ist, und berührt nie einen Pfeil.
    func testScheibeInDerWischflaeche() {
        for (breite, hoch) in [(CGFloat(190), CGFloat(150)), (190, 157), (190, 200), (233, 206), (250, 240), (250, 340)] { for large in [false, true] {
            let d = SwipePad.disc(CGSize(width: breite, height: hoch), large: large)
            XCTAssertGreaterThanOrEqual(d, 60)
            XCTAssertLessThanOrEqual(d / 2 + 12 + 8, breite / 2 - 38 + 0.01)
            XCTAssertLessThanOrEqual(d / 2 + 12 + 8, hoch / 2 - KeyboardView.arrowEdge(hoch) + 0.01)
        } }
        XCTAssertEqual(SwipePad.disc(CGSize(width: 250, height: 340), large: false), 108)
        XCTAssertEqual(SwipePad.disc(CGSize(width: 250, height: 240), large: false), 88)
        XCTAssertNotEqual(T("kb.tapOK"), "kb.tapOK", "der Hinweis für VoiceOver")
    }

    /// 4: Größte Schrift: Anleitung und ganzer Knopf stehen ohne Rollen da.
    func testAnleitungOhneRollen() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme {
                let platz = min(w, 480) - 48, punkte = SearchView.howPoints(narrow: w < 360)
                for k in ["search.access.how", "search.hint"] {
                    for wort in t(k).split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(wort, punkte, .medium), platz, "\(code) „\(wort)“") }
                    // Titel bis 40 pt, Satz, Knopf mit höchstens zwei Zeilen zu 37 pt; oben 48 pt Kopfzeile.
                    let titel: CGFloat = max(hoehe(t("search.access"), platz, 40, .semibold), hoehe(t("devices.none.title"), platz, 40, .semibold))
                    let satz: CGFloat = hoehe(t(k), platz, punkte, .medium), knopf: CGFloat = 24 + 2 * 45 + 28
                    let bis: CGFloat = 16 + titel + satz + knopf
                    XCTAssertLessThanOrEqual(bis, h - top - 48 - SoftBottom.height, "\(code) \(w)x\(h) \(k)")
                }
            }
        }
    }

    /// 4: In den Zeilen reißt auch auf 320 pt und bei größter Schrift kein Wort.
    func testZeilenReissenNicht() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for w in [CGFloat(320), 375, 402] { for (k, zeichen) in [("devices.label", true), ("devices.manual", true), ("devices.demo", true), ("me.restore", false), ("me.stores", false), ("check.title", false)] {
                let p = RowFace.points(t(k), 17 * 2.2, screen: w, symbol: zeichen, arrow: true), platz = w - 48 - (zeichen ? 40 : 0) - 40
                XCTAssertGreaterThanOrEqual(p, 24, "\(code) \(k)")
                for wort in t(k).split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(wort, p), platz + 0.5, "\(code) \(w) „\(wort)“") }
            } }
        }
        XCTAssertEqual(RowFace.points("Sprache", 17, screen: 402, symbol: false, arrow: true), 17)
    }

    /// 1: Auch mit dem Hinweis auf die Erlaubnis passt „Nichts gefunden“ samt den drei Wegen auf jedes iPhone.
    func testHinweisPasstAufDenSchirm() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme {
                let m = SearchMetrics(height: h, large: false, hints: true), platz = min(w, 480) - 48
                let bild: CGFloat = w < 360 ? 4 : m.above + m.tv.height + m.below
                let titel: CGFloat = m.tight ? 32 : 39, satz = hoehe(t("devices.none"), platz, 17, .medium), hinweis = hoehe(t("search.hint"), platz, 15, .medium)
                var zeilen: CGFloat = 12 + SoftBottom.height
                for k in ["devices.label", "devices.manual", "devices.demo"] { zeilen += max(56, 16 + hoehe(t(k), platz - 66, 17, .medium)) }
                let kopf: CGFloat = bild + titel + 8 + satz, knopf: CGFloat = (m.tight ? 16 : 24) + 68, rat: CGFloat = 8 + hinweis + 48
                let bis: CGFloat = kopf + knopf + rat + zeilen
                XCTAssertLessThanOrEqual(bis, h - top - (h > 680 ? 34 : 0) - 48, "\(code) \(w)x\(h)")
            }
        }
    }

    /// Größte Schrift: Name neben dem Fernseher und deutlich größer als die Angaben. Zwei Geräte, „Fernseher hinzufügen“ mit ganzem Text
    /// und „Ich“ stehen ohne Rollen da, in jeder Sprache und auf jedem iPhone.
    func testZweiGeraeteUndHinzufuegenOhneRollen() throws {
        let d = TVDevice(name: "Wohnzimmer", brand: .lg, host: "192.0.2.1", model: "OLED65C36LC", year: 2023)
        XCTAssertEqual(d.brief, ["LG", "2023"])
        XCTAssertEqual(d.details, ["LG", "OLED65C36LC", "2023"], "bei normaler Schrift wie bisher")
        for (w, h, top) in schirme {
            let narrow = w < 360, platz = DeviceLineMetrics.room(w, narrow: narrow, large: true), was = "\(w)x\(h)"
            let zeile = Fit.size(["Samsung · 2022", "Philips · 2019", "LG · 2023"], in: platz, DeviceLineMetrics.briefPoints(narrow: narrow), least: 0.5, weight: .regular)
            XCTAssertGreaterThanOrEqual(zeile, 18, was)
            var name: CGFloat = 0
            for wort in ["Wohnzimmer", "Schlafzimmer"] {
                name = Fit.size([wort], in: platz, DeviceLineMetrics.namePoints(narrow: narrow), least: 0.6)
                XCTAssertGreaterThanOrEqual(name, 1.2 * zeile, "\(was) \(wort)")
            }
            // Rand 14 oben und unten; Haken und Punkte 66, Name und Angaben.
            let geraet: CGFloat = max(92, 28 + 1.2 * name + 4 + 1.2 * zeile, 28 + ListTV.size.height + 5)
            XCTAssertLessThanOrEqual(geraet, 112, was)
            for code in AppLang.codes {
                let t = try texte(code), punkte = DeviceLineMetrics.addPoints(narrow: narrow)
                let links: CGFloat = narrow ? 14 : 20, luecke: CGFloat = narrow ? 12 : 16
                let breit: CGFloat = w - 32 - links - DeviceLineMetrics.scale(narrow: narrow, large: true) * 64 - 2 * luecke
                for wort in t("devices.add").split(separator: " ").map(String.init) { XCTAssertLessThanOrEqual(Fit.width(wort, punkte), breit, "\(code) „\(wort)“") }
                let neu: CGFloat = max(80, 28 + hoehe(t("devices.add"), breit, punkte, .semibold))
                // Kopf mit Titel in 44 pt, 12 pt Luft, zwei Lücken; unten die Zeile „Ich“ und das Ausblenden.
                let bis: CGFloat = 57 + 12 + 2 * geraet + 16 + neu
                XCTAssertLessThanOrEqual(bis, h - top - (h > 680 ? 34 : 0) - 58 - SoftBottom.height, "\(code) \(was)")
            }
        }
    }

    /// 4 und 6: Im Feld auf „Ich“ ist der Titel die größte Zeile, und die Gratis-Fotos sind ohne Vorwissen zu verstehen.
    func testFeldAufIch() throws {
        for narrow in [true, false] {
            let p = MeView.planPoints(large: true, narrow: narrow)
            XCTAssertGreaterThan(p.title, p.link)
            XCTAssertGreaterThan(p.link, p.line)
        }
        for code in AppLang.codes {
            let t = try texte(code), p = MeView.planPoints(large: true, narrow: true), platz: CGFloat = 320 - 32 - 44
            let titel: CGFloat = hoehe(t("me.free"), platz, p.title, .semibold), zeile: CGFloat = hoehe(String(format: t("me.free.all"), 3), platz, p.line, .medium)
            let weg: CGFloat = hoehe(t("me.see"), platz, p.link, .semibold)
            XCTAssertLessThanOrEqual(38 + titel + zeile + weg, 220, code)
            for k in ["me.free.all", "me.free.left"] { XCTAssertTrue(t(k).contains("%d") && !t(k).contains("$"), "\(code) \(k)") }
        }
        XCTAssertEqual(MeView.photosLeft(3, of: 3), T("me.free.all", 3))
        XCTAssertEqual(MeView.photosLeft(2, of: 3), T("me.free.left", 2))
        XCTAssertEqual(MeView.photosLeft(1, of: 3), T("me.free.one"))
        XCTAssertEqual(MeView.photosLeft(0, of: 3), T("me.free.none"))
    }
}

/// Runde 14: die letzten Stellen auf 320 pt und bei größter Schrift, gerechnet in allen Sprachen.
@MainActor
final class Runde14MasseTests: XCTestCase {
    private func texte(_ code: String) throws -> (String) -> String {
        let b = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)), code)
        return { b.localizedString(forKey: $0, value: "FEHLT", table: nil) }
    }

    private let schirme: [(CGFloat, CGFloat, CGFloat)] = [(320, 568, 20), (320, 693, 44), (375, 667, 20), (375, 812, 50), (393, 852, 59), (402, 874, 62), (430, 932, 59), (440, 956, 62)]

    private func hoehe(_ s: String, _ breite: CGFloat, _ punkte: CGFloat, _ gewicht: UIFont.Weight) -> CGFloat {
        (s as NSString).boundingRect(with: CGSize(width: breite, height: 2000), options: [.usesLineFragmentOrigin], attributes: [.font: UIFont.systemFont(ofSize: punkte, weight: gewicht)], context: nil).height
    }

    /// 85f: Größte Schrift: Titel, Hauptknopf und „Einstellungen öffnen“ sind einzeilig, und alles bis dorthin steht ohne Rollen da.
    func testHinweisSamtKnopfOhneRollen() throws {
        // Aus dem Kern, `capture.openSettings`.
        let oeffnen = ["de": "Einstellungen öffnen", "en": "Open Settings", "fr": "Ouvrir les Réglages", "es": "Abrir Ajustes", "it": "Apri Impostazioni", "pt": "Abrir Definições", "nl": "Instellingen openen", "pl": "Otwórz Ustawienia"]
        for code in AppLang.codes {
            let t = try texte(code), weg = try XCTUnwrap(oeffnen[code])
            for (w, h, top) in schirme {
                let narrow = w < 360, platz = min(w, 480) - 48, most = SearchView.buttonPoints(narrow: narrow), satz = SearchView.howPoints(narrow: narrow)
                let was = "\(code) \(w)x\(h)"
                for ende in ["devices.none.title", "search.stopped", "search.access"] {
                    let titel = SearchView.titlePoints(t(ende), 44, screen: w)
                    XCTAssertLessThanOrEqual(Fit.width(t(ende), titel), platz, was)
                    XCTAssertGreaterThanOrEqual(titel, 24, was)
                    let knopf = Fit.size([t("devices.search.again")], in: MainButton.room(w), most, least: 0.6)
                    XCTAssertLessThanOrEqual(Fit.width(t("devices.search.again"), knopf), MainButton.room(w) + 0.5, was)
                    let link = Fit.size([weg], in: platz, most, least: 0.6)
                    XCTAssertLessThanOrEqual(Fit.width(weg, link), platz + 0.5, was)
                    let oben: CGFloat = 4 + 1.2 * titel + 12 + hoehe(t("devices.none"), platz, satz, .medium)
                    let mitte: CGFloat = (narrow ? 16 : 24) + max(60, 28 + 1.2 * knopf) + 8
                    let rat: CGFloat = (narrow ? 8 : 16) + hoehe(t("search.hint"), platz, satz, .medium) + 8 + max(48, 1.2 * link)
                    XCTAssertLessThanOrEqual(oben + mitte + rat, h - top - (h > 680 ? 34 : 0) - 48 - SoftBottom.height, was)
                }
            }
        }
    }

    /// 86c, 86e, E2: Der Titel steht in einer Zeile, und unter der letzten Reihe bleibt Luft. Mit offener iPhone-Tastatur sind Pfeile und OK
    /// 200 bis 240 pt hoch (320 × 568: 150), geschlossen größer, aber nie über 340. Alles bleibt auf dem Schirm.
    func testTippenUndWischenMitLuft() throws {
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme { for large in [false, true] {
                let was = "\(code) \(w)x\(h) \(large)", titel = PageHead.single(t("key.keyboard"), 44, screen: w)
                XCTAssertLessThanOrEqual(Fit.width(t("key.keyboard"), titel), w - 90 + 0.5, was)
                XCTAssertGreaterThanOrEqual(titel, 22.5, was)
                let mitte = h - PultLayout(size: CGSize(width: w, height: h), safeTop: 0, large: large).rowY
                for toggles in [true, false] {
                    let plan = KeyPlan(KeyPlan.keys(toggles: toggles).map { ($0.0, $0.1, t($0.2), "") }, screen: w, large: large)
                    for r in plan.rows.indices {
                        // Rand 6, Zeichen 29, Abstand 4, Wort.
                        let zwei = plan.two(r), inhalt: CGFloat = 39 + (zwei ? 2 : 1) * 1.2 * plan.looks[r].size
                        guard r == plan.rows.count - 1 else { continue }
                        XCTAssertGreaterThanOrEqual(plan.below(middle: mitte) + KeyRow.height(two: zwei) - inhalt, plan.rows.count > 1 ? 19 : 9, was)
                    }
                    // 16 pt Rand auf beiden Seiten.
                    XCTAssertLessThanOrEqual(plan.looks[0].widths.reduce(0, +), w - 32 + 0.5, was)
                    // E5: Auf 320 pt stehen fünf Tasten in zwei Reihen.
                    if w == 320, !toggles { XCTAssertEqual(plan.rows.map(\.count), [3, 2], was) }
                    // Kopf 48, Schreibzeile höchstens 92; läuft eine App, darüber noch „Ziffern“ oder „Info“ (44 und 10 Abstand).
                    for mehr in [CGFloat(0), 54] {
                        let zu = h - top - 48 - 92 - mehr, reihe = plan.height(middle: mitte), s = KeyboardStage(area: zu, row: reihe, typing: false)
                        XCTAssertTrue(s.showsRow, was)
                        XCTAssertLessThanOrEqual(s.pad + KeyboardStage.gap + reihe, zu + 0.5, "\(was): nichts ragt hinaus")
                        XCTAssertLessThanOrEqual(s.pad, 340, was)
                        XCTAssertGreaterThanOrEqual(s.pad, 160, was)
                        if h >= 800 { XCTAssertGreaterThanOrEqual(s.pad, 240, was) }
                    }
                }
                // Die iPhone-Tastatur mit Wortvorschlägen: 260 pt, ohne Home-Taste 336.
                guard !large else { continue }
                let offen = h - top - 48 - 82 - (top > 20 ? 336 : 260)
                let reihe = KeyPlan(KeyPlan.keys(toggles: false).map { ($0.0, $0.1, t($0.2), "") }, screen: w, large: false).height(middle: 8)
                let s = KeyboardStage(area: offen, row: reihe, typing: true)
                XCTAssertLessThanOrEqual(s.pad + (s.showsRow ? KeyboardStage.gap + reihe : 8), offen + 0.5, was)
                XCTAssertLessThanOrEqual(s.pad, 240, was)
                XCTAssertGreaterThanOrEqual(s.pad, h < 700 && w == 320 ? 140 : 200, was)
                // Spulen steht auch bei offener Tastatur da, nimmt keiner anderen Taste den Platz und lässt die Wischfläche groß genug.
                let spult = KeyboardStage(area: offen, row: reihe, typing: true, winds: true)
                XCTAssertEqual(spult.showsRow, s.showsRow, was)
                if w > 320 { XCTAssertTrue(spult.showsWinds, was) }
                XCTAssertGreaterThanOrEqual(spult.pad, KeyboardStage.least, was)
                XCTAssertLessThanOrEqual(spult.pad + (spult.showsWinds ? KeyboardStage.windRow : 0) + (s.showsRow ? KeyboardStage.gap + reihe : 8), offen + 0.5, was)
                XCTAssertFalse(KeyboardStage(area: offen, row: reihe, typing: false, winds: true).showsWinds, "geschlossen stehen beide in der Tastenreihe")
            } }
        }
    }

    /// FM1: Mit Zurück- und Vorspulen sind es zwei Reihen, die untere gehört dem Film. Nichts ragt hinaus, jede Taste hat 44 pt, die Wörter
    /// werden dadurch kaum kleiner.
    func testSpulenHatPlatz() throws {
        XCTAssertEqual(KeyPlan.keys(toggles: true, winds: true).map(\.0), [.back, .home, .mute, .rewind, .play, .forward])
        XCTAssertEqual(KeyPlan.keys(toggles: false, winds: true).map(\.0), [.back, .home, .mute, .rewind, .play, .pause, .forward])
        for code in AppLang.codes {
            let t = try texte(code)
            for (w, h, top) in schirme { for large in [false, true] { for toggles in [true, false] {
                let was = "\(code) \(w)x\(h) \(large) \(toggles)", mitte = h - PultLayout(size: CGSize(width: w, height: h), safeTop: 0, large: large).rowY
                let keys: [KeyPlan.Key] = KeyPlan.keys(toggles: toggles, winds: true).map { ($0.0, $0.1, TVKey.winds.contains($0.0) ? "" : t($0.2), "") }
                let plan = KeyPlan(keys, screen: w, large: large)
                XCTAssertEqual(plan.rows.map(\.count), [3, toggles ? 3 : 4], was)
                XCTAssertEqual(Set(plan.looks.map(\.size)).count, 1, was)
                for (row, look) in zip(plan.rows, plan.looks) {
                    XCTAssertEqual(row.count, look.widths.count, was)
                    XCTAssertLessThanOrEqual(look.widths.reduce(0, +), w - 32 + 0.5, was)
                    XCTAssertGreaterThanOrEqual(look.widths.min() ?? 0, 44, was)
                    XCTAssertGreaterThanOrEqual(look.size, large ? 15 : 13, was)
                }
                for mehr in [CGFloat(0), 54] {
                    let zu = h - top - 48 - 92 - mehr, reihe = plan.height(middle: mitte), s = KeyboardStage(area: zu, row: reihe, typing: false)
                    XCTAssertLessThanOrEqual(s.pad + KeyboardStage.gap + reihe, zu + 0.5, "\(was): nichts ragt hinaus")
                    XCTAssertGreaterThanOrEqual(s.pad, 160, was)
                }
            } } }
        }
    }

    /// E2: Beim Öffnen gleich schreiben; nicht, wo die Marke keinen Text annimmt oder der Fernseher gerade nichts annimmt. Auf dem kleinsten
    /// iPhone und in größter Schrift kommt bei Google TV erst der Hinweis, den die iPhone-Tastatur verdeckte.
    func testTastaturIstGleichOffen() {
        for (canType, isLit, hasTip, h, large, soll) in [(true, true, false, 852, false, true), (true, true, false, 568, true, true), (false, true, false, 852, false, false), (true, false, false, 852, false, false),
                                                         (true, true, true, 852, false, true), (true, true, true, 667, false, true), (true, true, true, 568, false, false), (true, true, true, 852, true, false)] as [(Bool, Bool, Bool, CGFloat, Bool, Bool)] {
            XCTAssertEqual(KeyboardStage.opensTyping(canType: canType, isLit: isLit, hasTip: hasTip, height: h, large: large), soll, "\(canType) \(isLit) \(hasTip) \(h) \(large)")
        }
        for marke in [TVBrand.samsung, .lg, .roku, .androidTV] { XCTAssertTrue(marke.canType, marke.rawValue) }
        for marke in [TVBrand.sony, .philips] { XCTAssertFalse(marke.canType, marke.rawValue) }
        // Eine lange Fehlermeldung lässt keinen Platz: Dann lieber keine Pfeile als halbe.
        XCTAssertEqual(KeyboardStage(area: 120, row: 72, typing: true).pad, 0)
    }

    /// 11, 31: Das Modell ist der größte Text und reißt nicht; „Beispiel“ steht klein darüber.
    func testModellIstDerGroessteText() {
        for (w, _, _) in schirme {
            let normal = LabelResultView.modelPoints("LG OLED65C36LC", 32, screen: w), gross = LabelResultView.modelPoints("LG OLED65C36LC", 44, screen: w)
            XCTAssertLessThanOrEqual(Fit.width("LG OLED65C36LC", normal), min(w, 480) - 48 + 0.5, "\(w): eine Zeile")
            XCTAssertGreaterThanOrEqual(normal, 28)
            XCTAssertLessThanOrEqual(Fit.width("OLED65C36LC", gross), min(w, 480) - 48 + 0.5)
            // Fließtext wächst bis 2,2 mal 17 pt.
            XCTAssertGreaterThan(gross, 17 * 2.2)
            XCTAssertGreaterThan(gross, 1.3 * LabelResultView.exampleSmall)
        }
    }

    /// 22c, 06: Plus und Minus stehen immer auf derselben Achse: mit Lautstärke, stumm, ausgeschaltet und ohne Verbindung.
    func testPlusUndMinusSpringenNicht() {
        for b in TVBrand.allCases {
            let aus = VolumePillar.sparesGauge(b, level: nil)
            XCTAssertEqual(aus, b.tellsVolume, b.rawValue)
            // Wo eine Lautstärke gemeldet wird, ändert Ausschalten nichts.
            if b.tellsVolume { XCTAssertEqual(aus, VolumePillar.sparesGauge(b, level: 18), b.rawValue) }
        }
        XCTAssertEqual(TVBrand.allCases.filter(\.tellsVolume), [.lg, .sony, .philips, .demo])
    }
}
