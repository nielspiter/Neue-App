import class PhotoCore.BadgeStore
import XCTest
import SwiftData
import UserNotifications
@testable import Bauchgefuehl

/// Rückgängig nach dem Löschen, Sichern mit Meldung, Daten auf Geräten mit anderem Kalender.
@MainActor
final class SpitzenTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: Schema(Storage.models), configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        SaveNotice.shared.isShown = false
    }

    func testDatesStayGregorianEvenForAForeignCalendar() {
        var foreign = Date.FormatStyle().year().month(.wide).day()
        foreign.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(foreign.gregorian.calendar.identifier, .gregorian)
    }

    func testDeletedValueComesBackOnceAndUnchanged() throws {
        let day = Date(timeIntervalSince1970: 1_797_963_240)
        let value = HealthValue(date: day, kind: .bloodPressure, value: 118, value2: 76)
        context.insert(value)
        try context.save()
        let id = value.id
        let undo = UndoCenter()
        XCTAssertTrue(context.remove([value], undo: undo))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<HealthValue>()), 0)
        undo.undo()
        undo.undo()
        let back = try context.fetch(FetchDescriptor<HealthValue>())
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.id, id)
        XCTAssertEqual(back.first?.date, day)
        XCTAssertEqual(back.first?.value, 118)
        XCTAssertEqual(back.first?.value2, 76)
        XCTAssertNil(undo.offer)
    }

    /// Schneller Doppeltipp auf den Papierkorb: Der zweite trifft einen gelöschten Eintrag.
    func testSecondDeleteDoesNothing() throws {
        let photo = BumpPhoto(week: 20, photo: Data([1]))
        context.insert(photo)
        try context.save()
        let undo = UndoCenter()
        XCTAssertTrue(context.remove([photo], undo: undo))
        let offer = undo.offer?.id
        XCTAssertTrue(context.remove([photo], undo: undo))
        XCTAssertEqual(undo.offer?.id, offer, "„Rückgängig“ gehört weiter zur ersten Löschung")
        undo.undo()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<BumpPhoto>()), 1)
    }

    /// Ein altes Foto aus der Mediathek bekam immer die heutige Woche.
    func testBumpPhotoGetsTheWeekItWasTaken() throws {
        let calendar = CalendarDay.calendar
        let due = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 6, day: 1, hour: 12)))
        func before(_ days: Int) throws -> Date { try XCTUnwrap(calendar.date(byAdding: .day, value: -days, to: due)) }
        XCTAssertEqual(BumpPhoto.week(on: try before(280 - 12 * 7 - 3), due: due), 12)
        XCTAssertEqual(BumpPhoto.week(on: try before(280 - 23 * 7), due: due), 23)
        XCTAssertEqual(BumpPhoto.week(on: try before(400), due: due), 0, "vor der Schwangerschaft: nur das Datum")
        XCTAssertEqual(BumpPhoto.week(on: due, due: nil), 0)
    }

    /// „Die letzten 4 Wochen“ zählen ganze Tage.
    func testReportKeepsTheMorningFourWeeksAgo() throws {
        let calendar = Calendar.current
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 29, hour: 20)))
        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 8)))
        let value = HealthValue(date: morning, kind: .bloodPressure, value: 118, value2: 76)
        let input = ReportBuilder.Input(due: nil, values: [value], kicks: [], contractions: [], symptoms: [], appointments: [])
        XCTAssertTrue(ReportBuilder.lines(input, now: now).contains { $0.text == MeasureKind.bloodPressure.title })
    }

    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    func testCopyKeepsEveryFieldOfAKickRound() {
        let start = Date(timeIntervalSince1970: 1_797_000_000)
        let round = KickSession(start: start, end: start.addingTimeInterval(600), count: 7, manual: true)
        round.last = start.addingTimeInterval(500)
        let copy = round.copy()
        XCTAssertEqual(copy.id, round.id)
        XCTAssertEqual(copy.start, start)
        XCTAssertEqual(copy.end, round.end)
        XCTAssertEqual(copy.last, round.last)
        XCTAssertEqual(copy.count, 7)
        XCTAssertTrue(copy.manual)
    }

    func testFailedSaveIsSaidAndNothingIsKept() throws {
        struct Full: Error {}
        context.insert(SymptomLog(symptoms: ["back"], mood: 3, note: ""))
        XCTAssertFalse(context.keep(by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SymptomLog>()), 0)
    }

    /// Getippte Antworten (Geburtsplan) dürfen nicht verschwinden, nur weil der Speicher voll ist.
    func testFailedSaveLeavesTypedTextStanding() throws {
        struct Full: Error {}
        defer { SaveNotice.shared.isShown = false }
        let item = ListItem(list: "plan", custom: "", order: 0)
        context.insert(item)
        try context.save()
        item.custom = "Mit Musik"
        XCTAssertFalse(context.keep(reverts: false, by: { _ in throw Full() }))
        XCTAssertEqual(item.custom, "Mit Musik")
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertTrue(SaveNotice.shared.keepsEdits)
        XCTAssertTrue(context.keep())
        XCTAssertEqual(try context.fetch(FetchDescriptor<ListItem>()).map(\.custom), ["Mit Musik"])
    }

    func testFailedEraseKeepsEverythingAndIsSaid() throws {
        struct Full: Error {}
        let name = "bauch.erase.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("2027-05-01", forKey: Pregnancy.dueDayKey)
        SaveNotice.shared.isShown = false
        defer { SaveNotice.shared.isShown = false }
        context.insert(SymptomLog(symptoms: ["back"], mood: 3, note: ""))
        try context.save()
        let before = try context.fetchCount(FetchDescriptor<SymptomLog>())
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: name + ".badges")
        XCTAssertFalse(DataEraser.eraseAll(context: context, badges: badges, defaults: defaults, by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SymptomLog>()), before)
        XCTAssertEqual(defaults.string(forKey: Pregnancy.dueDayKey), "2027-05-01")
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
