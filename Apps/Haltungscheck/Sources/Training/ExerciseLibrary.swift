import Foundation

// Übungs-Bibliothek des Trainings-Tagebuchs (Bau-Schritt 2a, Konto 1).
// Reine Daten, nichts wird übertragen. Namen DE + EN stehen hier (wie ein Lebensmittel-Verzeichnis), damit die gemeinsame
// Localizable.strings nicht wächst; die Oberflächen-Texte laufen weiter über T().
// Eigene Übungen der Person gehören ins Datenmodell (Teil 2), nicht hierher.

/// Wie ein Satz dieser Übung eingetragen wird.
enum LogKind: String, Codable, CaseIterable, Sendable {
    /// Gewicht × Wiederholungen (Bankdrücken).
    case weightReps
    /// Nur Wiederholungen (Liegestütz).
    case repsOnly
    /// Eigengewicht plus Zusatzgewicht × Wiederholungen (Klimmzug mit Gürtel). 0 kg ist erlaubt.
    case weightedBodyweight
    /// Nur Dauer (Unterarmstütz).
    case duration
    /// Strecke und Dauer (Laufen).
    case distanceDuration

    /// Ob im Satz ein Gewicht abgefragt wird.
    var usesWeight: Bool { self == .weightReps || self == .weightedBodyweight }
    /// Ob im Satz Wiederholungen abgefragt werden.
    var usesReps: Bool { self == .weightReps || self == .repsOnly || self == .weightedBodyweight }
    /// Ob im Satz eine Dauer abgefragt wird.
    var usesDuration: Bool { self == .duration || self == .distanceDuration }
    /// Ob im Satz eine Strecke abgefragt wird.
    var usesDistance: Bool { self == .distanceDuration }
}

/// Muskelgruppe (für Filter und die Verteilung in der Statistik).
enum MuscleGroup: String, Codable, CaseIterable, Sendable {
    case chest, back, shoulders, biceps, triceps, forearms, traps, lowerBack
    case quadriceps, hamstrings, glutes, calves, abs, fullBody, cardio

    var title: String {
        switch self {
        case .chest: return LibraryText.pick(de: "Brust", en: "Chest")
        case .back: return LibraryText.pick(de: "Rücken", en: "Back")
        case .shoulders: return LibraryText.pick(de: "Schultern", en: "Shoulders")
        case .biceps: return LibraryText.pick(de: "Bizeps", en: "Biceps")
        case .triceps: return LibraryText.pick(de: "Trizeps", en: "Triceps")
        case .forearms: return LibraryText.pick(de: "Unterarme", en: "Forearms")
        case .traps: return LibraryText.pick(de: "Nacken", en: "Traps")
        case .lowerBack: return LibraryText.pick(de: "Unterer Rücken", en: "Lower back")
        case .quadriceps: return LibraryText.pick(de: "Oberschenkel vorn", en: "Quadriceps")
        case .hamstrings: return LibraryText.pick(de: "Oberschenkel hinten", en: "Hamstrings")
        case .glutes: return LibraryText.pick(de: "Gesäß", en: "Glutes")
        case .calves: return LibraryText.pick(de: "Waden", en: "Calves")
        case .abs: return LibraryText.pick(de: "Bauch", en: "Abs")
        case .fullBody: return LibraryText.pick(de: "Ganzkörper", en: "Full body")
        case .cardio: return LibraryText.pick(de: "Ausdauer", en: "Cardio")
        }
    }
}

/// Gerät (für Filter).
enum Equipment: String, Codable, CaseIterable, Sendable {
    case barbell, dumbbell, ezBar, kettlebell, machine, cable, bodyweight, other

