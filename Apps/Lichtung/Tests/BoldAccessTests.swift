import PhotoCore
import XCTest
@testable import Lichtung

/// Neue Gestaltung (`LookVariant.bold`) ohne oder mit begrenztem Fotozugriff.
@MainActor
final class BoldAccessTests: XCTestCase {
    /// „Aufgeräumt“ darf nur dastehen, wenn FotoSaldo alles sieht.
    func testLimitedAndEmptyIsNotTidy() {
        XCTAssertTrue(BoldAccess.seesTooLittle(.limited, DemoLibrary.empty()))
        XCTAssertTrue(BoldAccess.seesTooLittle(.limited, LibraryReport()))
        XCTAssertFalse(BoldAccess.seesTooLittle(.full, DemoLibrary.empty()))
        XCTAssertFalse(BoldAccess.seesTooLittle(.limited, DemoLibrary.report()), "mit Funden bleibt der Start")
    }

    func testGridAlwaysShowsWhatIsMissing() {
        for isShort in [false, true] {
            let slots = BoldAccess.slots(isShort: isShort)
            XCTAssertEqual(slots % 4, 0)
            for count in [0, 1, 4, 14, 5_000] {
                let own = BoldAccess.pictures(count, slots: slots)
                XCTAssertLessThanOrEqual(own, count)
                XCTAssertGreaterThanOrEqual(slots - own, slots / 2)
            }
        }
    }

    func testTextsInEveryLanguage() throws {
        let keys = ["denied.title", "step.photos", "step.full", "step.back", "step.back.sub", "row.photos", "row.full", "limited.title",
                    "limited.title.one", "limited.none", "limited.nothing", "limited.rest", "limited.grey", "limited.more", "limited.local",
                    "limited.open"]
        for code in LichtLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path), code)
            func text(_ key: String) -> String { bundle.localizedString(forKey: "bold." + key, value: "", table: nil) }
            for key in keys { XCTAssertFalse(text(key).isEmpty, code + " " + key) }
            XCTAssertTrue(text("limited.title").contains("%d"), code)
            // Der Schritt nennt die Zeile genau so, wie sie im Bild darunter steht.
            XCTAssertTrue(text("step.photos").contains(text("row.photos")), code)
            XCTAssertTrue(text("step.full").contains(text("row.full")), code)
            XCTAssertTrue(text("limited.more").contains(text("row.full")), code)
        }
    }
}
