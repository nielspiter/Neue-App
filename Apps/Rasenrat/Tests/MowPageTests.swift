import XCTest
import SwiftData
import PhotoCore
@testable import Rasenrat

/// Neue Gestaltung der Startseite (`LookVariant.bold`): Schalter, Reihenfolge, Sperren, ein roter Hinweis, die Fahrt und der Weg zurück.
@MainActor
final class MowPageTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    override func setUp() {
        super.setUp()
        FeedPacks.reset()
    }

    override func tearDown() async throws {
        FeedPacks.reset()
        UndoCenter.shared.clear()
    }

    private func day(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2027, month: month, day: day, hour: 12)) ?? .distantPast
    }

    private func analysis(_ kinds: [String], toxic: Bool = false) -> LawnAnalysis {
        let good = Trait(level: .good, reason: ""), weak = Trait(level: .weak, reason: "")
        let weeds = toxic ? [Weed(name: "Ranunculus repens", botanical: "Ranunculus repens", confidence: "sure", spread: "single", indicator: "",
                                  solutions: [], toxic: "yes")] : []
        return LawnAnalysis(isLawn: true, view: "spot", photoQuality: "good", rejectReason: "none", headline: "Satz",
                            traits: LawnTraits(density: weak, color: good, moss: good, weeds: good), shareAffected: "small",
                            problems: kinds.map { LawnProblem(kind: $0, severity: "medium", title: "Satz", causes: []) },
                            weeds: weeds, notFromPhoto: [], note: "", marks: nil)
    }

    private func book(_ found: LawnAnalysis? = nil, marks: [CareMark] = [], entries: [DiaryEntry] = [], now: Date) -> LawnBook {
        let checks = [found].compactMap { $0 }.map { analysis -> LawnCheck in
            let check = LawnCheck(analysis: analysis, mode: .lawn, spot: "", photo: nil)
            check.date = now
            return check
        }
        return LawnBook(checks: checks, marks: marks, entries: entries, profile: LawnProfile(answers: OnboardingAnswers(values: ["sun": "sunny"])),
                        now: now, southern: false, calendar: calendar)
    }

    // MARK: Schalter

    func testOldLookStaysTheDefaultAndTheStoreNeverShowsTheNewOne() {
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
    }

    func testDeletingEverythingResetsTheLook() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "MowPageTests"))
        defer { defaults.removePersistentDomain(forName: "MowPageTests") }
        defaults.set("bold", forKey: LookVariant.storageKey)
        LookVariant.reset(defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Aufbau

    /// Erst das Moos, dann das Nachsäen mit Menge; gezählt wird wie im Kalender.
    func testMossComesFirstAndTheAmountStandsInOneLine() throws {
        let book = book(analysis(["moss", "bare_patches"]), now: day(9, 10))
        let page = MowPage.make(book, wholeLawn: false)
        XCTAssertEqual(page.step?.prep, "advice.rake")
        XCTAssertEqual(page.current?.title, T("advice.rake"))
        XCTAssertNil(page.current?.line)
        XCTAssertTrue(page.canFinish)
        XCTAssertTrue(page.showsPhoto)
        let seeding = try XCTUnwrap(page.open.first)
        XCTAssertEqual(seeding.taskID, "overseed")
        let task = try XCTUnwrap(book.agenda.now), plan = try XCTUnwrap(book.plan(task, wholeLawn: false))
        let area = T("home.onArea", Int(plan.area)).replacingOccurrences(of: " m²", with: "\u{00A0}m²")
        XCTAssertTrue(seeding.line?.hasSuffix(area) ?? false, seeding.line ?? "")
        XCTAssertEqual(page.total, book.monthSteps(9, year: 2027, wholeLawn: false).count)
        XCTAssertEqual(Set(page.open.map(\.id)).count, page.open.count)
    }

    func testPhotoIsLeftOutWhenItBelongsToOtherWork() {
        XCTAssertFalse(MowPage.make(book(now: day(9, 10)), wholeLawn: false).showsPhoto, "Ohne Befund kein Foto")
    }

    /// Gift steht rot, aber nur einmal; die Warnung zum Dünger bleibt im Wortlaut stehen und ist nie rot.
    func testOnlyOneAlarmAndTheFeedWarningStays() {
        let page = MowPage.make(book(analysis(["weeds"], toxic: true), now: day(9, 10)), wholeLawn: false)
        let rows = [page.current].compactMap { $0 } + page.open
        XCTAssertEqual(rows.filter(\.isAlarm).count, 1)
        XCTAssertTrue(rows.first(where: \.isAlarm)?.notes.first?.contains(T("safety.dig")) ?? false)
        let feeding = rows.filter { $0.taskID == "feed_autumn" }
        XCTAssertFalse(feeding.isEmpty)
        for row in feeding {
            XCTAssertTrue(row.notes.contains(T("safety.pets.short")))
            XCTAssertFalse(row.isAlarm)
        }
    }

    func testFeedingWaitsForTheQuestionInsteadOfTheMower() throws {
        let book = book(now: day(4, 14))
        let task = try XCTUnwrap(book.agenda.now)
        let page = MowPage.make(book, wholeLawn: false)
        guard let slot = book.asksPack(task) else { throw XCTSkip("Im April ist zuerst etwas anderes dran") }
        XCTAssertEqual(page.hold, .pack(slot))
        XCTAssertFalse(page.canFinish)
        XCTAssertNil(page.current?.line, "Vor der Antwort keine Menge")
    }

    func testEmptyMonthHasNothingToMow() {
        let book = book(now: day(8, 11))
        guard book.agenda.now == nil else { return }
        let page = MowPage.make(book, wholeLawn: false)
        XCTAssertNil(page.current)
        XCTAssertFalse(page.canFinish)
    }

    /// Ein Monat mit nur einer Arbeit endet nicht leer: Darunter steht, was der Kalender als Nächstes neu bringt.
    func testNextMonthFillsThePageOnlyWhenNothingElseIsOpen() throws {
        for month in 1...12 {
            let book = book(now: day(month, 11))
            let page = MowPage.make(book, wholeLawn: false)
            guard page.open.isEmpty else {
                XCTAssertNil(page.next, "\(month)")
                continue
            }
            let next = try XCTUnwrap(page.next, "\(month)")
            XCTAssertNotEqual(next.month, month)
            XCTAssertTrue((1...3).contains(next.rows.count))
            let planned = Set(CareCalendar.tasks(in: next.month, of: book.tasks).map(\.id))
            XCTAssertTrue(planned.isSuperset(of: next.rows.map(\.taskID)), "nur Arbeiten aus dem Kalender")
            // Was diesen Monat schon läuft, steht im Ausblick nicht noch einmal.
            let running = Set(CareCalendar.tasks(in: month, of: book.tasks).map { CareCalendar.markKey($0, year: 2027, month: month) })
            for task in book.tasks where next.rows.contains(where: { $0.taskID == task.id }) {
                XCTAssertFalse(running.contains(CareCalendar.markKey(task, year: next.year, month: next.month)), "\(month)")
            }
            for row in next.rows {
                guard FeedSlot(rawValue: row.taskID) != nil, let task = book.tasks.first(where: { $0.id == row.taskID }), book.block(task) == nil else { continue }
                XCTAssertTrue(row.notes.contains(T("safety.pets.short")), "Schutzhinweis auch im Ausblick")
            }
        }
    }

    // MARK: Fahrt

    func testRideCountsOnlyNearTheTick() {
        for (width, height) in [(CGFloat(420), CGFloat(104)), (375, 74)] {
            let ride = MowRide(width: width, height: height, margin: 20)
            let way = ride.end - ride.start
            XCTAssertGreaterThan(way, 100)
            XCTAssertEqual(ride.position(-50), ride.start)
            XCTAssertEqual(ride.position(2_000), ride.end)
            XCTAssertFalse(ride.isEnough(0))
            XCTAssertFalse(ride.isEnough(way * 0.75))
            XCTAssertTrue(ride.isEnough(way * 0.85))
            XCTAssertEqual(ride.arrowOpacity(0), 1)
            XCTAssertEqual(ride.arrowOpacity(way * 0.5), 0)
        }
    }

    func testTitleShrinksOnlyForLongWords() {
        XCTAssertEqual(MowTitle.size("Moos", room: 250, base: 34), 34)
        let long = MowTitle.size("Schattenrasennachsaatmischung", room: 250, base: 34)
        XCTAssertLessThan(long, 34)
        XCTAssertGreaterThanOrEqual(long, 20)
    }

    /// Fast passende Überschriften werden etwas kleiner, statt nach zwei Wörtern umzubrechen.
    func testTitlePrefersOneLine() {
        let text = "Jetzt Unkraut ausstechen"
        func width(_ size: CGFloat) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
        }
        let full = width(34)
        XCTAssertEqual(MowTitle.size(text, room: full + 1, base: 34), 34)
        let fitted = MowTitle.size(text, room: full * 0.9, base: 34)
        XCTAssertLessThan(fitted, 34)
        XCTAssertGreaterThanOrEqual(fitted, 28)
        XCTAssertLessThanOrEqual(width(fitted), full * 0.92)
        XCTAssertEqual(MowTitle.size(text, room: full * 0.7, base: 34), 34, "sonst groß in zwei Zeilen")
    }

    // MARK: Der Weg zurück

    func testTakingBackRestoresTheOlderTick() throws {
        let store = try ModelContainer(for: LawnCheck.self, CareMark.self, DiaryEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = store.mainContext
        let old = CareMark(key: "rake-w1-2027", date: day(9, 1))
        let before = [Backup.Mark(old)]
        context.insert(CareMark(key: "rake-w1-2027", date: day(9, 10)))
        context.insert(CareMark(key: "aerate-2027", date: day(9, 4)))
        try context.save()
        try MowFinish.takeBack("rake-w1-2027", before: before, context: context)
        let marks = try context.fetch(FetchDescriptor<CareMark>())
        XCTAssertEqual(Set(marks.map(\.key)), ["rake-w1-2027", "aerate-2027"])
        XCTAssertEqual(marks.first { $0.key == "rake-w1-2027" }?.date, day(9, 1))
        try MowFinish.takeBack("rake-w1-2027", before: [], context: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CareMark>()).map(\.key), ["aerate-2027"])
    }
}
