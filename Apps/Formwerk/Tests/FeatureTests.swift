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
        let start = ScreenshotSupport.photoLine(on: Date.now.addingTimeInterval(-44 * 86_400))
        let comparison = OutlineComparison(before: start, after: ScreenshotSupport.livePhotoLine)
        XCTAssertTrue(comparison.isComparable)
        XCTAssertEqual(comparison.waistShift ?? 0, -3, accuracy: 0.6)
        // 3 % liegen in der Schwankung zweier Fotos: Auch auf den Beispielfotos steht dann keine Zahl.
        XCTAssertEqual(comparison.shoulders?.percent, 0)
        XCTAssertEqual(comparison.waist?.percent, 0)
    }

    /// Die Linie im Verlauf und die auf dem Foto sind bei den Beispielen verschieden, beim Nutzer immer dieselbe.
    func testExamplePhotosCarryTheirOwnLine() throws {
        XCTAssertEqual(ScreenshotSupport.photoLine(on: .now)?.points, ExampleCheckIn.now.picture?.outline.points)
        XCTAssertEqual(ScreenshotSupport.photoLine(on: Date.now.addingTimeInterval(-44 * 86_400))?.points, ExampleCheckIn.first.picture?.outline.points)
        XCTAssertNotEqual(ScreenshotSupport.liveOutline, ScreenshotSupport.livePhotoLine)
        let own = CheckIn(outline: ScreenshotSupport.liveOutline, analysis: nil)
        XCTAssertEqual(own.photoLine, own.outline)
    }

    /// Beispielzahlen bleiben klein und passen zum fast gleichen Fotopaar.
    func testExampleNumbersStaySmall() throws {
        let old = try XCTUnwrap(ScreenshotSupport.line(ScreenshotSupport.beginning))
        let comparison = OutlineComparison(before: old, after: ScreenshotSupport.liveOutline)
        XCTAssertEqual(comparison.shoulders?.percent, 4)
        XCTAssertEqual(comparison.waist?.percent, -5)
        let sentence = try XCTUnwrap(comparison.shoulders?.exampleSentence())
        // Ein ganzer Satz, aber nie „deine“: Gemessen wurde nicht der Nutzer.
        XCTAssertEqual(sentence, T("example.shoulders.wider"))
        XCTAssertNotEqual(sentence, T("result.shoulders.wider"))
        XCTAssertTrue(sentence.hasSuffix("."))
        XCTAssertTrue(try XCTUnwrap(comparison.shoulders?.exampleSentence(numbered: true)).contains("4"))
    }

    func testFirstPageStandsOutsideOfTheQuestionnaire() {
        // Die erste Seite gehört der App (`WelcomeView`); der Fragebogen beginnt mit dem Ziel.
        XCTAssertEqual(AppRecipe.questions.first?.id, "goal")
        XCTAssertEqual(AppRecipe.questions.count, Set(AppRecipe.questions.map(\.id)).count)
        XCTAssertEqual(ExampleBody.curve(.init(waist: 0.0055)).count, ExampleBody.curve(.init(shoulders: 0.0045)).count)
    }

    /// Auch sehr leichte Menschen können ihr Gewicht eintragen; sonst bliebe der Schutz bei niedrigem BMI stumm.
    func testQuestionnaireAsksWhatProtects() throws {
        let weight = try XCTUnwrap(AppRecipe.questions.first { $0.id == "weight" })
        guard case .number(_, let range, _, _) = weight.kind else { return XCTFail("Gewicht ist eine Zahl") }
        XCTAssertEqual(range.lowerBound, 30)
        let expecting = try XCTUnwrap(AppRecipe.questions.first { $0.id == "expecting" })
        XCTAssertTrue(expecting.isVisible(OnboardingAnswers(values: ["sex": "female"])))
        XCTAssertTrue(expecting.isVisible(OnboardingAnswers(values: ["sex": "other"])))
        XCTAssertFalse(expecting.isVisible(OnboardingAnswers(values: ["sex": "male"])))
    }

    /// Unter der letzten Frage steht der Preis: nie unter einer Frage zum Schutz, egal was geantwortet wurde.
    func testLastQuestionIsNeutralForEveryAnswer() {
        for sex in ["male", "female", "other"] { for feel in [nil, "good", "often", "struggle", "skip"] as [String?] {
            var answers = OnboardingAnswers(values: ["sex": sex])
            answers["bodyFeel"] = feel
            let shown = AppRecipe.questions.filter { $0.isVisible(answers) }
            XCTAssertEqual(shown.last?.id, "experience", "\(sex) \(feel ?? "-")")
            XCTAssertTrue(shown.contains { $0.id == "bodyFeel" })
            XCTAssertEqual(shown.contains { $0.id == "numbers" }, feel != "struggle")
        } }
    }

    /// Vor dem ersten Ergebnis steht nur, was das Ergebnis oder den Schutz ändert; der Rest hat gültige Vorgaben.
    func testQuestionnaireAsksOnlyWhatChangesTheFirstResult() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["goal", "sex", "expecting", "birthYear", "height", "weight", "bodyFeel", "numbers", "experience"])
        let p = plan([:])
        XCTAssertEqual(p.trainingDays, 3)
        XCTAssertEqual(p.rhythmWeeks, 2)
        XCTAssertEqual(p.focusWish, [])
        XCTAssertEqual(p.checkInDates.count, 7)
    }

    /// Im Profil gewählt: Ein neuer Fragebogen setzt es nicht zurück.
    func testProfileChoicesSurviveANewQuestionnaire() {
        var p = plan(["sex": "male"])
        p.trainingDays = 6
        p.rhythmWeeks = 4
        p.focusWish = ["arms", "back"]
        let again = BodyPlan.make(from: p.written(into: OnboardingAnswers(values: ["sex": "male"])))
        XCTAssertEqual(again.trainingDays, 6)
        XCTAssertEqual(again.rhythmWeeks, 4)
        XCTAssertEqual(again.focusWish, ["arms", "back"])
        p.focusWish = []
        XCTAssertNil(p.written(into: OnboardingAnswers(values: ["focusWish": "arms"]))["focusWish"])
    }

    /// Halb ausgefüllter Fragebogen einer früheren Fassung: Die Frage zum Körperbild fällt nicht aus.
    func testShorterQuestionnaireNeverSkipsAnOpenQuestion() {
        let old = OnboardingAnswers(values: ["goal": "muscle", "sex": "male", "birthYear": "1990", "height": "180", "weight": "80",
                                             "experience": "beginner", "trainingDays": "3", "focusWish": "arms"])
        let index = AppRecipe.resumeIndex(saved: 8, answers: old)
        XCTAssertEqual(AppRecipe.questions.filter { $0.isVisible(old) }[index].id, "bodyFeel")
        XCTAssertEqual(AppRecipe.resumeIndex(saved: 2, answers: old), 2)
        // Auch wer bisher bei der Erfahrung stand (vor der Frage zum Körperbild), wird danach gefragt.
        var before = old
        before["experience"] = nil
        XCTAssertEqual(AppRecipe.questions.filter { $0.isVisible(before) }[AppRecipe.resumeIndex(saved: 5, answers: before)].id, "bodyFeel")
    }

    /// Mit Schutzhinweis steht auf der Bezahlseite nie die eigene Veränderung.
    func testPaywallShowsNoOwnChangeWithCare() {
        let analysis = PhysiqueAnalysis(usable: true, issue: "none", bodyFat: BodyFatRange(low: 16, high: 20), confidence: "low", summary: "",
                                        regions: [], strengths: [], focus: [], posture: "", changeVsPrevious: "", wellbeingFlag: false, note: "")
        let checkIn = CheckIn(outline: ScreenshotSupport.liveOutline, analysis: analysis)
        XCTAssertNotEqual(PaywallExample.make(checkIns: [checkIn], hidesNumbers: false).title, T("pay.drawn"))
        XCTAssertEqual(PaywallExample.make(checkIns: [checkIn], hidesNumbers: true, care: Care(text: "", pauses: true)).title, T("pay.drawn"))
    }

    /// Bei einem Schutzhinweis zeigt der Verlauf nur Linien, keinen Spalt.
    func testHistoryWithCareComparesNothing() throws {
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let old = try XCTUnwrap(ScreenshotSupport.line(ScreenshotSupport.beginning))
        let list = [0.0, 14, 28].map { CheckIn(date: day.addingTimeInterval($0 * 86_400), outline: $0 == 0 ? old : ScreenshotSupport.liveOutline, analysis: nil) }
        XCTAssertEqual(HistoryLines(list).lines.last?.story?.showsGap, true)
        let hidden = HistoryLines(list, comparesNothing: true)
        XCTAssertTrue(hidden.lines.allSatisfy { $0.story != nil && $0.story?.showsGap == false && $0.story?.comparison == nil })
    }

    /// Ein Foto aus der Mediathek ohne Datum bekommt nie still das heutige.
    func testUnknownPhotoDateStaysUnknown() {
        XCTAssertNil(FrontShot().taken)
        XCTAssertNil(PhotoDate.taken(Data()))
        let shot = FrontShot(pitch: nil, fieldOfView: 60, taken: nil)
        XCTAssertNil(shot.capture(outline: ExampleBody.template!, outfit: "a").height)
        XCTAssertEqual(FrontShot(pitch: 0, fieldOfView: 60).capture(outline: ExampleBody.template!, outfit: "a").height ?? 0, 0.5, accuracy: 0.05)
    }
}
