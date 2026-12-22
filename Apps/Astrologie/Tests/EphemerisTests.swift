import XCTest
@testable import Aspekta

/// Zeichen, Aspekte, Julianisches Datum. Die Genauigkeit der Rechnung prüft ReferenzTests.swift gegen Swiss Ephemeris.
final class EphemerisTests: XCTestCase {
    func testDateAndJulianDayAgree() {
        let d = Date(timeIntervalSince1970: 946_728_000) // 2000-01-01 12:00 UTC
        XCTAssertEqual(Ephemeris.julianDay(d), 2451545.0, accuracy: 1e-9)
    }

    func testSignsAndAspects() {
        XCTAssertEqual(Sign(longitude: 0), .aries)
        XCTAssertEqual(Sign(longitude: 359.9), .pisces)
        XCTAssertEqual(Sign(longitude: 84.07), .gemini)
        XCTAssertEqual(Aspects.find(10, 100)?.0, .square)
        XCTAssertEqual(Aspects.find(355, 3)?.0, .conjunction)
        XCTAssertNil(Aspects.find(10, 50))
    }

    func testWholeSignAboveArcticCircle() {
        let jd = Ephemeris.julianDay(year: 2000, month: 6, day: 21, hour: 0)
        let h = Ephemeris.houses(jdUT: jd, latitude: 69.6, longitude: 18.9)
        XCTAssertEqual(h.count, 12)
        XCTAssertEqual(h[0].truncatingRemainder(dividingBy: 30), 0, accuracy: 1e-9)
    }
}

final class SkyTests: XCTestCase {
    /// Werte aus Swiss Ephemeris (Berlin, Standort auf der Erdoberfläche, ohne Lichtbrechung).
    func testBerlinNoon1990() {
        let jd = Ephemeris.julianDay(year: 1990, month: 6, day: 15, hour: 10.5)
        let p = Ephemeris.positions(jdUT: jd)
        let sun = Sky.horizontal(p[.sun]!, jdUT: jd, latitude: 52.52, longitude: 13.405)
        XCTAssertEqual(sun.altitude, 59.9574, accuracy: 0.01)
        XCTAssertEqual(sun.azimuth, 162.9714, accuracy: 0.01)
        let moon = Sky.horizontal(p[.moon]!, jdUT: jd, latitude: 52.52, longitude: 13.405, isMoon: true)
        XCTAssertEqual(moon.altitude, -3.4170, accuracy: 0.01)
        XCTAssertEqual(moon.azimuth, 267.8542, accuracy: 0.01)
    }

    func testProjectionCenterAndBehind() {
        let c = Sky.project(Horizontal(altitude: 30, azimuth: 120), cameraAzimuth: 120, cameraAltitude: 30)
        XCTAssertEqual(c!.x, 0.5, accuracy: 1e-9); XCTAssertEqual(c!.y, 0.5, accuracy: 1e-9)
        XCTAssertNil(Sky.project(Horizontal(altitude: -30, azimuth: 300), cameraAzimuth: 120, cameraAltitude: 30))
        let right = Sky.project(Horizontal(altitude: 30, azimuth: 130), cameraAzimuth: 120, cameraAltitude: 30)!
        XCTAssertGreaterThan(right.x, 0.5)
        let up = Sky.project(Horizontal(altitude: 40, azimuth: 120), cameraAzimuth: 120, cameraAltitude: 30)!
        XCTAssertLessThan(up.y, 0.5)
    }

    func testTransitsSortedByWeight() {
        let natal = Ephemeris.positions(jdUT: Ephemeris.julianDay(year: 1990, month: 6, day: 15, hour: 10.5))
        let hits = Transits.today(natal: natal, at: Date(timeIntervalSince1970: 1_797_000_000))
        XCTAssertLessThanOrEqual(hits.count, 5)
        XCTAssertEqual(hits, hits.sorted { $0.weight > $1.weight })
        XCTAssertTrue((-1...1).contains(Transits.tone(hits)))
    }
}
