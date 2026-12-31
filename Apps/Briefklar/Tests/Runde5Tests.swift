import XCTest
import SwiftData
import SwiftUI
import UIKit
import PhotoCore
@testable import Briefklar

/// Funktionsprüfung Runde 5: Fristrechnung, Termine, Erinnerungen, Löschen, Sprache.
/// Die erwarteten Tage sind mit einem zweiten, unabhängigen Rechenweg (Python) nachgerechnet.
@MainActor
final class Runde5Tests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    private func end(_ start: Date, _ amount: Int, _ unit: String, _ country: String, official: Bool = false) -> DateComponents? {
        DeadlineRules.end(start: start, amount: amount, unit: unit, country: country, isOfficial: official, calendar: calendar)
            .map { calendar.dateComponents([.year, .month, .day], from: $0.date) }
    }

    // MARK: Fristrechnung

    func testMonthEndsAndAustrianOfficeDays() {
        // 31. Januar + 1 Monat = letzter Februartag; 2027 ein Sonntag, 2028 ein Dienstag.
        XCTAssertEqual(end(day(2027, 1, 31), 1, "months", "DE"), DateComponents(year: 2027, month: 3, day: 1))
        XCTAssertEqual(end(day(2028, 1, 31), 1, "months", "DE"), DateComponents(year: 2028, month: 2, day: 29))
        // Österreich, Behörde: 24. Dezember und Karfreitag verschieben, bei Privaten nicht.
        XCTAssertEqual(end(day(2026, 11, 24), 1, "months", "AT", official: true), DateComponents(year: 2026, month: 12, day: 28))
        XCTAssertEqual(end(day(2026, 11, 24), 1, "months", "AT"), DateComponents(year: 2026, month: 12, day: 24))
        XCTAssertEqual(end(day(2027, 2, 26), 1, "months", "AT", official: true), DateComponents(year: 2027, month: 3, day: 30))
        XCTAssertEqual(end(day(2026, 11, 24), 1, "months", "DE", official: true), DateComponents(year: 2026, month: 12, day: 24))
    }

    func testAbsurdPeriodNeverCrashes() throws {
        var deadline = try demo().deadline
        deadline.periodAmount = 1e300
        XCTAssertFalse(deadline.hasPeriod)
        let plan = DeadlineRules.plan(for: deadline, letterDate: day(2026, 11, 20), receivedAt: nil, country: "DE", calendar: calendar)
        XCTAssertNil(plan.date)
        XCTAssertNil(end(day(2026, 1, 1), 100_000, "months", "DE"))
    }

    func testPeriodIsReadFromTheSentence() {
        func period(_ quote: String) -> [QuotePeriod.Period] { QuotePeriod.periods(in: quote) }
        XCTAssertEqual(period("innerhalb eines Monats nach Bekanntgabe"), [.init(amount: 1, unit: "months")])
        XCTAssertEqual(period("binnen zwei (2) Wochen"), [.init(amount: 2, unit: "weeks")])
        XCTAssertEqual(period("eine 14-tägige Frist"), [.init(amount: 14, unit: "days")])
        XCTAssertEqual(period("innerhalb von dreißig Tagen"), [.init(amount: 30, unit: "days")])
        XCTAssertEqual(period("binnen Monatsfrist"), [.init(amount: 1, unit: "months")])
        XCTAssertEqual(period("within one month"), [.init(amount: 1, unit: "months")])
        XCTAssertEqual(period("dans un délai de deux mois"), [.init(amount: 2, unit: "months")])
        XCTAssertEqual(period("entro trenta giorni"), [.init(amount: 30, unit: "days")])
        XCTAssertTrue(period("Zahlen Sie bis zum 14.12.2026.").isEmpty)
        XCTAssertTrue(QuotePeriod.Period(amount: 14, unit: "days").matches(.init(amount: 2, unit: "weeks")))
        XCTAssertFalse(QuotePeriod.Period(amount: 1, unit: "months").matches(.init(amount: 4, unit: "weeks")))
        XCTAssertTrue(QuotePeriod.countsWorkdays("innerhalb von drei Werktagen"))
        XCTAssertFalse(QuotePeriod.countsWorkdays("innerhalb von drei Tagen"))
    }

    /// Meldet die KI einen anderen Zeitraum als der Satz, gilt das frühere Ende, und die Frist bleibt offen.
    func testWrongPeriodShowsTheEarlierEndAsOpen() throws {
        var deadline = try demo().deadline
        deadline.quote = "Der Widerspruch ist innerhalb von zwei Wochen nach Bekanntgabe einzulegen."
        let plan = DeadlineRules.plan(for: deadline, letterDate: nil, receivedAt: day(2026, 12, 1), country: "DE", calendar: calendar)
        XCTAssertTrue(plan.periodDiffers)
        XCTAssertTrue(plan.isEstimated)
        XCTAssertEqual(plan.date.map { calendar.component(.day, from: $0) }, 15)
        deadline.quote = "Der Widerspruch ist innerhalb eines Monats nach Bekanntgabe einzulegen."
        XCTAssertFalse(DeadlineRules.plan(for: deadline, letterDate: nil, receivedAt: day(2026, 12, 1), country: "DE", calendar: calendar).periodDiffers)
    }

    /// Nach bestätigtem Ankunftstag kann der Nutzer auch eine Frist mit unsicherem Zeitraum bestätigen.
    func testUserCanConfirmAfterReceipt() throws {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.quote = "Zahlen Sie innerhalb von zwei Wochen."
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        item.confirmReceipt(day(2026, 12, 1))
        XCTAssertTrue(item.deadlineIsOpen)
        item.setDeadline(item.deadline)
        XCTAssertFalse(item.deadlineIsOpen)
    }

    /// Die Rechnung wandert nicht mit dem Kalender: Sie hängt nur am Briefdatum, nicht mehr am heutigen Tag.
    func testDeadlineStaysWhereItWasSaved() throws {
        var analysis = try demo()
        analysis.letterDate = Letters.dayString(Date.now)
        analysis.otherDeadlinesRaw = nil
        let item = LetterCase(analysis: analysis, pages: [], country: "DE")
        let plan = item.rule(for: analysis.deadline, in: analysis)
        XCTAssertEqual(plan.date, item.deadline)
        let later = DeadlineRules.plan(for: analysis, receivedAt: nil, country: "DE", now: Date.now.addingTimeInterval(3 * 86_400))
        XCTAssertEqual(later.date, item.deadline)
    }

    func testFormalDeliveryUsesNoFourDayRule() {
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "police"), 1)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "authority", quote: "zwei Wochen nach Zustellung"), 1)
        XCTAssertEqual(DeadlineRules.receiptOffsetDays(country: "DE", senderKind: "authority", quote: "einen Monat nach Bekanntgabe"), 4)
    }

    // MARK: Termine

    func testTimeOnlyWhenClear() {
        XCTAssertEqual(ClockTime.find(in: "Bitte kommen Sie am 28.12.2026 um 10:30 Uhr, Zimmer 214."), ClockTime(hour: 10, minute: 30))
        XCTAssertEqual(ClockTime.find(in: "am 28.12.2026, 9 Uhr"), ClockTime(hour: 9, minute: 0))
        XCTAssertEqual(ClockTime.find(in: "le 28.12.2026 à 14h30"), ClockTime(hour: 14, minute: 30))
        for quote in ["von 8 bis 12 Uhr", "10:30-11:30", "am 28.12.2026", "um 9 Uhr oder 11 Uhr"] {
            XCTAssertNil(ClockTime.find(in: quote), quote)
        }
    }

    func testAppointmentReachesReminderAndCalendar() throws {
        let morning = ClockTime(hour: 10, minute: 30)
        let due = [DueDate(kind: "appear", date: day(2026, 12, 28), isOpen: false, time: morning)]
        let fires = ReminderPlan.fires(id: UUID(), dueDates: due, now: day(2026, 12, 1), calendar: calendar)
        XCTAssertEqual(fires.map(\.date), [day(2026, 12, 25, 9), day(2026, 12, 27, 9), day(2026, 12, 28, 7)])
        XCTAssertTrue(fires.allSatisfy(\.isAppointment))
        XCTAssertEqual(ReminderPlan.text(fires[2], title: "X"), T("notify.day.appear", "X"))
        XCTAssertEqual(ReminderPlan.heading(fires[0]), T("notify.title.appear"))
        let timed = CalendarSheet.span(date: day(2026, 12, 28), time: morning, calendar: calendar)
        XCTAssertFalse(timed.isAllDay)
        XCTAssertEqual(calendar.dateComponents([.hour, .minute], from: timed.start), DateComponents(hour: 10, minute: 30))
        XCTAssertEqual(timed.end.timeIntervalSince(timed.start), 3600)
        XCTAssertTrue(CalendarSheet.span(date: day(2026, 12, 28), time: nil, calendar: calendar).isAllDay)
    }

    func testOwnDateDropsThePrintedTime() throws {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.kind = "appear"
        analysis.deadline.basis = "fixed_date"
        analysis.deadline.date = "2026-12-28"
        analysis.deadline.quote = "Bitte kommen Sie am 28.12.2026 um 10:30 Uhr."
        let item = LetterCase(analysis: analysis, pages: [])
        XCTAssertEqual(item.mainTime, ClockTime(hour: 10, minute: 30))
        XCTAssertEqual(item.dueDates.first?.time, item.mainTime)
        item.setDeadline(Letters.parseDay("2026-12-30"))
        XCTAssertNil(item.mainTime)
        XCTAssertNil(item.dueDates.first?.time)
        XCTAssertEqual(Letters.countdownText(0, isAppointment: true), T("deadline.today.appear"))
    }

    // MARK: Erinnern und Löschen

    func testDeletedLetterPlansNothing() async throws {
        let box = try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let item = LetterCase(analysis: try demo(), pages: [])
        // Noch nicht oder nicht mehr gespeichert: keine Mitteilung.
        let state = await ReminderPlan.sync(item)
        XCTAssertEqual(state, .nothing)
        withExtendedLifetime(box) {}
    }

    func testDeleteAllResetsLanguage() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? "") }
        AppLang.choose("pl")
        XCTAssertEqual(AppLang.selected, "pl")
        XCTAssertEqual(CoreText.current("common.close"), "Zamknij")
        let box = try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        AllData.delete(in: box.mainContext)
        XCTAssertEqual(AppLang.selected, "")
    }

    // MARK: Prüfungen und Vorlagen

    func testIBANLengthPerCountry() {
        // Gültige Prüfziffer allein reicht nicht: Eine deutsche IBAN hat 22 Stellen.
        XCTAssertTrue(IBANCheck.isValid("AT61 1904 3002 3457 3201"))
        XCTAssertTrue(IBANCheck.isValid("CH93 0076 2011 6238 5295 7"))
        XCTAssertFalse(IBANCheck.isValid("DE89 3704 0044 0532 0130 0"))
    }

    func testCautionFitsTheTemplate() throws {
        var analysis = try demo()
        XCTAssertEqual(ReplyTemplates.caution(.extensionRequest, analysis: analysis), T("writer.note.noExtension"))
        XCTAssertEqual(ReplyTemplates.caution(.objection, analysis: analysis), T("writer.note.form"))
        XCTAssertNil(ReplyTemplates.caution(.documents, analysis: analysis))
        analysis.letterType = "request"
        analysis.otherDeadlinesRaw = nil
        XCTAssertNil(ReplyTemplates.caution(.extensionRequest, analysis: analysis))
    }

    // MARK: Gestaltung

    /// Über Knopf und Leiste steht beim Öffnen nie eine halbe Zeile, und nie bleibt dafür fast das ganze erste Bild leer.
    func testNoHalfRowAboveTheButton() throws {
        let fold = try XCTUnwrap(PostFold.make(page: 700, above: 60, foot: 76))
        XCTAssertEqual(fold, PostFold(limit: 532, next: 564))
        XCTAssertEqual(FoldStack.tops(heights: [300, 200, 80, 80], fold: fold), [0, 300, 564, 644])
        XCTAssertEqual(FoldStack.tops(heights: [100, 900], fold: fold), [0, 100])
        XCTAssertEqual(FoldStack.tops(heights: [300, 400], fold: nil), [0, 300])
        // Kleines iPhone, Einstieg und Bezahlseite: Dort darf die Lücke größer sein.
        let edge = PostFold(limit: 500, next: 500)
        XCTAssertEqual(FoldStack.tops(heights: [300, 260, 80], fold: edge, gap: .greatestFiniteMagnitude), [0, 500, 760])
        XCTAssertNil(PostFold.make(page: 0, above: 60))
    }

    /// Im Ergebnis stehen zwei bis drei Sätze der Erklärung.
    func testResultShowsTwoOrThreeSentences() {
        XCTAssertEqual(Letters.firstSentences("Eins ist da. Zwei ist da. Drei ist da. Vier ist da."), "Eins ist da. Zwei ist da. Drei ist da.")
        XCTAssertEqual(Letters.firstSentences("Nur ein Satz."), "Nur ein Satz.")
    }

    func testFontsAreInTheApp() {
        XCTAssertNotNil(UIFont(name: PostFont.regular, size: 17))
        XCTAssertNotNil(UIFont(name: PostFont.bold, size: 17))
    }

    func testColorsAreReadableInBothModes() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for paper in [Palette.surface, Palette.field] {
                for ink in [Palette.ink, Palette.soft] {
                    XCTAssertGreaterThanOrEqual(Theme.contrast(ink, paper, style: style), 4.5)
                }
            }
            XCTAssertGreaterThanOrEqual(Theme.contrast(Palette.onInk, Palette.button, style: style), 4.5)
            XCTAssertGreaterThanOrEqual(Theme.contrast(Palette.markerInk, Palette.marker, style: style), 4.5)
        }
    }
}
