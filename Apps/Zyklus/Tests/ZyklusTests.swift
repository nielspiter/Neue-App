import XCTest
import SwiftUI
import UIKit
@testable import Zyklus

final class CycleMathTests: XCTestCase {
    private let cal = CycleMath.calendar

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }

    func testSpansJoinConsecutiveDaysAndBridgeOneGap() {
        let days: Set<Date> = [d(2026, 11, 1), d(2026, 11, 2), d(2026, 11, 4), d(2026, 11, 29), d(2026, 11, 30)]
        let spans = CycleMath.spans(fromDays: days)
        XCTAssertEqual(spans.count, 2)
        XCTAssertEqual(spans[0], PeriodSpan(start: d(2026, 11, 1), length: 4))
        XCTAssertEqual(spans[1], PeriodSpan(start: d(2026, 11, 29), length: 2))
    }

    func testCycleLengthsDropOutliers() {
        let p = [PeriodSpan(start: d(2026, 1, 1), length: 5), PeriodSpan(start: d(2026, 1, 29), length: 5),
                 PeriodSpan(start: d(2026, 2, 5), length: 2), PeriodSpan(start: d(2026, 3, 5), length: 5)]
        // 28 gültig, 7 zu kurz, 28 gültig
        XCTAssertEqual(CycleMath.cycleLengths(p), [28, 28])
    }

    func testForecastWithoutHistoryUsesQuestionnaire() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 10), usualCycle: 30, usualPeriod: 5)
        XCTAssertFalse(f.basedOnHistory)
        XCTAssertEqual(f.cycleDay, 10)
        XCTAssertNil(f.periodDay)
        XCTAssertEqual(f.nextStart, d(2026, 12, 31))
        XCTAssertEqual(f.ovulation, d(2026, 12, 17))
        // Ohne zwei eigene Zyklen drei Tage früher und später, wie beim Beginn der Periode (Nachprüfung K12).
        XCTAssertEqual(f.fertile, d(2026, 12, 9)...d(2026, 12, 21))
        XCTAssertEqual(f.phase, .fertile)
        XCTAssertEqual(CycleMath.forecast(periods: p, today: d(2026, 12, 8), usualCycle: 30, usualPeriod: 5).phase, .follicular)
        XCTAssertEqual(f.daysUntilNext(from: d(2026, 12, 10)), 21)
    }

    func testForecastAveragesLastCycles() {
        let p = [PeriodSpan(start: d(2026, 9, 25), length: 6), PeriodSpan(start: d(2026, 10, 25), length: 5),
                 PeriodSpan(start: d(2026, 11, 23), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 14))
        // 30 und 29 → 29,5 → 30 (gerundet)
        XCTAssertEqual(f.cycleLength, 30)
        XCTAssertTrue(f.basedOnHistory)
        XCTAssertEqual(f.cycleDay, 22)
        XCTAssertEqual(f.nextStart, d(2026, 12, 23))
        XCTAssertNil(f.nextRange)
        XCTAssertEqual(f.phase, .luteal)
    }

    func testPeriodDayAndPhase() {
        let p = [PeriodSpan(start: d(2026, 12, 12), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 13))
        XCTAssertEqual(f.periodDay, 2)
        XCTAssertEqual(f.phase, .period)
    }

    func testLatePeriod() {
        let p = [PeriodSpan(start: d(2026, 10, 1), length: 5), PeriodSpan(start: d(2026, 10, 29), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 11, 29))
        XCTAssertEqual(f.nextStart, d(2026, 11, 26))
        XCTAssertEqual(f.lateDays, 3)
        XCTAssertEqual(f.phase, .late)
        XCTAssertEqual(f.daysUntilNext(from: d(2026, 11, 29)), -3)
    }

    func testIrregularCyclesGiveRange() {
        let p = [PeriodSpan(start: d(2026, 6, 1), length: 5), PeriodSpan(start: d(2026, 6, 25), length: 5),
                 PeriodSpan(start: d(2026, 7, 31), length: 5)]
        // 24 und 36 Tage → Spanne
        let f = CycleMath.forecast(periods: p, today: d(2026, 8, 10))
        XCTAssertEqual(f.nextRange, d(2026, 8, 24)...d(2026, 9, 5))
        XCTAssertTrue(CycleMath.stats(p).isIrregular)
    }

    func testStats() {
        let p = [PeriodSpan(start: d(2026, 9, 25), length: 6), PeriodSpan(start: d(2026, 10, 25), length: 4),
                 PeriodSpan(start: d(2026, 11, 23), length: 5)]
        let s = CycleMath.stats(p)
        XCTAssertEqual(s.cycleLengths, [30, 29])
        XCTAssertEqual(s.averagePeriod, 5)
        XCTAssertEqual(s.spread, 1)
        XCTAssertFalse(s.isIrregular)
    }

    func testProjectedCalendarDays() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        let r = CycleMath.projected(periods: p, today: d(2026, 12, 2), usualCycle: 28, usualPeriod: 4, cycles: 2)
        XCTAssertEqual(r.ovulation, [d(2026, 12, 15), d(2027, 1, 12)])
        XCTAssertEqual(r.fertile.count, 13 + 19, "ohne eigene Zyklen breiter, mit jedem Zyklus voraus mehr (Nachprüfung K12)")
    }
}

