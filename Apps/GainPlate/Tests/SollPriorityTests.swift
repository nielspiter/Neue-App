import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Soll-Tabelle Fassung 2 (30.11.), Punkte vor dem Einreichen: G-A3, G-A7, G-A18, G-A19.
final class SollPriorityTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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

    // MARK: G-A3 Fehlender Tag ist nie null

    /// Drei Wochen ohne Zuwachs, jeden Tag etwas eingetragen; `incomplete` Tage (von heute zurück) als „nicht alles“ markiert.
    private func check(incomplete: Int) -> (GainPlan, WeeklyCheck?) {
        let p = plan(weight: "65", ed: "no")
        let now = Date()
        let entries = stride(from: 21, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: p.startWeight)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        let marked = Set(mealDates.prefix(incomplete).map { DayCompleteness.dayKey($0) })
        return (p, WeeklyCheck.evaluate(plan: p, weights: entries, mealDates: mealDates, incompleteDays: marked, now: now))
    }

    func testDaysMarkedIncompleteDoNotCountAndTheGoalStays() throws {
        // Alle 22 Tage brauchbar: Vorschlag „mehr“ (Waage steht, geplant sind 0,4 kg pro Woche).
        let (p, all) = check(incomplete: 0)
        XCTAssertEqual(all?.kind, .raise)
        XCTAssertEqual(all?.loggedDays, 22)

        // 5 Tage „nicht alles“: 17 brauchbar, mindestens 11 nötig, der Vorschlag bleibt.
        let (_, partly) = check(incomplete: 5)
        XCTAssertEqual(partly?.loggedDays, 17)
        XCTAssertEqual(partly?.kind, .raise)

        // 12 Tage „nicht alles“: nur 10 brauchbar, zu wenige. Kein Vorschlag, das Ziel bleibt.
        let (_, few) = check(incomplete: 12)
        let unwrapped = try XCTUnwrap(few)
        XCTAssertEqual(unwrapped.loggedDays, 10)
        XCTAssertEqual(unwrapped.kind, .tooFewLoggedDays)
        XCTAssertEqual(unwrapped.deltaKcal, 0)
        XCTAssertEqual(unwrapped.newTarget, p.kcalTarget)
        XCTAssertFalse(unwrapped.suggestsChange)

        // Tage ohne Eintrag zählen nie, auch nicht als 0 kcal; markierte Tage zählen als erfasst, aber nicht brauchbar.
        let now = Date()
        let cal = Calendar.current
        let days = [0, 1, 3].compactMap { cal.date(byAdding: .day, value: -$0, to: now) }
        let start = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: now))!
        XCTAssertEqual(WeeklyCheck.loggedDays(days, from: start, to: now), 3)
        XCTAssertEqual(WeeklyCheck.loggedDays(days, from: start, to: now, excluding: [DayCompleteness.dayKey(days[1])]), 2)
        let facts = try XCTUnwrap(WeeklyFacts.make(weights: [(date: start, kg: 65), (date: now, kg: 65.2)], mealDates: days,
                                                   incompleteDays: [DayCompleteness.dayKey(days[1])], now: now))
        XCTAssertEqual(facts.loggedDays, 3)
        XCTAssertEqual(facts.markedIncomplete, 1)
        XCTAssertEqual(facts.unknownDays, facts.periodDays - 3)
    }

    func testAskOnceWhetherYesterdayWasCompletelyLogged() throws {
        let cal = Calendar.current
        let now = cal.date(bySettingHour: 9, minute: 0, second: 0, of: Date(timeIntervalSince1970: 1_796_000_000))!
        let yesterdayNoon = cal.date(byAdding: .hour, value: -21, to: now)!
        let yesterday = cal.startOfDay(for: yesterdayNoon)
        let target: (Date) -> Double = { _ in 2800 }
        func ask(_ meals: [(date: Date, kcal: Double)], marks: [String: Bool] = [:], protected: Bool = false) -> Date? {
            DayCompleteness.dayToAsk(meals: meals, target: target, marks: marks, protected: protected, now: now)
        }
        // Wenig eingetragen (unter der Hälfte): fragen.
        XCTAssertEqual(ask([(date: yesterdayNoon, kcal: 600), (date: yesterdayNoon, kcal: 500)]), yesterday)
        // Genug eingetragen: nicht fragen.
        XCTAssertNil(ask([(date: yesterdayNoon, kcal: 1500)]))
        // Nichts eingetragen: der Tag ist ohnehin unbekannt, keine Frage.
        XCTAssertNil(ask([(date: now, kcal: 300)]))
        // Schon beantwortet oder Schutzfall: nicht fragen.
        XCTAssertNil(ask([(date: yesterdayNoon, kcal: 600)], marks: [DayCompleteness.dayKey(yesterday): true]))
        XCTAssertNil(ask([(date: yesterdayNoon, kcal: 600)], protected: true))

        // Antwort wird nur lokal gespeichert; „nicht alles“ landet bei den unvollständigen Tagen.
        let suite = "gainplate.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        DayCompleteness.mark(yesterday, complete: false, defaults: defaults)
        DayCompleteness.mark(cal.date(byAdding: .day, value: -1, to: yesterday)!, complete: true, defaults: defaults)
        let marks = DayCompleteness.load(defaults: defaults)
        XCTAssertEqual(marks.count, 2)
        XCTAssertEqual(DayCompleteness.incompleteDays(marks), [DayCompleteness.dayKey(yesterday)])
    }

    // MARK: G-A18 Schutz greift auch bei Erinnerungen

    func testRemindersStayCalmAndAreNotOfferedInProtectionCases() {
        let none = plan(weight: "65", ed: "no")
        let ed = plan(weight: "65", ed: "yes")
        let lowBMI = plan(weight: "50", ed: "no")
        XCTAssertEqual(Protection.reminderKey(.lunch, plan: none), "rem.lunch")
        XCTAssertEqual(Protection.reminderKey(.dinner, plan: none), "rem.dinner")
        XCTAssertEqual(Protection.reminderKey(.weight, plan: none), "rem.weight")
        XCTAssertTrue(Protection.offersReminders(plan: none))
        for protected in [ed, lowBMI] {
            XCTAssertTrue(Protection(plan: protected).isActive)
            for reminder in Protection.Reminder.allCases {
                let key = Protection.reminderKey(reminder, plan: protected)
                XCTAssertTrue(key.hasSuffix(".calm"), key)
                // Ruhiger Text: keine Zahl, nichts „fehlt noch“.
                let text = Protection.reminderText(reminder, plan: protected).lowercased()
                XCTAssertFalse(text.contains("kcal"), text)
                XCTAssertFalse(text.contains("fehlt"), text)
                XCTAssertFalse(text.contains("still need"), text)
            }
            // Nicht von sich aus nach Erinnerungen fragen, keine Auffüll-Ideen, kein neues Ziel.
            XCTAssertFalse(Protection.offersReminders(plan: protected))
            XCTAssertFalse(Protection.allowsFoodSuggestions(plan: protected))
            XCTAssertFalse(Protection.allowsGoalSuggestion(plan: protected))
        }
    }

    // MARK: G-A19 Ausschlüsse gelten überall

    func testExclusionsApplyToWeekPlanFillUpIdeasAndPlateBoosts() {
        let excluded: Set<FoodExclusion> = [.meat, .nuts, .dairy]
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let week = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start, excluding: excluded)
        XCTAssertEqual(week.days.count, 7)
        let used = Set(week.days.flatMap(\.dishes).flatMap(\.ingredients).map(\.id))
        for item in excluded { XCTAssertTrue(used.isDisjoint(with: item.ingredients), item.rawValue) }
        // Ein früher getauschtes, jetzt ausgeschlossenes Gericht kommt nicht zurück.
        let swapped = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start,
                                    swaps: [WeekPlan.swapKey(day: 0, slot: .lunch): "bolognese"], excluding: excluded)
        XCTAssertFalse(swapped.days[0].dishes.contains { $0.id == "bolognese" })
        if let next = WeekPlan.alternative(to: "chickenrice", slot: .lunch, appetite: nil, excluding: excluded) {
            XCTAssertFalse(next.isExcluded(by: excluded))
        }
        // Alles ausgeschlossen: Plätze ohne passendes Gericht fallen weg, nichts Ausgeschlossenes, kein Absturz.
        let everything = Set(FoodExclusion.allCases)
        let sparse = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start, excluding: everything)
        XCTAssertEqual(sparse.days.count, 7)
        XCTAssertTrue(sparse.days.allSatisfy { $0.dishes.allSatisfy { !$0.isExcluded(by: everything) } })

        // Auffüll-Ideen: nichts Ausgeschlossenes, auch nicht bei kleinem Appetit (Getränke mit Milch fallen weg).
        let ideas = FillUpFood.ranked(remainingKcal: 900, remainingProtein: 40, appetite: "hard", excluding: excluded)
        XCTAssertFalse(ideas.isEmpty)
        XCTAssertTrue(ideas.allSatisfy { !$0.isExcluded(by: excluded) })
        XCTAssertFalse(ideas.contains { ["milk", "nuts", "shake", "trail", "skyr", "cocoa"].contains($0.id) })
        XCTAssertTrue(FillUpFood.suggestions(remainingKcal: 900, remainingProtein: 40, appetite: nil, excluding: excluded)
            .allSatisfy { !$0.isExcluded(by: excluded) })

        // Teller aufwerten: Ausgeschlossenes fällt weg, ein neutraler Ersatz kommt dazu.
        XCTAssertEqual(PlateBoost.suggestions(for: ["Spaghetti Bolognese"], excluding: [.dairy]).map(\.id), ["oil", "avocado"])
        XCTAssertEqual(PlateBoost.suggestions(for: ["Haferflocken"], excluding: [.nuts, .dairy]).map(\.id), ["oil", "avocado"])
        XCTAssertTrue(PlateBoost.suggestions(for: ["Unbekannt"], excluding: excluded).allSatisfy { !$0.isExcluded(by: excluded) })
        // Ohne Auswahl wie bisher.
        XCTAssertEqual(PlateBoost.suggestions(for: ["Spaghetti Bolognese"]).map(\.id), ["oil", "parmesan"])

        // Speichern als kurze Zeichenkette.
        XCTAssertEqual(FoodExclusion.encode([.nuts, .meat]), "meat,nuts")
        XCTAssertEqual(FoodExclusion.decode("meat,nuts,unbekannt"), [.meat, .nuts])
        XCTAssertEqual(FoodExclusion.decode(FoodExclusion.encode(excluded)), excluded)
    }

    // MARK: G-A7 Herkunft je Wert

    @MainActor
    func testOriginIsShownPerValue() throws {
        let ctx = try context()
        let photo = Meal(name: "Hähnchen", kcal: 750, protein: 52, confidence: "medium", origin: .photo,
                         kcalLow: 560, kcalHigh: 940, proteinLow: 39, proteinHigh: 65)
        let label = Meal(name: "Müsli", kcal: 380, protein: 12, origin: .label)
        let list = Meal(name: "Banane", kcal: 110, protein: 1, origin: .list)
        let own = Meal(name: "Snack", kcal: 200, protein: 5, origin: .own)
        [photo, label, list, own].forEach { ctx.insert($0) }

        XCTAssertEqual(photo.kcalOrigin, .photoEstimate)
        XCTAssertEqual(photo.proteinOrigin, .photoEstimate)
        XCTAssertEqual(label.kcalOrigin, .label)
        XCTAssertEqual(list.kcalOrigin, .list)
        XCTAssertEqual(own.proteinOrigin, .own)
        XCTAssertEqual(label.originShort, Meal.ValueOrigin.label.short)
        XCTAssertEqual(list.originShort, Meal.ValueOrigin.list.short)
        // Ohne Sicherheitsstufe (Prüfer 2.12.2026): „Foto-Schätzung“ ohne „Mittel sicher“.
        XCTAssertEqual(photo.originShort, Meal.ValueOrigin.photoEstimate.short)

        // Eiweiß selbst eingetragen, Kalorien noch geschätzt: zwei Herkünfte in einer Zeile.
        photo.protein = 60; photo.proteinLow = 60; photo.proteinHigh = 60
        XCTAssertEqual(photo.kcalOrigin, .photoEstimate)
        XCTAssertEqual(photo.proteinOrigin, .own)
        XCTAssertEqual(photo.originShort, T("origin.short.split", Meal.ValueOrigin.photoEstimate.short, Meal.ValueOrigin.own.short))

        // Kalorien bestätigt: die ganze Mahlzeit gilt als bestätigt.
        photo.confirmed = true
        XCTAssertEqual(photo.kcalOrigin, .confirmed)
        XCTAssertEqual(photo.proteinOrigin, .confirmed)
        XCTAssertEqual(photo.originShort, Meal.ValueOrigin.confirmed.short)
    }
}
