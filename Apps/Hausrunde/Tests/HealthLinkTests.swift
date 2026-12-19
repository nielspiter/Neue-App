import XCTest
import CoreLocation
import HealthKit
@testable import Hausrunde

/// Apple Health: Zuordnung der Sportarten und Umrechnung der Spur in beide Richtungen.
final class HealthLinkTests: XCTestCase {
    func testSportMapping() {
        for sport in Sport.allCases {
            XCTAssertEqual(HealthLink.sport(for: HealthLink.workoutType(for: sport)), sport)
        }
        XCTAssertEqual(HealthLink.sport(for: .hiking), .walk)
        XCTAssertNil(HealthLink.sport(for: .swimming))
    }

    func testRouteRoundTrip() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let pts = [GeoPoint(lat: 48.2, lon: 16.37, time: 0, altitude: 180),
                   GeoPoint(lat: 48.201, lon: 16.371, time: 30, altitude: nil)]
        let back = HealthLink.points(from: HealthLink.locations(from: pts, start: start), start: start)
        XCTAssertEqual(back.count, 2)
        XCTAssertEqual(back[0].lat, 48.2, accuracy: 1e-9)
        XCTAssertEqual(back[1].time, 30, accuracy: 0.001)
        XCTAssertEqual(back[0].altitude ?? 0, 180, accuracy: 0.001)
        XCTAssertNil(back[1].altitude)
    }

    func testInaccurateAndUnsortedPoints() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let good = CLLocation(coordinate: .init(latitude: 1, longitude: 1), altitude: 0, horizontalAccuracy: 8,
                              verticalAccuracy: -1, timestamp: start.addingTimeInterval(20))
        let early = CLLocation(coordinate: .init(latitude: 0, longitude: 0), altitude: 0, horizontalAccuracy: 8,
                               verticalAccuracy: -1, timestamp: start.addingTimeInterval(5))
        let bad = CLLocation(coordinate: .init(latitude: 2, longitude: 2), altitude: 0, horizontalAccuracy: 120,
                             verticalAccuracy: -1, timestamp: start.addingTimeInterval(10))
        let pts = HealthLink.points(from: [good, bad, early], start: start)
        XCTAssertEqual(pts.map(\.time), [5, 20])
    }
}
