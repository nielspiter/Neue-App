import SwiftData
import XCTest
import PhotoCore
@testable import GainPlate

/// So lag die Berichtigung bis zum 28.12.2026 im Speicher (Feld `updated`). Nur für die Übernahme alter Daten.
enum OldCorrectionStore {
    @Model
    final class ProductCorrection {
        var barcode: String = ""
        var kcal100: Double = 0
        var protein100: Double = 0
        var carbs100: Double = 0
        var fat100: Double = 0
        var updated: Date = Date()

        init(barcode: String, kcal100: Double, updated: Date) {
            self.barcode = barcode
            self.kcal100 = kcal100
            self.updated = updated
        }
    }
}

/// Der Zeitpunkt einer Berichtigung überlebt Speichern und Neustart (Befund aus einer anderen App, 28.12.2026).
@MainActor
final class ProductCorrectionDateTests: XCTestCase {
    private var folder = FileManager.default.temporaryDirectory

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("berichtigung-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: folder)
    }

    private func open(_ types: [any PersistentModel.Type] = GainPlateStore.modelTypes) throws -> ModelContext {
        let schema = Schema(types)
        let place = ModelConfiguration(schema: schema, url: folder.appendingPathComponent("test.store"), cloudKitDatabase: .none)
        return ModelContext(try ModelContainer(for: schema, configurations: [place]))
    }

    func testDateSurvivesSavingAndReopening() throws {
        let changed = Date(timeIntervalSince1970: 1_797_600_000)
        do {
            let context = try open()
            ProductCorrections.save(Nutrients(kcal: 70, protein: 12, carbs: 4, fat: 1), code: "4006381333931", context: context, now: changed)
            XCTAssertEqual(try context.fetch(FetchDescriptor<ProductCorrection>()).first?.changedAt, changed, "nach dem Speichern")
        }
        let stored = try open().fetch(FetchDescriptor<ProductCorrection>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertEqual(stored.first?.changedAt, changed, "nach dem Neustart")
    }

    /// Alte Daten bleiben: Werte vollständig, das Datum wie gespeichert. Wo der Speicher unter dem alten Namen schon den 1.1.2001
    /// lieferte, darf dieser Wert kommen, nie aber der Zeitpunkt der Übernahme.
    func testOldFieldNameIsTakenOver() throws {
        let changed = Date(timeIntervalSince1970: 1_797_600_000)
        do {
            let context = try open([OldCorrectionStore.ProductCorrection.self])
            context.insert(OldCorrectionStore.ProductCorrection(barcode: "4006381333931", kcal100: 70, updated: changed))
            try context.save()
        }
        let stored = try open().fetch(FetchDescriptor<ProductCorrection>())
        XCTAssertEqual(stored.count, 1)
        let own = try XCTUnwrap(stored.first)
        XCTAssertEqual(own.barcode, "4006381333931")
        XCTAssertEqual(own.kcal100, 70)
        XCTAssertTrue([changed, Date(timeIntervalSinceReferenceDate: 0)].contains(own.changedAt), "\(own.changedAt)")
        // T4: Die Übernahme geschieht einmal; jeder weitere Start zeigt denselben Eintrag mit demselben Datum.
        let takenOver: Date = own.changedAt
        for start in 1...3 {
            let again = try open().fetch(FetchDescriptor<ProductCorrection>())
            XCTAssertEqual(again.map(\.barcode), ["4006381333931"], "Start \(start)")
            XCTAssertEqual(again.map(\.kcal100), [70], "Start \(start)")
            XCTAssertEqual(again.map(\.changedAt), [takenOver], "Start \(start)")
        }
    }

    /// Eine Sicherung von früher nennt das Feld `updated`.
    func testOldBackupKeepsTheDate() throws {
        let changed = Date(timeIntervalSinceReferenceDate: 700_000_000)
        let old = Data(#"{"barcode":"4006381333931","kcal100":70,"updated":700000000}"#.utf8)
        let record = try JSONDecoder().decode(ProductCorrectionRecord.self, from: old)
        XCTAssertEqual(record.model().changedAt, changed)
        let written = try XCTUnwrap(try JSONSerialization.jsonObject(with: JSONEncoder().encode(record)) as? [String: Any])
        XCTAssertNotNil(written["updated"])
    }

    /// Kein gespeichertes Feld heißt wie eine Eigenschaft, die der Speicher von Apple selbst hat.
    func testNoStoredFieldHidesBehindCoreData() {
        let taken: Set<String> = ["updated", "inserted", "deleted", "fault", "hasChanges", "hasPersistentChangedValues", "objectID",
                                  "managedObjectContext", "entity", "faultingState", "description", "hash"]
        let schema = Schema(GainPlateStore.modelTypes)
        XCTAssertEqual(schema.entities.count, GainPlateStore.modelTypes.count)
        for entity in schema.entities {
            let names = Set(entity.attributes.map(\.name))
            XCTAssertFalse(names.isEmpty, entity.name)
            XCTAssertEqual(names.intersection(taken), [], entity.name)
        }
    }
}
