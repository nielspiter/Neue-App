import XCTest
@testable import Wiederwert

/// WW-0195: feste Angaben je Börse; der heutige gemeinsame Stand ist der Startwert.
final class WW0195BoersePreferencesTests: XCTestCase {
    private let suite = "WW0195BoersePreferencesTests"

    private func fresh() throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    func testStartwertAusGemeinsamenAngaben() throws {
        let defaults = try fresh()
        defaults.set(ShippingChoice.both.rawValue, forKey: Selling.shippingKey)
        defaults.set("10115", forKey: BoerseSetup.zipKey)
        defaults.set("yes", forKey: BoerseSetup.negotiableKey)
        ListingSignature.save("Tierfreier Haushalt.", defaults: defaults)
        for id in Boerse.ID.allCases {
            let value = BoersePreferences.load(for: id, defaults: defaults)
            XCTAssertEqual(value.shipping, .both)
            XCTAssertEqual(value.zip, "10115")
            XCTAssertEqual(value.negotiable, true)
            XCTAssertEqual(value.signature, "Tierfreier Haushalt.")
            XCTAssertEqual(value.carrier, "")
            XCTAssertFalse(BoersePreferences.isCustom(id, defaults: defaults))
        }
        defaults.removePersistentDomain(forName: suite)
    }

    func testEigeneAngabenJeBoerse() throws {
        let defaults = try fresh()
        defaults.set(ShippingChoice.pickup.rawValue, forKey: Selling.shippingKey)
        var ebay = BoersePreferences.load(for: .ebay, defaults: defaults)
        ebay.shippingRaw = ShippingChoice.ship.rawValue
        ebay.carrier = "  DHL  "
        ebay.zip = "D-12 345"
        BoersePreferences.save(ebay, for: .ebay, defaults: defaults)
        let loaded = BoersePreferences.load(for: .ebay, defaults: defaults)
        XCTAssertEqual(loaded.shipping, .ship)
        XCTAssertEqual(loaded.carrier, "DHL", "bereinigt")
        XCTAssertEqual(loaded.zip, "12345")
        XCTAssertTrue(BoersePreferences.isCustom(.ebay, defaults: defaults))
        // Andere Börsen folgen weiter den gemeinsamen Angaben, auch wenn diese sich ändern.
        defaults.set(ShippingChoice.both.rawValue, forKey: Selling.shippingKey)
        XCTAssertEqual(BoersePreferences.load(for: .vinted, defaults: defaults).shipping, .both)
        XCTAssertEqual(BoersePreferences.load(for: .ebay, defaults: defaults).shipping, .ship, "eigene Angabe bleibt")
        BoersePreferences.revert(.ebay, defaults: defaults)
        XCTAssertEqual(BoersePreferences.load(for: .ebay, defaults: defaults).shipping, .both, "wieder gemeinsam")
        defaults.removePersistentDomain(forName: suite)
    }

    func testAlleDatenLoeschenNimmtSieMit() throws {
        let defaults = try fresh()
        BoersePreferences.save(BoersePreferences.startValue(defaults: defaults), for: .vinted, defaults: defaults)
        XCTAssertNotNil(defaults.data(forKey: BoersePreferences.key))
        BoerseSetup.reset(defaults: defaults)
        XCTAssertNil(defaults.data(forKey: BoersePreferences.key))
        defaults.removePersistentDomain(forName: suite)
    }
}
