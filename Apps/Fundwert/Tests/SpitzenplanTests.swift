import PhotoCore
import SwiftData
import XCTest
@testable import Fundwert

@MainActor
final class SpitzenplanTests: XCTestCase {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    /// Region Saudi-Arabien: Datum und Zeitleiste bleiben gregorianisch.
    func testDatesStayGregorian() {
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let day = Date(timeIntervalSince1970: 1_798_632_000) // 30.12.2026
        XCTAssertEqual(EraBar.ende(now: day, device: islamic), 2026)
        let calendar = TextLanguage.calendar(device: islamic)
        XCTAssertTrue(Datum.lang(day, calendar: calendar).contains("2026"))
        XCTAssertTrue(Datum.kurz(day, calendar: calendar).contains("26"))
        XCTAssertEqual(Datum.stil.calendar.identifier, .gregorian)
    }

    func testFailedSaveLeavesNothingBehind() throws {
        struct Full: Error {}
        let box = try container()
        let context = box.mainContext
        context.insert(Heir(name: "Anna"))
        XCTAssertFalse(context.sichern { _ in throw Full() })
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Heir>()), 0)
        context.insert(Heir(name: "Bernd"))
        XCTAssertTrue(context.sichern())
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Heir>()), 1)
    }

    /// Voller Speicher beim Löschen aller Daten: Es ist noch alles da, auch die Auszeichnungen.
    func testFailedDeleteAllKeepsEverything() throws {
        struct Full: Error {}
        let box = try container()
        let context = box.mainContext
        context.insert(Find(analysis: try demo(), photo: nil))
        context.insert(Heir(name: "Anna"))
        try context.save()
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "fundwert.test.deletefail"))
        defaults.set("x", forKey: "fundwert.shelf")
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "fundwert.test.badges.fail")
        badges.evaluate("first_find", when: true)
        XCTAssertThrowsError(try Loeschen.alles(context: context, badges: badges, defaults: defaults) { _ in throw Full() })
        XCTAssertFalse(context.hasChanges)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Heir>()), 1)
        XCTAssertTrue(badges.isUnlocked("first_find"))
        XCTAssertEqual(defaults.string(forKey: "fundwert.shelf"), "x")
        badges.reset()
        defaults.removeObject(forKey: "fundwert.shelf")
    }

    /// Person entfernen und Sichern gescheitert: Person und Zuteilung stehen noch.
    func testFailedRemovalKeepsHeir() throws {
        struct Full: Error {}
        let box = try container()
        let context = box.mainContext
        let anna = Heir(name: "Anna")
        context.insert(anna)
        let find = Find(analysis: try demo(), photo: nil)
        find.heirRaw = anna.id.uuidString
        context.insert(find)
        try context.save()
        let raw = anna.id.uuidString
        Teilung.remove(anna, finds: [find], pieces: [], from: context)
        XCTAssertFalse(context.sichern { _ in throw Full() })
        let fresh = ModelContext(box)
        XCTAssertEqual(try fresh.fetch(FetchDescriptor<Heir>()).map(\.name), ["Anna"])
        XCTAssertEqual(try fresh.fetch(FetchDescriptor<Find>()).map(\.heirRaw), [raw])
        XCTAssertFalse(context.hasChanges)
    }

    /// Im Ergebnis gesichert, auf der Seite des Stücks gelöscht: Das Ergebnis darf nicht mehr daraus lesen.
    func testDeletedFindIsForgotten() throws {
        let box = try container()
        let context = box.mainContext
        let find = Find(analysis: try demo(), photo: nil)
        context.insert(find)
        try context.save()
        let id = find.id
        XCTAssertNotNil(Find.mit(id, in: context))
        context.delete(find)
        try context.save()
        XCTAssertNil(Find.mit(id, in: context))
        XCTAssertNil(Find.mit(nil, in: context))
    }

    func testRemovedHeirComesBack() throws {
        let box = try container()
        let context = box.mainContext
        let anna = Heir(name: "Anna", weight: 2)
        let bernd = Heir(name: "Bernd")
        context.insert(anna)
        context.insert(bernd)
        let find = Find(analysis: try demo(), photo: nil)
        find.heirRaw = anna.id.uuidString
        find.wishRaw = [anna.id.uuidString, bernd.id.uuidString].joined(separator: ",")
        context.insert(find)
        try context.save()
        let id = anna.id

        let removed = Teilung.remove(anna, finds: [find], pieces: [], from: context)
        XCTAssertEqual(find.heirRaw, "")
        XCTAssertEqual(find.wishRaw, bernd.id.uuidString)

        Teilung.zurueck(removed, finds: [find], pieces: [], into: context)
        XCTAssertEqual(find.heirRaw, id.uuidString)
        XCTAssertEqual(Set(Teilung.ids(find.wishRaw)), [id.uuidString, bernd.id.uuidString])
        let heirs = try context.fetch(FetchDescriptor<Heir>())
        XCTAssertEqual(heirs.first { $0.id == id }?.weight, 2)
        XCTAssertEqual(heirs.count, 2)
    }

    func testStartedDetailsBlockSwipeAway() {
        let saved = OwnerFacts(mark: "Krone").text
        XCTAssertFalse(OwnerFacts.geaendert("", gegen: ""))
        XCTAssertFalse(OwnerFacts.geaendert(saved, gegen: saved))
        XCTAssertTrue(OwnerFacts.geaendert(OwnerFacts(mark: "Anker").text, gegen: saved))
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
