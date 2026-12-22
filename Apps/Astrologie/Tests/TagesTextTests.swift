import XCTest
@testable import Aspekta

/// Tagessatz, Transite mit Dauer und der Muster-Bericht.
final class TagesTextTests: XCTestCase {
    private func natal(_ i: Int) -> [Planet: EclipticPosition] {
        Ephemeris.positions(at: Date(timeIntervalSince1970: 300_000_000 + Double(i) * 3_100_000))
    }

    private var vienna: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }

    func testDailyReadingHasThreeDosAndDontsWithoutRepeats() {
        let natal = natal(3)
        var headlines = Set<String>()
        for offset in 0..<30 {
            let reading = DailyReading(natal: natal, date: Date(timeIntervalSince1970: 1_800_000_000 + Double(offset) * 86_400))
            XCTAssertEqual(Set(reading.dos.map(\.key)).count, 3)
            XCTAssertEqual(Set(reading.donts.map(\.key)).count, 3)
            headlines.insert(reading.headlineKey)
        }
        // SOLL X3: über 30 Tage nicht immer derselbe Satz.
        XCTAssertGreaterThan(headlines.count, 3)
    }

    /// Aufgabe P6: ein Satz für den ganzen Tag, auch an den Tagen der Zeitumstellung.
    func testReadingStaysTheSameFromMidnightToMidnight() {
        for i in 0..<120 {
            let noon = vienna.date(from: DateComponents(year: 2027, month: 1, day: 1 + i, hour: 12))!
            let early = vienna.date(bySettingHour: 0, minute: 5, second: 0, of: noon)!
            let late = vienna.date(bySettingHour: 23, minute: 55, second: 0, of: noon)!
            let n = natal(i % 7)
            XCTAssertEqual(DailyReading(natal: n, date: early, calendar: vienna), DailyReading(natal: n, date: late, calendar: vienna))
        }
    }

    func testTransitWindowContainsNowAndEndsOutsideOrb() {
        let n = natal(4), date = Date(timeIntervalSince1970: 1_798_000_000)
        let hits = Transits.today(natal: n, at: date, limit: 6)
        XCTAssertFalse(hits.isEmpty)
        func offBy(_ hit: TransitHit, _ d: Date) -> Double {
            let p = Ephemeris.position(of: hit.transiting, jdUT: Ephemeris.julianDay(d)).longitude
            return abs(Aspects.separation(p, n[hit.natal]!.longitude) - hit.kind.rawValue)
        }
        for hit in hits {
            let window = Transits.window(hit, natal: n, at: date)!
            XCTAssertTrue(window.contains(date))
            for edge in [window.start, window.end] { XCTAssertEqual(offBy(hit, edge), hit.kind.orb * 0.5, accuracy: 0.1, hit.key) }
        }
    }

    // MARK: Muster-Bericht (Aufgabe P1)

    /// Echte Transit-Tage, dazu eine Stimmung nach Vorgabe.
    private func diary(_ i: Int, days: Int, mood: (Set<String>) -> Double) -> [PatternReport.Day] {
        let n = natal(i)
        let entries = (0..<days).map { d -> (date: Date, mood: Int, keys: [String]) in
            let date = Date(timeIntervalSince1970: 1_790_000_000 + Double(i * 3 + d) * 86_400)
            return (date: date, mood: 3, keys: Transits.today(natal: n, at: date, limit: 6).map(\.key))
        }
        return PatternReport.days(from: entries).map { PatternReport.Day(mood: mood($0.keys), keys: $0.keys) }
    }

    func testRandomMoodsAlmostNeverBecomeAPattern() {
        var random = SeededRandom(seed: 42)
        var alarms = 0
        for i in 0..<200 {
            let days = diary(i, days: [14, 28, 60][i % 3]) { _ in Double(Int.random(in: 1...5, using: &random)) }
            if !PatternReport(days: days).findings.isEmpty { alarms += 1 }
        }
        XCTAssertLessThanOrEqual(alarms, 14, "höchstens rund 5 % von 200 (mit Zufalls-Spielraum 7 %)")
    }

    func testClearPatternIsFound() {
        var random = SeededRandom(seed: 7)
        var found = 0
        for i in 0..<20 {
            let days = diary(i, days: 90) { keys in
                let base = keys.contains("tone.good") ? 4.4 : (keys.contains("tone.hard") ? 1.6 : 3)
                return min(5, max(1, (base + Double.random(in: -0.8...0.8, using: &random)).rounded()))
            }
            if !PatternReport(days: days).findings.isEmpty { found += 1 }
        }
        XCTAssertGreaterThanOrEqual(found, 16)
    }

    func testPatternNamesTheRightTransitAndDirection() {
        // Unregelmäßig verteilte Tage, wie im echten Leben.
        let hard: Set<Int> = [1, 4, 9, 11, 17, 18, 24, 30, 33, 38]
        let days = (0..<40).map { i in
            hard.contains(i) ? PatternReport.Day(mood: 1, keys: ["moon.square.sun"]) : PatternReport.Day(mood: 4, keys: ["venus.trine.moon"])
        }
        let first = PatternReport(days: days).findings.first
        XCTAssertNotNil(first)
        XCTAssertEqual(first.map { abs($0.difference) }, 3)
        XCTAssertLessThanOrEqual(first?.chance ?? 1, 0.05)
        let flat = days.map { PatternReport.Day(mood: 3, keys: $0.keys) }
        XCTAssertTrue(PatternReport(days: flat).findings.isEmpty)
    }

    func testEntriesOfOneDayCountOnce() {
        let start = vienna.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 8))!
        let entries = (0..<30).map { i in (date: start.addingTimeInterval(Double(i) * 600), mood: i % 2 == 0 ? 2 : 4, keys: ["moon.square.sun"]) }
        let days = PatternReport.days(from: entries, calendar: vienna)
        XCTAssertEqual(days.count, 1)
        XCTAssertEqual(days[0].mood, 3)
        XCTAssertFalse(PatternReport(days: days).isReady)
    }

    /// Ein langsamer Transit, der nur einmal am Stück gilt, ist eine Phase und kein Muster.
    func testOneLongPhaseIsNoPattern() {
        let days = (0..<40).map { i in PatternReport.Day(mood: i < 20 ? 2 : 4, keys: i < 20 ? ["pluto.square.sun"] : []) }
        XCTAssertTrue(PatternReport(days: days).findings.isEmpty)
    }

    // MARK: Ohne Geburtszeit (Aufgabe P5)

    func testUnknownBirthTimeNamesBothMoonSignsAndDropsMoonAngles() {
        var both = 0
        for i in 0..<60 {
            let birth = BirthData(name: "", instant: Date(timeIntervalSince1970: 700_000_000 + Double(i) * 86_400), timeKnown: false,
                                  latitude: 48.2, longitude: 16.4, placeName: "", timeZoneID: "Europe/Vienna")
            let chart = NatalChart(birth: birth)
            XCTAssertNil(chart.reliable[.moon])
            XCTAssertNil(chart.ascendant)
            let signs = chart.signs(of: .moon)
            if signs.count == 2 {
                both += 1
                XCTAssertEqual((signs[0].rawValue + 1) % 12, signs[1].rawValue)
            }
            XCTAssertTrue(signs.contains(Sign(longitude: chart.positions[.moon]!.longitude)))
        }
        // Der Mond wechselt etwa alle 2,3 Tage das Zeichen.
        XCTAssertEqual(Double(both) / 60, 0.44, accuracy: 0.12)
    }
}