    var title: String {
        switch self {
        case .barbell: return LibraryText.pick(de: "Langhantel", en: "Barbell")
        case .dumbbell: return LibraryText.pick(de: "Kurzhantel", en: "Dumbbell")
        case .ezBar: return LibraryText.pick(de: "SZ-Stange", en: "EZ bar")
        case .kettlebell: return LibraryText.pick(de: "Kettlebell", en: "Kettlebell")
        case .machine: return LibraryText.pick(de: "Maschine", en: "Machine")
        case .cable: return LibraryText.pick(de: "Kabelzug", en: "Cable")
        case .bodyweight: return LibraryText.pick(de: "Eigengewicht", en: "Bodyweight")
        case .other: return LibraryText.pick(de: "Sonstiges", en: "Other")
        }
    }
}

/// Eine fest eingebaute Übung.
struct LibraryExercise: Identifiable, Hashable, Sendable {
    /// Feste Kennung, wird gespeichert; nie umbenennen.
    let id: String
    let de: String
    let en: String
    let primary: MuscleGroup
    let secondary: [MuscleGroup]
    let equipment: Equipment
    let kind: LogKind
    /// Übung, für die es die Technik-Prüfung (Baustein Haltungscheck) gibt.
    let technique: Exercise?

    /// Name in der Sprache der App.
    var name: String { LibraryText.pick(de: de, en: en) }

    /// Alle Muskelgruppen, Haupt-Gruppe zuerst.
    var muscles: [MuscleGroup] { [primary] + secondary }
}