final class SymptomTests: XCTestCase {
    func testToggleRemovesOpposite() {
        var s: Set<Symptom> = [.lhNegative, .cramps]
        s = Symptom.toggle(.lhPositive, in: s)
        XCTAssertEqual(s, [.lhPositive, .cramps])
        s = Symptom.toggle(.lhPositive, in: s)
        XCTAssertEqual(s, [.cramps])
    }

    func testExclusiveGroup() {
        var s: Set<Symptom> = [.sticky]
        s = Symptom.toggle(.eggWhite, in: s)
        XCTAssertEqual(s, [.eggWhite])
    }

    func testEncodeDecodeRoundTrip() {
        let s: Set<Symptom> = [.cramps, .tired, .pillTaken]
        XCTAssertEqual(Symptom.decode(Symptom.encode(s)), s)
        XCTAssertEqual(Symptom.decode("cramps,unknown"), [.cramps])
    }

    func testEveryGroupHasSymptoms() {
        for g in SymptomGroup.allCases { XCTAssertFalse(g.symptoms.isEmpty, g.rawValue) }
    }

    /// Blindtest v14: Körper & Schmerzen mit den häufigsten Beschwerden zuerst, ohne ein Merkmal zu verlieren.
    func testBodySymptomsCommonFirstAndComplete() {
        let body = SymptomGroup.body.symptoms
        XCTAssertEqual(Array(body.prefix(2)), [.cramps, .bloating])
        XCTAssertEqual(Set(body), Set(Symptom.allCases.filter { $0.group == .body }))
        XCTAssertEqual(body.count, Set(body).count)
    }
}

