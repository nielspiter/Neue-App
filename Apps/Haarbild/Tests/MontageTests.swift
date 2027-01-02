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

    func testAProbeLiesNextToThePhotoItIsAbout() {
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

    /// Als eigener Block steht der Rat nur, wenn „lichter“ schon in der Überschrift steht; sonst bleibt der ganze Absatz.
    func testTheAdviceBecomesARowOnlyNextToTheVerdict() throws {
        let care = T("thinner.care")
        let less = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        XCTAssertTrue(StoryNotes.isPracticeRow(care, less))
        XCTAssertFalse(StoryNotes.isPracticeRow(T("treat.keep"), less))
        XCTAssertFalse(StoryNotes.isPracticeRow(care, try story([check(-58), check(-30), check(-2)])))
        XCTAssertFalse(StoryNotes.isPracticeRow(care, nil))
        for key in ["advice.practice", "advice.practice.d", "advice.treat", "advice.treat.d"] {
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

    // MARK: Immer unsicher: ein Rat, der Schutz bleibt offen

    private func unsure(_ offset: Int, _ hairline: Double = 7) -> HairCheck {
        var analysis: HairAnalysis = rated(hairline)
        analysis.capture = "partly"
        return HairCheck(date: day(offset), photo: Data([1]), extraPhotos: [Data([1]), Data([1])], analysis: analysis)
    }

    func testUnsurePhotosKeepTheProtectionInSight() throws {
        let all = [check(-86), check(-58), unsure(-30), unsure(-2)]
        let second = try story(all)
        XCTAssertEqual(second.unsureInRow, 2)
        XCTAssertTrue(UnsureWords.applies(second))
        let notes: [String] = StoryNotes.lines(second, weakReason: "Grund", showsTreatment: true)
        let words = try XCTUnwrap(UnsureWords.make(second, notes: notes, others: ["Satz"]))
        XCTAssertEqual(words.tip, T("weak.tip"))
        XCTAssertEqual(words.protection, [T("weak.care"), T("advice.treat") + "."], "Praxis und Behandlung stehen offen da")
        XCTAssertEqual(words.more, ["Satz"] + notes, "kein Satz geht verloren")
        XCTAssertTrue(words.more.contains(T("weak.again")))
        let plain = try XCTUnwrap(UnsureWords.make(second, notes: [], others: []))
        XCTAssertEqual(plain.protection, [T("weak.care")], "der Rat zur Praxis fehlt nie")
    }

    func testOneUnsurePhotoIsNoPattern() throws {
        let once = try story([check(-58), check(-30), unsure(-2)])
        XCTAssertFalse(UnsureWords.applies(once))
        XCTAssertNil(UnsureWords.make(once, notes: [], others: []))
        XCTAssertFalse(UnsureWords.applies(try story([check(-58), check(-30), check(-2)])))
    }

    /// Ist weniger Haar schon bestätigt, bleibt der dringendere Rat ganz und offen stehen.
    func testLessHairIsNeverShortenedByUnsurePhotos() throws {
        let less = try story([check(-142, 9), check(-114, 9), check(-86, 5), check(-58, 5), unsure(-30, 5), unsure(-2, 5)])
        guard StoryNotes.advice(less) != T("slow.note") else { return XCTFail("weniger Haar muss den Rat bestimmen") }
        XCTAssertNil(UnsureWords.make(less, notes: [], others: []))
    }

    func testUnsureTextsExistInEveryLanguage() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["weak.tip", "weak.care"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, code)
            }
        }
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

    /// Der Pflichthinweis wird nur umgestellt: „keine ärztliche Beratung“ unter den Fotos, der Rat darunter. Kein Wort fehlt, in keiner Sprache.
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

    /// Praxis, Hinweis und Behandlung stehen in einem Block, in fester Rangfolge, und kein Satz geht verloren.
    func testAdviceSharesOneBlock() throws {
        let less = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        let lines: [String] = ["Satz", T("thinner.care"), T("treat.keep")]
        let advice = MontageAdvice.make(doctor: nil, lines: lines, story: less)
        XCTAssertEqual(advice.points.map(\.title), [T("advice.practice"), T("advice.treat")])
        XCTAssertEqual(advice.lines, ["Satz"])
        XCTAssertTrue(advice.isUrgent)
        let doctor = AdvicePoint(title: T("doctor.title"), detail: T("doctor.loss"))
        let both = MontageAdvice.make(doctor: doctor, lines: lines, story: less)
        XCTAssertEqual(both.points.first, doctor, "die eigene Angabe führt")
        XCTAssertEqual(both.points.count, 3)
    }

    /// Ohne Befund gibt es keinen Block: Jeder Satz bleibt im Wortlaut stehen, auch der zur Behandlung.
    func testWithoutAFindingEverySentenceStays() throws {
        let pending = try story([check(-58), check(-30), check(-2, 4)])
        let lines: [String] = [T("thinner.care"), T("treat.keep")]
        let advice = MontageAdvice.make(doctor: nil, lines: lines, story: pending)
        XCTAssertFalse(advice.isUrgent)
        XCTAssertTrue(advice.points.isEmpty)
        XCTAssertEqual(advice.lines, lines)
        XCTAssertEqual(MontageAdvice.make(doctor: nil, lines: [], story: nil), MontageAdvice())
    }

    /// Als gewöhnlicher Text im Block fehlt dem Rat zur Behandlung kein Wort.
    func testTheTreatmentSentenceKeepsEveryWord() {
        let point = AdvicePoint(title: T("advice.treat"), detail: T("advice.treat.d"), sign: .treatment)
        XCTAssertEqual(point.sentence, T("advice.treat") + ". " + T("advice.treat.d"))
    }

    func testTheNextCheckStandsAtTheButton() {
        XCTAssertTrue(Montage.showsNextAtButton(screen: 852, isUrgent: false))
        XCTAssertTrue(Montage.showsNextAtButton(screen: 852, isUrgent: true))
        XCTAssertTrue(Montage.showsNextAtButton(screen: 667, isUrgent: false))
        XCTAssertFalse(Montage.showsNextAtButton(screen: 667, isUrgent: true), "auf dem SE geht der Hinweis auf die Praxis vor")
    }

    func testEqualResultsAreQuiet() {
        XCTAssertTrue(Montage.isUniform(["gleich", "gleich", "gleich"]))
        XCTAssertFalse(Montage.isUniform(["lichter", "gleich", "gleich"]), "ein abweichender Bereich bleibt deutlich")
        XCTAssertFalse(Montage.isUniform([]))
    }

    /// Sagt die Überschrift es schon für alle, steht kein Wort in den Kapseln; weicht eine Stelle ab, trägt jede ihr Ergebnis.
    func testOnlyADeviatingAreaCarriesWords() throws {
        func words(_ story: HairMath.Story) -> [HairZone: String] {
            var all: [HairZone: String] = [:]
            for zone in HairZone.allCases { all[zone] = Montage.word(zone, story: story, hasPhoto: true) }
            return Montage.shownWords(all, story: story)
        }
        XCTAssertTrue(words(try story([check(-58), check(-30), check(-2)])).isEmpty)
        XCTAssertTrue(words(try story([check(-2)])).isEmpty, "Startbild steht in der Überschrift")
        let less = words(try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)]))
        XCTAssertEqual(less[.hairline], T("zone.thinner.strong"))
        XCTAssertEqual(less[.top], T("today.zone.same"))
        let calm = try story([check(-58), check(-30), check(-2)])
        let missing: [HairZone: String] = [.hairline: T("zone.unchanged"), .top: T("result.missing"), .crown: T("result.missing")]
        XCTAssertEqual(Montage.shownWords(missing, story: calm)[.top], T("result.missing"), "ein fehlendes Foto bleibt benannt")
        let odd: [HairZone: String] = [.hairline: T("zone.notVisible"), .top: T("zone.notVisible"), .crown: T("zone.notVisible")]
        XCTAssertEqual(Montage.shownWords(odd, story: calm).count, 3, "gleich, aber nicht das, was die Überschrift sagt")
    }

    func testTheClockFollowsTheVisiblePage() {
        let page = UUID(), other = UUID()
        ClockTone.set(page, .light)
        XCTAssertEqual(ClockTone.current, .light)
        ClockTone.set(other, .system)
        XCTAssertEqual(ClockTone.current, .system, "der jüngste Wunsch gilt")
        ClockTone.remove(other)
        ClockTone.set(page, .system)
        XCTAssertEqual(ClockTone.current, .system)
        ClockTone.remove(page)
    }

    func testEveryAdviceHasASign() {
        for sign in Montage.Sign.allCases { XCTAssertNotNil(UIImage(systemName: sign.rawValue), sign.rawValue) }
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

    /// Die Fotos geben nach, nicht der Pflichthinweis.
    func testPhotosTakeWhatTheAdviceLeaves() {
        let small = Montage.flex(width: 375, isPair: true, between: Montage.line, isLarge: false)
        XCTAssertEqual(small.height(needs: [350], fold: 512), 154, "alles bis zum Hinweis passt ins erste Bild")
        XCTAssertEqual(small.height(needs: [350, 420], fold: 512), 154, "für die übrigen Bereiche würden die Fotos zu flach")
        XCTAssertEqual(small.height(needs: [480], fold: 512), small.min)
        XCTAssertEqual(small.height(needs: [100], fold: 512), small.max)
        let large = Montage.flex(width: 420, isPair: true, between: Montage.line, isLarge: false)
        XCTAssertEqual(large.height(needs: [330, 400], fold: 675), 267, "groß genug: die übrigen Bereiche kommen mit")
        let type = Montage.flex(width: 375, isPair: true, between: Montage.line, isLarge: true)
        XCTAssertEqual(type.height(needs: [900], fold: nil), 364)
        for isPair in [true, false] {
            let flex = Montage.flex(width: 375, isPair: isPair, between: Montage.gap, isLarge: false)
            XCTAssertLessThan(flex.min, flex.good)
            XCTAssertLessThan(flex.good, flex.max)
        }
        XCTAssertTrue(Montage.isSmall(page: 515))
        XCTAssertTrue(Montage.isSmall(page: 598), "iPhone SE ohne festen Knopf")
        XCTAssertFalse(Montage.isSmall(page: 632))
        XCTAssertLessThan(Montage.titleSize(width: 375), Montage.titleSize(width: 420))
        XCTAssertLessThan(Montage.titleSize(width: 375, isShort: true), Montage.titleSize(width: 402, isShort: true))
    }

    /// Der Streifen hinter der Uhr kommt zum oberen Foto dazu, der verglichene Ausschnitt bleibt gleich hoch.
    func testTheStripBehindTheClockIsExtra() {
        XCTAssertEqual(Montage.lead(clock: 0), 0)
        XCTAssertEqual(Montage.lead(clock: 20), 12)
        XCTAssertEqual(Montage.lead(clock: -5), 0)
        for isPair in [true, false] {
            let plain = Montage.flex(width: 402, isPair: isPair, between: Montage.line, isLarge: false)
            let bleed = Montage.flex(width: 402, isPair: isPair, between: Montage.line, isLarge: false, lead: 37)
            XCTAssertEqual(bleed.min, plain.min + 37)
            XCTAssertEqual(bleed.good, plain.good + 37)
            XCTAssertEqual(bleed.max, plain.max + 37)
        }
        let calm = Montage.flex(width: 402, isPair: true, between: Montage.line, isLarge: true, lead: 37)
        let urgent = Montage.flex(width: 402, isPair: true, between: Montage.line, isLarge: true, lead: 37, isUrgent: true)
        XCTAssertEqual(calm.max, 2 * 180 + 4 + 37)
        XCTAssertLessThan(urgent.max, calm.max, "ein Hinweis auf die Praxis rückt nach oben")
    }

    /// Hoch- und Querformat: Das Foto füllt den Ausschnitt und den Streifen hinter der Uhr, nie bleibt ein leerer Rand.
    func testOwnPhotosOfAnyShapeFillThePair() {
        let images = [CGSize(width: 880, height: 1173), CGSize(width: 1280, height: 960), CGSize(width: 1280, height: 720), CGSize(width: 1000, height: 1000), CGSize(width: 1280, height: 400)]
        let lead: CGFloat = 37
        for image in images {
            for frame in [CGSize(width: 375, height: 52), CGSize(width: 402, height: 170), CGSize(width: 440, height: 220)] {
                for zone in HairZone.allCases {
                    let rect: CGRect = Montage.pairRect(image: image, crop: zone.pair, in: frame, lead: lead)
                    XCTAssertLessThanOrEqual(rect.minX, 0.01)
                    XCTAssertGreaterThanOrEqual(rect.maxX, frame.width - 0.01)
                    XCTAssertLessThanOrEqual(rect.minY, -lead + 0.01, "oben reicht das Foto hinter die Uhr")
                    XCTAssertGreaterThanOrEqual(rect.maxY, frame.height - 0.01)
                    XCTAssertEqual(rect.height / rect.width, image.height / image.width, accuracy: 0.001, "nicht verzerrt")
                }
            }
        }
        XCTAssertEqual(Montage.pairRect(image: .zero, crop: HairZone.hairline.pair, in: CGSize(width: 375, height: 52), lead: lead), .zero)
        XCTAssertEqual(Montage.pairRect(image: images[0], crop: HairZone.hairline.pair, in: .zero, lead: lead), .zero)
    }

    /// Bei den Fotos aus der Kamera (3:4) ändert der Streifen am Ausschnitt nichts.
    func testTheStripDoesNotMoveTheCrop() {
        let image = CGSize(width: 880, height: 1173)
        let frame = CGSize(width: 402, height: 170)
        let plain: CGRect = SeamMath.imageRect(image: image, crop: HairZone.hairline.pair, in: frame)
        let pair: CGRect = Montage.pairRect(image: image, crop: HairZone.hairline.pair, in: frame, lead: 37)
        XCTAssertEqual(pair.minY, plain.minY, accuracy: 0.01)
        XCTAssertEqual(pair.width, plain.width, accuracy: 0.01)
    }

    /// „Pflege heute“ beginnt erst unter dem ersten Bild, wenn sonst nur ihr Anfang zu sehen wäre.
    func testCareStartsBelowWhenOnlyItsBeginningFits() {
        XCTAssertEqual(PageStack.tops(heights: [540, 104, 52], fold: 675, maxGap: 96, rooms: [0, 80, 0]).tops, [0, 675, 779])
        XCTAssertEqual(PageStack.tops(heights: [440, 104, 52], fold: 675, maxGap: 96, rooms: [0, 80, 0]).tops, [0, 440, 544])
    }

    func testLinesAreBalancedWithoutAnExtraLine() {
        // Zwei Zeilen bis 190 Punkt Breite, darunter drei.
        let width = Balanced.width(full: 335) { $0 >= 190 ? 40 : 60 }
        XCTAssertGreaterThanOrEqual(width, 190)
        XCTAssertLessThan(width, 194)
        XCTAssertEqual(Balanced.width(full: 335) { $0 >= 335 ? 40 : 60 }, 335)
    }

    /// Randbreit, nichts verzerrt, beide Fotos genau gleich: Auch im flachsten Ausschnitt sind der Ansatz und ein Streifen Stirn zu sehen.
    func testThePairShowsTheHairlineAndSomeForehead() {
        let image = CGSize(width: 880, height: 1173)
        let frames = [CGSize(width: 375, height: 52), CGSize(width: 375, height: 76), CGSize(width: 420, height: 130), CGSize(width: 420, height: 168)]
        for frame in frames {
            for zone in HairZone.allCases {
                let photo: CGRect = SeamMath.imageRect(image: image, crop: zone.pair, in: frame)
                XCTAssertEqual(photo.width, frame.width, accuracy: 0.01, zone.rawValue)
                XCTAssertEqual(photo.height / photo.width, image.height / image.width, accuracy: 0.001)
                let middle: CGFloat = photo.minY + zone.spot.midY * photo.height
                XCTAssertGreaterThan(middle, 0, zone.rawValue)
                XCTAssertLessThan(middle, frame.height, zone.rawValue)
                // Ein kleineres Foto desselben Formats zeigt dieselbe Stelle.
                let half: CGRect = SeamMath.imageRect(image: CGSize(width: 440, height: 586.5), crop: zone.pair, in: frame)
                XCTAssertEqual(half.minY, photo.minY, accuracy: 0.5)
                XCTAssertEqual(half.width, photo.width, accuracy: 0.5)
            }
            let hair: CGRect = SeamMath.imageRect(image: image, crop: HairZone.hairline.pair, in: frame)
            XCTAssertLessThan(hair.minY + 0.55 * hair.height, frame.height * 0.5, "Haar oben")
            XCTAssertLessThan(hair.minY + 0.62 * hair.height, frame.height, "Stirn unten")
        }
    }

    /// Hat sich der Ansatz verändert, zeigt das Paar mehr vom Haar darüber, aber immer noch die Kante und etwas Stirn.
    func testAChangedHairlineShowsMoreHair() throws {
        let steady: HairMath.Story = try story([check(-58), check(-30), check(-2)])
        let less: HairMath.Story = try story([check(-86, 9), check(-58, 9), check(-30, 5), check(-2, 5)])
        XCTAssertEqual(less.change.trends[.hairline], .down)
        XCTAssertEqual(Montage.crop(.hairline, story: steady), HairZone.hairline.pair)
        XCTAssertEqual(Montage.crop(.hairline, story: nil), HairZone.hairline.pair)
        XCTAssertEqual(Montage.crop(.crown, story: less), HairZone.crown.pair)
        let crop: PhotoCrop = Montage.crop(.hairline, story: less)
        XCTAssertLessThan(crop.y, HairZone.hairline.pair.y)
        let image = CGSize(width: 880, height: 1173)
        for frame in [CGSize(width: 375, height: 52), CGSize(width: 375, height: 90), CGSize(width: 420, height: 140)] {
            let hair: CGRect = SeamMath.imageRect(image: image, crop: crop, in: frame)
            XCTAssertLessThan(hair.minY + 0.55 * hair.height, frame.height * 0.5, "Haar oben")
            XCTAssertLessThan(hair.minY + 0.62 * hair.height, frame.height, "Stirn unten")
        }
    }

    /// Die Einordnung steht fett vorn, der Hinweis zur Praxis offen darunter, dann der Pflichthinweis; nichts davon fehlt. Der volle Wortlaut steht hinter „Mehr“.
    func testTheCalmAdviceLosesNothing() {
        let words = Montage.calmWords()
        XCTAssertFalse(words.lead.isEmpty)
        XCTAssertEqual(words.lead + " " + (words.practice ?? ""), T("slow.once.short"), "Die Praxis steht direkt darunter")
        XCTAssertEqual(words.note, T("disclaimer.once"))
        XCTAssertEqual(Montage.moreLines([], unsure: nil, isSlow: true), [T("slow.once")])
        let unsure = UnsureWords(tip: "a", protection: ["b"], more: ["c", "d"])
        XCTAssertEqual(Montage.moreLines(["x"], unsure: unsure, isSlow: false), ["x", "c", "d"])
        XCTAssertEqual(Montage.moreLines([], unsure: nil, isSlow: false), [])
    }

    /// Vor dem ersten Foto und überall, wo kein Rat die Praxis nennt, steht der Pflichthinweis ganz da, nur in zwei Zeilen.
    func testTheDisclaimerIsSplitNotShortened() {
        let whole = Montage.disclaimerWords(isWhole: true)
        XCTAssertEqual(whole.note + " " + (whole.practice ?? ""), T("disclaimer"))
        let short = Montage.disclaimerWords(isWhole: false)
        XCTAssertNil(short.practice)
        XCTAssertEqual(short.note, T("disclaimer.once"))
    }

    /// Mit einem oder keinem Foto: oben und unten gleich hoch, auf dem SE flacher, auf großen iPhones höher als das Paar.
    func testTheEmptyPlaceIsAsTallAsThePhoto() {
        let lead: CGFloat = 12
        let small = Montage.flex(width: 375, isPair: false, between: Montage.line, isLarge: false, lead: lead)
        let height: CGFloat = small.height(needs: [190], fold: 512)
        XCTAssertEqual(height, 314, "nimmt genau den Rest bis zum Knopf")
        XCTAssertEqual((height - Montage.line - lead) / 2, 149)
        XCTAssertEqual(small.height(needs: [400], fold: 512), small.min)
        let pair = Montage.flex(width: 402, isPair: true, between: Montage.line, isLarge: false)
        let empty = Montage.flex(width: 402, isPair: false, between: Montage.line, isLarge: false)
        XCTAssertGreaterThan(empty.max, pair.max)
        XCTAssertGreaterThanOrEqual(empty.min, pair.min)
    }

    func testTheEmptyPlaceHasWordsInEveryLanguage() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["today.slot.first", "today.slot.next"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, code)
            }
        }
    }

    func testNoWordStandsAloneInTheLastLine() {
        XCTAssertEqual(Montage.keepingLastWords("Ursache klären lassen"), "Ursache klären\u{00A0}lassen")
        XCTAssertEqual(Montage.keepingLastWords("Wort"), "Wort")
        let long = "bei Haarausfallsprechstunde Hautarztpraxis"
        XCTAssertEqual(Montage.keepingLastWords(long), long, "zu lang für eine Zeile: nichts verbinden")
    }

    func testVoiceOverNamesBothPhotos() {
        XCTAssertNotEqual(T("today.pair.stacked.a11y"), "today.pair.stacked.a11y")
    }

    func testDatesNameTheYearOnlyWhenNeeded() {
        XCTAssertEqual(Montage.day(day(-58), comparedTo: day(-2)), day(-58).dayMonth)
        XCTAssertEqual(Montage.day(day(-400), comparedTo: day(-2)), day(-400).fullDay)
        XCTAssertEqual(Montage.day(day(-2), comparedTo: day(-400)), day(-2).fullDay)
    }
}
