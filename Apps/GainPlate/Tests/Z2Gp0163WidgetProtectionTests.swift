import XCTest
import PhotoCoreShared
@testable import GainPlate

/// GP-0163: Widgets und Uhr im Schutzfall und in der zahlenarmen Ansicht ohne Mahlzeitnamen, ohne Zahlen und ohne
/// Gläserzahl; der Name kommt im Schutzfall gar nicht erst in die App-Gruppe; die Komplikationen folgen dem Schalter
/// „Zahlen auf dem Sperrbildschirm“. Fester Zeitpunkt und feste Zeitzone, nie die aktuelle Uhrzeit.
final class Z2Gp0163WidgetProtectionTests: XCTestCase {
    /// 30.11.2026, 11:33 UTC (Montag), fest.
    private let now = Date(timeIntervalSince1970: 1_796_038_400)
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? TimeZone(secondsFromGMT: 3600)!
        return c
    }

    private var groups: [String] = []

    private func group() -> String {
        let name = "test.gainplate.gp0163.\(UUID().uuidString)"
        groups.append(name)
        return name
    }

    override func tearDown() {
        for name in groups { UserDefaults().removePersistentDomain(forName: name) }
        groups = []
        super.tearDown()
    }

    private let meal = WidgetLastMeal(id: "m1", name: "Haferflocken mit Skyr", kcal: 600, low: 500, high: 700, protein: 30,
                                      proteinLow: 25, proteinHigh: 35, estimated: true)

    /// Was die App fürs Widget ablegt (gleiche Regel wie `ProtectionRefresh.apply`).
    private func widgetNumberFree(_ gate: GateState) -> Bool { !ProtectionGate.showsNumbers(.homeWidget, gate) }

    // MARK: Widgets

    func testNoMealNameAndNoGlassCountInProtectionOrFewNumbers() {
        for gate in GateState.allCombinations {
            let numberFree = widgetNumberFree(gate)
            if gate.protection || gate.numberFree {
                XCTAssertTrue(numberFree, "\(gate)")
                XCTAssertFalse(GainWidget.showsMealName(standByLike: false, numberFree: numberFree), "\(gate)")
                XCTAssertFalse(GainWidget.showsGlassCount(numberFree: numberFree), "\(gate)")
                // Startbildschirm, Sperrbildschirm und StandBy: überall ohne Zahlen, auch mit eigener Wahl.
                for lock in [false, true] {
                    for isLockScreen in [false, true] {
                        XCTAssertTrue(GainWidget.hidesNumbers(numberFree: numberFree, lockNumbers: lock, isLockScreen: isLockScreen))
                        XCTAssertTrue(GainWidget.hidesNumbers(numberFree: numberFree, lockNumbers: lock, isLockScreen: isLockScreen,
                                                              standByLike: true))
                    }
                }
            } else {
                XCTAssertTrue(GainWidget.showsMealName(standByLike: false, numberFree: numberFree), "\(gate)")
                XCTAssertTrue(GainWidget.showsGlassCount(numberFree: numberFree), "\(gate)")
            }
        }
    }

    func testStandByRuleUnchanged() {
        XCTAssertFalse(GainWidget.showsMealName(standByLike: true, numberFree: false))
        XCTAssertFalse(GainWidget.showsMealName(standByLike: true))
        XCTAssertTrue(GainWidget.showsMealName(standByLike: false))
    }

    // MARK: Ablage in der App-Gruppe

    func testMealNameIsNeverStoredInProtectionOrFewNumbers() throws {
        for gate in GateState.fourStates {
            let name = group()
            let store = SharedSnapshot(appGroup: name)
            let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
            WidgetActionStore.writeLastMeal(WidgetLastMeal.storable(meal, hidesName: gate.numberFree), to: store)
            let raw: String = try XCTUnwrap(defaults.string(forKey: WidgetActionStore.lastMealKey))
            let stored = try XCTUnwrap(WidgetActionStore.lastMeal(defaults))
            XCTAssertEqual(stored.id, "m1", "Knopf „Nochmal“ bleibt nutzbar: \(gate)")
            if gate.protection || gate.numberFree {
                XCTAssertFalse(raw.contains("Haferflocken"), "\(gate)")
                XCTAssertEqual(stored.name, "", "\(gate)")
            } else {
                XCTAssertEqual(stored.name, meal.name, "\(gate)")
            }
        }
    }

    func testSwitchingToProtectionOverwritesAStoredName() throws {
        let name = group()
        let store = SharedSnapshot(appGroup: name)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        WidgetActionStore.writeLastMeal(WidgetLastMeal.storable(meal, hidesName: GateState.normal.numberFree), to: store)
        XCTAssertEqual(WidgetActionStore.lastMeal(defaults)?.name, meal.name)
        // Wechsel in den Schutzfall: `DeviceSync` schreibt die Ablage neu, weil sich der abgelegte Wert ändert.
        let protected = WidgetLastMeal.storable(meal, hidesName: GateState.protectionCase.numberFree)
        XCTAssertNotEqual(protected, WidgetLastMeal.storable(meal, hidesName: false))
        WidgetActionStore.writeLastMeal(protected, to: store)
        XCTAssertFalse(try XCTUnwrap(defaults.string(forKey: WidgetActionStore.lastMealKey)).contains("Haferflocken"))
        // „Nochmal“ geht weiter (fester Zeitpunkt); der Auftrag trägt ebenfalls keinen Namen.
        XCTAssertTrue(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: defaults, now: now))
        XCTAssertEqual(WidgetActionStore.queue(defaults).first?.meal?.name, "")
        XCTAssertNil(WidgetLastMeal.storable(nil, hidesName: true))
    }

    // MARK: Uhr-Komplikation

    private func snapshot(_ gate: GateState) -> WatchDaySnapshot {
        WatchDaySnapshot(day: calendar.startOfDay(for: now), kcal: 2100, kcalLow: 1800, kcalHigh: 2400, estimated: true,
                         protein: 110, proteinLow: 85, proteinHigh: 135, kcalTarget: 3100, proteinTarget: 150,
                         calm: gate.protection, numberFree: !ProtectionGate.showsNumbers(.watch, gate))
    }

    func testComplicationFollowsTheLockScreenSwitch() {
        for gate in GateState.allCombinations {
            for stored in [false, true] {
                let day = snapshot(gate).withLockNumbers(stored: stored, gate: gate)
                XCTAssertEqual(day.complicationShowsNumbers, stored && !gate.numberFree, "\(gate) stored=\(stored)")
                if gate.protection || gate.numberFree { XCTAssertFalse(day.complicationShowsNumbers, "\(gate)") }
            }
        }
        // Ab Werk (Schalter aus): auch ohne Schutz keine Zahlen auf dem Zifferblatt.
        XCTAssertFalse(snapshot(.normal).withLockNumbers(stored: ProtectionDefaults.lockNumbers, gate: .normal)
            .complicationShowsNumbers)
    }

    func testOlderSnapshotWithoutSwitchShowsNoNumbersAndTheSwitchSurvivesMidnight() throws {
        let old = #"{"day":0,"kcal":100,"calm":false,"numberFree":false}"#.data(using: .utf8)
        let decoded = try XCTUnwrap(WatchDaySnapshot.decode(old))
        XCTAssertFalse(decoded.lockNumbers)
        XCTAssertFalse(decoded.complicationShowsNumbers)
        let on = snapshot(.normal).withLockNumbers(stored: true, gate: .normal)
        let back = try XCTUnwrap(WatchDaySnapshot.decode(on.encoded()))
        XCTAssertTrue(back.complicationShowsNumbers)
        let nextDay = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: now))
        let fresh = back.current(now: nextDay, calendar: calendar)
        XCTAssertEqual(fresh.kcal, 0)
        XCTAssertTrue(fresh.lockNumbers)
    }
}
