import XCTest
import SwiftData
import PhotoCore
@testable import Aspekta

/// Rückgängig nach dem Löschen und Datumsanzeigen auf Geräten mit anderem Kalender.
@MainActor
final class SpitzenTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testDatesStayGregorianEvenForAForeignCalendar() {
        var foreign = Date.FormatStyle().year().month(.wide).day()
        foreign.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(DateText.styled(foreign, zone: .gmt).calendar.identifier, .gregorian)
    }

    func testDeletedEntryComesBackComplete() throws {
        let day = Date(timeIntervalSince1970: 1_797_963_240)
        let entry = try DiaryStore.add(mood: 2, text: "Regen", photo: nil, reading: nil, birth: .demo, date: day, fits: false, context: context)
        let keys = entry.transitKeys
        let backup = EntryBackup(entry)
        try DiaryStore.delete(entry, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<DiaryEntry>()), 0)
        let undo = UndoCenter()
        let store = context
        undo.propose("weg") { try backup.restore(context: store) }
        undo.undo()
        undo.undo()
        let back = try context.fetch(FetchDescriptor<DiaryEntry>())
        XCTAssertEqual(back.count, 1, "zweimal getippt holt den Tag nur einmal zurück")
        XCTAssertEqual(back.first?.createdAt, day)
        XCTAssertEqual(back.first?.mood, 2)
        XCTAssertEqual(back.first?.text, "Regen")
        XCTAssertEqual(back.first?.fits, false)
        XCTAssertEqual(back.first?.transitKeys, keys)
        XCTAssertNil(undo.offer)
    }

    func testDeletedPersonComesBackAtTheSamePlace() throws {
        let made = Date(timeIntervalSince1970: 1_700_000_000)
        let person = Companion(name: "Lena", birth: .demoFriend, createdAt: made)
        context.insert(person)
        try context.save()
        let backup = CompanionBackup(person)
        try person.delete(context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Companion>()), 0)
        try backup.restore(context: context)
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Companion>()).first)
        XCTAssertEqual(back.createdAt, made)
        XCTAssertEqual(back.birth, .demoFriend)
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
