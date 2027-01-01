import XCTest
@testable import Heimtunnel

/// WireGuard Nr. 3: Zuhause mit Art `.wireGuard`, Weiche und Texte (ohne Gerät prüfbare Teile).
final class WireGuardSchritt3Tests: XCTestCase {
    let text = """
    [Interface]
    PrivateKey = /KYBVnXcGvbw2uGWUNsdHN7L+K9gV2sFdmyuc3NYlV0=
    Address = 192.168.178.201/24

    [Peer]
    PublicKey = q8dX3gw3ebV7MqmF+8FJf8ytjR9Y93uh+mfcL3Hs3wg=
    AllowedIPs = 192.168.178.0/24
    Endpoint = k7m2x9q4w1.myfritz.net:58216
    """

    func testZuhauseAusWireGuardEinstellungen() throws {
        let k = try WireGuardKonfig.lesen(text).get()
        let home = HomeTunnel.wireGuard(name: "  Wohnung Wien ", ersatzName: "Zuhause", konfig: k)
        XCTAssertEqual(home.art, .wireGuard)
        XCTAssertEqual(home.name, "Wohnung Wien")
        XCTAssertEqual(home.serverAdresse, "k7m2x9q4w1.myfritz.net")
        XCTAssertEqual(home.konto, "")
        XCTAssertNil(home.passwortRef)
        XCTAssertNil(home.geheimnisRef)
    }

    func testLeererNameNimmtErsatz() throws {
        let k = try WireGuardKonfig.lesen(text).get()
        XCTAssertEqual(HomeTunnel.wireGuard(name: "   ", ersatzName: "Zuhause", konfig: k).name, "Zuhause")
    }

    func testArtTexteUndSpeicherform() throws {
        XCTAssertEqual(TunnelArt.fritzIPSec.textKey, "kind.fritz")
        XCTAssertEqual(TunnelArt.ikev2.textKey, "kind.ikev2")
        XCTAssertEqual(TunnelArt.wireGuard.textKey, "kind.wireguard")
        // Gespeicherte Zuhause aus Phase 1 bleiben lesbar (Rohwerte unverändert).
        XCTAssertEqual(TunnelArt.fritzIPSec.rawValue, "fritzIPSec")
        XCTAssertEqual(TunnelArt.ikev2.rawValue, "ikev2")
        let k = try WireGuardKonfig.lesen(text).get()
        let home = HomeTunnel.wireGuard(name: "A", ersatzName: "Zuhause", konfig: k)
        let zurueck = try JSONDecoder().decode(HomeTunnel.self, from: JSONEncoder().encode(home))
        XCTAssertEqual(zurueck, home)
    }

    func testKonfigNameMitWireGuardZuhause() throws {
        let k = try WireGuardKonfig.lesen(text).get()
        let home = HomeTunnel.wireGuard(name: "A", ersatzName: "Zuhause", konfig: k)
        XCTAssertEqual(KonfigName.id(aus: KonfigName.text(fuer: home)), home.id)
    }

    func testFehlendeKonfigWirdVerstaendlich() {
        XCTAssertEqual(Fehlertexte.schluessel(fuer: WireGuardFehler.konfigFehlt), "error.config.invalid")
    }

    /// Eine Datei, die nicht da ist, und eine ohne Text haben verschiedene Gründe.
    func testDateiNenntDenGrund() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".conf")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertEqual(WireGuardDatei.lesen(url), .failure(.nichtGeoeffnet))
        try Data([0xFF, 0xFE, 0xC0]).write(to: url)
        XCTAssertEqual(WireGuardDatei.lesen(url), .failure(.keinText))
        try Data(text.utf8).write(to: url)
        XCTAssertEqual(WireGuardDatei.lesen(url), .success(text))
    }

    func testWegIstFreigegeben() {
        XCTAssertTrue(WireGuardFreigabe.sichtbar)
    }
}
