import XCTest
@testable import Aspekta

/// Rechnung der App gegen unabhängige Werte aus Swiss Ephemeris (Tests/ReferenzWerte.swift, erzeugt von tools/pruefung/referenz.py).
final class ReferenzTests: XCTestCase {
    private func chart(_ r: ReferenzHoroskop, _ system: Ephemeris.HouseSystem = .placidus) -> NatalChart {
        NatalChart(birth: BirthData(name: "", instant: Date(timeIntervalSince1970: r.utc), timeKnown: true, latitude: r.breite,
                                    longitude: r.laenge, placeName: "", timeZoneID: r.zone), system: system)
    }

    /// Aufgabe P5: alle elf Körper auf höchstens 0,02° genau (1920 bis 2010, sieben Weltgegenden).
    func testPositionsMatchSwissEphemeris() {
        let order: [Planet] = [.sun, .moon, .mercury, .venus, .mars, .jupiter, .saturn, .uranus, .neptune, .pluto, .node]
        for r in Referenz.horoskope {
            let c = chart(r)
            for (body, expected) in zip(order, r.koerper) {
                XCTAssertLessThanOrEqual(Aspects.separation(c.positions[body]!.longitude, expected), 0.02, "\(r.name) \(body)")
            }
        }
    }

    func testAnglesAndHousesMatchSwissEphemeris() {
        for r in Referenz.horoskope {
            let c = chart(r)
            XCTAssertLessThanOrEqual(Aspects.separation(c.ascendant!, r.aszendent), 0.01, r.name)
            XCTAssertLessThanOrEqual(Aspects.separation(c.midheaven!, r.mc), 0.01, r.name)
            for (a, b) in zip(c.houses!, r.haeuser) { XCTAssertLessThanOrEqual(Aspects.separation(a, b), 0.01, r.name) }
        }
    }

    /// Ortszeit → Weltzeit samt historischer Sommerzeit (Berlin 1945, halbe und Viertelstunden).
    func testLocalBirthTimeBecomesCorrectInstant() {
        for r in Referenz.horoskope {
            let n = r.ortszeit.split(whereSeparator: { "- :".contains($0) }).map { Int($0)! }
            var local = Calendar(identifier: .gregorian)
            local.timeZone = .current
            let day = local.date(from: DateComponents(year: n[0], month: n[1], day: n[2], hour: 12))!
            // Uhrzeit an einem Tag ohne Zeitumstellung eingeben, wie es der Zeitwähler tut.
            let time = local.date(from: DateComponents(year: 1995, month: 6, day: 15, hour: n[3], minute: n[4]))!
            XCTAssertEqual(BirthStore.instant(day: day, time: time, timeZoneID: r.zone).timeIntervalSince1970, r.utc, accuracy: 1, r.name)
        }
    }

    func testHouseSystemSwitchAndPolarFallback() {
        let vienna = Referenz.horoskope[0], tromso = Referenz.horoskope.first { $0.breite > 66 }!
        XCTAssertNotEqual(chart(vienna).houses, chart(vienna, .wholeSign).houses)
        XCTAssertEqual(chart(vienna, .wholeSign).houses![0].truncatingRemainder(dividingBy: 30), 0, accuracy: 1e-9)
        XCTAssertEqual(Ephemeris.usedSystem(.placidus, latitude: vienna.breite), .placidus)
        XCTAssertEqual(Ephemeris.usedSystem(.placidus, latitude: tromso.breite), .wholeSign)
    }

