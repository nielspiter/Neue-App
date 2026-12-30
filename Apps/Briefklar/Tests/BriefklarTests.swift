import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Briefklar

final class BriefklarTests: XCTestCase {
    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.sender.kind, "tax_office")
        XCTAssertEqual(analysis.steps.count, 3)
        XCTAssertEqual(analysis.urgencyLevel, .medium)
        XCTAssertTrue(analysis.reply.needed)
        XCTAssertNotNil(analysis.deadlineDate)
    }

    /// Das Beispiel altert nicht: Der Brief ist eine Woche alt, die Frist liegt gerechnet in der Zukunft.
    func testDemoDataMovesDeadlineIntoFuture() throws {
        let data = try XCTUnwrap(BriefklarApp.demoData())
        let analysis = try JSONDecoder().decode(LetterAnalysis.self, from: data)
        let letterDate = try XCTUnwrap(analysis.dateOfLetter)
        XCTAssertEqual(Letters.daysLeft(until: letterDate), -7)
        let deadline = try XCTUnwrap(LetterCase(analysis: analysis, pages: []).deadline)
        XCTAssertTrue((20...36).contains(Letters.daysLeft(until: deadline)))
        XCTAssertFalse(analysis.reply.body.contains("20.11.2026"))
    }

    func testParseDay() {
        XCTAssertNotNil(Letters.parseDay("2026-12-24"))
        XCTAssertNil(Letters.parseDay(""))
        XCTAssertNil(Letters.parseDay("24.12.2026"))
        XCTAssertNil(Letters.parseDay("2026-13-01"))
        XCTAssertNil(Letters.parseDay("2026-02-31"))
        let date = Letters.parseDay("2026-02-03")!
        XCTAssertEqual(Letters.dayString(date), "2026-02-03")
    }

    func testDaysLeft() {
        let now = Letters.parseDay("2026-11-27")!
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-11-27")!, now: now), 0)
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-12-04")!, now: now), 7)
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-11-25")!, now: now), -2)
    }

    func testStepsCompleteUndoAndReopen() throws {
        let item = LetterCase(analysis: try demo(), pages: [])
        item.completeStep()
        item.completeStep()
        XCTAssertEqual(item.completedSteps, 2)
        item.undoStep()
        XCTAssertEqual(item.completedSteps, 1)
        XCTAssertFalse(item.isClosed)
        item.completeStep()
        item.completeStep()
        XCTAssertTrue(item.isClosed)
        item.reopen()
        XCTAssertFalse(item.isClosed)
        XCTAssertEqual(item.completedSteps, 2)
    }

    func testUnusableWhenNoLetter() throws {
        var analysis = try demo()
        analysis.isLetter = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testAdviceCentersPerCountry() {
        let de = AdviceCenters.list(topic: "debt", level: "lawyer", country: "DE")
        XCTAssertTrue(de.contains { $0.url?.host == "www.meine-schulden.de" })
        XCTAssertTrue(de.contains { $0.url?.host == "anwaltauskunft.de" })
        let at = AdviceCenters.list(topic: "tenancy", level: "advice_center", country: "AT")
        XCTAssertTrue(at.contains { $0.name == "Arbeiterkammer" })
        XCTAssertFalse(AdviceCenters.all(country: "DE").isEmpty)
        XCTAssertEqual(Set(AdviceCenters.all(country: "DE").map(\.name)).count, AdviceCenters.all(country: "DE").count)
    }

    // MARK: Runde 1: Fristen auf dem Gerät

    private var berlin: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ text: String) -> Date {
        var c = DateComponents()
        let p = text.split(separator: "-").map { Int($0)! }
        c.year = p[0]; c.month = p[1]; c.day = p[2]; c.hour = 12
        return berlin.date(from: c)!
    }

    func testOneMonthAfterReceipt() throws {
        // Angekommen Di 24.11.2026 + 1 Monat = Do 24.12.2026
        let end = try XCTUnwrap(DeadlineRules.end(start: day("2026-11-24"), amount: 1, unit: "months", calendar: berlin))
        XCTAssertEqual(berlin.dateComponents([.year, .month, .day], from: end.date), DateComponents(year: 2026, month: 12, day: 24))
        XCTAssertFalse(end.movedFromWeekend)
    }

    func testWeekendMovesToMonday() throws {
        // Fr 4.12.2026 + 2 Wochen = Fr 18.12.; Sa 5.12. + 14 Tage = Sa 19.12. -> Mo 21.12.
        let end = try XCTUnwrap(DeadlineRules.end(start: day("2026-12-05"), amount: 14, unit: "days", calendar: berlin))
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: end.date), DateComponents(month: 12, day: 21))
        XCTAssertTrue(end.movedFromWeekend)
    }

    func testEasterSunday() {
        XCTAssertEqual(Holidays.easterSunday(year: 2027, calendar: berlin).map { berlin.dateComponents([.month, .day], from: $0) },
                       DateComponents(month: 3, day: 28))
        XCTAssertEqual(Holidays.easterSunday(year: 2026, calendar: berlin).map { berlin.dateComponents([.month, .day], from: $0) },
                       DateComponents(month: 4, day: 5))
    }

    func testHolidaysMoveToNextWorkingDay() throws {
        // 26.2.2027 + 1 Monat = Fr 26.3.2027 (Karfreitag) -> Sa, So, Mo Ostermontag -> Di 30.3.
        let de = try XCTUnwrap(DeadlineRules.end(start: day("2027-02-26"), amount: 1, unit: "months", country: "DE", calendar: berlin))
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: de.date), DateComponents(month: 3, day: 30))
        XCTAssertTrue(de.movedFromWeekend)
        // In der Schweiz ist Karfreitag nicht landesweit frei: bleibt beim Freitag (nie zu spät).
        let ch = try XCTUnwrap(DeadlineRules.end(start: day("2027-02-26"), amount: 1, unit: "months", country: "CH", calendar: berlin))
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: ch.date), DateComponents(month: 3, day: 26))
        // 3. Oktober 2028 ist ein Dienstag: DE -> Mi 4.10.
        let unity = try XCTUnwrap(DeadlineRules.end(start: day("2028-09-19"), amount: 2, unit: "weeks", country: "DE", calendar: berlin))
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: unity.date), DateComponents(month: 10, day: 4))
    }

    func testSuggestedReceiptPerCountry() {
        let letter = day("2026-11-20")
        let now = day("2026-12-31")
        XCTAssertEqual(berlin.dateComponents([.day], from: DeadlineRules.suggestedReceipt(letterDate: letter, country: "DE", now: now, calendar: berlin)).day, 24)
        XCTAssertEqual(berlin.dateComponents([.day], from: DeadlineRules.suggestedReceipt(letterDate: letter, country: "AT", now: now, calendar: berlin)).day, 23)
    }

    /// N13: Das Hauptdatum zählt ab dem Briefdatum. Der Ankunftstag gibt nur eine zweite Zeile.
    func testPlanCountsFromTheLetterDate() throws {
        var analysis = try demo()
        analysis.letterDate = "2026-11-20"
        let now = day("2026-12-01")
        let safe = DeadlineRules.plan(for: analysis, receivedAt: nil, country: "DE", now: now, calendar: berlin)
        XCTAssertFalse(safe.isEstimated)
        XCTAssertTrue(safe.isSafe)
        XCTAssertTrue(safe.asksForReceipt)
        XCTAssertNil(safe.stated)
        let told = DeadlineRules.plan(for: analysis, receivedAt: day("2026-11-24"), country: "DE", now: now, calendar: berlin)
        XCTAssertFalse(told.isEstimated)
        XCTAssertFalse(told.calculation.isEmpty)
        XCTAssertFalse(told.statedCalculation.isEmpty)
        XCTAssertEqual(told.date, safe.date)
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: try XCTUnwrap(told.date)), DateComponents(month: 12, day: 21))
        XCTAssertEqual(berlin.dateComponents([.month, .day], from: try XCTUnwrap(told.stated)), DateComponents(month: 12, day: 24))
    }

    func testNoDeadlinePlan() throws {
        var analysis = try demo()
        analysis.deadline.kind = "none"
        analysis.deadline.basis = "none"
        XCTAssertNil(DeadlineRules.plan(for: analysis, receivedAt: nil).date)
    }

    func testOldDeadlineStillDecodes() throws {
        let json = #"{"date": "2026-12-24", "kind": "pay", "description": "", "is_estimated": false}"#
        let deadline = try JSONDecoder().decode(LetterAnalysis.Deadline.self, from: Data(json.utf8))
        XCTAssertEqual(deadline.basis, "fixed_date")
        XCTAssertFalse(deadline.hasPeriod)
    }

    func testLetterTemplatesFillReferences() throws {
        let analysis = try demo()
        let draft = ReplyTemplates.draft(.extensionRequest, analysis: analysis)
        XCTAssertTrue(draft.subject.contains("214/5032/1187"))
        XCTAssertFalse(draft.body.isEmpty)
        let own = ReplyTemplates.draft(.ai, analysis: analysis).body
        XCTAssertTrue(analysis.reply.body.hasPrefix(own))
        XCTAssertTrue(own.hasSuffix("Mit freundlichen Grüßen"))
    }

    func testIBANCheck() {
        XCTAssertTrue(IBANCheck.isValid("DE89 3704 0044 0532 0130 00"))
        XCTAssertFalse(IBANCheck.isValid("DE89 3704 0044 0532 0130 01"))
        XCTAssertTrue(IBANCheck.looksLikeIBAN("DE89 3704 0044 0532 0130 00"))
        XCTAssertFalse(IBANCheck.looksLikeIBAN("214/5032/1187"))
    }

    /// Eigene Regeln auf dem Gerät: falsch gelesene IBAN und Auslandskonto einer Behörde fallen auf.
    func testScamSigns() throws {
        var letter = try demo()
        XCTAssertTrue(ScamCheck.signs(for: letter, country: "DE").isEmpty)
        letter.references.append(.init(label: "IBAN", value: "DE89 3704 0044 0532 0130 01"))
        XCTAssertEqual(ScamCheck.signs(for: letter, country: "DE").count, 1)
        letter.references.removeLast()
        letter.references.append(.init(label: "IBAN", value: "GB82 WEST 1234 5698 7654 32"))
        letter.scamSignsRaw = ["Zahlung per Gutschein verlangt"]
        XCTAssertEqual(ScamCheck.signs(for: letter, country: "DE").count, 2)
    }

    // MARK: - Urteil Briefklar 1: offene Frist, getrennte Fristen, keine Zahl ohne Stelle, unsichere Werte

    /// Messlatte Nr. 37: Ohne lesbares Briefdatum trägt nur die Angabe des Nutzers das Datum. Es bleibt „geschätzt“, bis er es bestätigt.
    /// Mit Briefdatum ist das Datum sicher und nicht mehr offen.
    func testDeadlineStaysOpenUntilConfirmed() throws {
        var analysis = try demo()
        analysis.otherDeadlinesRaw = nil
        XCTAssertFalse(LetterCase(analysis: analysis, pages: []).deadlineIsOpen)
        analysis.letterDate = ""
        let item = LetterCase(analysis: analysis, pages: [], receivedAt: day("2026-11-24"))
        XCTAssertNotNil(item.deadline)
        XCTAssertTrue(item.deadlineIsOpen)
        XCTAssertTrue(Headline(item, now: .now).note.hasSuffix(T("deadline.estimated.short", "")))
        item.setDeadline(item.deadline)
        XCTAssertFalse(item.deadlineIsOpen)
        XCTAssertFalse(Headline(item, now: .now).note.hasSuffix(T("deadline.estimated.short", "")))
    }

    /// Messlatte Nr. 38: Fehlt die wörtliche Stelle, rechnet die App keine Zahl.
    func testNoQuoteMeansNoNumber() throws {
        var analysis = try demo()
        analysis.deadline.quote = "  "
        let plan = DeadlineRules.plan(for: analysis, receivedAt: day("2026-11-24"), country: "DE", calendar: berlin)
        XCTAssertNil(plan.date)
        XCTAssertTrue(plan.missingQuote)
        // Die klare Einspruchsfrist rückt nach vorn, die Zahlung bleibt als unklare Frist sichtbar, ohne Zahl.
        // Fester Tag: Ist der Einspruch vorbei, steht seit N15 die offene Zahlung vorn.
        let item = LetterCase(analysis: analysis, pages: [], now: day("2026-11-24"))
        XCTAssertEqual(item.analysis?.deadline.kind, "objection")
        XCTAssertEqual(item.dueDates.map(\.kind), ["objection"])
        XCTAssertEqual(item.analysis?.otherDeadlines.map(\.kind), ["pay"])
        // Ohne weitere Frist gibt es gar keine Zahl.
        analysis.otherDeadlinesRaw = nil
        XCTAssertNil(LetterCase(analysis: analysis, pages: []).deadline)
        XCTAssertTrue(LetterCase(analysis: analysis, pages: []).isUnclear)
    }

    /// Zahlung und Einspruch sind zwei Fristen, jede mit eigener Stelle und eigener Rechnung.
    func testSeparateDeadlinesEachWithQuote() throws {
        let analysis = try demo()
        XCTAssertEqual(analysis.allDeadlines.map(\.kind), ["pay", "objection"])
        let objection = try XCTUnwrap(analysis.otherDeadlines.first)
        XCTAssertNotEqual(objection.quote, analysis.deadline.quote)
        let plan = DeadlineRules.plan(for: objection, letterDate: analysis.dateOfLetter, receivedAt: day("2026-11-24"), country: "DE", calendar: berlin)
        XCTAssertFalse(plan.isEstimated)
        XCTAssertFalse(plan.calculation.isEmpty)
    }

    /// Rechenweg sprachlich richtig: erst das erreichte Ende, dann der Grund für die Verschiebung.
    func testCalculationNamesTheMovedDay() throws {
        // 27.11.2026 + 1 Monat = So 27.12. -> Mo 28.12.
        let end = try XCTUnwrap(DeadlineRules.end(start: day("2026-11-27"), amount: 1, unit: "months", country: "DE", calendar: berlin))
        XCTAssertTrue(end.movedFromWeekend)
        XCTAssertEqual(berlin.dateComponents([.day], from: end.original).day, 27)
        XCTAssertEqual(berlin.dateComponents([.day], from: end.date).day, 28)
        let text = DeadlineRules.calculationText(startLabel: T("calc.received"), start: day("2026-11-27"), amount: 1, unit: "months", end: end, calendar: berlin)
        XCTAssertTrue(text.hasSuffix("."))
        XCTAssertTrue(text.contains("27"))
        XCTAssertTrue(text.contains("28"))
    }

    /// Der Grund passt zum Tag: Wochenende, Feiertag, freier Tag bei österreichischen Ämtern.
    func testCalculationNamesTheReason() throws {
        func text(_ start: String, _ country: String, isOfficial: Bool = false) throws -> (text: String, next: String, nextDay: String) {
            let end = try XCTUnwrap(DeadlineRules.end(start: day(start), amount: 1, unit: "months", country: country, isOfficial: isOfficial, calendar: berlin))
            XCTAssertTrue(end.movedFromWeekend)
            var weekday = Date.FormatStyle(locale: AppLang.locale).weekday(.wide)
            weekday.timeZone = berlin.timeZone
            var date = Date.FormatStyle(locale: AppLang.locale).day().month(.abbreviated).year()
            date.timeZone = berlin.timeZone
            let line = DeadlineRules.calculationText(startLabel: T("calc.received"), start: day(start), amount: 1, unit: "months", end: end,
                                                     country: country, calendar: berlin)
            return (line, end.date.formatted(weekday), end.date.formatted(date))
        }
        // Fr 25.12.2026 ist Feiertag, es gilt Mo 28.12.
        let holiday = try text("2026-11-25", "DE")
        XCTAssertTrue(holiday.text.hasSuffix(T("calc.moved.holiday", holiday.next, holiday.nextDay)))
        // Do 24.12.2026 ist kein Feiertag, bei österreichischen Ämtern endet dann aber keine Frist.
        let office = try text("2026-11-24", "AT", isOfficial: true)
        XCTAssertTrue(office.text.hasSuffix(T("calc.moved.office", office.next, office.nextDay)))
    }

    /// Unsicher gelesene Nummern sind markiert; ältere Briefe ohne Angabe gelten als sicher.
    func testUncertainValuesDecode() throws {
        let analysis = try demo()
        XCTAssertTrue(try XCTUnwrap(analysis.references.first { $0.label.hasPrefix("IBAN") }).isUncertain)
        let old = try JSONDecoder().decode(LetterAnalysis.Reference.self, from: Data(#"{"label": "Az", "value": "1"}"#.utf8))
        XCTAssertFalse(old.isUncertain)
    }
}

/// „So steht es im Brief“: nur bei fremder Erklärsprache, mit dem deutschen Wortlaut aus dem Brief.
@MainActor
final class OriginalWordsTests: XCTestCase {
    func testOnlyForeignExplanationsShowTheGermanWording() throws {
        XCTAssertFalse(OriginalBlock.isNeeded(for: "German"))
        XCTAssertFalse(OriginalBlock.isNeeded(for: "simple_german"))
        XCTAssertTrue(OriginalBlock.isNeeded(for: "Turkish"))

        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        var analysis = try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
        XCTAssertEqual(OriginalBlock.sender(analysis), analysis.sender.name)
        XCTAssertFalse(OriginalBlock.sentence(analysis).isEmpty)
        analysis.deadline.quote = " "
        XCTAssertTrue(OriginalBlock.sentence(analysis).isEmpty)
    }
}
