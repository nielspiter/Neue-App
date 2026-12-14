import XCTest
@testable import Astrologie

/// Referenzwerte aus Apps/Astrologie/tools/astro_ref.py (gleiche Rechnung in Python, dort gegen PyEphem geprüft).
final class EphemerisTests: XCTestCase {
    func near(_ a: Double, _ b: Double, _ tol: Double = 0.001, file: StaticString = #filePath, line: UInt = #line) {
        let d = abs(Aspects.separation(a, b))
        XCTAssertLessThanOrEqual(d, tol, "\(a) vs \(b)", file: file, line: line)
    }

    func testJ2000() {
        let jd = Ephemeris.julianDay(year: 2000, month: 1, day: 1, hour: 12)
        XCTAssertEqual(jd, 2451545.0, accuracy: 1e-9)
        let p = Ephemeris.positions(jdUT: jd, year: 2000)
        near(p[.sun]!.longitude, 280.38093)
        near(p[.moon]!.longitude, 223.35713)
        near(p[.mercury]!.longitude, 271.90757)
        near(p[.venus]!.longitude, 241.57918)
        near(p[.mars]!.longitude, 327.97664)
        near(p[.jupiter]!.longitude, 25.35329)
        near(p[.saturn]!.longitude, 40.23961)
        near(p[.uranus]!.longitude, 314.80019)
        near(p[.neptune]!.longitude, 303.19112)
        near(p[.pluto]!.longitude, 251.45418)
        near(p[.node]!.longitude, 125.04448)
    }

    func testBerlin1990() {
        let jd = Ephemeris.julianDay(year: 1990, month: 6, day: 15, hour: 10.5)
        let p = Ephemeris.positions(jdUT: jd, year: 1990)
        near(p[.sun]!.longitude, 84.0728)
        near(p[.moon]!.longitude, 344.4955)
        near(p[.saturn]!.longitude, 293.9623)
        let h = Ephemeris.houses(jdUT: jd, latitude: 52.52, longitude: 13.405)
        let ref = [169.1118, 191.3485, 220.0304, 255.587, 292.841, 324.1735, 349.1118, 11.3485, 40.0304, 75.587, 112.841, 144.1735]
        for (x, y) in zip(h, ref) { near(x, y) }
        XCTAssertEqual(Ephemeris.deltaT(year: 1990), 56.894641, accuracy: 1e-5)
    }

    func testSydneyHouses() {
        let jd = Ephemeris.julianDay(year: 2000, month: 1, day: 1, hour: 12)
        let h = Ephemeris.houses(jdUT: jd, latitude: -33.87, longitude: 151.21)
        let ref = [152.49343, 195.68384, 228.13697, 253.09334, 275.56663, 299.98242, 332.49343, 15.68384, 48.13697, 73.09334, 95.56663, 119.98242]
        for (x, y) in zip(h, ref) { near(x, y) }
    }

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
    func testBerlinNoon1990() {
        let jd = Ephemeris.julianDay(year: 1990, month: 6, day: 15, hour: 10.5)
        let p = Ephemeris.positions(jdUT: jd, year: 1990)
        let sun = Sky.horizontal(p[.sun]!, jdUT: jd, latitude: 52.52, longitude: 13.405)
        XCTAssertEqual(sun.altitude, 59.9572, accuracy: 0.001)
        XCTAssertEqual(sun.azimuth, 162.9599, accuracy: 0.001)
        let moon = Sky.horizontal(p[.moon]!, jdUT: jd, latitude: 52.52, longitude: 13.405, isMoon: true)
        XCTAssertEqual(moon.altitude, -3.4504, accuracy: 0.001)
        XCTAssertEqual(moon.azimuth, 267.8321, accuracy: 0.001)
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
        let natal = Ephemeris.positions(jdUT: Ephemeris.julianDay(year: 1990, month: 6, day: 15, hour: 10.5), year: 1990)
        let hits = Transits.today(natal: natal, at: Date(timeIntervalSince1970: 1_797_000_000))
        XCTAssertLessThanOrEqual(hits.count, 5)
        XCTAssertEqual(hits, hits.sorted { $0.weight > $1.weight })
        XCTAssertTrue((-1...1).contains(Transits.tone(hits)))
    }
}
