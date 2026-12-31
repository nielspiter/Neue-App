import XCTest
import SwiftData
import PhotoCore
@testable import Stilfaden

/// Zurücknehmen statt Nachfrage, nichts geht still verloren, Fehler beim Speichern werden gesagt.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private struct Full: Error {}

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func store(_ name: String) throws -> UserDefaults {
        let suite = "stilfaden.spitzenplan.\(name)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private func garment(_ name: String, _ category: GarmentCategory = .top) -> Garment {
        Garment(name: name, category: category, colorName: "Blau", colorHex: "#2F6FD1", price: 60, photo: Data([1, 2, 3]))
    }

    private func badges() -> BadgeStore { BadgeStore(badges: [], storageKey: "stilfaden.tests.spitzenplan") }

    /// Entferntes Teil: Foto, Tragetage, Plan und Kombis sind nach „Zurücknehmen“ wieder da, an derselben Stelle.
    func testRemovedGarmentComesBackCompletely() throws {
        let box = try container()
        let context = box.mainContext
        let defaults = try store("garment")
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom), shoes = garment("Schuhe", .shoes)
        for item in [shirt, jeans, shoes] { context.insert(item) }
        shirt.wearCount = 7
        let id = shirt.uid
        PlanStore.set([id, jeans.uid], for: .now, defaults: defaults)
        OwnOutfits.add([id, jeans.uid], defaults: defaults)
        OwnOutfits.add([id, jeans.uid, shoes.uid], defaults: defaults)
        let before = OwnOutfits.all(defaults: defaults)

        let restore = try XCTUnwrap(Wardrobe.remove(shirt, context: context, defaults: defaults))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Garment>()), 2)
        XCTAssertTrue(restore())
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Garment>()).first { $0.uid == id })
        XCTAssertEqual(back.wearCount, 7)
        XCTAssertEqual(back.photo, Data([1, 2, 3]))
        XCTAssertEqual(back.price, 60)
        XCTAssertEqual(PlanStore.ids(for: .now, defaults: defaults), [id, jeans.uid])
        XCTAssertEqual(OwnOutfits.all(defaults: defaults), before)
    }

    /// Gelöschter Eintrag im Kalender: Zahlen und Tage stehen danach genau wie davor.
    func testDeletedDayComesBackWithItsNumbers() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd")
        context.insert(shirt)
        let now = Date()
        let past = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -3, to: now))
        let first = try XCTUnwrap(Wardrobe.log([shirt], on: past, occasion: .work, context: context, badges: badges()))
        Wardrobe.wear([shirt], occasion: .casual, context: context, badges: badges(), now: now)
        let last = shirt.lastWorn
        XCTAssertEqual(shirt.wearCount, 2)

        let restore = try XCTUnwrap(Wardrobe.undo(first, context: context))
        XCTAssertEqual(shirt.wearCount, 1)
        XCTAssertTrue(restore())
        XCTAssertEqual(shirt.wearCount, 2)
        XCTAssertEqual(shirt.lastWorn, last)
        let entries = try context.fetch(FetchDescriptor<WearEvent>())
        XCTAssertEqual(entries.count, 2)
        // Auch danach lässt sich alles sauber zurücknehmen.
        for entry in entries { Wardrobe.undo(entry, context: context) }
        XCTAssertEqual(shirt.wearCount, 0)
        XCTAssertNil(shirt.lastWorn)
    }

    /// Früher schnitt die 31. Kombi die älteste still weg, auch beim Einlesen einer Sicherung.
    func testManyOwnOutfitsAllStay() throws {
        let defaults = try store("many")
        for _ in 0..<45 { OwnOutfits.add([UUID(), UUID()], defaults: defaults) }
        XCTAssertEqual(OwnOutfits.all(defaults: defaults).count, 45)
    }

    /// Nicht lesbare Kombis werden beiseitegelegt, bevor die nächste sie überschreibt.
    func testDamagedOutfitsAreSetAside() throws {
        let defaults = try store("damaged"), broken = Data("kaputt".utf8)
        defaults.set(broken, forKey: OwnOutfits.key)
        OwnOutfits.add([UUID(), UUID()], defaults: defaults)
        OwnOutfits.add([UUID(), UUID()], defaults: defaults)
        XCTAssertEqual(OwnOutfits.all(defaults: defaults).count, 2)
        XCTAssertEqual(defaults.data(forKey: OwnOutfits.damagedKey), broken)
        Wardrobe.clearSettings(defaults)
        XCTAssertNil(defaults.data(forKey: OwnOutfits.damagedKey))
    }

    func testPutBackKeepsThePlace() throws {
        let defaults = try store("place")
        for _ in 0..<3 { OwnOutfits.add([UUID(), UUID()], defaults: defaults) }
        let before = OwnOutfits.all(defaults: defaults)
        OwnOutfits.remove(before[1].id, defaults: defaults)
        OwnOutfits.putBack(before[1], at: 1, defaults: defaults)
        XCTAssertEqual(OwnOutfits.all(defaults: defaults), before)
    }

    /// Lässt sich nicht speichern, steht alles wie vorher und niemand hört „gespeichert“.
    func testFailedSaveLeavesNothingBehind() throws {
        let box = try container()
        let context = box.mainContext
        context.insert(garment("Hemd"))
        XCTAssertFalse(context.keep(tells: false) { _ in throw Full() })
        XCTAssertFalse(context.hasChanges)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Garment>()), 0)
    }

    func testUndoOfferStaysUntilItWorks() {
        let center = UndoCenter()
        var works = false
        center.propose("Weg") { works }
        center.undo()
        XCTAssertNotNil(center.offer, "nicht geklappt: Das Angebot bleibt")
        works = true
        center.undo()
        XCTAssertNil(center.offer)
        XCTAssertEqual(center.restored, 1)
    }

    /// Der Signaturmoment bleibt unter einer Sekunde, gleich wie viele Teile es sind.
    func testStitchingTakesAtMostOneSecond() {
        for count in 1...12 {
            XCTAssertLessThanOrEqual(WornView.delay(count - 1, of: count) + WornView.stitch, 1.001)
        }
    }
}
