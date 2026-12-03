import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P5 „Übersicht und Auswertungen“ (Nr. 25–30): reine Rechnungen ohne Ansicht.
final class P5OverviewTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        c.firstWeekday = 2
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h)) ?? .now
    }

    private func plan(goal: String = "gain", weight: String = "65", target: String = "75") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": weight, "target": target,
            "edHistory": "no"
        ]))
    }

    // MARK: Nr. 29 Export

    func testExportRangeOrdersAndIncludesBothDays() {
        let r = ExportRange.make(day(2026, 11, 10), day(2026, 11, 3), calendar: calendar)
        XCTAssertEqual(r.from, calendar.startOfDay(for: day(2026, 11, 3)))
        XCTAssertEqual(r.dayCount(calendar: calendar), 8)
        XCTAssertTrue(r.contains(day(2026, 11, 10, 23), calendar: calendar))
        XCTAssertFalse(r.contains(day(2026, 11, 11, 0), calendar: calendar))
        XCTAssertFalse(r.contains(day(2026, 11, 2, 23), calendar: calendar))
    }

    func testFullExportHasOneRowPerDayWithDataAndAllParts() {
        var input = FullExportInput()
        input.meals = [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30),
                       Meal(date: day(2026, 11, 3, 13), name: "Reis", kcal: 700, protein: 20),
                       Meal(date: day(2026, 11, 1, 13), name: "Vorher", kcal: 999, protein: 1)]
        input.weights = [(date: day(2026, 11, 3, 7), kg: 70.0), (date: day(2026, 11, 5, 7), kg: 70.4)]
        input.bodyFat = [(date: day(2026, 11, 5, 7), percent: 18.5)]
        input.measures = [(date: day(2026, 11, 4, 7), values: [.waist: 82.0])]
        let range = ExportRange.make(day(2026, 11, 2), day(2026, 11, 6), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: Set(ExportPart.allCases), now: day(2026, 11, 7), calendar: calendar)
        // Kopf + 3 Tage (3., 4., 5.); der 1. liegt außerhalb.
        XCTAssertEqual(rows.count, 4)
        let header = rows[0]
        XCTAssertTrue(rows.allSatisfy { $0.count == header.count })
        XCTAssertEqual(rows[1][0], "2026-11-03")
        XCTAssertEqual(rows[1][1], "1000")              // feste Zahlen ohne „ca.“
        XCTAssertEqual(rows[1][5], "2")                 // zwei Mahlzeiten
        XCTAssertEqual(rows[1][6], "70.0")              // Gewicht
        XCTAssertEqual(rows[2][0], "2026-11-04")
        XCTAssertEqual(rows[2][1], "")                  // kein Essen: leer, nie 0
        XCTAssertEqual(rows[2][7], "70.0")              // Trend läuft weiter
        XCTAssertTrue(header.contains { $0.hasSuffix(" %") })   // Körperfett
        XCTAssertTrue(header.contains { $0.hasSuffix(" cm") })  // nur die gemessene Stelle
        XCTAssertEqual(header.filter { $0.hasSuffix(" cm") }.count, 1)
        XCTAssertEqual(rows[3].last(where: { !$0.isEmpty }), "18.5")
    }

    func testFullExportOnlyChosenParts() {
        var input = FullExportInput()
        input.meals = [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30)]
        input.weights = [(date: day(2026, 11, 4, 7), kg: 70.0)]
        let range = ExportRange.make(day(2026, 11, 1), day(2026, 11, 30), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: [.weight], now: day(2026, 12, 1), calendar: calendar)
        XCTAssertEqual(rows[0].count, 3)    // Datum, Gewicht, Trend
        XCTAssertEqual(rows.count, 2)       // nur der Wiegetag
    }

    func testFullExportNutrientsShowKnownShareNeverZero() {
        let known = Meal(date: day(2026, 11, 3, 8), name: "Haferflocken", kcal: 150, protein: 5)
        known.micros = ["fiber": 4.0]
        let photo = Meal(date: day(2026, 11, 3, 13), name: "Teller", kcal: 600, protein: 30)
        var input = FullExportInput()
        input.meals = [known, photo]
        let range = ExportRange.make(day(2026, 11, 3), day(2026, 11, 3), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: [.nutrients], now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(rows[0].count, 3)    // Datum, Ballaststoffe, „bekannt aus“
        XCTAssertEqual(rows[1][1], "4.0")
        XCTAssertEqual(rows[1][2], T("p5.export.basis", 1, 2))
    }

    func testTargetsUseHistoryBeforeLastChange() {
        let p = plan()
        var old = GoalRecord(date: day(2026, 10, 1), kind: .newPlan, plan: p, before: nil)
        old.kcalTarget = 2800
        let latest = GoalRecord(date: day(2026, 11, 10), kind: .kcal, plan: p, before: nil)
        let before = FullExport.targets(on: day(2026, 11, 5), plan: p, records: [latest, old], calendar: calendar)
        XCTAssertEqual(before.kcal, 2800)
        XCTAssertNil(before.protein)
        let after = FullExport.targets(on: day(2026, 11, 12), plan: p, records: [old, latest], calendar: calendar)
        XCTAssertEqual(after.kcal, p.kcalTarget(on: calendar.startOfDay(for: day(2026, 11, 12)), calendar: calendar))
        XCTAssertNotNil(after.protein)
        XCTAssertNil(FullExport.targets(on: day(2026, 11, 5), plan: nil, records: [], calendar: calendar).kcal)
    }
}
