import SwiftData
import XCTest
@testable import Zyklus

/// Mängel der Nachprüfung vom 28.12., soweit sie das Tagebuch betreffen. Datenbank nur im Speicher.
@MainActor
final class NachpruefungTagebuchTests: XCTestCase {
    private var container: ModelContainer?
    private var endedBefore: [String]?
    private var unknownBefore: [String]?
    private var knownBefore: [String]?

    override func setUp() async throws {
        endedBefore = UserDefaults.standard.stringArray(forKey: "endedPeriods")
        unknownBefore = UserDefaults.standard.stringArray(forKey: "unknownLengthPeriods")
        UserDefaults.standard.removeObject(forKey: "unknownLengthPeriods")
        UserDefaults.standard.removeObject(forKey: "endedPeriods")
        UserDefaults.standard.removeObject(forKey: "askEndPeriods")
        knownBefore = UserDefaults.standard.stringArray(forKey: "knownEndPeriods")
        UserDefaults.standard.removeObject(forKey: "knownEndPeriods")
        container = try ModelContainer(for: DayLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        Diary.saver = { try $0.save() }
        container = nil
        if let endedBefore {
            UserDefaults.standard.set(endedBefore, forKey: "endedPeriods")
        } else {
            UserDefaults.standard.removeObject(forKey: "endedPeriods")
        }
        if let knownBefore {
            UserDefaults.standard.set(knownBefore, forKey: "knownEndPeriods")
        } else {
            UserDefaults.standard.removeObject(forKey: "knownEndPeriods")
        }
        if let unknownBefore {
            UserDefaults.standard.set(unknownBefore, forKey: "unknownLengthPeriods")
        } else {
            UserDefaults.standard.removeObject(forKey: "unknownLengthPeriods")
        }
    }

    private func makeContext() throws -> ModelContext {
        ModelContext(try XCTUnwrap(container))
    }

    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    private func periodDays(_ context: ModelContext) -> [Date] {
        Diary.all(context).filter(\.isPeriod).map(\.day)
    }

    private func enter(_ flow: Flow?, on day: Date, today: Date, no: Bool = false, _ context: ModelContext) {
        var draft = EntryDraft.from(Diary.log(for: day, in: context), day: day)
        draft.flow = flow
        draft.declined = no ? [.flow] : []
        Diary.save(draft, on: day, today: today, in: context)
    }

    private func suggested(_ context: ModelContext, today: Date, usual: Int = 5) -> [Date] {
        Diary.suggestedDays(Diary.all(context), today: today, usualPeriod: usual)
    }

    // MARK: N1

    /// Das Öffnen der App trägt nichts ein, auch nicht bei einer laufenden Periode.
    func testOpeningTheAppLogsNothing() throws {
        let context = try makeContext()
        let store = CycleStore()
        let start = CycleMath.add(-3, to: .now)
        Diary.startPeriod(on: start, in: context)
        store.refreshDay(in: context)
        XCTAssertEqual(periodDays(context), [start])
    }

    /// Ablauf A: drei Tage nachgetragen, die Periode war kürzer als üblich.
    func testBackfilledPeriodStaysAsEntered() throws {
        let context = try makeContext()
        enter(.medium, on: d(12, 10), today: d(12, 20), context)
        enter(.medium, on: d(12, 11), today: d(12, 20), context)
        enter(.light, on: d(12, 12), today: d(12, 20), context)
        Diary.continueOpenPeriod(today: d(12, 20), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context), [d(12, 10), d(12, 11), d(12, 12)])
        XCTAssertEqual(suggested(context, today: d(12, 20)), [])
    }

