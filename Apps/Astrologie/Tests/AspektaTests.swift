import XCTest
import CoreMotion
@testable import Aspekta

/// Tests der App-Logik (Tagestext, Muster-Bericht, Blickrichtung, Geburtszeit). Rechen-Kern: EphemerisTests.swift.
final class AspektaTests: XCTestCase {
    func testBirthInstantUsesPlaceTimeZone() {
        // 15.6.1995 14:30 in Wien (Sommerzeit, UTC+2) = 12:30 UTC.
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        let day = cal.date(from: DateComponents(year: 1995, month: 6, day: 15))!
        let time = cal.date(from: DateComponents(year: 1995, month: 6, day: 15, hour: 14, minute: 30))!
        let instant = BirthStore.instant(day: day, time: time, timeZoneID: "Europe/Vienna")
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let c = utc.dateComponents([.year, .month, .day, .hour, .minute], from: instant)
        XCTAssertEqual([c.year, c.month, c.day, c.hour, c.minute], [1995, 6, 15, 12, 30])
    }

    func testDailyReadingHasThreeDosAndDontsWithoutRepeats() {
        let natal = NatalChart(birth: .demo).positions
        var headlines = Set<String>()
        for offset in 0..<30 {
            let date = Date(timeIntervalSince1970: 1_800_000_000 + Double(offset) * 86_400)
            let reading = DailyReading(natal: natal, date: date)
            XCTAssertEqual(reading.dos.count, 3)
            XCTAssertEqual(reading.donts.count, 3)
            XCTAssertEqual(Set(reading.dos.map(\.key)).count, 3)
            XCTAssertEqual(Set(reading.donts.map(\.key)).count, 3)
            XCTAssertTrue(reading.headlineKey.hasPrefix("day."))
            headlines.insert(reading.headlineKey)
        }
        // SOLL X3: über 30 Tage nicht immer derselbe Satz.
        XCTAssertGreaterThan(headlines.count, 3)
    }

    func testPatternReportNeedsFourteenDays() {
        let few = (0..<10).map { _ in (mood: 3, keys: ["moon.square.sun"]) }
        XCTAssertFalse(PatternReport(entries: few).isReady)
        XCTAssertTrue(PatternReport(entries: few).findings.isEmpty)
    }

    func testPatternReportFindsClearLinkAndReportsNoneOtherwise() {
        var entries: [(mood: Int, keys: [String])] = []
        for i in 0..<20 { entries.append(i % 3 == 0 ? (mood: 1, keys: ["moon.square.sun"]) : (mood: 4, keys: ["venus.trine.moon"])) }
        let report = PatternReport(entries: entries)
        XCTAssertTrue(report.isReady)
        XCTAssertEqual(report.findings.first.map { abs($0.difference) > 2 }, true)
        let flat = (0..<20).map { i in (mood: 3, keys: [i % 2 == 0 ? "moon.square.sun" : "venus.trine.moon"]) }
        XCTAssertTrue(PatternReport(entries: flat).findings.isEmpty)
    }

    func testTransitKeyRoundTrip() {
        let hit = TransitHit(transiting: .moon, natal: .sun, kind: .square, exactness: 1, weight: 1)
        XCTAssertEqual(hit.key, "moon.square.sun")
        XCTAssertNotEqual(TransitText.label(key: hit.key), hit.key)
    }

    func testPoseUprightFacingNorth() {
        let pose = SkyPose(forward: (0, 1, 0), right: (1, 0, 0))
        XCTAssertEqual(pose.azimuth, 0, accuracy: 1e-9)
        XCTAssertEqual(pose.altitude, 0, accuracy: 1e-9)
        XCTAssertEqual(pose.roll, 0, accuracy: 1e-9)
    }

    func testPoseFromRotationMatrixUprightNorth() {
        // Gerät hochkant, Rückkamera nach Norden: Geräte-x = Ost (= −West), y = oben, z = Süd (Bezug x = Nord, y = West, z = oben).
        var m = CMRotationMatrix()
        m.m11 = 0; m.m12 = -1; m.m13 = 0
        m.m21 = 0; m.m22 = 0; m.m23 = 1
        m.m31 = -1; m.m32 = 0; m.m33 = 0
        let pose = SkyPose(rotation: m)
        XCTAssertEqual(pose.azimuth, 0, accuracy: 1e-6)
        XCTAssertEqual(pose.altitude, 0, accuracy: 1e-6)
        XCTAssertEqual(pose.roll, 0, accuracy: 1e-6)
    }

    func testPoseLookingEastAndUp() {
        let s = sin(30 * Double.pi / 180), c = cos(30 * Double.pi / 180)
        let pose = SkyPose(forward: (c, 0, s), right: (0, -1, 0))
        XCTAssertEqual(pose.azimuth, 90, accuracy: 1e-6)
        XCTAssertEqual(pose.altitude, 30, accuracy: 1e-6)
        XCTAssertEqual(pose.roll, 0, accuracy: 1e-6)
        // Projiziert: ein Punkt genau in Blickrichtung liegt in der Bildmitte.
        let p = Sky.project(Horizontal(altitude: 30, azimuth: 90), cameraAzimuth: pose.azimuth, cameraAltitude: pose.altitude, roll: pose.roll)
        XCTAssertEqual(p?.x ?? 0, 0.5, accuracy: 1e-6)
        XCTAssertEqual(p?.y ?? 0, 0.5, accuracy: 1e-6)
    }

    func testDiaryReadingDecodesDefensively() throws {
        let json = #"{"is_usable": true, "keywords": ["a","b","c","d","e","f","g"], "mood_guess": "good"}"#
        let r = try JSONDecoder().decode(DiaryReading.self, from: Data(json.utf8))
        XCTAssertTrue(r.isUsable)
        XCTAssertEqual(r.keywords.count, 6)
        XCTAssertEqual(r.suggestedMood, 4)
        XCTAssertFalse(r.needsSupport)
    }

    func testSupportCheck() {
        XCTAssertTrue(SupportCheck.needsHelp("Ich will nicht mehr leben"))
        XCTAssertFalse(SupportCheck.needsHelp("Schöner Tag im Park"))
    }
}
