import XCTest
@testable import Schaltpult

/// Prüft die Wirkung gegen einen nachgebauten Fernseher (`FakeTV`): Kommt die Taste an, wird ein Fehler sichtbar?
final class SamsungWirkungTests: XCTestCase {
    private func samsung() throws -> FakeTV {
        try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.connect","data":{"id":"x"}}"#] : [] })
    }

    func testSpaetesZulassenUndNeuVerbindenNachRuhe() async throws {
        let tv = try samsung()
        tv.greetingDelay = 6      // länger als die frühere Frist von 4 s
        let port = try await tv.start()
        defer { tv.stop() }
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "localhost"), base: "ws://localhost:\(port)")
        try await c.connect()
        try await c.send(.mute)
        try await warte { tv.received.contains { $0.contains("KEY_MUTE") } }

        // Fernseher trennt nach Ruhe: Die nächste Taste muss trotzdem ankommen.
        tv.greetingDelay = 0
        tv.dropAll()
        try await Task.sleep(nanoseconds: 700_000_000)
        try await c.send(.home)
        try await warte { tv.received.contains { $0.contains("KEY_HOME") } }
        XCTAssertEqual(tv.connectionCount, 2)
        c.disconnect()
    }

    func testAblehnungWirdGemeldet() async throws {
        let tv = try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.unauthorized"}"#] : [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "localhost"), base: "ws://localhost:\(port)")
        await erwarte(.denied) { try await c.connect() }
    }

    func testAppListe() async throws {
        let tv = try FakeTV(.socket { m in
            if m.isEmpty { return [#"{"event":"ms.channel.connect","data":{}}"#] }
            return m.contains("ed.installedApp.get")
                ? [#"{"event":"ed.installedApp.get","data":{"data":[{"appId":"111","name":"Mediathek"}]}}"#] : []
        })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "localhost"), base: "ws://localhost:\(port)")
        let apps = try await c.apps()
        XCTAssertEqual(apps, [TVApp(id: "111", name: "Mediathek")])
        try await c.launch("111")
        try await warte { tv.received.contains { $0.contains("ed.apps.launch") && $0.contains("111") } }
        c.disconnect()
    }
}

