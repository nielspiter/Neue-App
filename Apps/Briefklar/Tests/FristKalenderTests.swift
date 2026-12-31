import SwiftData
import XCTest
import PhotoCore
@testable import Briefklar

/// Neue Gestaltung (`LookVariant.bold`): Schalter, Reihenfolge nach Dringlichkeit und Auswahl der Kalendertage.
@MainActor
final class FristKalenderTests: XCTestCase {
    private func gregorian(firstWeekday: Int = 2) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        gregorian().date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func letter(_ date: Date, _ text: String = "412 €", estimated: Bool = false) -> KalenderBrief {
        KalenderBrief(id: UUID(), day: date, text: text, isEstimated: estimated)
    }

    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    /// Brief mit festem Tag, der so im Satz steht.
    private func fixed(_ kind: String, inDays days: Int, action: String = "") throws -> LetterCase {
        var analysis = try demo()
        let date = Calendar.current.date(byAdding: .day, value: days, to: .now)!
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.kind = kind
        analysis.deadline.basis = "fixed_date"
        analysis.deadline.date = Letters.dayString(date)
        analysis.deadline.periodAmount = 0
        analysis.deadline.periodUnit = "none"
        analysis.deadline.isEstimated = false
        analysis.deadline.action = action
        analysis.deadline.quote = "Bitte bis zum \(AppLang.printedDay(date))."
        return LetterCase(analysis: analysis, pages: [], country: "DE")
    }

