import Foundation
import SwiftData

// Paket P4 (Restliste Nr. 19 und 20): Bewegung eintragen und Trainings aus Apple Health übernehmen.
//
// Regeln (Entscheidung des Inhabers offen für Nr. 21, daher bewusst so gebaut):
// - Bewegung ändert das Tagesziel NIE. Die kcal sind nur ein Richtwert zur Information, kein „verdientes Essen“.
// - Im Schutzfall (`GateState.protection`) gibt es keinen Bereich „Bewegung“: kein Eintragen, keine Liste, kein Druck.
//   Gespeicherte Einträge bleiben erhalten und erscheinen erst nach dem Schutzende wieder.
// - In der zahlenarmen Ansicht stehen Art und Minuten, aber keine kcal.
// - Alles bleibt in SwiftData auf diesem iPhone; nichts geht an Vermittler oder KI.

/// Eine Bewegung an einem Tag (selbst eingetragen oder aus Apple Health). Alle Felder mit Grundwert, damit ein
/// späteres Update den Speicher öffnen kann.
@Model
final class ExerciseEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    /// `ExerciseKind` als Text, damit ein unbekannter Wert den Eintrag nicht unlesbar macht.
    var kind: String = "other"
    var minutes: Double = 0
    /// `ExerciseIntensity` als Text.
    var intensity: String = "moderate"
    /// Geschätzte kcal (MET-Rechnung, `ExerciseMET`) oder der Wert aus Apple Health. Nur Information.
    var kcal: Double = 0
    /// Herkunft: leer = selbst eingetragen, „health“ = aus Apple Health übernommen.
    var source: String = ""
    /// Kennung des Trainings in Apple Health (gegen doppelte Übernahme); leer bei eigenen Einträgen.
    var healthID: String = ""

    init(date: Date = .now, kind: ExerciseKind, minutes: Double, intensity: ExerciseIntensity, kcal: Double,
         source: String = "", healthID: String = "") {
        self.date = date
        self.kind = kind.rawValue
        self.minutes = minutes
        self.intensity = intensity.rawValue
        self.kcal = kcal
        self.source = source
        self.healthID = healthID
    }

    var kindValue: ExerciseKind { ExerciseKind(rawValue: kind) ?? .other }
    var intensityValue: ExerciseIntensity { ExerciseIntensity(rawValue: intensity) ?? .moderate }
    var isFromHealth: Bool { source == ExerciseEntry.healthSource }

    static let healthSource = "health"
}

/// Art der Bewegung.
enum ExerciseKind: String, CaseIterable, Identifiable {
    case walking, running, cycling, swimming, strength, yoga, workout, other
    var id: String { rawValue }

    var title: String {
        switch self {
        case .walking: return T("p4.kind.walking")
        case .running: return T("p4.kind.running")
        case .cycling: return T("p4.kind.cycling")
        case .swimming: return T("p4.kind.swimming")
        case .strength: return T("p4.kind.strength")
        case .yoga: return T("p4.kind.yoga")
        case .workout: return T("p4.kind.workout")
        case .other: return T("p4.kind.other")
        }
    }

    var symbol: String {
        switch self {
        case .walking: return "figure.walk"
        case .running: return "figure.run"
        case .cycling: return "figure.outdoor.cycle"
        case .swimming: return "figure.pool.swim"
        case .strength: return "dumbbell"
        case .yoga: return "figure.yoga"
        case .workout: return "figure.mixed.cardio"
        case .other: return "figure.walk.motion"
        }
    }
}

/// Stärke der Bewegung.
enum ExerciseIntensity: String, CaseIterable, Identifiable {
    case light, moderate, vigorous
    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: return T("p4.intensity.light")
        case .moderate: return T("p4.intensity.moderate")
        case .vigorous: return T("p4.intensity.vigorous")
        }
    }
}

/// Geschätzter Verbrauch über MET-Werte.
///
/// Quelle: Ainsworth BE, Haskell WL, Herrmann SD u. a. „2011 Compendium of Physical Activities: a second update of
/// codes and MET values“. Medicine & Science in Sports & Exercise 43(8):1575–1581 (2011). Die Werte unten sind dort
/// je Art und Stärke aufgeführt (z. B. Gehen 3,5; Laufen 6 mph 9,8; Radfahren 12–13,9 mph 8,0; Krafttraining
/// mehrere Übungen 3,5, kräftig 6,0; Hatha-Yoga 2,5). Gerechnet wird brutto: kcal = MET × kg × Stunden
/// (1 MET ≈ 1 kcal je kg und Stunde). Das ist ein Richtwert; der echte Verbrauch schwankt von Person zu Person.
enum ExerciseMET {
    /// Kurzer Quellenname für die Anzeige.
    static let sourceName = "Compendium of Physical Activities (Ainsworth u. a., 2011)"
    /// Länger als vier Stunden wird nicht gerechnet (Tippfehler wie 600 statt 60 Minuten).
    static let maxMinutes = 240.0
    /// Ohne bekanntes Gewicht wird mit diesem Wert gerechnet.
    static let fallbackKg = 70.0

