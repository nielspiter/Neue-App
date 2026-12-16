import Foundation
import SwiftData

/// Beispiel-Trainings für Bildschirmfotos (`-seedDemo YES`). Nur in diesem Modus, nie im normalen Betrieb.
enum DemoLog {
    static func seed(context: ModelContext, now: Date = .now) {
        // Bildschirmfotos laufen nacheinander in derselben Installation, je Sprache: Beispiel-Daten in einer anderen
        // Sprache werden ersetzt, damit Trainings- und Routinen-Namen zur gewählten Sprache passen.
        let languageKey = "demoSeedLanguage"
        let language = AppLanguage.effective
        let existing = (try? context.fetchCount(FetchDescriptor<Workout>())) ?? 0
        if existing > 0 {
            guard UserDefaults.standard.string(forKey: languageKey) != language else { return }
            try? context.delete(model: Workout.self)
            try? context.delete(model: Routine.self)
            try? context.delete(model: BodyMeasure.self)
        }
        UserDefaults.standard.set(language, forKey: languageKey)
        func sets(_ kg: Double?, _ reps: [Int], warmup: Double? = nil) -> [LoggedSet] {
            var list: [LoggedSet] = []
            if let warmup { list.append(LoggedSet(kind: .warmup, kg: warmup, reps: 10, done: true)) }
            list += reps.map { LoggedSet(kind: .normal, kg: kg, reps: $0, done: true) }
            return list
        }
        // Drei Wochen Ganzkörper A/B im Wechsel, Gewichte steigen leicht.
        let plan: [(days: Int, title: String, entries: [LoggedExercise])] = [
            (-20, StarterPlan.all[0].title, [LoggedExercise(liftID: "squat", sets: sets(60, [8, 8, 7], warmup: 40), targetReps: 8),
                                   LoggedExercise(liftID: "bench_press", sets: sets(50, [8, 8, 8]), targetReps: 8),
                                   LoggedExercise(liftID: "barbell_row", sets: sets(45, [8, 8, 8]), targetReps: 8)]),
            (-17, StarterPlan.all[1].title, [LoggedExercise(liftID: "deadlift", sets: sets(80, [5, 5, 5], warmup: 50), targetReps: 5),
                                   LoggedExercise(liftID: "overhead_press", sets: sets(30, [8, 8, 7]), targetReps: 8),
                                   LoggedExercise(liftID: "lat_pulldown", sets: sets(45, [10, 10, 10]), targetReps: 10)]),
            (-13, StarterPlan.all[0].title, [LoggedExercise(liftID: "squat", sets: sets(60, [8, 8, 8], warmup: 40), targetReps: 8),
                                   LoggedExercise(liftID: "bench_press", sets: sets(52.5, [8, 8, 7]), targetReps: 8),
                                   LoggedExercise(liftID: "barbell_row", sets: sets(47.5, [8, 8, 8]), targetReps: 8),
                                   LoggedExercise(liftID: "plank", sets: sets(nil, [40, 40]), targetReps: 30)]),
            (-9, StarterPlan.all[1].title, [LoggedExercise(liftID: "deadlift", sets: sets(85, [5, 5, 5], warmup: 50), targetReps: 5),
                                  LoggedExercise(liftID: "overhead_press", sets: sets(30, [8, 8, 8]), targetReps: 8),
                                  LoggedExercise(liftID: "lat_pulldown", sets: sets(47.5, [10, 10, 9]), targetReps: 10)]),
            (-6, StarterPlan.all[0].title, [LoggedExercise(liftID: "squat", sets: sets(65, [8, 8, 8], warmup: 40), targetReps: 8),
                                  LoggedExercise(liftID: "bench_press", sets: sets(52.5, [8, 8, 8]), targetReps: 8),
                                  LoggedExercise(liftID: "barbell_row", sets: sets(47.5, [8, 8, 8]), targetReps: 8)]),
            (-2, StarterPlan.all[1].title, [LoggedExercise(liftID: "deadlift", sets: sets(90, [5, 5, 4], warmup: 50), targetReps: 5),
                                  LoggedExercise(liftID: "overhead_press", sets: sets(32.5, [8, 7, 7]), targetReps: 8),
                                  LoggedExercise(liftID: "lat_pulldown", sets: sets(47.5, [10, 10, 10]), targetReps: 10),
                                  LoggedExercise(liftID: "lunge", sets: sets(12, [10, 10]), targetReps: 10)])
        ]
        let calendar = Calendar.current
        for item in plan {
            let day = calendar.date(byAdding: .day, value: item.days, to: now) ?? now
            let start = calendar.date(bySettingHour: 18, minute: 5, second: 0, of: day) ?? day
            context.insert(Workout(start: start, end: start.addingTimeInterval(52 * 60), title: item.title,
                                   feeling: 4, entries: item.entries))
        }
        context.insert(Routine(name: StarterPlan.all[0].title, folder: "Plan 3×", items: StarterPlan.all[0].items))
        context.insert(Routine(name: StarterPlan.all[1].title, folder: "Plan 3×", items: StarterPlan.all[1].items))
        context.insert(BodyMeasure(date: calendar.date(byAdding: .day, value: -14, to: now) ?? now, weightKg: 78.4))
        context.insert(BodyMeasure(date: now, weightKg: 77.9))
        // Einige weitere Maße (Soll 6b), damit die Liste je Art mit Diagramm im Bildschirmfoto zu sehen ist.
        for (days, waist, arm) in [(-21, 86.5, 34.0), (-7, 85.5, 34.5), (0, 85.0, 35.0)] {
            let day = calendar.date(byAdding: .day, value: days, to: now) ?? now
            context.insert(BodyMeasure(date: day, kind: .waist, value: waist))
            context.insert(BodyMeasure(date: day, kind: .upperArm, value: arm))
        }
        try? context.save()
    }
}
