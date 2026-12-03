import Foundation
import SwiftData

// Paket P4 (Restliste Nr. 22): Nicht gegessene kcal auf den nächsten Tag übertragen.
//
// Regeln:
// - Ab Werk aus; nur nach eigener Wahl (Plan › Wochenbudget).
// - Höchstens `Rollover.cap` kcal, und nur, was am Vortag vom Grundziel NICHT gegessen wurde. Der Übertrag zählt nie
//   weiter (kein Übertrag vom Übertrag) und nimmt nie etwas weg: ein Tag über dem Ziel macht morgen nichts kleiner.
//   Damit liegt das Tagesziel nie unter dem Grundziel und so nie unter der Untergrenze (`KcalFloor`).
// - Nie im Schutzfall und nie beim Abnehmen (`GainPlan.isLosing`); beides gilt auch für schon gespeicherte Überträge.
// - Nur aus einem brauchbaren Vortag: mit Einträgen, nicht „unvollständig“ markiert, kein Fasten- oder Nichts-Tag,
//   und entweder als vollständig bestätigt oder mindestens die Hälfte des Ziels eingetragen (sonst ist der Tag
//   vermutlich nur lückenhaft erfasst, `DayCompleteness`).
// - Gespeichert wird je Tag die übertragene Zahl („JJJJ-MM-TT“ → kcal) in den App-Einstellungen (kommt mit der
//   Sicherung mit), damit der Verlauf später nicht umgeschrieben wird.

enum RolloverSettings {
    static let enabledKey = "gain.rollover.on"
    static let amountsKey = "gain.rollover.amounts"
    static var allKeys: [String] { [enabledKey, amountsKey] }
}

enum Rollover {
    /// Obergrenze je Tag.
    static let cap = 200.0
    /// So lange bleiben gespeicherte Überträge (Verlauf im Tagebuch).
    static let keepDays = 120

    /// Darf es überhaupt einen Übertrag geben? Nie im Schutzfall, nie beim Abnehmen.
    static func allowed(plan: GainPlan?) -> Bool {
        guard let plan else { return false }
        return !Protection(plan: plan).isActive && !plan.isLosing
    }

    /// Ein Vortag, wie ihn die Rechnung braucht (ohne SwiftData, für Tests).
    struct PreviousDay: Equatable {
        /// Gegessene kcal (Schätzungen mit ihrem gespeicherten Wert).
        var eaten: Double
        var entries: Int
        /// Grundziel des Vortags ohne dessen eigenen Übertrag.
        var baseTarget: Double
        /// Angabe „War der Tag vollständig?“ (`nil` = keine).
        var completeMark: Bool?
        /// Fastentag oder „nichts gegessen“: bewusst wenig, wird nie übertragen.
        var fastingOrNothing: Bool
    }

    /// Übertrag für den Folgetag, auf 10 kcal abgerundet, 0 … `cap`.
    static func amount(previous: PreviousDay, plan: GainPlan?, enabled: Bool) -> Double {
        guard enabled, allowed(plan: plan) else { return 0 }
        guard previous.entries > 0, !previous.fastingOrNothing, previous.completeMark != false,
              previous.baseTarget > 0, previous.eaten.isFinite else { return 0 }
        if previous.completeMark != true && previous.eaten < previous.baseTarget * DayCompleteness.askBelowShare { return 0 }
        let unused: Double = previous.baseTarget - previous.eaten
        guard unused > 0 else { return 0 }
        return (min(unused, cap) / 10).rounded(.down) * 10
    }

    /// Tagesziel mit Übertrag: nie unter dem Grundziel, höchstens `cap` darüber.
    static func applied(base: Double, extra: Double) -> Double {
        guard extra.isFinite else { return base }
        return base + min(max(extra, 0), cap)
    }

    // MARK: Gespeicherte Überträge

    static func load(defaults: UserDefaults = .standard) -> [String: Double] {
        (defaults.dictionary(forKey: RolloverSettings.amountsKey) as? [String: Double]) ?? [:]
    }

    /// Übertrag an einem Tag (0 ohne Eintrag). Schutzfall und Abnehmen schlagen gespeicherte Werte.
    static func extra(on date: Date, plan: GainPlan, defaults: UserDefaults = .standard, calendar: Calendar = .current) -> Double {
        guard let stored = defaults.dictionary(forKey: RolloverSettings.amountsKey), !stored.isEmpty else { return 0 }
        guard allowed(plan: plan) else { return 0 }
        let value: Double = (stored[DayCompleteness.dayKey(date, calendar: calendar)] as? Double) ?? 0
        return min(max(value, 0), cap)
    }

    /// Übertrag für heute neu rechnen und speichern (beim Öffnen der App und beim Umschalten). Ausgeschaltet:
    /// der heutige Übertrag fällt weg, frühere Tage bleiben, wie sie waren.
    static func refresh(meals: [Meal], plan: GainPlan?, defaults: UserDefaults = .standard, now: Date = .now,
                        calendar: Calendar = .current) {
        var stored = load(defaults: defaults)
        let today = calendar.startOfDay(for: now)
        let todayKey = DayCompleteness.dayKey(today, calendar: calendar)
        let enabled = defaults.bool(forKey: RolloverSettings.enabledKey)
        var value = 0.0
        if enabled, let plan, let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
           yesterday >= calendar.startOfDay(for: plan.startDate) {
            let dayMeals = meals.on(yesterday, calendar: calendar)
            let previous = PreviousDay(
                eaten: dayMeals.totals.kcal,
                entries: DayStatusRules.visible(dayMeals).count,
                baseTarget: plan.baseTargets(on: yesterday, calendar: calendar).kcal,
                completeMark: DayCompleteness.mark(for: yesterday, defaults: defaults, calendar: calendar),
                fastingOrNothing: dayMeals.contains { $0.isFastingDay })
            value = amount(previous: previous, plan: plan, enabled: true)
        }
        stored[todayKey] = value > 0 ? value : nil
        // Alte Tage aufräumen.
        if let oldest = calendar.date(byAdding: .day, value: -keepDays, to: today) {
            let oldestKey = DayCompleteness.dayKey(oldest, calendar: calendar)
            stored = stored.filter { $0.key >= oldestKey }
        }
        if stored.isEmpty {
            defaults.removeObject(forKey: RolloverSettings.amountsKey)
        } else {
            defaults.set(stored, forKey: RolloverSettings.amountsKey)
        }
    }

    /// Plan aus der Ablage (für Aufrufe ohne `PlanStore`).
    static func storedPlan(defaults: UserDefaults = .standard) -> GainPlan? {
        defaults.data(forKey: "gain.plan").flatMap { try? JSONDecoder().decode(GainPlan.self, from: $0) }
    }

    static func refresh(context: ModelContext, plan: GainPlan?, now: Date = .now) {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now)) ?? now
        let meals = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= start }))) ?? []
        refresh(meals: meals, plan: plan, now: now, calendar: calendar)
    }
}
