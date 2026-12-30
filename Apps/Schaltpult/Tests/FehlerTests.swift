import PhotoCore
import XCTest
@testable import Schaltpult

/// Fernseher zum Mitschreiben: nimmt jede Taste an.
private final class Merker: TVClient, @unchecked Sendable {
    let device: TVDevice
    var keys: [TVKey] = []
    init(_ device: TVDevice) { self.device = device }
    func connect(anew: Bool) async throws {}
    func send(_ key: TVKey) async throws { keys.append(key) }
    func type(_ text: String) async throws {}
    func launch(_ id: String) async throws {}
    func volume() async throws -> TVVolume? { nil }
    func isOn() async throws -> Bool? { nil }
    func disconnect() {}
}

/// Belegte Fehler aus der Durchsicht vom 30.12.2026, je Fehler ein Test.
@MainActor
final class FehlerTests: XCTestCase {
    private func ablage() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

    private func warte(_ bedingung: () -> Bool, line: UInt = #line) async throws {
        for _ in 0..<200 { if bedingung() { return }; try await Task.sleep(nanoseconds: 50_000_000) }
        XCTFail("Bedingung nicht erfüllt", line: line)
    }

    /// Eine negative Zahl oder eine unsinnige Länge von Google TV beendete die App.
    func testUnsinnVomFernseherBeendetNichts() {
        let minusEins = UInt64.max
        XCTAssertEqual(ATVMessage.remoteKind(Proto.bytes(21, Proto.raw(1, minusEins) + Proto.int(2, 5))), .ime(ime: -1, field: 5))
        XCTAssertEqual(ATVMessage.remoteKind(Proto.bytes(20, Proto.bytes(2, Proto.raw(1, minusEins)))), .ime(ime: -1, field: -1))
        XCTAssertEqual(ATVMessage.pairingKind(Proto.raw(2, minusEins)).status, -1)
        XCTAssertEqual(ATVMessage.remoteKind(ATVMessage.pong(minusEins)), ATVMessage.remoteKind(Proto.bytes(9, Proto.raw(1, minusEins))))
        let zuLang = Proto.varint(UInt64(1 << 3 | 2)) + Proto.varint(minusEins) + Data([1, 2])
        XCTAssertTrue(Proto.fields(zuLang).isEmpty)
    }

    /// Zwei Lieblingssender kurz nacheinander: keine gemischte Nummer.
    func testZweiLieblingssenderMischenSichNicht() async throws {
        let d = TVDevice(name: "Wohnzimmer", brand: .samsung, host: "192.0.2.1"), c = Merker(d)
        let s = TVStore(defaults: ablage()) { _ in c }
        s.search = { _ in [] }
        s.add(d)
        s.tune("12", name: "ARD")
        try await warte { c.keys.count == 1 }
        s.tune("20", name: "ZDF")
        try await warte { c.keys.count >= 6 }
        XCTAssertEqual(c.keys, [.digit1, .digit2, .ok, .digit2, .digit0, .ok])
    }

    /// Entfernt und zurückgeholt: derselbe Platz, gewählt wie zuvor, mit allem, was dazugehört.
    func testEntferntKommtVollstaendigZurueck() {
        let s = TVStore(defaults: ablage()) { Merker($0) }
        let a = TVDevice(name: "Küche", brand: .roku, host: "192.0.2.1"), b = TVDevice(name: "Bad", brand: .lg, host: "192.0.2.2")
        s.add(a)
        s.add(b)
        s.select(a.id)
        s.setAppOrder(["x", "y"], for: a)
        PairingStore.save("k", for: a)
        let schluessel = PairingStore.secret(for: a)
        s.takeOut(a.id)
        XCTAssertEqual(s.devices.map(\.id), [b.id])
        XCTAssertNil(PairingStore.secret(for: a), "entfernt heißt entfernt")
        XCTAssertEqual(s.appOrder(for: a), [])
        s.putBack()
        XCTAssertEqual(s.devices.map(\.id), [a.id, b.id])
        XCTAssertEqual(s.current?.id, a.id)
        XCTAssertEqual(s.appOrder(for: a), ["x", "y"])
        XCTAssertEqual(PairingStore.secret(for: a), schluessel)
        XCTAssertNil(s.removed)
        s.remove(a.id)
    }

    /// Ein neuer Fernseher nimmt den Platz ein: Über „Rückgängig“ gibt es keinen zweiten ohne Kauf.
    func testRueckgaengigEndetMitEinemNeuenFernseher() {
        let s = TVStore(defaults: ablage()) { Merker($0) }
        let a = TVDevice(name: "Küche", brand: .roku, host: "192.0.2.1"), b = TVDevice(name: "Bad", brand: .roku, host: "192.0.2.2")
        s.add(a)
        s.takeOut(a.id)
        s.add(b)
        s.putBack()
        XCTAssertEqual(s.devices.map(\.id), [b.id])
    }

    func testLeererNameBleibtDerAlte() {
        let s = TVStore(defaults: ablage()) { Merker($0) }
        let a = TVDevice(name: "Küche", brand: .roku, host: "192.0.2.1")
        s.add(a)
        s.rename(a.id, to: "  ")
        XCTAssertEqual(s.devices.first?.name, "Küche")
        s.rename(a.id, to: " Bad ")
        XCTAssertEqual(s.devices.first?.name, "Bad")
    }

    func testNameOhneNummerGehtNichtStillVerloren() {
        XCTAssertTrue(Favourite.lacksNumber(name: "ARD", number: ""))
        XCTAssertFalse(Favourite.lacksNumber(name: "", number: ""), "leer heißt: Platz frei machen")
        XCTAssertFalse(Favourite.lacksNumber(name: "", number: "1"))
    }

    func testBeimSendenGetipptesBleibt() {
        XCTAssertEqual(KeyboardView.rest(of: "Tatort", after: "Tatort"), "")
        XCTAssertEqual(KeyboardView.rest(of: "Tatort heute", after: "Tatort"), " heute")
        XCTAssertEqual(KeyboardView.rest(of: "Krimi", after: "Tatort"), "Krimi")
    }

    func testAlterFehlerVerschwindetWennErWiederAntwortet() {
        XCTAssertNil(KeyboardView.fault(.notReachable, link: .ready))
        XCTAssertEqual(KeyboardView.fault(.notReachable, link: .silent), .notReachable)
        XCTAssertEqual(KeyboardView.fault(.noField, link: .ready), .noField)
    }

    func testNamenOhneUmschreibung() {
        XCTAssertEqual(XMLTag.value("n", in: "<n>Mom &amp; Dad&apos;s TV</n>"), "Mom & Dad's TV")
        XCTAssertEqual(XMLTag.plain("&amp;lt;"), "&lt;", "nur einmal gelesen")
    }

    /// Ohne Verbindung ist offen, ob es einen Kauf gibt.
    func testWiederherstellenSagtNurWasEsWeiss() {
        XCTAssertEqual(Purchases.RestoreOutcome.unreachable.noteKey, "plus.restore.offline")
        XCTAssertEqual(Purchases.RestoreOutcome.notFound.noteKey, "plus.restore.none")
        XCTAssertNil(Purchases.RestoreOutcome.cancelled.noteKey)
    }
}
