import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Briefklar

/// Neue Gestalt: Ansage, Hauptknopf, Ankunftskalender, Marker und Beispieldaten.
@MainActor
final class MarkerTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    private func german(_ body: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        try body()
    }

    // MARK: Hauptknopf

    private func move(_ kind: String, hasDate: Bool = true, isUnclear: Bool = false, asks: Bool = false, reply: Bool = false,
                      data: Bool = true, suspicious: Bool = false) -> NextMove {
        NextMove.pick(kind: kind, hasDate: hasDate, isUnclear: isUnclear, asksReminder: asks, needsReply: reply, hasPaymentData: data,
                      isSuspicious: suspicious)
    }

    func testMainButtonFitsTheLetter() {
        XCTAssertEqual(move("pay", asks: true), .remindPayment)
        XCTAssertEqual(move("pay"), .paymentData)
        XCTAssertEqual(move("pay", data: false), .finish)
        XCTAssertEqual(move("appear", asks: true), .remindAppointment)
        XCTAssertEqual(move("appear"), .calendar)
        XCTAssertEqual(move("submit_documents"), .reply)
        XCTAssertEqual(move("none", hasDate: false), .finish)
        XCTAssertEqual(move("none", hasDate: false, reply: true), .reply)
        // Einspruch ist freiwillig, eine unklare Frist kommt zuerst.
        XCTAssertEqual(move("objection", reply: true), .finish)
        XCTAssertEqual(move("pay", hasDate: false, isUnclear: true), .addDeadline)
    }

    func testSuspiciousLetterNeverAsksToPay() throws {
        for kind in ["pay", "respond", "appear", "submit_documents", "none"] {
            XCTAssertEqual(move(kind, asks: true, reply: true, suspicious: true), .finish, kind)
        }
        var analysis = try demo()
        // Zwei unabhängige Zeichen; eine falsch gelesene IBAN allein ist nur ein Hinweis (Nachpruefung2Tests).
        analysis.scamSignsRaw = ["Zahlung per Gutschein verlangt", "Kein Aktenzeichen"]
        analysis.otherDeadlinesRaw = nil
        analysis.deadline.kind = "pay"
        analysis.deadline.basis = "fixed_date"
        analysis.deadline.date = "2027-03-10"
        analysis.deadline.quote = "Zahlen Sie bis zum 10.3.2027."
        let item = LetterCase(analysis: analysis, pages: [])
        XCTAssertEqual(NextMove.pick(for: item, analysis, asksReminder: true), .finish)
        XCTAssertEqual(Headline(item, now: item.createdAt).what, Headline.sentence(T("action.check")))
    }

    // MARK: Ansage

    func testHeadlineNamesWeekdayOnlyForCloseAppointments() {
        german {
            let now = day(11, 30), calendar = calendar
            func when(_ kind: String, _ date: Date) -> String {
                Headline.when(DueDate(kind: kind, date: date, isOpen: false), now: now, calendar: calendar)
            }
            XCTAssertEqual(when("appear", day(12, 4)), "Am Freitag")
            XCTAssertEqual(when("appear", day(12, 1)), "Morgen")
            XCTAssertEqual(when("appear", day(12, 7)), "Am 7. Dezember")
            // Eine Frist heißt immer nach dem Datum.
            XCTAssertEqual(when("pay", day(12, 4)), "Bis 4. Dezember")
            XCTAssertEqual(Headline.sentence("412 € zahlen"), "412 € zahlen.")
            XCTAssertEqual(Headline.sentence("Alles klar?"), "Alles klar?")
        }
    }

    func testEstimatedDeadlineSaysSo() throws {
        // Mit Briefdatum ist das Datum sicher. Geschätzt ist es nur, wenn allein der Ankunftstag es trägt.
        var analysis = try demo()
        XCTAssertFalse(LetterCase(analysis: analysis, pages: []).deadlineIsOpen)
        analysis.letterDate = ""
        analysis.otherDeadlinesRaw = nil
        let item = LetterCase(analysis: analysis, pages: [], receivedAt: day(11, 24))
        XCTAssertTrue(item.deadlineIsOpen)
        XCTAssertTrue(Headline(item, now: .now).note.hasSuffix(T("deadline.estimated.short", "")))
        analysis.deadline.kind = "none"
        analysis.deadline.basis = "none"
        analysis.otherDeadlinesRaw = nil
        let none = Headline(LetterCase(analysis: analysis, pages: []), now: .now)
        XCTAssertNil(none.when)
        XCTAssertTrue(none.note.hasSuffix(T("deadline.none.short")))
    }

    func testShortMoneyDropsOnlyEmptyCents() {
        german {
            XCTAssertFalse(Letters.shortMoney(412).contains(","))
            XCTAssertTrue(Letters.shortMoney(412).contains("412"))
            XCTAssertTrue(Letters.shortMoney(96.5).contains("96,50"))
        }
    }

    // MARK: Ankunftskalender

    func testCalendarMarksExactlyTheRunningPeriod() {
        let grid = ArrivalDays(letterDate: day(11, 20), arrived: day(11, 24), end: day(12, 24), today: day(11, 30), calendar: calendar)
        XCTAssertEqual(grid.weeks, 6)
        XCTAssertEqual(grid.days.first, calendar.startOfDay(for: day(11, 16)))
        XCTAssertNil(grid.band(inWeek: 0))
        XCTAssertEqual(grid.band(inWeek: 1), 2...6)
        XCTAssertEqual(grid.band(inWeek: 5), 0...3)
        XCTAssertEqual(grid.days.filter { grid.isInPeriod($0) }.count, 30)
        // Wählbar vom Briefdatum bis heute.
        XCTAssertEqual(grid.days.filter { grid.isSelectable($0) }.count, 11)
    }

    func testLongPeriodStaysOnOnePage() throws {
        let grid = ArrivalDays(letterDate: nil, arrived: day(6, 10), end: day(12, 10), today: day(6, 12), calendar: calendar)
        XCTAssertLessThanOrEqual(grid.weeks, ArrivalDays.maxWeeks)
        XCTAssertTrue(grid.days.contains(try XCTUnwrap(grid.arrived)))
    }

    // MARK: Marker

    func testMarkerCoversTheLineAndTurnsInsideTheScreen() {
        let line = MarkerPath.line(from: -28, to: 200, midY: 50, width: 40, seed: 1).boundingRect
        XCTAssertLessThan(line.minX, -20)
        XCTAssertGreaterThan(line.maxX, 195)
        XCTAssertEqual(line.midY, 50, accuracy: 1)
        XCTAssertEqual(line.height, 40, accuracy: 3)
        XCTAssertTrue(MarkerPath.line(from: 10, to: 5, midY: 0, width: 10, seed: 1).isEmpty)
        let turn = MarkerPath.Turn(startX: 15, y1: 42, turnX: 320, y2: 126, endX: -20, width1: 25, width2: 56)
        let shape = turn.path()
        XCTAssertEqual(shape.boundingRect.maxX, turn.reach, accuracy: 1)
        XCTAssertLessThan(turn.reach, 393)
        XCTAssertTrue(shape.contains(CGPoint(x: 100, y: 42)))
        XCTAssertTrue(shape.contains(CGPoint(x: 100, y: 126)))
        XCTAssertFalse(shape.contains(CGPoint(x: 100, y: 76)))
    }

    // MARK: Papier

    func testPaperGetsWhiteAndInkStaysDark() {
        let side = 96
        // Graues Papier, nach rechts dunkler, mit einem schwarzen Balken.
        var pixels = (0..<(side * side)).map { UInt8(200 - ($0 % side) / 2) }
        for x in 20..<60 { pixels[48 * side + x] = 30 }
        XCTAssertTrue(PaperCleaner.flatten(&pixels, width: side, height: side))
        XCTAssertGreaterThan(pixels[10 * side + 10], 235)
        XCTAssertGreaterThan(pixels[80 * side + 85], 235)
        XCTAssertLessThan(pixels[48 * side + 40], 60)
        // Dunkler Tisch am Rand: kein gleichmäßiges Papier.
        var table = [UInt8](repeating: 200, count: side * side)
        for y in 0..<side { for x in 0..<32 { table[y * side + x] = 30 } }
        XCTAssertFalse(PaperCleaner.flatten(&table, width: side, height: side))
    }

    // MARK: Beispieldaten

    /// Mehrmals starten verdoppelt nichts, und jeder Brief steht für sich.
    func testSampleLettersReplaceEachOther() throws {
        let box = try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "test.badges")
        defer { badges.reset() }
        let analysis = try XCTUnwrap(ScreenshotSupport.demoAnalysis())
        ScreenshotSupport.seed(analysis, context: box.mainContext, badges: badges)
        ScreenshotSupport.seed(analysis, context: box.mainContext, badges: badges)
        let all = try box.mainContext.fetch(FetchDescriptor<LetterCase>())
        XCTAssertEqual(all.count, 5)
        XCTAssertEqual(all.filter(\.isClosed).count, 1)
        XCTAssertEqual(Letters.sortedOpen(all, now: .now).first?.senderKind, "job_center")
        withExtendedLifetime(box) {}
    }
}
