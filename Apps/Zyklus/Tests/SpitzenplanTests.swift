import SwiftData
import XCTest
@testable import Zyklus

/// Regeln aus dem Spitzenplan vom 30.12. Datenbank nur im Speicher.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private var container: ModelContainer?

    override func setUp() async throws {
        container = try ModelContainer(for: DayLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        Diary.deleteAll(in: try makeContext())
    }

    override func tearDown() async throws {
        Diary.deleteAll(in: try makeContext())
        container = nil
    }

    private func makeContext() throws -> ModelContext {
        ModelContext(try XCTUnwrap(container))
    }

    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    func testDatesStayGregorianOnAForeignCalendar() {
        let text = d(12, 30).appText(Date.FormatStyle().year(), device: Calendar(identifier: .buddhist))
        XCTAssertTrue(text.contains("2026"), text)
    }

    /// Während „Periodentage ändern“ offen ist, kommt auf „Heute“ ein Tag dazu: „Speichern“ darf ihn nicht löschen.
    func testSavingTheCalendarKeepsADayEnteredMeanwhile() throws {
        let context = try makeContext()
        Diary.startPeriod(on: d(11, 2), in: context)
        let atStart: Set<Date> = [d(11, 2)]
        Diary.startPeriod(on: d(11, 30), in: context)
        let edit = Diary.rebased(atStart.union([d(11, 3)]), from: atStart, to: atStart.union([d(11, 30)]))
        Diary.saveCalendar(edit, areAllDays: false, today: d(11, 30), in: context)
        XCTAssertEqual(Diary.all(context).filter(\.isPeriod).map(\.day), [d(11, 2), d(11, 3), d(11, 30)])
    }

    func testAnEndedPeriodCanBeUndoneTheWholeDay() throws {
        let context = try makeContext()
        for day in 10...12 { Diary.startPeriod(on: d(11, day), in: context) }
        let span = try XCTUnwrap(Diary.periodSpans(Diary.all(context)).last)
        let undo = Diary.finishPeriod(span, lastDay: d(11, 11), in: context)
        Diary.rememberEnd(undo, today: d(11, 12))
        XCTAssertEqual(Diary.rememberedEnd(today: d(11, 12)), undo)
        XCTAssertNil(Diary.rememberedEnd(today: d(11, 13)), "nur am selben Tag")
        Diary.undoFinish(undo, in: context)
        XCTAssertNil(Diary.rememberedEnd(today: d(11, 12)), "nicht mehr beendet, nichts zurückzunehmen")
        XCTAssertEqual(Diary.all(context).filter(\.isPeriod).count, 3)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
