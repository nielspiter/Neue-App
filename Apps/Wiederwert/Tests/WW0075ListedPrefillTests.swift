import XCTest
@testable import Wiederwert

/// WW-0075: Häkchen „eingestellt“ aus dem Einstell-Assistenten (WW-0071) füllt beim Verkauf die Liste
/// „noch online bei …“ (DA-Z2-0014) vor. Nie die Plattform, auf der verkauft wird; Seit der Nachprüfung
/// vom 22.12.2026 (N6) auch willhaben, ricardo und tutti: Sonst bliebe dort ein verkauftes Teil online. Reine Rechnung ohne Uhr: kein `Date()` beteiligt.
final class WW0075ListedPrefillTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testOhneHaekchenBleibtAllesWieBisher() throws {
        let fresh = try item()
        XCTAssertEqual(SoldElsewhere.listedPlatforms(of: fresh), [])
        XCTAssertEqual(SoldElsewhere.prefill(of: fresh, soldOn: .vinted), [])
        fresh.onlinePlatformsRaw = "ebay"
        XCTAssertEqual(SoldElsewhere.prefill(of: fresh, soldOn: .vinted), [.ebay], "gespeicherte Auswahl bleibt")
    }

    func testHaekchenFuellenNochOnlineOhneVerkaufsPlattform() throws {
        let listed = try item()
        listed.listedBoersen = [.kleinanzeigen, .vinted, .ebay]
        XCTAssertEqual(SoldElsewhere.prefill(of: listed, soldOn: .vinted), [.kleinanzeigen, .ebay])
        XCTAssertEqual(SoldElsewhere.prefill(of: listed, soldOn: .ebay), [.vinted, .kleinanzeigen])
    }

    func testAuchWillhabenRicardoTuttiWerdenErinnert() throws {
        let listed = try item()
        listed.listedBoersen = [.willhaben, .ricardo, .tutti, .kleinanzeigen]
        XCTAssertEqual(SoldElsewhere.listedPlatforms(of: listed), [.kleinanzeigen, .willhaben, .ricardo, .tutti])
        XCTAssertEqual(SoldElsewhere.prefill(of: listed, soldOn: .vinted), [.kleinanzeigen, .willhaben, .ricardo, .tutti])
    }

    func testKeineDoppeltenAusGespeichertUndHaekchen() throws {
        let both = try item()
        both.onlinePlatformsRaw = "kleinanzeigen"
        both.listedBoersen = [.kleinanzeigen]
        XCTAssertEqual(SoldElsewhere.prefill(of: both, soldOn: .ebay), [.kleinanzeigen])
    }

    func testUmschaltenBehaeltEingestellteAltePlattform() {
        let listed: [Boerse.ID] = [.vinted, .kleinanzeigen]
        // Verkauft zuerst auf Vinted gewählt, dann auf eBay umgestellt: Vinted ist eingestellt, kommt zurück.
        XCTAssertEqual(SoldElsewhere.switched(online: [.kleinanzeigen], from: .vinted, to: .ebay, listed: listed),
                       [.vinted, .kleinanzeigen])
        // Umstellen auf eine Plattform aus der Liste: sie fällt heraus.
        XCTAssertEqual(SoldElsewhere.switched(online: [.kleinanzeigen], from: .vinted, to: .kleinanzeigen, listed: listed),
                       [.vinted])
        // Nicht eingestellte alte Plattform kommt nicht hinzu.
        XCTAssertEqual(SoldElsewhere.switched(online: [], from: .ebay, to: .vinted, listed: listed), [])
        // Gleiche Plattform: nichts ändert sich.
        XCTAssertEqual(SoldElsewhere.switched(online: [.kleinanzeigen], from: .vinted, to: .vinted, listed: listed),
                       [.kleinanzeigen])
    }

    func testNachDemVerkaufZaehltNurDieBestaetigteAuswahl() throws {
        // Abgewählt im Blatt = nicht mehr online: `others(of:)` liest nur die gespeicherte Auswahl, nicht die Häkchen.
        let sold = try item()
        sold.listedBoersen = [.kleinanzeigen, .ebay]
        sold.soldPlatformRaw = ListingPlatform.vinted.rawValue
        sold.onlinePlatformsRaw = SoldElsewhere.raw([.ebay])
        XCTAssertEqual(SoldElsewhere.others(of: sold), [.ebay])
        XCTAssertEqual(SoldElsewhere.openCount(of: sold), 1)
    }

    func testTexteDeutschUndEnglisch() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            let text = bundle.localizedString(forKey: "sold.stillOnline.fromListed", value: "__fehlt__", table: nil)
            XCTAssertNotEqual(text, "__fehlt__", "Text fehlt: \(lang)")
        }
    }
}