    static func value(_ kind: ExerciseKind, _ intensity: ExerciseIntensity) -> Double {
        switch (kind, intensity) {
        // Gehen: langsam 2,8 (2,5–2,8 mph), zügig 3,5 (2,8–3,2 mph), sehr zügig 5,0 (4,0 mph).
        case (.walking, .light): return 2.8
        case (.walking, .moderate): return 3.5
        case (.walking, .vigorous): return 5.0
        // Laufen: 4 mph 6,0; 6 mph 9,8; 8 mph 11,8.
        case (.running, .light): return 6.0
        case (.running, .moderate): return 9.8
        case (.running, .vigorous): return 11.8
        // Radfahren: unter 10 mph Freizeit 4,0; 12–13,9 mph 8,0; 14–15,9 mph 10,0.
        case (.cycling, .light): return 4.0
        case (.cycling, .moderate): return 8.0
        case (.cycling, .vigorous): return 10.0
        // Schwimmen (Bahnen, Kraul): langsam 5,8; mittel 8,3; schnell 9,8.
        case (.swimming, .light): return 5.8
        case (.swimming, .moderate): return 8.3
        case (.swimming, .vigorous): return 9.8
        // Krafttraining: mehrere Übungen 3,5; Kniebeugen u. ä. 5,0; kräftig (Bodybuilding) 6,0.
        case (.strength, .light): return 3.5
        case (.strength, .moderate): return 5.0
        case (.strength, .vigorous): return 6.0
        // Dehnen 2,3; Hatha-Yoga 2,5; Power-Yoga 4,0.
        case (.yoga, .light): return 2.3
        case (.yoga, .moderate): return 2.5
        case (.yoga, .vigorous): return 4.0
        // Gymnastik und Zirkel: leicht 2,8; mittel 3,8; Zirkeltraining kräftig 8,0.
        case (.workout, .light): return 2.8
        case (.workout, .moderate): return 3.8
        case (.workout, .vigorous): return 8.0
        // Sonstiges: allgemeine Stufen leicht, mittel, kräftig (unter 3, 3 bis 6, ab 6 MET).
        case (.other, .light): return 2.5
        case (.other, .moderate): return 4.0
        case (.other, .vigorous): return 6.0
        }
    }

    /// Geschätzte kcal, auf 5 gerundet. 0 ohne Minuten.
    static func kcal(kind: ExerciseKind, intensity: ExerciseIntensity, minutes: Double, weightKg: Double) -> Double {
        guard minutes > 0, minutes.isFinite else { return 0 }
        let kg: Double = weightKg > 0 && weightKg.isFinite ? weightKg : fallbackKg
        let hours: Double = min(minutes, maxMinutes) / 60
        let raw: Double = value(kind, intensity) * kg * hours
        return (raw / 5).rounded() * 5
    }
}

/// Was die Bewegung zeigen darf. Reine Regeln ohne Ansicht.
enum ExerciseRules {
    /// Bewegung ändert das Tagesziel nie (Nr. 21 „zum Ziel dazurechnen“ ist nicht gebaut, Entscheidung offen).
    static let changesDailyTarget = false

    /// Bereich „Bewegung“ im Tagebuch: nie im Schutzfall (kein Druck, keine Ausgleichs-Bewegung).
    static func showsSection(_ state: GateState) -> Bool { !state.protection }

    /// kcal der Bewegung: nur mit Zahlen (nicht zahlenarm, nicht im Schutzfall).
    static func showsKcal(_ state: GateState) -> Bool { !state.protection && !state.numberFree }

    /// Trainings aus Apple Health übernehmen: nie im Schutzfall (die Wahl bleibt gespeichert).
    static func importsWorkouts(stored: Bool, protection: Bool) -> Bool { stored && !protection }

    /// Einträge eines Tages, nach Uhrzeit.
    static func entries(_ all: [ExerciseEntry], on day: Date, calendar: Calendar = .current) -> [ExerciseEntry] {
        all.filter { calendar.isDate($0.date, inSameDayAs: day) }.sorted { $0.date < $1.date }
    }

    /// Summen eines Tages (Minuten, kcal).
    static func totals(_ entries: [ExerciseEntry]) -> (minutes: Double, kcal: Double) {
        entries.reduce(into: (minutes: 0.0, kcal: 0.0)) { sum, entry in
            sum.minutes += entry.minutes
            sum.kcal += entry.kcal
        }
    }
}

/// Abbild für die Sicherung (`Backup.swift`): Feldnamen wie im Modell, alle optional.
struct ExerciseRecord: Codable {
    var id: UUID?
    var date: Date?
    var kind: String?
    var minutes: Double?
    var intensity: String?
    var kcal: Double?
    var source: String?
    var healthID: String?

    init() {}
    init(_ e: ExerciseEntry) {
        id = e.id; date = e.date; kind = e.kind; minutes = e.minutes; intensity = e.intensity
        kcal = e.kcal; source = e.source; healthID = e.healthID
    }

    func model() -> ExerciseEntry {
        let e = ExerciseEntry(date: date ?? Date(), kind: .other, minutes: minutes ?? 0, intensity: .moderate,
                              kcal: kcal ?? 0, source: source ?? "", healthID: healthID ?? "")
        // Text unverändert übernehmen, auch einen Wert, den erst eine spätere Fassung kennt.
        e.kind = kind ?? ExerciseKind.other.rawValue
        e.intensity = intensity ?? ExerciseIntensity.moderate.rawValue
        if let id { e.id = id }
        return e
    }
}
