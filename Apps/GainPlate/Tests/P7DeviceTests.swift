import XCTest
import SwiftData
import PhotoCore
import PhotoCoreShared
@testable import GainPlate

/// Paket P7 (Restliste Nr. 39 und 40): Essen per Sprache und Wasser von der Apple Watch, Knöpfe im Widget.
/// Nur die reinen Regeln; Uhr und Widget selbst lassen sich hier nicht starten.
final class P7DeviceTests: XCTestCase {
    private var container: ModelContainer?
    private var suites: [String] = []

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, FavoriteMeal.self, ReplacedMeal.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    private func defaults() throws -> UserDefaults {
        let suite = "test.gainplate.p7.\(UUID().uuidString)"
        suites.append(suite)
        return try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() {
        for suite in suites { UserDefaults().removePersistentDomain(forName: suite) }
        suites = []
        super.tearDown()
    }

    // MARK: Diktat von der Uhr (Nr. 39)

    func testVoiceEntryTravelsAsTextAndSurvivesEncoding() throws {
        let entry = try XCTUnwrap(WatchEntry.voice("  Zwei Brote mit Käse  "))
        XCTAssertEqual(entry.kind, .voiceText)
        XCTAssertEqual(entry.text, "Zwei Brote mit Käse")
        XCTAssertTrue(entry.isPlausible)
        let back = try XCTUnwrap(WatchEntry.from(userInfo: entry.userInfo))
        XCTAssertEqual(back.id, entry.id)
        XCTAssertEqual(back.kind, .voiceText)
        XCTAssertEqual(back.text, entry.text)
        // Ältere Einträge ohne Text-Feld lesen sich weiter.
        let old = WatchEntry(kind: .quickKcal, value: 300)
        XCTAssertNil(try XCTUnwrap(WatchEntry.from(userInfo: old.userInfo)).text)
    }

    func testVoiceTextIsTrimmedAndTooShortIsRejected() {
        XCTAssertNil(WatchEntry.voice(" a "))
        XCTAssertNil(WatchEntry.voice("   "))
        let long = String(repeating: "x", count: 500)
        XCTAssertEqual(WatchEntry.cleanedText(long).count, WatchEntry.maxTextLength)
        XCTAssertFalse(WatchEntry(kind: .voiceText, text: "ok").isPlausible)
        XCTAssertFalse(WatchEntry(kind: .voiceText, text: nil).isPlausible)
    }

    func testVoiceEntryBecomesInboxNoteNotAMeal() {
        let entry = WatchEntry(kind: .voiceText, text: "Müsli mit Milch")
        guard case .voice(let note) = WatchEntryApplier.apply(entry, favorites: [], todayMeals: []) else {
            return XCTFail("Diktat ohne Notiz")
        }
        XCTAssertEqual(note.text, "Müsli mit Milch")
        XCTAssertEqual(note.id, entry.id)
        XCTAssertEqual(note.date, entry.date)
    }

    @MainActor
    func testQueuedVoiceGoesToInboxOnceAndNothingIsBooked() throws {
        let store = try defaults()
        let ctx = try context()
        let entry = try XCTUnwrap(WatchEntry.voice("Nudeln mit Tomatensoße"))
        WatchLink.shared.enqueue(entry, defaults: store)
        XCTAssertEqual(WatchLink.drain(into: ctx, defaults: store), 1)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<Meal>()).count, 0, "geschätzt und gebucht wird erst im Blatt")
        XCTAssertTrue(WatchVoiceInbox.hasPending(store))
        // Gleiche Kennung erneut (Uhr sendet nach Abbruch noch einmal): keine zweite Notiz.
        WatchLink.shared.enqueue(entry, defaults: store)
        WatchLink.drain(into: ctx, defaults: store)
        XCTAssertEqual(WatchVoiceInbox.notes(store).count, 1)
        XCTAssertEqual(WatchVoiceInbox.take(store)?.text, "Nudeln mit Tomatensoße")
        XCTAssertFalse(WatchVoiceInbox.hasPending(store))
        XCTAssertNil(WatchVoiceInbox.take(store))
    }

    func testVoiceInboxKeepsOrderAndDropsOldNotes() throws {
        let store = try defaults()
        let now = Date()
        WatchVoiceInbox.add(WatchVoiceNote(id: "alt", text: "Gestern Abend", date: now.addingTimeInterval(-40 * 3600)),
                            defaults: store, now: now.addingTimeInterval(-40 * 3600))
        WatchVoiceInbox.add(WatchVoiceNote(id: "a", text: "Erstes", date: now.addingTimeInterval(-60)), defaults: store, now: now)
        WatchVoiceInbox.add(WatchVoiceNote(id: "b", text: "Zweites", date: now), defaults: store, now: now)
        XCTAssertEqual(WatchVoiceInbox.peek(store, now: now)?.id, "a", "zu alte Notiz verfällt")
        XCTAssertEqual(WatchVoiceInbox.take(store, now: now)?.id, "a")
        XCTAssertEqual(WatchVoiceInbox.take(store, now: now)?.id, "b")
        WatchVoiceInbox.add(WatchVoiceNote(id: "c", text: "Drittes", date: now), defaults: store, now: now)
        WatchLink.clear(store)
        XCTAssertFalse(WatchVoiceInbox.hasPending(store, now: now))
    }

    // MARK: Wasser von der Uhr (Nr. 39)

    func testWaterEntryIsPlausibleOnlyForSmallCounts() {
        XCTAssertTrue(WatchEntry(kind: .water, value: 1).isPlausible)
        XCTAssertFalse(WatchEntry(kind: .water, value: 0).isPlausible)
        XCTAssertFalse(WatchEntry(kind: .water, value: 50).isPlausible)
    }

    func testWatchGlassCountsOnceAndOnlyWithWaterOn() throws {
        let store = try defaults()
        let now = Date()
        let glass = WatchEntry(kind: .water, value: 1, date: now)
        XCTAssertFalse(WatchWaterLog.count(glass, defaults: store, now: now), "Wasser ist ab Werk aus")
        store.set(true, forKey: EverydaySettings.waterOnKey)
        XCTAssertTrue(WatchWaterLog.count(glass, defaults: store, now: now))
        XCTAssertFalse(WatchWaterLog.count(glass, defaults: store, now: now), "gleiche Kennung zählt einmal")
        XCTAssertTrue(WatchWaterLog.count(WatchEntry(kind: .water, value: 1, date: now), defaults: store, now: now))
        XCTAssertEqual(EverydayLog(defaults: store).glasses(on: now), 2)
        XCTAssertEqual(WatchWaterLog.countedIDs(store, now: now).count, 2)
        // Am nächsten Tag ist die Liste leer.
        XCTAssertTrue(WatchWaterLog.countedIDs(store, now: now.addingTimeInterval(26 * 3600)).isEmpty)
    }

    func testWatchShowsSentGlassesUntilThePhoneCountedThem() {
        let now = Date()
        let a = WatchEntry(kind: .water, value: 1, date: now)
        let b = WatchEntry(kind: .water, value: 1, date: now)
        let yesterday = WatchEntry(kind: .water, value: 1, date: now.addingTimeInterval(-30 * 3600))
        var snapshot = WatchDaySnapshot(day: now, kcal: 0, kcalLow: 0, kcalHigh: 0, estimated: false, protein: 0, proteinLow: 0,
                                        proteinHigh: 0, kcalTarget: 0, proteinTarget: 0, calm: false,
                                        waterOn: true, glasses: 2, countedWaterIDs: [])
        XCTAssertEqual(snapshot.shownGlasses(sent: [a, b, yesterday], now: now), 4)
        // Das iPhone hat a schon gezählt (steckt in den 3 Gläsern): nicht doppelt.
        snapshot.glasses = 3
        snapshot.countedWaterIDs = [a.id]
        XCTAssertEqual(snapshot.shownGlasses(sent: [a, b], now: now), 4)
    }

    func testSnapshotWithoutWaterFieldsReadsAsNoWater() throws {
        let old = #"{"day":0,"kcal":100,"calm":false}"#.data(using: .utf8)
        let snapshot = try XCTUnwrap(WatchDaySnapshot.decode(old))
        XCTAssertFalse(snapshot.waterOn)
        XCTAssertEqual(snapshot.glasses, 0)
        let calm = WatchDaySnapshot(day: Date(), kcal: 0, kcalLow: 0, kcalHigh: 0, estimated: false, protein: 0, proteinLow: 0,
                                    proteinHigh: 0, kcalTarget: 0, proteinTarget: 0, calm: true)
            .withWater(allowed: false, glasses: 5, countedIDs: ["x"])
        XCTAssertFalse(calm.waterOn)
        XCTAssertEqual(calm.glasses, 0)
        XCTAssertTrue(calm.countedWaterIDs.isEmpty)
        // GP-0166: Im Schutzfall (`calm`) geht keine Gläserzahl zur Uhr, auch wenn Wasser erlaubt wäre.
        let calmBack = try XCTUnwrap(WatchDaySnapshot.decode(calm.withWater(allowed: true, glasses: 3, countedIDs: ["y"]).encoded()))
        XCTAssertEqual(calmBack.glasses, 0)
        XCTAssertTrue(calmBack.countedWaterIDs.isEmpty)
        let plain = WatchDaySnapshot(day: Date(), kcal: 0, kcalLow: 0, kcalHigh: 0, estimated: false, protein: 0, proteinLow: 0,
                                     proteinHigh: 0, kcalTarget: 0, proteinTarget: 0, calm: false)
        let back = try XCTUnwrap(WatchDaySnapshot.decode(plain.withWater(allowed: true, glasses: 3, countedIDs: ["y"]).encoded()))
        XCTAssertEqual(back.glasses, 3)
        XCTAssertEqual(back.countedWaterIDs, ["y"])
    }

    func testWaterHiddenInProtectionLikeOnToday() {
        XCTAssertTrue(P7Water.allowed(waterOn: true, .normal))
        XCTAssertTrue(P7Water.allowed(waterOn: true, .fewNumbersOnly))
        XCTAssertFalse(P7Water.allowed(waterOn: true, .protectionCase))
        XCTAssertFalse(P7Water.allowed(waterOn: false, .normal))
    }

    // MARK: Widget-Knöpfe (Nr. 40)

    private let lastMeal = WidgetLastMeal(id: "m1", name: "Haferflocken", kcal: 600, low: 500, high: 700, protein: 30,
                                          proteinLow: 25, proteinHigh: 35, estimated: true)

    func testRepeatIsQueuedOnlyForTheStoredLastMealAndDoubleTapCountsOnce() throws {
        let store = try defaults()
        let now = Date()
        XCTAssertFalse(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: store, now: now), "ohne letzte Mahlzeit nichts")
        store.set(String(data: try JSONEncoder().encode(lastMeal), encoding: .utf8), forKey: WidgetActionStore.lastMealKey)
        XCTAssertFalse(WidgetActionStore.enqueueRepeat(mealID: "andere", defaults: store, now: now))
        XCTAssertTrue(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: store, now: now))
        XCTAssertFalse(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: store, now: now.addingTimeInterval(5)))
        XCTAssertTrue(WidgetActionStore.enqueueRepeat(mealID: "m1", defaults: store, now: now.addingTimeInterval(60)))
        XCTAssertEqual(WidgetActionStore.queue(store).count, 2)
        XCTAssertEqual(WidgetActionStore.queue(store).first?.meal, lastMeal)
    }

    func testWaterButtonNeedsWaterOnAndStopsAtTheDailyLimit() throws {
        let store = try defaults()
        let now = Date()
        XCTAssertFalse(WidgetActionStore.enqueueWater(defaults: store, now: now))
        store.set(1, forKey: WidgetActionStore.waterOnKey)
        store.set(WidgetActionStore.maxGlasses - 1, forKey: WidgetActionStore.glassesKey)
        store.set(now, forKey: WidgetActionStore.glassesDayKey)
        XCTAssertTrue(WidgetActionStore.enqueueWater(defaults: store, now: now))
        XCTAssertFalse(WidgetActionStore.enqueueWater(defaults: store, now: now))
        XCTAssertEqual(WidgetActionStore.shownGlasses(stored: WidgetActionStore.storedGlasses(store, now: now),
                                                      pending: WidgetActionStore.queue(store), now: now),
                       WidgetActionStore.maxGlasses)
        // Gläser von gestern zählen heute nicht.
        XCTAssertEqual(WidgetActionStore.storedGlasses(store, now: now.addingTimeInterval(26 * 3600)), 0)
    }

    func testQueueHasAnUpperLimit() {
        let full = (0..<WidgetActionStore.maxQueue).map { WidgetAction(kind: .water, date: Date(timeIntervalSince1970: Double($0))) }
        XCTAssertNil(WidgetActionStore.accepting(WidgetAction(kind: .repeatLast, refID: "x"), into: full))
        XCTAssertNil(WidgetActionStore.accepting(WidgetAction(kind: .repeatLast, refID: nil), into: []))
    }

    func testPendingRepeatCountsInTheWidgetRightAwayAsEstimate() {
        let now = Date()
        let values = GainWidgetValues(target: 3000, eaten: 1000, low: 1000, high: 1000, hasEstimates: false, protein: 50,
                                      proteinTarget: 150, proteinLow: 50, proteinHigh: 50)
        let today = WidgetAction(kind: .repeatLast, refID: "m1", meal: lastMeal, date: now)
        let yesterday = WidgetAction(kind: .repeatLast, refID: "m1", meal: lastMeal, date: now.addingTimeInterval(-30 * 3600))
        let water = WidgetAction(kind: .water, date: now)
        let shown = WidgetActionStore.valuesWithPending(values, pending: [today, yesterday, water], now: now)
        XCTAssertEqual(shown.eaten, 1600)
        XCTAssertEqual(shown.low, 1500)
        XCTAssertEqual(shown.high, 1700)
        XCTAssertTrue(shown.hasEstimates)
        XCTAssertEqual(shown.protein, 80)
        XCTAssertEqual(shown.proteinLow, 75)
        XCTAssertEqual(shown.proteinHigh, 85)
        XCTAssertEqual(shown.target, 3000)
        XCTAssertTrue(WidgetActionStore.recentRepeat([today], now: now.addingTimeInterval(30)))
        XCTAssertFalse(WidgetActionStore.recentRepeat([today], now: now.addingTimeInterval(600)))
    }

    @MainActor
    func testDrainBooksRepeatAndWaterOnceAndEmptiesTheQueue() throws {
        let group = try defaults()
        let local = try defaults()
        let ctx = try context()
        let source = Meal(date: Date().addingTimeInterval(-3600), name: "Reis mit Huhn", kcal: 700, protein: 45, origin: .text,
                          kcalLow: 600, kcalHigh: 800, proteinLow: 40, proteinHigh: 50)
        ctx.insert(source)
        try ctx.save()
        let last = WidgetLastMeal(meal: source)
        XCTAssertTrue(last.estimated)
        XCTAssertEqual(last.id, source.id.uuidString)
        let repeatAction = WidgetAction(kind: .repeatLast, refID: last.id, meal: last, date: Date())
        let missing = WidgetAction(kind: .repeatLast, refID: UUID().uuidString, date: Date())
        let water = WidgetAction(kind: .water, date: Date())
        WidgetActionStore.writeQueue([repeatAction, missing, water], to: group)
        // Wasser aus: das Glas verfällt, die Mahlzeit kommt an.
        XCTAssertEqual(WidgetActionDrain.drain(into: ctx, group: group, defaults: local), 1)
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.count, 2)
        XCTAssertTrue(meals.allSatisfy { $0.isEstimate }, "eine wiederholte Schätzung bleibt eine Schätzung")
        XCTAssertTrue(WidgetActionStore.queue(group).isEmpty)
        XCTAssertEqual(WidgetActionDrain.drain(into: ctx, group: group, defaults: local), 0)
        // Wasser an: das Glas landet in der Tabelle.
        local.set(true, forKey: EverydaySettings.waterOnKey)
        WidgetActionStore.writeQueue([WidgetAction(kind: .water, date: Date())], to: group)
        XCTAssertEqual(WidgetActionDrain.drain(into: ctx, group: group, defaults: local), 1)
        XCTAssertEqual(EverydayLog(defaults: local).glasses(on: Date()), 1)
    }

    func testLastMealSkipsDaySummariesAndOldEntries() {
        let now = Date()
        let summary = Meal(date: now, name: "Tag", kcal: 2000, protein: 100)
        summary.isDaySummary = true
        let lunch = Meal(date: now.addingTimeInterval(-7200), name: "Mittag", kcal: 800, protein: 40)
        let old = Meal(date: now.addingTimeInterval(-10 * 24 * 3600), name: "Alt", kcal: 500, protein: 20)
        XCTAssertEqual(WidgetLastMeal.latest(in: [summary, lunch, old], now: now)?.name, "Mittag")
        XCTAssertNil(WidgetLastMeal.latest(in: [old], now: now))
        XCTAssertEqual(WidgetLastMeal.latest(in: [lunch], now: now)?.estimated, false)
    }
}
