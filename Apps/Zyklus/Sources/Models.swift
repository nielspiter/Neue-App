import Foundation
import SwiftData

/// Ein Tag im Tagebuch: Blutung, Symptome, Kinderwunsch-Werte, Notiz. Gespeichert nur auf dem iPhone (SwiftData).
/// Ein Eintrag je Kalendertag (`day` ist immer Mitternacht).
@Model
final class DayLog {
    var day: Date = Date()
    /// Derselbe Tag als Zahl (20261224). Mitternacht verschiebt sich mit der Zeitzone, diese Zahl nicht: Nach einer
    /// Reise stellt `Diary.realign` daraus `day` wieder richtig. 0 = Eintrag aus einer älteren Fassung.
    var dayKey: Int = 0
    /// Periodentag (zählt für Vorausschau und Kalender).
    var isPeriod: Bool = false
    /// Stärke der Blutung (`Flow.rawValue`), leer = keine Angabe.
    var flowRaw: String = ""
    /// Gewählte Merkmale als Komma-Liste der `Symptom`-Kennungen.
    var symptomsRaw: String = ""
    /// Basaltemperatur in °C.
    var temperature: Double?
    var note: String = ""
    /// Fragen, die ausdrücklich mit „nein“ beantwortet wurden (Komma-Liste der `EntryQuestion`-Kennungen, z. B. „flow,mood“).
    /// Leer bzw. nil = nicht erfasst. Neu ab Fassung Leitbild; optional, damit vorhandene Daten ohne Umbau weiterlaufen
    /// (SwiftData ergänzt eine optionale Spalte selbst, alte Einträge lesen nil = „nicht erfasst“).
    var declinedRaw: String?

    init(day: Date, isPeriod: Bool = false, flow: Flow? = nil, symptoms: Set<Symptom> = [], temperature: Double? = nil, note: String = "",
         declined: Set<EntryQuestion> = []) {
        self.day = CycleMath.day(day)
        self.dayKey = CycleMath.key(day)
        self.isPeriod = isPeriod
        self.flowRaw = flow?.rawValue ?? ""
        self.symptomsRaw = Symptom.encode(symptoms)
        self.temperature = temperature
        self.note = note
        self.declinedRaw = declined.isEmpty ? nil : EntryQuestion.encode(declined)
    }

    var flow: Flow? {
        get { Flow(rawValue: flowRaw) }
        set { flowRaw = newValue?.rawValue ?? "" }
    }

    var symptoms: Set<Symptom> {
        get { Symptom.decode(symptomsRaw) }
        set { symptomsRaw = Symptom.encode(newValue) }
    }

    /// Ausdrücklich verneinte Fragen („nein“). Nicht enthalten und ohne Merkmal = nicht erfasst.
    var declined: Set<EntryQuestion> {
        get { EntryQuestion.decode(declinedRaw ?? "") }
        set { declinedRaw = newValue.isEmpty ? nil : EntryQuestion.encode(newValue) }
    }

    var value: DayValue {
        DayValue(day: day, isPeriod: isPeriod, flow: flow, symptoms: symptoms, temperature: temperature, note: note, declined: declined)
    }

    var isEmpty: Bool {
        !isPeriod && flowRaw.isEmpty && symptomsRaw.isEmpty && temperature == nil && note.isEmpty && (declinedRaw ?? "").isEmpty
    }
}

/// Reine Werte eines Tages (für Rechnungen, Bericht und Tests ohne Datenbank).
struct DayValue: Equatable, Sendable {
    var day: Date
    var isPeriod: Bool = false
    var flow: Flow? = nil
    var symptoms: Set<Symptom> = []
    var temperature: Double? = nil
    var note: String = ""
    var declined: Set<EntryQuestion> = []
    /// Nur in der Sicherung: An diesem Tag endete die Periode, so hat es die Person gesagt.
    var end: PeriodEnd? = nil

    /// Ausdrücklich keine Periode: „keine Blutung“ oder Schmierblutung.
    var isNoBleeding: Bool { declined.contains(.flow) || flow == .spotting }

    /// Antwort auf eine Frage: nicht erfasst, nein oder ja (dreiwertig, „nicht erfasst“ ist kein „nein“).
    func answer(_ q: EntryQuestion) -> EntryAnswer {
        EntryAnswer.of(q, flow: flow, symptoms: symptoms, declined: declined)
    }
}

/// Was über das Ende einer beendeten Periode bekannt ist.
enum PeriodEnd: String, Codable, Sendable {
    /// Die Person hat den letzten Tag genannt.
    case known
    /// Vorbei, aber der letzte Tag ist nicht bekannt.
    case unknown
    /// Vermerk aus einer älteren Fassung, nicht sicher.
    case old
}

/// Dreiwertige Antwort je Frage im Eintragen-Blatt.
enum EntryAnswer: Equatable, Sendable {
    case notRecorded, no, yes

    /// Ja, wenn etwas angekreuzt ist (außer dem eigenen „nein“-Merkmal einer Gruppe, z. B. „kein Ausfluss“);
    /// nein, wenn ausdrücklich verneint; sonst nicht erfasst.
    static func of(_ q: EntryQuestion, flow: Flow?, symptoms: Set<Symptom>, declined: Set<EntryQuestion>) -> EntryAnswer {
        switch q {
        case .flow:
            if flow != nil { return .yes }
        case .group(let g):
            if let none = g.noneSymptom, symptoms.contains(none) { return .no }
            if symptoms.contains(where: { $0.group == g && $0 != g.noneSymptom }) { return .yes }
        }
        return declined.contains(q) ? .no : .notRecorded
    }
}

