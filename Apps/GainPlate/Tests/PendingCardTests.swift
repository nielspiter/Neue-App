import XCTest
import PhotoCore
@testable import GainPlate

/// P4: Karte einer Foto-Auswertung im Hintergrund auf „Heute“ (neue Oberfläche).
@MainActor
final class PendingCardTests: XCTestCase {
    private func analysis(isFood: Bool) -> MealAnalysis {
        MealAnalysis(isFood: isFood, mealName: "Teller", items: [], total: Nutrients(kcal: 500, protein: 30, carbs: 50, fat: 15),
                     confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                     confidenceReason: "", mainUncertainty: "none", sizeAnchor: "", proteinConfidence: "medium",
                     amountVisible: true)
    }

    func testRunningShowsRunning() {
        XCTAssertEqual(PendingCard.make(.running), .running)
        XCTAssertEqual(PendingCard.running.titleKey, "ns.pending.running")
    }

    func testFoodResultIsReady() {
        XCTAssertEqual(PendingCard.make(.done(analysis(isFood: true))), .ready)
    }

    func testNotFoodIsRejectedWithTip() {
        XCTAssertEqual(PendingCard.make(.done(analysis(isFood: false))), .rejected(tip: T("result.notFood.body")))
    }

    func testCoreRejectionKeepsTip() {
        XCTAssertEqual(PendingCard.make(.rejected(ScanRejection(tip: "Näher ran"))), .rejected(tip: "Näher ran"))
    }

    // Prüfer: kein Doppel-Eintrag, kein Verlust beim Abbrechen.
    func testClosingWithoutSavingKeepsCardOpenable() {
        let meals = PendingMeals()
        let id = UUID()
        meals.finishResume(id, saved: false)
        XCTAssertFalse(meals.isBooked(id))
    }

    func testSavingLocksCardAgainstSecondEntry() {
        let meals = PendingMeals()
        let id = UUID()
        meals.finishResume(id, saved: true)
        XCTAssertTrue(meals.isBooked(id))
        XCTAssertFalse(meals.scans.contains { $0.id == id })
        meals.finishResume(id, saved: true)
        XCTAssertEqual(meals.booked, [id])
    }
}