enum ExerciseLibrary {
    /// Rund 60 Grundübungen; Reihenfolge nach Körperbereich.
    static let all: [LibraryExercise] = [
        // Brust
        x("bench_press", "Bankdrücken", "Bench press", .chest, [.triceps, .shoulders], .barbell, .weightReps),
        x("incline_bench_press", "Schrägbankdrücken", "Incline bench press", .chest, [.shoulders, .triceps], .barbell, .weightReps),
        x("db_bench_press", "Bankdrücken mit Kurzhanteln", "Dumbbell bench press", .chest, [.triceps, .shoulders], .dumbbell, .weightReps),
        x("incline_db_press", "Schrägbankdrücken mit Kurzhanteln", "Incline dumbbell press", .chest, [.shoulders, .triceps], .dumbbell, .weightReps),
        x("db_fly", "Fliegende mit Kurzhanteln", "Dumbbell fly", .chest, [.shoulders], .dumbbell, .weightReps),
        x("cable_crossover", "Kabelzug-Überzug Brust", "Cable crossover", .chest, [.shoulders], .cable, .weightReps),
        x("machine_chest_press", "Brustpresse", "Chest press machine", .chest, [.triceps], .machine, .weightReps),
        x("push_up", "Liegestütz", "Push-up", .chest, [.triceps, .shoulders, .abs], .bodyweight, .repsOnly, technique: .pushup),
        x("dip", "Dips", "Dip", .chest, [.triceps, .shoulders], .bodyweight, .weightedBodyweight),

        // Rücken
        x("deadlift", "Kreuzheben", "Deadlift", .back, [.hamstrings, .glutes, .lowerBack, .traps], .barbell, .weightReps, technique: .deadlift),
        x("pull_up", "Klimmzug", "Pull-up", .back, [.biceps, .forearms], .bodyweight, .weightedBodyweight),
        x("chin_up", "Klimmzug im Untergriff", "Chin-up", .back, [.biceps], .bodyweight, .weightedBodyweight),
        x("lat_pulldown", "Latzug", "Lat pulldown", .back, [.biceps], .cable, .weightReps),
        x("barbell_row", "Rudern vorgebeugt", "Bent-over row", .back, [.biceps, .lowerBack], .barbell, .weightReps),
        x("db_row", "Einarmiges Rudern", "One-arm dumbbell row", .back, [.biceps], .dumbbell, .weightReps),
        x("seated_cable_row", "Rudern am Kabelzug sitzend", "Seated cable row", .back, [.biceps], .cable, .weightReps),
        x("machine_row", "Rudermaschine sitzend", "Seated row machine", .back, [.biceps], .machine, .weightReps),
        x("face_pull", "Face Pull", "Face pull", .shoulders, [.traps, .back], .cable, .weightReps),
        x("back_extension", "Rückenstrecker", "Back extension", .lowerBack, [.glutes, .hamstrings], .bodyweight, .weightedBodyweight),

        // Schultern
        x("overhead_press", "Schulterdrücken stehend", "Overhead press", .shoulders, [.triceps, .abs], .barbell, .weightReps, technique: .overheadPress),
        x("db_shoulder_press", "Schulterdrücken mit Kurzhanteln", "Dumbbell shoulder press", .shoulders, [.triceps], .dumbbell, .weightReps),
        x("machine_shoulder_press", "Schulterpresse", "Shoulder press machine", .shoulders, [.triceps], .machine, .weightReps),
        x("lateral_raise", "Seitheben", "Lateral raise", .shoulders, [], .dumbbell, .weightReps),
        x("front_raise", "Frontheben", "Front raise", .shoulders, [], .dumbbell, .weightReps),
        x("rear_delt_fly", "Vorgebeugtes Seitheben", "Rear delt fly", .shoulders, [.back], .dumbbell, .weightReps),
        x("shrug", "Schulterheben", "Shrug", .traps, [.forearms], .dumbbell, .weightReps),

        // Arme
        x("barbell_curl", "Bizepscurl mit Langhantel", "Barbell curl", .biceps, [.forearms], .barbell, .weightReps),
        x("db_curl", "Bizepscurl mit Kurzhanteln", "Dumbbell curl", .biceps, [.forearms], .dumbbell, .weightReps),
        x("hammer_curl", "Hammercurl", "Hammer curl", .biceps, [.forearms], .dumbbell, .weightReps),
        x("preacher_curl", "Scottcurl", "Preacher curl", .biceps, [], .ezBar, .weightReps),
        x("triceps_pushdown", "Trizepsdrücken am Kabelzug", "Triceps pushdown", .triceps, [], .cable, .weightReps),
        x("skull_crusher", "French Press liegend", "Skull crusher", .triceps, [], .ezBar, .weightReps),
        x("overhead_triceps_ext", "Trizepsstrecken über Kopf", "Overhead triceps extension", .triceps, [], .dumbbell, .weightReps),
        x("close_grip_bench", "Enges Bankdrücken", "Close-grip bench press", .triceps, [.chest, .shoulders], .barbell, .weightReps),

        // Beine
        x("squat", "Kniebeuge", "Squat", .quadriceps, [.glutes, .hamstrings, .lowerBack], .barbell, .weightReps, technique: .squat),
        x("front_squat", "Frontkniebeuge", "Front squat", .quadriceps, [.glutes, .abs], .barbell, .weightReps),
        x("goblet_squat", "Goblet-Kniebeuge", "Goblet squat", .quadriceps, [.glutes], .dumbbell, .weightReps),
        x("leg_press", "Beinpresse", "Leg press", .quadriceps, [.glutes, .hamstrings], .machine, .weightReps),
        x("lunge", "Ausfallschritt", "Lunge", .quadriceps, [.glutes, .hamstrings], .dumbbell, .weightReps, technique: .lunge),
        x("bulgarian_split_squat", "Bulgarische Kniebeuge", "Bulgarian split squat", .quadriceps, [.glutes], .dumbbell, .weightReps),
        x("step_up", "Aufsteiger", "Step-up", .quadriceps, [.glutes], .dumbbell, .weightReps),
        x("leg_extension", "Beinstrecker", "Leg extension", .quadriceps, [], .machine, .weightReps),
        x("romanian_deadlift", "Rumänisches Kreuzheben", "Romanian deadlift", .hamstrings, [.glutes, .lowerBack], .barbell, .weightReps),
        x("sumo_deadlift", "Kreuzheben Sumo", "Sumo deadlift", .glutes, [.quadriceps, .hamstrings, .lowerBack], .barbell, .weightReps),
        x("leg_curl", "Beinbeuger", "Leg curl", .hamstrings, [], .machine, .weightReps),
        x("hip_thrust", "Hüftheben mit Langhantel", "Hip thrust", .glutes, [.hamstrings], .barbell, .weightReps),
        x("standing_calf_raise", "Wadenheben stehend", "Standing calf raise", .calves, [], .machine, .weightReps),
        x("seated_calf_raise", "Wadenheben sitzend", "Seated calf raise", .calves, [], .machine, .weightReps),

        // Bauch
        x("plank", "Unterarmstütz", "Plank", .abs, [.shoulders], .bodyweight, .duration, technique: .plank),
        x("side_plank", "Seitstütz", "Side plank", .abs, [], .bodyweight, .duration),
        x("crunch", "Crunch", "Crunch", .abs, [], .bodyweight, .repsOnly),
        x("hanging_leg_raise", "Beinheben hängend", "Hanging leg raise", .abs, [.forearms], .bodyweight, .repsOnly),
        x("cable_crunch", "Crunch am Kabelzug", "Cable crunch", .abs, [], .cable, .weightReps),
        x("russian_twist", "Russian Twist", "Russian twist", .abs, [], .bodyweight, .repsOnly),
        x("ab_wheel", "Bauchroller", "Ab wheel rollout", .abs, [.shoulders], .other, .repsOnly),

        // Ganzkörper und Ausdauer
        x("kettlebell_swing", "Kettlebell-Schwung", "Kettlebell swing", .glutes, [.hamstrings, .lowerBack], .kettlebell, .weightReps),
        x("burpee", "Burpee", "Burpee", .fullBody, [.chest, .quadriceps], .bodyweight, .repsOnly),
        x("running", "Laufen", "Running", .cardio, [], .other, .distanceDuration),
        x("cycling", "Radfahren", "Cycling", .cardio, [], .other, .distanceDuration),
        x("rowing_machine", "Rudergerät", "Rowing machine", .cardio, [.back], .machine, .distanceDuration),
        x("jump_rope", "Seilspringen", "Jump rope", .cardio, [.calves], .other, .duration),
    ]

