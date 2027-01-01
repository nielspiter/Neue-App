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
        XCTAssertTrue(board.letters.contains { $0.id == later.id }, "Die nächste Frist steht immer im Kalender")
    }

    // MARK: Zeitraum

    private func starts(_ board: FristKalender) -> [String] {
        board.weeks.compactMap { $0.first }.map { Letters.dayString($0, calendar: gregorian()) }
    }

    private func months(_ board: FristKalender) -> [String] {
        board.monthDays.sorted().map { Letters.dayString($0, calendar: gregorian()) }
    }

    /// Montag, 30. November 2026: zwei Wochen, alles ab dem 14. Dezember steht nur in der Liste.
    func testTwoWeeksFromTheCurrentOne() throws {
        let first = letter(day(2026, 12, 4), "10:30")
        let all = [first, letter(day(2026, 12, 13)), letter(day(2026, 12, 14)), letter(day(2027, 1, 8), "96 €")]
        let board = try XCTUnwrap(FristKalender(letters: all, leadID: first.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertEqual(starts(board), ["2026-11-30", "2026-12-07"])
        XCTAssertFalse(board.hasGap)
        XCTAssertTrue(board.weeks.allSatisfy { $0.count == 7 })
        XCTAssertEqual(board.letters.map(\.id), all.prefix(2).map(\.id))
        XCTAssertEqual(board.band(inWeek: 0), 0...4, "heute bis Freitag in einem Zug")
        XCTAssertNil(board.band(inWeek: 1))
        XCTAssertEqual(columns(board, .line), ["2026-12-13"])
        XCTAssertEqual(columns(board, .block), [])
    }

    /// Nächste Frist später als zwei Wochen: die Woche von heute und die Woche der Frist, getrennt.
    func testLaterDeadlineShowsItsOwnWeek() throws {
        let pay = letter(day(2027, 1, 8), "96 €")
        let board = try XCTUnwrap(FristKalender(letters: [pay], leadID: pay.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(starts(board), ["2026-12-21", "2027-01-04"])
        XCTAssertTrue(board.hasGap)
        XCTAssertTrue(board.weeks.indices.allSatisfy { board.band(inWeek: $0) == nil })
        XCTAssertEqual(columns(board, .block), ["2026-12-22", "2027-01-08"])
        XCTAssertEqual(months(board), ["2026-12-21"], "den Januar nennt die Trennzeile „Woche ab 4. Januar“")
        XCTAssertFalse(board.weeks.indices.contains { board.hasWordAbove(inWeek: $0) })
        XCTAssertTrue(board.isBeforeLead(day(2026, 12, 30)))
        XCTAssertFalse(board.isBeforeLead(day(2027, 1, 9)))
    }

    /// Liegt die Überschrift zurück, geht die kommende Frist vor; der vergangene Tag steht dann in der Überschrift. Kommt nichts mehr,
    /// steht die Woche des vergangenen Tages vor der laufenden.
    func testPastHeadlineDayNeverHidesTheNextDeadline() throws {
        let over = letter(day(2026, 12, 10)), near = letter(day(2026, 12, 28))
        let board = try XCTUnwrap(FristKalender(letters: [over, near], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(starts(board), ["2026-12-21", "2026-12-28"])
        XCTAssertNil(board.lead)
        XCTAssertEqual(board.letters.map(\.id), [near.id])

        let alone = try XCTUnwrap(FristKalender(letters: [over], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(starts(alone), ["2026-12-07", "2026-12-21"])
        XCTAssertTrue(alone.hasGap)
        XCTAssertEqual(style(alone, day(2026, 12, 10)), FristKalender.DayStyle(isPast: true, line: .past))

        let lastWeek = letter(day(2026, 12, 18))
        let joined = try XCTUnwrap(FristKalender(letters: [lastWeek], leadID: lastWeek.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(starts(joined), ["2026-12-14", "2026-12-21"])
        XCTAssertFalse(joined.hasGap)
    }

    /// Jeder gezeigte Monat hat seinen Namen genau an seinem ersten gezeigten Tag, auch wenn dort ein Brief oder „heute“ steht.
    func testEveryMonthIsNamedOnce() throws {
        let visit = letter(day(2027, 1, 5), "10:30")
        let board = try XCTUnwrap(FristKalender(letters: [visit], leadID: visit.id, today: day(2027, 1, 1), calendar: gregorian()))
        XCTAssertEqual(months(board), ["2026-12-28", "2027-01-01"])
        // Der 1. ist heute: „Jan“ steht darunter, „heute“ darüber. Die zweite Woche braucht oben keinen Platz.
        XCTAssertTrue(board.putsWordAbove(board.weeks[0][4]))
        XCTAssertFalse(board.putsWordAbove(board.weeks[0][0]), "unter dem 28. steht nur „Dez“")
        XCTAssertTrue(board.hasWordAbove(inWeek: 0))
        XCTAssertFalse(board.hasWordAbove(inWeek: 1))
        let over = letter(day(2026, 12, 28))
        let past = try XCTUnwrap(FristKalender(letters: [over, visit], leadID: over.id, today: day(2027, 1, 1), calendar: gregorian()))
        XCTAssertEqual(months(past), ["2026-12-28", "2027-01-01"], "„Dez“ gehört zum 28., nicht zum 29.")
        XCTAssertTrue(past.putsWordAbove(past.weeks[0][0]), "der Betrag rückt über die 28")
        let us = gregorian(firstWeekday: 1)
        let american = try XCTUnwrap(FristKalender(letters: [visit], leadID: visit.id, today: day(2027, 1, 1), calendar: us))
        XCTAssertEqual(starts(american), ["2026-12-27", "2027-01-03"])
        XCTAssertEqual(months(american), ["2026-12-27", "2027-01-01"])
    }

    func testEstimatedDayIsDashedAndHasNoBand() throws {
        let guess = letter(day(2026, 12, 4), estimated: true)
        let board = try XCTUnwrap(FristKalender(letters: [guess], leadID: guess.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertNil(board.band(inWeek: 0))
        XCTAssertEqual(columns(board, .dashed), ["2026-12-04"])
        XCTAssertEqual(columns(board, .block), ["2026-11-30"])
        XCTAssertEqual(board.weeks.count, 2)
        XCTAssertFalse(board.hasGap)
    }

    func testNoDayMeansNoCalendar() throws {
        XCTAssertNil(FristKalender(letters: [], leadID: nil, today: day(2026, 11, 30), calendar: gregorian()))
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

    // MARK: Aussehen der Tage

    private func style(_ board: FristKalender, _ date: Date) -> FristKalender.DayStyle? {
        for week in board.weeks.indices {
            for column in 0..<7 where Letters.dayString(board.weeks[week][column], calendar: gregorian()) == Letters.dayString(date, calendar: gregorian()) {
                return board.style(week: week, column: column)
            }
        }
        return nil
    }

    /// Vorbei ist nie gelb, heute hat einen Ring, und leere Tage sehen alle gleich aus.
    func testPastAndTodayLookDifferent() throws {
        let over = letter(day(2026, 12, 29)), near = letter(day(2027, 1, 8))
        let board = try XCTUnwrap(FristKalender(letters: [over, near], leadID: over.id, today: day(2026, 12, 31), calendar: gregorian()))
        XCTAssertEqual(style(board, day(2026, 12, 29)), FristKalender.DayStyle(isPast: true, line: .past))
        XCTAssertEqual(style(board, day(2026, 12, 31)), FristKalender.DayStyle(hasRing: true))
        XCTAssertEqual(style(board, day(2027, 1, 8)), FristKalender.DayStyle(line: .marker))
        for date in [day(2027, 1, 1), day(2027, 1, 2), day(2027, 1, 3), day(2027, 1, 5)] {
            XCTAssertEqual(style(board, date), FristKalender.DayStyle())
        }
    }

    func testTodayIsYellowOnlyWithItsOwnDeadline() throws {
        let now = day(2026, 11, 30)
        let due = letter(now), friday = letter(day(2026, 12, 4))
        let own = try XCTUnwrap(FristKalender(letters: [due], leadID: due.id, today: now, calendar: gregorian()))
        XCTAssertEqual(style(own, now), FristKalender.DayStyle(isFilled: true, hasRing: true))
        let band = try XCTUnwrap(FristKalender(letters: [friday], leadID: friday.id, today: now, calendar: gregorian()))
        XCTAssertEqual(style(band, now), FristKalender.DayStyle(isOnBand: true, hasRing: true))
        XCTAssertEqual(style(band, day(2026, 12, 4)), FristKalender.DayStyle(isOnBand: true))
    }

    // MARK: Überschrift

    private func inLanguage(_ code: String, _ body: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set(code, forKey: AppLang.key)
        try body()
    }

    /// Nach dem sicheren Tag klingt nichts mehr offen, und nichts heißt „zu spät“.
    func testSafeDayOverSaysTodayFirst() throws {
        let over = LetterCase(analysis: ScreenshotSupport.variant("payover", of: try demo()), pages: [], country: "DE")
        let due = try XCTUnwrap(over.nextDue())
        try inLanguage("de") {
            let text = try XCTUnwrap(SafeDayOver(over, now: .now))
            XCTAssertEqual(text.today, "Heute klären")
            XCTAssertEqual(text.day, "Die Frist kann am \(due.date.dayMonth) geendet haben.")
            XCTAssertEqual(text.why, T("over.why"))
            XCTAssertTrue(try XCTUnwrap(text.why).hasPrefix("Vielleicht"), "keine Zusage")
            XCTAssertEqual(text.what, Headline(over, now: .now).what)
            let spoken = try XCTUnwrap(KalenderBrief(over, now: .now)).spoken
            XCTAssertTrue(spoken.hasPrefix("Heute klären."), spoken)
            XCTAssertFalse(spoken.contains("Bis "), spoken)
            for word in ["zu spät", "abgelaufen", "verpasst"] { XCTAssertFalse(spoken.contains(word), spoken) }
        }
        over.receivedAt = .now
        XCTAssertNil(SafeDayOver(over, now: .now)?.why, "Der Ankunftstag ist schon angegeben")
        XCTAssertNil(SafeDayOver(try fixed("pay", inDays: 3), now: .now), "noch offen")
        XCTAssertNil(SafeDayOver(try fixed("pay", inDays: -3), now: .now), "festes Datum: kein sicherer Tag")
    }

    /// Alle sieben Wochentage mit dem richtigen Vorwort, Sonntag (29. November 2026) zuerst.
    func testWeekdayHeadlineIsRightInEveryLanguage() {
        let wanted: [String: [String]] = [
            "de": ["Am Sonntag", "Am Montag", "Am Dienstag", "Am Mittwoch", "Am Donnerstag", "Am Freitag", "Am Samstag"],
            "en": ["On Sunday", "On Monday", "On Tuesday", "On Wednesday", "On Thursday", "On Friday", "On Saturday"],
            "fr": ["Dimanche", "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi"],
            "es": ["El domingo", "El lunes", "El martes", "El miércoles", "El jueves", "El viernes", "El sábado"],
            "it": ["Domenica", "Lunedì", "Martedì", "Mercoledì", "Giovedì", "Venerdì", "Sabato"],
            "pt": ["No domingo", "Na segunda-feira", "Na terça-feira", "Na quarta-feira", "Na quinta-feira", "Na sexta-feira", "No sábado"],
            "nl": ["Op zondag", "Op maandag", "Op dinsdag", "Op woensdag", "Op donderdag", "Op vrijdag", "Op zaterdag"],
            "pl": ["W niedzielę", "W poniedziałek", "We wtorek", "W środę", "W czwartek", "W piątek", "W sobotę"]
        ]
        let calendar = gregorian()
        for (language, names) in wanted {
            inLanguage(language) {
                for (index, name) in names.enumerated() {
                    let date: Date = calendar.date(byAdding: .day, value: index, to: day(2026, 11, 29))!
                    let now: Date = calendar.date(byAdding: .day, value: -3, to: date)!
                    let due = DueDate(kind: "appear", date: date, isOpen: false)
                    XCTAssertEqual(Headline.when(due, now: now, calendar: calendar), name, language)
                }
            }
        }
    }

    // MARK: Erstes Bild

    /// Kein Brief steht halb unter der Fußzeile. Passt alles, bleibt kein Platz für „Weitere Briefe“ frei.
    func testListNeverCutsALetterAtTheFooter() {
        let edge = PostFold(limit: 200, next: 200)
        func tops(_ heights: [CGFloat]) -> [CGFloat] {
            FoldStack.tops(heights: heights, fold: FoldStack.fold(edge, leaving: 24, for: heights), gap: .greatestFiniteMagnitude)
        }
        XCTAssertEqual(tops([100, 100]), [0, 100], "alles passt")
        XCTAssertEqual(tops([100, 70, 80]), [0, 100, 200], "der dritte beginnt ganz darunter")
        XCTAssertEqual(tops([100, 90, 80]), [0, 200, 290], "der zweite läge unter dem Hinweis")
        XCTAssertNil(FoldStack.fold(nil, leaving: 24, for: [100]))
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