final class LGWirkungTests: XCTestCase {
    /// Nachbau: antwortet auf jede Anfrage mit derselben Kennung; `reject` lehnt einen Befehl ab.
    private func lg(reject: String? = nil) async throws -> (FakeTV, LGClient) {
        let box = PortBox()
        let tv = try FakeTV(.socket { m in
            let o = TVMessage(text: m).object
            guard let id = o["id"] as? String else { return [] }
            if o["type"] as? String == "register" {
                return [#"{"type":"response","id":"register_0","payload":{"pairingType":"PROMPT"}}"#,
                        #"{"type":"registered","id":"register_0","payload":{"client-key":"k"}}"#]
            }
            if o["type"] as? String == "hello" { return [#"{"type":"hello","id":"\#(id)","payload":{"deviceOS":"webOS"}}"#] }
            let uri = o["uri"] as? String ?? ""
            if let reject, uri.contains(reject) { return [#"{"type":"error","id":"\#(id)","error":"401 insufficient permissions","payload":{}}"#] }
            if uri.contains("getPointerInputSocket") {
                return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true,"socketPath":"ws://localhost:\#(box.port)/pointer"}}"#]
            }
            if uri.contains("getVolume") {
                return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true,"volumeStatus":{"volume":21,"maxVolume":100}}}"#]
            }
            return [#"{"type":"response","id":"\#(id)","payload":{"returnValue":true}}"#]
        })
        box.port = try await tv.start()
        return (tv, LGClient(device: TVDevice(name: "t", brand: .lg, host: "localhost"), base: "ws://localhost:\(box.port)"))
    }

    func testPfeilKommtNachSechsmalLauterAn() async throws {
        let (tv, c) = try await lg()
        defer { tv.stop() }
        for _ in 0..<6 { try await c.send(.volumeUp) }
        try await c.send(.right)
        try await warte { tv.received.contains { $0.contains("name:RIGHT") } }
        for key in TVKey.winds { try await c.send(key) }
        try await warte { tv.received.contains { $0.contains("name:REWIND") } && tv.received.contains { $0.contains("name:FASTFORWARD") } }
        XCTAssertEqual(tv.received.filter { $0.contains("volumeUp") }.count, 6)
        let v = try await c.volume()
        XCTAssertEqual(v, TVVolume(level: 21, max: 100))
        c.disconnect()
    }

    func testAblehnungEinesBefehlsWirdSichtbar() async throws {
        let (tv, c) = try await lg(reject: "volumeUp")
        defer { tv.stop() }
        await erwarte(.denied) { try await c.send(.volumeUp) }
        try await c.send(.volumeDown)
        c.disconnect()
    }

    func testNurWebOSWirdAlsLGErkannt() async throws {
        let (tv, _) = try await lg()
        defer { tv.stop() }
        let port = try XCTUnwrap(tv.port)
        let found = await TVFinder.confirm(host: "localhost", brand: .lg, base: "ws://localhost:\(port)")
        XCTAssertEqual(found?.brand, .lg)
        // Irgendein anderes Gerät mit offenem Port, das nicht antwortet wie webOS.
        let other = try FakeTV(.http { _, _ in (404, "") })
        let otherPort = try await other.start()
        defer { other.stop() }
        let none = await TVFinder.confirm(host: "localhost", brand: .lg, base: "ws://localhost:\(otherPort)")
        XCTAssertNil(none)
    }
}

final class HTTPWirkungTests: XCTestCase {
    func testRouterIstKeinFernseher() async throws {
        let router = try FakeTV(.http { _, _ in (404, "<html>Router</html>") })
        let port = try await router.start()
        defer { router.stop() }
        for b in [TVBrand.sony, .philips, .roku, .samsung] {
            let found = await TVFinder.confirm(host: "localhost", brand: b, base: "http://localhost:\(port)")
            XCTAssertNil(found, "\(b)")
        }
        // Auch „200 OK“ mit einer Webseite macht noch keinen Fernseher.
        let page = try FakeTV(.http { _, _ in (200, "<html>NAS</html>") })
        let pagePort = try await page.start()
        defer { page.stop() }
        for b in [TVBrand.sony, .philips, .roku, .samsung] {
            let found = await TVFinder.confirm(host: "localhost", brand: b, base: "http://localhost:\(pagePort)")
            XCTAssertNil(found, "\(b)")
        }
    }

    func testBraviaWirdErkanntUndFalscherSchluesselAbgelehnt() async throws {
        let tv = try FakeTV(.http { request, body in
            if body.contains("getInterfaceInformation") {
                return (200, #"{"result":[{"productName":"BRAVIA","modelName":"KD-55XH90"}],"id":1}"#)
            }
            return request.contains("IRCC") ? (200, "") : (403, #"{"error":[403,"Forbidden"],"id":1}"#)
        })
        let port = try await tv.start()
        defer { tv.stop() }
        let base = "http://localhost:\(port)"
        let found = await TVFinder.confirm(host: "localhost", brand: .sony, base: base)
        XCTAssertEqual(found?.model, "KD-55XH90")
        let c = SonyClient(device: TVDevice(name: "t", brand: .sony, host: "localhost"), psk: "9999", base: base)
        await erwarte(.denied) { try await c.connect() }
    }

    func testNeuerPhilipsMeldetFehlerStattStille() async throws {
        let tv = try FakeTV(.http { _, _ in (401, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = PhilipsClient(device: TVDevice(name: "t", brand: .philips, host: "localhost"), base: "http://localhost:\(port)")
        await erwarte(.unsupportedModel) { try await c.connect() }
        await erwarte(.unsupportedModel) { try await c.send(.mute) }
    }

    /// Roku: Nur was die Schnittstelle kann, und eine Absage ist kein „gesendet“.
    func testRokuSendetNurEchteTasten() async throws {
        let tv = try FakeTV(.http { request, _ in (request.contains("InputHDMI1") ? 404 : 200, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = RokuClient(device: TVDevice(name: "t", brand: .roku, host: "localhost"), base: "http://localhost:\(port)")
        try await c.send(.home)
        await erwarte(.unsupportedKey) { try await c.send(.digit1) }
        await erwarte(.unsupportedKey) { try await c.send(.source) }
        try await c.type("a1")
        XCTAssertEqual(tv.received.map { $0.trimmingCharacters(in: .whitespaces) },
                       ["POST /keypress/Home", "POST /keypress/InputHDMI1", "POST /keypress/Lit_a", "POST /keypress/Lit_1"])
    }

    /// FM1: Ein Tipp auf Zurück- oder Vorspulen ist genau ein Befehl am Fernseher.
    func testSpulenKommtAn() async throws {
        let tv = try FakeTV(.http { _, _ in (200, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = RokuClient(device: TVDevice(name: "t", brand: .roku, host: "localhost"), base: "http://localhost:\(port)")
        for key in TVKey.winds { try await c.send(key) }
        XCTAssertEqual(tv.received.map { $0.trimmingCharacters(in: .whitespaces) }, ["POST /keypress/Rev", "POST /keypress/Fwd"])
    }

    /// Eine Taste von vorhin (App lag im Hintergrund) wird auch beim zweiten Versuch nicht mehr gesendet.
    func testAbgelaufeneTasteWirdNichtGesendet() async throws {
        let tv = try FakeTV(.http { _, _ in (200, "") })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = RokuClient(device: TVDevice(name: "t", brand: .roku, host: "localhost"), base: "http://localhost:\(port)")
        let vorbei = ContinuousClock.now - .seconds(1), gleich = ContinuousClock.now + .seconds(5)
        await KeyAge.$until.withValue(vorbei) { await erwarte(.timeout) { try await c.send(.home) } }
        XCTAssertEqual(tv.received, [])
        try await KeyAge.$until.withValue(gleich) { try await c.send(.home) }
        XCTAssertEqual(tv.received.count, 1)
    }

    func testAlterPhilipsNimmtTasteUeberSeineFassung() async throws {
        let tv = try FakeTV(.http { request, _ in
            if request == "GET /1/system" { return (200, #"{"name":"Wohnzimmer","model":"42PFL"}"#) }
            return request == "POST /1/input/key" ? (200, "") : (404, "")
        })
        let port = try await tv.start()
        defer { tv.stop() }
        let c = PhilipsClient(device: TVDevice(name: "t", brand: .philips, host: "localhost"), base: "http://localhost:\(port)")
        try await c.send(.mute)
        XCTAssertTrue(tv.received.contains { $0.contains("/1/input/key") && $0.contains("Mute") })
    }
}

@MainActor
final class AblaufTests: XCTestCase {
    private func store() -> TVStore { TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!) }

    func testBeispielVerbrauchtKeinenGratisPlatz() {
        let s = store()
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        XCTAssertFalse(s.needsPurchase(for: .lg, hasAccess: false))
        s.add(TVDevice(name: "Wohnzimmer", brand: .lg, host: "192.168.1.5"))
        XCTAssertTrue(s.needsPurchase(for: .roku, hasAccess: false))
        XCTAssertFalse(s.needsPurchase(for: .roku, hasAccess: true))
        XCTAssertFalse(s.needsPurchase(for: .demo, hasAccess: false))
    }

    func testGesendetNurWennAngenommen() async {
        let s = store()
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        let ok = await s.type("Tatort")
        XCTAssertTrue(ok)
        s.add(TVDevice(name: "Bravia", brand: .sony, host: "127.0.0.1"))
        let sony = await s.type("Tatort")
        XCTAssertFalse(sony)
        XCTAssertEqual(s.lastError, .unsupportedKey)
        XCTAssertFalse(TVBrand.sony.canType)
    }

    func testLautstaerkeZeigtDenEchtenWert() async throws {
        let s = store()
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        await s.refreshVolume()
        XCTAssertEqual(s.volume?.level, 18)
        s.press(.volumeUp)
        try await warte { await s.volume?.level == 19 }
    }

    func testAusgeschalteterFernseherSagtDassEinschaltenNichtGeht() async throws {
        let s = store()
        s.add(TVDevice(name: "LG", brand: .lg, host: "127.0.0.1"))
        s.press(.power)
        try await warte { await s.lastError == .powerOff }
        XCTAssertEqual(s.powerTitle, T("key.power"))
    }

    func testBezahlseiteNenntNurBezahltes() {
        XCTAssertEqual(AppRecipe.paywall.benefits.map(\.text), [T("paywall.b.devices"), T("paywall.b.label")])
    }

    func testAppsNurWoEsAppsGibt() {
        XCTAssertFalse(AppNav.shortcuts(for: .sony).contains(.apps))
        XCTAssertFalse(AppNav.shortcuts(for: .philips).contains(.apps))
        XCTAssertFalse(AppNav.shortcuts(for: nil).contains(.apps))
        XCTAssertEqual(AppNav.shortcuts(for: .lg), [.apps, .tafel, .keyboard])
    }

    func testLieblingssenderAltUndNeu() {
        XCTAssertEqual(Favourite.list(from: ""), [Favourite(), Favourite(), Favourite()])
        XCTAssertEqual(Favourite.list(from: "1,2,3").map(\.number), ["1", "2", "3"])
        let list = [Favourite(name: "ARD, 1", number: "1a"), Favourite(), Favourite(name: "ZDF", number: "2")]
        XCTAssertEqual(Favourite.list(from: Favourite.raw(list)), list)
        XCTAssertEqual(list[0].name, "ARD 1")
    }

    func testPruefungFragtDenFernseher() {
        XCTAssertEqual(ConnectionCheck.Access(after: .denied), .denied)
        XCTAssertEqual(ConnectionCheck.Access(after: .unsupportedModel), .unsupported)
        XCTAssertEqual(ConnectionCheck.Access(after: .needsPairing), .unpaired)
        for e in [TVError.timeout, .notReachable, .protocolError("x")] { XCTAssertEqual(ConnectionCheck.Access(after: e), .unclear) }
    }
}

/// Ein Fernseher, der nicht antwortet, darf die Tasten nicht minutenlang aufstauen.
@MainActor
final class StummerFernseherTests: XCTestCase {
    private func dauer(_ arbeit: () async -> Void) async -> TimeInterval {
        let start = Date()
        await arbeit()
        return Date().timeIntervalSince(start)
    }

    func testOhneHandschlagIstNachVierSekundenSchluss() async throws {
        let tv = try FakeTV(.silent)
        let port = try await tv.start()
        defer { tv.stop() }
        let samsung = SamsungClient(device: TVDevice(name: "t", brand: .samsung, host: "localhost"), base: "ws://localhost:\(port)")
        let a = await dauer { await erwarte(.notReachable) { try await samsung.send(.mute) } }
        XCTAssertLessThan(a, 4)
        let lg = LGClient(device: TVDevice(name: "t", brand: .lg, host: "localhost"), base: "ws://localhost:\(port)")
        let b = await dauer { await erwarte(.notReachable) { try await lg.send(.volumeUp) } }
        XCTAssertLessThan(b, 4)
        let c = await dauer { await erwarte(.notReachable) { try await lg.send(.right) } }
        XCTAssertLessThan(c, 4)
    }

    func testFuenfTastenStauenSichNicht() async throws {
        let tv = try FakeTV(.silent)
        let port = try await tv.start()
        defer { tv.stop() }
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!) { d in
            LGClient(device: d, base: "ws://localhost:\(port)")
        }
        s.add(TVDevice(name: "LG", brand: .lg, host: "localhost"))
        let start = Date()
        for k in [TVKey.up, .down, .ok, .home, .back] { s.press(k) }
        try await warte { await s.lastError == .notReachable }
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertLessThan(Date().timeIntervalSince(start), 5)
        XCTAssertLessThanOrEqual(tv.connectionCount, 2, "wartende Tasten sind verworfen, nicht einzeln versucht")
        // Eine neue Taste danach wird wieder versucht.
        let before = tv.connectionCount
        s.press(.ok)
        try await warte { tv.connectionCount > before }
    }

    /// Das WLAN fällt weg, ohne dass sich der Fernseher abmeldet: Die Taste darf nicht als gesendet gelten.
    func testToteLeitungFaelltVorDerTasteAuf() async throws {
        let tv = try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.connect","data":{}}"#] : [] })
        let port = try await tv.start()
        let ws = TVSocket(url: try XCTUnwrap(URL(string: "ws://localhost:\(port)")))
        try await ws.start()
        let there = await ws.alive(quiet: 0)
        XCTAssertTrue(there)
        tv.stop()
        try await Task.sleep(nanoseconds: 300_000_000)
        let gone = await ws.alive(quiet: 0)
        XCTAssertFalse(gone)
        await erwarte(.notReachable) { try await ws.send("x") }
    }
}

/// Der Router vergibt neue Adressen: Der eigene Fernseher bleibt der eigene Fernseher.
@MainActor
final class NeueAdresseTests: XCTestCase {
    private func store() -> TVStore { TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!) }

    func testSelberFernseherKostetNichtsUndBehaeltSeineKopplung() {
        let s = store()
        let alt = TVDevice(name: "Wohnzimmer", brand: .lg, host: "192.168.1.5", serial: "uuid-1", ownName: "LG webOS")
        s.add(alt)
        let fund = FoundTV(host: "192.168.1.9", brand: .lg, name: "LG webOS", model: "", serial: "uuid-1")
        XCTAssertEqual(s.step(for: fund, silent: [alt.id], hasAccess: false), .adopt(alt))
        s.move(alt, to: fund)
        XCTAssertEqual(s.devices.count, 1)
        XCTAssertEqual(s.current?.host, "192.168.1.9")
        XCTAssertEqual(s.current?.name, "Wohnzimmer")
        // Der Kopplungs-Schlüssel liegt im Schlüsselbund unter dieser Kennung: gleiche Kennung = Kopplung bleibt.
        XCTAssertEqual(s.current?.id, alt.id)
    }

    func testOhneKennungEntscheidetNameOderRueckfrage() {
        let s = store()
        // Gespeichert mit einer älteren Fassung, ohne Kennung.
        let alt = TVDevice(name: "LG webOS", brand: .lg, host: "192.168.1.5")
        s.add(alt)
        let fund = FoundTV(host: "192.168.1.9", brand: .lg, name: "LG webOS", model: "", serial: "uuid-1")
        XCTAssertEqual(s.step(for: fund, silent: [alt.id], hasAccess: false), .ask(alt), "nachfragen statt Bezahlseite")
        XCTAssertEqual(s.step(for: fund, silent: [], hasAccess: false), .paywall, "der alte antwortet noch: wirklich ein zweiter")
        XCTAssertEqual(s.step(for: fund, silent: [], hasAccess: true), .connect)

        let samsung = TVDevice(name: "[TV] Schlafzimmer", brand: .samsung, host: "192.168.1.6", model: "UE50")
        s.add(samsung)
        let gleich = FoundTV(host: "192.168.1.7", brand: .samsung, name: "[TV] Schlafzimmer", model: "UE50")
        XCTAssertEqual(s.step(for: gleich, silent: [samsung.id], hasAccess: false), .adopt(samsung))
    }

    func testAndereKennungIstEinAndererFernseher() {
        let alt = TVDevice(name: "Küche", brand: .roku, host: "192.168.1.5", serial: "A")
        let fund = FoundTV(host: "192.168.1.9", brand: .roku, name: "Küche", model: "", serial: "B")
        XCTAssertEqual(fund.match([alt], silent: [alt.id]), .new)
    }

    func testAlteGespeicherteListeBleibtLesbar() throws {
        let alt = #"[{"id":"7E1F0A52-3B3C-4E1E-9A54-0C7E8C0B7C11","name":"TV","brand":"lg","host":"192.168.1.5","model":""}]"#
        let list = try JSONDecoder().decode([TVDevice].self, from: Data(alt.utf8))
        XCTAssertNil(list.first?.serial)
    }
}

/// Google TV: Text nur in ein wirklich offenes Feld.
@MainActor
final class GoogleTVTextTests: XCTestCase {
    /// Nachgebaute Leitung: spielt vorgegebene Nachrichten ab und merkt sich, was gesendet wurde.
    private final class FakeWire: ATVWire, @unchecked Sendable {
        private let lock = NSLock()
        private var script: [Data]
        private var out: [Data] = []
        init(_ script: [Data]) { self.script = script }
        var sent: [Data] { lock.lock(); defer { lock.unlock() }; return out }
        private func note(_ m: Data) { lock.lock(); out.append(m); lock.unlock() }
        private func next() -> Data? { lock.lock(); defer { lock.unlock() }; return script.isEmpty ? nil : script.removeFirst() }
        func send(_ message: Data) async throws { note(message) }
        func receive() async throws -> Data {
            if let m = next() { return m }
            try await Task.sleep(nanoseconds: 60_000_000_000)
            throw TVError.notReachable
        }
        func close() {}
    }

    private func store(_ wire: FakeWire) -> TVStore {
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!) { d in AndroidTVClient(device: d) { _ in wire } }
        s.add(TVDevice(name: "Google TV", brand: .androidTV, host: "192.168.1.8"))
        return s
    }

    func testOhneOffenesFeldNichtGesendet() async {
        let wire = FakeWire([ATVMessage.remoteSetActive()])
        let s = store(wire)
        let ok = await s.type("Tatort")
        XCTAssertFalse(ok)
        XCTAssertEqual(s.lastError, .noField)
        XCTAssertFalse(wire.sent.contains(ATVMessage.imeText("Tatort", ime: 0, field: 0)))
    }

    func testMitOffenemFeldKommtDerTextAn() async {
        let wire = FakeWire([ATVMessage.remoteSetActive(), Proto.bytes(21, Proto.int(1, 3) + Proto.int(2, 5))])
        let s = store(wire)
        let ok = await s.type("Tatort")
        XCTAssertTrue(ok)
        XCTAssertTrue(wire.sent.contains(ATVMessage.imeText("Tatort", ime: 3, field: 5)))
    }

    /// Verschwindet Google TV mitten im Gebrauch, ist das „keine Verbindung“ und nicht nur eine langsame Taste.
    func testKeinHandschlagHeisstNichtErreichbar() async {
        let wire = FakeWire([])
        let c = AndroidTVClient(device: TVDevice(name: "Google TV", brand: .androidTV, host: "192.168.1.8")) { _ in wire }
        await erwarte(.notReachable) { try await c.send(.ok) }
        XCTAssertEqual(wire.sent, [])
    }

    /// M3: Das Suchfeld ist wieder zu. Der Text darf nicht mehr als gesendet gelten.
    func testGeschlossenesFeldNimmtKeinenTextMehr() {
        let state = ATVState()
        XCTAssertNil(state.openField)
        state.update(ime: 3, field: 5)
        XCTAssertEqual(state.openField?.field, 5)
        state.update(ime: -1, field: 0)
        XCTAssertNil(state.openField)
        // Wieder offen, auch wenn nur der Feldzähler kommt; der Eingabe-Zähler gilt weiter.
        state.update(ime: -1, field: 6)
        XCTAssertEqual(state.openField?.ime, 3)
        XCTAssertEqual(state.openField?.field, 6)
    }
}

/// M1: Der Fernseher hat die Kopplung vergessen.
@MainActor
final class NeuKoppelnTests: XCTestCase {
    private func store(_ make: @escaping (TVDevice) -> TVClient) -> TVStore {
        TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!, make: make)
    }

    func testNachZehnSekundenZugelassen() async throws {
        let tv = try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.connect","data":{"token":"neu"}}"#] : [] })
        tv.greetingDelay = 10
        let port = try await tv.start()
        defer { tv.stop() }
        let s = store { SamsungClient(device: $0, base: "ws://localhost:\(port)") }
        let d = TVDevice(name: "Oma", brand: .samsung, host: "localhost")
        s.add(TVDevice(name: "Küche", brand: .demo, host: "demo"))
        s.add(d)
        s.add(TVDevice(name: "Bad", brand: .roku, host: "192.168.1.9"))
        PairingStore.save("alt", for: d)
        defer { PairingStore.remove(for: d) }
        let hasKeychain = PairingStore.secret(for: d) == "alt"

        let e = await s.pair(d)
        XCTAssertNil(e)
        s.add(d)
        XCTAssertEqual(s.devices.map(\.name), ["Küche", "Oma", "Bad"], "ein Eintrag, gleicher Name, gleicher Platz")
        XCTAssertEqual(s.current?.id, d.id)
        if hasKeychain { XCTAssertEqual(PairingStore.secret(for: d), "neu") }
        s.press(.mute)
        try await warte { tv.received.contains { $0.contains("KEY_MUTE") } }
    }

    /// Klappt es nicht, bleibt alles wie vorher: ein Eintrag, der alte Schlüssel.
    func testAbgelehntVerliertNichts() async throws {
        let tv = try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.unauthorized"}"#] : [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let s = store { SamsungClient(device: $0, base: "ws://localhost:\(port)") }
        let d = TVDevice(name: "Oma", brand: .samsung, host: "localhost")
        s.add(d)
        PairingStore.save("alt", for: d)
        defer { PairingStore.remove(for: d) }
        let before = PairingStore.secret(for: d)
        let e = await s.pair(d)
        XCTAssertEqual(e, .denied)
        XCTAssertEqual(PairingStore.secret(for: d), before)
        XCTAssertEqual(s.devices.count, 1)
    }

    func testAbbrechenBeendetDasWarten() async throws {
        let tv = try FakeTV(.socket { _ in [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let s = store { SamsungClient(device: $0, base: "ws://localhost:\(port)") }
        let d = TVDevice(name: "Oma", brand: .samsung, host: "localhost")
        s.add(d)
        let start = Date()
        let work = Task { await s.pair(d) }
        try await Task.sleep(nanoseconds: 1_500_000_000)
        XCTAssertTrue(s.busy)
        work.cancel()
        let e = await work.value
        XCTAssertNotNil(e)
        XCTAssertFalse(s.busy)
        XCTAssertLessThan(Date().timeIntervalSince(start), 8)
    }

    func testFrageAmFernseherWirdErkannt() {
        let asks = TVMessage(text: #"{"type":"response","id":"register_0","payload":{"pairingType":"PROMPT"}}"#)
        XCTAssertTrue(LGClient.asks(asks))
        XCTAssertFalse(LGClient.asks(TVMessage(text: #"{"type":"registered","id":"register_0","payload":{"client-key":"k"}}"#)))
        for b in TVBrand.allCases { XCTAssertTrue(b.asksPairing(after: .needsPairing), b.rawValue) }
        for b in TVBrand.allCases { XCTAssertFalse(b.asksPairing(after: .notReachable), b.rawValue) }
    }
}

/// M2: Neue Adresse, während die App offen war.
@MainActor
final class WiederfindenTests: XCTestCase {
    func testTasteScheitertDannNeueAdresse() async throws {
        let tv = try FakeTV(.socket { $0.isEmpty ? [#"{"event":"ms.channel.connect","data":{}}"#] : [] })
        let port = try await tv.start()
        defer { tv.stop() }
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!, make: { d in
            SamsungClient(device: d, base: d.host == "neu" ? "ws://localhost:\(port)" : "ws://localhost:1")
        })
        let counter = Zaehler()
        s.ownAddress = { "192.0.2.50" }
        s.search = { brand in
            counter.n += 1
            return [FoundTV(host: "neu", brand: brand, name: "[TV]", model: "UE50", serial: "S1")]
        }
        s.add(TVDevice(name: "Wohnzimmer", brand: .samsung, host: "alt", model: "UE50", serial: "S1"))
        s.press(.mute)
        try await warte { await s.current?.host == "neu" }
        XCTAssertEqual(counter.n, 1)
        XCTAssertEqual(s.reachable, true)
        XCTAssertNil(s.lastError)
        XCTAssertEqual(s.devices.map(\.name), ["Wohnzimmer"])
        s.press(.home)
        try await warte { tv.received.contains { $0.contains("KEY_HOME") } }
    }

    /// Die Suche fragt das ganze WLAN ab: höchstens einmal je Minute.
    func testHoechstensEinmalJeMinute() async {
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let counter = Zaehler()
        s.ownAddress = { "192.0.2.50" }
        s.search = { _ in counter.n += 1; return [] }
        let d = TVDevice(name: "LG", brand: .lg, host: "192.168.1.5")
        s.add(d)
        let t = Date()
        await s.lookAgain(d, now: t)
        await s.lookAgain(d, now: t.addingTimeInterval(30))
        XCTAssertEqual(counter.n, 1)
        await s.lookAgain(d, now: t.addingTimeInterval(61))
        XCTAssertEqual(counter.n, 2)
    }
}

/// D1, D2, D6: Umriss, Schilder, Kacheln.
@MainActor
final class UmrissTests: XCTestCase {
    func testJedeTasteWirdGespiegelt() {
        XCTAssertEqual(TVStore.mirror(of: .left, brand: .lg, now: nil), .arrow(.left))
        XCTAssertEqual(TVStore.mirror(of: .power, brand: .lg, now: nil), .off)
        XCTAssertEqual(TVStore.mirror(of: .power, brand: .samsung, now: nil), .text(T("tafel.power")), "Samsung kann damit auch angehen")
        XCTAssertEqual(TVStore.mirror(of: .digit1, brand: .lg, now: nil), .text("1"))
        XCTAssertEqual(TVStore.mirror(of: .digit2, brand: .lg, now: .text("1")), .text("12"))
        XCTAssertEqual(TVStore.mirror(of: .digit2, brand: .lg, now: .text("Netflix")), .text("2"))
        XCTAssertEqual(TVStore.mirror(of: .digit5, brand: .lg, now: .text("1234")), .text("5"))
        for key in TVKey.allCases { XCTAssertFalse(key.word.isEmpty || key.word.hasPrefix("key."), key.rawValue) }
    }

    func testSenderNameStehtDarinUndGehtWieder() async throws {
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        s.press(.digit1, saying: "ARD")
        s.press(.ok, saying: "ARD")
        try await warte { await s.shown == "ARD" }
        try await warte { await s.shown == nil }
    }

    func testPfeileStehenGleichHoch() {
        let platz = CGSize(width: 145, height: 88)
        XCTAssertTrue(RockerText.fit(["Poprzedni kanał", "Następny kanał"], in: platz, large: true).two)
        XCTAssertFalse(RockerText.fit(["Leiser", "Lauter"], in: platz, large: true).two)
    }

    /// Der Daumen findet jede App blind: Öffnen ändert nur die Markierung, nie die Reihenfolge.
    func testGeoeffneteAppBleibtAnIhremPlatz() async throws {
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        let d = TVDevice(name: "Beispiel", brand: .demo, host: "demo")
        s.add(d)
        let before = try await s.apps().get()
        s.setAppOrder(before.reversed().map(\.id), for: d)
        let own = try await s.apps().get()
        XCTAssertEqual(own, before.reversed())
        await s.launch(own[3])
        let after = try await s.apps().get()
        XCTAssertEqual(after, own)
        XCTAssertEqual(Set(after.map(\.id)).count, after.count, "keine App steht doppelt")
        XCTAssertEqual(s.lastApp(for: d), own[3].id)
    }
}

private final class Zaehler: @unchecked Sendable { var n = 0 }

/// Was das Pult zeigt, hat der Fernseher wirklich gemeldet.
@MainActor
final class AnzeigeTests: XCTestCase {
    func testUmrissZeigtNurBestaetigtes() async throws {
        let s = TVStore(defaults: UserDefaults(suiteName: "test-\(UUID().uuidString)")!)
        s.add(TVDevice(name: "Beispiel", brand: .demo, host: "demo"))
        XCTAssertNil(s.shown)
        s.press(.volumeUp)
        try await warte { await s.shown == T("tv.volume", 19) }
        await s.launch(TVApp(id: "x", name: "Mediathek"))
        XCTAssertEqual(s.shown, "Mediathek")
        XCTAssertEqual(s.current.flatMap { s.lastApp(for: $0) }, "x")
        s.press(.mute)
        try await warte { await s.shown == T("key.mute") }
    }

    func testAppReihenfolge() {
        let a = TVApp(id: "a", name: "A"), b = TVApp(id: "b", name: "B"), c = TVApp(id: "c", name: "C")
        XCTAssertEqual(TVApp.sorted([a, b, c], by: ["c", "weg", "a"]), [c, a, b])
        XCTAssertEqual(TVApp.sorted([a, b, c], by: []), [a, b, c])
    }

    func testKaufHeisstUeberallGleich() {
        for key in AppRecipe.coreTexts {
            let text = AppRecipe.config.texts[key] ?? ""
            XCTAssertNotEqual(text, "core.\(key)", key)
            XCTAssertFalse(text.contains("Premium"), key)
        }
    }

    func testSchildBleibtImBildausschnitt() {
        let frame = CGSize(width: 360, height: 160)
        let r = LabelPhoto.place(image: CGSize(width: 1200, height: 1600), in: frame, focus: CGRect(x: 0.2, y: 0.9, width: 0.3, height: 0.05))
        XCTAssertEqual(r.width, 360, accuracy: 0.5)
        XCTAssertGreaterThanOrEqual(r.maxY, 160 - 0.5)
        let mid = r.minY + 0.925 * r.height
        XCTAssertTrue((0...160).contains(mid))
    }
}

/// Merkt sich den Port, den der Nachbau erst beim Start bekommt.
private final class PortBox: @unchecked Sendable { var port: UInt16 = 0 }

/// Wartet bis zu 8 s, bis die Bedingung stimmt.
private func warte(_ bedingung: @escaping () async -> Bool, file: StaticString = #filePath, line: UInt = #line) async throws {
    for _ in 0..<80 {
        if await bedingung() { return }
        try await Task.sleep(nanoseconds: 100_000_000)
    }
    XCTFail("Bedingung nicht erfüllt", file: file, line: line)
}

private func erwarte(_ fehler: TVError, file: StaticString = #filePath, line: UInt = #line, _ arbeit: () async throws -> Void) async {
    do {
        try await arbeit()
        XCTFail("Kein Fehler, erwartet: \(fehler)", file: file, line: line)
    } catch { XCTAssertEqual(error as? TVError, fehler, file: file, line: line) }
}
