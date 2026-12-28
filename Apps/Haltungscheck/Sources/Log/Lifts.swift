import Foundation

/// Was je Satz eingetragen wird.
enum Measure: String, Codable {
    /// kg und Wiederholungen.
    case weightReps = "weight_reps"
    /// Nur Wiederholungen (Zusatzgewicht freiwillig).
    case reps
    /// Sekunden halten (z. B. Unterarmstütz); steht im Feld `reps`.
    case time
}

/// Eine Übung aus der Bibliothek (`ExerciseLibrary`, Konto 1) oder eine eigene Übung, so wie das Tagebuch sie braucht.
struct Lift: Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let muscle: MuscleGroup
    let muscles: [MuscleGroup]
    let equipment: Equipment
    let measure: Measure
    /// Passende Technik-Prüfung (bisheriger Haltungscheck), falls es eine gibt.
    let technique: Exercise?
    var isCustom: Bool { id.hasPrefix("custom.") }
    /// Laufen, Rad, Schwimmen …: Dauer in Minuten eintragen und zeigen (gespeichert bleiben Sekunden).
    var countsMinutes: Bool { measure == .time && muscle == .cardio }
    /// Übungen mit Hantel, die auch ohne üblich sind. Nur hier gilt „ohne Gewicht“ vom letzten Mal weiter (`WorkoutSession.asksForWeight`).
    var isCommonWithoutWeight: Bool {
        ["lunge", "walking_lunge", "reverse_lunge", "bulgarian_split_squat", "step_up"].contains(id)
    }
    /// Ob beide Übungen dasselbe zählen: Wiederholungen, Sekunden oder Minuten.
    func countsLike(_ other: Lift) -> Bool {
        (measure == .time) == (other.measure == .time) && countsMinutes == other.countsMinutes
    }
    /// Spaltenkopf der Dauer oder Wiederholungen.
    var amountTitle: String {
        if countsMinutes { return T("set.col.min") }
        return measure == .time ? T("set.col.sec") : T("set.col.reps")
    }

    var symbol: String {
        if let technique { return technique.symbol }
        switch muscle {
        case .chest, .shoulders, .biceps, .triceps, .forearms: return "dumbbell.fill"
        case .back, .traps, .lowerBack: return "figure.strengthtraining.traditional"
        case .quadriceps, .hamstrings, .glutes, .calves: return "figure.strengthtraining.functional"
        case .abs: return "figure.core.training"
        case .fullBody: return "figure.cross.training"
        case .cardio: return "figure.run"
        }
    }

    /// Steigerung für den Hinweis „Steigern?“: Beine und Gesäß an Stange oder Maschine 5 kg, Hanteln 2 kg, sonst 2,5 kg.
    var increment: Double {
        let lower: Set<MuscleGroup> = [.quadriceps, .hamstrings, .glutes]
        switch equipment {
        case .barbell, .machine: return lower.contains(muscle) ? 5 : 2.5
        case .dumbbell, .kettlebell: return 2
        default: return 2.5
        }
    }

    init(id: String, name: String, muscle: MuscleGroup, muscles: [MuscleGroup]? = nil, equipment: Equipment, measure: Measure, technique: Exercise?) {
        self.id = id
        self.name = name
        self.muscle = muscle
        self.muscles = muscles ?? [muscle]
        self.equipment = equipment
        self.measure = measure
        self.technique = technique
    }

    init(_ exercise: LibraryExercise) {
        self.init(id: exercise.id, name: exercise.name, muscle: exercise.primary, muscles: exercise.muscles,
                  equipment: exercise.equipment, measure: Measure(exercise.kind), technique: exercise.technique)
    }
}

extension Measure {
    /// Eintrag-Art der Bibliothek auf die drei Zeilen-Arten des Tagebuchs abbilden.
    init(_ kind: LogKind) {
        switch kind {
        case .weightReps: self = .weightReps
        case .repsOnly, .weightedBodyweight: self = .reps
        case .duration, .distanceDuration: self = .time
        }
    }
}

/// Zugriff des Tagebuchs auf die Übungs-Bibliothek plus eigene Übungen.
enum LiftLibrary {
    static let all: [Lift] = ExerciseLibrary.all.map(Lift.init)

    /// Übung zu einer Kennung; eigene Übungen kommen aus `custom`. Unbekannte Kennungen (z. B. gelöschte eigene Übung)
    /// werden als „Übung“ angezeigt, damit alte Trainings lesbar bleiben.
    static func lift(_ id: String, custom: [CustomLift] = []) -> Lift {
        if let exercise = ExerciseLibrary.exercise(id: id) { return Lift(exercise) }
        if let own = custom.first(where: { $0.liftID == id }) { return own.lift }
        return Lift(id: id, name: T("lift.unknown"), muscle: .fullBody, equipment: .other, measure: .weightReps, technique: nil)
    }

    static func allLifts(custom: [CustomLift]) -> [Lift] {
        custom.filter { !$0.hidden }.map(\.lift) + all
    }

    /// Übungs-Auswahl: eigene Übungen zuerst, dann die Bibliothek; Suche, Muskel und Gerät wirken zusammen.
    /// Bibliothek sucht über deutschen und englischen Namen (`ExerciseLibrary.search`), eigene Übungen über ihren Namen,
    /// beides ohne Groß/klein und Akzente; jedes Suchwort muss vorkommen.
    static func filtered(own: [Lift], query: String, muscle: MuscleGroup?, equipment: Equipment?) -> [Lift] {
        let words = ExerciseLibrary.normalize(query).split(separator: " ").map(String.init)
        let ownMatches = own.filter { lift in
            if let muscle, lift.muscle != muscle { return false }
            if let equipment, lift.equipment != equipment { return false }
            guard !words.isEmpty else { return true }
            let hay = ExerciseLibrary.normalize(lift.name)
            return words.allSatisfy { hay.contains($0) }
        }
        return ownMatches + ExerciseLibrary.search(query, muscle: muscle, equipment: equipment).map(Lift.init)
    }
}
