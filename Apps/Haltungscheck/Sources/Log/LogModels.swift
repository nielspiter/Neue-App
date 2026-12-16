import Foundation
import SwiftData

/// Art eines Satzes (Tipp auf die Satz-Nummer).
enum SetKind: String, Codable, CaseIterable {
    case warmup, normal, drop, failure

    var title: String { T("set.kind.\(rawValue)") }
    /// Kurzzeichen in der Satz-Spalte; normale Sätze zeigen ihre Nummer.
    var short: String? {
        switch self {
        case .warmup: return T("set.kind.warmup.short")
        case .drop: return T("set.kind.drop.short")
        case .failure: return T("set.kind.failure.short")
        case .normal: return nil
        }
    }
    /// Zählt für Steigern-Hinweis und Rekorde (Aufwärmsätze nicht).
    var isWorking: Bool { self != .warmup }
}

/// Ein Satz: Gewicht in kg, Wiederholungen (bei Halte-Übungen Sekunden), erledigt-Haken.
struct LoggedSet: Codable, Equatable, Identifiable {
    var id = UUID()
    var kind: SetKind = .normal
    var kg: Double?
    var reps: Int?
    var done = false
    /// Anstrengung (RPE 6–10 in halben Schritten), nur wenn in den Einstellungen eingeschaltet; ältere Daten haben `nil`.
    var rpe: Double?

    var volume: Double { done ? (kg ?? 0) * Double(reps ?? 0) : 0 }
}

/// Anstrengung je Satz (RPE, Soll 6b): einschaltbar, Standard aus. 10 = keine Wiederholung mehr möglich.
enum RPE {
    static let storageKey = "setfolio.rpe"
    /// Auswahl unter „Satz erledigt“ und in der Satz-Tabelle.
    static let choices: [Double] = [6, 7, 7.5, 8, 8.5, 9, 9.5, 10]
    /// Bis zu diesem Wert gilt ein Satz als „noch Luft“ (für den Steigern-Hinweis).
    static let easyLimit: Double = 8

    /// Eingeschaltet in den Einstellungen (lokal in UserDefaults).
    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    /// Zahl ohne überflüssige Nachkommastelle: „8“, „7,5“.
    static func number(_ value: Double) -> String { LogMath.kg(value) }

    /// „RPE 8“.
    static func label(_ value: Double) -> String { T("rpe.value", number(value)) }
}

/// Eine Übung im Training mit ihren Sätzen.
struct LoggedExercise: Codable, Equatable, Identifiable {
    var id = UUID()
    var liftID: String
    var sets: [LoggedSet]
    var note: String = ""
    /// Ziel-Wiederholungen aus der Routine (für den Steigern-Hinweis), sonst `nil`.
    var targetReps: Int?
    /// Supersatz: mit der nächsten Übung verbunden (`nil` bei älteren Daten = nicht verbunden).
    var linkedNext: Bool?
    /// Eigene Pause nach einem Satz dieser Übung in Sekunden (`nil` = Standard-Pause; bei älteren Daten fehlt das Feld).
    var restSeconds: Int?
    /// Pause wurde im laufenden Training geändert (wird beim Speichern in die Routine übernommen), sonst `nil`.
    var restChanged: Bool?

    var doneSets: [LoggedSet] { sets.filter(\.done) }
    var volume: Double { sets.reduce(0) { $0 + $1.volume } }
}

/// Gespeichertes Training. Die Übungen liegen als JSON in `entriesData` (eine Tabelle, einfach zu sichern und zu exportieren).
@Model
final class Workout {
    var id: UUID = UUID()
    var start: Date = Date()
    var end: Date = Date()
    var title: String = ""
    var note: String = ""
    /// Gefühl 1 (schwer) bis 5 (sehr gut), 0 = nicht angegeben.
    var feeling: Int = 0
    var routineID: UUID?
    var entriesData: Data = Data()

    init(start: Date, end: Date, title: String, note: String = "", feeling: Int = 0, routineID: UUID? = nil, entries: [LoggedExercise]) {
        self.start = start
        self.end = end
        self.title = title
        self.note = note
        self.feeling = feeling
        self.routineID = routineID
        self.entriesData = (try? JSONEncoder().encode(entries)) ?? Data()
    }

