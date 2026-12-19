import XCTest
@testable import Hausrunde

/// Sperrbildschirm-Anzeige: nur neu setzen, wenn sich etwas Sichtbares ändert.
final class LiveRunTests: XCTestCase {
    private let base = LiveRunStep(paused: false, autoPaused: false, meters: 1000, gap: 10, routeID: nil)

    func testFirstStepAlwaysUpdates() {
        XCTAssertTrue(base.needsUpdate(since: nil))
    }

    func testSmallChangesAreSkipped() {
        var next = base
        next.meters = 1040
        next.gap = 12
        XCTAssertFalse(next.needsUpdate(since: base))
    }

    func testDistanceStepUpdates() {
        var next = base
        next.meters = 1050
        XCTAssertTrue(next.needsUpdate(since: base))
    }

    func testGapChangeUpdates() {
        var next = base
        next.gap = 6.5
        XCTAssertTrue(next.needsUpdate(since: base))
        next.gap = nil
        XCTAssertTrue(next.needsUpdate(since: base))
    }

    func testPauseAndRouteUpdate() {
        var paused = base
        paused.paused = true
        XCTAssertTrue(paused.needsUpdate(since: base))
        var auto = base
        auto.autoPaused = true
        XCTAssertTrue(auto.needsUpdate(since: base))
        var route = base
        route.routeID = UUID()
        XCTAssertTrue(route.needsUpdate(since: base))
    }
}
