import XCTest
import PhotoCore
@testable import GainPlate

/// DA-Z2-0008: Schlüsselwahl der neuen Oberfläche, an und aus (`NewSurfaceWording.key`), und der Hilfe-Schlüssel der
/// Rückgängig-Leiste (`UndoBar.helpExtraKey`). Eine Stufe-2-Klasse „Stage2Wording“ gibt es im Code nicht.
final class Z2RandfallWordingTests: XCTestCase {
    func testKeyOnAddsNsSuffixForSwitchedKeysOnly() {
        for base in NewSurfaceWording.switched {
            XCTAssertEqual(NewSurfaceWording.key(base, on: true), base + ".ns")
        }
    }

    func testKeyOffKeepsEveryKeyUnchanged() {
        for base in NewSurfaceWording.switched + ["nt3.goal", "", "one.hint.ns"] {
            XCTAssertEqual(NewSurfaceWording.key(base, on: false), base)
        }
    }

    func testKeyOnLeavesOtherKeysAndNearMissesUnchanged() {
        for base in ["nt3.goal", "", "one.hint.ns", "One.Hint", "one.hint ", "one.hint.small.ns"] {
            XCTAssertEqual(NewSurfaceWording.key(base, on: true), base, base)
        }
    }

    func testSwitchedKeysHaveTextInBothVersions() {
        for base in NewSurfaceWording.switched {
            XCTAssertNotEqual(T(base), base, base)
            XCTAssertNotEqual(T(base + ".ns"), base + ".ns", base)
        }
    }

    func testHelpExtraKeyOnAndOff() {
        XCTAssertEqual(UndoBar.helpExtraKey(active: true), "ns.help.undoBar.extra")
        XCTAssertEqual(UndoBar.helpExtraKey(active: false), "ns.help.ownFoods.extra")
        XCTAssertNotEqual(UndoBar.helpExtraKey(active: true), UndoBar.helpExtraKey(active: false))
    }
}
