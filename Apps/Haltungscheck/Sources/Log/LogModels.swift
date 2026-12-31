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
    /// Die Wiederholungen hat die App eingesetzt (angenommener Vorschlag, angehängter Satz), nicht die Person. Nur im laufenden
    /// Training; gespeicherte Sätze haben `nil`.
    var isSuggested: Bool?

    /// Offener Satz, in den die Person selbst Wiederholungen eingetragen hat.
    var isEnteredButOpen: Bool { !done && (reps ?? 0) > 0 && isSuggested != true }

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
    /// Gewicht der Stange in kg, wenn beim ersten Mal eine andere als die übliche gewählt wurde (`FirstSetView`), sonst `nil`.
    var barKg: Double?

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

extension RoutineItem {
    /// Startwerte einer neu gewählten Übung: 3 × 10, beim Halten 3 × 30 s, bei Ausdauer einmal 20 Minuten.
    static func fresh(_ lift: Lift) -> RoutineItem {
        if lift.countsMinutes { return RoutineItem(liftID: lift.id, sets: 1, reps: 20 * 60) }
        return RoutineItem(liftID: lift.id, sets: 3, reps: lift.measure == .time ? 30 : 10)
    }

    /// Übung in einer Routine tauschen: Platz und Pause bleiben, das Startgewicht fällt weg. Sätze und Ziel bleiben nur,
    /// wenn beide Übungen in derselben Art zählen; sonst würden aus 8 Wiederholungen 8 Sekunden.
    func swapped(from old: Lift, to new: Lift) -> RoutineItem {
        guard new.id != liftID else { return self }
        var item = old.countsLike(new) ? self : RoutineItem.fresh(new)
        item.id = id
        item.liftID = new.id
        item.kg = nil
        item.restSeconds = restSeconds
        return item
    }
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
    /// Gelöscht, aber noch im Verlauf gebraucht: steht nicht mehr zur Auswahl, der Name bleibt lesbar.
    var hidden: Bool = false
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

/// Körpermaß, nur auf dem iPhone: Körpergewicht oder (Soll 6b) Körperfett und Umfänge.
@Model
final class BodyMeasure {
    var date: Date = Date()
    /// Wert in der Grundeinheit der Art: kg (Körpergewicht), % (Körperfett), cm (Umfänge).
    /// Der Name stammt aus der ersten Fassung und bleibt, damit alte Daten ohne Umbau lesbar bleiben.
    var weightKg: Double = 0
    /// Art als Text (`BodyMeasureKind.rawValue`); `nil` = Körpergewicht. Neu und optional, damit alte Einträge gültig bleiben.
    var kind: String? = nil

    init(date: Date = .now, weightKg: Double) {
        self.date = date
        self.weightKg = weightKg
        self.kind = nil
    }

    init(date: Date = .now, kind: BodyMeasureKind, value: Double) {
        self.date = date
        self.weightKg = value
        self.kind = kind == .weight ? nil : kind.rawValue
    }

    /// Art des Eintrags; ohne Angabe Körpergewicht, eine unbekannte (spätere) Art `nil`.
    var measureKind: BodyMeasureKind? {
        guard let raw = kind else { return .weight }
        return BodyMeasureKind(rawValue: raw)
    }
}

/// Art eines Körpermaßes. Gespeichert wird in kg, % oder cm; gezeigt wird bei Einheit lb das Gewicht in lb und Umfänge in Zoll.
enum BodyMeasureKind: String, CaseIterable, Identifiable {
    case weight
    case bodyFat = "body_fat"
    case waist, chest, hips
    case upperArm = "upper_arm"
    case thigh

    var id: String { rawValue }
    /// 1 Zoll = 2,54 cm (internationale Definition).
    static let cmPerInch = 2.54

    var title: String {
        switch self {
        case .weight: return T("measure.kind.weight")
        case .bodyFat: return T("measure.kind.body_fat")
        case .waist: return T("measure.kind.waist")
        case .chest: return T("measure.kind.chest")
        case .hips: return T("measure.kind.hips")
        case .upperArm: return T("measure.kind.upper_arm")
        case .thigh: return T("measure.kind.thigh")
        }
    }

    /// Umfang in cm (bzw. Zoll).
    var isLength: Bool { self != .weight && self != .bodyFat }

    /// Gespeicherter Wert → Zahl in der Anzeige-Einheit. Zoll auf 0,01 genau, damit eingetippte Werte unverändert zurückkommen.
    func value(_ stored: Double, unit: WeightUnit) -> Double {
        switch self {
        case .weight: return unit.value(stored)
        case .bodyFat: return stored
        default: return unit == .lb ? Self.inches(fromCentimeters: stored) : stored
        }
    }

    /// Eingetippte Zahl in der Anzeige-Einheit → gespeicherter Wert (kg, %, cm).
    func stored(from typed: Double, unit: WeightUnit) -> Double {
        switch self {
        case .weight: return unit.kilograms(from: typed)
        case .bodyFat: return typed
        default: return unit == .lb ? Self.centimeters(fromInches: typed) : typed
        }
    }

    static func inches(fromCentimeters cm: Double) -> Double {
        (cm / cmPerInch * 100).rounded() / 100
    }

    static func centimeters(fromInches inches: Double) -> Double {
        inches * cmPerInch
    }

    /// Kürzel der Anzeige-Einheit: „kg“/„lb“, „%“, „cm“/„in“.
    func symbol(unit: WeightUnit) -> String {
        switch self {
        case .weight: return unit.symbol
        case .bodyFat: return "%"
        default: return unit == .lb ? T("measures.unit.in") : T("measures.unit.cm")
        }
    }

    /// Wert mit Einheit: „77,9 kg“, „18,5 %“, „84 cm“, „33,1 in“.
    func format(_ stored: Double, unit: WeightUnit) -> String {
        if self == .weight { return unit.format(stored) }
        let number = LogMath.kg((value(stored, unit: unit) * 10).rounded() / 10)
        switch self {
        case .bodyFat: return T("measures.value.percent", number)
        default: return unit == .lb ? T("measures.value.in", number) : T("measures.value.cm", number)
        }
    }

    /// Plausibler Bereich des gespeicherten Werts, um Tippfehler abzufangen.
    var plausible: ClosedRange<Double> {
        switch self {
        case .weight: return 20...400
        case .bodyFat: return 2...75
        case .waist, .chest, .hips: return 30...250
        case .upperArm: return 10...80
        case .thigh: return 20...120
        }
    }

    /// Eingabe prüfen und umrechnen; `nil` bei leerer, unlesbarer oder unplausibler Eingabe.
    func parse(_ typed: Double?, unit: WeightUnit) -> Double? {
        guard let typed else { return nil }
        let value = stored(from: typed, unit: unit)
        return plausible.contains(value) ? value : nil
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
        StarterPlan(id: "home", items: [item("air_squat", 3, 12), item("push_up", 3, 10), item("glute_bridge", 3, 12), item("plank", 3, 30)]),
        StarterPlan(id: "upper", items: [item("db_bench_press", 3, 10), item("db_row", 3, 10), item("db_shoulder_press", 3, 10), item("db_curl", 2, 12), item("overhead_triceps_ext", 2, 12)]),
        StarterPlan(id: "lower", items: [item("goblet_squat", 3, 10), item("romanian_deadlift", 3, 10), item("leg_press", 3, 12), item("standing_calf_raise", 3, 15)]),
        StarterPlan(id: "machines", items: [item("leg_press", 3, 12), item("machine_chest_press", 3, 12), item("lat_pulldown", 3, 12), item("seated_cable_row", 3, 12), item("leg_curl", 3, 12)])
    ]
}
