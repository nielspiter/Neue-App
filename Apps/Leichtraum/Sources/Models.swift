import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/declutter.ts).
struct DeclutterPlan: Codable, Equatable {
    var isSpace: Bool
    var photoProblem: String
    var space: SpaceFacts
    var zones: [Zone]
    var tasks: [PlanTask]
    var items: [PlanItem]
    var changes: [String]
    var storageTip: String
    var encouragement: String

    enum CodingKeys: String, CodingKey {
        case isSpace = "is_space", photoProblem = "photo_problem", space, zones, tasks, items, changes
        case storageTip = "storage_tip", encouragement
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isSpace = try c.decode(Bool.self, forKey: .isSpace)
        photoProblem = try c.decodeIfPresent(String.self, forKey: .photoProblem) ?? "none"
        space = try c.decode(SpaceFacts.self, forKey: .space)
        zones = try c.decodeIfPresent([Zone].self, forKey: .zones) ?? []
        tasks = try c.decodeIfPresent([PlanTask].self, forKey: .tasks) ?? []
        items = try c.decodeIfPresent([PlanItem].self, forKey: .items) ?? []
        changes = try c.decodeIfPresent([String].self, forKey: .changes) ?? []
        storageTip = try c.decodeIfPresent(String.self, forKey: .storageTip) ?? ""
        encouragement = try c.decodeIfPresent(String.self, forKey: .encouragement) ?? ""
    }

    /// Brauchbar heißt: ein Raum wurde erkannt und es gibt einen Plan oder (beim Nachher-Foto) Veränderungen.
    var isUsable: Bool { isSpace && (!tasks.isEmpty || !items.isEmpty || !changes.isEmpty) }
}

struct SpaceFacts: Codable, Equatable {
    var name: String
    var kind: String
    var summary: String
    /// Was das Foto nicht zeigen kann (geschlossene Schränke, Kisten). Leer, wenn nichts.
    var hiddenNote: String

    enum CodingKeys: String, CodingKey {
        case name, kind, summary, hiddenNote = "hidden_note"
    }

    init(name: String, kind: String, summary: String, hiddenNote: String = "") {
        self.name = name; self.kind = kind; self.summary = summary; self.hiddenNote = hiddenNote
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "other"
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        hiddenNote = try c.decodeIfPresent(String.self, forKey: .hiddenNote) ?? ""
    }
}

struct Zone: Codable, Equatable, Hashable {
    var name: String
    var note: String
}

/// Die vier Stapel beim Ausmisten. Entscheiden tut immer der Mensch.
enum Decision: String, Codable, CaseIterable, Identifiable {
    case keep, sell, donate, trash

    var id: String { rawValue }
    var title: String { T("decision.\(rawValue)") }

    var systemImage: String {
        switch self {
        case .keep: return "house.fill"
        case .sell: return "tag.fill"
        case .donate: return "heart.fill"
        case .trash: return "arrow.3.trianglepath"
        }
    }

    /// Beschriftung des Hakens "erledigt" je Stapel.
    var doneLabel: String { T("decision.\(rawValue).done") }
}

struct PlanItem: Codable, Equatable, Hashable, Identifiable {
    var name: String
    var zone: String
    /// Hat die KI es sicher erkannt?
    var sure: Bool
    /// Hilfsfrage, damit der Mensch selbst entscheidet.
    var question: String
    /// Vorschlag der KI (nur Hinweis).
    var suggestion: Decision
    var reason: String
    /// "Könnte sich lohnen, genauer ansehen" (ohne Geldbetrag).
    var worthALook: Bool
    /// Entscheidung des Menschen; `nil` = noch offen.
    var decision: Decision?
    /// Erledigt (weggebracht, verkauft, eingeräumt).
    var isDone: Bool = false

    var id: String { name + "|" + zone }

    enum CodingKeys: String, CodingKey {
        case name, zone, sure, question, suggestion, reason, worthALook = "worth_a_look", decision, isDone = "is_done"
    }

    init(name: String, zone: String, sure: Bool = true, question: String = "", suggestion: Decision = .keep,
         reason: String = "", worthALook: Bool = false, decision: Decision? = nil, isDone: Bool = false) {
        self.name = name; self.zone = zone; self.sure = sure; self.question = question; self.suggestion = suggestion
        self.reason = reason; self.worthALook = worthALook; self.decision = decision; self.isDone = isDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        sure = try c.decodeIfPresent(Bool.self, forKey: .sure) ?? true
        question = try c.decodeIfPresent(String.self, forKey: .question) ?? ""
        // Unbekannter Vorschlag: lieber "behalten" als etwas Falsches vorschlagen.
        suggestion = (try? c.decode(Decision.self, forKey: .suggestion)) ?? .keep
        reason = try c.decodeIfPresent(String.self, forKey: .reason) ?? ""
        worthALook = try c.decodeIfPresent(Bool.self, forKey: .worthALook) ?? false
        decision = try? c.decodeIfPresent(Decision.self, forKey: .decision)
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
    }
}

struct PlanTask: Codable, Equatable, Hashable, Identifiable {
    var title: String
    var zone: String
    var why: String
    var minutesMin: Int
    var minutesMax: Int
    var steps: [String]
    /// Nur in der App: erledigt.
    var isDone: Bool = false
    /// Nur in der App: selbst hinzugefügt.
    var isOwn: Bool = false

    var id: String { title + "|" + zone }

    enum CodingKeys: String, CodingKey {
        case title, zone, why, minutesMin = "minutes_min", minutesMax = "minutes_max", steps, isDone = "is_done", isOwn = "is_own"
    }