    private func columns(_ board: FristKalender, _ mark: FristKalender.Mark) -> [String] {
        var found: [String] = []
        for week in board.weeks.indices {
            for column in 0..<7 where board.mark(week: week, column: column) == mark {
                found.append(Letters.dayString(board.weeks[week][column], calendar: gregorian()))
            }
        }
        return found
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let language = AppLang.selected
        let before = UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "")?[LookVariant.storageKey]
        defer {
            AppLang.choose(language)
            UserDefaults.standard.set(before, forKey: LookVariant.storageKey)
        }
        UserDefaults.standard.set("bold", forKey: LookVariant.storageKey)
        let box = try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        AllData.delete(in: box.mainContext)
        XCTAssertNil(UserDefaults.standard.string(forKey: LookVariant.storageKey))
        withExtendedLifetime(box) {}
    }

    // MARK: Dringlichkeit

    func testRankPutsTodaysWorkFirst() {
        let now = Date.now
        func due(_ kind: String, _ days: Int, safe: Bool = false) -> DueDate {
            DueDate(kind: kind, date: Calendar.current.date(byAdding: .day, value: days, to: now)!, isOpen: false, isSafe: safe)
        }
        XCTAssertEqual(Dringlichkeit.rank(due("pay", 0), now: now), 0)
        XCTAssertEqual(Dringlichkeit.rank(due("pay", -1, safe: true), now: now), 1)
        XCTAssertEqual(Dringlichkeit.rank(due("objection", -21, safe: true), now: now), 1)
        XCTAssertEqual(Dringlichkeit.rank(due("objection", -22, safe: true), now: now), 4)
        XCTAssertEqual(Dringlichkeit.rank(due("appear", 3), now: now), 2)
        XCTAssertEqual(Dringlichkeit.rank(due("appear", 4), now: now), 4)
        XCTAssertEqual(Dringlichkeit.rank(due("pay", -2), now: now), 3)
        XCTAssertEqual(Dringlichkeit.rank(due("pay", -22), now: now), 4)
        XCTAssertEqual(Dringlichkeit.rank(due("appear", -2), now: now), 4, "Ein verpasster Termin geht nicht vor Kommendes")
        XCTAssertEqual(Dringlichkeit.rank(nil, now: now), 4)
    }

    /// Der Fall aus dem Vergleich: „heute klären“ steht vor einer Zahlung in 17 Tagen.
    func testSafeDayOverComesBeforeLaterPayment() throws {
        let over = LetterCase(analysis: ScreenshotSupport.variant("payover", of: try demo()), pages: [], country: "DE")
        let later = try fixed("pay", inDays: 17)
        let today = try fixed("appear", inDays: 0)
        XCTAssertEqual(over.nextDue()?.isSafeDayOver(now: .now), true)
        XCTAssertEqual(Letters.sortedOpen([later, over]).first?.id, later.id, "bisherige Reihenfolge unverändert")
        XCTAssertEqual(Dringlichkeit.sorted([later, over], now: .now).map(\.id), [over.id, later.id])
        XCTAssertEqual(Dringlichkeit.sorted([later, over, today], now: .now).map(\.id), [today.id, over.id, later.id])
        let board = try XCTUnwrap(FristKalender.board(Dringlichkeit.sorted([later, over], now: .now), now: .now))
        XCTAssertEqual(board.letters.count, 2)
        XCTAssertNotNil(board.lead)
    }

    // MARK: Zeitraum

    /// Montag, 30. November 2026: Der 8. Januar passt in sechs Wochen, der 18. Januar nicht mehr.
    func testSixWeeksHoldTheNextDeadlines() throws {
        let first = letter(day(2026, 12, 4), "10:30")
        let all = [first, letter(day(2026, 12, 21)), letter(day(2027, 1, 8), "96 €"), letter(day(2027, 1, 18))]
        let board = try XCTUnwrap(FristKalender(letters: all, leadID: first.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertEqual(board.weeks.count, 6)
        XCTAssertTrue(board.weeks.allSatisfy { $0.count == 7 })
        XCTAssertEqual(board.letters.count, 3)
        XCTAssertEqual(board.band(inWeek: 0), 0...4, "heute bis Freitag in einem Zug")
        XCTAssertNil(board.band(inWeek: 1))
        XCTAssertEqual(columns(board, .line), ["2026-12-21", "2027-01-08"])
        XCTAssertEqual(columns(board, .block), [])
    }

    /// Über mehrere Wochen gibt es keinen Strich, nur heute und den Fristtag.
    func testLongPeriodMarksOnlyBothEnds() throws {
        let pay = letter(day(2027, 1, 8), "96 €")
        let board = try XCTUnwrap(FristKalender(letters: [pay], leadID: pay.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(board.weeks.count, 3)
        XCTAssertTrue(board.weeks.indices.allSatisfy { board.band(inWeek: $0) == nil })
        XCTAssertEqual(columns(board, .block), ["2026-12-22", "2027-01-08"])
        XCTAssertEqual(columns(board, .band), [])
        XCTAssertTrue(board.isBeforeLead(day(2026, 12, 30)))
        XCTAssertFalse(board.isBeforeLead(day(2027, 1, 9)))
    }

    /// Ist der Tag in der Überschrift vorbei, beginnt der Kalender dort. Eine nahe Frist geht aber nie dafür verloren.
    func testPastHeadlineDayIsShownWhenThereIsRoom() throws {
        let over = letter(day(2026, 12, 10))
        let near = letter(day(2027, 1, 8))
        let board = try XCTUnwrap(FristKalender(letters: [over, near], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(Letters.dayString(board.weeks[0][0], calendar: gregorian()), "2026-12-07")
        XCTAssertEqual(columns(board, .block), ["2026-12-10", "2026-12-22"])
        XCTAssertEqual(columns(board, .line), ["2027-01-08"])

        let far = letter(day(2027, 1, 25))
        let tight = try XCTUnwrap(FristKalender(letters: [over, far], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(Letters.dayString(tight.weeks[0][0], calendar: gregorian()), "2026-12-21")
        XCTAssertNil(tight.lead)
        XCTAssertEqual(tight.letters.map(\.id), [far.id])
    }

    func testEstimatedDayIsDashedAndHasNoBand() throws {
        let guess = letter(day(2026, 12, 4), estimated: true)
        let board = try XCTUnwrap(FristKalender(letters: [guess], leadID: guess.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertNil(board.band(inWeek: 0))
        XCTAssertEqual(columns(board, .dashed), ["2026-12-04"])
        XCTAssertEqual(columns(board, .block), ["2026-11-30"])
        XCTAssertEqual(board.weeks.count, FristKalender.minWeeks)
    }

    func testNoDayMeansNoCalendar() throws {
        XCTAssertNil(FristKalender(letters: [], leadID: nil, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertNil(FristKalender(letters: [letter(day(2027, 6, 1))], leadID: nil, today: day(2026, 11, 30), calendar: gregorian()))
        let undated = LetterCase(analysis: ScreenshotSupport.variant("scam", of: try demo()), pages: [], country: "DE")
        XCTAssertNil(undated.nextDue())
        XCTAssertNil(FristKalender.board([undated], now: .now))
    }

    func testWeekStartFollowsTheRegion() throws {
        let pay = letter(day(2026, 12, 4))
        for (firstWeekday, start, name) in [(2, "2026-11-30", "Mo"), (1, "2026-11-29", "So"), (7, "2026-11-28", "Sa")] {
            let calendar = gregorian(firstWeekday: firstWeekday)
            let board = try XCTUnwrap(FristKalender(letters: [pay], leadID: pay.id, today: day(2026, 12, 2), calendar: calendar))
            XCTAssertEqual(Letters.dayString(board.weeks[0][0], calendar: calendar), start)
            let names = board.weekdayNames(locale: Locale(identifier: "de_DE"))
            XCTAssertEqual(names.count, 7)
            XCTAssertTrue(names.first?.hasPrefix(name) == true, "\(names)")
        }
    }

    // MARK: Wort unter dem Tag

    func testWordShowsAmountOnlyWhenCertain() throws {
        let pay = try fixed("pay", inDays: 10, action: "412 € zahlen")
        let now = Date.now
        XCTAssertEqual(KalenderBrief(pay, now: now)?.text, Letters.shortMoney(412))
        let plain = try fixed("pay", inDays: 10)
        XCTAssertEqual(KalenderBrief(plain, now: now)?.text, T("day.pay"))
        let answer = try fixed("respond", inDays: 10)
        XCTAssertEqual(KalenderBrief(answer, now: now)?.text, T("day.respond"))
    }

    func testSuspiciousLetterNeverShowsAnAmount() throws {
        var analysis = ScreenshotSupport.variant("scam", of: try demo())
        let date = Calendar.current.date(byAdding: .day, value: 5, to: .now)!
        analysis.deadline.date = Letters.dayString(date)
        analysis.deadline.quote = "Zahlen Sie 490,00 € per Gutscheinkarte bis zum \(AppLang.printedDay(date))."
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let entry = try XCTUnwrap(KalenderBrief(item, now: .now))
        XCTAssertEqual(entry.text, T("day.check"))
        XCTAssertFalse(entry.spoken.contains("490"), entry.spoken)
    }
}