final class LeitbildLogicTests: XCTestCase {
    private let cal = CycleMath.calendar

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }

    // MARK: Verlauf: Kopfzeile nur aus abgeschlossenen Zyklen

    func testSummaryOfCompletedCycles() {
        XCTAssertNil(CycleSummary.make(completed: []))
        let s = CycleSummary.make(completed: [28, 27, 30, 29, 28, 27])
        XCTAssertEqual(s, CycleSummary(average: 28, shortest: 27, longest: 30, count: 6))
    }

    func testSummaryExcludesRunningCycle() {
        // Drei Perioden = zwei abgeschlossene Zyklen (28, 30) und ein laufender.
        var values: [DayValue] = []
        for start in [d(2026, 9, 1), d(2026, 9, 29), d(2026, 10, 29)] {
            for k in 0..<4 { values.append(DayValue(day: CycleMath.add(k, to: start), isPeriod: true)) }
        }
        let rows = CycleReport.rows(logs: values, limit: nil)
        XCTAssertEqual(rows.count, 3)
        XCTAssertNil(rows.first?.cycleLength, "neueste Zeile ist der laufende Zyklus")
        let s = CycleSummary.make(completed: rows.compactMap(\.cycleLength))
        XCTAssertEqual(s?.count, 2)
        XCTAssertEqual(s?.shortest, 28)
        XCTAssertEqual(s?.longest, 30)
        XCTAssertEqual(s?.average, 29)
    }

    func testRowNoteIsFirstNoteOfCycle() {
        let values = [DayValue(day: d(2026, 9, 1), isPeriod: true),
                      DayValue(day: d(2026, 9, 5), note: "Urlaub"),
                      DayValue(day: d(2026, 9, 9), note: "später"),
                      DayValue(day: d(2026, 9, 29), isPeriod: true)]
        let rows = CycleReport.rows(logs: values, limit: nil)
        XCTAssertEqual(rows.last?.note, "Urlaub")
        XCTAssertEqual(rows.first?.note, "")
    }

    // MARK: Heute: Beginn-Spanne getrennt von der Dauer

    func testStartWindowFromShortestToLongestCycle() {
        let p = [PeriodSpan(start: d(2026, 9, 1), length: 5), PeriodSpan(start: d(2026, 9, 28), length: 5),
                 PeriodSpan(start: d(2026, 10, 28), length: 5)]
        // 27 und 30 Tage → Schnitt 28,5 → 29; Beginn etwa 27.–30. Tag nach dem letzten Beginn.
        let f = CycleMath.forecast(periods: p, today: d(2026, 11, 10))
        XCTAssertEqual(f.nextStart, d(2026, 11, 26))
        XCTAssertEqual(f.startWindow, d(2026, 11, 24)...d(2026, 11, 27))
        XCTAssertEqual(f.periodLength, 5)
    }

    func testStartWindowIsSingleDayWithoutHistory() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 10), usualCycle: 30, usualPeriod: 5)
        XCTAssertEqual(f.startWindow, d(2026, 12, 31)...d(2026, 12, 31))
    }

    // MARK: Eintragen: dreiwertig (nicht erfasst / nein / ja)

    func testAnswerIsNotRecordedByDefault() {
        let v = DayValue(day: d(2026, 12, 1))
        XCTAssertEqual(v.answer(.flow), .notRecorded)
        XCTAssertEqual(v.answer(.group(.mood)), .notRecorded)
        XCTAssertEqual(v.answer(.group(.discharge)), .notRecorded)
    }

    func testAnswerNoAndYes() {
        let v = DayValue(day: d(2026, 12, 1), flow: nil, symptoms: [.cramps, .dischargeNone], declined: [.flow, .group(.mood)])
        XCTAssertEqual(v.answer(.flow), .no)
        XCTAssertEqual(v.answer(.group(.mood)), .no)
        XCTAssertEqual(v.answer(.group(.body)), .yes)
        XCTAssertEqual(v.answer(.group(.discharge)), .no, "„kein Ausfluss“ ist das Nein der Gruppe Ausfluss")
        XCTAssertEqual(v.answer(.group(.sleep)), .notRecorded)
    }

    func testDeclinedEncodeDecodeRoundTrip() {
        let set: Set<EntryQuestion> = [.flow, .group(.pill), .group(.mood)]
        XCTAssertEqual(EntryQuestion.encode(set), "flow,mood,pill")
        XCTAssertEqual(EntryQuestion.decode("flow,mood,pill,unknown"), set)
        XCTAssertEqual(EntryQuestion.decode(""), [])
    }

    func testDraftNoAndYesExcludeEachOther() {
        var draft = EntryDraft()
        draft.toggle(Symptom.cramps)
        XCTAssertEqual(draft.answer(.group(.body)), .yes)
        draft.toggleNo(.group(.body))
        XCTAssertEqual(draft.answer(.group(.body)), .no)
        XCTAssertFalse(draft.symptoms.contains(.cramps))
        draft.toggleNo(.group(.body))
        XCTAssertEqual(draft.answer(.group(.body)), .notRecorded, "zweiter Tipp auf „nichts davon“ = wieder nicht erfasst")
        draft.toggleNo(.flow)
        XCTAssertEqual(draft.answer(.flow), .no)
        draft.toggle(Flow.light)
        XCTAssertEqual(draft.answer(.flow), .yes)
        XCTAssertFalse(draft.declined.contains(.flow))
    }

    // MARK: Strichliste mit ausdrücklicher Basis

    func testTallyBaseCountsOnlyCyclesWithEntriesBefore() {
        let p = [PeriodSpan(start: d(2026, 9, 1), length: 4), PeriodSpan(start: d(2026, 9, 29), length: 4),
                 PeriodSpan(start: d(2026, 10, 27), length: 4)]
        let values = [DayValue(day: d(2026, 9, 1), isPeriod: true),
                      DayValue(day: d(2026, 9, 26), symptoms: [.headache]),
                      DayValue(day: d(2026, 10, 25), symptoms: [.headache, .dischargeNone])]
        let t = SymptomTally.make(values: values, periods: p, before: true, days: 5)
        // Vor der ersten Periode gab es noch keine Einträge: Basis 2 statt 3.
        XCTAssertEqual(t.base, 2)
        XCTAssertEqual(t.items, [SymptomTally.Item(symptom: .headache, count: 2)])
    }
}

