import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0084 (D254): Wochenstreifen Stufe 2 – Ring je Tag, im Schutzfall ohne Ziel-Ring, ohne Serie und Wertung.
final class Z2Gp0084WeekRingsTests: XCTestCase {
    func testProtectedCaseHasNoTargetRingInAnyStage() {
        for stage2 in [true, false] {
            for has in [true, false] {
                XCTAssertNil(Z2WeekRings.ring(stage2: stage2, showsNumbers: false, has: has, progress: 0.7))
            }
        }
    }

    func testProtectedGateHidesNumbersSoNoRing() {
        let gate = GateState(protection: true)
        let shows = ProtectionGate.display(.todayDayCard, gate).showsNumbers
        XCTAssertFalse(shows)
        XCTAssertNil(Z2WeekRings.ring(stage2: true, showsNumbers: shows, has: true, progress: 0.5))
    }

    func testStage2EveryDayHasTrackAndFillOnlyWithEntries() {
        XCTAssertEqual(Z2WeekRings.ring(stage2: true, showsNumbers: true, has: false, progress: 0),
                       Z2WeekRings.Ring(showsTrack: true, fill: nil))
        XCTAssertEqual(Z2WeekRings.ring(stage2: true, showsNumbers: true, has: true, progress: 0.4),
                       Z2WeekRings.Ring(showsTrack: true, fill: 0.4))
    }

    func testFillNeverExceedsFull() {
        XCTAssertEqual(Z2WeekRings.ring(stage2: true, showsNumbers: true, has: true, progress: 3)?.fill, 1)
        XCTAssertEqual(Z2WeekRings.ring(stage2: true, showsNumbers: true, has: true, progress: -1)?.fill, 0)
    }

    func testStage1StaysAsBefore() {
        XCTAssertNil(Z2WeekRings.ring(stage2: false, showsNumbers: true, has: false, progress: 0))
        XCTAssertEqual(Z2WeekRings.ring(stage2: false, showsNumbers: true, has: true, progress: 0.4),
                       Z2WeekRings.Ring(showsTrack: false, fill: 0.4))
    }

    func testStage2OnlyViaSharedQuestion() {
        let suite = "gp0084.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        XCTAssertEqual(Z2WeekRings.isStage2(defaults: d),
                       NewSurface.isOn(defaults: d) && SurfaceStyle.isStage2(defaults: d))
    }
}
