import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Aspekta

/// „So gerechnet“, Tag eines Eintrags, Sprache mit Landesgewohnheiten, Kamera-Bildwinkel, Vergleich nach Art der Verbindung.
@MainActor
final class NachrechnenTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private var vienna: Calendar { .gregorian(in: TimeZone(identifier: "Europe/Vienna")!) }

    override func setUp() async throws {
        container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AspektaLanguage.key)
    }

    private func inEveryLanguage(_ check: (String) -> Void) {
        for option in AspektaLanguage.options {
            UserDefaults.standard.set(option.id, forKey: AspektaLanguage.key)
            check(option.id)
        }
    }

    // MARK: So gerechnet

    /// Der gezeigte Winkel ist wirklich der des Transits: beim Mond genau, sonst innerhalb der genannten Grenze.
    func testProofShowsTheAngleTheTransitClaims() throws {
        let natal = NatalChart(birth: .demo).reliable
        var moons = 0, others = 0
        for i in 0..<40 {
            let reading = DailyReading(natal: natal, date: Date(timeIntervalSince1970: 1_797_600_000 + Double(i) * 86_400), calendar: vienna)
            for hit in reading.hits {
                let proof = try XCTUnwrap(TransitProof(hit: hit, natal: natal, reference: reading.reference))
                let off = abs(proof.angle - hit.kind.rawValue)
                if hit.transiting == .moon, hit.exactAt != nil {
                    moons += 1
                    XCTAssertLessThan(off, 0.05, hit.key)
                } else {
                    others += 1
                    XCTAssertLessThanOrEqual(off, hit.kind.orb * 0.5 + 0.01, hit.key)
                }
            }
        }
        XCTAssertGreaterThan(moons, 10)
        XCTAssertGreaterThan(others, 10)
    }

    func testProofPlaceNeverReachesThirtyDegrees() {
        UserDefaults.standard.set("en", forKey: AspektaLanguage.key)
        XCTAssertEqual(TransitProof.place(29.99).prefix(4), TransitProof.place(29.9).prefix(4))
        XCTAssertFalse(TransitProof.place(29.99).hasPrefix("30"))
        XCTAssertTrue(TransitProof.place(30).hasSuffix(T("sign.taurus")))
    }

    // MARK: Tag eines Eintrags

    func testEntryAfterMidnightBelongsToTheEveningBefore() {
        let night = vienna.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 1, minute: 30))!
        XCTAssertEqual(vienna.component(.day, from: DiaryDay.suggested(now: night, calendar: vienna)), 17)
        let morning = vienna.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 4))!
        XCTAssertEqual(DiaryDay.suggested(now: morning, calendar: vienna), morning)
    }

    /// 23 Uhr in Wien ist in Tokio schon der nächste Morgen: Der Eintrag bleibt trotzdem am Tag, an dem er geschrieben wurde.
    func testEntryKeepsItsDayInAnotherTimeZone() throws {
        let zone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let late = vienna.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 23))!
        let entry = try DiaryStore.add(mood: 4, text: "a", photo: nil, reading: nil, birth: .demo, date: late, zone: zone, context: context)
        XCTAssertEqual(Calendar.gregorianHere.component(.day, from: entry.day), 18)
        XCTAssertEqual(entry.transitKeys, DiaryStore.transitKeys(of: entry, birth: .demo))
        let natal = NatalChart(birth: .demo).reliable
        let record = PatternReport.Record(date: late, zone: zone, mood: 4)
        let days = PatternReport.days(from: [record], natal: natal)
        XCTAssertEqual(days, PatternReport.days(from: [(date: late, mood: 4)], calendar: vienna) {
            DailyReading.transits(natal: natal, date: $0, calendar: self.vienna).map(\.key)
        })
    }

    func testChangingTheDayMovesTheEntry() throws {
        let entry = try DiaryStore.add(mood: 4, text: "a", photo: nil, reading: nil, birth: nil, context: context)
        let before = entry.createdAt
        try DiaryStore.update(entry, mood: 4, text: "b", context: context)
        XCTAssertEqual(entry.createdAt, before)
        let earlier = Calendar.current.date(byAdding: .day, value: -3, to: before)!
        try DiaryStore.update(entry, mood: 4, text: "b", date: earlier, context: context)
        XCTAssertTrue(Calendar.current.isDate(entry.day, inSameDayAs: earlier))
    }

    /// „14 Tage“ heißt 14 Tage, nicht 14 Einträge an einem Nachmittag.
    func testBadgesCountDaysNotEntries() throws {
        let now = Date.now
        for _ in 0..<5 { try DiaryStore.add(mood: 3, text: "", photo: nil, reading: nil, birth: nil, date: now, context: context) }
        XCTAssertEqual(DiaryStore.countDays(context: context), 1)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        try DiaryStore.add(mood: 3, text: "", photo: nil, reading: nil, birth: nil, date: yesterday, context: context)
        XCTAssertEqual(DiaryStore.countDays(context: context), 2)
    }

    func testPhotoOnlyHintsAtAMood() throws {
        func key(_ guess: String) throws -> String? {
            try JSONDecoder().decode(DiaryReading.self, from: Data(#"{"is_usable": true, "keywords": [], "mood_guess": "\#(guess)"}"#.utf8)).guessKey
        }
        XCTAssertEqual(try key("low"), "diary.guess.low")
        XCTAssertEqual(try key("good"), "diary.guess.good")
        XCTAssertNil(try key("unclear"))
    }

    // MARK: Sprache

    func testLanguageKeepsTheClockAndCountryOfTheIPhone() {
        let austria = Locale(identifier: "de_AT")
        XCTAssertEqual(AspektaLanguage.locale(language: "de", device: austria), austria)
        let english = AspektaLanguage.locale(language: "en", device: austria)
        XCTAssertEqual(english.language.languageCode?.identifier, "en")
        XCTAssertEqual(english.region?.identifier, "AT")
        XCTAssertEqual(english.hourCycle, austria.hourCycle)
    }

    func testOneDayIsSingular() {
        inEveryLanguage { language in
            XCTAssertEqual(PatternText.wait(1), T("pattern.wait.one"), language)
            XCTAssertNotEqual(PatternText.wait(2), PatternText.wait(1), language)
            XCTAssertTrue(PatternText.wait(5).contains("5"), language)
        }
    }

    // MARK: Himmel per Kamera

    func testCameraAngleFollowsTheLensAndTheScreen() {
        let lens = CameraLens(longSide: 60, videoAspect: 16.0 / 9)
        // Ansicht wie das Videobild: waagrecht tan(30°) · 9/16.
        let exact = 2 * atan(tan(Double.pi / 6) * 9 / 16) * 180 / .pi
        XCTAssertEqual(lens.horizontal(viewAspect: 16.0 / 9), exact, accuracy: 1e-9)
        // Schmaler Bildschirm: die Seiten sind abgeschnitten, senkrecht bleiben es 60°.
        let phone = lens.horizontal(viewAspect: 19.5 / 9)
        XCTAssertLessThan(phone, exact)
        XCTAssertEqual(2 * atan(tan(phone / 2 * .pi / 180) * 19.5 / 9) * 180 / .pi, 60, accuracy: 1e-9)
        // Breitere Ansicht als das Video (iPad): die ganze Breite ist zu sehen.
        XCTAssertEqual(lens.horizontal(viewAspect: 4.0 / 3), exact, accuracy: 1e-9)
    }

    // MARK: Vergleich

    func testComparisonNamesEachKindOnceAndKeepsEveryLink() {
        let result = Synastry(NatalChart(birth: .demo), NatalChart(birth: .demoFriend))
        XCTAssertEqual(Set(result.groups.map(\.id)).count, result.groups.count)
        XCTAssertEqual(result.groups.reduce(0) { $0 + $1.links.count }, result.links.count)
        for group in result.groups { XCTAssertTrue(group.links.allSatisfy { $0.kind == group.kind }) }
    }

    func testTopicsExistInEveryLanguage() {
        inEveryLanguage { language in
            for body in Planet.allCases where body != .node {
                let same = Synastry.topics(Aspect(a: body, b: body, kind: .trine, exactness: 0))
                XCTAssertFalse(same.lowercased().hasPrefix("topic."), "\(language) \(body)")
                let other: Planet = body == .sun ? .moon : .sun
                let pair = Synastry.topics(Aspect(a: body, b: other, kind: .trine, exactness: 0))
                XCTAssertGreaterThan(pair.count, same.count, "\(language) \(body)")
            }
        }
    }

    // MARK: Größte Schrift

    /// Lange Wörter („Wassermann“, „Boogschutter“) brechen nicht um, weil die Schrift eine Obergrenze hat.
    func testTypeSizesHaveACeiling() {
        for size: CGFloat in [13, 16, 18, 22, 28] {
            XCTAssertLessThanOrEqual(InkFont.scaled(size), size * InkFont.limit(size) + 0.01)
        }
        XCTAssertLessThan(InkFont.limit(28), InkFont.limit(16))
    }
}
