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
        XCTAssertEqual(r.guessKey, "diary.guess.good")
        XCTAssertFalse(r.needsSupport)
    }

    func testSupportCheck() {
        // N8: jede Sprache, auch wenn die App gerade eine andere zeigt; mit und ohne Akzente.
        for text in ["Ich will nicht mehr leben", "ich will sterben", "I want to die", "I don’t want to live", "J'ai envie de mourir", "Quiero morir",
                     "No quiero vivir más", "Voglio morire", "Quero morrer", "penso em suicídio", "Ik wil dood", "Chcę się zabić", "chce sie zabic"] {
            XCTAssertTrue(SupportCheck.needsHelp(text), text)
        }
        for text in ["Schöner Tag im Park", "Fast gestorben vor Lachen", "Zum Sterben langweilig", "This cake is to die for", "Killing time with friends",
                     "Voy a cortarme el pelo", "Ik ben doodmoe", "Moja mama ma się lepiej", "Heute Tomaten geschnitten"] {
            XCTAssertFalse(SupportCheck.needsHelp(text), text)
        }
        XCTAssertEqual(HelpNote.url.scheme, "https")
    }
}

/// Monatsrückblick „Traf es zu?“.
final class FitReviewTests: XCTestCase {
    func testCountsDaysOfNewestMonthAfterTenEntries() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        func day(_ month: Int, _ d: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: month, day: d, hour: 12))! }
        var entries: [(day: Date, written: Date, fits: Bool?)] = (1...8).map { (day: day(12, $0), written: day(12, $0), fits: $0 <= 5) }
        entries.append((day: day(11, 30), written: day(11, 30), fits: true))
        XCTAssertNil(FitReview.make(entries, calendar: calendar), "erst ab 10 Einträgen")
        // Zweiter Eintrag am selben Tag: die spätere Antwort zählt.
        entries.append((day: day(12, 1), written: day(12, 9), fits: false))
        let review = FitReview.make(entries, calendar: calendar)
        XCTAssertEqual(review?.yes.count, 4)
        XCTAssertEqual(review?.no.count, 4)
        XCTAssertNil(FitReview.make(entries.map { (day: $0.day, written: $0.written, fits: nil) }, calendar: calendar))
    }
}
