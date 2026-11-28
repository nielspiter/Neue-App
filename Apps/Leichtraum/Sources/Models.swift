import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/declutter.ts).
struct DeclutterPlan: Codable, Equatable {
    var isSpace: Bool
    var space: SpaceFacts
    var zones: [Zone]
    var items: [PlanItem]
    var tasks: [PlanTask]
    var currency: String
    var storageTip: String
    var encouragement: String

    enum CodingKeys: String, CodingKey {
        case isSpace = "is_space", space, zones, items, tasks, currency
        case storageTip = "storage_tip", encouragement
    }

    /// Brauchbar heißt: ein Raum wurde erkannt und es gibt etwas zu tun oder zu bewerten.
    var isUsable: Bool { isSpace && (!items.isEmpty || !zones.isEmpty) }

    func count(_ decision: Decision) -> Int { items.filter { $0.decision == decision }.count }

    /// Alles, was gehen darf (verkaufen, spenden, weg).
    var letGoCount: Int { items.filter { $0.decision != .keep }.count }

    /// Grobe Summe der Verkaufswerte.
    var saleRange: (low: Double, high: Double) {
        items.filter { $0.decision == .sell }.reduce((low: 0.0, high: 0.0)) { (low: $0.low + $1.valueLow, high: $0.high + $1.valueHigh) }
    }
}

struct SpaceFacts: Codable, Equatable {
    var name: String
    var kind: String
    var tidinessScore: Int
    /// "high", "medium" oder "low"; fehlt bei älteren Antworten.
    var confidence: String?
    var summary: String

    enum CodingKeys: String, CodingKey {
        case name, kind, tidinessScore = "tidiness_score", confidence, summary
    }

    var confidenceKey: String { ["high", "medium", "low"].contains(confidence ?? "") ? confidence! : "medium" }

    var score: Int { min(100, max(0, tidinessScore)) }
}

struct Zone: Codable, Equatable, Hashable {
    var name: String
    var tidinessScore: Int
    var note: String

    enum CodingKeys: String, CodingKey {
        case name, tidinessScore = "tidiness_score", note
    }

    var score: Int { min(100, max(0, tidinessScore)) }
}

/// Die vier Kisten beim Ausmisten.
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

    /// Wann ist ein Gegenstand "erledigt"? Behalten = an seinem Platz.
    var doneLabel: String { T("decision.\(rawValue).done") }
}

struct PlanItem: Codable, Equatable, Hashable, Identifiable {
    var name: String
    var zone: String
    var decision: Decision
    var reason: String
    var valueLow: Double
    var valueHigh: Double
    /// Nur in der App: vom Nutzer erledigt (weggebracht, verkauft, eingeräumt).
    var isDone: Bool = false

    var id: String { name + "|" + zone }

    enum CodingKeys: String, CodingKey {
        case name, zone, decision, reason, valueLow = "value_low", valueHigh = "value_high", isDone = "is_done"
    }

    init(name: String, zone: String, decision: Decision, reason: String, valueLow: Double = 0, valueHigh: Double = 0, isDone: Bool = false) {
        self.name = name; self.zone = zone; self.decision = decision; self.reason = reason
        self.valueLow = valueLow; self.valueHigh = valueHigh; self.isDone = isDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        // Unbekannte Entscheidung lieber behalten als verlieren.
        decision = (try? c.decode(Decision.self, forKey: .decision)) ?? .keep
        reason = try c.decodeIfPresent(String.self, forKey: .reason) ?? ""
        valueLow = max(0, try c.decodeIfPresent(Double.self, forKey: .valueLow) ?? 0)
        valueHigh = max(valueLow, try c.decodeIfPresent(Double.self, forKey: .valueHigh) ?? 0)
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
    }
}

struct PlanTask: Codable, Equatable, Hashable, Identifiable {
    var title: String
    var zone: String
    var minutes: Int
    var steps: [String]
    /// Nur in der App: erledigt.
    var isDone: Bool = false

    var id: String { title + "|" + zone }

    enum CodingKeys: String, CodingKey { case title, zone, minutes, steps, isDone = "is_done" }

    init(title: String, zone: String, minutes: Int, steps: [String], isDone: Bool = false) {
        self.title = title; self.zone = zone; self.minutes = minutes; self.steps = steps; self.isDone = isDone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decode(String.self, forKey: .title)
        zone = try c.decodeIfPresent(String.self, forKey: .zone) ?? ""
        minutes = min(60, max(5, try c.decodeIfPresent(Int.self, forKey: .minutes) ?? 15))
        steps = try c.decodeIfPresent([String].self, forKey: .steps) ?? []
        isDone = try c.decodeIfPresent(Bool.self, forKey: .isDone) ?? false
    }
}

/// Ein ausgemisteter Raum (Zimmer, Schrank, Ecke). Liegt nur auf dem iPhone.
@Model
final class Space {
    var name: String = ""
    var kind: String = "other"
    var createdAt: Date = Date()
    var finishedAt: Date?
    var beforeScore: Int = 0
    var afterScore: Int?
    var currency: String = "EUR"
    var storageTip: String = ""
    var itemsData: Data?
    var tasksData: Data?
    var zonesData: Data?
    @Attribute(.externalStorage) var beforePhoto: Data?
    @Attribute(.externalStorage) var afterPhoto: Data?

    init(plan: DeclutterPlan, photo: Data?) {
        name = plan.space.name
        kind = plan.space.kind
        beforeScore = plan.space.score
        currency = plan.currency.isEmpty ? "EUR" : plan.currency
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

    var isFinished: Bool { finishedAt != nil }

    /// Fortschritt 0…1: erledigte Aufgaben und Gegenstände zusammen.
    var progress: Double { Tally.of(items: items, tasks: tasks) }

    var nextTask: PlanTask? { tasks.first { !$0.isDone } }

    var letGoDone: Int { items.filter { $0.decision != .keep && $0.isDone }.count }
}

/// Ein abgeschlossener Ausmist-Block (z. B. 15 Minuten).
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
    static func of(items: [PlanItem], tasks: [PlanTask]) -> Double {
        let total = items.count + tasks.count
        guard total > 0 else { return 0 }
        let done = items.filter(\.isDone).count + tasks.filter(\.isDone).count
        return Double(done) / Double(total)
    }

    /// Verbesserung von Vorher zu Nachher in Punkten (nie negativ angezeigt, ehrlich: 0).
    static func improvement(before: Int, after: Int?) -> Int {
        guard let after else { return 0 }
        return max(0, after - before)
    }

    /// Verkaufte Gegenstände: grob erzielter Wert (Mitte der Spanne).
    static func soldValue(_ items: [PlanItem]) -> Double {
        items.filter { $0.decision == .sell && $0.isDone }.reduce(0) { $0 + ($1.valueLow + $1.valueHigh) / 2 }
    }
}
