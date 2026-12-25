import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Pflichtpunkte G-16 bis G-19 (SOLL.md, „Pflichtpunkte G-16 bis G-23“): reine Regeln ohne Ansicht.
final class DutiesTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return c
    }

    // MARK: G-16 Rettungsweg

    func testFailedAnalysisKeepsTheTimeForTheRescuePath() {
        var draft = ScanDraft()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        draft.analysisStarted(at: start)
        // „Erneut versuchen“ behält die erste Uhrzeit.
        draft.analysisStarted(at: start.addingTimeInterval(30))
        XCTAssertEqual(draft.closed(), start)
        // Danach ist der Entwurf leer: ein zweites Schließen bietet nichts mehr an.
        XCTAssertNil(draft.closed())
    }

    func testNoRescueAfterAResultOrASavedMeal() {
        var shown = ScanDraft()
        shown.analysisStarted()
        shown.resultShown()
        XCTAssertNil(shown.closed(), "Ergebnis gesehen und bewusst geschlossen: kein Rettungsweg")

        // Gespeichert, dann neu auswerten, das scheitert: kein Doppeleintrag.
        var saved = ScanDraft()
        saved.analysisStarted()
        saved.resultShown()
        saved.mealSaved()
        saved.analysisStarted()
        XCTAssertNil(saved.closed())

        // Ohne begonnene Auswertung (Kamera nur geöffnet und geschlossen): nichts.
        var idle = ScanDraft()
        XCTAssertNil(idle.closed())
    }

    func testFreePhotoLimitIsReadFromTheConfig() {
        // Bezahlmodell 30.11.2026: 0 Gratis-Schätzungen. Ältere Kern-Stände heben 0 auf 1, darum höchstens 1;
        // GainPlate sperrt Foto und Text dann selbst (`PremiumGate`).
        XCTAssertEqual(PremiumGate.freeEstimates, 0)
        XCTAssertLessThanOrEqual(Recipe.config.freeScans, 1)
        XCTAssertNotNil(Recipe.paywall().freeNote)
        // Kein Gratis-Kontingent mehr auf der Bezahlseite.
        XCTAssertFalse(Recipe.paywall().freeNote?.contains("3 ") ?? true)
    }

    // MARK: G-17 gegessen statt serviert

    func testHalfEatenScalesCaloriesProteinAndRange() {
        let served = Nutrients(kcal: 800, protein: 50, carbs: 90, fat: 30)
        XCTAssertEqual(EatenShare.all.factor, 1)
        XCTAssertEqual(EatenShare.threeQuarters.factor, 0.75)
        XCTAssertEqual(EatenShare.custom.factor, 1, "Menge ändern zählt über den Portionsregler, nicht doppelt")
        let half = EatenShare.scale(served, by: EatenShare.half.factor)
        XCTAssertEqual(half, Nutrients(kcal: 400, protein: 25, carbs: 45, fat: 15))

        let full = MealEstimate.plateSpan(kcal: served.kcal, protein: served.protein, confidence: .medium, mixedDish: false)
        let halfSpan = MealEstimate.plateSpan(kcal: half.kcal, protein: half.protein, confidence: .medium, mixedDish: false)
        XCTAssertLessThan(halfSpan.high, full.high)
        XCTAssertLessThanOrEqual(halfSpan.low, half.kcal)
        XCTAssertGreaterThanOrEqual(halfSpan.high, half.kcal)
        XCTAssertLessThan(halfSpan.proteinHigh, full.proteinHigh)

        let items = EatenShare.scale([MealItem(name: "Reis", grams: 200, kcal: 260, protein: 5, carbs: 56, fat: 1)], by: 0.5)
        XCTAssertEqual(items.first?.grams, 100)
        XCTAssertEqual(items.first?.kcal, 130)
    }

    // MARK: G-18 berichtigen und rückgängig

    func testSavedMealAmountCanBeCorrectedWithItsRange() {
        let meal = Meal(name: "Hähnchen", kcal: 750, protein: 72, confidence: "medium",
                        items: [MealItem(name: "Hähnchen", grams: 200, kcal: 400, protein: 60, carbs: 0, fat: 10)],
                        origin: .photo, kcalLow: 560, kcalHigh: 940, proteinLow: 54, proteinHigh: 90)
        meal.scaleAmount(by: 0.5)
        XCTAssertEqual(meal.kcal, 375)
        XCTAssertEqual(meal.protein, 36)
        XCTAssertEqual(meal.kcalSpan.low, 280)
        XCTAssertEqual(meal.kcalSpan.high, 470)
        XCTAssertEqual(meal.proteinSpan.low, 27)
        XCTAssertEqual(meal.proteinSpan.high, 45)
        XCTAssertEqual(meal.items.first?.grams, 100)
        XCTAssertTrue(meal.isEstimate, "eine Schätzung bleibt eine Schätzung")
        meal.scaleAmount(by: 0)
        XCTAssertEqual(meal.kcal, 375, "ungültiger Faktor ändert nichts")
    }

    func testDeletedMealComesBackUnchanged() {
        let meal = Meal(name: "Skyr", kcal: 260, protein: 24, confidence: "high", origin: .package)
        meal.confirmed = true
        let snapshot = MealSnapshot(meal)
        let again = snapshot.makeMeal()
        XCTAssertEqual(again.id, meal.id)
        XCTAssertEqual(again.date, meal.date)
        XCTAssertEqual(again.kcal, 260)
        XCTAssertEqual(again.origin, .package)
        XCTAssertTrue(again.confirmed)
        XCTAssertEqual(MealSnapshot(again), snapshot)
    }

    // MARK: G-19 Ideen

    private let list = FillUpFood.ranked(remainingKcal: 900, remainingProtein: 40, appetite: "hard")

    func testAtMostTwoIdeasAndOwnFoodsFirst() {
        let own = [TodayIdeas.Own(id: "fav:porridge", name: "Porridge", kcal: 450, protein: 15),
                   TodayIdeas.Own(id: "fav:big", name: "Riesenpizza", kcal: 2400, protein: 90)]
        let ideas = TodayIdeas.pick(own: own, list: list, remainingKcal: 900)
        XCTAssertEqual(ideas.count, 2)
        XCTAssertEqual(ideas.first?.name, "Porridge")
        XCTAssertTrue(ideas.first?.isOwn ?? false)
        XCTAssertFalse(ideas.contains { $0.name == "Riesenpizza" }, "nichts, das weit über die Lücke geht")
        XCTAssertLessThanOrEqual(TodayIdeas.pick(own: [], list: list, remainingKcal: 900).count, TodayIdeas.limit)
        XCTAssertTrue(TodayIdeas.pick(own: own, list: list, remainingKcal: 50).isEmpty, "ohne Lücke keine Idee")
        // „Andere Idee“ wechselt nur zwischen den beiden.
        XCTAssertEqual(TodayIdeas.current(ideas, index: 2), ideas.first)
    }

    func testSkipTodayAndPauseHideIdeasAndProtectionAlwaysDoes() {
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 12)) ?? .now
        let tomorrow = now.addingTimeInterval(86_400)
        let today = TodayIdeas.dayKey(now, calendar: calendar)
        XCTAssertTrue(TodayIdeas.shows(paused: false, skippedDay: "", now: now, protection: .none, calendar: calendar))
        XCTAssertFalse(TodayIdeas.shows(paused: false, skippedDay: today, now: now, protection: .none, calendar: calendar))
        XCTAssertTrue(TodayIdeas.shows(paused: false, skippedDay: today, now: tomorrow, protection: .none, calendar: calendar),
                      "„Heute nichts vorschlagen“ gilt nur heute")
        XCTAssertFalse(TodayIdeas.shows(paused: true, skippedDay: "", now: tomorrow, protection: .none, calendar: calendar),
                       "Pause bleibt, bis sie im Profil aufgehoben wird")
        for protection in [Protection.lowBMI, .edCaution, .both] {
            XCTAssertFalse(TodayIdeas.shows(paused: false, skippedDay: "", now: now, protection: protection, calendar: calendar))
        }
    }
}
