import XCTest
@testable import Haltungscheck

/// Einheit kg / lb: gespeichert wird immer kg, umgerechnet nur beim Zeigen und Eintippen.
final class WeightUnitTests: XCTestCase {
    func testPoundRoundTrip() {
        let lb = WeightUnit.lb
        for typed in [0, 2.5, 5, 45, 95, 132.5, 135, 137.25, 225, 315, 405.5, 999] as [Double] {
            XCTAssertEqual(lb.value(lb.kilograms(from: typed)), typed, accuracy: 1e-9, "\(typed) lb")
        }
        XCTAssertEqual(lb.kilograms(from: 1), 0.45359237, accuracy: 1e-12)
        XCTAssertEqual(lb.value(100), 220.46, accuracy: 1e-9)
    }

    func testKilogramUnchanged() {
        let kg = WeightUnit.kg
        for value in [0, 2.5, 60, 62.5, 61.23, 142.5] as [Double] {
            XCTAssertEqual(kg.value(value), value)
            XCTAssertEqual(kg.kilograms(from: value), value)
            XCTAssertEqual(kg.number(value), LogMath.kg(value))
        }
    }

    func testKilogramRoundTripThroughPounds() {
        // Alte kg-Werte bleiben beim Hin- und Herschalten erhalten (nichts wird umgespeichert).
        for stored in [20, 60, 62.5, 100, 142.5] as [Double] {
            let shown = WeightUnit.lb.value(stored)
            XCTAssertEqual(WeightUnit.lb.kilograms(from: shown), stored, accuracy: 0.003)
        }
    }

    func testDisplayRounding() {
        // lb wird auf 0,5 gerundet angezeigt: 60 kg = 132,28 lb → 132,5.
        XCTAssertEqual(WeightUnit.lb.number(60), LogMath.kg(132.5))
        XCTAssertEqual(WeightUnit.lb.number(WeightUnit.lb.kilograms(from: 135)), LogMath.kg(135))
        XCTAssertEqual(WeightUnit.lb.formatWhole(100), WeightUnit.lb.label(LogMath.kg(220)))
        XCTAssertTrue(WeightUnit.lb.format(100).contains(WeightUnit.lb.number(100)))
        XCTAssertTrue(WeightUnit.kg.format(62.5).contains(LogMath.kg(62.5)))
    }

    func testStepsAndIncrease() {
        XCTAssertEqual(WeightUnit.kg.step(kgIncrement: 2.5), 2.5)
        XCTAssertEqual(WeightUnit.kg.step(kgIncrement: 5), 5)
        XCTAssertEqual(WeightUnit.lb.step(kgIncrement: 2.5), 5)
        XCTAssertEqual(WeightUnit.kg.increased(60, kgIncrement: 2.5), 62.5)
        let lb = WeightUnit.lb
        XCTAssertEqual(lb.value(lb.increased(lb.kilograms(from: 135), kgIncrement: 2.5)), 140, accuracy: 1e-9)
        // Krumme Werte aus kg: erst auf 0,5 lb runden, dann +5 (60 kg → 132,5 → 137,5 lb).
        XCTAssertEqual(lb.value(lb.increased(60, kgIncrement: 2.5)), 137.5, accuracy: 1e-9)
    }

    func testWarmupsInPounds() {
        let lb = WeightUnit.lb
        let sets = lb.warmupSets(workKg: lb.kilograms(from: 225), ezBar: false, kgIncrement: 2.5)
        XCTAssertEqual(sets.compactMap(\.kg).map { lb.value($0) }, [45, 90, 135, 180])
        XCTAssertEqual(sets.map(\.reps), [10, 5, 3, 2])
        // kg wie bisher.
        XCTAssertEqual(WeightUnit.kg.warmupSets(workKg: 100, ezBar: false, kgIncrement: 2.5).map(\.kg), [20, 40, 60, 80])
    }

    func testPlatesInPounds() {
        let plates = WeightUnit.lb.plates
        XCTAssertEqual(LogMath.platesPerSide(target: 225, bar: 45, plates: plates).plates, [45, 45])
        XCTAssertEqual(LogMath.platesPerSide(target: 185, bar: 45, plates: plates).plates, [45, 25])
        XCTAssertEqual(LogMath.platesPerSide(target: 140, bar: 45, plates: plates).plates, [45, 2.5])
        XCTAssertEqual(LogMath.platesPerSide(target: 141, bar: 45, plates: plates).rest, 0.5)
        XCTAssertEqual(WeightUnit.lb.bars.first, 45)
        XCTAssertEqual(WeightUnit.kg.bars.first, 20)
        XCTAssertEqual(WeightUnit.lb.kgLookalike(45), 20)
        XCTAssertEqual(WeightUnit.kg.kgLookalike(25), 25)
    }

    func testRegionDefault() {
        XCTAssertEqual(WeightUnit.regionDefault(Locale(identifier: "en_US")), .lb)
        XCTAssertEqual(WeightUnit.regionDefault(Locale(identifier: "my_MM")), .lb)
        XCTAssertEqual(WeightUnit.regionDefault(Locale(identifier: "en_LR")), .lb)
        XCTAssertEqual(WeightUnit.regionDefault(Locale(identifier: "de_DE")), .kg)
        XCTAssertEqual(WeightUnit.regionDefault(Locale(identifier: "en_GB")), .kg)
    }

    func testVeryShortWorkout() {
        let done = LoggedExercise(liftID: "squat", sets: [LoggedSet(kind: .normal, kg: 60, reps: 5, done: true)])
        let open = LoggedExercise(liftID: "squat", sets: [LoggedSet(kind: .normal, kg: 60, reps: 5, done: false)])
        let now = Date.now
        XCTAssertTrue(ActiveWorkout(start: now.addingTimeInterval(-60), title: "T", entries: [done]).isVeryShort(now: now))
        XCTAssertFalse(ActiveWorkout(start: now.addingTimeInterval(-600), title: "T", entries: [done]).isVeryShort(now: now))
        XCTAssertTrue(ActiveWorkout(start: now.addingTimeInterval(-600), title: "T", entries: [open]).isVeryShort(now: now))
    }
}
