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
        board.days.indices.filter { board.mark($0) == mark }.map { Letters.dayString(board.days[$0], calendar: gregorian()) }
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
        XCTAssertTrue(board.letters.contains { $0.id == later.id }, "Die nächste Frist steht immer im Streifen")
    }

    // MARK: Zeitraum

    private func shown(_ board: FristKalender) -> [String] {
        board.days.map { Letters.dayString($0, calendar: gregorian()) }
    }

    private func months(_ board: FristKalender) -> [String] {
        board.monthDays.sorted().map { Letters.dayString($0, calendar: gregorian()) }
    }

    /// Montag, 30. November 2026: sieben Tage ab heute, alles ab dem 7. Dezember steht nur in der Liste.
    func testSevenDaysFromToday() throws {
        let first = letter(day(2026, 12, 4), "10:30")
        let all = [first, letter(day(2026, 12, 6)), letter(day(2026, 12, 7)), letter(day(2027, 1, 8), "96 €")]
        let board = try XCTUnwrap(FristKalender(letters: all, leadID: first.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertEqual(shown(board), ["2026-11-30", "2026-12-01", "2026-12-02", "2026-12-03", "2026-12-04", "2026-12-05", "2026-12-06"])
        XCTAssertNil(board.daysLeft)
        XCTAssertEqual(board.letters.map(\.id), all.prefix(2).map(\.id))
        XCTAssertEqual(board.band, 0...4, "heute bis Freitag in einem Zug")
        XCTAssertEqual(columns(board, .line), ["2026-12-06"])
        XCTAssertEqual(columns(board, .block), [])
        // Auch über das Wochenende hinweg in einem Zug.
        let tuesday = letter(day(2026, 12, 8))
        let across = try XCTUnwrap(FristKalender(letters: [tuesday], leadID: tuesday.id, today: day(2026, 12, 4), calendar: gregorian()))
        XCTAssertEqual(across.band, 0...4)
    }

    /// Nächste Frist später als sieben Tage: heute, die Lücke mit der Zahl der Tage und der Termin.
    func testLaterDeadlineIsShownAfterAGap() throws {
        let pay = letter(day(2027, 1, 8), "96 €")
        let board = try XCTUnwrap(FristKalender(letters: [pay], leadID: pay.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(shown(board), ["2026-12-22", "2026-12-23", "2026-12-24", "2027-01-07", "2027-01-08"])
        XCTAssertEqual(board.daysLeft, 17)
        XCTAssertNil(board.band, "kein Strich über fehlende Tage")
        XCTAssertEqual(columns(board, .block), ["2026-12-22", "2027-01-08"])
        XCTAssertEqual(months(board), ["2026-12-22", "2027-01-07"])
        // Die Grenze: am siebten Tag danach beginnt die Lücke, und kein Tag steht doppelt da.
        let week = letter(day(2026, 12, 29)), six = letter(day(2026, 12, 28))
        let far = try XCTUnwrap(FristKalender(letters: [week], leadID: week.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(shown(far), ["2026-12-22", "2026-12-23", "2026-12-24", "2026-12-28", "2026-12-29"])
        XCTAssertEqual(far.daysLeft, 7)
        let close = try XCTUnwrap(FristKalender(letters: [six], leadID: six.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertNil(close.daysLeft)
        XCTAssertEqual(close.band, 0...6)
    }

    /// Liegt die Überschrift zurück, geht die kommende Frist vor; der vergangene Tag steht dann in der Überschrift. Kommt nichts mehr,
    /// gibt es keinen Streifen, aber weiter die neue Seite.
    func testPastHeadlineDayNeverHidesTheNextDeadline() throws {
        let over = letter(day(2026, 12, 10)), near = letter(day(2026, 12, 28))
        let board = try XCTUnwrap(FristKalender(letters: [over, near], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(shown(board).first, "2026-12-22")
        XCTAssertEqual(shown(board).last, "2026-12-28")
        XCTAssertNil(board.lead)
        XCTAssertNil(board.band)
        XCTAssertEqual(board.letters.map(\.id), [near.id])

        let alone = try XCTUnwrap(FristKalender(letters: [over], leadID: over.id, today: day(2026, 12, 22), calendar: gregorian()))
        XCTAssertEqual(shown(alone), [])
        XCTAssertTrue(alone.letters.isEmpty)
    }

    /// Jeder gezeigte Monat hat seinen Namen genau an seinem ersten gezeigten Tag, auch wenn dort ein Brief oder „heute“ steht.
    func testEveryMonthIsNamedOnce() throws {
        let visit = letter(day(2027, 1, 2), "10:30")
        let board = try XCTUnwrap(FristKalender(letters: [visit], leadID: visit.id, today: day(2026, 12, 30), calendar: gregorian()))
        XCTAssertEqual(months(board), ["2026-12-30", "2027-01-01"])
        let own = letter(day(2027, 1, 1))
        let today = try XCTUnwrap(FristKalender(letters: [own], leadID: own.id, today: day(2027, 1, 1), calendar: gregorian()))
        XCTAssertEqual(months(today), ["2027-01-01"])
        let year = letter(day(2027, 12, 30))
        let later = try XCTUnwrap(FristKalender(letters: [year], leadID: year.id, today: day(2026, 12, 28), calendar: gregorian()))
        XCTAssertEqual(months(later), ["2026-12-28", "2027-12-29"], "derselbe Monat ein Jahr später")
    }

    func testEstimatedDayIsDashedAndHasNoBand() throws {
        let guess = letter(day(2026, 12, 4), estimated: true)
        let board = try XCTUnwrap(FristKalender(letters: [guess], leadID: guess.id, today: day(2026, 11, 30), calendar: gregorian()))
        XCTAssertNil(board.band)
        XCTAssertEqual(columns(board, .dashed), ["2026-12-04"])
        XCTAssertEqual(columns(board, .block), ["2026-11-30"])
        XCTAssertEqual(board.days.count, 7)
        XCTAssertNil(board.daysLeft)
    }

    func testNoDayMeansNoCalendar() throws {
        XCTAssertNil(FristKalender(letters: [], leadID: nil, today: day(2026, 11, 30), calendar: gregorian()))
        let undated = LetterCase(analysis: ScreenshotSupport.variant("scam", of: try demo()), pages: [], country: "DE")
        XCTAssertNil(undated.nextDue())
        XCTAssertNil(FristKalender.board([undated], now: .now))
    }

    /// Der Streifen beginnt in jeder Region mit heute, und über jeder Zahl steht ihr richtiger Wochentag.
    func testStripStartsTodayInEveryRegion() throws {
        let pay = letter(day(2026, 12, 4))
        for firstWeekday in [2, 1, 7] {
            let calendar = gregorian(firstWeekday: firstWeekday)
            let board = try XCTUnwrap(FristKalender(letters: [pay], leadID: pay.id, today: day(2026, 12, 2), calendar: calendar))
            XCTAssertEqual(shown(board).first, "2026-12-02")
            let names = board.days.map { board.weekdayName($0, locale: Locale(identifier: "de_DE")) }
            for (name, wanted) in zip(names, ["Mi", "Do", "Fr", "Sa", "So", "Mo", "Di"]) { XCTAssertTrue(name.hasPrefix(wanted), "\(names)") }
            XCTAssertEqual(names.count, 7)
        }
    }

    // MARK: Aussehen der Tage

    private func style(_ board: FristKalender, _ date: Date) -> FristKalender.DayStyle? {
        board.days.firstIndex { Letters.dayString($0, calendar: gregorian()) == Letters.dayString(date, calendar: gregorian()) }.map { board.style($0) }
    }

    /// Vergangenes steht nie im Streifen, heute hat einen Ring, und leere Tage sehen alle gleich aus.
    func testPastAndTodayLookDifferent() throws {
        let over = letter(day(2026, 12, 29)), near = letter(day(2027, 1, 5))
        let board = try XCTUnwrap(FristKalender(letters: [over, near], leadID: over.id, today: day(2026, 12, 31), calendar: gregorian()))
        XCTAssertNil(style(board, day(2026, 12, 29)))
        XCTAssertEqual(style(board, day(2026, 12, 31)), FristKalender.DayStyle(hasRing: true))
        XCTAssertEqual(style(board, day(2027, 1, 5)), FristKalender.DayStyle(line: .marker))
        for date in [day(2027, 1, 1), day(2027, 1, 2), day(2027, 1, 3), day(2027, 1, 6)] {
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
            let day: String = due.date.dayMonth.replacingOccurrences(of: " ", with: "\u{00A0}")
            XCTAssertEqual(text.sentence, "Die Frist kann am \(day) geendet haben.", "Tag und Monat nie getrennt")
            XCTAssertEqual(text.maybe, "Vielleicht hast du noch Zeit: Es zählt, wann der Brief ankam.", "keine Zusage")
            XCTAssertEqual(text.what, Headline(over, now: .now).what)
            let spoken = try XCTUnwrap(KalenderBrief(over, now: .now)).spoken
            XCTAssertTrue(spoken.hasPrefix("Heute klären."), spoken)
            XCTAssertEqual(spoken, [text.today + ".", text.sentence, text.maybe ?? "", over.sender.isEmpty ? text.what : over.sender + ": " + text.what].joined(separator: " "))
            XCTAssertFalse(spoken.contains("Bis "), spoken)
            for word in ["zu spät", "abgelaufen", "verpasst"] { XCTAssertFalse(spoken.contains(word), spoken) }
        }
        over.receivedAt = .now
        XCTAssertEqual(SafeDayOver(over, now: .now)?.sentence.replacingOccurrences(of: "\u{00A0}", with: " "), T("over.day", due.date.dayMonth), "Das Risiko steht immer da")
        XCTAssertNil(SafeDayOver(over, now: .now)?.maybe, "Der Ankunftstag ist schon angegeben")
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

    /// Kein Brief steht halb unter der Menüleiste. Passt alles, bleibt kein Platz für „Weitere Briefe“ frei.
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
