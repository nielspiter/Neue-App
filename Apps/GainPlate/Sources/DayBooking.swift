import Foundation
import SwiftData

// Ein Tag, eine Zählung: Steht an einem Tag schon „Tag als Summe“ oder „Nichts gegessen“, kommt auf keinem Weg still etwas
// dazu. In der App fragt jeder Weg vorher (`DayAsk`), Einträge von Uhr und Widget warten, bis die Person entschieden hat
// (`HeldMeals`). Reine Regeln ohne Ansicht, damit Tests sie festhalten.

/// Was beim Freimachen eines Tages weggenommen wurde, für „Rückgängig“ und für misslungenes Speichern.
struct DayChange {
    var removed: [MealSnapshot] = []
    /// Tagesstand vorher (`DayCompleteness`): Tag, Wert; `nil` = keine Angabe.
    var marks: [String: Bool?] = [:]

    mutating func add(_ other: DayChange) {
        removed += other.removed
        for (key, value) in other.marks { marks.updateValue(value, forKey: key) }
    }

    func restoreMarks(defaults: UserDefaults = .standard) {
        for (key, value) in marks { DayCompleteness.set(key: key, value, defaults: defaults) }
    }

    /// Summe oder Markierung wieder anlegen. Speichert nicht.
    func restore(in context: ModelContext, defaults: UserDefaults = .standard) {
        for snapshot in removed { context.insert(snapshot.makeMeal()) }
        restoreMarks(defaults: defaults)
    }
}

extension DayConflict {
    /// Alle Einträge eines Tages, frisch aus der Ablage.
    static func meals(on day: Date, in context: ModelContext, calendar: Calendar = .app) -> [Meal] {
        let start: Date = calendar.startOfDay(for: day)
        let end: Date = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        let descriptor = FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= start && $0.date < end })
        return (try? context.fetch(descriptor)) ?? []
    }

    static func find(on day: Date, in context: ModelContext, calendar: Calendar = .app) -> DayConflict {
        check(dayMeals: meals(on: day, in: context, calendar: calendar))
    }

    /// Macht den Tag frei für einen Eintrag: „Nichts gegessen“ endet, eine Tagessumme nur mit `.replaceSummary`.
    /// `nil`: Es gibt eine Summe und noch keine Entscheidung; dann darf nichts eingetragen werden. Speichert nicht.
    static func clear(_ day: Date, resolution: Booking.Resolution, in context: ModelContext,
                      defaults: UserDefaults = .standard, calendar: Calendar = .app) -> DayChange? {
        let dayMeals: [Meal] = meals(on: day, in: context, calendar: calendar)
        let blocking: [Meal]
        switch check(dayMeals: dayMeals) {
        case .none:
            return DayChange()
        case .nothingEaten:
            blocking = dayMeals.filter { DayStatusRules.isNothingMarker($0) }
        case .daySummary:
            guard resolution == .replaceSummary else { return nil }
            blocking = dayMeals.filter { $0.isDaySummary }
        }
        let key: String = DayCompleteness.dayKey(day, calendar: calendar)
        let previous: Bool? = DayCompleteness.load(defaults: defaults)[key]
        var change = DayChange()
        for meal in blocking {
            change.removed.append(MealSnapshot(meal))
            context.delete(meal)
        }
        change.marks.updateValue(previous, forKey: key)
        DayCompleteness.set(key: key, nil, defaults: defaults)
        return change
    }
}

/// Einträge von Uhr und Widget für einen Tag mit Tagessumme oder „Nichts gegessen“. Sie liegen bei den ersetzten Einträgen
/// (`ReplacedMeal`): zählen nirgends mit, sind in der Sicherung und gehen auch ohne Antwort nicht verloren. Hier steht nur,
/// zu welchen noch eine Entscheidung fehlt; „Heute“ zeigt dafür eine Karte, bis sie getroffen ist.
enum HeldMeals {
    static let storageKey = "gain.heldMeals"

    static func ids(raw: String) -> Set<String> {
        Set(raw.split(separator: ",").map(String.init))
    }

