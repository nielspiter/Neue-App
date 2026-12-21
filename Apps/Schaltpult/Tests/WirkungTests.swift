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
        XCTAssertFalse(AppNav.tabs(for: .sony).contains(.apps))
        XCTAssertFalse(AppNav.tabs(for: nil).contains(.apps))
        XCTAssertTrue(AppNav.tabs(for: .lg).contains(.apps))
    }

    func testLieblingssenderAltUndNeu() {
        XCTAssertEqual(Favourite.list(from: ""), [Favourite(), Favourite(), Favourite()])
        XCTAssertEqual(Favourite.list(from: "1,2,3").map(\.number), ["1", "2", "3"])
        let list = [Favourite(name: "ARD, 1", number: "1a"), Favourite(), Favourite(name: "ZDF", number: "2")]
        XCTAssertEqual(Favourite.list(from: Favourite.raw(list)), list)
        XCTAssertEqual(list[0].name, "ARD 1")
    }

    func testPruefungFragtDenFernseher() {
        XCTAssertEqual(TVStore.allowed(after: .denied), false)
        XCTAssertEqual(TVStore.allowed(after: .unsupportedModel), false)
        XCTAssertNil(TVStore.allowed(after: .timeout))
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
