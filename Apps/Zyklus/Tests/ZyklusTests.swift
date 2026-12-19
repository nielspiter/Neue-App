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
        XCTAssertEqual(f.fertile, d(2026, 12, 12)...d(2026, 12, 18))
        XCTAssertEqual(f.phase, .follicular)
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
        // Periodenlänge kommt aus der eingetragenen Periode (5 Tage), nicht aus dem Fragebogen (4).
        let r = CycleMath.projected(periods: p, today: d(2026, 12, 2), usualCycle: 28, usualPeriod: 4, cycles: 2)
        XCTAssertTrue(r.period.contains(d(2026, 12, 29)))
        XCTAssertTrue(r.period.contains(d(2027, 1, 2)))
        XCTAssertFalse(r.period.contains(d(2027, 1, 3)))
        XCTAssertTrue(r.ovulation.contains(d(2026, 12, 15)))
        XCTAssertEqual(r.fertile.count, 14)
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

    /// Blindtest v6: Heute, Bogen und Kalender nennen dieselben Tage – Beginn = `nextStart`, genau Ø-Dauer lang,
    /// „in X Tagen“ zählt bis zu diesem Beginn (nicht bis zum Anfang der Spanne).
    func testNextPeriodIsOneSourceForAllScreens() {
        let p = [PeriodSpan(start: d(2026, 9, 1), length: 5), PeriodSpan(start: d(2026, 9, 28), length: 5),
                 PeriodSpan(start: d(2026, 10, 28), length: 5)]
        let today = d(2026, 11, 10)
        let f = CycleMath.forecast(periods: p, today: today)
        XCTAssertEqual(NextPeriod.days(f), d(2026, 11, 26)...d(2026, 11, 30))
        XCTAssertEqual(f.daysUntilNext(from: today), 16)
        let r = CycleMath.projected(periods: p, today: today, usualCycle: 28, usualPeriod: 5, cycles: 1)
        XCTAssertEqual(r.period.count, 5)
        XCTAssertEqual(r.period.min(), d(2026, 11, 26))
        let model = RulerModel.current(spans: p, forecast: f, showFertile: false)
        XCTAssertEqual(model?.next?.count, 5)
        XCTAssertEqual(NextPeriod.window(f), d(2026, 11, 24)...d(2026, 11, 27))
        // Blindtest v16: Heute nennt denselben frühesten Tag, den der Kalender als „früher möglich“ zeigt.
        XCTAssertEqual(NextPeriod.possibleEarly(f, today: today).min(), d(2026, 11, 24))
        let text = ForecastText(f, today: today, showFertile: false, conceive: false)
        let earliest = T("today.earliest", NoBreak.all(d(2026, 11, 24).dayMonth))
        // Blindtest v22: „Frühestens“ und „Dauer“ stehen als eigene Zeilen im Ausklapper, keine graue Zeile darunter.
        XCTAssertNil(text.detail)
        XCTAssertEqual(text.more.count, 2)
        XCTAssertEqual(text.more.first, earliest)
        // Blindtest v19: Datum und „Zahl Einheit“ ohne normales Leerzeichen dazwischen.
        XCTAssertFalse(text.more.joined(separator: "|").contains("5 "))
        XCTAssertFalse(text.more.joined().contains("·"), "keine Trennpunkte in den Zusatzzeilen")
        XCTAssertEqual(NextPeriod.dateText(f)?.contains(" "), false)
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

/// Design v3.1: Zykluslineal, Hervorhebung „Periode hat begonnen“, fruchtbares Fenster nie „vorbei“, Verwerfen.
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
        // Zyklus 28 → Eisprung 15. Dez., Fenster 10.–16. Dez.
        let during = CycleMath.forecast(periods: p, today: d(2026, 12, 12))
        XCTAssertEqual(CycleMath.upcomingFertile(during, today: d(2026, 12, 12))?.window, d(2026, 12, 10)...d(2026, 12, 16))
        let after = CycleMath.forecast(periods: p, today: d(2026, 12, 20))
        let next = CycleMath.upcomingFertile(after, today: d(2026, 12, 20))
        XCTAssertEqual(next?.window, d(2027, 1, 7)...d(2027, 1, 13))
        XCTAssertEqual(next?.ovulation, d(2027, 1, 12))
        XCTAssertGreaterThanOrEqual(next!.window.upperBound, d(2026, 12, 20))
    }

    // MARK: Zykluslineal

    func testRulerForCompletedCycle() {
        let p = periods
        let f = CycleMath.forecast(periods: p, today: d(2026, 11, 10))
        let r = RulerModel.containing(d(2026, 9, 10), spans: p, forecast: f, showFertile: true)
        XCTAssertEqual(r?.days, 27)
        XCTAssertEqual(r?.periodDays, 5)
        XCTAssertEqual(r?.marker, 10)
        XCTAssertEqual(r?.isCompleted, true)
        XCTAssertNil(r?.next, "abgeschlossene Zyklen zeigen keine Schätzung")
        XCTAssertNil(r?.fertile)
    }

    func testRulerForCurrentCycleUsesForecast() {
        let p = periods
        let today = d(2026, 11, 10)
        let f = CycleMath.forecast(periods: p, today: today)
        let r = RulerModel.current(spans: p, forecast: f, showFertile: true)
        XCTAssertEqual(r?.marker, 14)
        XCTAssertEqual(r?.isCompleted, false)
        XCTAssertEqual(r?.next?.lowerBound, 30, "erwarteter Beginn 26. Nov. = Tag 30")
        XCTAssertEqual(r?.ovulation, 16)
        XCTAssertNil(RulerModel.current(spans: p, forecast: f, showFertile: false)?.fertile)
        XCTAssertNil(RulerModel.containing(d(2026, 8, 1), spans: p, forecast: f, showFertile: true), "vor der ersten Periode")
    }

    // MARK: Verlauf: Balken auf gemeinsamer Skala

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
        // Achse: 28 Tage kürzester abgeschlossener Zyklus → Anfang 20; Ende höchstens 60.
        XCTAssertEqual(CycleBar.axis(bars), 20...60)
        XCTAssertEqual(CycleBar.axis(Array(bars.suffix(1))), 20...32)
    }

    /// Blindtest v7: 28, 29 und 30 Tage sind sichtbar verschieden (mindestens 5 % der Breite je Tag), der laufende
    /// Zyklus liegt auf derselben Achse, kurze Zyklen ziehen den Achsenanfang nach unten.
    func testCycleBarAxisSeparatesSimilarLengths() {
        let rows = [CycleReport.Row(start: d(2026, 11, 25), cycleLength: nil, periodLength: 5, topSymptoms: []),
                    CycleReport.Row(start: d(2026, 10, 27), cycleLength: 29, periodLength: 5, topSymptoms: []),
                    CycleReport.Row(start: d(2026, 9, 29), cycleLength: 28, periodLength: 5, topSymptoms: []),
                    CycleReport.Row(start: d(2026, 8, 30), cycleLength: 30, periodLength: 5, topSymptoms: [])]
        let bars = CycleBar.make(rows: rows, today: d(2026, 12, 18))
        XCTAssertEqual(bars[0].length, 24)
        let axis = CycleBar.axis(bars)
        XCTAssertEqual(axis, 20...33)
        let f28 = CycleBar.fraction(28, axis: axis), f29 = CycleBar.fraction(29, axis: axis), f30 = CycleBar.fraction(30, axis: axis)
        XCTAssertGreaterThan(f29 - f28, 0.05)
        XCTAssertGreaterThan(f30 - f29, 0.05)
        XCTAssertEqual(CycleBar.fraction(10, axis: axis), 0, "kürzer als der Achsenanfang")
        XCTAssertEqual(CycleBar.fraction(24, axis: axis), 4.0 / 13.0, accuracy: 0.0001, "laufender Zyklus auf derselben Achse")
        let short = [CycleBar(start: d(2026, 9, 1), length: 22, periodLength: 5, isRunning: false)]
        XCTAssertEqual(CycleBar.axis(short).lowerBound, 15)
    }

    /// Blindtest v9: Ø-Linie beim genauen Durchschnitt (28,8), der Punkt für 29 Tage mit seiner Mitte genau auf 29,
    /// also rechts der Linie; 28 links davon. Vorher endete der Punkt am Wert (Mitte 5 pt ≈ 0,3 Tage zu weit links).
    func testCycleBarDotSitsOnValueRightOfAverage() throws {
        let lengths = [28, 29, 30, 28, 29]
        let mean = try XCTUnwrap(CycleBar.mean(lengths))
        XCTAssertEqual(mean, 28.8, accuracy: 0.0001)
        XCTAssertNil(CycleBar.mean([]))
        let axis = 20...33, width = 200.0, inset = 5.0
        let avgX = CycleBar.position(mean, axis: axis, width: width, inset: inset)
        let x29 = CycleBar.position(29, axis: axis, width: width, inset: inset)
        let x28 = CycleBar.position(28, axis: axis, width: width, inset: inset)
        XCTAssertGreaterThan(x29, avgX, "29 liegt rechts der Ø-Linie 28,8")
        XCTAssertLessThan(x28, avgX)
        // Ein Tag = (200 − 10) ÷ 13 Punkte; 0,2 Tage Abstand zwischen 28,8 und 29.
        XCTAssertEqual(x29 - avgX, 0.2 * 190.0 / 13.0, accuracy: 0.0001)
        XCTAssertEqual(CycleBar.position(20, axis: axis, width: width, inset: inset), inset, "Achsenanfang")
        XCTAssertEqual(CycleBar.position(33, axis: axis, width: width, inset: inset), width - inset, "Achsenende: Punkt ganz sichtbar")
        XCTAssertEqual(CycleBar.position(40, axis: axis, width: width, inset: inset), width - inset, "außerhalb = Rand")
    }

    /// Blindtest v22 (F2): Die Hauptzeile zerfällt am Trennpunkt in genau zwei Teile (für die Darstellung in zwei Zeilen
    /// ohne Punkt, wenn sie nicht in eine Zeile passt); in keinem Teil bleibt ein „·“. 8 Sprachen.
    func testMainLineSplitsAtDotInAllLanguages() {
        let key = AppLanguageChoice.storageKey
        let before = UserDefaults.standard.string(forKey: key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
        let p = [PeriodSpan(start: d(2026, 9, 28), length: 5), PeriodSpan(start: d(2026, 10, 28), length: 5),
                 PeriodSpan(start: d(2026, 11, 26), length: 5)]
        let today = d(2026, 12, 19)
        let f = CycleMath.forecast(periods: p, today: today)
        for code in AppLanguageChoice.supported {
            UserDefaults.standard.set(code, forKey: key)
            let text = ForecastText(f, today: today, showFertile: false, conceive: false)
            let parts = NoBreak.parts(text.main)
            XCTAssertEqual(parts.count, 2, "\(code): \(text.main)")
            XCTAssertFalse(parts.joined().contains("·"), code)
            XCTAssertEqual(parts.last, NextPeriod.dateText(f), code)
            XCTAssertNil(text.detail, code)
        }
        XCTAssertEqual(NoBreak.parts("ohne Punkt"), ["ohne Punkt"])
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

    /// Blindtest v22 (Maßnahme 2): randlose Auswahlfelder. Schrift auf der ruhigen Fläche und auf der Koralle-Tönung
    /// mindestens 4,5:1, hell und dunkel; die Fläche hebt sich sichtbar vom Blatt ab, bleibt aber ruhig.
    func testBorderlessChipsKeepContrast() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(contrast(Palette.ink, Palette.chipFill, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.coralSelectText, Palette.coralSelect, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.fertileText, Palette.fertileSelect, style), 4.5)
            let edge = contrast(Palette.chipFill, Palette.surface, style)
            XCTAssertGreaterThan(edge, 1.05, "Fläche sichtbar")
            XCTAssertLessThan(edge, 1.5, "Fläche ruhig")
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

    /// Prüfung Zugang 2 (19.12.): Koralle-Familie (STILREGISTER). Knopf-Koralle mit weißer bzw. dunkler Schrift,
    /// Kern-Akzent als Knopf und als Text auf Weiß, Text-Koralle auf Karte, Grund und Tönung, Auswahlfeld – alles
    /// mindestens 4,5:1, hell und dunkel. Blindtest v19: Knopf-Koralle hell #D0473C (heller, weniger Rotstift), dunkel
    /// #F2655A mit dunkler Schrift; Akzent-Text auf dem Grund kommt aus `coralText` (System-`tint` in RootView), der
    /// Kern-Akzent steht auf dem Grund nur als Zeichen (mindestens 3:1).
    func testCoralContrastsAfterReviewZ2() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(contrast(Palette.action, Palette.onAction, style), 4.5, "Knopfschrift \(style.rawValue)")
            XCTAssertGreaterThanOrEqual(contrast(Palette.coreAccent, Palette.onCoreAccent, style), 4.5, "Kern-Knopfschrift")
            XCTAssertGreaterThanOrEqual(contrast(Palette.coralText, Palette.surface, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.coralText, Palette.bg, style), 4.5, "tint-Text auf dem Grund")
            XCTAssertGreaterThanOrEqual(contrast(Palette.coralText, Palette.coralTint, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.coralSelectText, Palette.coralSelect, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.mute, Palette.surface, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.mute, Palette.bg, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.ink, Palette.bg, style), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(Palette.coreAccent, Palette.surface, style), 4.5, "Kern schreibt Akzent-Text auf Karten")
            XCTAssertGreaterThanOrEqual(contrast(Palette.coreAccent, Palette.bg, style), 3.0, "Akzent-Zeichen auf dem Grund")
            // #F2F2F7 ist der helle Kern-Grund (.grouped); im Dunkelmodus ist der Kern-Grund dunkel, daher nur hell prüfen.
            if style == .light {
                XCTAssertGreaterThanOrEqual(contrast(Palette.coreAccent, Color(.sRGB, red: 0xF2 / 255, green: 0xF2 / 255,
                                                                               blue: 0xF7 / 255), style), 3.0,
                                            "Akzent-Zeichen auf dem Kern-Grund #F2F2F7")
            }
        }
    }

    /// Blindtest v19: Die Knopf-Koralle ist im Hellen die hellste, die weiße Schrift noch trägt (Leuchtdichte höchstens
    /// 0,183), und nicht mehr Rotstift-Karmin #C24036; App-Flächen (Periode, Bogen) bleiben die Marken-Koralle #F2655A.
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

    /// Blindtest v12: „Ø 29“ steht über der Ø-Linie und bleibt ganz in der Zeile.
    func testCycleAverageLabelStaysOverLineAndInside() {
        XCTAssertEqual(CycleBar.labelCenter(100, labelWidth: 30, width: 200), 100, "mittig über der Linie")
        XCTAssertEqual(CycleBar.labelCenter(5, labelWidth: 30, width: 200), 15, "am Anfang nach innen geschoben")
        XCTAssertEqual(CycleBar.labelCenter(198, labelWidth: 30, width: 200), 185, "am Ende nach innen geschoben")
        XCTAssertEqual(CycleBar.labelCenter(50, labelWidth: 300, width: 200), 100, "breiter als die Zeile: mittig")
    }

    /// Blindtest v13: Spanne 23.–25. Dez., erwartet 24. Dez. → die Spanne nennt alle drei Tage (Text auf Heute), die
    /// Punktlinie „möglicher Beginn“ im Kalender und in der Zeitleiste nur den 23. (vor dem gestreiften Balken); vergangene
    /// Tage nicht.
    func testPossibleEarlyStopsBeforeExpectedDay() {
        let p = [PeriodSpan(start: d(2026, 7, 4), length: 5), PeriodSpan(start: d(2026, 8, 1), length: 5),
                 PeriodSpan(start: d(2026, 8, 30), length: 5), PeriodSpan(start: d(2026, 9, 29), length: 5),
                 PeriodSpan(start: d(2026, 10, 27), length: 5), PeriodSpan(start: d(2026, 11, 25), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 18))
        XCTAssertEqual(f.nextStart, d(2026, 12, 24))
        XCTAssertEqual(NextPeriod.window(f), d(2026, 12, 23)...d(2026, 12, 25))
        XCTAssertEqual(NextPeriod.possibleStart(f, today: d(2026, 12, 18)), [d(2026, 12, 23), d(2026, 12, 24), d(2026, 12, 25)])
        XCTAssertEqual(NextPeriod.possibleStart(f, today: d(2026, 12, 24)), [d(2026, 12, 24), d(2026, 12, 25)], "der 23. ist vorbei")
        XCTAssertEqual(NextPeriod.possibleEarly(f, today: d(2026, 12, 18)), [d(2026, 12, 23)], "nur vor dem erwarteten Tag")
        XCTAssertEqual(NextPeriod.possibleEarly(f, today: d(2026, 12, 24)), [], "am erwarteten Tag nichts mehr davor")
        let inDecember: (Date) -> Bool = { CycleMath.calendar.isDate($0, equalTo: self.d(2026, 12, 1), toGranularity: .month) }
        let kinds = CalendarLegend.kinds(period: [d(2026, 11, 25)], possible: [d(2026, 12, 23)], forecast: [d(2026, 12, 24)],
                                         fertile: [], ovulation: [], entries: [], inMonth: inDecember)
        XCTAssertEqual(kinds, [.forecastEarly], "Blindtest v10: Periode des Vormonats ohne sichtbaren Tag steht nicht in der Legende; v15: früher möglich und Vorausberechnung als ein Eintrag")
        // Zeitleiste der Tageskarte: dieselben Tage wie im Raster (Tag 29 = 23. Dez.), Beginn am Tag 30 (24. Dez.).
        guard let model = RulerModel.current(spans: p, forecast: f, showFertile: false) else { return XCTFail("kein Modell") }
        XCTAssertEqual(model.possible, 29...29)
        XCTAssertEqual(model.next?.lowerBound, 30)
        // Bogen auf Heute: kein eigenes Zeichen für die Spanne; Tag 30 (erwartet) liegt genau am runden Ende.
        let arc = ArcDays.make(model: model, forecast: f)
        XCTAssertTrue(arc.endCap)
        XCTAssertEqual(arc.startFraction(30), 1, accuracy: 0.0001)
        XCTAssertEqual(arc.startFraction(29), 28.0 / 29.0, accuracy: 0.0001)
    }

    /// Blindtest v10: Intimes (Ausfluss, Lust) steht auf Heute nur als Anzahl, Blutung, Stimmung und Körper offen.
    func testEntrySummaryHidesIntimateDetails() {
        let s = EntrySummary.make(flow: .medium, isPeriod: true, symptoms: [.irritable, .cravings, .eggWhite, .libidoHigh],
                                  temperature: 36.5, note: " ", declined: 1)
        XCTAssertEqual(s.shown.count, 3, "Blutung, gereizt, Heißhunger")
        XCTAssertEqual(s.hidden, 4, "Ausfluss, Lust, Temperatur, ein „nein“; leere Notiz zählt nicht")
        let onlyPrivate = EntrySummary.make(flow: nil, isPeriod: false, symptoms: [.sexProtected], temperature: nil, note: "")
        XCTAssertTrue(onlyPrivate.shown.isEmpty)
        XCTAssertEqual(onlyPrivate.hidden, 1)
        XCTAssertEqual(Flow.allCases.map(\.level), [1, 2, 3, 4])
    }

    /// Blindtest v21 (F3, NL „Menstruatie over 6 dagen ·“ / „ca. 25 dec“): Vor jedem Trennpunkt „·“ steht ein geschütztes
    /// Leerzeichen, nie ein normales – in allen acht Sprachen, in Texten aus `T()` und in zusammengesetzten Zeilen.
    func testDotSeparatorNeverEndsALine() {
        XCTAssertEqual(NoBreak.dots("a · b · c"), "a\u{00A0}· b\u{00A0}· c")
        XCTAssertEqual(NoBreak.dot, "\u{00A0}· ")
        let key = AppLanguageChoice.storageKey
        let before = UserDefaults.standard.string(forKey: key)
        defer {
            if let before { UserDefaults.standard.set(before, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
        let p = [PeriodSpan(start: d(2026, 9, 28), length: 5), PeriodSpan(start: d(2026, 10, 28), length: 5),
                 PeriodSpan(start: d(2026, 11, 26), length: 5)]
        let today = d(2026, 12, 19)
        let f = CycleMath.forecast(periods: p, today: today)
        for code in AppLanguageChoice.supported {
            UserDefaults.standard.set(code, forKey: key)
            let text = ForecastText(f, today: today, showFertile: true, conceive: true)
            let summary = EntrySummary.make(flow: .medium, isPeriod: true, symptoms: [.irritable, .cravings, .eggWhite],
                                            temperature: nil, note: "").text
            let lines = [text.main, text.detail ?? "", text.fertile ?? "", summary, T("cal.legend.note"),
                         T("cal.legend.fertileOvulation"), T("note.estimate"), T("today.next", "x", "y")]
            for line in lines {
                XCTAssertFalse(line.contains(" ·"), "\(code): normales Leerzeichen vor „·“ in „\(line)“")
            }
            XCTAssertTrue(T("cal.legend.note").contains("\u{00A0}·"), code)
        }
    }

    // MARK: Heute: Bogen = genau ein Zyklus

    /// Blindtest v7: Tag 24 von ca. 29 steht bei 24/29 des Bogens (vorher bei 69 %, weil der Bogen bis zum Ende der
    /// nächsten Periode reichte); die nächste Periode ist das runde Ende.
    func testArcPlacesTodayAtDayOverCycleLength() {
        let p = [PeriodSpan(start: d(2026, 7, 4), length: 5), PeriodSpan(start: d(2026, 8, 1), length: 5),
                 PeriodSpan(start: d(2026, 8, 30), length: 5), PeriodSpan(start: d(2026, 9, 29), length: 5),
                 PeriodSpan(start: d(2026, 10, 27), length: 5), PeriodSpan(start: d(2026, 11, 25), length: 5)]
        let today = d(2026, 12, 18)
        let f = CycleMath.forecast(periods: p, today: today)
        guard let model = RulerModel.current(spans: p, forecast: f, showFertile: true) else { return XCTFail("kein Modell") }
        let arc = ArcDays.make(model: model, forecast: f)
        XCTAssertEqual(arc.today, 24)
        XCTAssertEqual(arc.days, f.cycleLength)
        XCTAssertEqual(arc.todayFraction, Double(24) / Double(f.cycleLength), accuracy: 0.0001)
        XCTAssertTrue(arc.endCap)
        XCTAssertLessThanOrEqual(arc.fertile?.upperBound ?? 0, arc.days)
        XCTAssertEqual(arc.days, 29, "die Spanne verlängert den Bogen nicht: heute bleibt bei 24/29")
    }

    /// Blindtest v13: Am erwarteten Tag gibt es keinen „möglichen früheren Beginn“ mehr in der Zeitleiste.
    func testRulerPossibleEmptyOnExpectedDay() {
        let p = [PeriodSpan(start: d(2026, 7, 4), length: 5), PeriodSpan(start: d(2026, 8, 1), length: 5),
                 PeriodSpan(start: d(2026, 8, 30), length: 5), PeriodSpan(start: d(2026, 9, 29), length: 5),
                 PeriodSpan(start: d(2026, 10, 27), length: 5), PeriodSpan(start: d(2026, 11, 25), length: 5)]
        let f = CycleMath.forecast(periods: p, today: d(2026, 12, 24))
        guard let model = RulerModel.current(spans: p, forecast: f, showFertile: false) else { return XCTFail("kein Modell") }
        XCTAssertNil(model.possible)
        XCTAssertEqual(model.next?.lowerBound, 30)
    }

    func testArcGrowsWhenLate() {
        let p = [PeriodSpan(start: d(2026, 10, 1), length: 5)]
        let today = d(2026, 11, 5)
        let f = CycleMath.forecast(periods: p, today: today, usualCycle: 28, usualPeriod: 5)
        guard let model = RulerModel.current(spans: p, forecast: f, showFertile: false) else { return XCTFail("kein Modell") }
        let arc = ArcDays.make(model: model, forecast: f)
        XCTAssertEqual(arc.today, 36)
        XCTAssertEqual(arc.days, 36, "verspätet: Bogen reicht bis heute")
        XCTAssertNil(arc.fertile)
    }

    // MARK: Kalender: Legende nur mit dem, was im Monat vorkommt

    func testCalendarLegendOnlyListsKindsInMonth() {
        let inDecember: (Date) -> Bool = { CycleMath.calendar.isDate($0, equalTo: self.d(2026, 12, 1), toGranularity: .month) }
        let kinds = CalendarLegend.kinds(period: [d(2026, 11, 25), d(2026, 11, 29)], forecast: [d(2026, 12, 24)],
                                         fertile: [d(2026, 12, 5), d(2027, 1, 3)], ovulation: [d(2026, 12, 10)],
                                         entries: [], inMonth: inDecember)
        XCTAssertEqual(kinds, [.forecast, .fertileOvulation], "Blindtest v15: fruchtbar und Eisprung als ein Eintrag")
        XCTAssertTrue(CalendarLegend.kinds(period: [], forecast: [], fertile: [d(2027, 1, 3)], ovulation: [], entries: [],
                                           inMonth: inDecember).isEmpty)
    }

    /// Blindtest v15: Die Periode vom 26. bis 30. Nov. ist im Dezember-Raster am 30. Nov. (Nachbarmonat) zu sehen, also
    /// steht sie in der Legende; das fruchtbare Fenster ab 3. Jan. bleibt draußen.
    func testCalendarLegendCountsLoggedPeriodOnVisibleNeighbourDays() {
        let inDecember: (Date) -> Bool = { CycleMath.calendar.isDate($0, equalTo: self.d(2026, 12, 1), toGranularity: .month) }
        let gridStart = d(2026, 11, 30), gridEnd = d(2027, 1, 3)
        let period: Set<Date> = Set((26...30).map { d(2026, 11, $0) })
        let kinds = CalendarLegend.kinds(period: period, forecast: [d(2026, 12, 25)], fertile: [d(2027, 1, 3)],
                                         ovulation: [], entries: [d(2026, 12, 18)], inMonth: inDecember,
                                         inGrid: { $0 >= gridStart && $0 <= gridEnd })
        XCTAssertEqual(kinds, [.period, .forecast, .entry])
    }

    /// Blindtest v15, Regel Nachbarmonat: Eingetragenes überall sichtbar (gedimmt), Vorausberechnetes nur im Monat.
    func testNeighbourMonthShowsLoggedButNoEstimates() {
        XCTAssertTrue(CalendarBands.visible(.logged, inMonth: false, editing: false), "30. Nov.: Periode sichtbar")
        XCTAssertFalse(CalendarBands.visible(.estimate, inMonth: false, editing: false), "3. Jan.: kein Blau")
        XCTAssertTrue(CalendarBands.visible(.estimate, inMonth: true, editing: false))
        XCTAssertTrue(CalendarBands.visible(.estimate, inMonth: false, editing: true))
    }

    /// Blindtest v15: Fruchtbar 6.–12. Dez. 2026 (So.–Sa.). Der 7. (Montag, Spalte 0) verbindet nicht zum 6. in der Zeile
    /// darüber – das Band beginnt unter der 7 mit runder Kappe, nicht links am Rand; der 6. (Sonntag) endet rund.
    func testBandsNeverJoinAcrossWeekRows() {
        let fertile: Set<Date> = Set((6...12).map { d(2026, 12, $0) })
        func column(_ day: Date) -> Int { (CycleMath.calendar.component(.weekday, from: day) + 5) % 7 }
        let sixth = d(2026, 12, 6), seventh = d(2026, 12, 7), twelfth = d(2026, 12, 12)
        XCTAssertEqual(column(sixth), 6)
        XCTAssertEqual(column(seventh), 0)
        XCTAssertFalse(CalendarBands.joinsAfter(column: column(sixth), nextMarked: fertile.contains(seventh)))
        XCTAssertFalse(CalendarBands.joinsBefore(column: column(seventh), previousMarked: fertile.contains(sixth)))
        XCTAssertTrue(CalendarBands.joinsAfter(column: column(seventh), nextMarked: fertile.contains(d(2026, 12, 8))))
        XCTAssertFalse(CalendarBands.joinsAfter(column: column(twelfth), nextMarked: fertile.contains(d(2026, 12, 13))))
        XCTAssertTrue(CalendarBands.joinsBefore(column: column(twelfth), previousMarked: fertile.contains(d(2026, 12, 11))))
        // Erster markierter Tag mitten in der Woche: kein Anschluss nach links.
        XCTAssertFalse(CalendarBands.joinsBefore(column: 3, previousMarked: false))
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