    init(title: String, zone: String, why: String = "", minutesMin: Int = 10, minutesMax: Int = 15, steps: [String] = [],
         isDone: Bool = false, isOwn: Bool = false) {
        self.title = title; self.zone = zone; self.why = why; self.steps = steps; self.isDone = isDone; self.isOwn = isOwn
        (self.minutesMin, self.minutesMax) = Tally.cleanRange(minutesMin, minutesMax)
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decode(String.self, forKey: .title)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        why = try c.decodeIfPresent(String.self, forKey: .why) ?? ""
        steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
        isOwn = try c.decodeIfPresent(Bool.self, forKey: .isOwn) ?? false
        (minutesMin, minutesMax) = Tally.cleanRange(
            try c.decodeIfPresent(Int.self, forKey: .minutesMin) ?? 10,
            try c.decodeIfPresent(Int.self, forKey: .minutesMax) ?? 15
        )
    }

    /// Länge des Uhr-Blocks: die obere Grenze der Spanne.
    var timerMinutes: Int { minutesMax }
}

/// Ein Raum (Zimmer, Schrank, Ecke). Liegt nur auf dem iPhone.
@Model
final class Space {
    var name: String = ""
    var kind: String = "other"
    var summary: String = ""
    var hiddenNote: String = ""
    var createdAt: Date = Date()
    var finishedAt: Date?
    var storageTip: String = ""
    var changesData: Data?
    var itemsData: Data?
    var tasksData: Data?
    var zonesData: Data?
    @Attribute(.externalStorage) var beforePhoto: Data?
    @Attribute(.externalStorage) var afterPhoto: Data?

    init(plan: DeclutterPlan, photo: Data?) {
        name = plan.space.name
        kind = plan.space.kind
        summary = plan.space.summary
        hiddenNote = plan.space.hiddenNote
        storageTip = plan.storageTip
        beforePhoto = photo
        items = plan.items
        tasks = plan.tasks
        zones = plan.zones
    }

    var items: [PlanItem] {
        get { itemsData.flatMap { try? JSONDecoder().decode([PlanItem].self, from: $0) } ?? [] }
        set { itemsData = try? JSONEncoder().encode(newValue) }
    }

    var tasks: [PlanTask] {
        get { tasksData.flatMap { try? JSONDecoder().decode([PlanTask].self, from: $0) } ?? [] }
        set { tasksData = try? JSONEncoder().encode(newValue) }
    }

    var zones: [Zone] {
        get { zonesData.flatMap { try? JSONDecoder().decode([Zone].self, from: $0) } ?? [] }
        set { zonesData = try? JSONEncoder().encode(newValue) }
    }

    /// Was das Nachher-Foto an Veränderung zeigt.
    var changes: [String] {
        get { changesData.flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? [] }
        set { changesData = try? JSONEncoder().encode(newValue) }
    }

    var isFinished: Bool { finishedAt != nil }

    /// Fortschritt 0…1: erledigte Aufgaben und entschiedene Dinge zusammen.
    var progress: Double { Tally.of(items: items, tasks: tasks) }

    var nextTask: PlanTask? { tasks.first { !$0.isDone } }

    /// Die Zone, die gerade dran ist (die der nächsten Aufgabe).
    var currentZone: String? { nextTask?.zone }

    var letGoDone: Int { Tally.letGo(items) }
}

/// Ein abgeschlossener Ausmist-Block mit Uhr.
@Model
final class FocusSession {
    var date: Date = Date()
    var minutes: Int = 15
    var spaceName: String = ""
    var taskTitle: String = ""

    init(date: Date = .now, minutes: Int, spaceName: String, taskTitle: String) {
        self.date = date
        self.minutes = minutes
        self.spaceName = spaceName
        self.taskTitle = taskTitle
    }
}

/// Reine Rechenlogik (getestet).
enum Tally {
    /// Fortschritt: erledigte Aufgaben plus entschiedene Dinge.
    static func of(items: [PlanItem], tasks: [PlanTask]) -> Double {
        let total = items.count + tasks.count
        guard total > 0 else { return 0 }
        let done = items.filter { $0.decision != nil }.count + tasks.filter(\.isDone).count
        return Double(done) / Double(total)
    }

    /// Dinge, die weg sind: entschieden für verkaufen, spenden oder weg und abgehakt.
    static func letGo(_ items: [PlanItem]) -> Int {
        items.filter { ($0.decision ?? .keep) != .keep && $0.isDone }.count
    }

    /// Zähler je Stapel (nur entschiedene Dinge).
    static func counts(_ items: [PlanItem]) -> [Decision: Int] {
        var out: [Decision: Int] = [:]
        for item in items { if let d = item.decision { out[d, default: 0] += 1 } }
        return out
    }

    /// Spanne säubern: 1 bis 60 Minuten, min ≤ max.
    static func cleanRange(_ low: Int, _ high: Int) -> (Int, Int) {
        let a = min(60, max(1, low)), b = min(60, max(1, high))
        return (min(a, b), max(a, b))
    }

    /// Serie, die nicht beschämt: zählt Tage in Folge, eine Lücke von einem Tag bricht sie nicht ("Pausentag").
    static func gentleStreak(_ dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        guard !days.isEmpty else { return 0 }
        var day = calendar.startOfDay(for: now)
        // Heute noch nichts getan zählt nicht als Bruch.
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day) ?? day }
        var streak = 0
        var gap = 0
        while true {
            if days.contains(day) {
                streak += 1
                gap = 0
            } else {
                gap += 1
                if gap > 1 { break }
            }
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
            if streak == 0 && gap > 1 { break }
        }
        return streak
    }
}
