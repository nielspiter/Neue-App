import Foundation
import SwiftData
import PhotoCore

/// GP-0096 (D266): „Auf anderen Tag kopieren“ im Eintrag-Detail in Stufe 2. Das Kopieren selbst ist dieselbe Rechnung wie
/// in Stufe 1 (`DiaryCopy.targets`, `DiaryPlanning.isFutureDay`): bis heute eine echte Mahlzeit, danach vorgeplant.
/// Neu ist nur der Weg dorthin (ein sichtbarer Knopf im Detail) und „Rückgängig“ in der einen Leiste (`UndoBar`),
/// das alle neu angelegten Einträge wieder entfernt. Das Original bleibt, wie es ist.
/// „Gestern wiederholen“ gibt es in Stufe 1 nicht (dort nur „Heute wieder“ und Kopieren auf Tage); es wird nichts Neues gebaut.
/// Stufe 1 und alte Oberfläche bleiben unverändert (keine Leiste).
enum Z2EntryCopy {
    /// Nur neue Oberfläche und Stufe 2 (nie den Schlüssel selbst lesen). Ohne gespeicherte Wahl gilt `fallback`.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Sichtbar im Detail: Stufe 2 und ein echter Eintrag (Tagessummen werden nicht kopiert).
    static func isOffered(for meal: Meal, defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback) && !DiaryCopy.copyable([meal]).isEmpty
    }

    /// Letzter wählbarer Augenblick im Kopier-Kalender der neuen Oberfläche: Ende des heutigen Tages (keine künftigen Tage).
    static func endOfToday(now: Date = .now, calendar: Calendar = .app) -> Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
    }

    /// Kopiert `meal` auf die gewählten Tage (Uhrzeit wie im Original). In Stufe 2 steht danach „Rückgängig“ in der einen
    /// Leiste; das nimmt alle Kopien wieder weg. Zurück kommt, wie viele Einträge echt eingetragen und wie viele vorgeplant wurden.
    @discardableResult
    static func copy(_ meal: Meal, onto days: [Date], resolution: Booking.Resolution = .none, in context: ModelContext,
                     defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default, bar: UndoBar = .shared, now: Date = Date(),
                     calendar: Calendar = .app) -> DiaryCopy.Outcome {
        guard !DiaryCopy.copyable([meal]).isEmpty else { return DiaryCopy.Outcome() }
        // Rundgang 8.12. (B1): Schlägt das Speichern fehl, nichts als „Kopiert“ melden; angelegte Kopien sind dann verworfen.
        let result: DiaryCopy.Inserted = DiaryCopy.insert([DiaryClipboard.Item(meal)], onto: days, mode: .keep, start: meal.date,
                                                          resolution: resolution, now: now, defaults: defaults,
                                                          calendar: calendar, in: context)
        let logged: [Meal] = result.meals
        let planned: [PlannedMeal] = result.plans
        let change: DayChange = result.change
        let total = logged.count + planned.count
        if total > 0, isOn(defaults: defaults, fallback: fallback) {
            let text = total == 1 ? T("z2.copy.done.one") : T("z2.copy.done.many", total)
            bar.show(.added, text: text, now: now, undo: { ctx in
                EntryService(context: ctx).removeAllAndSave(logged)
                EntryService(context: ctx).removeAllAndSave(planned)
                change.restore(in: ctx, defaults: defaults)
                EntryService(context: ctx).save()
            })
        }
        return result.outcome
    }
}
