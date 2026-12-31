import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0128 (D290): Speichern schlägt fehl (Stufe 2): Fehler → „fehlgeschlagen“, „Nochmal“ ruft erneut auf, Erfolg → weiter.
@MainActor
final class Z2Gp0128SaveGuardTests: XCTestCase {
    private struct Boom: Error {}
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func stage2Defaults() -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0128-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testThrowingSaveGivesFailedAndRunsCleanUp() {
        var cleaned = false
        let state = Z2SaveGuard.attempt({ throw Boom() }, cleanUp: { cleaned = true })
        XCTAssertEqual(state, .failed)
        XCTAssertTrue(cleaned)
    }

    func testSuccessGivesSavedWithoutCleanUp() {
        var cleaned = false
        let state = Z2SaveGuard.attempt({}, cleanUp: { cleaned = true })
        XCTAssertEqual(state, .saved)
        XCTAssertFalse(cleaned)
    }

    func testRetryCallsSaveAgainAndSucceeds() {
        var calls = 0
        let save: () throws -> Void = {
            calls += 1
            if calls == 1 { throw Boom() }
        }
        XCTAssertEqual(Z2SaveGuard.attempt(save), .failed)
        XCTAssertEqual(Z2SaveGuard.retry(save), .saved)
        XCTAssertEqual(calls, 2)
    }

    func testWeightFailureKeepsStoreCleanAndRetryStores() throws {
        let ctx = try context()
        let d = stage2Defaults()
        var fail = true
        let save: (ModelContext) throws -> Void = { c in
            if fail { throw Boom() }
            try c.save()
        }
        let first = Z2WeightEntry.commit(existing: nil, date: Date(), kg: 72.4, in: ctx, defaults: d, fallback: true,
                                         bar: UndoBar(), save: save)
        XCTAssertEqual(first, .failed)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WeightEntry>()).count, 0, "nichts bleibt halb gespeichert")
        fail = false
        let again = Z2WeightEntry.commit(existing: nil, date: Date(), kg: 72.4, in: ctx, defaults: d, fallback: true,
                                         bar: UndoBar(), save: save)
        XCTAssertEqual(again, .saved)
        let all = try ctx.fetch(FetchDescriptor<WeightEntry>())
        XCTAssertEqual(all.count, 1, "genau eine Wiegung, nicht zwei")
        XCTAssertEqual(all.first?.kg, 72.4)
    }

    func testWeightChangeFailureRestoresOldValues() throws {
        let ctx = try context()
        let old = Date(timeIntervalSince1970: 1_700_000_000)
        let entry = WeightEntry(date: old, kg: 70)
        ctx.insert(entry)
        try ctx.save()
        let state = Z2WeightEntry.commit(existing: entry, date: Date(), kg: 75, in: ctx, defaults: stage2Defaults(), fallback: true,
                                         bar: UndoBar(), save: { _ in throw Boom() })
        XCTAssertEqual(state, .failed)
        XCTAssertEqual(entry.kg, 70)
        XCTAssertEqual(entry.date, old)
    }

    /// Alle übrigen Schreibwege (`SaveTrouble`): Die Eingabe bleibt stehen, Altes geht erst nach dem geglückten Sichern.
    func testFailedSaveKeepsChangesAndWaitsWithCleaningUp() throws {
        let ctx = try context()
        ctx.insert(WeightEntry(date: Date(), kg: 71))
        var fail = true
        let write: (ModelContext) throws -> Void = { c in
            if fail { throw Boom() }
            try c.save()
        }
        XCTAssertFalse(SaveTrouble.save(ctx, write: write))
        XCTAssertTrue(ctx.hasChanges, "nichts verworfen")
        var cleaned = false
        SaveTrouble.whenSaved { cleaned = true }
        XCTAssertFalse(cleaned)
        fail = false
        XCTAssertTrue(SaveTrouble.save(ctx, write: write))
        XCTAssertTrue(cleaned)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<WeightEntry>()), 1)
        var direct = false
        SaveTrouble.whenSaved { direct = true }
        XCTAssertTrue(direct, "ohne offenes Sichern sofort")
    }

    /// „Alle Daten löschen“ geht ganz oder gar nicht.
    func testFailedDeleteAllKeepsEverything() throws {
        let ctx = try context()
        ctx.insert(WeightEntry(date: Date(), kg: 71))
        ctx.insert(Meal(name: "Brot", kcal: 200, protein: 6))
        try ctx.save()
        XCTAssertFalse(GainPlateStore.deleteAll(in: ctx, save: { _ in throw Boom() }))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<WeightEntry>()), 1)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 1)
        XCTAssertTrue(GainPlateStore.deleteAll(in: ctx))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
    }

    func testCardTextsExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in [Z2SaveGuard.titleKey, Z2SaveGuard.bodyKey, Z2SaveGuard.retryKey] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
    }
}