    /// Aufgabe P4: Auf- und Untergänge auf höchstens 2 Minuten, Polarnacht und Mitternachtssonne ohne erfundene Zeiten.
    func testRiseAndSetMatchSwissEphemeris() {
        for d in Referenz.tage {
            for (body, rises, sets) in [(Planet.sun, d.sonneAuf, d.sonneUnter), (.moon, d.mondAuf, d.mondUnter)] {
                let found = SkyDay.crossings(body, from: Date(timeIntervalSince1970: d.beginn), to: Date(timeIntervalSince1970: d.ende),
                                             latitude: d.breite, longitude: d.laenge)
                for (rising, expected) in [(true, rises), (false, sets)] {
                    let mine = found.filter { $0.rising == rising }.map(\.date.timeIntervalSince1970)
                    XCTAssertEqual(mine.count, expected.count, "\(d.name) \(body) rising \(rising)")
                    for (a, b) in zip(mine, expected) { XCTAssertEqual(a, b, accuracy: 120, "\(d.name) \(body) rising \(rising)") }
                }
            }
        }
    }

    func testMoonPhaseMatchesSwissEphemeris() {
        for d in Referenz.tage {
            let phase = MoonPhase(at: Date(timeIntervalSince1970: d.beginn))
            XCTAssertLessThanOrEqual(Aspects.separation(phase.elongation, d.phase), 0.02, d.name)
            XCTAssertEqual(phase.illuminated, d.beleuchtet, accuracy: 0.001, d.name)
            XCTAssertEqual(phase.isWaxing, d.phase < 180, d.name)
        }
        // Vollmond 24.12.2026 01:28 UTC, Neumond 9.12.2026 00:52 UTC (Kalender).
        XCTAssertEqual(MoonPhase(at: Date(timeIntervalSince1970: 1_798_075_680)).name, .full)
        XCTAssertEqual(MoonPhase(at: Date(timeIntervalSince1970: 1_796_777_520)).name, .new)
    }

    func testPassAndArcPlaceAgree() {
        let d = Referenz.tage[0]
        for hour in 0..<48 {
            let date = Date(timeIntervalSince1970: d.beginn + Double(hour) * 3600)
            for body in [Planet.sun, .moon] {
                let pass = SkyDay.pass(body, at: date, latitude: d.breite, longitude: d.laenge)
                let place = SkyDay.arcPlace(body, at: date, latitude: d.breite, longitude: d.laenge)
                XCTAssertEqual(pass.isUp, place.isUp)
                guard let rise = pass.rise, let set = pass.set else { return XCTFail("in Wien gehen beide täglich auf und unter") }
                XCTAssertLessThan(rise, set)
                if pass.isUp {
                    XCTAssertLessThanOrEqual(rise, date)
                    XCTAssertGreaterThanOrEqual(set, date)
                    // Der Punkt auf dem Bogen passt zur Uhrzeit zwischen Auf- und Untergang.
                    XCTAssertEqual(place.t, date.timeIntervalSince(rise) / set.timeIntervalSince(rise), accuracy: 0.03)
                } else {
                    XCTAssertGreaterThan(rise, date)
                }
            }
        }
        let polar = SkyDay.pass(.sun, at: Date(timeIntervalSince1970: 1_797_850_000), latitude: 69.6492, longitude: 18.9553)
        XCTAssertEqual(polar, SkyDay.Pass(isUp: false, rise: nil, set: nil))
        let midnightSun = SkyDay.pass(.sun, at: Date(timeIntervalSince1970: 1_782_000_000), latitude: 69.6492, longitude: 18.9553)
        XCTAssertEqual(midnightSun, SkyDay.Pass(isUp: true, rise: nil, set: nil))
    }

    /// Zunehmender Mond abends: helle Seite im Norden rechts, auf der Südhalbkugel links.
    func testBrightSideFollowsHemisphere() {
        // 15.12.2026: gut sechs Tage nach Neumond.
        let evening = Date(timeIntervalSince1970: 1_797_355_800)
        XCTAssertEqual(MoonPhase.brightSide(at: evening, latitude: 48.2, longitude: 16.4), 90, accuracy: 60)
        let sydney = Date(timeIntervalSince1970: 1_797_328_800)
        XCTAssertEqual(MoonPhase.brightSide(at: sydney, latitude: -33.9, longitude: 151.2), 270, accuracy: 60)
    }
}
