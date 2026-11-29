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
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "low"
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        assumptions = try c.decodeIfPresent([String].self, forKey: .assumptions) ?? []
        quoteItems = try c.decodeIfPresent([String].self, forKey: .quoteItems) ?? []
        activeLeak = try c.decodeIfPresent(Bool.self, forKey: .activeLeak) ?? false
    }

    /// Messlatte Nr. 37: eine Sicherheitsstufe für alle Ansichten (Ergebnis, Fall, Liste, Bilanz, PDF).
    /// Fehlt sie, gilt die Schätzung als unsicher.
    var confidenceLevel: Confidence { Confidence(confidence) }
    var isUncertain: Bool { confidenceLevel == .low }

    /// Mögliche Ersparnis durch Selbermachen als Spanne (nie eine genaue Zahl): Profi-Spanne minus eigene Kosten.
    var savingsRange: (low: Double, high: Double)? {
        let pro = proCost.normalized
        let low = max(0, pro.low - max(diy.costLow, diy.costHigh))
        let high = max(0, pro.high - min(diy.costLow, diy.costHigh))
        return high > 0 ? (low, high) : nil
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
    /// Posten, die laut Nutzer im Angebot stehen. `nil` bei älteren Angeboten (dann keine Fehlt-Liste).
    var included: [String]?
    /// Zeilen des fotografierten Angebots mit Erklärung (nur wenn das Angebot fotografiert wurde).
    var lines: [QuoteLine]?
    /// Fragen an den Betrieb, vom Angebots-Foto abgeleitet.
    var questions: [String]?
}

/// Eine Zeile eines fotografierten Angebots, in einem Satz erklärt.
struct QuoteLine: Codable, Equatable, Hashable {
    var text: String
    var amount: Double
    var kind: String
    var explanation: String
    var flag: String
    var flagReason: String

    enum CodingKeys: String, CodingKey {
        case text, amount, kind, explanation, flag
        case flagReason = "flag_reason"
    }

    var needsAttention: Bool { flag == "ask" || flag == "unusual" }
}

/// Antwort des Vermittlers auf ein Angebots-Foto (Rezept `repairquote`).
struct QuoteReview: Codable, Equatable {
    var isQuote: Bool
    var company: String
    var total: Double
    var currency: String
    var totalIncludesVat: String
    var lines: [QuoteLine]
    var missing: [String]
    var questions: [String]
    var note: String

    enum CodingKeys: String, CodingKey {
        case company, total, currency, lines, missing, questions, note
        case isQuote = "is_quote"
        case totalIncludesVat = "total_includes_vat"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isQuote = try c.decodeIfPresent(Bool.self, forKey: .isQuote) ?? false
        company = try c.decodeIfPresent(String.self, forKey: .company) ?? ""
        total = try c.decodeIfPresent(Double.self, forKey: .total) ?? 0
        currency = try c.decodeIfPresent(String.self, forKey: .currency) ?? "EUR"
        totalIncludesVat = try c.decodeIfPresent(String.self, forKey: .totalIncludesVat) ?? "unclear"
        lines = try c.decodeIfPresent([QuoteLine].self, forKey: .lines) ?? []
        missing = try c.decodeIfPresent([String].self, forKey: .missing) ?? []
        questions = try c.decodeIfPresent([String].self, forKey: .questions) ?? []
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }

    var isUsable: Bool { isQuote && (total > 0 || !lines.isEmpty) }

    /// Welche der erwarteten Posten im Angebot vorkommen (über die Art der Zeilen und die Fehlt-Liste).
    func includedItems(expected: [String]) -> [String] {
        let kindToItem: [String: String] = [
            "callout": T("quote.item.callout"), "labour": T("quote.item.labour"),
            "material": T("quote.item.material"), "vat": T("quote.item.vat")
        ]
        let fromKinds = Set(lines.compactMap { kindToItem[$0.kind]?.lowercased() })
        let missingLower = Set(missing.map { $0.lowercased() })
        return expected.filter { item in
            let lower = item.lowercased()
            if fromKinds.contains(lower) { return true }
            if item == T("quote.item.vat"), totalIncludesVat == "yes" { return true }
            if kindToItem.values.contains(item) { return false }
            // Posten aus der Einschätzung: drin, solange die KI ihn nicht als fehlend nennt.
            return !missingLower.contains { $0.contains(lower) || lower.contains($0) }
        }
    }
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
        self.severityRaw = analysis.severityLevel.rawValue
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
    /// Dieselbe Sicherheitsstufe wie im Ergebnis; ohne gespeicherte Auswertung unsicher.
    var confidence: Confidence { analysis?.confidenceLevel ?? .low }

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
