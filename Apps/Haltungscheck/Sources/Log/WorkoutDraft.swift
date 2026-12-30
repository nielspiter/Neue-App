import Foundation
import PhotoCore

/// Bearbeitbare Kopie eines gespeicherten Trainings oder ein nachgetragenes Training. Erst beim Speichern wird etwas geändert.
struct WorkoutDraft: Equatable {
    var title: String
    var start: Date
    var minutes: Int
    var note: String
    var feeling: Int
    var entries: [LoggedExercise]
    /// Genaue Dauer des gespeicherten Trainings, damit sie ohne Änderung sekundengenau bleibt.
    private let original: TimeInterval?

    init(_ workout: Workout) {
        title = workout.title
        start = workout.start
        minutes = max(Int((workout.duration / 60).rounded()), 1)
        note = workout.note
        feeling = workout.feeling
        entries = workout.entries
        original = workout.duration
    }

    /// Nachtragen: gestern um dieselbe Zeit, eine Stunde.
    init(now: Date = .now, calendar: Calendar = TextLanguage.calendar) {
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        title = WorkoutSession.defaultTitle(now: yesterday)
        start = yesterday
        minutes = 60
        note = ""
        feeling = 0
        entries = []
        original = nil
    }

    /// Nur erledigte Sätze mit Wiederholungen; Übungen ohne Satz fallen weg.
    var kept: [LoggedExercise] {
        entries.compactMap { entry in
            var result = entry
            result.sets = entry.sets.filter { $0.done && ($0.reps ?? 0) > 0 }
            return result.sets.isEmpty ? nil : result
        }
    }

    var canSave: Bool { !kept.isEmpty }

    var end: Date {
        if let original, max(Int((original / 60).rounded()), 1) == minutes { return start.addingTimeInterval(original) }
        return start.addingTimeInterval(TimeInterval(minutes * 60))
    }

    private var cleanTitle: String {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? WorkoutSession.defaultTitle(now: start) : clean
    }

    func apply(to workout: Workout) {
        workout.title = cleanTitle
        workout.start = start
        workout.end = end
        workout.note = note
        workout.feeling = feeling
        workout.entries = kept
    }

    func make() -> Workout {
        Workout(start: start, end: end, title: cleanTitle, note: note, feeling: feeling, entries: kept)
    }

    // MARK: Sätze

    mutating func add(liftIDs: [String]) {
        for id in liftIDs { entries.append(LoggedExercise(liftID: id, sets: [LoggedSet(done: true)])) }
    }

    /// Neuer Satz mit den Werten des vorigen.
    mutating func addSet(to id: UUID) {
        guard let e = entries.firstIndex(where: { $0.id == id }) else { return }
        let last = entries[e].sets.last
        entries[e].sets.append(LoggedSet(kind: .normal, kg: last?.kg, reps: last?.reps, done: true))
    }

    mutating func update(_ set: LoggedSet, in id: UUID) {
        guard let e = entries.firstIndex(where: { $0.id == id }),
              let s = entries[e].sets.firstIndex(where: { $0.id == set.id }) else { return }
        entries[e].sets[s] = set
    }

    mutating func removeSet(_ set: UUID, from id: UUID) {
        guard let e = entries.firstIndex(where: { $0.id == id }) else { return }
        entries[e].sets.removeAll { $0.id == set }
    }

    mutating func remove(_ id: UUID) {
        entries.removeAll { $0.id == id }
    }
}
