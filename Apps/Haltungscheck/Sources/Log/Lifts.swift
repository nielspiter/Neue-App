import Foundation

/// Muskelgruppe einer Übung (für Filter und Muskel-Verteilung).
enum Muscle: String, CaseIterable, Codable, Identifiable {
    case chest, back, shoulders, arms, legs, glutes, core, calves, fullBody = "full_body"

    var id: String { rawValue }
    var title: String { T("muscle.\(rawValue)") }
}

/// Gerät einer Übung.
enum Equipment: String, CaseIterable, Codable, Identifiable {
    case barbell, dumbbell, machine, cable, bodyweight, kettlebell

    var id: String { rawValue }
    var title: String { T("equip.\(rawValue)") }
}

/// Was je Satz eingetragen wird.
enum Measure: String, Codable {
    /// kg und Wiederholungen.
    case weightReps = "weight_reps"
    /// Nur Wiederholungen (Zusatzgewicht freiwillig).
    case reps
    /// Sekunden halten (z. B. Unterarmstütz); steht im Feld `reps`.
    case time
}

/// Eine Übung aus der Bibliothek oder eine eigene Übung.
struct Lift: Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let muscle: Muscle
    let equipment: Equipment
    let measure: Measure
    /// Passende Technik-Prüfung (bisheriger Haltungscheck), falls es eine gibt.
    let technique: Exercise?
    var isCustom: Bool { id.hasPrefix("custom.") }

    var symbol: String {
        if let technique { return technique.symbol }
        switch muscle {
        case .chest, .arms, .shoulders: return "dumbbell.fill"
        case .back: return "figure.strengthtraining.traditional"
        case .legs, .glutes, .calves: return "figure.strengthtraining.functional"
        case .core: return "figure.core.training"
        case .fullBody: return "figure.cross.training"
        }
    }

    /// Steigerung für den Hinweis „Steigern?“: Beine und Gesäß an der Stange 5 kg, sonst 2,5 kg.
    var increment: Double {
        switch (equipment, muscle) {
        case (.barbell, .legs), (.barbell, .glutes), (.machine, .legs): return 5
        case (.dumbbell, _), (.kettlebell, _): return 2
        default: return 2.5
        }
    }
}

/// Grundübungen (eigene Auswahl und eigene Namen, ca. 60).
enum LiftLibrary {
    private static func lift(_ id: String, _ muscle: Muscle, _ equipment: Equipment, _ measure: Measure = .weightReps, _ technique: Exercise? = nil) -> Lift {
        Lift(id: id, name: T("lift.\(id)"), muscle: muscle, equipment: equipment, measure: measure, technique: technique)
    }

    static let all: [Lift] = [
        lift("bench_press", .chest, .barbell),
        lift("incline_bench_press", .chest, .barbell),
        lift("db_bench_press", .chest, .dumbbell),
        lift("incline_db_press", .chest, .dumbbell),
        lift("db_fly", .chest, .dumbbell),
        lift("cable_crossover", .chest, .cable),
        lift("chest_press_machine", .chest, .machine),
        lift("push_up", .chest, .bodyweight, .reps, .pushup),
        lift("dip", .chest, .bodyweight, .reps),
        lift("deadlift", .back, .barbell, .weightReps, .deadlift),
        lift("barbell_row", .back, .barbell),
        lift("db_row", .back, .dumbbell),
        lift("pull_up", .back, .bodyweight, .reps),
        lift("chin_up", .back, .bodyweight, .reps),
        lift("lat_pulldown", .back, .cable),
        lift("seated_cable_row", .back, .cable),
        lift("t_bar_row", .back, .barbell),
        lift("shrug", .back, .dumbbell),
        lift("back_extension", .back, .bodyweight, .reps),
        lift("overhead_press", .shoulders, .barbell, .weightReps, .overheadPress),
        lift("db_shoulder_press", .shoulders, .dumbbell, .weightReps, .overheadPress),
        lift("arnold_press", .shoulders, .dumbbell),
        lift("lateral_raise", .shoulders, .dumbbell),
        lift("rear_delt_fly", .shoulders, .dumbbell),
        lift("face_pull", .shoulders, .cable),
        lift("upright_row", .shoulders, .barbell),
        lift("barbell_curl", .arms, .barbell),
        lift("db_curl", .arms, .dumbbell),
        lift("hammer_curl", .arms, .dumbbell),
        lift("preacher_curl", .arms, .machine),
        lift("cable_curl", .arms, .cable),
        lift("triceps_pushdown", .arms, .cable),
        lift("skull_crusher", .arms, .barbell),
        lift("overhead_triceps_ext", .arms, .dumbbell),
        lift("close_grip_bench", .arms, .barbell),
        lift("squat", .legs, .barbell, .weightReps, .squat),
        lift("front_squat", .legs, .barbell),
        lift("goblet_squat", .legs, .dumbbell, .weightReps, .squat),
        lift("bodyweight_squat", .legs, .bodyweight, .reps, .squat),
        lift("leg_press", .legs, .machine),
        lift("hack_squat", .legs, .machine),
        lift("lunge", .legs, .dumbbell, .weightReps, .lunge),
        lift("bulgarian_split_squat", .legs, .dumbbell),
        lift("step_up", .legs, .dumbbell),
        lift("leg_extension", .legs, .machine),
        lift("leg_curl", .legs, .machine),
        lift("romanian_deadlift", .glutes, .barbell),
        lift("sumo_deadlift", .glutes, .barbell),
        lift("hip_thrust", .glutes, .barbell),
        lift("glute_bridge", .glutes, .bodyweight, .reps),
        lift("good_morning", .glutes, .barbell),
        lift("kettlebell_swing", .glutes, .kettlebell),
        lift("calf_raise", .calves, .machine),
        lift("seated_calf_raise", .calves, .machine),
        lift("plank", .core, .bodyweight, .time, .plank),
        lift("side_plank", .core, .bodyweight, .time),
        lift("crunch", .core, .bodyweight, .reps),
        lift("hanging_leg_raise", .core, .bodyweight, .reps),
        lift("cable_crunch", .core, .cable),
        lift("russian_twist", .core, .bodyweight, .reps),
        lift("ab_wheel", .core, .bodyweight, .reps),
        lift("farmers_walk", .fullBody, .dumbbell, .time),
        lift("burpee", .fullBody, .bodyweight, .reps),
        lift("power_clean", .fullBody, .barbell)
    ]

    private static let byID: [String: Lift] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    /// Übung zu einer Kennung; eigene Übungen kommen aus `custom`. Unbekannte Kennungen (z. B. gelöschte eigene Übung)
    /// werden als „Übung“ angezeigt, damit alte Trainings lesbar bleiben.
    static func lift(_ id: String, custom: [CustomLift] = []) -> Lift {
        if let lift = byID[id] { return lift }
        if let own = custom.first(where: { $0.liftID == id }) { return own.lift }
        return Lift(id: id, name: T("lift.unknown"), muscle: .fullBody, equipment: .bodyweight, measure: .weightReps, technique: nil)
    }

    static func allLifts(custom: [CustomLift]) -> [Lift] {
        (custom.map(\.lift) + all).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