    var entries: [LoggedExercise] {
        get { (try? JSONDecoder().decode([LoggedExercise].self, from: entriesData)) ?? [] }
        set { entriesData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var duration: TimeInterval { max(0, end.timeIntervalSince(start)) }
    var volume: Double { entries.reduce(0) { $0 + $1.volume } }
    var doneSetCount: Int { entries.reduce(0) { $0 + $1.doneSets.count } }
}

/// Eine Übung in einer Routine: Zahl der Sätze, Ziel-Wiederholungen, optional Startgewicht.
struct RoutineItem: Codable, Equatable, Identifiable {
    var id = UUID()
    var liftID: String
    var sets: Int = 3
    var reps: Int = 10
    var kg: Double?
    /// Eigene Pause nach einem Satz in Sekunden (`nil` = Standard-Pause). Optional, damit ältere Routinen lesbar bleiben.
    var restSeconds: Int?
}

/// Eigene Routine (Vorlage für ein Training), optional in einem Ordner.
@Model
final class Routine {
    var id: UUID = UUID()
    var name: String = ""
    var folder: String = ""
    var created: Date = Date()
    var itemsData: Data = Data()

    init(name: String, folder: String = "", items: [RoutineItem]) {
        self.name = name
        self.folder = folder
        self.itemsData = (try? JSONEncoder().encode(items)) ?? Data()
    }

    var items: [RoutineItem] {
        get { (try? JSONDecoder().decode([RoutineItem].self, from: itemsData)) ?? [] }
        set { itemsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }
}

/// Eigene Übung des Nutzers.
@Model
final class CustomLift {
    var liftID: String = ""
    var name: String = ""
    var muscleRaw: String = MuscleGroup.fullBody.rawValue
    var equipmentRaw: String = Equipment.bodyweight.rawValue
    var measureRaw: String = Measure.weightReps.rawValue
    var created: Date = Date()

    init(name: String, muscle: MuscleGroup, equipment: Equipment, measure: Measure) {
        self.liftID = "custom.\(UUID().uuidString)"
        self.name = name
        self.muscleRaw = muscle.rawValue
        self.equipmentRaw = equipment.rawValue
        self.measureRaw = measure.rawValue
    }

    var lift: Lift {
        Lift(id: liftID, name: name, muscle: MuscleGroup(rawValue: muscleRaw) ?? .fullBody,
             equipment: Equipment(rawValue: equipmentRaw) ?? .bodyweight,
             measure: Measure(rawValue: measureRaw) ?? .weightReps, technique: nil)
    }
}

/// Körpermaß (Gewicht), nur auf dem iPhone.
@Model
final class BodyMeasure {
    var date: Date = Date()
    var weightKg: Double = 0

    init(date: Date = .now, weightKg: Double) {
        self.date = date
        self.weightKg = weightKg
    }
}

/// Fertige Einsteiger-Pläne (eigene Auswahl und Texte).
struct StarterPlan: Identifiable {
    let id: String
    let items: [RoutineItem]
    var title: String { T("starter.\(id)") }
    var detail: String { T("starter.\(id).d") }

    private static func item(_ lift: String, _ sets: Int, _ reps: Int) -> RoutineItem {
        RoutineItem(liftID: lift, sets: sets, reps: reps)
    }

    static let all: [StarterPlan] = [
        StarterPlan(id: "full_a", items: [item("squat", 3, 8), item("bench_press", 3, 8), item("barbell_row", 3, 8), item("plank", 3, 30)]),
        StarterPlan(id: "full_b", items: [item("deadlift", 3, 5), item("overhead_press", 3, 8), item("lat_pulldown", 3, 10), item("lunge", 3, 10)]),
        StarterPlan(id: "home", items: [item("push_up", 3, 10), item("lunge", 3, 10), item("back_extension", 3, 12), item("plank", 3, 30)]),
        StarterPlan(id: "upper", items: [item("db_bench_press", 3, 10), item("db_row", 3, 10), item("db_shoulder_press", 3, 10), item("db_curl", 2, 12), item("triceps_pushdown", 2, 12)]),
        StarterPlan(id: "lower", items: [item("goblet_squat", 3, 10), item("romanian_deadlift", 3, 10), item("leg_press", 3, 12), item("standing_calf_raise", 3, 15)]),
        StarterPlan(id: "machines", items: [item("leg_press", 3, 12), item("machine_chest_press", 3, 12), item("lat_pulldown", 3, 12), item("seated_cable_row", 3, 12), item("leg_curl", 3, 12)])
    ]
}
