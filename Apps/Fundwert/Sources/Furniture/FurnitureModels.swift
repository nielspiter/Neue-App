import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/furniture.ts).
struct FurnitureAppraisal: Codable, Equatable {
    var isFurniture: Bool
    var photoQuality: String
    var piece: PieceFacts
    var attribution: String
    var attributionConfidence: String
    var attributionReason: String
    var clues: [Clue]
    var missingChecks: [MissingCheck]
    var condition: PieceCondition
    var value: ValueLadder
    var valueConfidence: String
    var valueReason: String
    var work: [WorkTask]
    var keepOriginalFinish: Bool
    var workWarning: String
    var channels: [ChannelQuote]
    var bestChannel: String
    var transport: String
    var listing: Listing
    var searchQuery: String
    var appraiserAdvised: Bool
    var note: String
    /// Holzart bzw. Oberfläche mit eigener Sicherheitsstufe (neu, optional für ältere Einträge).
    var wood: WoodFact?
    /// 28.12.2026 (freiwillig): was vor einem Verkauf mit einer Behörde zu klären ist (`Klaerung`).
    var clarify: [String]?

    enum CodingKeys: String, CodingKey {
        case wood, clarify = "clarify_before_sale"
        case isFurniture = "is_furniture", photoQuality = "photo_quality", piece, attribution
        case attributionConfidence = "attribution_confidence", attributionReason = "attribution_reason", clues
        case missingChecks = "missing_checks", condition, value, valueConfidence = "value_confidence"
        case valueReason = "value_reason", work, keepOriginalFinish = "keep_original_finish", workWarning = "work_warning"
        case channels, bestChannel = "best_channel", transport, listing, searchQuery = "search_query"
        case appraiserAdvised = "appraiser_advised", note
    }

    /// Brauchbar heißt: Möbel erkannt, Foto auswertbar, ein Wert über null. Nur dann zählt es als Gratis-Einschätzung.
    var isUsable: Bool { isFurniture && photoQuality != "unusable" && !value.asIs.isZero }

    var currency: String { value.asIs.currency.isEmpty ? "EUR" : value.asIs.currency }
}

/// Holzart oder Oberfläche, mit Sicherheit und sichtbarem Grund.
struct WoodFact: Codable, Equatable {
    var name: String
    var confidence: String
    var reason: String
}

struct PieceFacts: Codable, Equatable {
    var title: String
    var kind: String
    var maker: String
    var designer: String
    var model: String
    var era: String
    var decadeFrom: Int
    var decadeTo: Int
    var eraConfidence: String
    var eraReason: String
    var style: String
    var styleConfidence: String
    var origin: String
    var materials: [String]

    enum CodingKeys: String, CodingKey {
        case title, kind, maker, designer, model, era, decadeFrom = "decade_from", decadeTo = "decade_to"
        case eraConfidence = "era_confidence", eraReason = "era_reason", style, styleConfidence = "style_confidence", origin, materials
    }
}

struct Clue: Codable, Equatable, Identifiable {
    var clue: String
    var place: String
    var pointsTo: String
    var strength: String

    var id: String { clue + place }

    enum CodingKeys: String, CodingKey { case clue, place, pointsTo = "points_to", strength }

    var symbol: String {
        switch place {
        case "label": return "seal.fill"
        case "joints": return "puzzlepiece.fill"
        case "underside": return "arrow.down.to.line"
        case "hardware": return "screwdriver.fill"
        case "surface": return "paintbrush.fill"
        default: return "chair.lounge.fill"
        }
    }

    /// 1 bis 3 Punkte.
    var dots: Int { strength == "strong" ? 3 : strength == "medium" ? 2 : 1 }
}

struct MissingCheck: Codable, Equatable, Identifiable {
    var check: String
    var why: String
    var id: String { check }
}

struct PieceCondition: Codable, Equatable {
    var grade: String
    var issues: [String]
    var originalFinish: String
    var summary: String

    enum CodingKeys: String, CodingKey { case grade, issues, originalFinish = "original_finish", summary }

    var title: String {
        T("mw.condition.\(["excellent", "good", "worn", "needs_work", "damaged"].contains(grade) ? grade : "good")")
    }

    var finishTitle: String {
        T("mw.finish.\(["intact", "partly", "refinished", "unknown"].contains(originalFinish) ? originalFinish : "unknown")")
    }
}

/// Drei Werte: so wie es ist, aufgefrischt, restauriert.
struct ValueLadder: Codable, Equatable {
    var asIs: PriceEstimate
    var refreshed: PriceEstimate
    var restored: PriceEstimate
    /// Was Händler für Vergleichbares verlangen. Nie der Preis des Besitzers.
    var dealerAsking: PriceEstimate

    enum CodingKeys: String, CodingKey { case asIs = "as_is", refreshed, restored, dealerAsking = "dealer_asking" }

    func estimate(for plan: WorkPlan) -> PriceEstimate {
        switch plan {
        case .asIs: return asIs.normalized
        case .refresh: return refreshed.normalized
        case .restore: return restored.normalized
        }
    }
}

struct WorkTask: Codable, Equatable, Identifiable {
    var task: String
    var level: String
    var diyCostLow: Double
    var diyCostHigh: Double
    var proCostLow: Double
    var proCostHigh: Double
    var diyHours: Double
    var skill: String

    var id: String { task }

    enum CodingKeys: String, CodingKey {
        case task, level, diyCostLow = "diy_cost_low", diyCostHigh = "diy_cost_high"
        case proCostLow = "pro_cost_low", proCostHigh = "pro_cost_high", diyHours = "diy_hours", skill
    }
}

