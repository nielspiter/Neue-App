import XCTest
import UIKit
import PhotoCore
@testable import GainPlate

/// P4, Prüfer-Bedingungen: fertige Auswertungen übersteht ein App-Ende, werden aber beim Entfernen, mit „Alle Daten
/// löschen“ und nach 7 Tagen ohne Öffnen gelöscht; nicht in iCloud-Sicherungen.
final class PendingStoreTests: XCTestCase {
    private var store: PendingStore!

    override func setUp() {
        super.setUp()
        store = PendingStore(folder: FileManager.default.temporaryDirectory
            .appendingPathComponent("PendingStoreTests-\(UUID().uuidString)", isDirectory: true))
    }

    override func tearDown() {
        store.removeAll()
        super.tearDown()
    }

    private func analysis() -> MealAnalysis {
        MealAnalysis(isFood: true, mealName: "Teller", items: [], total: Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 15),
                     confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                     confidenceReason: "", mainUncertainty: "none", sizeAnchor: "", proteinConfidence: "medium",
                     amountVisible: true)
    }

    func testSavedResultComesBack() {
        let id = UUID()
        let now = Date()
        XCTAssertTrue(store.save(id: id, started: now, output: analysis(), jpegs: [Data([1, 2, 3])]))
        let loaded = store.load(now: now.addingTimeInterval(3600))
        XCTAssertEqual(loaded.kept.map(\.saved.id), [id])
        XCTAssertEqual(loaded.kept.first?.saved.output, analysis())
        XCTAssertEqual(loaded.kept.first?.jpegs, [Data([1, 2, 3])])
        XCTAssertEqual(loaded.expired, 0)
    }

    func testRemoveAndRemoveAllDeleteFiles() {
        let a = UUID(), b = UUID()
        store.save(id: a, started: .now, output: analysis(), jpegs: [Data([1])])
        store.save(id: b, started: .now, output: analysis(), jpegs: [Data([2])])
        store.remove(a)
        XCTAssertEqual(store.load().kept.map(\.saved.id), [b])
        store.removeAll()
        XCTAssertTrue(store.load().kept.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.folder.path))
    }

    func testOldResultExpiresAfterSevenDays() {
        let started = Date()
        store.save(id: UUID(), started: started, output: analysis(), jpegs: [Data([1])])
        let later = store.load(now: started.addingTimeInterval(PendingStore.maxAge + 60))
        XCTAssertTrue(later.kept.isEmpty)
        XCTAssertEqual(later.expired, 1)
        XCTAssertTrue(store.load(now: started.addingTimeInterval(PendingStore.maxAge + 120)).kept.isEmpty)
    }

    func testFolderExcludedFromBackup() throws {
        store.save(id: UUID(), started: .now, output: analysis(), jpegs: [Data([1])])
        let values = try store.folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true)
    }
}

/// P4: Karten nach einem Neustart (braucht `PendingScan.restored` aus dem Kern).
@MainActor
final class PendingMealsRestoreTests: XCTestCase {
    private func tempStore() -> PendingStore {
        PendingStore(folder: FileManager.default.temporaryDirectory
            .appendingPathComponent("PendingMealsRestore-\(UUID().uuidString)", isDirectory: true))
    }

    private func analysis() -> MealAnalysis {
        MealAnalysis(isFood: true, mealName: "Teller", items: [], total: Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 15),
                     confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                     confidenceReason: "", mainUncertainty: "none", sizeAnchor: "", proteinConfidence: "medium",
                     amountVisible: true)
    }

    private func jpeg() -> Data {
        UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).jpegData(withCompressionQuality: 0.8) { ctx in
            UIColor.gray.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
    }

    func testRestoreShowsReadyCardOnceAndBookingDeletesIt() {
        let store = tempStore()
        defer { store.removeAll() }
        let id = UUID()
        store.save(id: id, started: .now, output: analysis(), jpegs: [jpeg()])
        let meals = PendingMeals(store: store)
        meals.restore()
        meals.restore()
        XCTAssertEqual(meals.scans.map(\.id), [id])
        XCTAssertEqual(meals.scans.first.map { PendingCard.make($0.state) }, .ready)
        meals.finishResume(id, saved: true)
        XCTAssertTrue(meals.scans.isEmpty)
        XCTAssertTrue(store.load().kept.isEmpty)
    }

    func testRemoveAllClearsCardsAndFiles() {
        let store = tempStore()
        store.save(id: UUID(), started: .now, output: analysis(), jpegs: [jpeg()])
        let meals = PendingMeals(store: store)
        meals.restore()
        meals.removeAll()
        XCTAssertTrue(meals.scans.isEmpty)
        XCTAssertTrue(store.load().kept.isEmpty)
    }

    func testExpiredCountComesFromStore() {
        let store = tempStore()
        defer { store.removeAll() }
        store.save(id: UUID(), started: Date().addingTimeInterval(-PendingStore.maxAge - 60), output: analysis(), jpegs: [jpeg()])
        let meals = PendingMeals(store: store)
        meals.restore()
        XCTAssertEqual(meals.expiredCount, 1)
        XCTAssertTrue(meals.scans.isEmpty)
    }
}
