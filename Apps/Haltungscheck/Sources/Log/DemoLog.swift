import Foundation
import SwiftData
import PhotoCore

/// Beispiel-Trainings für Bildschirmfotos (`-seedDemo YES`). Nur in diesem Modus, nie im normalen Betrieb.
/// Jeder Start ersetzt alles Vorherige: Fotos laufen nacheinander in derselben Installation, je Sprache und Zustand.
enum DemoLog {
    /// Übung, Gewicht, Wiederholungen je Satz.
    typealias Line = (lift: String, kg: Double, reps: [Int])

    /// Drei Wochen Ganzkörper A und B im Wechsel (Tage vor heute), Gewichte steigen leicht. Ohne Aufwärmsätze, damit
    /// die bewegten Kilo auf jeder Seite nachzurechnen sind. Beim Unterarmstütz (ohne Gewicht) sind die Wiederholungen Sekunden;
    /// ein Satz blieb jedes Mal kürzer, darum schlägt die Startseite dort keine Steigerung vor.
    static let past: [(days: Int, plan: Int, lines: [Line])] = [
        (20, 0, [("squat", 60, [8, 8, 7]), ("bench_press", 50, [8, 8, 8]), ("barbell_row", 45, [8, 8, 8]),
                ("plank", 0, [30, 30, 24])]),
        (17, 1, [("deadlift", 80, [5, 5, 5]), ("overhead_press", 30, [8, 8, 7]), ("lat_pulldown", 45, [10, 10, 10]),
                ("lunge", 10, [10, 10, 8])]),
        (13, 0, [("squat", 60, [8, 8, 8]), ("bench_press", 52.5, [8, 8, 7]), ("barbell_row", 47.5, [8, 7, 7]),
                ("plank", 0, [30, 30, 26])]),
        (9, 1, [("deadlift", 85, [5, 5, 5]), ("overhead_press", 30, [8, 8, 8]), ("lat_pulldown", 47.5, [10, 10, 9]),
               ("lunge", 10, [10, 10, 10])]),
        (6, 0, [("squat", 65, [8, 8, 8]), ("bench_press", 52.5, [8, 8, 8]), ("barbell_row", 47.5, [8, 8, 7]),
               ("plank", 0, [30, 30, 27])]),
        (2, 1, [("deadlift", 90, [5, 5, 4]), ("overhead_press", 32.5, [8, 7, 7]), ("lat_pulldown", 47.5, [10, 10, 10]),
                ("lunge", 12, [10, 10])])
    ]

    /// Das Training von heute, nur für Verlauf, Statistik und Abschluss (`-shotToday YES`).
    static let today: (days: Int, plan: Int, lines: [Line]) =
        (0, 0, [("squat", 70, [8, 8, 8]), ("bench_press", 55, [8, 8, 8]), ("barbell_row", 47.5, [8, 8, 8]),
                ("plank", 0, [30, 30, 30])])

    /// Nur für Fotos in Entwicklungs-Fassungen: `-shotDays n` lässt die letzten n Trainings stehen, `-shotLighter YES` macht die Kniebeuge
    /// im letzten leichter, `-shotAs <übung>` zeigt sie unter einer anderen Übung.
    static func varied(_ all: [Workout], keep: Int, lighter: Bool, asLift: String?) -> [Workout] {
        let kept = keep > 0 ? Array(all.suffix(keep)) : all
        for (index, workout) in kept.enumerated() where lighter || asLift != nil {
            workout.entries = workout.entries.map { entry in
                guard entry.liftID == "squat" else { return entry }
                var entry = entry
                if lighter, index == kept.count - 1 {
                    entry.sets = entry.sets.map { set in
                        var set = set
                        set.kg = 60
                        return set
                    }
                }
                if let asLift { entry.liftID = asLift }
                return entry
            }
        }
        return kept
    }

    private static func shown(_ all: [Workout]) -> [Workout] {
        #if DEBUG
        let store = UserDefaults.standard
        return varied(all, keep: store.integer(forKey: "shotDays"), lighter: store.bool(forKey: "shotLighter"), asLift: store.string(forKey: "shotAs"))
        #else
        return all
        #endif
    }

    static func workouts(now: Date = .now, withToday: Bool, routines: [UUID] = [], calendar: Calendar = TextLanguage.calendar) -> [Workout] {
        let days = withToday ? past + [today] : past
        return days.map { item in
            let plan = StarterPlan.all[item.plan]
            let entries = item.lines.map { line -> LoggedExercise in
                let sets = line.reps.map { LoggedSet(kind: .normal, kg: line.kg > 0 ? line.kg : nil, reps: $0, done: true) }
                return LoggedExercise(liftID: line.lift, sets: sets, targetReps: plan.items.first { $0.liftID == line.lift }?.reps)
            }
            let start = startTime(daysAgo: item.days, now: now, calendar: calendar)
            return Workout(start: start, end: start.addingTimeInterval(52 * 60), title: plan.title, feeling: 2,
                           routineID: routines.indices.contains(item.plan) ? routines[item.plan] : nil, entries: entries)
        }
    }

    /// Frühere Tage abends um 18:02; heute endet das Training gerade eben.
    private static func startTime(daysAgo: Int, now: Date, calendar: Calendar) -> Date {
        guard daysAgo > 0 else { return max(now.addingTimeInterval(-52 * 60), calendar.startOfDay(for: now)) }
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
        return calendar.date(bySettingHour: 18, minute: 2, second: 0, of: day) ?? day
    }

    /// Leert das Tagebuch und legt die Beispiele an; `empty` lässt es leer (Fotos der leeren Seiten). `plans` ist die Zahl der
    /// Routinen: für die Bezahlseite alle drei gratis Plätze.
    static func seed(context: ModelContext, now: Date = .now, withToday: Bool = false, empty: Bool = false, plans: Int = 2) {
        try? context.deleteEach(Workout.self)
        try? context.deleteEach(Routine.self)
        try? context.deleteEach(BodyMeasure.self)
        try? context.deleteEach(CustomLift.self)
        if !empty {
            let routines = StarterPlan.all.prefix(plans).enumerated().map { index, plan -> Routine in
                let routine = Routine(name: plan.title, items: plan.items)
                // Feste Reihenfolge, wie nacheinander angelegt.
                routine.created = now.addingTimeInterval(Double(index - 100))
                return routine
            }
            for routine in routines { context.insert(routine) }
            for workout in shown(workouts(now: now, withToday: withToday, routines: routines.map(\.id))) { context.insert(workout) }
            let calendar = Calendar.current
            // Einige Maße (Soll 6b), damit die Liste je Art mit Diagramm im Bildschirmfoto zu sehen ist.
            for (days, weight, waist, arm) in [(21, 78.4, 86.5, 34.0), (7, 78.1, 85.5, 34.5), (0, 77.9, 85.0, 35.0)] {
                let day = calendar.date(byAdding: .day, value: -days, to: now) ?? now
                context.insert(BodyMeasure(date: day, weightKg: weight))
                context.insert(BodyMeasure(date: day, kind: .waist, value: waist))
                context.insert(BodyMeasure(date: day, kind: .upperArm, value: arm))
            }
        }
        try? context.save()
    }
}
