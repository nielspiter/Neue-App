import class PhotoCore.BadgeStore
import XCTest
import SwiftData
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
