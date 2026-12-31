import CoreGraphics
import XCTest
import SwiftData
import PhotoCore
@testable import Haarbild

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der Schalter, die Wahl der Fotos, die Lücken und die Maße der Montage.
/// Dazu der Knopf, der in beiden Gestaltungen nicht mehr „Vergleichen“ sagt, wenn kein Vergleich möglich ist.
@MainActor
final class MontageTests: XCTestCase {
    private func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now }

    private func rated(_ hairline: Double, out issues: [String]? = nil) -> HairAnalysis {
        HairAnalysis(usable: true, issue: "none", confidence: "medium", scale: "norwood", stageLow: 2, stageHigh: 3, densityIndex: 0,
                     zones: zip(HairZone.allCases, [hairline, 7, 7]).map { ZoneRating(zone: $0.rawValue, density: $1, comment: "") },
                     pattern: "", hairType: "", scalp: "healthy", scalpNote: "", carePlan: [], changeVsPrevious: "",
                     comparable: issues == nil ? "yes" : "no", comparableNote: "", seeDoctor: false, doctorReason: "", summary: "", note: "",
                     capture: issues == nil ? "good" : "poor", captureIssues: issues ?? [])
    }

    private func check(_ offset: Int, _ hairline: Double = 7, out issues: [String]? = nil) -> HairCheck {
        HairCheck(date: day(offset), photo: Data([1]), extraPhotos: [Data([1]), Data([1])], analysis: rated(hairline, out: issues))
    }

    private func restarted(_ offset: Int, _ hairline: Double = 7) -> HairCheck {
        let item = check(offset, hairline)
        item.changes = HairChange.coloured.rawValue
        item.role = HairCheck.Role.newStart.rawValue
        return item
    }

    private func montage(_ checks: [HairCheck], zone: HairZone = .hairline) -> [HairCheck] {
        HairMath.montage(checks, plan: nil) { $0.zonePhoto(zone) != nil }
    }

    private func gaps(_ list: [HairCheck], in checks: [HairCheck]) -> [Bool] {
        zip(list, list.dropFirst()).map { HairMath.hasGap($0, $1, in: checks) }
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeletingEverythingResetsTheLook() throws {
        let suite = "look-test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        LocalData.clearSettings(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Welche Fotos

    func testTheThreeNewestTouchEachOther() {
        let all = [check(-114), check(-86), check(-58), check(-30), check(-2)]
        let list = montage(Array(all.reversed()))
        XCTAssertEqual(list.map(\.date), all.suffix(3).map(\.date), "älteste links, egal wie die Liste sortiert ist")
        XCTAssertEqual(gaps(list, in: all), [false, false])
        XCTAssertEqual(montage([check(-2)]).count, 1, "ein Foto allein ist keine Montage")
        XCTAssertTrue(montage([]).isEmpty)
    }

    func testAPhotoThatDoesNotCountStandsApart() {
        let all = [check(-86), check(-58), check(-30), check(-2, 4, out: ["uneven_light", "angle"])]
        let list = montage(all)
        XCTAssertEqual(list.map(\.date), all.suffix(3).map(\.date))
        XCTAssertEqual(gaps(list, in: all), [false, true])
        XCTAssertTrue(all[3].outReason?.contains(CaptureIssue.unevenLight.title) == true)
        XCTAssertTrue(all[3].outReason?.contains(CaptureIssue.angle.title) == true)
        XCTAssertNil(all[2].outReason)
    }

    func testACorrectedPhotoNamesTheCorrection() {
        let last = check(-2)
        last.correction = CheckCorrection.light.rawValue
        XCTAssertTrue(last.outReason?.contains(CheckCorrection.light.title) == true)
        XCTAssertEqual(gaps(montage([check(-30), last]), in: [check(-30), last]), [true])
    }

    func testANewStartLeavesAGapAndTheVeryFirstPhotoStays() {
        let all = [check(-86, 9), restarted(-58, 8), restarted(-30, 7), restarted(-2, 6)]
        XCTAssertTrue(HairMath.isInterrupted(all))
        let list = montage(all)
        XCTAssertTrue(list.first === all[0], "das allererste Startbild bleibt sichtbar")
        XCTAssertTrue(list.last === all[3])
        XCTAssertEqual(list.count, 3)
        XCTAssertEqual(gaps(list, in: all), [true, true])
    }

    func testAProbeShowsOnlyTheTwoPhotosItIsAbout() {
        let all = [check(-58), check(-30), check(-25)]
        XCTAssertEqual(montage(all).map(\.date), [all[1].date, all[2].date])
    }

    func testChecksWithoutThisAreaAreSkipped() {
        let bare = HairCheck(date: day(-30), photo: Data([1]), analysis: rated(7))
        let all = [check(-86), check(-58), bare, check(-2)]
        XCTAssertEqual(montage(all, zone: .crown).map(\.date), [all[0].date, all[1].date, all[3].date])
        XCTAssertEqual(montage(all).map(\.date), [all[1].date, all[2].date, all[3].date])
    }

    // MARK: Nicht vergleichbar: kurz, der Rest hinter „Mehr“

    func testTheReasonStandsInTwoWords() {
        let out = check(-2, out: ["uneven_light", "angle", "wet"])
        let short = out.outShort ?? ""
        XCTAssertEqual(short.components(separatedBy: " · ").count, 2)
        XCTAssertNil(check(-2).outShort, "das Foto zählt")
        let fixed = check(-2)
        fixed.correction = CheckCorrection.light.rawValue
        XCTAssertEqual(fixed.outShort, fixed.outReason)
    }

    func testOneSentenceStaysAndNothingIsLost() throws {
        let all = [check(-86), check(-58), check(-30), check(-2, 4, out: ["uneven_light", "angle"])]
        let stand = try XCTUnwrap(HairMath.story(of: all[2], in: all))
        let words = OutWords.make(all[3], stand: stand, date: all[2].date, again: true)
        XCTAssertEqual(words.lines, [T("today.stand", all[2].date.dayMonth, stand.title)])
        let reason = try XCTUnwrap(all[3].outReason)
        XCTAssertTrue(words.more.contains(reason), "alle Gründe")
        XCTAssertTrue(words.more.contains(T("today.out.d")))
        XCTAssertTrue(words.more.contains(T("slow.note")))
        XCTAssertTrue(words.more.contains(T("weak.again")))
    }

    /// Weniger Haar: Der Rat zur Hautarztpraxis verschwindet nie hinter „Mehr“.
    func testAdviceForLessHairStaysOnThePage() throws {
        let all = [check(-114, 9), check(-86, 9), check(-58, 5), check(-30, 5), check(-2, 5, out: ["angle"])]
        let stand = try XCTUnwrap(HairMath.story(of: all[3], in: all))
        let words = OutWords.make(all[4], stand: stand, date: all[3].date, again: false)
        let advice = try XCTUnwrap(StoryNotes.advice(stand))
        XCTAssertFalse(StoryNotes.shortensSlow(stand))
        XCTAssertTrue(words.lines.contains(advice))
        XCTAssertFalse(words.more.contains(advice))
    }

    func testWithoutAnEarlierResultTheSentenceSaysSo() {
        let words = OutWords.make(check(-2, out: ["angle"]), stand: nil, date: nil, again: false)
        XCTAssertEqual(words.lines, [T("today.out.d")])
        XCTAssertFalse(words.more.contains(T("today.out.d")))
    }

    // MARK: Knopf und Texte

    func testNoCompareButtonWithoutAComparison() throws {
        let calm = [check(-58), check(-30), check(-2)]
        XCTAssertFalse(HairMath.needsNewPhoto(HairMath.story(of: calm[2], in: calm), counts: true))
        let endless = [check(-58, 9), restarted(-30, 7), restarted(-2, 6)]
        let story = try XCTUnwrap(HairMath.story(of: endless[2], in: endless))
        XCTAssertTrue(story.isInterrupted)
        XCTAssertTrue(HairMath.needsNewPhoto(story, counts: true))
        XCTAssertTrue(HairMath.needsNewPhoto(nil, counts: false))
    }

    /// Nur Bereiche mit anderer Stufe stehen im Text.
    func testOriginTextNamesOnlyWhatChanged() throws {
        let changed = [check(-58, 9), restarted(-30, 8), restarted(-2, 4)]
        let text = try XCTUnwrap(HairMath.story(of: changed[2], in: changed)?.originText)
        XCTAssertTrue(text.contains(HairZone.hairline.title))
        XCTAssertFalse(text.contains(HairZone.crown.title))
        let same = [check(-58, 7), restarted(-30, 7), restarted(-2, 7)]
        let short = try XCTUnwrap(HairMath.story(of: same[2], in: same)?.originText)
        XCTAssertEqual(short, T("interrupted.same", same[0].date.dayMonth))
    }

    /// Ein langsamer Rückgang wird nie verharmlost: kurz steht der Satz nur ohne jede Abweichung da.
    func testTheSlowNoteIsShortenedOnlyWithoutAnyDeviation() throws {
        func story(_ list: [HairCheck]) throws -> HairMath.Story {
            let last = try XCTUnwrap(list.last)
            return try XCTUnwrap(HairMath.story(of: last, in: list))
        }
        XCTAssertTrue(StoryNotes.shortensSlow(try story([check(-58), check(-30), check(-2)])))
        let pending = try story([check(-58), check(-30), check(-2, 4)])
        XCTAssertEqual(pending.verdict, .pending)
        XCTAssertFalse(StoryNotes.shortensSlow(pending))
        let thinner = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        XCTAssertEqual(thinner.verdict, .thinner)
        XCTAssertFalse(StoryNotes.shortensSlow(thinner))
        XCTAssertFalse(StoryNotes.shortensSlow(try story([check(-58, 9), restarted(-30, 7), restarted(-2, 6)])))
    }

    /// Die Praxis steht auf „Heute“ einmal, und zwar dort, wo der Satz groß ist. Bei jeder Abweichung bleibt der volle Pflichthinweis.
    func testThePracticeIsNamedOnceAndKeepsEveryReason() throws {
        let calm = [check(-58), check(-30), check(-2)]
        let story = try XCTUnwrap(HairMath.story(of: calm[2], in: calm))
        XCTAssertTrue(StoryNotes.namesPracticeOnce(story, counts: true))
        XCTAssertFalse(StoryNotes.namesPracticeOnce(story, counts: false), "das Foto zählt nicht: voller Hinweis")
        XCTAssertFalse(StoryNotes.namesPracticeOnce(nil, counts: true))
        let thinner = [check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)]
        XCTAssertFalse(StoryNotes.namesPracticeOnce(HairMath.story(of: thinner[3], in: thinner), counts: true))
        XCTAssertEqual(StoryNotes.disclaimer(once: false), T("disclaimer"))
        XCTAssertEqual(StoryNotes.disclaimer(once: true), T("disclaimer.once"))
        XCTAssertTrue(T("disclaimer").hasPrefix(T("disclaimer.once")), "derselbe Satz, nur ohne die Praxis")
        for key in ["slow.once", "slow.once.short", "disclaimer.once"] { XCTAssertNotEqual(T(key), key) }
    }

    func testRulesNameWhatWentWrong() {
        XCTAssertEqual(PhotoRule.needed(issues: ["angle", "uneven_light"]), [.light, .distance])
        XCTAssertEqual(PhotoRule.needed(issues: ["wet", "styled"]), [.dry])
        XCTAssertEqual(PhotoRule.needed(issues: []), PhotoRule.allCases)
        XCTAssertEqual(PhotoRule.needed(issues: ["quatsch"]), PhotoRule.allCases)
        XCTAssertEqual(PhotoRule.needed(issues: ["wet"], correction: "light"), [.light], "die eigene Angabe geht vor")
        XCTAssertEqual(PhotoRule.needed(issues: [], correction: "cut"), PhotoRule.allCases)
        for rule in PhotoRule.allCases { XCTAssertNotEqual(rule.title, "guide.rule.\(rule.rawValue)") }
    }

    // MARK: Maße

    func testPiecesFillTheWidthWithoutOverlap() {
        for width in [CGFloat(375), 420, 440] {
            for gaps in [[false], [true], [false, false], [false, true], [true, true]] {
                let frames = Montage.frames(width: width, gaps: gaps)
                XCTAssertEqual(frames.count, gaps.count + 1)
                XCTAssertEqual(frames[0].x, 0)
                let last = frames[frames.count - 1]
                XCTAssertEqual(last.x + last.width, width, accuracy: 0.01)
                for index in gaps.indices {
                    let end: CGFloat = frames[index].x + frames[index].width
                    XCTAssertEqual(frames[index + 1].x - end, gaps[index] ? Montage.gap : 0, accuracy: 0.01)
                }
                for frame in frames {
                    XCTAssertGreaterThan(frame.width, 72, "Platz für das Datum")
                    XCTAssertEqual(frame.width, frames[0].width, accuracy: 0.01, "alle gleich breit")
                }
            }
        }
        XCTAssertEqual(Montage.frames(width: 400, gaps: []), [Montage.Frame(x: 0, width: 400)])
    }

    func testTheSeamNeverHidesAPhoto() {
        for gaps in [[false], [false, false]] {
            for seam in [CGFloat(-1), 0, 0.5, 1, 2] {
                for frame in Montage.frames(width: 375, gaps: gaps, seam: seam) {
                    XCTAssertGreaterThanOrEqual(frame.width, 375 * Montage.least - 0.01, "\(gaps.count), \(seam)")
                }
            }
        }
    }

    func testHeightAndTitleFitSmallAndLargePhones() {
        for page in [CGFloat(480), 520, 683, 760] {
            let calm = Montage.photoHeight(page: page, hasMoreText: false)
            let more = Montage.photoHeight(page: page, hasMoreText: true)
            XCTAssertLessThanOrEqual(more, calm)
            XCTAssertGreaterThanOrEqual(more, 150)
            XCTAssertLessThan(calm, page * 0.4)
        }
        XCTAssertLessThan(Montage.titleSize(width: 375), Montage.titleSize(width: 420))
    }

    func testDatesNameTheYearOnlyWhenNeeded() {
        let short = [day(-58), day(-30), day(-2)]
        XCTAssertEqual(Montage.dates(short), short.map(\.shortDay))
        let long = [day(-400), day(-30), day(-2)]
        XCTAssertEqual(Montage.dates(long), long.map(\.mediumDay))
        XCTAssertTrue(Montage.dates([]).isEmpty)
    }
}
