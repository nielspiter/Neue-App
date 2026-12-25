import XCTest
import PhotoCoreShared
@testable import GainPlate

/// GP-0164: Im Schutzfall und zahlenarm schickt das iPhone der Uhr keine kcal, keine Tagessummen, keine Gläserzahl, keine
/// Mahlzeitnamen und keine Favoriten; die letzte Mahlzeit liegt dann ohne kcal und Eiweiß in der App-Gruppe. Ältere
/// Uhr-Versionen lesen das Format weiter. Fester Zeitpunkt und feste Zeitzone, nie die aktuelle Uhrzeit.
final class Z2Gp0164WatchSparseTests: XCTestCase {
    /// 30.11.2026, 11:33 UTC (Montag), fest.
    private let now = Date(timeIntervalSince1970: 1_796_038_400)
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? TimeZone(secondsFromGMT: 3600)!
        return c
    }

    private var groups: [String] = []

    override func tearDown() {
        for name in groups { UserDefaults().removePersistentDomain(forName: name) }
        groups = []
        super.tearDown()
    }

    private func meals() -> [Meal] {
        [Meal(date: now.addingTimeInterval(-2 * 3600), name: "Haferflocken mit Skyr", kcal: 600, protein: 30, origin: .own),
         Meal(date: now.addingTimeInterval(-3600), name: "Linsensuppe", kcal: 450, protein: 25, origin: .own)]
    }

    private func favorite() -> FavoriteMeal {
        FavoriteMeal(from: Meal(date: now.addingTimeInterval(-3 * 24 * 3600), name: "Erdnussbrot", kcal: 380, protein: 14,
                                origin: .own), created: now.addingTimeInterval(-3 * 24 * 3600))
    }

    /// Wie `DeviceSync` den Stand für die Uhr baut (Wasser an, drei Gläser, Schalter „Zahlen auf dem Sperrbildschirm“ an).
    private func watchSnapshot(_ gate: GateState, meals: [Meal]? = nil) -> WatchDaySnapshot {
        WatchDaySnapshot.make(todayMeals: meals ?? self.meals(), favorites: [favorite()], weights: [WeightEntry(kg: 70)], plan: nil,
                              gate: gate, now: now, calendar: calendar)
            .withWater(allowed: true, glasses: 3, countedIDs: ["w1"])
            .withLockNumbers(stored: true, gate: gate)
    }

    func testProtectionAndFewNumbersSendOnlyWhatTheWatchShows() throws {
        for gate in GateState.fourStates {
            let day = watchSnapshot(gate)
            let json = String(decoding: try XCTUnwrap(day.encoded()), as: UTF8.self)
            if gate.protection { XCTAssertTrue(gate.numberFree, "\(gate)") }
            if gate.numberFree {
                XCTAssertTrue(day.numberFree, "\(gate)")
                // (b) Keine kcal und keine Tagessummen, kein Ziel, kein Gewicht.
                for value in [day.kcal, day.kcalLow, day.kcalHigh, day.protein, day.proteinLow, day.proteinHigh,
                              day.kcalTarget, day.proteinTarget] {
                    XCTAssertEqual(value, 0, "\(gate)")
                }
                XCTAssertFalse(day.estimated, "\(gate)")
                XCTAssertNil(day.lastWeightKg, "\(gate)")
                XCTAssertFalse(day.complicationShowsNumbers, "\(gate)")
                // Die Zahl der Mahlzeiten und „Nochmal“ bleiben: Kennung und Uhrzeit, sonst nichts.
                XCTAssertEqual(day.meals.count, 2, "\(gate)")
                for meal in day.meals {
                    XCTAssertEqual(meal.name, "", "\(gate)")
                    XCTAssertEqual([meal.kcal, meal.low, meal.high], [0, 0, 0], "\(gate)")
                    XCTAssertFalse(meal.id.isEmpty, "\(gate)")
                }
                // (c) Keine Mahlzeitnamen, keine Favoriten.
                XCTAssertTrue(day.favorites.isEmpty, "\(gate)")
                XCTAssertFalse(day.showsMealNames, "\(gate)")
                XCTAssertFalse(day.showsFavorites, "\(gate)")
                for name in ["Haferflocken", "Skyr", "Linsensuppe", "Erdnussbrot"] {
                    XCTAssertFalse(json.contains(name), "\(gate): \(name)")
                }
                // (a) „+1 Glas“ bleibt, die Gläserzahl geht nicht zur Uhr.
                XCTAssertTrue(day.waterOn, "\(gate)")
                XCTAssertFalse(day.showsGlassCount, "\(gate)")
                XCTAssertEqual(day.glasses, 0, "\(gate)")
                XCTAssertTrue(day.countedWaterIDs.isEmpty, "\(gate)")
            } else {
                XCTAssertFalse(day.numberFree, "\(gate)")
                XCTAssertEqual(day.kcal, 1050, "\(gate)")
                XCTAssertEqual(day.protein, 55, "\(gate)")
                XCTAssertEqual(day.meals.map(\.name), ["Haferflocken mit Skyr", "Linsensuppe"], "\(gate)")
                XCTAssertEqual(day.meals.map(\.kcal), [600, 450], "\(gate)")
                XCTAssertEqual(day.favorites.map(\.name), ["Erdnussbrot"], "\(gate)")
                XCTAssertTrue(day.showsMealNames && day.showsFavorites && day.showsGlassCount, "\(gate)")
                XCTAssertEqual(day.glasses, 3, "\(gate)")
                XCTAssertEqual(day.countedWaterIDs, ["w1"], "\(gate)")
                XCTAssertTrue(day.complicationShowsNumbers, "\(gate)")
            }
        }
    }

    func testMealIDsSurviveForRepeat() {
        let source = meals()
        let day = watchSnapshot(.protectionCase, meals: source)
        XCTAssertEqual(Set(day.meals.map(\.id)), Set(source.map(\.id.uuidString)))
        XCTAssertEqual(day.meals.map(\.date), source.map(\.date))
        // „Nochmal“ von der Uhr findet die Mahlzeit über die Kennung, ganz ohne Namen auf der Uhr.
        let entry = WatchEntry(kind: .repeatMeal, refID: day.meals[0].id, date: now)
        guard case .meal(let repeated) = WatchEntryApplier.apply(entry, favorites: [], todayMeals: source) else {
            return XCTFail("Nochmal muss eine Mahlzeit ergeben")
        }
        XCTAssertEqual(repeated.name, "Haferflocken mit Skyr")
        XCTAssertEqual(repeated.kcal, 600)
    }

    func testSparseIsUnchangedWithoutProtection() {
        let day = WatchDaySnapshot(day: calendar.startOfDay(for: now), kcal: 2100, kcalLow: 1800, kcalHigh: 2400, estimated: true,
                                   protein: 110, proteinLow: 85, proteinHigh: 135, kcalTarget: 3100, proteinTarget: 150, calm: false,
                                   meals: [WatchMeal(id: "a", name: "Pasta", date: now, kcal: 800, low: 700, high: 900)],
                                   favorites: [WatchFavorite(id: "f", name: "Brot", kcal: 300, low: 300, high: 300, protein: 10)])
        XCTAssertEqual(day.dataSparse(), day)
    }

    // MARK: Ältere Uhr und älteres iPhone

    func testOlderWatchStillFindsEveryFieldItNeeds() throws {
        let sparse = watchSnapshot(.protectionCase)
        let data = try XCTUnwrap(sparse.encoded())
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        // Felder, die schon die erste Uhr-Version ohne Ersatzwert las: alle da.
        for key in ["day", "kcal", "kcalLow", "kcalHigh", "estimated", "protein", "proteinLow", "proteinHigh", "kcalTarget",
                    "proteinTarget", "calm", "massUnit", "energyUnit", "meals", "favorites", "numberFree"] {
            XCTAssertNotNil(object[key], key)
        }
        let meals = try XCTUnwrap(object["meals"] as? [[String: Any]])
        XCTAssertEqual(meals.count, 2)
        for meal in meals {
            for key in ["id", "name", "date", "kcal", "low", "high"] { XCTAssertNotNil(meal[key], key) }
        }
        XCTAssertEqual(WatchDaySnapshot.decode(data), sparse)
    }

    func testWatchHidesNamesEvenIfAnOlderPhoneSendsThem() throws {
        let old = #"{"day":0,"kcal":900,"calm":true,"numberFree":true,"glasses":4,"meals":[{"id":"a","name":"Pasta","date":0,"kcal":800,"low":700,"high":900}],"favorites":[{"id":"f","name":"Brot","kcal":300,"low":300,"high":300,"protein":10}]}"#
        let day = try XCTUnwrap(WatchDaySnapshot.decode(Data(old.utf8)))
        XCTAssertFalse(day.showsMealNames)
        XCTAssertFalse(day.showsFavorites)
        XCTAssertFalse(day.showsGlassCount)
        XCTAssertFalse(day.complicationShowsNumbers)
        // GP-0166: Älteres iPhone ohne Merker `numberFree`: im Zweifel Schutz, also ohne Namen und Gläserzahl.
        let plain = try XCTUnwrap(WatchDaySnapshot.decode(Data(#"{"day":0,"kcal":900,"calm":false}"#.utf8)))
        XCTAssertTrue(plain.numberFree)
        XCTAssertFalse(plain.showsMealNames)
        XCTAssertFalse(plain.showsGlassCount)
        // Mit ausdrücklich gemeldetem „kein Schutz“ wie bisher.
        let open = try XCTUnwrap(WatchDaySnapshot.decode(Data(#"{"day":0,"kcal":900,"calm":false,"numberFree":false}"#.utf8)))
        XCTAssertTrue(open.showsMealNames)
        XCTAssertTrue(open.showsGlassCount)
    }

    // MARK: Letzte Mahlzeit in der App-Gruppe

    func testLastMealInAppGroupHasNoNumbersInProtectionOrFewNumbers() throws {
        let meal = WidgetLastMeal(id: "m1", name: "Haferflocken mit Skyr", kcal: 615, low: 515, high: 715, protein: 33,
                                  proteinLow: 27, proteinHigh: 39, estimated: true)
        for gate in GateState.fourStates {
            let name = "test.gainplate.gp0164.\(UUID().uuidString)"
            groups.append(name)
            let store = SharedSnapshot(appGroup: name)
            let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
            WidgetActionStore.writeLastMeal(WidgetLastMeal.storable(meal, hidesName: gate.numberFree), to: store)
            let raw: String = try XCTUnwrap(defaults.string(forKey: WidgetActionStore.lastMealKey))
            let stored = try XCTUnwrap(WidgetActionStore.lastMeal(defaults))
            XCTAssertEqual(stored.id, "m1", "„Nochmal“ bleibt nutzbar: \(gate)")
            if gate.numberFree {
                for value in [stored.kcal, stored.low, stored.high, stored.protein, stored.proteinLow, stored.proteinHigh] {
                    XCTAssertEqual(value, 0, "\(gate)")
                }
                XCTAssertFalse(stored.estimated, "\(gate)")
                for number in ["615", "515", "715", "33", "27", "39", "Haferflocken"] {
                    XCTAssertFalse(raw.contains(number), "\(gate): \(number)")
                }
                // Ein „Nochmal“ aus dem Widget trägt dann ebenfalls keine Werte; die App nimmt die gespeicherte Mahlzeit.
                XCTAssertTrue(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: defaults, now: now))
                XCTAssertEqual(WidgetActionStore.queue(defaults).first?.meal?.kcal, 0)
            } else {
                XCTAssertEqual(stored, meal, "\(gate)")
            }
        }
    }
}
