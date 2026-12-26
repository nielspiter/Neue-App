import XCTest
import PhotoCore
@testable import Formwerk

/// Spannen, Termine, Datum aus Fotos, Sprachen, Tabelle.
@MainActor
final class FeatureTests: XCTestCase {
    private func plan(_ values: [String: String], now: Date = .now) -> BodyPlan {
        BodyPlan.make(from: OnboardingAnswers(values: values), now: now)
    }

    private func strings(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code), code)
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String], code)
    }

    func testBodyFatIsNeverShownTooNarrow() {
        for (low, high) in [(17.0, 18.0), (18.0, 18.0), (20.0, 16.0), (1.0, 2.0), (16.4, 20.6), (58.0, 63.0)] {
            let shown = BodyFatRange(low: low, high: high).shown
            XCTAssertGreaterThanOrEqual(shown.high - shown.low, 4, "\(low)–\(high)")
            XCTAssertGreaterThanOrEqual(shown.low, 3)
            XCTAssertEqual(shown.low, shown.low.rounded())
        }
        XCTAssertEqual(BodyFatRange(low: 16, high: 20).text, "16–20 %")
    }

    /// Ein Block, den der untere Rand anschnitte, beginnt darunter; große Blöcke und alles andere bleiben an ihrem Platz.
    func testBlocksAreNotCutAtTheFold() {
        let moved = FoldStack.tops(heights: [80, 50, 50], gaps: [0, 10, 0], fold: 160)
        XCTAssertEqual(moved.tops, [0, 90, 160 + FoldStack.edge])
        XCTAssertEqual(moved.height, 210 + FoldStack.edge)
        XCTAssertEqual(FoldStack.tops(heights: [80, 150], gaps: [0, 10], fold: 160).tops, [0, 90])
        XCTAssertEqual(FoldStack.tops(heights: [80, 50, 50], gaps: [0, 10, 0], fold: 0).tops, [0, 90, 140])
    }

    func testSelfTimer() {
        XCTAssertEqual(SelfTimer.off.ticks, [])
        XCTAssertEqual(SelfTimer.short.ticks, [3, 2, 1])
        XCTAssertEqual(SelfTimer.long.ticks.count, 10)
        XCTAssertEqual(SelfTimer.long.ticks.filter(SelfTimer.blinks), [3, 2, 1])
    }

    func testPhotoDate() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let date = try XCTUnwrap(PhotoDate.parse("2024:03:09 18:30:00", now: now))
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        XCTAssertEqual([parts.year, parts.month, parts.day], [2024, 3, 9])
        XCTAssertNil(PhotoDate.parse("2099:01:01 00:00:00", now: now), "Ein Datum in der Zukunft ist falsch gestellt")
        XCTAssertNil(PhotoDate.parse("0000:00:00 00:00:00", now: now))
        XCTAssertNil(PhotoDate.parse("gestern", now: now))
    }

    func testPlanDatesAreDoneOnlyWithACheckIn() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let p = plan(["rhythm": "4"], now: start)
        XCTAssertEqual(p.checkInDates.count, 4)
        XCTAssertEqual(p.doneDates(checkIns: []), [false, false, false, false])
        let second = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 26, to: start))
        XCTAssertEqual(p.doneDates(checkIns: [start, second]), [true, true, false, false])
        XCTAssertEqual(p.week(now: start), 1)
        XCTAssertEqual(p.week(now: try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: start))), 2)
    }

    func testSummaryNamesOnlyRealChanges() {
        let same = RegionDelta(region: "chest", before: 6, after: 6.5)
        XCTAssertEqual(CheckInMath.summary(of: [same]), T("compare.sum.same"))
        XCTAssertNil(CheckInMath.summary(of: []))
        let up = RegionDelta(region: "shoulders", before: 5, after: 7)
        XCTAssertEqual(CheckInMath.summary(of: [same, up]), T("compare.sum.up", T("region.shoulders")))
    }

    func testWeightsMergeCheckInsAndEntries() {
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let checkIns = [CheckIn(date: day.addingTimeInterval(86_400), analysis: nil, weightKg: 80), CheckIn(date: day, analysis: nil)]
        let measures = [BodyMeasure(date: day, weightKg: 81), BodyMeasure(date: day, waistCm: 90)]
        XCTAssertEqual(CheckInMath.weights(checkIns: checkIns, measures: measures).map(\.kg), [81, 80])
    }

    func testExportHidesBodyFatWhenHidden() {
        let analysis = PhysiqueAnalysis(usable: true, issue: "none", bodyFat: BodyFatRange(low: 16, high: 20), confidence: "low", summary: "",
                                        regions: [], strengths: [], focus: [], posture: "", changeVsPrevious: "", wellbeingFlag: false, note: "")
        let checkIn = CheckIn(analysis: analysis, weightKg: 80)
        let measure = BodyMeasure(waistCm: 88.5)
        XCTAssertTrue(CheckInExport.make(checkIns: [checkIn], measures: [measure]).csv.contains("16–20"))
        let hidden = CheckInExport.make(checkIns: [checkIn], measures: [measure], hidesBodyFat: true).csv
        XCTAssertFalse(hidden.contains("16–20"))
        XCTAssertTrue(hidden.contains("88.5"))
        let columns = Set(hidden.split(separator: "\n").map { $0.split(separator: ";", omittingEmptySubsequences: false).count })
        XCTAssertEqual(columns, [4 + BodyRegion.allCases.count], "Jede Zeile hat gleich viele Spalten")
    }

    func testEightLanguagesAreComplete() throws {
        let german = try strings("de")
        XCTAssertGreaterThan(german.count, 300)
        for option in FormLanguage.options {
            let other = try strings(option.id)
            XCTAssertEqual(Set(other.keys), Set(german.keys), option.id)
            for (key, text) in german {
                let translated = other[key] ?? ""
                XCTAssertFalse(translated.isEmpty, "\(option.id) \(key)")
                XCTAssertEqual(translated.filter { $0 == "%" }.count >= 1, text.filter { $0 == "%" }.count >= 1, "\(option.id) \(key)")
            }
            XCTAssertNotNil(Bundle.main.path(forResource: "InfoPlist", ofType: "strings", inDirectory: nil, forLocalization: option.id), option.id)
            let url = try XCTUnwrap(LanguageBundles.shared.bundle(for: option.id).url(forResource: "DemoCheckIn", withExtension: "json"), option.id)
            XCTAssertTrue(try JSONDecoder().decode(PhysiqueAnalysis.self, from: Data(contentsOf: url)).isUsable, option.id)
        }
    }

    /// Keine beschämenden Wörter und keine Noten in den eigenen Texten.
    func testTextsStayRespectful() throws {
        for text in try strings("de").values {
            for word in ["Problemzone", "dick", "schwach", "Bierbauch", "perfekt", "Ideal"] {
                XCTAssertFalse(text.lowercased().contains(word.lowercased()), text)
            }
        }
    }

    func testSamplePricesMatchFreeScans() {
        XCTAssertEqual(AppRecipe.config.freeScans, AppRecipe.freeScans)
        XCTAssertEqual(AppRecipe.paywall.freeNote, T("pay.free"))
        XCTAssertEqual(AppRecipe.badges.count, Set(AppRecipe.badges.map(\.id)).count)
    }

    /// Beispielpersonen auf dem Einstieg: Foto und vermessene Linie gehören zusammen.
    func testExamplePeopleHaveMatchingLines() throws {
        for person in ExamplePerson.allCases {
            let picture = try XCTUnwrap(person.picture, person.rawValue)
            let aspect = Double(picture.image.size.width / picture.image.size.height)
            XCTAssertEqual(aspect, Double(ExamplePerson.aspect), accuracy: 0.001)
            XCTAssertEqual(picture.outline.aspect, aspect, accuracy: 0.001)
            XCTAssertEqual(picture.outline.points.count, BodyOutline.pointCount)
            XCTAssertTrue(picture.outline.points.allSatisfy { $0.x > 0 && Double($0.x) < aspect && $0.y > 0 && $0.y < 1 })
        }
    }

    /// Beispiel-Check-ins: Die Linien auf den Fotos gehören zu genau diesen Fotos.
    func testExampleCheckInsMatchTheirPhotos() throws {
        for shot in ExampleCheckIn.allCases {
            let picture = try XCTUnwrap(shot.picture, shot.rawValue)
            let aspect = Double(picture.image.size.width / picture.image.size.height)
            XCTAssertEqual(aspect, 0.75, accuracy: 0.001)
            XCTAssertEqual(picture.outline.aspect, aspect, accuracy: 0.001)
            XCTAssertEqual(picture.outline.points.count, BodyOutline.pointCount)
            XCTAssertTrue(AlignmentIssue.inSinglePhoto(picture.outline).isEmpty)
        }
        let comparison = OutlineComparison(before: ExampleCheckIn.first.picture?.outline, after: ExampleCheckIn.now.picture?.outline)
        XCTAssertTrue(comparison.isComparable)
        XCTAssertEqual(comparison.shoulders?.percent, 0)
        XCTAssertEqual(comparison.waist?.percent, -3)
    }

    /// Die Linie im Verlauf und die auf dem Foto sind bei den Beispielen verschieden, beim Nutzer immer dieselbe.
    func testExamplePhotosCarryTheirOwnLine() throws {
        XCTAssertEqual(ScreenshotSupport.photoLine(on: .now), ExampleCheckIn.now.picture?.outline)
        XCTAssertEqual(ScreenshotSupport.photoLine(on: Date.now.addingTimeInterval(-44 * 86_400)), ExampleCheckIn.first.picture?.outline)
        XCTAssertNotEqual(ScreenshotSupport.liveOutline, ScreenshotSupport.livePhotoLine)
        let own = CheckIn(outline: ScreenshotSupport.liveOutline, analysis: nil)
        XCTAssertEqual(own.photoLine, own.outline)
    }

    /// Beispielzahlen bleiben klein und passen zum fast gleichen Fotopaar.
    func testExampleNumbersStaySmall() throws {
        let old = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: ScreenshotSupport.beginning)))
        let comparison = OutlineComparison(before: old, after: ScreenshotSupport.liveOutline)
        XCTAssertEqual(comparison.shoulders?.percent, 2)
        XCTAssertEqual(comparison.waist?.percent, -3)
        let sentence = try XCTUnwrap(comparison.shoulders?.exampleSentence())
        // Ein ganzer Satz, aber nie „deine“: Gemessen wurde nicht der Nutzer.
        XCTAssertEqual(sentence, T("example.shoulders.wider"))
        XCTAssertNotEqual(sentence, T("result.shoulders.wider"))
        XCTAssertTrue(sentence.hasSuffix("."))
        XCTAssertTrue(try XCTUnwrap(comparison.shoulders?.exampleSentence(numbered: true)).contains("2"))
    }

    func testFirstPageStandsOutsideOfTheQuestionnaire() {
        // Die erste Seite gehört der App (`WelcomeView`); der Fragebogen beginnt mit dem Ziel.
        XCTAssertEqual(AppRecipe.questions.first?.id, "goal")
        XCTAssertEqual(AppRecipe.questions.count, Set(AppRecipe.questions.map(\.id)).count)
        XCTAssertEqual(ExampleBody.curve(.init(waist: 0.0055)).count, ExampleBody.curve(.init(shoulders: 0.0045)).count)
    }
}
