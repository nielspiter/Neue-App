import Foundation
import SwiftData

// Pflichtpunkt G-27: vollständig berichtigen. Tag und Uhrzeit eines Eintrags ändern, mehrere ausgewählte Einträge
// gemeinsam verschieben (Kopieren gibt es schon, `DiaryCopy`). Reine Regeln, damit Tests sie festhalten.

/// Mehrere Einträge auf einen anderen Tag (bis heute) legen. Uhrzeiten wie im Original oder ab einer gewählten Uhrzeit
/// mit denselben Abständen (gleiche Regel wie beim Einfügen). Gegessenes landet nie in der Zukunft: Das wäre geplant,
/// nicht gegessen. Tagessummen bleiben an ihrem Tag (sie beschreiben genau diesen Tag).
enum DiaryMoveMany {
    /// Was verschoben werden darf: keine Tagessummen, nach Uhrzeit.
    static func movable(_ meals: [Meal]) -> [Meal] { DiaryCopy.copyable(meals) }

    /// Zielzeitpunkte für Einträge mit den Zeiten `sources` (gleiche Reihenfolge), höchstens `now`.
    static func targets(for sources: [Date], onto day: Date, mode: DiaryCopy.TimeMode, start: Date,
                        now: Date = .now, calendar: Calendar = .app) -> [Date] {
        let target = min(calendar.startOfDay(for: day), calendar.startOfDay(for: now))
        return DiaryCopy.targets(for: sources, onto: target, mode: mode, start: start, calendar: calendar)
            .map { min($0, now) }
    }

    /// Verschiebt die Einträge (Kennung, Werte, Herkunft bleiben) und gibt zurück, wie viele es waren.
    @discardableResult
    static func move(_ meals: [Meal], onto day: Date, mode: DiaryCopy.TimeMode, start: Date,
                     now: Date = .now, calendar: Calendar = .app, in context: ModelContext? = nil) -> Int {
        let list = movable(meals)
        let dates = targets(for: list.map(\.date), onto: day, mode: mode, start: start, now: now, calendar: calendar)
        for (meal, date) in zip(list, dates) { meal.date = date }
        if let context { SaveTrouble.save(context) }
        return list.count
    }
}

/// Tag und Uhrzeit eines gegessenen Eintrags in der Einzelansicht: frei wählbar bis jetzt.
enum MealTimeEdit {
    /// Neuer Tag, Uhrzeit bleibt; nie nach `now`.
    static func setting(day: Date, keepingTimeOf date: Date, now: Date = .now, calendar: Calendar = .app) -> Date {
        let c = calendar.dateComponents([.hour, .minute, .second], from: date)
        let start = calendar.startOfDay(for: day)
        let out = calendar.date(bySettingHour: c.hour ?? 0, minute: c.minute ?? 0, second: c.second ?? 0, of: start) ?? start
        return min(out, now)
    }

    /// Neue Uhrzeit, Tag bleibt; nie nach `now`.
    static func setting(time: Date, keepingDayOf date: Date, now: Date = .now, calendar: Calendar = .app) -> Date {
        let c = calendar.dateComponents([.hour, .minute], from: time)
        let start = calendar.startOfDay(for: date)
        let out = calendar.date(bySettingHour: c.hour ?? 0, minute: c.minute ?? 0, second: 0, of: start) ?? start
        return min(out, now)
    }
}