    private static func write(_ ids: Set<String>, _ defaults: UserDefaults) {
        if ids.isEmpty {
            defaults.removeObject(forKey: storageKey)
        } else {
            defaults.set(ids.sorted().joined(separator: ","), forKey: storageKey)
        }
    }

    /// Legt den Eintrag beiseite, wenn sein Tag schon eine Summe oder „Nichts gegessen“ hat, und gibt seine Kennung zurück.
    /// `nil`: Der Tag ist frei. Speichert nicht; nach dem Speichern `remember` aufrufen.
    static func holdIfNeeded(_ meal: Meal, in context: ModelContext, now: Date = .now, calendar: Calendar = .app) -> String? {
        let dayMeals: [Meal] = DayConflict.meals(on: meal.date, in: context, calendar: calendar)
        guard DayConflict.check(dayMeals: dayMeals) != .none else { return nil }
        let summary: Meal? = dayMeals.first { $0.isDaySummary }
        context.insert(ReplacedMeal(meal: meal, summaryID: summary?.id, at: now))
        return meal.id.uuidString
    }

    /// Eine von einer Tagessumme ersetzte Mahlzeit als Vorlage für „Nochmal“ (nicht gespeichert). Leer: nicht gefunden.
    static func replaced(_ ref: String, in context: ModelContext) -> [Meal] {
        let stored: [ReplacedMeal] = (try? context.fetch(FetchDescriptor<ReplacedMeal>())) ?? []
        return stored.filter { $0.id.uuidString == ref }.prefix(1).map { $0.makeMeal() }
    }

    static func remember(_ new: [String], defaults: UserDefaults = .standard) {
        guard !new.isEmpty else { return }
        write(ids(raw: defaults.string(forKey: storageKey) ?? "").union(new), defaults)
    }

    static func forget(_ old: [String], defaults: UserDefaults = .standard) {
        write(ids(raw: defaults.string(forKey: storageKey) ?? "").subtracting(old), defaults)
    }

    /// Wartende Einträge des ältesten Tages, nach Uhrzeit. Leer: nichts zu entscheiden.
    static func next(in stored: [ReplacedMeal], raw: String, calendar: Calendar = .app) -> [ReplacedMeal] {
        let waiting: Set<String> = ids(raw: raw)
        guard !waiting.isEmpty else { return [] }
        let open: [ReplacedMeal] = stored.filter { waiting.contains($0.id.uuidString) }.sorted { $0.date < $1.date }
        guard let first = open.first else { return [] }
        return open.filter { calendar.isDate($0.date, inSameDayAs: first.date) }
    }

    /// Ins Tagebuch übernehmen. `false`: nicht gespeichert, alles bleibt wie vorher und wartet weiter.
    @discardableResult
    static func book(_ items: [ReplacedMeal], resolution: Booking.Resolution, in context: ModelContext,
                     defaults: UserDefaults = .standard, calendar: Calendar = .app) -> Bool {
        guard let day = items.first?.date,
              let change = DayConflict.clear(day, resolution: resolution, in: context, defaults: defaults,
                                             calendar: calendar) else { return false }
        let ids: [String] = items.map { $0.id.uuidString }
        let meals: [Meal] = items.map { $0.makeMeal() }
        let held: [MealSnapshot] = meals.map { MealSnapshot($0) }
        for meal in meals {
            BookingAmount.fill(meal)
            context.insert(meal)
        }
        for item in items { context.delete(item) }
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else {
            change.restoreMarks(defaults: defaults)
            return false
        }
        forget(ids, defaults: defaults)
        MealUndo.shared.registerBooking(meals, slotName: "", removed: change.removed, marks: change.marks, held: held)
        return true
    }

    /// „Nicht eintragen“ an einem Tag ohne Summe: Der Eintrag wird verworfen. An einem Tag mit Summe bleibt er dagegen bei
    /// ihr liegen (`forget`) und kommt mit „Einzelne Einträge zurückholen“ wieder.
    static func drop(_ items: [ReplacedMeal], in context: ModelContext, defaults: UserDefaults = .standard) {
        let ids: [String] = items.map { $0.id.uuidString }
        for item in items { context.delete(item) }
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else { return }
        forget(ids, defaults: defaults)
    }

    static func clear(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: storageKey) }
}