struct ChannelQuote: Codable, Equatable, Identifiable {
    var channel: String
    var low: Double
    var typical: Double
    var high: Double
    var sellDays: Int
    var note: String

    var id: String { channel }

    enum CodingKeys: String, CodingKey { case channel, low, typical, high, sellDays = "sell_days", note }
}

struct Listing: Codable, Equatable {
    var title: String
    var description: String
    var keywords: [String]
}

/// Was der Besitzer mit dem Stück macht.
enum PieceDecision: String, CaseIterable, Identifiable {
    case open, keep, refresh, restore, sell, sold

    var id: String { rawValue }
    var title: String { T("mw.decision.\(rawValue)") }

    var symbol: String {
        switch self {
        case .open: return "questionmark.circle"
        case .keep: return "house.fill"
        case .refresh: return "sparkles"
        case .restore: return "hammer.fill"
        case .sell: return "eurosign.circle.fill"
        case .sold: return "checkmark.seal.fill"
        }
    }
}

/// Ein Möbelstück mit Einschätzung und Entscheidung. Liegt nur auf dem iPhone.
@Model
final class Piece {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    var photoCount: Int = 1
    var decisionRaw: String = "open"
    var planRaw: String = "asIs"
    var doItYourself: Bool = true
    /// Maße in Zentimetern; 0 = nicht gemessen.
    var width: Double = 0
    var height: Double = 0
    var depth: Double = 0
    /// Vom Besitzer ergänzt (überschreibt die Einschätzung der KI in der Anzeige).
    var ownMaker: String = ""
    var ownEra: String = ""
    var ownNote: String = ""
    var askingPrice: Double = 0
    var channel: String = ""
    var listedAt: Date?
    var soldPrice: Double = 0
    var soldAt: Date?
    var workDone: Bool = false
    /// Vom Besitzer gewählter Zustand; leer = Einschätzung der KI.
    var ownCondition: String = ""
    /// Eigene Kosten fürs Herrichten (z. B. aus einem Angebot); 0 = Schätzung verwenden.
    var ownCost: Double = 0
    /// Selbst geänderter Anzeigentext; leer = automatisch erzeugt.
    var listingEdited: String = ""
    /// Für die eigenen Unterlagen (z. B. Versicherung): Kaufpreis und Kaufdatum.
    var purchasePrice: Double = 0
    var purchaseDate: Date?
    /// Nachlass aufteilen: wer das Möbel bekommt und wer es sich wünscht (wie bei `Find`).
    var heirRaw: String = ""
    var wishRaw: String = ""
    /// Weitere Fotos derselben Einschätzung und Kennzeichen für ein gesichertes Beispiel (wie bei `Find`).
    @Attribute(.externalStorage) var morePhotosData: Data?
    var beispiel: Bool = false
    /// Hinweis „Vor dem Verkauf klären“ vom Menschen aufgehoben (`Klaerung.freigabe`); leer = nicht aufgehoben.
    var klaerungRaw: String = ""
    /// Selbst nachgesehener Wert (0 = keiner), wie bei `Find`: geht der Schätzung vor.
    var checkedValue: Double = 0

    init(analysis: FurnitureAppraisal, photo: Data?, photoCount: Int) {
        self.title = analysis.piece.title
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.photoCount = photoCount
        self.channel = analysis.bestChannel
    }

    /// Frisch nachgesehen; `nil`, wenn es den Eintrag nicht (mehr) gibt. Aus einem gelöschten Eintrag darf keine Seite lesen.
    static func mit(_ id: UUID?, in context: ModelContext) -> Piece? {
        guard let id else { return nil }
        return try? context.fetch(FetchDescriptor<Piece>(predicate: #Predicate<Piece> { $0.id == id })).first
    }

    var analysis: FurnitureAppraisal? {
        analysisData.flatMap { try? JSONDecoder().decode(FurnitureAppraisal.self, from: $0) }
    }

    var morePhotos: [Data] {
        get { Fotoliste.lesen(morePhotosData) }
        set { morePhotosData = Fotoliste.schreiben(newValue) }
    }

    var decision: PieceDecision {
        get { PieceDecision(rawValue: decisionRaw) ?? .open }
        set { decisionRaw = newValue.rawValue }
    }

    var plan: WorkPlan {
        get { WorkPlan(rawValue: planRaw) ?? .asIs }
        set { planRaw = newValue.rawValue }
    }

    /// Einschätzung mit den eigenen Angaben des Besitzers (Zustand). Wird gespeichert, nicht neu ausgewertet.
    var effectiveAnalysis: FurnitureAppraisal? {
        guard let analysis else { return nil }
        // Feste Preisstufen wie bei allen Stücken, auch nach selbst gewähltem Zustand und bei früher gesicherten Möbeln.
        return Valuation.stabilized(ConditionAdjust.apply(analysis, ownGrade: ownCondition))
    }

    var hasMeasurements: Bool { width > 0 && height > 0 && depth > 0 }

    var measurements: Measurements { Measurements(width: width, height: height, depth: depth) }
}

/// Maße eines Stücks in Zentimetern.
struct Measurements: Equatable {
    var width: Double
    var height: Double
    var depth: Double

    var isComplete: Bool { width > 0 && height > 0 && depth > 0 }

    /// "B 120 × H 80 × T 45 cm" (Buchstaben je Sprache).
    var line: String {
        T("mw.measure.line", width.whole, height.whole, depth.whole)
    }
}