    /// Ablauf B: Aus einer Zwischenblutung werden keine fünf Tage Periode.
    func testSingleBleedingStaysOneDay() throws {
        let context = try makeContext()
        enter(.light, on: d(12, 13), today: d(12, 17), context)
        Diary.continueOpenPeriod(today: d(12, 17), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context), [d(12, 13)])
    }

    /// Ablauf C: Der Ende-Vermerk zieht mit, wenn sich der erste Tag verschiebt, nach vorn und nach hinten.
    func testEndMovesWithTheFirstDay() throws {
        let context = try makeContext()
        Diary.logFirstPeriod(start: d(12, 1), usualPeriod: 5, today: d(12, 20), in: context)
        enter(nil, on: d(12, 1), today: d(12, 20), no: true, context)
        Diary.continueOpenPeriod(today: d(12, 20), usualPeriod: 5, in: context)
        XCTAssertEqual(periodDays(context), (2...5).map { d(12, $0) })
        XCTAssertTrue(Diary.endedFlag(d(12, 2)))
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
        enter(.light, on: d(12, 1), today: d(12, 20), context)
        enter(.light, on: d(11, 30), today: d(12, 20), context)
        Diary.continueOpenPeriod(today: d(12, 20), usualPeriod: 9, in: context)
        XCTAssertEqual(periodDays(context), [d(11, 30)] + (1...5).map { d(12, $0) })
    }

    /// Die App fragt nur. Erst die Bestätigung trägt ein, „Nein“ beendet die Frage.
    func testOpenPeriodIsOnlySuggested() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 10), in: context)
        XCTAssertEqual(suggested(context, today: d(12, 10)), [])
        XCTAssertEqual(suggested(context, today: d(12, 12)), [d(12, 11), d(12, 12)])
        XCTAssertEqual(periodDays(context), [d(12, 10)], "fragen trägt nichts ein")
        Diary.confirm([d(12, 11), d(12, 12)], in: context)
        XCTAssertEqual(periodDays(context), [d(12, 10), d(12, 11), d(12, 12)])
        XCTAssertEqual(suggested(context, today: d(12, 13)), [d(12, 13)])
        Diary.endPeriod(startedOn: d(12, 10))
        XCTAssertEqual(suggested(context, today: d(12, 13)), [])
    }

    /// Eigene Perioden zählen mehr als die Angabe aus dem Fragebogen.
    func testSuggestionUsesTheOwnLength() throws {
        let context = try makeContext()
        for day in 1...3 { enter(.medium, on: d(11, day), today: d(11, 20), context) }
        // Seit M3 zählt nur eine Dauer mit genanntem Ende.
        Diary.endPeriod(startedOn: d(11, 1))
        Diary.startPeriod(on: d(12, 1), in: context)
        XCTAssertEqual(suggested(context, today: d(12, 6)), [d(12, 2), d(12, 3)])
    }

    /// Ist nur der Beginn eingetragen, erfindet auch der Bericht keine Dauer.
    func testOnlyTheStartIsNoLength() throws {
        let context = try makeContext()
        for m in [10, 11, 12] { Diary.startPeriod(on: d(m, 1), in: context) }
        let facts = CycleFacts(ended: Diary.endedStarts)
        let content = CycleReport.content(logs: Diary.all(context).map(\.value), limit: nil, facts: facts)
        XCTAssertEqual(content.lines.map(\.period), ["–", "–", "–"])
        XCTAssertTrue(content.notes.contains(T("report.onlyStart")))
        let f = CycleMath.forecast(periods: Diary.periodSpans(Diary.all(context)), today: d(12, 9), usualPeriod: 5)
        XCTAssertEqual(f.periodLength, 5, "der Durchschnitt fällt nicht auf einen Tag")
    }

    /// „Rückgängig“ nach „Periode beendet“ bringt genau die Tage zurück, samt Stärke.
    func testUndoOfTheEndRestoresExactlyWhatWasRemoved() throws {
        let context = try makeContext()
        for day in 1...3 { enter(day == 3 ? .heavy : .light, on: d(12, day), today: d(12, 3), context) }
        let undo = Diary.finishPeriod(PeriodSpan(start: d(12, 1), length: 3), lastDay: d(12, 2), in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2)])
        Diary.undoFinish(undo, in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2), d(12, 3)])
        XCTAssertEqual(Diary.log(for: d(12, 3), in: context)?.flow, .heavy)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
    }

    /// Periode beendet, danach für heute „keine Blutung“ eingetragen, dann „Rückgängig“: Der Tag ist wieder ein Periodentag und
    /// trägt nicht zugleich „keine Blutung“. Andere Antworten bleiben.
    func testUndoOfTheEndTakesBackNoBleeding() throws {
        let context = try makeContext()
        for day in 1...3 { enter(.light, on: d(12, day), today: d(12, 3), context) }
        let undo = Diary.finishPeriod(PeriodSpan(start: d(12, 1), length: 3), lastDay: d(12, 2), in: context)
        var draft = EntryDraft.from(Diary.log(for: d(12, 3), in: context), day: d(12, 3))
        draft.declined = [.flow, .group(.mood)]
        Diary.save(draft, on: d(12, 3), today: d(12, 3), in: context)
        XCTAssertTrue(Diary.endedFlag(d(12, 1)), "„Rückgängig“ steht noch da")
        Diary.undoFinish(undo, in: context)
        let log = try XCTUnwrap(Diary.log(for: d(12, 3), in: context))
        XCTAssertTrue(log.isPeriod)
        XCTAssertEqual(log.flow, .light)
        XCTAssertEqual(log.declined, [.group(.mood)])
    }

    /// Beispieldaten der Bildschirmfotos: Jeder neue Fall zeigt den Stand, für den er da ist.
    func testDemoCasesOfTheNewPages() {
        let today = d(12, 25)
        func forecast(_ example: DemoData.Case) -> Forecast {
            CycleMath.forecast(periods: Diary.periodSpans(DemoData.samples(example, today: today)), today: today)
        }
        XCTAssertEqual(Diary.suggestedDays(DemoData.samples(.open, today: today), today: today, usualPeriod: 5), [d(12, 24), d(12, 25)])
        XCTAssertEqual(forecast(.wide).fertile.map(CycleMath.isWide), true)
        XCTAssertEqual(forecast(.wide).fertile?.contains(today), true)
        XCTAssertEqual(forecast(.gap).missing?.length, 57)
        XCTAssertTrue(forecast(.pregnancy).awaitsPeriod)
        for example in [DemoData.Case.usual, .conceive, .late] { XCTAssertNil(forecast(example).missing) }
    }

    // MARK: Lauf 2, M2: Eine Dauer steht nur im Bericht, wenn die Person sie eingetragen oder bestätigt hat

    /// Spalte „Periode“ im Bericht, neueste zuerst.
    private func lengths(_ context: ModelContext) -> [String] {
        let facts = Diary.endFacts
        return CycleReport.content(logs: Diary.all(context).map(\.value), limit: nil, facts: facts).lines.map(\.period)
    }

    private func period(_ context: ModelContext) throws -> PeriodSpan {
        try XCTUnwrap(Diary.periodSpans(Diary.all(context)).last)
    }

    /// Ablauf A: viermal nur „begonnen“, dann im Kalender eine alte Periode nachgetragen.
    func testCalendarEndsOnlyWhatWasChanged() throws {
        let context = try makeContext()
        for m in 8...11 { Diary.startPeriod(on: d(m, 1), in: context) }
        XCTAssertEqual(lengths(context), ["–", "–", "–", "–"])
        Diary.saveCalendar(Set(periodDays(context) + [d(7, 3), d(7, 4), d(7, 5)]), areAllDays: true, today: d(11, 20), in: context)
        XCTAssertEqual(lengths(context), ["–", "–", "–", "–", "3"])
        Diary.startPeriod(on: d(11, 30), in: context)
        XCTAssertEqual(suggested(context, today: d(12, 2)), [d(12, 1), d(12, 2)], "bei der nächsten Periode fragt die App weiter")
        // Ein einzelner nachgetragener Tag ist vorbei, seine Dauer hat niemand genannt.
        Diary.saveCalendar(Set(periodDays(context) + [d(6, 2)]), areAllDays: false, today: d(12, 2), in: context)
        XCTAssertEqual(lengths(context).last, "–")
        XCTAssertTrue(Diary.endedFlag(d(6, 2)))
        // Bewusst auf einen Tag gekürzt: Das ist eine Angabe.
        Diary.saveCalendar(Set(periodDays(context)).subtracting([d(7, 4), d(7, 5)]), areAllDays: true, today: d(12, 2), in: context)
        XCTAssertEqual(Array(lengths(context).suffix(2)), ["1", "–"])
    }

    /// Ablauf C: am zweiten Tag, vor der Antwort, etwas Altes geändert.
    func testCalendarKeepsTheRunningPeriod() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.saveCalendar([d(12, 1), d(11, 2), d(11, 3)], areAllDays: true, today: d(12, 2), in: context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
        XCTAssertTrue(Diary.endedFlag(d(11, 2)))
        XCTAssertEqual(suggested(context, today: d(12, 2)), [d(12, 2)])
        // Im Kalender bis heute ergänzt und wieder gekürzt.
        Diary.saveCalendar([d(12, 1), d(12, 2), d(12, 3)], areAllDays: false, today: d(12, 3), in: context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
        Diary.saveCalendar([d(12, 1), d(12, 2)], areAllDays: false, today: d(12, 3), in: context)
        XCTAssertTrue(Diary.endedFlag(d(12, 1)), "heute abgewählt: Sie ist vorbei")
    }

    /// Ablauf B: Beginn am 1., geöffnet am 5., gedauert bis zum 3.
    func testNoAsksForTheLastDay() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        let asked = suggested(context, today: d(12, 5))
        XCTAssertEqual(asked, (2...5).map { d(12, $0) })
        XCTAssertEqual(Diary.lastDayChoices(try period(context), asked: asked), (1...4).map { d(12, $0) })
        Diary.closeOpenPeriod(try period(context), asked: asked, lastDay: d(12, 3), in: context)
        XCTAssertEqual(periodDays(context), [d(12, 1), d(12, 2), d(12, 3)])
        XCTAssertEqual(lengths(context), ["3"])
        XCTAssertEqual(suggested(context, today: d(12, 5)), [])
    }

    func testLastDayUnknownOrFirstDay() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        let asked = suggested(context, today: d(12, 5))
        Diary.closeOpenPeriod(try period(context), asked: asked, lastDay: nil, in: context)
        XCTAssertEqual(lengths(context), ["–"])
        XCTAssertEqual(suggested(context, today: d(12, 5)), [], "nicht noch einmal fragen")
        Diary.closeOpenPeriod(try period(context), asked: asked, lastDay: d(12, 1), in: context)
        XCTAssertEqual(lengths(context), ["1"])
    }

    /// Schon entstandene „1 Tag“ bleiben, bis die Person sie ändert, in beide Richtungen.
    func testOldOneDayCanBeChanged() throws {
        let context = try makeContext()
        for m in [10, 11] { Diary.startPeriod(on: d(m, 1), in: context) }
        // So hat die Fassung davor beendet.
        UserDefaults.standard.set(["2026-10-1", "2026-11-1"], forKey: "endedPeriods")
        XCTAssertEqual(lengths(context), ["1 °", "1 °"], "nichts ändert sich still, aber mit Hinweis")
        Diary.setEnd(.unknown, startedOn: d(11, 1))
        XCTAssertEqual(lengths(context), ["–", "1 °"])
        Diary.setEnd(.known, startedOn: d(11, 1))
        XCTAssertEqual(lengths(context), ["1", "1 °"])
        Diary.saveCalendar([d(10, 1), d(11, 1), d(11, 2), d(11, 3)], areAllDays: true, today: d(11, 20), in: context)
        XCTAssertEqual(lengths(context), ["3", "1 °"])
        Diary.deleteAll(in: context)
        XCTAssertTrue(Diary.endFacts.unknownLength.isEmpty)
    }

    /// Eine Sicherung ohne Angabe zum Ende: Die Dauer bleibt unbekannt, und Eigenes bleibt unberührt.
    func testImportWithoutEndsKeepsTheLengthUnknown() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.importDays([DayValue(day: d(10, 1), isPeriod: true)] + (1...3).map { DayValue(day: d(11, $0), isPeriod: true) },
                         today: d(12, 2), in: context)
        XCTAssertEqual(lengths(context), ["–", "–", "–"])
        XCTAssertTrue(Diary.endedFlag(d(10, 1)))
        XCTAssertFalse(Diary.endedFlag(d(12, 1)), "die laufende bleibt offen")
    }

    // MARK: Lauf 3, M3: Bekannt ist eine Dauer nur mit bekanntem Ende

    private func forecastLength(_ context: ModelContext, today: Date) -> Int {
        CycleMath.forecast(periods: Diary.periodSpans(Diary.all(context)), today: today, usualPeriod: 5).periodLength
    }

    /// Durchschnitt der Dauer im Bericht.
    private func average(_ context: ModelContext) -> String {
        CycleReport.content(logs: Diary.all(context).map(\.value), limit: nil, facts: Diary.endFacts).figures[1].value
    }

    /// Ablauf A des Prüfers: Beginn am 1., Ja am 2., am 5. „Weiß ich nicht“.
    func testTwoLoggedDaysAreNoLength() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(11, 1), in: context)
        Diary.confirm(suggested(context, today: d(11, 2)), in: context)
        let asked = suggested(context, today: d(11, 5))
        XCTAssertEqual(asked, [d(11, 3), d(11, 4), d(11, 5)])
        Diary.closeOpenPeriod(try period(context), asked: asked, lastDay: nil, in: context)
        XCTAssertEqual(periodDays(context), [d(11, 1), d(11, 2)])
        XCTAssertEqual(lengths(context), ["–"])
        XCTAssertEqual(average(context), "–")
        XCTAssertEqual(suggested(context, today: d(11, 6)), [], "die Antwort gilt")
        Diary.startPeriod(on: d(11, 29), in: context)
        XCTAssertEqual(suggested(context, today: d(12, 3)), (30...30).map { d(11, $0) } + (1...3).map { d(12, $0) }, "am 5. Tag fragt sie wieder")
        // Nachträglich genannt: Dann ist sie bekannt.
        Diary.setEnd(.known, startedOn: d(11, 1))
        XCTAssertEqual(lengths(context), ["–", "2"])
    }

    /// Ablauf B und C: Die Frage bleibt fünf Monate lang unbeantwortet, gleich bei der ersten Periode.
    func testUnansweredQuestionIsNoLength() throws {
        let context = try makeContext()
        for m in 7...11 {
            Diary.startPeriod(on: d(m, 1), in: context)
            Diary.confirm(suggested(context, today: d(m, 2)), in: context)
            XCTAssertEqual(suggested(context, today: d(m, 5)), [d(m, 3), d(m, 4), d(m, 5)], "Monat \(m)")
        }
        XCTAssertEqual(lengths(context), ["–", "–", "–", "–", "–"])
        XCTAssertEqual(average(context), "–")
        XCTAssertEqual(forecastLength(context, today: d(11, 20)), 5)
    }

    /// Vier bekannte von fünf Tagen, dann eine unbeantwortete: Der Durchschnitt bleibt bei fünf.
    func testUnknownLengthKeepsTheAverage() throws {
        let context = try makeContext()
        for m in 7...10 {
            for day in 1...5 { enter(.medium, on: d(m, day), today: d(m, day), context) }
            Diary.finishPeriod(try period(context), lastDay: d(m, 5), in: context)
        }
        Diary.startPeriod(on: d(11, 1), in: context)
        Diary.confirm([d(11, 2)], in: context)
        Diary.startPeriod(on: d(12, 1), in: context)
        XCTAssertEqual(lengths(context), ["–", "–", "5", "5", "5", "5"])
        XCTAssertEqual(average(context), T("report.days", (5.0).oneDecimal))
        XCTAssertEqual(forecastLength(context, today: d(12, 20)), 5)
    }

    /// Wer jeden Tag bestätigt, wird auch nach der üblichen Dauer gefragt; das „Nein“ am Folgetag nennt das Ende.
    func testAsksOneDayBeyondTheUsualLength() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        for day in 2...5 { Diary.confirm(suggested(context, today: d(12, day)), in: context) }
        XCTAssertEqual(lengths(context), ["–"])
        let asked = suggested(context, today: d(12, 6))
        XCTAssertEqual(asked, [d(12, 6)])
        Diary.closeOpenPeriod(try period(context), asked: asked, lastDay: d(12, 5), in: context)
        XCTAssertEqual(lengths(context), ["5"])
        XCTAssertEqual(suggested(context, today: d(12, 7)), [])
    }

    /// „Keine Blutung“ am Folgetag nennt das Ende auch; einzeln eingetragene Tage allein nicht.
    func testNextDayWithoutBleedingEndsThePeriod() throws {
        let context = try makeContext()
        for day in 1...3 { enter(.medium, on: d(11, day), today: d(11, 20), context) }
        XCTAssertEqual(lengths(context), ["–"])
        enter(nil, on: d(11, 4), today: d(11, 20), no: true, context)
        XCTAssertEqual(lengths(context), ["3"])
    }

    /// Der erste Start füllt übliche Tage auf: Das Ende ist angenommen, nicht genannt.
    func testFilledDaysAreNoKnownLength() throws {
        let context = try makeContext()
        Diary.logFirstPeriod(start: d(12, 1), usualPeriod: 4, today: d(12, 20), in: context)
        XCTAssertEqual(periodDays(context).count, 4)
        XCTAssertEqual(lengths(context), ["–"])
    }

    /// Vermerke älterer Fassungen gelten weiter und tragen einen Hinweis; ohne Vermerk ist die Dauer nicht bekannt.
    func testOldEndsCarryAHint() throws {
        let context = try makeContext()
        for m in [9, 10] { for day in 1...2 { context.insert(DayLog(day: d(m, day), isPeriod: true, flow: .light)) } }
        UserDefaults.standard.set(["2026-10-1"], forKey: "endedPeriods")
        let content = CycleReport.content(logs: Diary.all(context).map(\.value), limit: nil, facts: Diary.endFacts)
        XCTAssertEqual(content.lines.map(\.period), ["2 °", "–"])
        XCTAssertTrue(content.notes.contains(T("report.oldEnd")))
        XCTAssertEqual(periodDays(context).count, 4, "kein Eintrag geht verloren")
    }

    /// Sichern und Einlesen: bekannte Enden bleiben bekannt, die übrigen unbekannt.
    func testBackupKeepsKnownEnds() throws {
        let context = try makeContext()
        for m in [9, 10, 11] { for day in 1...3 { enter(.medium, on: d(m, day), today: d(12, 1), context) } }
        Diary.setEnd(.known, startedOn: d(9, 1))
        Diary.setEnd(.old, startedOn: d(10, 1))
        let before = lengths(context), text = CycleReport.csv(logs: Diary.all(context).map(\.value), facts: Diary.endFacts)
        XCTAssertEqual(before, ["–", "3 °", "3"])
        Diary.deleteAll(in: context)
        XCTAssertEqual(Diary.importDays(try XCTUnwrap(CycleReport.values(csv: text, today: d(12, 1))), today: d(12, 1), in: context), 9)
        XCTAssertEqual(lengths(context), before)
    }

    // MARK: Lauf 4

    /// K18: Einzeln und erst Tage später eingetragen. Die App fragt trotzdem nach dem Ende, die Dauer steht nicht für immer auf „–“.
    func testDaysLoggedLateAreAskedAbout() throws {
        let context = try makeContext()
        for day in 1...4 { enter(.medium, on: d(12, day), today: d(12, day + 2), context) }
        XCTAssertEqual(periodDays(context), (1...4).map { d(12, $0) }, "von selbst kommt nichts dazu")
        XCTAssertEqual(suggested(context, today: d(12, 6)), [d(12, 5)])
        Diary.closeOpenPeriod(try period(context), asked: [d(12, 5)], lastDay: d(12, 4), in: context)
        XCTAssertEqual(try period(context).length, 4)
        XCTAssertFalse(try period(context).isLengthUnknown)
        // Ein fünfter Tag kommt nach: Das alte Ende gilt nicht mehr, die App fragt neu.
        enter(.light, on: d(12, 5), today: d(12, 8), context)
        XCTAssertTrue(try period(context).isLengthUnknown)
        XCTAssertEqual(suggested(context, today: d(12, 8)), [d(12, 6)])
        Diary.confirm([d(12, 6)], in: context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)), "bestätigt: Sie ist wieder offen")
        XCTAssertEqual(suggested(context, today: d(12, 8)), [d(12, 7)])
        Diary.endPeriod(startedOn: d(12, 1), isLengthKnown: false)
        XCTAssertTrue(suggested(context, today: d(12, 8)).isEmpty, "„Weiß ich nicht“: keine weitere Frage")
        // Lange her oder nicht die jüngste: keine Frage.
        enter(.medium, on: d(11, 1), today: d(12, 8), context)
        XCTAssertTrue(Diary.endedFlag(d(11, 1)))
        Diary.deleteAll(in: context)
        enter(.medium, on: d(12, 1), today: d(12, 20), context)
        XCTAssertTrue(suggested(context, today: d(12, 20)).isEmpty)
    }

    /// Zufällige Tagebücher: Nie steht irgendwo eine Dauer, deren Ende die Person nicht genannt hat.
    func testRandomDiariesNeverInventALength() throws {
        var seed: UInt64 = 20_261_228
        func roll(_ n: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(n))
        }
        var known = 0, unknown = 0
        // Auf dem Mac mit der echten Datenbank langsam: dort zwölf Tagebücher, alle 60 unter Linux (`swiftc`, einfache Liste).
        #if os(Linux)
        let diaries = 60
        #else
        let diaries = 12
        #endif
        for _ in 0..<diaries {
            let context = try makeContext()
            Diary.deleteAll(in: context)
            var today = d(1, 1)
            /// Tage, die die Person als letzten genannt hat.
            var stated = Set<Date>()
            for step in 0..<25 {
                today = CycleMath.add([0, 1, 1, 2, 3, 5, 12, 20][roll(8)], to: today)
                let last = Diary.periodSpans(Diary.all(context)).last, asked = suggested(context, today: today)
                switch roll(8) {
                case 0, 1:
                    if let last, last.end >= CycleMath.add(-9, to: today) { break }
                    Diary.startPeriod(on: today, in: context)
                case 2, 3:
                    Diary.confirm(asked, in: context)
                case 4:
                    guard let last, !asked.isEmpty else { break }
                    let choices = Diary.lastDayChoices(last, asked: asked), pick = roll(choices.count + 1)
                    if pick < choices.count { stated.insert(choices[pick]) }
                    Diary.closeOpenPeriod(last, asked: asked, lastDay: pick < choices.count ? choices[pick] : nil, in: context)
                case 5:
                    guard let last, last.contains(today), last.length > 1 else { break }
                    let day = CycleMath.add(-roll(2), to: today)
                    stated.insert(day)
                    Diary.finishPeriod(last, lastDay: day, in: context)
                case 6:
                    enter([Flow.light, .heavy, .spotting, nil][roll(4)], on: CycleMath.add(-roll(12), to: today), today: today, no: roll(3) == 0, context)
                default:
                    var days = Set(periodDays(context))
                    for _ in 0...roll(3) {
                        let day = CycleMath.add(-roll(30), to: today)
                        if days.remove(day) == nil { days.insert(day) }
                    }
                    let all = Diary.needsEnd(days, today: today, in: context) && roll(2) == 0
                    if all { stated.formUnion(CycleMath.spans(fromDays: days).map(\.end)) }
                    Diary.saveCalendar(days, areAllDays: all, today: today, in: context)
                }
                let values = Diary.all(context).map(\.value), spans = Diary.periodSpans(Diary.all(context))
                let noBleeding = Set(values.filter(\.isNoBleeding).map(\.day))
                for span in spans {
                    let isStated = stated.contains(span.end) || noBleeding.contains(CycleMath.add(1, to: span.end))
                    if span.isLengthUnknown { unknown += 1 } else { known += 1 }
                    XCTAssertTrue(span.isLengthUnknown || isStated, "Schritt \(step): \(span)")
                }
                let content = CycleReport.content(logs: values, limit: nil, facts: Diary.endFacts)
                XCTAssertEqual(content.lines.map { $0.period == "–" }, spans.reversed().map(\.isLengthUnknown))
                XCTAssertTrue(Diary.endFacts.ended.isSubset(of: Set(spans.map { CycleMath.key($0.start) })), "verwaister Vermerk")
            }
        }
        XCTAssertGreaterThan(known, 100)
        XCTAssertGreaterThan(unknown, 100)
    }

    /// „Rückgängig“ stellt auch „Dauer nicht bekannt“ wieder her.
    func testUndoOfTheStartKeepsUnknownLength() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(12, 1), in: context)
        Diary.endPeriod(startedOn: d(12, 1), isLengthKnown: false)
        let undo = Diary.startPeriod(on: d(12, 2), in: context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
        Diary.undoStart(undo, in: context)
        XCTAssertTrue(Diary.endedFlag(d(12, 1)))
        XCTAssertEqual(lengths(context), ["–"])
    }

    // MARK: Lauf 2, K15

    /// Heute beendet, danach der Tag vor dem Beginn nachgetragen: Sie bleibt beendet. Nur eine neue Blutung heute öffnet sie.
    func testEarlierDayKeepsTheEnd() throws {
        let context = try makeContext()
        for day in 2...4 { enter(.medium, on: d(12, day), today: d(12, 4), context) }
        Diary.finishPeriod(try period(context), lastDay: d(12, 4), in: context)
        enter(.light, on: d(12, 1), today: d(12, 4), context)
        XCTAssertTrue(Diary.endedFlag(d(12, 1)))
        XCTAssertEqual(suggested(context, today: d(12, 5)), [])
        enter(.light, on: d(12, 5), today: d(12, 5), context)
        XCTAssertFalse(Diary.endedFlag(d(12, 1)))
    }

    // MARK: K3

    /// Wird der auslösende Test gelöscht, endet die Pause.
    func testDeletingThePositiveTestResumes() throws {
        let context = try makeContext()
        for day in 1...3 { enter(.medium, on: d(11, day), today: d(12, 1), context) }
        var draft = EntryDraft.from(nil, day: d(12, 1))
        draft.toggle(Symptom.testPositive)
        XCTAssertEqual(Diary.write(draft, on: d(12, 1), today: d(12, 1), in: context), .pauses)
        XCTAssertEqual(Diary.write(draft, on: d(12, 2), today: d(12, 2), in: context), .pauses)
        draft.toggle(Symptom.testPositive)
        XCTAssertEqual(Diary.write(draft, on: d(12, 2), today: d(12, 2), in: context), .saved, "der erste Test steht noch")
        XCTAssertEqual(Diary.write(draft, on: d(12, 1), today: d(12, 2), in: context), .resumes)
    }

    // MARK: K4

    func testCalendarDayReplacesSpotting() throws {
        let context = try makeContext()
        context.insert(DayLog(day: d(12, 1), flow: .spotting))
        Diary.setPeriodDays([d(12, 1)], inMonthsOf: Date.distantPast...d(12, 5), in: context)
        let log = try XCTUnwrap(Diary.log(for: d(12, 1), in: context))
        XCTAssertTrue(log.isPeriod)
        XCTAssertNil(log.flow)
    }

    // MARK: K9

    /// Voller Speicher: Der Fehler kommt an, und nichts steht halb da.
    func testFailedSaveIsReportedAndRolledBack() throws {
        struct Full: Error {}
        let context = try makeContext()
        enter(.light, on: d(12, 1), today: d(12, 1), context)
        Diary.saver = { _ in throw Full() }
        var draft = EntryDraft.from(nil, day: d(12, 2))
        draft.toggle(Symptom.cramps)
        XCTAssertEqual(Diary.write(draft, on: d(12, 2), today: d(12, 2), in: context), .failed)
        XCTAssertTrue(Diary.didFail)
        XCTAssertNil(Diary.log(for: d(12, 2), in: context))
        Diary.deleteAll(in: context)
        Diary.saver = { try $0.save() }
        XCTAssertEqual(periodDays(context), [d(12, 1)], "auch ein misslungenes Löschen lässt alles stehen")
        XCTAssertEqual(Diary.write(draft, on: d(12, 2), today: d(12, 2), in: context), .saved)
        XCTAssertFalse(Diary.didFail)
    }

    /// „Rückgängig“ misslingt: Der Tag bleibt eingetragen, und das Angebot steht für einen zweiten Versuch noch da.
    func testFailedUndoCanBeTriedAgain() throws {
        struct Full: Error {}
        let context = try makeContext()
        let day = d(12, 1)
        let undo = Diary.startPeriod(on: day, in: context)
        Diary.remember(undo)
        defer { Diary.remember(nil) }
        Diary.saver = { _ in throw Full() }
        Diary.undoStart(undo, in: context)
        XCTAssertTrue(Diary.didFail)
        XCTAssertEqual(Diary.rememberedUndo(today: day, logs: Diary.all(context)), undo)
        Diary.saver = { try $0.save() }
        Diary.undoStart(undo, in: context)
        XCTAssertNil(Diary.rememberedUndo(today: day, logs: Diary.all(context)))
        XCTAssertTrue(periodDays(context).isEmpty)
    }

    func testDamagedSettingsAreSetAside() throws {
        let name = "zyklus.damaged.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let broken = Data("{\"goal\"".utf8)
        defaults.set(broken, forKey: CycleSettings.key)
        let settings = CycleSettings.load(defaults)
        XCTAssertEqual(settings, CycleSettings())
        settings.save(defaults)
        XCTAssertEqual(defaults.data(forKey: CycleSettings.damagedKey), broken)
    }
}

