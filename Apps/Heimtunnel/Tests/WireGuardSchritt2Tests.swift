import XCTest
@testable import Heimtunnel

/// WireGuard Schritt 2: App-Seite der Packet-Tunnel-Erweiterung (ohne Gerät prüfbare Teile).
final class WireGuardSchritt2Tests: XCTestCase {
    func testLaufzeitWerteAddierenBytes() {
        let text = "public_key=abc\nrx_bytes=1000\ntx_bytes=200\nlast_handshake_time_sec=1700000000\npublic_key=def\nrx_bytes=24\ntx_bytes=6\n"
        let w = WireGuardVerwaltung.laufzeitLesen(text)
        XCTAssertEqual(w["rx_bytes"], "1024")
        XCTAssertEqual(w["tx_bytes"], "206")
        XCTAssertEqual(w["last_handshake_time_sec"], "1700000000")
    }

    func testLaufzeitWerteLeer() {
        let w = WireGuardVerwaltung.laufzeitLesen("")
        XCTAssertEqual(w["rx_bytes"], "0")
        XCTAssertEqual(w["tx_bytes"], "0")
    }

    func testSchluesselbundKontoJeZuhause() {
        let id = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
        XCTAssertEqual(WireGuardVerwaltung.konto(fuer: id), "11111111-2222-3333-4444-555555555555.wireguard")
    }

    func testErweiterungsKennungPasstZurApp() {
        XCTAssertTrue(WireGuardVerwaltung.erweiterung.hasPrefix("com.nielspiter.heimtunnel."))
    }
}