/// Eine Frage im Eintragen-Blatt: Blutung oder eine Merkmal-Gruppe.
enum EntryQuestion: Hashable, Sendable {
    case flow
    case group(SymptomGroup)

    var key: String {
        switch self {
        case .flow: return "flow"
        case .group(let g): return g.rawValue
        }
    }

    init?(key: String) {
        if key == "flow" { self = .flow; return }
        guard let g = SymptomGroup(rawValue: key) else { return nil }
        self = .group(g)
    }

    static func encode(_ set: Set<EntryQuestion>) -> String {
        let order = [EntryQuestion.flow] + SymptomGroup.allCases.map { EntryQuestion.group($0) }
        return order.filter(set.contains).map(\.key).joined(separator: ",")
    }

    static func decode(_ raw: String) -> Set<EntryQuestion> {
        Set(raw.split(separator: ",").compactMap { EntryQuestion(key: String($0)) })
    }

    /// „nein“ setzen bzw. wieder aufheben. Setzen löscht die Angaben dieser Frage (Blutung bzw. Merkmale der Gruppe).
    static func toggleNo(_ q: EntryQuestion, flow: inout Flow?, symptoms: inout Set<Symptom>, declined: inout Set<EntryQuestion>) {
        if declined.contains(q) {
            declined.remove(q)
            return
        }
        declined.insert(q)
        switch q {
        case .flow: flow = nil
        case .group(let g): symptoms = symptoms.filter { $0.group != g }
        }
    }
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
    /// Reihenfolge im Eintragen-Blatt. Körper: häufigste Beschwerden rund um die Periode zuerst (Blindtest
    /// v14: gleichförmige Liste ohne Gewichtung). Eine Häufigkeitslogik aus den eigenen Einträgen gibt es nicht; die
    /// Reihenfolge ist fest, damit Felder nicht unter dem Finger wandern.
    var symptoms: [Symptom] {
        let members = Symptom.allCases.filter { $0.group == self }
        guard self == .body else { return members }
        return Self.bodyCommonFirst.filter { members.contains($0) } + members.filter { !Self.bodyCommonFirst.contains($0) }
    }
    static let bodyCommonFirst: [Symptom] = [.cramps, .bloating, .headache, .backPain, .tenderBreasts, .cravings, .acne, .nausea]
    /// Nur ein Merkmal je Gruppe (z. B. eine Art Ausfluss, ein LH-Ergebnis).
    var isExclusive: Bool { self == .discharge }
    /// Beschwerden und Befinden. Ausfluss, Sex, Tests und Pille sind keine.
    static let complaints: Set<SymptomGroup> = [.mood, .body, .sleep, .digestion]
    /// Eigenes „nein“-Merkmal der Gruppe (Ausfluss: „kein Ausfluss“); sonst gibt es den Knopf „nichts davon“.
    var noneSymptom: Symptom? { self == .discharge ? .dischargeNone : nil }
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
    /// Titel außerhalb des Eintragen-Blatts, wo keine Gruppenüberschrift steht: Ausfluss mit Etikett
    /// („Ausfluss: wie Eiweiß“ statt nur „wie Eiweiß“, Blindtest v7). „kein Ausfluss“ ist schon eindeutig.
    var standaloneTitle: String {
        if self == .moodSwings { return T("sym.moodSwings.long") }
        return group == .discharge && self != .dischargeNone ? T("sym.discharge.labeled", title) : title
    }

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

    /// Zählt in Mustern, im Verlauf und im Bericht. Pille, Sex, Tests und Ausfluss nie; „gut geschlafen“ ist keine Beschwerde.
    var isPattern: Bool { SymptomGroup.complaints.contains(group) && self != .sleptWell }

    /// Wohlbefinden, keine Beschwerde: steht im Bericht für sich.
    var isWellbeing: Bool { [.calm, .happy, .energetic].contains(self) }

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
    /// Abstände, von denen die Person gesagt hat, dass sie stimmen (`CycleMath.pairKey`). Optional, damit Einstellungen aus
    /// älteren Fassungen weiter gelesen werden.
    var confirmedCycles: [String]?

    static let key = "cycleSettings"
    /// Unlesbar gewordene Angaben bleiben hier liegen, statt beim nächsten Speichern überschrieben zu werden.
    static let damagedKey = "cycleSettings.damaged"

    static func load(_ defaults: UserDefaults = .standard) -> CycleSettings {
        guard let data = defaults.data(forKey: key) else { return CycleSettings() }
        if let s = try? JSONDecoder().decode(CycleSettings.self, from: data) { return s }
        defaults.set(data, forKey: damagedKey)
        return CycleSettings()
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }
}

/// Fruchtbare Tage: vor der Veröffentlichung nur mit dem Ja des Inhabers (SOLL.md Nr. 12). Bis dahin an (Empfehlung).
enum FertileWindow {
    static let enabled = true
    /// So lange nach der letzten eingetragenen Pille gilt: Pille wird genommen.
    static let pillDays = 35

    /// Mit Pille zeigt die App keine fruchtbaren Tage: Hormonelle Verhütung verändert den Zyklus, die Rechnung nach dem
    /// Kalender passt dann nicht.
    static func hiddenByPill(plan: ReminderPlan, lastPill: Date?, today: Date) -> Bool {
        if plan.pill { return true }
        guard let lastPill else { return false }
        return CycleMath.days(from: lastPill, to: today) <= pillDays
    }

    static func isShown(_ settings: CycleSettings, plan: ReminderPlan, lastPill: Date?, today: Date) -> Bool {
        enabled && settings.showFertile && !settings.paused && !hiddenByPill(plan: plan, lastPill: lastPill, today: today)
    }
}
