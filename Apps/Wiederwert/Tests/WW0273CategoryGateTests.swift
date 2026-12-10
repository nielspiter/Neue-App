import XCTest
@testable import Wiederwert

/// WW-0273: Solange die Kategoriepfade ungeprüft sind, steht kein „Kategorie: …“ im Übergabetext und kein eigener Pfad
/// im Assistenten, auch mit neuer Oberfläche.
final class WW0273CategoryGateTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testUngeprueftKeineZeile() throws {
        XCTAssertFalse(PlatformCategory.pathsChecked, "erst nach eingetragener Prüfung (URL, Datum)")
        PlatformCategory.checkedForTests = false
        let analysis = try demo()
        let facts = PlatformCategory.applying(.kind(.jeans), to: PlatformCategory.applying(.audience(.women), to: []))
        for platform in [ListingPlatform.kleinanzeigen, .vinted] {
            XCTAssertNotNil(PlatformCategory.path(analysis, confirmed: facts, platform: platform), "Regel kennt einen Pfad")
            XCTAssertNil(PlatformCategory.listingLine(analysis, confirmed: facts, platform: platform), "aber keine Zeile")
            XCTAssertNil(BoerseCategory.path(analysis, confirmed: facts, platform: platform, surfaceOn: true), "kein eigener Pfad")
        }
    }

    func testMitPruefungWieBisher() throws {
        PlatformCategory.checkedForTests = true
        defer { PlatformCategory.checkedForTests = false }
        let analysis = try demo()
        let facts = PlatformCategory.applying(.kind(.jeans), to: PlatformCategory.applying(.audience(.women), to: []))
        XCTAssertNotNil(PlatformCategory.listingLine(analysis, confirmed: facts, platform: .vinted))
    }
}