    /// Übung zu einer gespeicherten Kennung.
    static func exercise(id: String) -> LibraryExercise? { byID[id] }

    /// Suche über deutschen und englischen Namen (ohne Groß/klein und Akzente), dazu Filter nach Muskel und Gerät.
    /// Leere Suche liefert alle (gefiltert) in Bibliotheks-Reihenfolge.
    static func search(_ query: String, muscle: MuscleGroup? = nil, equipment: Equipment? = nil) -> [LibraryExercise] {
        let words = normalize(query).split(separator: " ").map(String.init)
        return all.filter { ex in
            if let muscle, !ex.muscles.contains(muscle) { return false }
            if let equipment, ex.equipment != equipment { return false }
            guard !words.isEmpty else { return true }
            let hay = normalize(ex.de + " " + ex.en)
            return words.allSatisfy { hay.contains($0) }
        }
    }

    /// Übungen, die die Technik-Prüfung anbieten.
    static var withTechniqueCheck: [LibraryExercise] { all.filter { $0.technique != nil } }

    private static let byID: [String: LibraryExercise] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func normalize(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "-", with: " ")
            .trimmingCharacters(in: .whitespaces)
    }

    private static func x(_ id: String, _ de: String, _ en: String, _ primary: MuscleGroup, _ secondary: [MuscleGroup],
                          _ equipment: Equipment, _ kind: LogKind, technique: Exercise? = nil) -> LibraryExercise {
        LibraryExercise(id: id, de: de, en: en, primary: primary, secondary: secondary, equipment: equipment,
                        kind: kind, technique: technique)
    }
}

/// Wählt den Namen nach der Sprache, in der die App gerade läuft (gleiche Wahl wie bei Localizable.strings):
/// DE und EN stehen hier, die übrigen Sprachen in Resources/<sprache>.lproj/Exercises.strings (Schlüssel = englischer Name).
enum LibraryText {
    static func pick(de: String, en: String) -> String {
        switch AppLanguage.effective {
        case "de": return de
        case "en": return en
        default: return AppLanguage.bundle.localizedString(forKey: en, value: en, table: "Exercises")
        }
    }
}
