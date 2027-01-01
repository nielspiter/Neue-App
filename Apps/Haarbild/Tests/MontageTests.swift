import CoreGraphics
import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Haarbild

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der Schalter, die Wahl der zwei Fotos, die Lücke, die Worte und die Maße.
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

    private func pair(_ checks: [HairCheck], zone: HairZone = .hairline) -> PhotoPair {
        let story: HairMath.Story? = HairMath.lastCheck(checks).flatMap { HairMath.story(of: $0, in: checks) }
        return HairMath.photoPair(checks, story: story) { $0.zonePhoto(zone) != nil }
    }

    private func hasGap(_ pair: PhotoPair, in checks: [HairCheck]) throws -> Bool {
        let before = try XCTUnwrap(pair.before), after = try XCTUnwrap(pair.after)
        return HairMath.hasGap(before, after, in: checks)
    }

    private func story(_ checks: [HairCheck]) throws -> HairMath.Story {
        let last = try XCTUnwrap(HairMath.lastCheck(checks))
        return try XCTUnwrap(HairMath.story(of: last, in: checks))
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

    /// „Kein Unterschied seit …“ meint das Startbild, also liegt es oben.
    func testTheStartingPhotoLiesAboveTheNewest() throws {
        let all = [check(-114), check(-86), check(-58), check(-30), check(-2)]
        let shown = pair(Array(all.reversed()))
        XCTAssertTrue(shown.before === all[0], "egal wie die Liste sortiert ist")
        XCTAssertTrue(shown.after === all[4])
        XCTAssertFalse(try hasGap(shown, in: all))
    }

    func testOnePhotoOrNoneLeavesAPlace() {
        let only = check(-2)
        XCTAssertFalse(pair([only]).isComplete)
        XCTAssertNil(pair([only]).before)
        XCTAssertTrue(pair([only]).after === only)
        XCTAssertNil(pair([]).after)
    }

    func testLessHairShowsThePhotoTheVerdictMeans() throws {
        let all = [check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)]
        let verdict = try story(all)
        XCTAssertEqual(verdict.verdict, .thinner)
        let shown = pair(all)
        XCTAssertTrue(shown.before === verdict.previousCheck)
        XCTAssertTrue(shown.after === all[3])
    }

    func testAPhotoThatDoesNotCountStandsApart() throws {
        let all = [check(-86), check(-58), check(-30), check(-2, 4, out: ["uneven_light", "angle"])]
        let shown = pair(all)
        XCTAssertTrue(shown.before === all[2], "das letzte, das zählt")
        XCTAssertTrue(shown.after === all[3])
        XCTAssertTrue(try hasGap(shown, in: all))
        XCTAssertTrue(all[3].outReason?.contains(CaptureIssue.unevenLight.title) == true)
        XCTAssertTrue(all[3].outReason?.contains(CaptureIssue.angle.title) == true)
        XCTAssertNil(all[2].outReason)
    }

    func testACorrectedPhotoNamesTheCorrection() throws {
        let all = [check(-30), check(-2)]
        all[1].correction = CheckCorrection.light.rawValue
        XCTAssertTrue(all[1].outReason?.contains(CheckCorrection.light.title) == true)
        XCTAssertTrue(try hasGap(pair(all), in: all))
    }

    func testANewStartLeavesAGapAndTheVeryFirstPhotoStays() throws {
        let all = [check(-86, 9), restarted(-58, 8), restarted(-30, 7), restarted(-2, 6)]
        XCTAssertTrue(HairMath.isInterrupted(all))
        let shown = pair(all)
        XCTAssertTrue(shown.before === all[0], "das allererste Startbild bleibt sichtbar")
        XCTAssertTrue(shown.after === all[3])
        XCTAssertTrue(try hasGap(shown, in: all))
    }

    func testAfterANewStartOnlyTheSameSeriesTouches() throws {
        let all = [check(-114), restarted(-58), check(-30), check(-2)]
        let shown = pair(all)
        XCTAssertTrue(shown.before === all[1])
        XCTAssertFalse(try hasGap(shown, in: all))
    }

    func testAProbeLiesBelowThePhotoItIsAbout() {
        let all = [check(-58), check(-30), check(-25)]
        XCTAssertTrue(pair(all).before === all[1])
        XCTAssertTrue(pair(all).after === all[2])
    }

    func testChecksWithoutThisAreaAreSkipped() {
        let bare = HairCheck(date: day(-86), photo: Data([1]), analysis: rated(7))
        let all = [bare, check(-58), check(-30), check(-2)]
        XCTAssertTrue(pair(all, zone: .crown).before === all[1])
        XCTAssertTrue(pair(all).before === bare)
        let bareNow = HairCheck(date: day(-2), photo: Data([1]), analysis: rated(7))
        let later = [check(-58), check(-30), bareNow]
        XCTAssertTrue(pair(later, zone: .crown).after === later[1], "ohne neues Foto dieses Bereichs das letzte davor")
    }

    // MARK: Überschrift, Worte und Rat

    /// Der Tag steht nur in der Überschrift, wenn genau dieser Vergleich gemeint ist.
    func testTheHeadlineNamesTheDay() throws {
        let calm = [check(-58), check(-30), check(-2)]
        let calmLine = Montage.dateLine(try story(calm), before: pair(calm).before, latest: calm[2])
        XCTAssertEqual(calmLine, T("today.since", calm[0].date.dayMonth))
        XCTAssertNil(Montage.dateLine(try story(calm), before: calm[1], latest: calm[2]), "oben liegt ein anderes Foto")
        let less = [check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)]
        XCTAssertEqual(Montage.dateLine(try story(less), before: pair(less).before, latest: less[3]), T("today.than", less[0].date.dayMonth))
        let pending = [check(-58), check(-30), check(-2, 4)]
        XCTAssertNil(Montage.dateLine(try story(pending), before: pending[0], latest: pending[2]))
        let out = [check(-58), check(-30), check(-2, out: ["angle"])]
        XCTAssertNil(Montage.dateLine(try story(out), before: out[1], latest: out[2]))
        XCTAssertNil(Montage.dateLine(try story([check(-2)]), before: nil, latest: check(-2)))
    }

    func testEveryOtherAreaHasAWord() throws {
        let calm = try story([check(-58), check(-30), check(-2)])
        XCTAssertEqual(Montage.word(.crown, story: calm, hasPhoto: true), T("zone.unchanged"))
        XCTAssertEqual(Montage.word(.crown, story: calm, hasPhoto: false), T("result.missing"))
        let less = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        XCTAssertEqual(Montage.word(.hairline, story: less, hasPhoto: true), T("zone.thinner.strong"))
        XCTAssertEqual(Montage.word(.top, story: less, hasPhoto: true), T("zone.unchanged"))
        XCTAssertEqual(Montage.word(.top, story: try story([check(-2)]), hasPhoto: true), T("verdict.first.short"))
        let restart = try story([check(-58, 9), restarted(-30, 7), restarted(-2, 6)])
        XCTAssertEqual(Montage.word(.top, story: restart, hasPhoto: true), T("trend.notComparable"))
    }

    /// Als Zeile steht der Rat nur, wenn „lichter“ schon in der Überschrift steht; sonst bleibt der ganze Absatz.
    func testTheAdviceBecomesARowOnlyNextToTheVerdict() throws {
        let care = T("thinner.care")
        let less = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        XCTAssertTrue(StoryNotes.isPracticeRow(care, less))
        XCTAssertFalse(StoryNotes.isPracticeRow(T("treat.keep"), less))
        XCTAssertFalse(StoryNotes.isPracticeRow(care, try story([check(-58), check(-30), check(-2)])))
        XCTAssertFalse(StoryNotes.isPracticeRow(care, nil))
        for key in ["advice.practice", "advice.practice.d", "advice.treat", "advice.treat.d", "today.spot", "today.spot.a11y"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    /// Der fette erste Satz und der Rest sind zusammen der ganze Hinweis.
    func testTheSlowNoteKeepsEveryWord() {
        for key in ["slow.once", "slow.once.short"] {
            let parts = HairWords.split(T(key))
            XCTAssertFalse(parts.rest.isEmpty, key)
            XCTAssertEqual(parts.lead + " " + parts.rest, T(key), key)
        }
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

    /// Der Pflichthinweis wird nur umgestellt: erst der Rat, dann „keine ärztliche Beratung“. Kein Wort fehlt, in keiner Sprache.
    func testTheDisclaimerIsOnlyReordered() throws {
        let practice = try XCTUnwrap(StoryNotes.practiceSentence)
        XCTAssertEqual(StoryNotes.disclaimer(once: true) + " " + practice, T("disclaimer"))
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let whole: String = bundle.localizedString(forKey: "disclaimer", value: nil, table: nil)
            let first: String = bundle.localizedString(forKey: "disclaimer.once", value: nil, table: nil)
            XCTAssertTrue(whole.hasPrefix(first + " "), code)
        }
    }

    func testEveryTabHasASymbol() {
        for area in RootView.Area.allCases {
            for isOn in [false, true] { XCTAssertNotNil(UIImage(systemName: area.symbol(isOn: isOn)), area.rawValue) }
        }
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

    func testHeightAndTitleFitSmallAndLargePhones() {
        for page in [CGFloat(470), 520, 632, 689, 760] {
            let calm = Montage.photoHeight(page: page, hasMoreText: false)
            let more = Montage.photoHeight(page: page, hasMoreText: true)
            XCTAssertLessThanOrEqual(more, calm)
            XCTAssertGreaterThanOrEqual(more, 96)
            XCTAssertLessThanOrEqual(Montage.slotHeight(photo: calm), calm)
            XCTAssertGreaterThanOrEqual(Montage.slotHeight(photo: calm), 88, "Kamera und Wort haben Platz")
            let rules = Montage.photoHeight(page: page, hasMoreText: true, hasRules: true)
            XCTAssertLessThanOrEqual(rules, more)
            XCTAssertGreaterThanOrEqual(rules, 96)
            XCTAssertLessThan(calm * 2 + Montage.line, page * 0.55, "darunter bleibt Platz für Worte und Hinweis")
        }
        XCTAssertLessThan(Montage.titleSize(width: 375), Montage.titleSize(width: 420))
    }

    /// Neben dem Tag steht nur dann ein Wort auf dem Foto, wenn es in eine Zeile passt; die Ecken enden immer über dem Tag.
    func testLargeTypeKeepsWordsOffTheCorners() {
        XCTAssertFalse(Montage.showsWordsBelow(.large))
        XCTAssertFalse(Montage.showsWordsBelow(.xLarge))
        XCTAssertTrue(Montage.showsWordsBelow(.xxLarge))
        XCTAssertTrue(Montage.showsWordsBelow(.accessibility5))
        let image = CGSize(width: 880, height: 1173)
        let cases: [(size: DynamicTypeSize, height: CGFloat)] = [(.large, 96), (.xxxLarge, 96), (.accessibility5, 180)]
        for item in cases {
            let frame = CGSize(width: 375, height: item.height)
            let space: CGFloat = Montage.dateSpace(item.size)
            for zone in HairZone.allCases {
                let box = SeamMath.spotRect(image: image, zone: zone, crop: zone.flat, in: frame, top: 8, bottom: space)
                XCTAssertGreaterThan(box.height, 40, zone.rawValue)
                XCTAssertLessThanOrEqual(box.maxY, item.height - space)
            }
        }
    }

    func testDatesNameTheYearOnlyWhenNeeded() {
        XCTAssertEqual(Montage.day(day(-58), comparedTo: day(-2)), day(-58).dayMonth)
        XCTAssertEqual(Montage.day(day(-400), comparedTo: day(-2)), day(-400).fullDay)
        XCTAssertEqual(Montage.day(day(-2), comparedTo: day(-400)), day(-2).fullDay)
    }

    /// Die weißen Ecken liegen ganz im flachen Bild, über der Schrift und in jedem Bereich, auch auf dem kleinsten iPhone.
    func testTheCornersFitTheFlatPhoto() {
        let image = CGSize(width: 880, height: 1173)
        for frame in [CGSize(width: 375, height: 96), CGSize(width: 420, height: 140)] {
            for zone in HairZone.allCases {
                let box = SeamMath.spotRect(image: image, zone: zone, crop: zone.flat, in: frame, top: 8, bottom: 36)
                XCTAssertGreaterThan(box.height, 40, zone.rawValue)
                XCTAssertGreaterThanOrEqual(box.minY, 8)
                XCTAssertLessThanOrEqual(box.maxY, frame.height - 36)
                XCTAssertGreaterThanOrEqual(box.minX, 0)
                XCTAssertLessThanOrEqual(box.maxX, frame.width)
            }
        }
    }
}
