import Foundation
import SwiftData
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

    enum CodingKeys: String, CodingKey {
        case isHomeIssue = "is_home_issue", issue, severity, ifYouWait = "if_you_wait", safety, trade
        case proCost = "pro_cost", proHours = "pro_hours", costParts = "cost_parts", diy, whoPays = "who_pays"
        case questionsForPro = "questions_for_pro", confidence, note
    }

    /// Brauchbar heißt: Problem erkannt und eine Kostenschätzung vorhanden.
    var isUsable: Bool { isHomeIssue && !proCost.isZero }

    /// Darf die App eine Anleitung zum Selbermachen zeigen? Die App prüft die Sicherheitsregeln selbst,
    /// auch wenn die KI etwas anderes meint: Strom, Gas, Statik und Asbest gehen immer an den Fachbetrieb.
    var diyAllowed: Bool {
        !safety.proOnly
            && !Safety.proOnlyHazards.contains(safety.hazard)
            && !Issue.proOnlyCategories.contains(issue.category)
            && diy.verdict != "not_recommended"
            && !diy.steps.isEmpty
    }

    var severityLevel: Severity { Severity(rawValue: severity) ?? .moderate }
}

struct Issue: Codable, Equatable {
    var title: String
    var category: String
    var summary: String
    var likelyCause: String

    enum CodingKeys: String, CodingKey { case title, category, summary, likelyCause = "likely_cause" }

    /// Bereiche, in denen Laien nie selbst Hand anlegen sollten.
    static let proOnlyCategories: Set<String> = ["electrical", "heating_gas"]

    static let all = ["plumbing", "electrical", "heating_gas", "walls_plaster", "tiles_floor", "doors_windows",
                      "roof_facade", "damp_mold", "carpentry_furniture", "appliance", "outdoor", "other"]

    var categoryTitle: String { T("cat.\(Issue.all.contains(category) ? category : "other")") }

    var symbol: String { Issue.symbol(for: category) }

    static func symbol(for category: String) -> String {
        switch category {
        case "plumbing": return "drop.fill"
        case "electrical": return "bolt.fill"
        case "heating_gas": return "flame.fill"
        case "walls_plaster": return "square.split.bottomrightquarter.fill"
        case "tiles_floor": return "square.grid.3x3.fill"
        case "doors_windows": return "door.left.hand.closed"
        case "roof_facade": return "house.fill"
        case "damp_mold": return "humidity.fill"
        case "carpentry_furniture": return "hammer.fill"
        case "appliance": return "washer.fill"
        case "outdoor": return "leaf.fill"
        default: return "wrench.and.screwdriver.fill"
        }
    }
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

    var costMid: Double { (min(costLow, costHigh) + max(costLow, costHigh)) / 2 }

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

    var title: String { T("sev.\(rawValue)") }
    var isPressing: Bool { self >= .urgent }
    var symbol: String {
        switch self {
        case .cosmetic: return "sparkles"
        case .minor: return "info.circle.fill"
        case .moderate: return "exclamationmark.circle.fill"
        case .urgent: return "exclamationmark.triangle.fill"
        case .emergency: return "light.beacon.max.fill"
        }
    }
}

/// Wer repariert.
enum RepairPath: String {
    /// Noch nicht entschieden.
    case open
    /// Selbst machen.
    case diy
    /// Fachbetrieb beauftragen.
    case pro
}

/// Ein Angebot eines Handwerkers, vom Nutzer eingetragen.
struct Quote: Codable, Equatable, Hashable, Identifiable {
    var id = UUID()
    var company: String
    var amount: Double
}

/// Ein Schaden mit Einschätzung und Fahrplan. Liegt nur auf dem iPhone.
@Model
final class RepairCase {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var category: String = "other"
    var severityRaw: String = "moderate"
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    var pathRaw: String = "open"
    /// Erledigte Schritte des Fahrplans (Kennungen wie "secure").
    var doneStepsRaw: String = ""
    /// Abgehakte Schritte der Anleitung zum Selbermachen (Nummern).
    var checkedDIYRaw: String = ""
    var quotesData: Data?
    /// Was die Reparatur am Ende wirklich gekostet hat.
    var finalCost: Double = 0
    var doneAt: Date?

    init(analysis: RepairAnalysis, photo: Data?) {
        self.title = analysis.issue.title
        self.category = analysis.issue.category
        self.severityRaw = analysis.severity
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        if !analysis.diyAllowed { self.pathRaw = RepairPath.pro.rawValue }
    }

    var analysis: RepairAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(RepairAnalysis.self, from: $0) }
    }

    var path: RepairPath {
        get { RepairPath(rawValue: pathRaw) ?? .open }
        set { pathRaw = newValue.rawValue }
    }

    var severity: Severity { Severity(rawValue: severityRaw) ?? .moderate }
    var isDone: Bool { doneAt != nil }

    var doneSteps: Set<String> {
        get { Set(doneStepsRaw.split(separator: ",").map(String.init)) }
        set { doneStepsRaw = newValue.sorted().joined(separator: ",") }
    }

    var checkedDIY: Set<Int> {
        get { Set(checkedDIYRaw.split(separator: ",").compactMap { Int($0) }) }
        set { checkedDIYRaw = newValue.sorted().map(String.init).joined(separator: ",") }
    }

    var quotes: [Quote] {
        get { quotesData.flatMap { try? JSONDecoder().decode([Quote].self, from: $0) } ?? [] }
        set { quotesData = try? JSONEncoder().encode(newValue) }
    }
}
