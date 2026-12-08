import XCTest
@testable import Wiederwert

/// WW-0094: „Deine Handschrift“. Fester Satz am Ende jedes Inseratstexts, einmal gefragt ab dem 3. übergebenen Teil.
/// Fester Zeitpunkt (nie `Date()`), eigener Speicher je Test.
final class WW0094SignatureTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func freshDefaults() -> UserDefaults {
        let name = "WW0094Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testEinmalFragenAbDemDrittenTeil() {
        let defaults = freshDefaults()
        XCTAssertFalse(ListingSignature.shouldAsk(handedOver: 2, surfaceOn: true, defaults: defaults))
        XCTAssertTrue(ListingSignature.shouldAsk(handedOver: 3, surfaceOn: true, defaults: defaults))
        XCTAssertFalse(ListingSignature.shouldAsk(handedOver: 3, surfaceOn: false, defaults: defaults), "alte Oberfläche nie")
        ListingSignature.decline(defaults: defaults)
        XCTAssertFalse(ListingSignature.shouldAsk(handedOver: 9, surfaceOn: true, defaults: defaults), "„Kein Satz“: nie wieder")
        let saved = freshDefaults()
        ListingSignature.save("Tierfreier Nichtraucherhaushalt.", defaults: saved)
        XCTAssertFalse(ListingSignature.shouldAsk(handedOver: 9, surfaceOn: true, defaults: saved))
        XCTAssertEqual(ListingSignature.current(defaults: saved), "Tierfreier Nichtraucherhaushalt.")
        ListingSignature.reset(defaults: saved)
        XCTAssertEqual(ListingSignature.current(defaults: saved), "")
    }

    func testUebergebeneTeileZaehlen() throws {
        let analysis = try demo()
        let fresh = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let copied = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        copied.listingReadyAt = now
        let online = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        online.stage = .listed
        XCTAssertEqual(ListingSignature.handedOverCount([fresh, copied, online]), 2)
    }

    func testSatzEinzeiligUndBegrenzt() {
        XCTAssertEqual(ListingSignature.clean("  Nicht-\n raucher   Haushalt "), "Nicht- raucher Haushalt")
        XCTAssertEqual(ListingSignature.clean(String(repeating: "x", count: 300)).count, ListingSignature.maxLength)
    }

    func testSatzAmEndeNichtDoppelt() throws {
        XCTAssertEqual(ListingSignature.appended(to: "Text.", signature: "Satz."), "Text.\n\nSatz.")
        XCTAssertEqual(ListingSignature.appended(to: "Text.\n\nSatz.", signature: "Satz."), "Text.\n\nSatz.")
        XCTAssertEqual(ListingSignature.appended(to: "Text.", signature: "  "), "Text.")
        let analysis = try demo()
        let with = Selling.listing(analysis, for: .kleinanzeigen, price: nil, signature: "Tierfreier Haushalt.")
        XCTAssertTrue(with.text.hasSuffix("Tierfreier Haushalt."))
        let without = Selling.listing(analysis, for: .kleinanzeigen, price: nil, signature: "")
        XCTAssertFalse(without.text.contains("Tierfreier"))
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["signature.ask.title", "signature.ask.body", "signature.placeholder", "signature.save", "signature.none",
                        "signature.profile", "signature.profile.note"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
