import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Körper, Apple Health und Einheiten (Abgleich Zeilen 2, 4, 121, 157–177): reine Regeln ohne Ansicht und ohne HealthKit.
final class BodyHealthTests: XCTestCase {
    private let de = Locale(identifier: "de_DE")
    private let en = Locale(identifier: "en_US")
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, hour: Int = 9) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    // MARK: Einheiten (Zeile 174)

    func testMetricTextStaysUntouched() {
        let text = "Noch 1.250 kcal, Ziel 74 kg, +1,5 cm"
        XCTAssertEqual(Units.localize(text, mass: .kg, length: .cm, energy: .kcal, locale: de), text)
    }

    func testConvertsNumbersWithUnitsInGerman() {
        XCTAssertEqual(Units.localize("Ziel 74 kg", mass: .lb, length: .cm, energy: .kcal, locale: de), "Ziel 163,1 lb")
        XCTAssertEqual(Units.localize("+1,5 cm seit der ersten Messung", mass: .kg, length: .inch, energy: .kcal, locale: de),
                       "+0,6 in seit der ersten Messung")
        XCTAssertEqual(Units.localize("Noch 1.000 kcal", mass: .kg, length: .cm, energy: .kJ, locale: de), "Noch 4.184 kJ")
    }

    func testConvertsRangesAndCounterInEnglish() {
        XCTAssertEqual(Units.localize("560–940 kcal", mass: .kg, length: .cm, energy: .kJ, locale: en), "2,343–3,933 kJ")
        XCTAssertEqual(Units.localize("640 / 2,870 kcal", mass: .kg, length: .cm, energy: .kJ, locale: en), "2,678 / 12,008 kJ")
        XCTAssertEqual(Units.localize("+0.5 kg per week", mass: .lb, length: .cm, energy: .kcal, locale: en), "+1.1 lb per week")
    }

    func testLeavesUnitWordsWithoutNumbersAlone() {
        let text = "kcal-Ziel und Kalorien (kcal), Woche 3"
        XCTAssertEqual(Units.localize(text, mass: .lb, length: .inch, energy: .kJ, locale: de), text)
    }

    func testRoundTripStaysMetric() {
        XCTAssertEqual(Units.kg(fromDisplay: Units.displayMass(72.5, .lb), .lb), 72.5, accuracy: 0.0001)
        XCTAssertEqual(Units.cm(fromDisplay: Units.displayLength(34, .inch), .inch), 34, accuracy: 0.0001)
        XCTAssertEqual(Units.kcal(fromDisplay: Units.displayEnergy(2450, .kJ), .kJ), 2450, accuracy: 0.0001)
        // 160,0 lb eingetippt bleibt 160,0 lb nach dem Speichern.
        XCTAssertEqual(Units.displayMass(Units.storedKg(fromDisplay: 160, .lb), .lb), 160, accuracy: 0.001)
    }

    // MARK: Körperfett und Maße (Zeilen 157–162)

    func testBodyFatChangeNeedsTwoValues() {
        XCTAssertEqual(BodyMath.change(first: 14.2, last: 15.14), 0.9)
        XCTAssertNil(BodyMath.change(first: nil, last: 15))
        XCTAssertNil(BodyMath.change(first: 0, last: 15))
    }

    func testTrackedMeasuresDefaultAndOrder() {
        XCTAssertEqual(BodyMath.decodeTracked(""), BodyMath.defaultTracked)
        XCTAssertEqual(BodyMath.decodeTracked("calfLeft,neck,unknown"), [.neck, .calfLeft])
        XCTAssertEqual(BodyMath.encodeTracked([.waist, .neck]), "neck,waist")
        XCTAssertEqual(MeasureChange.Part.allCases.count, 24) // Paket P6 (Nr. 32): 24 Stellen.
    }

    func testSeriesSkipsUnmeasuredAndValueOnDay() {
        let points = BodyMath.series([(day(2026, 11, 1), 33), (day(2026, 11, 8), 0), (day(2026, 11, 15), 34)])
        XCTAssertEqual(points.count, 2)
        XCTAssertEqual(BodyMath.value(on: day(2026, 11, 10), in: points, calendar: calendar)?.cm, 33)
        XCTAssertEqual(BodyMath.value(on: day(2026, 11, 15, hour: 6), in: points, calendar: calendar)?.cm, 34)
        XCTAssertNil(BodyMath.value(on: day(2026, 10, 1), in: points, calendar: calendar))
    }

    @MainActor
    func testBodyMeasureStoresEverySite() throws {
        let container = try ModelContainer(for: BodyMeasure.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let measure = BodyMeasure(date: .now)
        container.mainContext.insert(measure)
        for (index, part) in MeasureChange.Part.allCases.enumerated() { measure.set(part, Double(20 + index)) }
        for (index, part) in MeasureChange.Part.allCases.enumerated() { XCTAssertEqual(measure.value(part), Double(20 + index)) }
        XCTAssertEqual(measure.allValues.count, MeasureChange.Part.allCases.count)
    }

    func testDaySnapshotCollectsOneDay() {
        let snap = BodyDaySnapshot.make(day: day(2026, 11, 15),
                                        weights: [(day(2026, 11, 15, hour: 7), 70.2), (day(2026, 11, 14), 70)],
                                        bodyFat: [(day(2026, 11, 15), 15.1)],
                                        measures: [(day(2026, 11, 15), [.chest: 95, .neck: 0])],
                                        cycleDays: [], calendar: calendar)
        XCTAssertEqual(snap.weightKg, 70.2)
        XCTAssertEqual(snap.bodyFat, 15.1)
        XCTAssertEqual(snap.measures, [.chest: 95])
        XCTAssertFalse(snap.periodLogged)
        XCTAssertTrue(BodyDaySnapshot.make(day: day(2026, 11, 1), weights: [], bodyFat: [], measures: [], cycleDays: [], calendar: calendar).isEmpty)
    }

    // MARK: Zyklus (Zeile 166)

    func testCycleGroupsConsecutiveDaysNewestFirst() {
        let days = [day(2026, 10, 1), day(2026, 10, 2), day(2026, 10, 3), day(2026, 10, 29), day(2026, 10, 30), day(2026, 10, 2, hour: 20)]
        let periods = BodyMath.periods(days, calendar: calendar)
        XCTAssertEqual(periods.map(\.days), [2, 3])
        XCTAssertEqual(BodyMath.gaps(periods, calendar: calendar), [28])
    }

    func testCycleIsOffByDefault() {
        let defaults = UserDefaults(suiteName: "cycle-test")!
        defaults.removePersistentDomain(forName: "cycle-test")
        XCTAssertFalse(defaults.bool(forKey: BodyMath.cycleEnabledKey))
    }

    // MARK: Apple Health (Zeilen 2, 121, 168–171)

    func testImportSkipsOwnDaysAndKeepsNewestPerDay() {
        let readings = [
            HealthMerge.Reading(date: day(2026, 11, 10, hour: 7), value: 70.0),
            HealthMerge.Reading(date: day(2026, 11, 10, hour: 21), value: 70.8),
            HealthMerge.Reading(date: day(2026, 11, 11), value: 71.0),
            HealthMerge.Reading(date: day(2026, 11, 12), value: 70.5),
            HealthMerge.Reading(date: day(2026, 11, 13), value: 900)
        ]
        let picked = HealthMerge.toImport(readings: readings, ownDays: [day(2026, 11, 11, hour: 8)],
                                          importedDays: [day(2026, 11, 12)], range: 30...250, calendar: calendar)
        XCTAssertEqual(picked.map(\.value), [70.8])
    }

    func testNutritionDiffWritesChangedAndRemovesEmptiedDays() {
        let meals: [(date: Date, kcal: Double, protein: Double, carbs: Double, fat: Double)] = [
            (day(2026, 11, 14), 600, 30, 70, 20), (day(2026, 11, 14, hour: 13), 700, 40, 80, 25), (day(2026, 11, 15), 500, 20, 60, 15)
        ]
        let totals = HealthMerge.dayTotals(meals: meals, since: day(2026, 11, 1), calendar: calendar)
        XCTAssertEqual(totals["2026-11-14"], [1300, 70, 150, 45])
        let written = ["2026-11-14": "1300|70|150|45", "2026-11-15": "400|20|60|15", "2026-11-13": "900|50|90|30"]
        let change = HealthMerge.diff(current: totals, written: written, windowKeys: ["2026-11-13", "2026-11-14", "2026-11-15"])
        XCTAssertEqual(Array(change.write.keys), ["2026-11-15"])
        XCTAssertEqual(change.remove, ["2026-11-13"])
    }

    func testStepsAverageIgnoresDaysWithoutData() {
        let days = [HealthMerge.Reading(date: .now, value: 8000), HealthMerge.Reading(date: .now, value: 0), HealthMerge.Reading(date: .now, value: 6000)]
        XCTAssertEqual(HealthMerge.averageSteps(days), 7000)
        XCTAssertNil(HealthMerge.averageSteps([]))
    }

    func testHealthIsOffByDefault() {
        for key in [HealthSettings.readSteps, HealthSettings.readWeight, HealthSettings.readBodyFat,
                    HealthSettings.writeNutrition, HealthSettings.writeWeight] {
            XCTAssertFalse(UserDefaults.standard.bool(forKey: key), key)
        }
    }

    func testDayKeyRoundTrip() {
        let key = HealthMerge.dayKey(day(2026, 3, 7), calendar: calendar)
        XCTAssertEqual(key, "2026-03-07")
        XCTAssertEqual(HealthBridge.date(fromKey: key, calendar: calendar), calendar.startOfDay(for: day(2026, 3, 7)))
    }

    // MARK: Schutz

    func testBodyChangesHiddenOnlyWithEatingDisorderCaution() {
        let year = Calendar.current.component(.year, from: .now) - 25
        func plan(_ weight: String, _ ed: String) -> GainPlan {
            GainPlan.make(from: OnboardingAnswers(values: ["goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
                                                           "weight": weight, "target": "75", "edHistory": ed]))
        }
        XCTAssertTrue(Protection.showsBodyChanges(plan: plan("70", "no")))
        XCTAssertFalse(Protection.showsBodyChanges(plan: plan("70", "yes")))
        XCTAssertTrue(Protection.offersHealthImport(plan: plan("70", "no")))
        XCTAssertFalse(Protection.offersHealthImport(plan: plan("70", "yes")))
    }

    /// D85: Beispielzeile wechselt mit der Einheit (lb größer als kg, kJ größer als kcal).
    func testUnitsPreviewLine() {
        let metric = Units.previewLine(mass: .kg, length: .cm, energy: .kcal)
        let imperial = Units.previewLine(mass: .lb, length: .inch, energy: .kJ)
        XCTAssertNotEqual(metric, imperial)
        XCTAssertTrue(metric.contains(Units.symbol(Units.Mass.kg)))
        XCTAssertTrue(imperial.contains(Units.symbol(Units.Mass.lb)))
        XCTAssertTrue(imperial.contains(Units.symbol(Units.Energy.kJ)))
    }

    /// D91: Tempo im Plan in der gewählten Einheit.
    func testPlanPaceUnits() {
        XCTAssertTrue(PlanRevealUnits.paceText(0.25, .kg).hasSuffix(" kg"))
        XCTAssertTrue(PlanRevealUnits.paceText(0.25, .lb).hasSuffix(" lb"))
    }

    /// D94: fertige lb-Texte bleiben, kg-Texte werden einmal umgerechnet (keine doppelte Umrechnung).
    func testLocalizeNoDoubleConversion() {
        let de = Locale(identifier: "de_DE")
        let lbText = "Tempo: +0,66 lb/Woche"
        XCTAssertEqual(Units.localize(lbText, mass: .lb, length: .cm, energy: .kcal, locale: de), lbText)
        let converted = Units.localize("Tempo: +0,3 kg/Woche", mass: .lb, length: .cm, energy: .kcal, locale: de)
        XCTAssertTrue(converted.contains("lb"))
        XCTAssertFalse(converted.contains("kg"))
        XCTAssertEqual(Units.localize(converted, mass: .lb, length: .cm, energy: .kcal, locale: de), converted)
    }
}
