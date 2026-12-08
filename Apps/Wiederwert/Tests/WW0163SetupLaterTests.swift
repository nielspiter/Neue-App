import XCTest
@testable import Wiederwert

/// WW-0163 (Masterplan Nr. 1): Börsen-Voreinstellungen erst beim dritten Weitergeben; vorher gilt die Vorauswahl des Landes.
final class WW0163SetupLaterTests: XCTestCase {
    private let suiteName = "WW0163SetupLaterTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testErstBeimDrittenMal() {
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults), "erstes Weitergeben ohne Fragen")
        BoerseSetup.noteHandover(defaults: defaults)
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults), "zweites ohne Fragen")
        BoerseSetup.noteHandover(defaults: defaults)
        XCTAssertTrue(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults), "beim dritten fragen")
    }

    func testVorherGiltDieVorauswahl() {
        XCTAssertFalse(BoerseSetup.load(defaults: defaults, country: .de).chosen.isEmpty)
    }

    func testNachDerEinrichtungNieWieder() {
        BoerseSetup.noteHandover(defaults: defaults)
        BoerseSetup.noteHandover(defaults: defaults)
        BoerseSetup.fresh(country: .de).save(defaults: defaults)
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults))
        BoerseSetup.noteHandover(defaults: defaults)
        XCTAssertEqual(BoerseSetup.handovers(defaults: defaults), 2, "nach der Einrichtung wird nicht mehr gezählt")
    }

    func testLoeschenSetztZaehlerZurueck() {
        BoerseSetup.noteHandover(defaults: defaults)
        BoerseSetup.reset(defaults: defaults)
        XCTAssertEqual(BoerseSetup.handovers(defaults: defaults), 0)
    }

    func testAlteOberflaecheFragtNie() {
        BoerseSetup.noteHandover(defaults: defaults)
        BoerseSetup.noteHandover(defaults: defaults)
        XCTAssertFalse(BoerseSetup.needsSetup(surfaceOn: false, defaults: defaults))
    }
}
