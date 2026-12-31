import Foundation
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/repair.ts).
struct RepairAnalysis: Codable, Equatable {
    var isHomeIssue: Bool
    var issue: Issue
    var severity: String
    var ifYouWait: String
    var safety: Safety
    var trade: String
    var proCost: PriceEstimate
    var proHours: Double
    var costParts: [CostPart]
    var diy: DIYPlan
    var whoPays: String
    var questionsForPro: [String]
    var confidence: String
    var note: String
    /// Wovon die Schätzung ausgeht (z. B. "1 Stunde Arbeit", "Standard-Armatur"). Ältere Einträge haben keine.
    var assumptions: [String]
    /// Was in einem seriösen Angebot für diesen Schaden stehen sollte (für "Das fehlt im Angebot").
    var quoteItems: [String]
    /// Tritt gerade Wasser aus (Rohrbruch, undichte Leitung)? Dann ist es auf dem Gerät mindestens "dringend".
    var activeLeak: Bool

    enum CodingKeys: String, CodingKey {
        case isHomeIssue = "is_home_issue", issue, severity, ifYouWait = "if_you_wait", safety, trade
        case proCost = "pro_cost", proHours = "pro_hours", costParts = "cost_parts", diy, whoPays = "who_pays"
        case questionsForPro = "questions_for_pro", confidence, note, assumptions, quoteItems = "quote_items", activeLeak = "active_leak"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isHomeIssue = try c.decode(Bool.self, forKey: .isHomeIssue)
        issue = try c.decode(Issue.self, forKey: .issue)
        severity = try c.decode(String.self, forKey: .severity)
        ifYouWait = try c.decodeIfPresent(String.self, forKey: .ifYouWait) ?? ""
        safety = try c.decode(Safety.self, forKey: .safety)
        trade = try c.decodeIfPresent(String.self, forKey: .trade) ?? ""
        proCost = try c.decode(PriceEstimate.self, forKey: .proCost)
        proHours = try c.decodeIfPresent(Double.self, forKey: .proHours) ?? 0
        costParts = try c.decodeIfPresent([CostPart].self, forKey: .costParts) ?? []
        diy = try c.decode(DIYPlan.self, forKey: .diy)
        whoPays = try c.decodeIfPresent(String.self, forKey: .whoPays) ?? ""
        questionsForPro = try c.decodeIfPresent([String].self, forKey: .questionsForPro) ?? []
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "medium"
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        assumptions = try c.decodeIfPresent([String].self, forKey: .assumptions) ?? []
        quoteItems = try c.decodeIfPresent([String].self, forKey: .quoteItems) ?? []
        activeLeak = try c.decodeIfPresent(Bool.self, forKey: .activeLeak) ?? false
    }

    /// Mögliche Ersparnis durch Selbermachen als Spanne (nie eine genaue Zahl): Profi-Spanne minus eigene Kosten.
    var savingsRange: (low: Double, high: Double)? {
        let pro = proCost.normalized
        let low = max(0, pro.low - max(diy.costLow, diy.costHigh))
        let high = max(0, pro.high - min(diy.costLow, diy.costHigh))
        return high > 0 ? (low, high) : nil
    }

    /// Brauchbar heißt: Problem erkannt und eine Kostenschätzung vorhanden.
    var isUsable: Bool { isHomeIssue && !proCost.isZero }

    /// Auf dem Foto war gar keine Arbeit zu erkennen (nicht nur kein Preis dazu).
    var showsNoWork: Bool { !isHomeIssue || issue.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Darf die App eine Anleitung zum Selbermachen zeigen? Die App prüft die Sicherheitsregeln selbst,
    /// auch wenn die KI etwas anderes meint: Strom, Gas, Statik und Asbest gehen immer an den Fachbetrieb.
    var diyAllowed: Bool {
        !safety.proOnly
            && !Safety.proOnlyHazards.contains(safety.hazard)
            && !Issue.proOnlyCategories.contains(issue.category)
            && diy.verdict != "not_recommended"
            && !diy.steps.isEmpty
    }

    /// Dringlichkeit mit Mindeststufe auf dem Gerät: austretendes Wasser ist mindestens "dringend", Gas und Strom
    /// mit Gefahr sofort mindestens "dringend". Die App kann nur dringender machen, nie harmloser (Sperrfehler
    /// "falsche Entwarnung" aus dem Freigabesatz).
    var severityLevel: Severity {
        var level = Severity(rawValue: severity) ?? .moderate
        if activeLeak { level = max(level, .urgent) }
        if ["gas", "electrical"].contains(safety.hazard) && !safety.immediateActions.isEmpty { level = max(level, .urgent) }
        return level
    }
}

struct Issue: Codable, Equatable {
    var title: String
    var category: String
    var summary: String
    var likelyCause: String

    enum CodingKeys: String, CodingKey { case title, category, summary, likelyCause = "likely_cause" }

    /// Bereiche, in denen Laien nie selbst Hand anlegen sollten.
    static let proOnlyCategories: Set<String> = ["electrical", "heating_gas"]
}

struct Safety: Codable, Equatable {
    var hazard: String
    var proOnly: Bool
    var immediateActions: [String]
    var warning: String

    enum CodingKeys: String, CodingKey { case hazard, proOnly = "pro_only", immediateActions = "immediate_actions", warning }

    static let proOnlyHazards: Set<String> = ["electrical", "gas", "structural", "asbestos"]

    var hazardTitle: String? {
        hazard == "none" ? nil : T("hazard.\(["electrical", "gas", "structural", "asbestos", "water", "mold", "height", "chemicals"].contains(hazard) ? hazard : "other")")
    }
}

struct CostPart: Codable, Equatable, Hashable {
    var label: String
    var low: Double
    var high: Double
}

struct DIYPlan: Codable, Equatable {
    var verdict: String
    var costLow: Double
    var costHigh: Double
    var minutes: Int
    var tools: [String]
    var materials: [String]
    var steps: [String]
    var stopIf: [String]

    enum CodingKeys: String, CodingKey {
        case verdict, costLow = "cost_low", costHigh = "cost_high", minutes, tools, materials, steps, stopIf = "stop_if"
    }

    /// 1 (leicht) bis 3 (schwer).
    var difficulty: Int {
        switch verdict {
        case "easy": return 1
        case "moderate": return 2
        default: return 3
        }
    }
}

/// Wie dringend etwas ist.
enum Severity: String, CaseIterable, Comparable {
    case cosmetic, minor, moderate, urgent, emergency

    var rank: Int { Severity.allCases.firstIndex(of: self) ?? 2 }
    static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rank < rhs.rank }
}