/// Hervorhebung „Periode hat begonnen“, fruchtbares Fenster nie „vorbei“, Verwerfen.
final class DesignV31LogicTests: XCTestCase {
    private let cal = CycleMath.calendar

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }

    /// Zyklen 27 und 30 Tage → Beginn-Fenster 24.–27. Nov. (siehe testStartWindowFromShortestToLongestCycle).
    private var periods: [PeriodSpan] {
        [PeriodSpan(start: d(2026, 9, 1), length: 5), PeriodSpan(start: d(2026, 9, 28), length: 5),
         PeriodSpan(start: d(2026, 10, 28), length: 5)]
    }

    // MARK: „Periode hat begonnen“ nur ±3 Tage um das erwartete Beginn-Fenster

    func testPeriodStartEmphasisWindow() {
        let p = periods
        func emphasized(_ day: Date) -> Bool {
            PeriodStartEmphasis.isEmphasized(CycleMath.forecast(periods: p, today: day), today: day)
        }
        XCTAssertFalse(emphasized(d(2026, 11, 10)), "zwei Wochen vorher: ruhige Zeile")
        XCTAssertFalse(emphasized(d(2026, 11, 20)), "4 Tage vor dem Fenster")
        XCTAssertTrue(emphasized(d(2026, 11, 21)), "3 Tage vor dem Fenster")
        XCTAssertTrue(emphasized(d(2026, 11, 25)), "im Fenster")
        XCTAssertTrue(emphasized(d(2026, 11, 30)), "3 Tage nach dem Fenster")
        XCTAssertFalse(emphasized(d(2026, 12, 1)), "4 Tage nach dem Fenster")
    }

    func testPeriodStartNotEmphasizedDuringPeriod() {
        let p = [PeriodSpan(start: d(2026, 12, 12), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 13))
        XCTAssertFalse(PeriodStartEmphasis.isEmphasized(f, today: d(2026, 12, 13)))
    }

    func testPeriodStartNotEmphasizedWithoutForecast() {
        let f = CycleMath.forecast(periods: [], today: d(2026, 12, 13))
        XCTAssertFalse(PeriodStartEmphasis.isEmphasized(f, today: d(2026, 12, 13)))
    }

    // MARK: Fruchtbares Fenster: laufend oder nächstes, nie vergangen

    func testUpcomingFertileShiftsPastWindow() {
        let p = [PeriodSpan(start: d(2026, 12, 1), length: 5)]
        // Zyklus 28 → Eisprung 15. Dez., Fenster 10.–16. Dez., ohne eigene Zyklen drei Tage mehr auf jeder Seite, danach sechs.
        let during = CycleMath.forecast(periods: p, today: d(2026, 12, 12))
        XCTAssertEqual(CycleMath.upcomingFertile(during, today: d(2026, 12, 12))?.window, d(2026, 12, 7)...d(2026, 12, 19))
        let after = CycleMath.forecast(periods: p, today: d(2026, 12, 20))
        let next = CycleMath.upcomingFertile(after, today: d(2026, 12, 20))
        XCTAssertEqual(next?.window, d(2027, 1, 1)...d(2027, 1, 19))
        XCTAssertEqual(next?.ovulation, d(2027, 1, 12))
        XCTAssertGreaterThanOrEqual(next!.window.upperBound, d(2026, 12, 20))
    }


    // MARK: Verlauf: Lücke und laufender Zyklus

    func testCycleBarsScaleAndGap() {
        let rows = [CycleReport.Row(start: d(2026, 12, 1), cycleLength: nil, periodLength: 5, topSymptoms: []),
                    CycleReport.Row(start: d(2026, 10, 1), cycleLength: 61, periodLength: 4, topSymptoms: []),
                    CycleReport.Row(start: d(2026, 9, 3), cycleLength: 28, periodLength: 6, topSymptoms: [])]
        let bars = CycleBar.make(rows: rows, today: d(2026, 12, 10))
        XCTAssertEqual(bars.map(\.length), [10, 61, 28])
        XCTAssertTrue(bars[0].isRunning)
        XCTAssertFalse(bars[0].isGap, "laufender Zyklus ist nie eine Lücke")
        XCTAssertTrue(bars[1].isGap)
        XCTAssertFalse(bars[2].isGap)
    }

    /// Blindtest v22 (F3): Reiter und Seitentitel heißen auf Französisch gleich („Aujourd’hui“), wie in DE/IT/NL/PT.
    /// Polnisch bleibt bewusst kürzer im Reiter („Dziś“, Seite „Dzisiaj“) und ist hier nicht dabei.
    func testTodayTabMatchesPageTitle() {
        let key = AppLanguageChoice.storageKey
        let before = UserDefaults.standard.string(forKey: key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
        for code in ["de", "en", "fr", "es", "it", "pt", "nl"] {
            UserDefaults.standard.set(code, forKey: key)
            XCTAssertEqual(T("tab.today"), T("today.title"), code)
        }
    }

    /// Beet im Verlauf: ab null, gleiche Höhe je Tag. Ein doppelt so langer Zyklus steht doppelt so hoch, und auch eine
    /// lange Lücke sprengt die Seite nicht.
    func testBedScaleStartsAtZeroAndFitsThePage() {
        let usual = BedScale([28, 29, 30])
        XCTAssertEqual(usual.perDay, BedScale.usual)
        XCTAssertEqual(usual.height(0), 0)
        XCTAssertEqual(usual.height(28), usual.height(14) * 2, accuracy: 0.001)
        XCTAssertEqual(usual.tallest, 30 * BedScale.usual, accuracy: 0.001)
        XCTAssertEqual(BedScale([28, 61]).tallest, BedScale.maxHeight, accuracy: 0.001)
        XCTAssertGreaterThan(BedScale([]).perDay, 0)
        XCTAssertEqual(CycleBar.mean([28, 29, 30, 28, 29]) ?? 0, 28.8, accuracy: 0.0001)
        XCTAssertNil(CycleBar.mean([]))
    }

    /// Schrift mindestens 4,5:1, Zeichen mindestens 3:1, hell und dunkel. Die Marken-Koralle ist nie Schrift.
    func testContrastsOfThePalette() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let texts: [(String, Color, Color)] = [
                ("Knopf", Palette.onAction, Palette.action), ("Kern-Knopf", Palette.onCoreAccent, Palette.coreAccent),
                ("Text", Palette.ink, Palette.bg), ("Text auf Fläche", Palette.ink, Palette.soft),
                ("Nebentext", Palette.mute, Palette.bg), ("Nebentext auf Fläche", Palette.mute, Palette.soft),
                ("Auswahl", Palette.onInk, Palette.ink), ("Koralle-Text", Palette.coralText, Palette.bg),
                ("Koralle-Text auf Fläche", Palette.coralText, Palette.soft), ("fruchtbar", Palette.fertileText, Palette.bg)
            ]
            for (name, text, ground) in texts {
                XCTAssertGreaterThanOrEqual(contrast(text, ground, style), 4.5, "\(name) \(style.rawValue)")
            }
            let signs: [(String, Color, Color)] = [
                ("Blüte", Palette.coral, Palette.bg), ("Punkt", Palette.fertile, Palette.bg), ("Blume", Palette.passed, Palette.bg),
                ("Rand", Palette.action, Palette.bg), ("Blüte auf dem Band", Palette.action, Palette.band)
            ]
            for (name, sign, ground) in signs {
                XCTAssertGreaterThanOrEqual(contrast(sign, ground, style), 3, "\(name) \(style.rawValue)")
            }
        }
    }

    /// Kontrast nach WCAG zweier App-Farben in heller oder dunkler Darstellung.
    private func contrast(_ a: Color, _ b: Color, _ style: UIUserInterfaceStyle) -> Double {
        func lum(_ c: Color) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, bl: CGFloat = 0, al: CGFloat = 0
            _ = UIColor(c).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &bl, alpha: &al)
            func lin(_ v: CGFloat) -> Double {
                let x = Double(min(max(v, 0), 1))
                return x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(bl)
        }
        let x = lum(a), y = lum(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    /// Blindtest v19: Die Knopf-Koralle ist im Hellen die hellste, die weiße Schrift noch trägt (Leuchtdichte höchstens
    /// 0,183), und nicht mehr Rotstift-Karmin #C24036; die Blüten bleiben die Marken-Koralle #F2655A.
    func testButtonCoralIsLighterThanBefore() {
        func lum(_ c: Color) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            _ = UIColor(c).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)).getRed(&r, green: &g, blue: &b, alpha: &a)
            func lin(_ v: CGFloat) -> Double {
                let x = Double(v)
                return x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
        }
        let action = lum(Palette.action)
        XCTAssertGreaterThan(action, 0.175, "heller als #C24036 (0,154)")
        XCTAssertLessThanOrEqual(action, 0.1834, "weiße Schrift mindestens 4,5:1")
        XCTAssertEqual(lum(Palette.coral), lum(Color(.sRGB, red: 0xF2 / 255, green: 0x65 / 255, blue: 0x5A / 255)), accuracy: 0.0001)
    }

    /// Prüfung Zugang 2 (19.12.): Jeder Kern-Text, den Calendula setzt, kommt aus den App-Texten (8 Sprachen) und ist
    /// nicht leer. Fehlt ein Schlüssel in Localizable.strings, gäbe `T()` den Schlüssel selbst zurück („core.…“).
    func testCoreTextsComeFromAppStrings() {
        let texts = AppRecipe.coreTexts
        XCTAssertGreaterThanOrEqual(texts.count, 40)
        for (key, text) in texts {
            XCTAssertFalse(text.isEmpty, key)
            XCTAssertFalse(text.hasPrefix("core."), "fehlt in Localizable.strings: \(key)")
            XCTAssertFalse(text.hasPrefix("paywall.") && !text.contains(" "), "fehlt in Localizable.strings: \(key)")
        }
        XCTAssertEqual(texts["onboarding.counter"], T("core.onboarding.counter"))
        XCTAssertEqual(String(format: texts["onboarding.counter"] ?? "", 1, 5).contains("1"), true)
    }



    // MARK: Eintragen: Verwerfen nur bei echten Änderungen

    func testDraftChangesComparedToStored() {
        let day = d(2026, 12, 1)
        let stored = EntryDraft.from(nil, day: day)
        var draft = stored
        XCTAssertFalse(draft.hasChanges(comparedTo: stored))
        draft.toggle(Symptom.cramps)
        XCTAssertTrue(draft.hasChanges(comparedTo: stored))
        draft.toggle(Symptom.cramps)
        XCTAssertFalse(draft.hasChanges(comparedTo: stored))
        draft.note = "  "
        XCTAssertFalse(draft.hasChanges(comparedTo: stored), "nur Leerzeichen ist keine Änderung")
    }
}
