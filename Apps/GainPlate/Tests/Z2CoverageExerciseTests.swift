import XCTest
@testable import GainPlate

/// DA-Z2-0004: Tests für `Exercise.swift` (Bewegung): Arten, Stärken, Speicher-Abbild für die Sicherung,
/// MET-Rechnung in den Randfällen und Anzeigeregeln je Schutzzustand. Ohne Oberfläche, ohne Speicher.
final class Z2CoverageExerciseTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private let base = Date(timeIntervalSince1970: 1_800_000_000)

    // MARK: Arten und Stärken

    func testKindsHaveUniqueIdsAndSymbols() {
        let kinds = ExerciseKind.allCases
        XCTAssertEqual(kinds.count, 8)
        XCTAssertEqual(Set(kinds.map(\.rawValue)).count, kinds.count)
        XCTAssertEqual(Set(kinds.map(\.symbol)).count, kinds.count)
        for kind in kinds {
            XCTAssertEqual(kind.id, kind.rawValue)
            XCTAssertFalse(kind.symbol.isEmpty)
            XCTAssertEqual(ExerciseKind(rawValue: kind.rawValue), kind)
        }
        XCTAssertNil(ExerciseKind(rawValue: "kite"))
    }

    func testIntensitiesAreOrderedFromLightToVigorous() {
        XCTAssertEqual(ExerciseIntensity.allCases, [.light, .moderate, .vigorous])
        XCTAssertEqual(ExerciseIntensity.allCases.map(\.id), ["light", "moderate", "vigorous"])
        XCTAssertNil(ExerciseIntensity(rawValue: "extreme"))
    }

    // MARK: Eintrag

    func testEntryStoresTextValuesAndDefaults() {
        let entry = ExerciseEntry(date: base, kind: .cycling, minutes: 45, intensity: .vigorous, kcal: 500)
        XCTAssertEqual(entry.kind, "cycling")
        XCTAssertEqual(entry.intensity, "vigorous")
        XCTAssertEqual(entry.kindValue, .cycling)
        XCTAssertEqual(entry.intensityValue, .vigorous)
        XCTAssertEqual(entry.source, "")
        XCTAssertEqual(entry.healthID, "")
        XCTAssertFalse(entry.isFromHealth, "selbst eingetragen")
        XCTAssertEqual(ExerciseEntry.healthSource, "health")
    }

    func testEntryFromHealthIsRecognised() {
        let entry = ExerciseEntry(date: base, kind: .running, minutes: 30, intensity: .moderate, kcal: 300,
                                  source: ExerciseEntry.healthSource, healthID: "W-7")
        XCTAssertTrue(entry.isFromHealth)
        XCTAssertEqual(entry.healthID, "W-7")
        entry.source = "other"
        XCTAssertFalse(entry.isFromHealth)
    }

    func testUnknownStoredTextFallsBackToDefaults() {
        let entry = ExerciseEntry(date: base, kind: .walking, minutes: 10, intensity: .light, kcal: 30)
        entry.kind = "kite"
        entry.intensity = "extreme"
        XCTAssertEqual(entry.kindValue, .other, "ein unbekannter Wert macht den Eintrag nicht unlesbar")
        XCTAssertEqual(entry.intensityValue, .moderate)
    }

    // MARK: Abbild für die Sicherung

    func testRecordRoundTripKeepsEveryField() {
        let entry = ExerciseEntry(date: base, kind: .swimming, minutes: 42.5, intensity: .light, kcal: 275,
                                  source: ExerciseEntry.healthSource, healthID: "W-9")
        let copy = ExerciseRecord(entry).model()
        XCTAssertEqual(copy.id, entry.id)
        XCTAssertEqual(copy.date, entry.date)
        XCTAssertEqual(copy.kind, "swimming")
        XCTAssertEqual(copy.minutes, 42.5)
        XCTAssertEqual(copy.intensity, "light")
        XCTAssertEqual(copy.kcal, 275)
        XCTAssertEqual(copy.source, "health")
        XCTAssertEqual(copy.healthID, "W-9")
    }

    func testRecordKeepsTextOfFutureKindsUnchanged() {
        let entry = ExerciseEntry(date: base, kind: .yoga, minutes: 20, intensity: .light, kcal: 50)
        entry.kind = "climbing"
        entry.intensity = "ultra"
        let copy = ExerciseRecord(entry).model()
        XCTAssertEqual(copy.kind, "climbing")
        XCTAssertEqual(copy.intensity, "ultra")
        XCTAssertEqual(copy.kindValue, .other)
        XCTAssertEqual(copy.intensityValue, .moderate)
    }

    func testEmptyRecordGivesModelDefaults() {
        let copy = ExerciseRecord().model()
        XCTAssertEqual(copy.kind, ExerciseKind.other.rawValue)
        XCTAssertEqual(copy.intensity, ExerciseIntensity.moderate.rawValue)
        XCTAssertEqual(copy.minutes, 0)
        XCTAssertEqual(copy.kcal, 0)
        XCTAssertEqual(copy.source, "")
        XCTAssertEqual(copy.healthID, "")
        XCTAssertFalse(copy.isFromHealth)
    }

    func testRecordSurvivesJSONAndOldFilesWithoutFields() throws {
        let entry = ExerciseEntry(date: base, kind: .strength, minutes: 60, intensity: .moderate, kcal: 350)
        let data = try JSONEncoder().encode(ExerciseRecord(entry))
        let decoded = try JSONDecoder().decode(ExerciseRecord.self, from: data)
        XCTAssertEqual(decoded.id, entry.id)
        XCTAssertEqual(decoded.kind, "strength")
        XCTAssertEqual(decoded.minutes, 60)
        // Ältere Sicherung ohne Felder: alles optional, es gelten die Vorgaben.
        let old = try JSONDecoder().decode(ExerciseRecord.self, from: Data("{}".utf8))
        XCTAssertNil(old.id)
        XCTAssertEqual(old.model().minutes, 0)
        let partial = try JSONDecoder().decode(ExerciseRecord.self, from: Data(#"{"kind":"yoga","minutes":15}"#.utf8))
        XCTAssertEqual(partial.model().kindValue, .yoga)
        XCTAssertEqual(partial.model().minutes, 15)
    }

    func testRecordWithGivenIdKeepsIt() {
        var record = ExerciseRecord()
        let id = UUID()
        record.id = id
        XCTAssertEqual(record.model().id, id)
    }

    // MARK: MET-Rechnung

    func testMETSpotValuesFromTheCompendium() {
        XCTAssertEqual(ExerciseMET.value(.walking, .light), 2.8)
        XCTAssertEqual(ExerciseMET.value(.running, .vigorous), 11.8)
        XCTAssertEqual(ExerciseMET.value(.cycling, .light), 4.0)
        XCTAssertEqual(ExerciseMET.value(.swimming, .vigorous), 9.8)
        XCTAssertEqual(ExerciseMET.value(.strength, .moderate), 5.0)
        XCTAssertEqual(ExerciseMET.value(.yoga, .light), 2.3)
        XCTAssertEqual(ExerciseMET.value(.workout, .vigorous), 8.0)
        XCTAssertEqual(ExerciseMET.value(.other, .light), 2.5)
    }

    func testMETTableIsPlausibleForEveryCombination() {
        for kind in ExerciseKind.allCases {
            for intensity in ExerciseIntensity.allCases {
                let met = ExerciseMET.value(kind, intensity)
                XCTAssertTrue(met.isFinite)
                XCTAssertGreaterThan(met, 1, "\(kind) \(intensity)")
                XCTAssertLessThan(met, 15, "\(kind) \(intensity)")
            }
        }
    }

    func testKcalRoundsToFive() {
        // 2,3 × 70 kg × 0,5 h = 80,5 → 80
        XCTAssertEqual(ExerciseMET.kcal(kind: .yoga, intensity: .light, minutes: 30, weightKg: 70), 80)
        // 6,0 × 90 kg × 1/3 h = 180
        XCTAssertEqual(ExerciseMET.kcal(kind: .running, intensity: .light, minutes: 20, weightKg: 90), 180)
        for kind in ExerciseKind.allCases {
            for intensity in ExerciseIntensity.allCases {
                let kcal = ExerciseMET.kcal(kind: kind, intensity: intensity, minutes: 37, weightKg: 83)
                XCTAssertEqual(kcal.truncatingRemainder(dividingBy: 5), 0, "\(kind) \(intensity)")
            }
        }
    }

    func testKcalGrowsWithMinutesAndStopsAtTheCap() {
        let short = ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: 30, weightKg: 70)
        let long = ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: 60, weightKg: 70)
        XCTAssertGreaterThan(long, short)
        let atCap = ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: ExerciseMET.maxMinutes, weightKg: 70)
        XCTAssertEqual(ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: ExerciseMET.maxMinutes + 1, weightKg: 70), atCap)
        XCTAssertGreaterThan(atCap, long)
    }

    func testKcalIgnoresUnusableInput() {
        let fallback = ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: ExerciseMET.fallbackKg)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: -5), fallback)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: .nan), fallback)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: .infinity), fallback)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: .nan, weightKg: 70), 0)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: .infinity, weightKg: 70), 0)
    }

    func testOneMinuteStillCountsButAFewSecondsRoundToZero() {
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 1, weightKg: 70), 5)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 0.1, weightKg: 70), 0)
    }

    // MARK: Regeln

    func testRulesPerGateState() {
        for state in GateState.allCombinations {
            XCTAssertEqual(ExerciseRules.showsSection(state), !state.protection)
            XCTAssertEqual(ExerciseRules.showsKcal(state), !state.protection && !state.numberFree)
        }
        XCTAssertTrue(ExerciseRules.showsKcal(.littleAppetiteOnly), "wenig Appetit ändert die Zahlen nicht")
    }

    func testImportsWorkoutsTable() {
        XCTAssertTrue(ExerciseRules.importsWorkouts(stored: true, protection: false))
        XCTAssertFalse(ExerciseRules.importsWorkouts(stored: true, protection: true))
        XCTAssertFalse(ExerciseRules.importsWorkouts(stored: false, protection: false))
        XCTAssertFalse(ExerciseRules.importsWorkouts(stored: false, protection: true))
    }

    func testEntriesOfADayAreSortedByTimeAndOtherDaysLeftOut() throws {
        let day = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 7)))
        let evening = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 19)))
        let noon = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 12)))
        let nextDay = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 4, hour: 7)))
        let a = ExerciseEntry(date: evening, kind: .running, minutes: 30, intensity: .moderate, kcal: 300)
        let b = ExerciseEntry(date: day, kind: .yoga, minutes: 20, intensity: .light, kcal: 50)
        let c = ExerciseEntry(date: noon, kind: .walking, minutes: 40, intensity: .light, kcal: 100)
        let d = ExerciseEntry(date: nextDay, kind: .walking, minutes: 40, intensity: .light, kcal: 100)
        let list = ExerciseRules.entries([a, d, b, c], on: noon, calendar: cal)
        XCTAssertEqual(list.map(\.kind), ["yoga", "walking", "running"])
        XCTAssertTrue(ExerciseRules.entries([], on: noon, calendar: cal).isEmpty)
        XCTAssertTrue(ExerciseRules.entries([d], on: noon, calendar: cal).isEmpty)
    }

    func testTotalsOfNothingAndOfFractions() {
        let none = ExerciseRules.totals([])
        XCTAssertEqual(none.minutes, 0)
        XCTAssertEqual(none.kcal, 0)
        let entries = [
            ExerciseEntry(date: base, kind: .walking, minutes: 12.5, intensity: .light, kcal: 40),
            ExerciseEntry(date: base, kind: .walking, minutes: 7.5, intensity: .light, kcal: 25)
        ]
        let sum = ExerciseRules.totals(entries)
        XCTAssertEqual(sum.minutes, 20)
        XCTAssertEqual(sum.kcal, 65)
    }

    func testExerciseNeverChangesTheDailyTarget() {
        XCTAssertFalse(ExerciseRules.changesDailyTarget)
    }
}
