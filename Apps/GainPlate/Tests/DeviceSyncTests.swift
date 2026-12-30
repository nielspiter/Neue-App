import XCTest
import SwiftData
import PhotoCore
import PhotoCoreShared
@testable import GainPlate

/// Zeilen 186–193 des Abgleichs: einstellbare Widgets (Woche, Schutz-Merker) und Apple Watch (Tageswerte hin,
/// Einträge zurück). Nur die reinen Regeln; Widget und Uhr selbst lassen sich hier nicht starten.
final class DeviceSyncTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, FavoriteMeal.self, ReplacedMeal.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    private func plan(weight: String, ed: String) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": weight, "target": "75", "edHistory": ed
        ]))
    }

    // MARK: Widget-Ablage

    func testCalmFlagSurvivesDayValuesAndOldStoresReadAsNotCalm() {
        let group = "test.gainplate.devsync.\(UUID().uuidString)"
        let store = SharedSnapshot(appGroup: group)
        // Ältere Ablage ohne Merker: kein Schutzfall (die App schreibt ihn beim Start neu).
        XCTAssertFalse(GainWidget.readCalm(from: store))
        GainWidget.writeCalm(true, to: store)
        // Das Schreiben der Tageswerte (Heute) darf den Merker nicht zurücksetzen.
        GainWidgetValues(target: 3000, eaten: 900, low: 800, high: 1000, hasEstimates: true, protein: 40, proteinTarget: 150)
            .write(to: store)
        XCTAssertTrue(GainWidget.readCalm(from: store))
        GainWidget.clearExtras(store)
        XCTAssertFalse(GainWidget.readCalm(from: store))
        UserDefaults().removePersistentDomain(forName: group)
    }

    func testWeekIsStoredAndShiftsAfterMidnight() {
        let group = "test.gainplate.devsync.\(UUID().uuidString)"
        let store = SharedSnapshot(appGroup: group)
        let calendar = Calendar.current
        let now = Date()
        // Ohne Ablage: sieben leere Tage, nichts stürzt ab.
        XCTAssertEqual(GainWidget.readWeek(from: store, now: now).count, 7)
        XCTAssertFalse(GainWidget.readWeek(from: store, now: now).contains(where: \.logged))
        let today = calendar.startOfDay(for: now)
        let days = (0..<7).reversed().map { offset -> GainWidgetDay in
            let day = calendar.date(byAdding: .day, value: -offset, to: today)!
            return GainWidgetDay(day: day, kcal: Double(2000 + offset * 100), low: 1900, high: 2600, target: 3000, logged: true)
        }
        GainWidget.writeWeek(days, to: store)
        XCTAssertEqual(GainWidget.readWeek(from: store, now: now), days)
        // Am nächsten Tag rückt die Woche nach: heute ist noch leer, gestern steht an vorletzter Stelle.
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
        let shifted = GainWidget.readWeek(from: store, now: tomorrow)
        XCTAssertEqual(shifted.count, 7)
        XCTAssertFalse(shifted.last!.logged)
        XCTAssertEqual(shifted[5], days.last)
        // Kaputte Ablage: wieder sieben leere Tage.
        store.update { $0.set("kein json", for: GainWidget.ExtraKey.week) }
        XCTAssertFalse(GainWidget.readWeek(from: store, now: now).contains(where: \.logged))
        UserDefaults().removePersistentDomain(forName: group)
    }

    func testWeekDayDecodesWithMissingFields() throws {
        let json = #"[{"day": 0, "kcal": 1500}]"#
        let decoded = try JSONDecoder().decode([GainWidgetDay].self, from: Data(json.utf8))
        XCTAssertEqual(decoded.first?.low, 1500)
        XCTAssertEqual(decoded.first?.high, 1500)
        XCTAssertEqual(decoded.first?.target, 0)
        XCTAssertEqual(decoded.first?.logged, true)
    }

    func testWeekFromMealsKeepsEstimateRangeAndAverageSkipsEmptyDays() {
        let now = Date()
        let guess = Meal(date: now, name: "Teller", kcal: 800, protein: 40, confidence: "medium", origin: .photo,
                         kcalLow: 650, kcalHigh: 950)
        let sure = Meal(date: Calendar.current.date(byAdding: .day, value: -2, to: now)!, name: "Shake", kcal: 600, protein: 30,
                        origin: .own)
        let week = GainWidgetDay.week(meals: [guess, sure], plan: nil, now: now)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.last?.low, 650)
        XCTAssertEqual(week.last?.high, 950)
        XCTAssertTrue(week.last!.hasRange)
        XCTAssertEqual(week[4].kcal, 600)
        XCTAssertFalse(week[4].hasRange)
        XCTAssertEqual(week.filter(\.logged).count, 2)
        XCTAssertEqual(GainWidgetDay.average(week), 700)
        XCTAssertNil(GainWidgetDay.average(GainWidgetDay.lastSeven(from: [], now: now, calendar: .current)))
    }

    // MARK: Apple Watch

    func testWatchSnapshotRoundTripAndSafeDefaults() throws {
        let snapshot = WatchDaySnapshot(day: Date(), kcal: 2100, kcalLow: 1800, kcalHigh: 2400, estimated: true,
                                        protein: 110, proteinLow: 85, proteinHigh: 135, kcalTarget: 3100, proteinTarget: 150,
                                        calm: false, meals: [WatchMeal(id: "a", name: "Pasta", date: Date(), kcal: 800, low: 700, high: 900)])
        XCTAssertEqual(WatchDaySnapshot.from(context: snapshot.context), snapshot)
        // Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026).
        XCTAssertEqual(WatchFormat.eaten(snapshot), "ca. " + WatchFormat.whole(2100))
        XCTAssertEqual(WatchFormat.roundedKcal(2112), ApproxDisplay.kcal(2112))
        XCTAssertEqual(WatchFormat.roundedKcal(140), ApproxDisplay.kcal(140))
        // Andere App-Version ohne Schutz-Angabe: im Zweifel Schutzfall, also ohne Ziel.
        let old = #"{"day": 0, "kcal": 1200, "kcalTarget": 3000}"#
        let decoded = try JSONDecoder().decode(WatchDaySnapshot.self, from: Data(old.utf8))
        XCTAssertTrue(decoded.calm)
        XCTAssertEqual(decoded.kcalTarget, 0)
        XCTAssertEqual(decoded.remaining, 0)
        XCTAssertFalse(decoded.reached)
        // Nach Mitternacht beginnt Gegessenes bei null.
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        XCTAssertEqual(snapshot.current(now: tomorrow).kcal, 0)
        XCTAssertTrue(snapshot.current(now: tomorrow).meals.isEmpty)
    }

    func testWatchSnapshotHidesGoalInProtection() {
        let meal = Meal(name: "Brot", kcal: 500, protein: 20, origin: .own)
        let normal = WatchDaySnapshot.make(todayMeals: [meal], favorites: [], weights: [WeightEntry(kg: 70)],
                                           plan: plan(weight: "70", ed: "no"))
        XCTAssertFalse(normal.calm)
        XCTAssertGreaterThan(normal.kcalTarget, 0)
        XCTAssertEqual(normal.lastWeightKg, 70)
        let calm = WatchDaySnapshot.make(todayMeals: [meal], favorites: [], weights: [WeightEntry(kg: 70)],
                                         plan: plan(weight: "70", ed: "yes"))
        XCTAssertTrue(calm.calm)
        XCTAssertEqual(calm.kcalTarget, 0)
        XCTAssertEqual(calm.proteinTarget, 0)
        XCTAssertEqual(calm.remaining, 0)
        XCTAssertFalse(calm.reached)
        // Bei Essstörung keine letzte Wiegung als Zahl auf der Uhr.
        XCTAssertNil(calm.lastWeightKg)
        // GP-0164: Im Schutzfall gehen keine kcal zur Uhr; die Mahlzeit zählt nur als Eintrag (ohne Namen).
        XCTAssertEqual(calm.kcal, 0)
        XCTAssertEqual(calm.meals.count, 1)
        XCTAssertEqual(calm.meals.first?.name, "")
    }

    func testWatchEntriesBecomeMealsAndWeights() {
        let quick = WatchEntryApplier.apply(WatchEntry(kind: .quickKcal, value: 450), favorites: [], todayMeals: [])
        guard case .meal(let meal) = quick else { return XCTFail("Schnellwert ohne Mahlzeit") }
        XCTAssertEqual(meal.kcal, 450)
        XCTAssertEqual(meal.origin, .own)
        XCTAssertFalse(meal.isEstimate)

        guard case .weight(let weight) = WatchEntryApplier.apply(WatchEntry(kind: .weight, value: 72.34), favorites: [], todayMeals: [])
        else { return XCTFail("Gewicht ohne Wiegung") }
        XCTAssertEqual(weight.kg, 72.3, accuracy: 0.001)

        // Unsinnige Werte werden nicht gespeichert.
        guard case .skip = WatchEntryApplier.apply(WatchEntry(kind: .quickKcal, value: 0), favorites: [], todayMeals: []) else {
            return XCTFail("0 kcal gespeichert")
        }
        guard case .skip = WatchEntryApplier.apply(WatchEntry(kind: .weight, value: 7000), favorites: [], todayMeals: []) else {
            return XCTFail("Tippfehler gespeichert")
        }

        // Favorit mit doppelter Portion: Schätzung bleibt Schätzung, Spanne wächst mit.
        let source = Meal(name: "Bowl", kcal: 600, protein: 30, confidence: "medium", origin: .photo, kcalLow: 500, kcalHigh: 700)
        let favorite = FavoriteMeal(from: source)
        guard case .meal(let doubled) = WatchEntryApplier.apply(WatchEntry(kind: .favorite, refID: favorite.key, factor: 2),
                                                                 favorites: [favorite], todayMeals: [])
        else { return XCTFail("Favorit nicht eingetragen") }
        XCTAssertEqual(doubled.kcal, 1200)
        XCTAssertEqual(doubled.kcalLow, 1000)
        XCTAssertEqual(doubled.kcalHigh, 1400)
        XCTAssertTrue(doubled.isEstimate)

        // Nochmal: dieselbe Mahlzeit mit halber Portion; unbekannte Kennung wird übersprungen.
        guard case .meal(let half) = WatchEntryApplier.apply(WatchEntry(kind: .repeatMeal, refID: source.id.uuidString, factor: 0.5),
                                                              favorites: [], todayMeals: [source])
        else { return XCTFail("Nochmal nicht eingetragen") }
        XCTAssertEqual(half.kcal, 300)
        XCTAssertNotEqual(half.id, source.id)
        guard case .skip = WatchEntryApplier.apply(WatchEntry(kind: .repeatMeal, refID: "fehlt"), favorites: [], todayMeals: [source]) else {
            return XCTFail("Unbekannte Mahlzeit eingetragen")
        }
    }

    @MainActor
    func testQueuedWatchEntriesAreSavedOnce() throws {
        let suite = "test.gainplate.watchqueue.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        let ctx = try context()
        let entry = WatchEntry(kind: .quickKcal, value: 300)
        WatchLink.shared.enqueue(entry, defaults: defaults)
        WatchLink.shared.enqueue(entry, defaults: defaults)
        WatchLink.shared.enqueue(WatchEntry(kind: .weight, value: 71), defaults: defaults)
        XCTAssertEqual(WatchLink.queue(defaults).count, 2)
        XCTAssertEqual(WatchLink.drain(into: ctx, defaults: defaults), 2)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<Meal>()).count, 1)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WeightEntry>()).count, 1)
        // Dieselbe Kennung ein zweites Mal (Uhr sendet nach Abbruch erneut): nichts Doppeltes.
        WatchLink.shared.enqueue(entry, defaults: defaults)
        XCTAssertEqual(WatchLink.drain(into: ctx, defaults: defaults), 0)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<Meal>()).count, 1)
        defaults.removePersistentDomain(forName: suite)
    }

    /// „Nochmal“ abends auf der Uhr, das iPhone erst am nächsten Tag geöffnet: Der Eintrag steht trotzdem am Vortag.
    @MainActor
    func testRepeatFromYesterdayIsKeptAfterMidnight() throws {
        let suite = "test.gainplate.watchmidnight.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let ctx = try context()
        let calendar = Calendar.app
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: .now)))
        let noon = try XCTUnwrap(calendar.date(bySettingHour: 12, minute: 0, second: 0, of: yesterday))
        let evening = try XCTUnwrap(calendar.date(bySettingHour: 21, minute: 0, second: 0, of: yesterday))
        let source = Meal(date: noon, name: "Nudeln", kcal: 600, protein: 20)
        ctx.insert(source)
        try ctx.save()
        WatchLink.shared.enqueue(WatchEntry(kind: .repeatMeal, refID: source.id.uuidString, date: evening), defaults: defaults)
        XCTAssertEqual(WatchLink.drain(into: ctx, defaults: defaults), 1)
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.count, 2)
        XCTAssertEqual(meals.first { $0.id != source.id }?.date, evening)
    }
}