/// Tests mit festen Wörtern: Der Mac der Prüfläufe ist englisch, ein Entwickler-Mac deutsch. Ohne diese Vorgabe misst der
/// Test die Sprache des Rechners.
func inLanguage<R>(_ code: String, _ body: () throws -> R) rethrows -> R {
    let key = AppLanguageChoice.storageKey, before = UserDefaults.standard.string(forKey: key)
    UserDefaults.standard.set(code, forKey: key)
    defer {
        if let before { UserDefaults.standard.set(before, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
    }
    return try body()
}

/// Mängel der Nachprüfung vom 28.12., reine Rechnungen.
final class NachpruefungRechnenTests: XCTestCase {
    private func d(_ m: Int, _ day: Int, _ year: Int = 2026) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: year, month: m, day: day))!
    }

    /// Zyklen mit diesen Längen, die letzte Periode beginnt an `last`.
    private func spans(_ lengths: [Int], last: Date) -> [PeriodSpan] {
        var start = last
        var result = [PeriodSpan(start: start, length: 5)]
        for length in lengths.reversed() {
            start = CycleMath.add(-length, to: start)
            result.insert(PeriodSpan(start: start, length: 5), at: 0)
        }
        return result
    }

    private func values(_ spans: [PeriodSpan]) -> [DayValue] {
        spans.flatMap { span in (0..<span.length).map { DayValue(day: CycleMath.add($0, to: span.start), isPeriod: true) } }
    }

    // MARK: N2

    func testForgottenPeriodDoesNotCount() {
        XCTAssertEqual(CycleMath.counted([28, 28, 28, 28, 56]), [28, 28, 28, 28])
        XCTAssertEqual(CycleMath.counted([50, 52, 56]), [50, 52, 56], "wirklich lange Zyklen bleiben")
        XCTAssertEqual(CycleMath.verdicts([56], usualCycle: 28), [.looksMissing], "nur ein Zyklus: gemessen an der eigenen Angabe")
        XCTAssertEqual(CycleMath.verdicts([56], usualCycle: 45), [.counts])
        let f = CycleMath.forecast(periods: spans([28, 28, 28, 28, 56], last: d(12, 1)), today: d(12, 5))
        XCTAssertEqual(f.cycleLength, 28)
        XCTAssertEqual(f.missing?.length, 56)
        XCTAssertEqual(f.fertile, d(12, 10)...d(12, 16))
        XCTAssertEqual(CycleMath.forecast(periods: spans([50, 52, 56], last: d(12, 1)), today: d(12, 5)).cycleLength, 53)
    }

    // MARK: Lauf 2, M1

    private func rows(_ lengths: [Int]) -> [CycleReport.Row] {
        Array(CycleReport.rows(logs: values(spans(lengths, last: d(12, 1))), limit: nil).prefix(HistoryText.shownRows))
    }

    /// Dauerhaft lange Zyklen zählen, das Mittel liegt bei den letzten, und der Rat steht da.
    func testCyclesThatBecomeLongCount() {
        let series: [(lengths: [Int], mean: Int)] = [
            (Array(repeating: 28, count: 12) + Array(repeating: 50, count: 6), 50),
            (Array(repeating: 28, count: 6) + [50, 52, 51], 40),
            (Array(repeating: 28, count: 24) + [62, 30, 65, 70, 33, 68], 55),
            ([62, 65, 70], 66)
        ]
        for (lengths, mean) in series {
            XCTAssertEqual(CycleMath.counted(lengths), lengths)
            XCTAssertEqual(CycleMath.forecast(periods: spans(lengths, last: d(12, 1)), today: d(12, 7)).cycleLength, mean, "\(lengths)")
            XCTAssertTrue(HistoryText.advice(rows(lengths)).contains(T("hist.length.note.unsure")), "\(lengths)")
        }
        let f = CycleMath.forecast(periods: spans([28, 28, 50, 52, 51], last: d(12, 1)), today: d(12, 7))
        XCTAssertNil(f.missing)
        XCTAssertEqual(f.recentCycles.max(), 52)
    }

    /// Übergang von kurz zu lang: Der erste lange ist nur eine Vermutung, der zweite macht beide echt.
    func testTransitionFromShortToLong() {
        let short = [27, 28, 29, 28]
        XCTAssertEqual(CycleMath.counted(short + [50]), short)
        XCTAssertEqual(CycleMath.counted(short + [50, 53]), short + [50, 53])
        XCTAssertEqual(CycleMath.counted(short + [50, 30, 53]), short + [50, 30, 53], "zwei der letzten drei")
        XCTAssertEqual(CycleMath.counted(short + [36, 40, 44, 48]), short + [36, 40, 44, 48], "allmählich")
        // Nur die letzten sechs entscheiden, nicht, was Jahre her ist.
        XCTAssertEqual(CycleMath.counted(Array(repeating: 28, count: 12) + [40, 42, 41, 40, 43, 42, 60]).last, 60)
        XCTAssertEqual(CycleMath.counted(Array(repeating: 50, count: 12) + [28, 28, 28, 28, 28, 28, 56]).last, 28)
    }

    /// Eine vergessene Periode bleibt eine Vermutung, zwei nacheinander vergessene (ein Abstand über drei Zyklen) auch.
    func testForgottenPeriodsStayAGuess() {
        XCTAssertEqual(CycleMath.verdicts([28, 28, 28, 56, 28, 28]), [.counts, .counts, .counts, .looksMissing, .counts, .counts])
        XCTAssertEqual(CycleMath.verdicts([28, 28, 28, 28, 84, 28]), [.counts, .counts, .counts, .counts, .looksMissing, .counts])
        XCTAssertEqual(CycleMath.verdicts([56, 28, 28]), [.looksMissing, .counts, .counts], "vorher keiner: gemessen an denen danach")
        // Auch wer lange Zyklen hat, kann eine vergessen.
        XCTAssertEqual(CycleMath.verdicts([50, 52, 100, 51]), [.counts, .counts, .looksMissing, .counts])
        XCTAssertEqual(HistoryText.advice(rows([28, 28, 28, 28, 56])), [], "ein einzelner ist noch kein Anlass")
    }

    /// Der Rat rechnet mit allen Längen, auch mit den vermuteten; ein Zyklus mit positivem Test gehört nicht dazu.
    func testAdviceSeesSuspectedLengths() {
        let two = rows([28, 28, 62, 28, 28, 28, 130])
        XCTAssertEqual(CycleReport.countedLengths(two), [28, 28, 28, 28])
        XCTAssertEqual(HistoryText.advice(two), [T("hist.length.note.unsure")])
        var v = values(spans([28, 56, 28, 28, 56], last: d(12, 1)))
        v.append(DayValue(day: d(10, 20), symptoms: [.testPositive]))
        XCTAssertEqual(HistoryText.advice(CycleReport.rows(logs: v, limit: nil)), [], "der eine war eine Schwangerschaft")
        XCTAssertEqual(HistoryText.advice(rows([40, 41, 40])), [T("hist.length.note")], "hier fehlt nichts")
    }

    // MARK: Lauf 3, K16

    /// Zwei einzeln vergessene kurz hintereinander zählen, bleiben aber als unbestätigt gekennzeichnet und lassen sich nachtragen.
    func testCountedLongCyclesStayMarked() {
        var p = spans([28, 28, 28, 56, 56], last: d(12, 1))
        let content = CycleReport.content(logs: values(p), limit: nil)
        XCTAssertEqual(content.lines.map(\.cycle), [T("report.running"), "56 **", "56 **", "28", "28", "28"])
        XCTAssertTrue(content.notes.contains(T("report.unconfirmed")))
        XCTAssertFalse(content.notes.contains(T("report.skipped")))
        XCTAssertEqual(CycleMath.counted([28, 28, 28, 56, 56]), [28, 28, 28, 56, 56], "am Zählen ändert sich nichts")
        let bars = CycleBar.make(rows: CycleReport.rows(logs: values(p), limit: nil), today: d(12, 7))
        XCTAssertEqual(HistoryText.openGaps(bars, chosen: nil).map(\.length), [56, 56])
        XCTAssertEqual(HistoryText.openGaps(bars, chosen: p[3].start).map(\.start), [p[3].start])
        XCTAssertTrue(HistoryText.openGaps(bars, chosen: p[0].start).isEmpty)
        XCTAssertTrue(HistoryText.bar(bars[1]).contains(T("hist.gap.counted")))
        for i in [3, 4] { p[i].isConfirmed = true }
        let right = CycleFacts(confirmed: Set([3, 4].map { CycleMath.pairKey(p[$0].start, p[$0 + 1].start) }))
        XCTAssertEqual(CycleReport.content(logs: values(p), limit: nil, facts: right).lines[1].cycle, "56")
    }

    // MARK: Lauf 3, K17

    /// Bei Gleichstand stand „ruhig“ groß vor „Heißhunger“. Wohlbefinden steht jetzt für sich.
    func testPatternsPutWellbeingApart() {
        let p = spans([28, 28, 28], last: d(12, 1))
        var v = values(p)
        for span in p.dropFirst() { v.append(DayValue(day: CycleMath.add(-2, to: span.start), symptoms: [.calm, .cravings])) }
        let model = PatternModel.make(values: v, periods: p, days: 5, limit: 5)
        XCTAssertEqual(model.rows.map(\.symptom), [.cravings])
        XCTAssertEqual(model.wellbeing.map(\.symptom), [.calm])
        let tally = SymptomTally.make(values: v, periods: p, before: true, days: 5)
        XCTAssertEqual(tally.items.map(\.symptom), [.cravings])
        XCTAssertEqual(tally.wellbeing.map(\.symptom), [.calm])
    }

    func testConfirmedGapCounts() {
        var p = spans([28, 28, 28, 28, 56], last: d(12, 1))
        p[4].isConfirmed = true
        XCTAssertEqual(CycleMath.cycleLengths(p), [28, 28, 28, 28, 56])
        XCTAssertNil(CycleMath.forecast(periods: p, today: d(12, 5)).missing)
        // Aus den Einträgen: gilt für genau diesen Abstand.
        let v = values(p)
        let right = CycleFacts(confirmed: [CycleMath.pairKey(p[4].start, p[5].start)])
        XCTAssertEqual(CycleReport.figures(CycleReport.rows(logs: v, limit: nil, facts: right)).cycles.count, 5)
        let other = CycleFacts(confirmed: [CycleMath.pairKey(p[4].start, d(12, 2))])
        XCTAssertEqual(CycleReport.figures(CycleReport.rows(logs: v, limit: nil, facts: other)).cycles.count, 4)
    }

    func testCycleWithPositiveTestDoesNotCount() {
        var v = values(spans([28, 28, 40], last: d(12, 1)))
        v.append(DayValue(day: d(11, 20), symptoms: [.testPositive]))
        XCTAssertEqual(CycleMath.cycleLengths(CycleMath.spans(of: v)), [28, 28])
    }

    /// Verlauf, Bericht und Vorausschau rechnen mit denselben Zyklen; der Bericht kennzeichnet den anderen.
    func testReportMarksTheGap() {
        let content = CycleReport.content(logs: values(spans([28, 28, 28, 28, 56], last: d(12, 1))), limit: nil)
        XCTAssertEqual(content.lines.map(\.cycle), [T("report.running"), "56 *", "28", "28", "28", "28"])
        XCTAssertTrue(content.notes.contains(T("report.skipped")))
    }

    /// Einstellungen einer älteren Fassung bleiben erhalten.
    func testOldSettingsStillLoad() throws {
        let old = Data(#"{"goal":"conceive","usualCycle":31,"usualPeriod":4,"showFertile":false,"paused":true}"#.utf8)
        let s = try JSONDecoder().decode(CycleSettings.self, from: old)
        XCTAssertEqual(s.usualCycle, 31)
        XCTAssertEqual(s.goal, .conceive)
        XCTAssertNil(s.confirmedCycles)
    }

    // MARK: N3

    func testFertileDaysWidenWithTheCycles() throws {
        let lengths = [24, 35, 28, 40, 26, 31], p = spans(lengths, last: d(12, 1))
        let f = CycleMath.forecast(periods: p, today: d(12, 5))
        let window = try XCTUnwrap(f.fertile)
        XCTAssertEqual(window, d(12, 6)...d(12, 28))
        for length in lengths { XCTAssertTrue(window.contains(CycleMath.add(length - 14, to: d(12, 1))), "\(length)") }
        XCTAssertNil(f.ovulation, "kein einzelner Tag")
        // Kalender, „Heute“ und Erinnerung nennen dieselben Tage.
        let r = CycleMath.projected(periods: p, today: d(12, 5), usualCycle: 28, usualPeriod: 5)
        XCTAssertEqual(r.fertile.min(), window.lowerBound)
        XCTAssertEqual(r.fertile.max(), window.upperBound)
        XCTAssertTrue(r.ovulation.isEmpty)
        XCTAssertEqual(CycleMath.upcomingFertile(f, today: d(12, 5))?.window, window)
        let reminder = ReminderPlan(fertile: true).dates(for: f, settings: CycleSettings(), now: d(12, 5)).fertile
        XCTAssertEqual(reminder.map(CycleMath.day), window.lowerBound)
        let steady = CycleMath.forecast(periods: spans([28, 29, 28, 30, 29], last: d(12, 1)), today: d(12, 5))
        XCTAssertEqual(steady.fertile.map { CycleMath.days(from: $0.lowerBound, to: $0.upperBound) + 1 }, 7)
    }

    /// Auch ein breites Fenster passt ins Bild der Pflanze, in beiden Zielen.
    func testWideWindowFitsThePlant() throws {
        let p = spans([24, 35, 28, 40, 26, 31], last: d(12, 1))
        for day in [d(12, 5), d(12, 6), d(12, 7), d(12, 12), d(12, 20)] {
            for focus in [false, true] {
                let f = CycleMath.forecast(periods: p, today: day)
                guard f.periodDay == nil else { continue }
                let m = try XCTUnwrap(PlantModel.make(spans: p, flows: [:], forecast: f, showFertile: true, focusFertile: focus))
                let layout = PlantLayout(m)
                XCTAssertLessThanOrEqual(layout.height, 430)
                XCTAssertEqual(m.isFertileFocus, focus)
                for d in m.fertileAhead { XCTAssertGreaterThan(layout.aheadY(d), layout.fork) }
                let ys = m.fertileAhead.filter(layout.hasNumber).map(layout.aheadY)
                if focus { for (a, b) in zip(ys, ys.dropFirst()) { XCTAssertGreaterThanOrEqual(a - b, 19) } }
            }
        }
    }

    /// Kinderwunsch: Die Pflanze füllt auf großen iPhones die freie Höhe und endet auf dem iPhone SE über der Linie der Knöpfe.
    func testFertilePlantFillsTheRoom() throws {
        for lengths in [[24, 35, 28, 40, 26, 31], [28, 28, 28], []] as [[Int]] {
            let p = spans(lengths, last: d(12, 1))
            for day in [d(12, 6), d(12, 7), d(12, 12), d(12, 16)] {
                let f = CycleMath.forecast(periods: p, today: day)
                let m = try XCTUnwrap(PlantModel.make(spans: p, flows: [:], forecast: f, showFertile: true, focusFertile: true))
                guard m.isFertileFocus else { continue }
                let isWide: Bool = (m.fertile?.count ?? 0) >= PlantLayout.wideDays
                for room in [310, 360, 430, 480, 540] as [CGFloat] {
                    let layout = PlantLayout(m, width: room < 400 ? 375 : 420, room: room), name = "\(lengths) \(day) \(room)"
                    XCTAssertLessThanOrEqual(layout.height, room + 0.5, name)
                    if isWide { XCTAssertGreaterThanOrEqual(layout.height, room - 0.5, name) }
                    let band = try XCTUnwrap(layout.fertileBand, name)
                    XCTAssertGreaterThan(band.top, layout.fork, name)
                    XCTAssertGreaterThan(layout.fork, layout.tops[0].center.y + layout.tops[0].radius, name)
                    let ys = (1...m.today).map(layout.y)
                    for (older, newer) in zip(ys, ys.dropFirst()) { XCTAssertGreaterThan(older, newer, name) }
                    let digits = m.fertileAhead.filter(layout.hasNumber).map(layout.aheadY)
                    for (a, b) in zip(digits, digits.dropFirst()) { XCTAssertGreaterThanOrEqual(a - b, 19, name) }
                }
            }
        }
    }

    /// Nur wo sich fruchtbare Tage und mögliche Periode überschneiden, steht hinter dem Info-Zeichen der Satz dazu; er bleibt kurz und verspricht nichts.
    func testOverlapIsExplained() throws {
        func overlaps(_ lengths: [Int], focus: Bool = true) throws -> Bool {
            let p = spans(lengths, last: d(12, 1)), f = CycleMath.forecast(periods: p, today: d(12, 10))
            let model = try XCTUnwrap(PlantModel.make(spans: p, flows: [:], forecast: f, showFertile: true, focusFertile: focus))
            XCTAssertEqual(PlantText.overlap(model), model.hasOverlap ? T("today.overlap") : nil)
            return model.hasOverlap
        }
        XCTAssertNil(PlantText.overlap(nil))
        XCTAssertTrue(try overlaps([24, 35, 28, 40, 26, 31]))
        XCTAssertFalse(try overlaps([24, 35, 28, 40, 26, 31], focus: false))
        XCTAssertFalse(try overlaps([28, 28, 28]))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            inLanguage(language) {
                XCTAssertNotEqual(T("today.overlap"), "today.overlap", language)
                XCTAssertLessThanOrEqual(T("today.overlap").count, 84, "höchstens zwei Zeilen: " + language)
            }
        }
    }

    // MARK: Lauf 4

    /// Die Frage nennt die Tage wie gesprochen.
    func testOpenQuestionNamesTheDays() {
        func text(_ a: Int, _ b: Int) -> String {
            OpenQuestion.text((a...b).map { d(12, $0) }, today: d(12, 28)).replacingOccurrences(of: NoBreak.space, with: " ")
        }
        inLanguage("de") {
            XCTAssertEqual(text(27, 28), "Hattest du am 27. und 28. Dez. noch deine Periode?")
            XCTAssertEqual(text(25, 28), "Hattest du vom 25. bis 28. Dez. noch deine Periode?")
            XCTAssertEqual(text(27, 27), "Hattest du am 27. Dez. noch deine Periode?")
            XCTAssertEqual(text(28, 28), "Hast du heute auch deine Periode?")
            XCTAssertEqual(OpenQuestion.short(d(11, 30), before: d(12, 1)), "30. Nov.", "anderer Monat: beide genannt")
            XCTAssertEqual(OpenQuestion.text([], today: d(12, 28)), "")
        }
        // Englisch behält den Monat bei beiden Tagen; ob „Dec 28“ oder „28 Dec“, bestimmt die Region.
        inLanguage("en") {
            let a = d(12, 27).dayMonth, b = d(12, 28).dayMonth
            XCTAssertTrue(a.contains("Dec"), a)
            XCTAssertEqual(text(27, 28), "Did you still have your period on \(a) and \(b)?")
        }
    }

    /// Satz und Datum stehen in derselben Sprache, auch wenn das iPhone eine Sprache spricht, die die App nicht kennt.
    func testDatesFollowTheLanguageOfTheTexts() {
        func locale(_ code: String, _ device: String, system: Bool = true) -> Locale {
            AppLanguageChoice.locale(code: code, isSystem: system, device: Locale(identifier: device))
        }
        for device in ["ja_JP", "de_DE", "sv_SE", "en_US"] {
            for code in AppLanguageChoice.supported {
                for system in [true, false] {
                    let l = locale(code, device, system: system)
                    XCTAssertEqual(l.language.languageCode?.identifier, code, device)
                    XCTAssertEqual(l.region, Locale(identifier: device).region, "die Region bleibt: \(device)")
                }
            }
        }
        XCTAssertEqual(locale("de", "de_AT"), Locale(identifier: "de_AT"), "gleiche Sprache: Einstellungen des iPhones gelten")
    }

    /// Unter dem Bild steht ein Hinweis; der Rat zur Ärztin kommt darin höchstens einmal vor.
    func testHistoryShowsOneHint() throws {
        try inLanguage("de") {
            func hint(_ rows: [CycleReport.Row]) -> HistoryText.Hint? {
                HistoryText.hint(rows, bars: CycleBar.make(rows: rows, today: d(12, 7)))
            }
            let long = try XCTUnwrap(hint(rows([28, 28, 28, 56, 56])))
            XCTAssertEqual(long.gap?.start, CycleMath.add(-56, to: d(12, 1)), "der jüngste zuerst")
            XCTAssertEqual(long.text.components(separatedBy: "Frauenärztin").count, 2)
            XCTAssertFalse(long.text.contains(T("hist.varying.note")))
            let gap = try XCTUnwrap(hint(rows([28, 28, 28, 28, 56])))
            XCTAssertEqual(gap.text, T("hist.hint.gap", NoBreak.all(CycleMath.add(-56, to: d(12, 1)).dayMonth), 56))
            XCTAssertEqual(hint(rows([40, 41, 40])), HistoryText.Hint(text: T("hist.length.note")))
            XCTAssertEqual(hint(rows([28, 38, 28])), HistoryText.Hint(text: T("hist.varying.note")))
            XCTAssertNil(hint(rows([28, 29, 28])))
            // Beantwortet: Der nächste lange Zyklus ist dran, danach bleibt nur der Rat.
            let p = spans([28, 28, 28, 56, 56], last: d(12, 1))
            func answered(_ from: [Int]) -> HistoryText.Hint? {
                let facts = CycleFacts(confirmed: Set(from.map { CycleMath.pairKey(p[$0].start, p[$0 + 1].start) }))
                return hint(CycleReport.rows(logs: values(p), limit: nil, facts: facts))
            }
            XCTAssertEqual(answered([4])?.gap?.start, p[3].start)
            XCTAssertNil(try XCTUnwrap(answered([3, 4])).gap)
            XCTAssertEqual(answered([3, 4])?.text.components(separatedBy: "Frauenärztin").count, 2)
        }
    }

    /// Die Zahl an der Linie ist dieselbe wie im Kopf.
    func testAverageLabelMatchesTheHead() throws {
        for lengths in [[29, 30, 28, 56, 56], [28, 29], [31]] {
            let head = try XCTUnwrap(CycleSummary.make(completed: lengths)), mean = try XCTUnwrap(CycleBar.mean(lengths))
            XCTAssertEqual(HistoryText.averageLabel(mean), "Ø\(NoBreak.space)\(head.average)")
        }
    }

    /// Kinderwunsch: Ein breites Fenster trägt keine Zahlenreihe mit Lücken; Anfang und Ende stehen mit Monat daneben und
    /// weichen dem letzten Eintrag.
    func testFertileWindowNamesOnlyItsEnds() throws {
        func layout(_ lengths: [Int], _ day: Date) throws -> PlantLayout {
            let p = spans(lengths, last: d(12, 1)), f = CycleMath.forecast(periods: p, today: day)
            return PlantLayout(try XCTUnwrap(PlantModel.make(spans: p, flows: [:], forecast: f, showFertile: true, focusFertile: true)))
        }
        let wide = try layout([24, 35, 28, 40, 26, 31], d(12, 12)), days = try XCTUnwrap(wide.model.fertile)
        XCTAssertGreaterThanOrEqual(days.count, PlantLayout.wideDays)
        XCTAssertTrue(days.allSatisfy { !wide.hasNumber($0) })
        let ends = wide.fertileEnds(entryY: nil)
        XCTAssertEqual(ends.map(\.day), [days.lowerBound, days.upperBound])
        XCTAssertGreaterThan(ends[0].y - ends[1].y, 180, "nutzt die freie Höhe")
        XCTAssertTrue(wide.fertileEnds(entryY: ends[0].y).isEmpty)
        XCTAssertEqual(wide.fertileEnds(entryY: ends[0].y + 60).count, 2)
        let usual = try layout([28, 28, 28], d(12, 6)), week = try XCTUnwrap(usual.model.fertile)
        XCTAssertTrue(week.allSatisfy(usual.hasNumber))
        XCTAssertEqual(usual.fertileEnds(entryY: nil).count, 2)
    }

    /// Vorschau: zwei Zeilen je Zyklus, ohne Trennstellen und ohne wiederholte Spaltennamen.
    func testPreviewLinesAreShort() {
        inLanguage("de") {
            var v = values(spans([28, 28], last: d(12, 1)))
            v.append(DayValue(day: d(12, 6), symptoms: [.insomnia, .headache, .calm]))
            let line = CycleReport.content(logs: v, limit: nil).lines[0]
            XCTAssertEqual(line.lengths, T("report.col.cycle") + " " + T("report.running") + NoBreak.dot + T("report.col.period") + " " + line.period)
            XCTAssertEqual(line.noted, [Symptom.headache.standaloneTitle + ",", "Schlaflosigkeit,", Symptom.calm.standaloneTitle])
        }
    }

    /// Die Spalte „Beschwerden“ enthält nur Beschwerden: weder Notizen noch Wohlbefinden.
    func testTableColumnHoldsOnlySymptoms() {
        var v = values(spans([28, 28], last: d(12, 1)))
        v.append(DayValue(day: d(12, 6), symptoms: [.calm], note: "privat"))
        XCTAssertEqual(CycleReport.rows(logs: v, limit: nil)[0].symptomText, "–")
        v.append(DayValue(day: d(12, 7), symptoms: [.cramps]))
        XCTAssertEqual(CycleReport.rows(logs: v, limit: nil)[0].symptomText, Symptom.cramps.standaloneTitle)
    }

    /// K19: Ist keine Dauer bekannt, steht der Durchschnitt der Zyklen trotzdem in der Tabelle.
    func testAverageRowStaysWithoutKnownLengths() {
        var p = spans([28, 30], last: d(12, 1))
        XCTAssertNotEqual(CycleReport.sum(CycleReport.rows(logs: values(p), limit: nil))?.cycle, nil)
        let starts = p.map { DayValue(day: $0.start, isPeriod: true) }
        XCTAssertEqual(CycleReport.sum(CycleReport.rows(logs: starts, limit: nil)), CycleReport.Sum(cycle: 29, period: nil))
        p.removeAll()
        XCTAssertNil(CycleReport.sum(CycleReport.rows(logs: values(p), limit: nil)))
    }

    // MARK: Lauf 2, K12 und K13

    /// Ohne zwei eigene Zyklen sind die fruchtbaren Tage um dieselben drei Tage unsicher wie der Beginn der Periode.
    func testFertileDaysAreWiderWithoutHistory() throws {
        for lengths in [[], [28]] as [[Int]] {
            let p = spans(lengths, last: d(12, 1)), f = CycleMath.forecast(periods: p, today: d(12, 6))
            XCTAssertEqual(f.fertile, d(12, 7)...d(12, 19))
            XCTAssertEqual(StartSpan.dates(f), d(12, 26)...d(1, 1, 2027))
            for focus in [false, true] {
                let m = try XCTUnwrap(PlantModel.make(spans: p, flows: [:], forecast: f, showFertile: true, focusFertile: focus))
                XCTAssertLessThanOrEqual(PlantLayout(m).height, 430)
            }
        }
        XCTAssertEqual(CycleMath.forecast(periods: spans([28, 28], last: d(12, 1)), today: d(12, 6)).fertile, d(12, 10)...d(12, 16))
    }

    /// Tage, die beides sein können, zeigen im Kalender beides.
    func testCalendarShowsBothSigns() {
        func mark(_ period: Bool, likely: Bool, possible: Bool) -> CalendarMark {
            CalendarMark.make(isPeriod: period, flow: nil, isLikely: likely, isPossible: possible, isFertile: true, hasEntry: false)
        }
        XCTAssertEqual(mark(false, likely: false, possible: true).kind, .possible)
        XCTAssertTrue(mark(false, likely: false, possible: true).isFertile)
        XCTAssertTrue(mark(false, likely: true, possible: false).isFertile)
        XCTAssertTrue(mark(false, likely: false, possible: false).isFertile)
        XCTAssertFalse(mark(true, likely: false, possible: false).isFertile, "Eingetragenes zählt vor Geschätztem")
        // Das kommt vor: bei stark schwankenden Zyklen schon im übernächsten Zyklus.
        let p = spans([24, 40, 24, 40], last: d(12, 1)), f = CycleMath.forecast(periods: p, today: d(12, 6))
        let fertile = CycleMath.projected(periods: p, today: d(12, 6), usualCycle: 28, usualPeriod: 5).fertile
        let starts = PossibleStarts.make(f, today: d(12, 6))
        XCTAssertFalse(starts.possible.union(starts.likely).isDisjoint(with: fertile))
    }

    // MARK: Lauf 2, K14

    /// Ruhig, glücklich und energiegeladen sind keine Beschwerden und stehen für sich.
    func testReportSeparatesWellbeing() {
        var v = values(spans([28], last: d(12, 1)))
        for day in 10...15 { v.append(DayValue(day: d(11, day), symptoms: [.calm, .happy, .energetic])) }
        v.append(DayValue(day: d(11, 20), symptoms: [.cramps, .sleptWell]))
        let line = CycleReport.content(logs: v, limit: nil).lines[1]
        XCTAssertEqual(line.symptoms, Symptom.cramps.standaloneTitle)
        XCTAssertEqual(line.wellbeing, [Symptom.calm, .energetic, .happy].map(\.standaloneTitle).joined(separator: ", "))
        XCTAssertEqual(CycleReport.content(logs: v, limit: nil).lines[0].wellbeing, "")
    }

    // MARK: N4

    /// 28 Tage Pille und zweimal Heißhunger in fünf Zyklen: Heißhunger steht oben, die Pille gar nicht.
    func testPillAndSexAreNoSymptoms() {
        let p = spans([28, 28, 28, 28, 28], last: d(12, 1))
        var v = values(p)
        for (i, day) in v.indices.map({ ($0, v[$0].day) }) where day < d(12, 1) { v[i].symptoms = [.pillTaken, .sexUnprotected] }
        for span in p.dropFirst().prefix(5) {
            for before in 1...4 {
                var s: Set<Symptom> = [.pillTaken, .lhNegative, .sexProtected, .sleptWell]
                if before == 2, span.start >= d(11, 1) { s.insert(.cravings) }
                v.append(DayValue(day: CycleMath.add(-before, to: span.start), symptoms: s))
            }
        }
        XCTAssertEqual(PatternModel.make(values: v, periods: p, days: 5, limit: 5).rows.map(\.symptom), [.cravings])
        XCTAssertEqual(SymptomTally.make(values: v, periods: p, before: true, days: 5).items.map(\.symptom), [.cravings])
        XCTAssertTrue(SymptomTally.make(values: v, periods: p, before: false, days: 5).items.isEmpty)
        let content = CycleReport.content(logs: v, limit: nil)
        for line in content.lines { XCTAssertTrue(line.symptoms.isEmpty || line.symptoms == Symptom.cravings.standaloneTitle, line.symptoms) }
        XCTAssertTrue(content.lines.contains { !$0.symptoms.isEmpty })
    }

    /// Vorschau und PDF entstehen aus demselben Inhalt; er enthält auch die Temperaturen.
    func testReportContentIsComplete() {
        var v = values(spans([28], last: d(12, 1)))
        v.append(DayValue(day: d(12, 9), temperature: 36.5, note: "privat"))
        let content = CycleReport.content(logs: v, limit: nil)
        XCTAssertEqual(content.figures.count, 4)
        XCTAssertEqual(content.temperatures.map(\.value), [(36.5).twoDecimals + " °C"])
        XCTAssertFalse("\(content)".contains("privat"), "keine Notizen")
        XCTAssertFalse(CycleReport.pdf(content, today: d(12, 20)).isEmpty)
    }

    // MARK: Kleine Mängel

    /// K1: verdeckt beim Wechseln, gesperrt erst im Hintergrund, und nach einem Abbruch keine Schleife aus Abfragen.
    func testLockRule() {
        var off = LockRule(isEnabled: false)
        off.resign()
        XCTAssertTrue(off.isCovered)
        XCTAssertFalse(off.activate())
        XCTAssertFalse(off.isCovered)
        var on = LockRule(isEnabled: true)
        XCTAssertTrue(on.isLocked, "nach dem Start gesperrt")
        XCTAssertTrue(on.activate())
        on.resign()
        XCTAssertFalse(on.activate(), "die Abfrage selbst fragt nicht noch einmal")
        XCTAssertTrue(on.isCovered)
        on.unlock()
        XCTAssertFalse(on.isCovered)
        on.resign()
        XCTAssertFalse(on.activate())
        XCTAssertFalse(on.isLocked, "nur kurz weg, etwa für die Mitteilungen")
        on.enterBackground()
        XCTAssertTrue(on.activate())
        XCTAssertTrue(on.isLocked)
    }

    /// K2: Rat auch bei gleichmäßig kurzen oder langen Zyklen und bei langer Blutung, sonst nicht.
    func testDoctorAdvice() {
        XCTAssertEqual(HistoryText.advice(lengths: [18, 18, 18], periods: [5]), [T("hist.length.note")])
        XCTAssertEqual(HistoryText.advice(lengths: [45, 45, 45], periods: [5]), [T("hist.length.note")])
        XCTAssertEqual(HistoryText.advice(lengths: [28, 29, 30], periods: [5, 4]), [])
        XCTAssertEqual(HistoryText.advice(lengths: [20, 28], periods: [5]), [], "der Satz zum Schwanken sagt es schon")
        XCTAssertEqual(HistoryText.advice(lengths: [28, 28], periods: [5, 9]), [T("hist.bleeding.note")])
        XCTAssertEqual(HistoryText.advice(lengths: [28, 28], periods: [5, 5, 5, 9]), [], "lange her")
    }

    /// K3: Nach einer Schwangerschaft zählt die App nicht „273 Tage später“, nach langer Lücke sagt sie es dazu.
    func testAfterPregnancyAndLongGap() {
        var v = values(spans([28, 28], last: d(1, 5)))
        v.append(DayValue(day: d(2, 5), symptoms: [.testPositive]))
        let f = CycleMath.forecast(periods: CycleMath.spans(of: v), today: d(11, 1))
        XCTAssertTrue(f.awaitsPeriod)
        XCTAssertEqual(f.lateDays, 0)
        XCTAssertNil(f.nextStart)
        v += values([PeriodSpan(start: d(11, 1), length: 1)])
        let again = CycleMath.forecast(periods: CycleMath.spans(of: v), today: d(11, 1))
        XCTAssertFalse(again.awaitsPeriod)
        XCTAssertTrue(again.hasOldBasis)
        XCTAssertFalse(CycleMath.forecast(periods: spans([28, 28], last: d(11, 1)), today: d(11, 1)).hasOldBasis)
    }

    /// K5: In Chile beginnt der 6. September 2026 erst um 1 Uhr. Trotzdem ist es ein ganzer Tag.
    func testDaysWithoutMidnight() throws {
        let before = CycleMath.calendar
        defer { CycleMath.calendar = before }
        var santiago = Calendar(identifier: .gregorian)
        santiago.timeZone = try XCTUnwrap(TimeZone(identifier: "America/Santiago"))
        CycleMath.calendar = santiago
        let first = try XCTUnwrap(CycleMath.date(key: 20_260_906))
        XCTAssertEqual((0..<5).map { CycleMath.key(CycleMath.add($0, to: first)) }, [20_260_906, 20_260_907, 20_260_908, 20_260_909, 20_260_910])
        XCTAssertEqual(CycleMath.days(from: first, to: CycleMath.add(4, to: first)), 4)
        XCTAssertEqual(CycleMath.days(from: CycleMath.add(-1, to: first), to: CycleMath.add(1, to: first)), 2)
        let days = Set((0..<5).map { CycleMath.add($0, to: first) })
        XCTAssertEqual(CycleMath.spans(fromDays: days), [PeriodSpan(start: first, length: 5)])
    }

    /// K6: zwei Tage vor dem frühesten Beginn, nicht vor dem mittleren.
    func testReminderComesBeforeTheEarliestDay() {
        let f = CycleMath.forecast(periods: spans([24, 35, 28, 40, 26, 31], last: d(12, 1)), today: d(12, 5))
        let date = ReminderPlan(periodSoon: true).dates(for: f, settings: CycleSettings(), now: d(12, 5)).period
        XCTAssertEqual(date.map(CycleMath.day), d(12, 23), "möglich ab dem 25. Dezember")
    }

    /// K8: Eine Tabellen-App schreibt „01.12.2026“. Mehrdeutiges bleibt ungelesen und wird gezählt.
    func testBackupWithChangedDates() throws {
        let v = [DayValue(day: d(12, 1), isPeriod: true, flow: .light), DayValue(day: d(12, 2), note: "müde")]
        let text = CycleReport.csv(logs: v)
        let german = text.replacingOccurrences(of: "2026-12-01", with: "01.12.2026").replacingOccurrences(of: "2026-12-02", with: "2.12.2026")
        let file = try XCTUnwrap(CycleReport.read(csv: german, today: d(12, 24)))
        XCTAssertEqual(file.values, v)
        XCTAssertEqual(file.unread, 0)
        let slashes = try XCTUnwrap(CycleReport.read(csv: text.replacingOccurrences(of: "2026-12-01", with: "12/01/2026"), today: d(12, 24)))
        XCTAssertEqual(slashes.values, [v[1]])
        XCTAssertEqual(slashes.unread, 1)
        XCTAssertEqual(CycleReport.text(Data([0x6D, 0xFC, 0x64, 0x65])), "müde", "wie Excel unter Windows speichert")
        XCTAssertNil(CycleReport.dayKey("31.02"))
    }
}
