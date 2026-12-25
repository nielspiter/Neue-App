import XCTest
import PhotoCore
@testable import GainPlate

/// D232 (GP-0062): „Ringfarben erklärt“ ist im Profil unter Hilfe erreichbar, nur in der neuen Oberfläche und Stufe 2.
final class Z2RingsProfileLinkTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0062.rings.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    private func strings(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    /// Nur neue Oberfläche UND Stufe 2 zeigen die Zeile; Stufe 1 und alte Oberfläche nicht.
    func testShownOnlyOnNewSurfaceStage2() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(NewProfileRingsLink.isShown(defaults: defaults))

        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(NewProfileRingsLink.isShown(defaults: defaults), "Stufe 1 bleibt ohne Zeile")

        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewProfileRingsLink.isShown(defaults: defaults), "alte Oberfläche bleibt ohne Zeile")
    }

    /// Die Bedingung folgt `SurfaceStyle.current(defaults:)`: ohne gespeicherte Wahl gilt der Ab-Werk-Wert.
    func testConditionFollowsSurfaceStyleCurrent() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(NewProfileRingsLink.isShown(defaults: defaults),
                       SurfaceStyle.current(defaults: defaults) == .stage2)
        XCTAssertFalse(NewProfileRingsLink.isShown(defaults: defaults))
    }

    /// Titel und Beschreibung stehen in beiden Sprachen, neben den Schlüsseln `ns.rings.*`.
    func testRowTextsExistInGermanAndEnglish() throws {
        let de = try strings("de")
        let en = try strings("en")
        for key in ["ns.rings.row", "ns.rings.row.d"] {
            XCTAssertFalse((de[key] ?? "").isEmpty, "de fehlt: \(key)")
            XCTAssertFalse((en[key] ?? "").isEmpty, "en fehlt: \(key)")
        }
        XCTAssertEqual(de["ns.rings.row"], "Ringfarben erklärt")
        XCTAssertEqual(en["ns.rings.row"], "Ring colors explained")
    }
}
