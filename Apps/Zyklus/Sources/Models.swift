import Foundation
import SwiftData

/// Ein Tag im Tagebuch: Blutung, Symptome, Kinderwunsch-Werte, Notiz. Gespeichert nur auf dem iPhone (SwiftData).
/// Ein Eintrag je Kalendertag (`day` ist immer Mitternacht).
@Model
final class DayLog {
    var day: Date = Date()
    /// Periodentag (zählt für Vorausschau und Kalender).
    var isPeriod: Bool = false
    /// Stärke der Blutung (`Flow.rawValue`), leer = keine Angabe.
    var flowRaw: String = ""
    /// Gewählte Merkmale als Komma-Liste der `Symptom`-Kennungen.
    var symptomsRaw: String = ""
    /// Basaltemperatur in °C.
    var temperature: Double?
    var note: String = ""

    init(day: Date, isPeriod: Bool = false, flow: Flow? = nil, symptoms: Set<Symptom> = [], temperature: Double? = nil, note: String = "") {
        self.day = CycleMath.day(day)
        self.isPeriod = isPeriod
        self.flowRaw = flow?.rawValue ?? ""
        self.symptomsRaw = Symptom.encode(symptoms)
        self.temperature = temperature
        self.note = note
    }

    var flow: Flow? {
        get { Flow(rawValue: flowRaw) }
        set { flowRaw = newValue?.rawValue ?? "" }
    }

    var symptoms: Set<Symptom> {
        get { Symptom.decode(symptomsRaw) }
        set { symptomsRaw = Symptom.encode(newValue) }
    }

    var value: DayValue {
        DayValue(day: day, isPeriod: isPeriod, flow: flow, symptoms: symptoms, temperature: temperature, note: note)
    }

    var isEmpty: Bool { !isPeriod && flowRaw.isEmpty && symptomsRaw.isEmpty && temperature == nil && note.isEmpty }
}

/// Reine Werte eines Tages (für Rechnungen, Bericht und Tests ohne Datenbank).
struct DayValue: Equatable, Sendable {
    var day: Date
    var isPeriod: Bool = false
    var flow: Flow? = nil
    var symptoms: Set<Symptom> = []
    var temperature: Double? = nil
    var note: String = ""
}

/// Stärke der Blutung.
enum Flow: String, CaseIterable, Identifiable, Sendable {
    case spotting, light, medium, heavy
    var id: String { rawValue }
    var title: String { T("flow.\(rawValue)") }
    /// Schmierblutung zählt nicht als Periodentag.
    var countsAsPeriod: Bool { self != .spotting }
}

/// Gruppen im Eintragen-Blatt (Reihenfolge wie im Soll).
enum SymptomGroup: String, CaseIterable, Identifiable, Sendable {
    case mood, body, discharge, sleep, digestion, sex, fertility, pill
    var id: String { rawValue }
    var title: String { T("group.\(rawValue)") }
    /// Kinderwunsch-Gruppe nur im Ziel Kinderwunsch oben, sonst am Ende.
    var symptoms: [Symptom] { Symptom.allCases.filter { $0.group == self } }
    /// Nur ein Merkmal je Gruppe (z. B. eine Art Ausfluss, ein LH-Ergebnis).
    var isExclusive: Bool { self == .discharge }
}

/// Merkmale (ca. 40 in 8 Gruppen). Eigene Auswahl und eigene Namen.
enum Symptom: String, CaseIterable, Identifiable, Sendable {
    // Stimmung
    case calm, happy, irritable, sad, anxious, moodSwings, energetic
    // Körper & Schmerzen
    case cramps, headache, backPain, tenderBreasts, acne, bloating, nausea, cravings
    // Ausfluss
    case dischargeNone, sticky, creamy, watery, eggWhite
    // Schlaf & Energie
    case sleptWell, sleptBadly, tired, insomnia
    // Verdauung
    case constipation, diarrhea, appetiteMore, appetiteLess
    // Sex & Lust
    case sexProtected, sexUnprotected, libidoHigh, libidoLow
    // Kinderwunsch
    case lhPositive, lhNegative, testPositive, testNegative
    // Pille
    case pillTaken, pillMissed

    var id: String { rawValue }
    var title: String { T("sym.\(rawValue)") }

    var group: SymptomGroup {
        switch self {
        case .calm, .happy, .irritable, .sad, .anxious, .moodSwings, .energetic: return .mood
        case .cramps, .headache, .backPain, .tenderBreasts, .acne, .bloating, .nausea, .cravings: return .body
        case .dischargeNone, .sticky, .creamy, .watery, .eggWhite: return .discharge
        case .sleptWell, .sleptBadly, .tired, .insomnia: return .sleep
        case .constipation, .diarrhea, .appetiteMore, .appetiteLess: return .digestion
        case .sexProtected, .sexUnprotected, .libidoHigh, .libidoLow: return .sex
        case .lhPositive, .lhNegative, .testPositive, .testNegative: return .fertility
        case .pillTaken, .pillMissed: return .pill
        }
    }

    /// Paare, die sich ausschließen (nur eines davon gilt).
    var opposite: Symptom? {
        switch self {
        case .lhPositive: return .lhNegative
        case .lhNegative: return .lhPositive
        case .testPositive: return .testNegative
        case .testNegative: return .testPositive
        case .pillTaken: return .pillMissed
        case .pillMissed: return .pillTaken
        case .sleptWell: return .sleptBadly
        case .sleptBadly: return .sleptWell
        case .libidoHigh: return .libidoLow
        case .libidoLow: return .libidoHigh
        case .appetiteMore: return .appetiteLess
        case .appetiteLess: return .appetiteMore
        default: return nil
        }
    }

    static func encode(_ set: Set<Symptom>) -> String {
        allCases.filter(set.contains).map(\.rawValue).joined(separator: ",")
    }

    static func decode(_ raw: String) -> Set<Symptom> {
        Set(raw.split(separator: ",").compactMap { Symptom(rawValue: String($0)) })
    }

    /// Merkmal an- oder abwählen; Gegenstück und (bei ausschließenden Gruppen) Geschwister fallen weg.
    static func toggle(_ s: Symptom, in set: Set<Symptom>) -> Set<Symptom> {
        var result = set
        if result.contains(s) {
            result.remove(s)
            return result
        }
        if s.group.isExclusive { result = result.filter { $0.group != s.group } }
        if let o = s.opposite { result.remove(o) }
        result.insert(s)
        return result
    }
}

/// Persönliche Grundwerte (Fragebogen und „Ich“), lokal in UserDefaults.
struct CycleSettings: Equatable, Codable, Sendable {
    enum Goal: String, Codable, Sendable, CaseIterable { case track, conceive }

    var goal: Goal = .track
    var usualCycle: Int = 28
    var usualPeriod: Int = 5
    /// Fruchtbare Tage anzeigen (immer „geschätzt“; Schalter `FertileWindow.enabled`).
    var showFertile: Bool = true
    /// Vorausschau pausiert (nach positivem Schwangerschaftstest).
    var paused: Bool = false

    private static let key = "cycleSettings"

    static func load(_ defaults: UserDefaults = .standard) -> CycleSettings {
        guard let data = defaults.data(forKey: key), let s = try? JSONDecoder().decode(CycleSettings.self, from: data) else { return CycleSettings() }
        return s
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }
}

/// Fruchtbare Tage: vor der Veröffentlichung nur mit dem Ja des Inhabers (SOLL.md Nr. 12). Bis dahin an (Empfehlung).
enum FertileWindow {
    static let enabled = true
}
