import Foundation
import SwiftData

// MARK: - Antwort der KI (Format im Proxy unter recipes/outfit.ts)

struct OutfitAnalysis: Codable, Equatable {
    var isClothing: Bool
    var items: [DetectedItem]
    var detectedOccasion: String
    var rating: OutfitRating
    var strengths: [String]
    var improvements: [Improvement]
    var pairings: [Pairing]
    var careTip: String
    var note: String
    /// Nur beim Kauf-Check: passt das Teil zum eigenen Schrank? Fehlt bei älteren Ergebnissen.
    var buyCheck: BuyCheck?
    /// Antwort auf eine Nachfrage zum Ergebnis; leer oder fehlend ohne Nachfrage.
    var answer: String?
    /// Der eigene Satz des Nutzers („Hochzeit im Garten“), unverändert vom Vermittler zurück, damit ihn „Noch einmal prüfen“
    /// und „Frag nach“ wieder mitschicken.
    var userSentence: String?
    /// `false` bei Kindern: Dann gibt es nur die Teile, keine Bewertung. Fehlt bei älteren Ergebnissen.
    var rated: Bool?
    /// Mehrere Personen ohne klare Hauptperson: Dann fehlt nicht die Kleidung, sondern ein Foto mit nur einer. Fehlt bei älteren Ergebnissen.
    var severalPeople: Bool?

    enum CodingKeys: String, CodingKey {
        case userSentence = "user_sentence", rated, severalPeople = "several_people"
        case isClothing = "is_clothing", items, detectedOccasion = "detected_occasion", rating, strengths
        case improvements, pairings, careTip = "care_tip", note, buyCheck = "buy_check", answer
    }

    var isUsable: Bool { isClothing && !items.isEmpty }
    var isRated: Bool { rated != false }

    /// Überschrift und Satz, wenn nichts ausgewertet wurde.
    var noneTitle: String { severalPeople == true ? T("result.several.title") : T("result.none.title") }
    var noneBody: String { note.isEmpty ? (severalPeople == true ? T("result.several.body") : T("result.none.body")) : note }
}

struct DetectedItem: Codable, Equatable, Hashable {
    var name: String
    var category: String
    var colorName: String
    var colorHex: String
    var pattern: String
    var material: String
    var formality: Int
    var warmth: String
    var occasions: [String]
    /// "sure" / "medium" / "unsure": wie sicher Art und Farbe erkannt sind.
    var confidence: String
    /// Name eines eigenen Teils, wenn die KI es wiedererkannt hat, sonst leer.
    var ownedMatch: String

    enum CodingKeys: String, CodingKey {
        case name, category, colorName = "color_name", colorHex = "color_hex", pattern, material, formality, warmth, occasions
        case confidence, ownedMatch = "owned_match"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        category = try c.decode(String.self, forKey: .category)
        colorName = try c.decode(String.self, forKey: .colorName)
        colorHex = try c.decode(String.self, forKey: .colorHex)
        pattern = try c.decodeIfPresent(String.self, forKey: .pattern) ?? "plain"
        material = try c.decodeIfPresent(String.self, forKey: .material) ?? ""
        formality = try c.decodeIfPresent(Int.self, forKey: .formality) ?? 3
        warmth = try c.decodeIfPresent(String.self, forKey: .warmth) ?? "medium"
        occasions = try c.decodeIfPresent([String].self, forKey: .occasions) ?? []
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "medium"
        ownedMatch = try c.decodeIfPresent(String.self, forKey: .ownedMatch) ?? ""
    }

    var garmentCategory: GarmentCategory { GarmentCategory(rawValue: category) ?? .accessory }

    /// Für den Abgleich mit dem Schrank.
    var piece: PlannerPiece {
        PlannerPiece(id: UUID(), category: garmentCategory, hex: colorHex, formality: min(max(formality, 1), 5),
                     warmth: Warmth(rawValue: warmth) ?? .medium, occasions: Set(occasions.compactMap(Occasion.init(rawValue:))),
                     wearCount: 0, lastWorn: nil, addedAt: .now,
                     kind: PieceKind.of(category: garmentCategory, name: name, warmth: Warmth(rawValue: warmth) ?? .medium, formality: formality),
                     families: PieceKind.families(category: garmentCategory, name: name))
    }
}

/// Ein offener Zustand bleibt überall offen (Messlatte Nr. 37): Schrank, Kombis, Bilanz, Export, Sicherung und Teilen
/// lesen alle dasselbe Feld `Garment.needsCheck` bzw. dieselbe Sicherheit der Auswertung.
enum Unconfirmed {
    /// Nur „unsure“ gilt als offen; „medium“ und „sure“ werden wie bisher übernommen.
    static func needsCheck(_ item: DetectedItem) -> Bool { item.confidence == "unsure" }

    /// Wie viele der Teile noch zu prüfen sind (gleiche Grundmenge wie die Gesamtzahl).
    static func count(_ flags: [Bool]) -> Int { flags.filter { $0 }.count }

    /// Hinweiszeile für geteilte Texte, wenn etwas in der Auswertung unsicher ist, sonst nil.
    static func shareNote(_ analysis: OutfitAnalysis) -> String? {
        if analysis.items.contains(where: needsCheck) { return T("unsure.share.items") }
        if analysis.rating.confidence == "low" { return T("unsure.share.rating") }
        return nil
    }
}

/// Stufe je Aspekt, bewusst ohne Zahl (keine Note für ein Foto mit einem Menschen darauf).
enum Level: String, Codable {
    case strong, good, improve

    var title: String {
        switch self {
        case .strong: return T("level.strong")
        case .good: return T("level.good")
        case .improve: return T("level.improve")
        }
    }
}

struct OutfitRating: Codable, Equatable {
    var verdict: String
    var colors: Level
    var coherence: Level
    var occasionMatch: Level
    var colorsWhy: String
    var coherenceWhy: String
    var occasionWhy: String
    var confidence: String
    var summary: String

    enum CodingKeys: String, CodingKey {
        case verdict, colors, coherence, occasionMatch = "occasion_match", summary, confidence
        case colorsWhy = "colors_why", coherenceWhy = "coherence_why", occasionWhy = "occasion_why"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        verdict = try c.decode(String.self, forKey: .verdict)
        colors = (try? c.decode(Level.self, forKey: .colors)) ?? .good
        coherence = (try? c.decode(Level.self, forKey: .coherence)) ?? .good
        occasionMatch = (try? c.decode(Level.self, forKey: .occasionMatch)) ?? .good
        summary = try c.decode(String.self, forKey: .summary)
        colorsWhy = try c.decodeIfPresent(String.self, forKey: .colorsWhy) ?? ""
        coherenceWhy = try c.decodeIfPresent(String.self, forKey: .coherenceWhy) ?? ""
        occasionWhy = try c.decodeIfPresent(String.self, forKey: .occasionWhy) ?? ""
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "medium"
    }
}

struct Improvement: Codable, Equatable, Hashable {
    var tip: String
    var swapFrom: String
    var swapTo: String

    enum CodingKeys: String, CodingKey { case tip, swapFrom = "swap_from", swapTo = "swap_to" }
}

/// Kauf-Check gegen den eigenen Schrank (Vorbild der Idee: Acloset; eigene Umsetzung ohne Preis- oder Markenurteil).
struct BuyCheck: Codable, Equatable {
    enum Verdict: String, Codable { case worthIt = "worth_it", similarOwned = "similar_owned", fewMatches = "few_matches", unsure, notAsked = "not_asked" }

    var verdict: Verdict
    var combinesWith: [String]
    var similarOwned: [String]
    var why: String

    enum CodingKeys: String, CodingKey { case verdict, combinesWith = "combines_with", similarOwned = "similar_owned", why }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        verdict = (try? c.decode(Verdict.self, forKey: .verdict)) ?? .unsure
        combinesWith = try c.decodeIfPresent([String].self, forKey: .combinesWith) ?? []
        similarOwned = try c.decodeIfPresent([String].self, forKey: .similarOwned) ?? []
        why = try c.decodeIfPresent(String.self, forKey: .why) ?? ""
    }

    var isAsked: Bool { verdict != .notAsked }

    /// Gegenprobe auf dem Gerät: nur Namen, die wirklich im Schrank stehen (die KI darf nichts erfinden).
    func onlyOwned(_ names: Set<String>) -> BuyCheck {
        var copy = self
        copy.combinesWith = combinesWith.filter { names.contains($0.lowercased()) }
        copy.similarOwned = similarOwned.filter { names.contains($0.lowercased()) }
        return copy
    }
}

struct Pairing: Codable, Equatable, Hashable {
    var ownedPiece: String
    var idea: String

    enum CodingKeys: String, CodingKey { case ownedPiece = "owned_piece", idea }
}

// MARK: - Begriffe

enum GarmentCategory: String, Codable, CaseIterable, Identifiable {
    case top, bottom, dress, outerwear, shoes, bag, accessory
    var id: String { rawValue }

    var title: String {
        switch self {
        case .top: return T("cat.top")
        case .bottom: return T("cat.bottom")
        case .dress: return T("cat.dress")
        case .outerwear: return T("cat.outerwear")
        case .shoes: return T("cat.shoes")
        case .bag: return T("cat.bag")
        case .accessory: return T("cat.accessory")
        }
    }
}

enum Occasion: String, Codable, CaseIterable, Identifiable {
    case casual, work, date, sport, festive, outdoor
    var id: String { rawValue }

    var title: String {
        switch self {
        case .casual: return T("occ.casual")
        case .work: return T("occ.work")
        case .date: return T("occ.date")
        case .sport: return T("occ.sport")
        case .festive: return T("occ.festive")
        case .outdoor: return T("occ.outdoor")
        }
    }

    /// Wie schick es sein soll (1 Sport bis 5 Gala).
    var targetFormality: Double {
        switch self {
        case .sport: return 1
        case .casual, .outdoor: return 2
        case .date: return 3
        case .work: return 3.8
        case .festive: return 4.6
        }
    }
}

enum Warmth: String, Codable, CaseIterable, Identifiable {
    case light, medium, warm
    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: return T("warmth.light")
        case .medium: return T("warmth.medium")
        case .warm: return T("warmth.warm")
        }
    }

    var value: Double {
        switch self {
        case .light: return 0
        case .medium: return 0.5
        case .warm: return 1
        }
    }
}

enum Weather: String, CaseIterable, Identifiable {
    case cold, mild, warm
    var id: String { rawValue }

    var title: String {
        switch self {
        case .cold: return T("weather.cold")
        case .mild: return T("weather.mild")
        case .warm: return T("weather.warm")
        }
    }
}

// MARK: - Gespeichert, nur auf dem iPhone

/// Ein Teil im digitalen Kleiderschrank.
@Model
final class Garment {
    var uid: UUID = UUID()
    var name: String = ""
    var categoryRaw: String = "top"
    var colorName: String = ""
    var colorHex: String = "#808080"
    var pattern: String = "plain"
    var material: String = ""
    var formality: Int = 3
    var warmthRaw: String = "medium"
    var occasionsRaw: String = ""
    /// Kaufpreis, wenn der Nutzer ihn eingetragen hat.
    var price: Double?
    var wearCount: Int = 0
    var lastWorn: Date?
    var addedAt: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    /// Unsicher erkannt und vom Nutzer noch nicht bestätigt (Messlatte Nr. 37): zeigt überall „prüfen“.
    var needsCheck: Bool = false

    init(name: String, category: GarmentCategory, colorName: String, colorHex: String, formality: Int = 3,
         warmth: Warmth = .medium, occasions: [Occasion] = [], price: Double? = nil, photo: Data? = nil) {
        self.name = name
        self.categoryRaw = category.rawValue
        self.colorName = colorName
        self.colorHex = colorHex
        self.formality = min(max(formality, 1), 5)
        self.warmthRaw = warmth.rawValue
        self.occasionsRaw = occasions.map(\.rawValue).joined(separator: ",")
        self.price = price
        self.photo = photo
    }

    convenience init(item: DetectedItem, photo: Data?) {
        self.init(
            name: item.name, category: item.garmentCategory, colorName: item.colorName, colorHex: item.colorHex,
            formality: item.formality, warmth: Warmth(rawValue: item.warmth) ?? .medium,
            occasions: item.occasions.compactMap(Occasion.init(rawValue:)), photo: photo
        )
        self.pattern = item.pattern
        self.material = item.material
        self.needsCheck = Unconfirmed.needsCheck(item)
    }

    var category: GarmentCategory {
        get { GarmentCategory(rawValue: categoryRaw) ?? .accessory }
        set { categoryRaw = newValue.rawValue }
    }

    var warmth: Warmth {
        get { Warmth(rawValue: warmthRaw) ?? .medium }
        set { warmthRaw = newValue.rawValue }
    }

    var occasions: Set<Occasion> {
        get { Set(occasionsRaw.split(separator: ",").compactMap { Occasion(rawValue: String($0)) }) }
        set { occasionsRaw = Occasion.allCases.filter(newValue.contains).map(\.rawValue).joined(separator: ",") }
    }

    var costPerWear: Double? { WearMath.costPerWear(price: price, wears: wearCount) }

    var piece: PlannerPiece {
        PlannerPiece(id: uid, category: category, hex: colorHex, formality: formality, warmth: warmth,
                     occasions: occasions, wearCount: wearCount, lastWorn: lastWorn, addedAt: addedAt,
                     kind: PieceKind.of(category: category, name: name, warmth: warmth, formality: formality),
                     families: PieceKind.families(category: category, name: name))
    }
}

/// Ein bewertetes Outfit (oder ein fotografiertes Einzelteil).
@Model
final class Look {
    var date: Date = Date()
    var verdict: String = ""
    var occasionRaw: String = "casual"
    var isPiece: Bool = false
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: OutfitAnalysis, occasion: Occasion, isPiece: Bool, photo: Data?) {
        self.verdict = analysis.rating.verdict
        self.occasionRaw = occasion.rawValue
        self.isPiece = isPiece
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var occasion: Occasion { Occasion(rawValue: occasionRaw) ?? .casual }
    var analysis: OutfitAnalysis? { analysisData.flatMap { try? JSONDecoder().decode(OutfitAnalysis.self, from: $0) } }
}

/// "Heute getragen": welche Teile zu welchem Anlass.
@Model
final class WearEvent {
    var date: Date = Date()
    var occasionRaw: String = "casual"
    var garmentIDsRaw: String = ""
    /// Wann die mitgezählten Teile davor zuletzt getragen wurden („Kennung:Sekunden“), damit sich der Eintrag genau
    /// zurücknehmen lässt. Leer bei alten Einträgen.
    var previousRaw: String = ""

    init(date: Date = .now, occasion: Occasion, garmentIDs: [UUID]) {
        self.date = date
        self.occasionRaw = occasion.rawValue
        self.garmentIDsRaw = garmentIDs.map(\.uuidString).joined(separator: ",")
    }

    var garmentIDs: [UUID] { garmentIDsRaw.split(separator: ",").compactMap { UUID(uuidString: String($0)) } }

    /// Vorheriger Tragetag je Teil; `Date?` ist leer, wenn das Teil vorher nie getragen war.
    var previous: [UUID: Date?] {
        get {
            var out: [UUID: Date?] = [:]
            for entry in previousRaw.split(separator: ",") {
                let parts = entry.split(separator: ":", omittingEmptySubsequences: false)
                guard parts.count == 2, let id = UUID(uuidString: String(parts[0])) else { continue }
                out.updateValue(Double(String(parts[1])).map { Date(timeIntervalSince1970: $0) }, forKey: id)
            }
            return out
        }
        set {
            previousRaw = newValue
                .map { id, date in "\(id.uuidString):" + (date.map { String($0.timeIntervalSince1970) } ?? "") }
                .sorted().joined(separator: ",")
        }
    }
}

extension Garment {
    /// Neues Bild des Teils sichern. `false`: nicht gesichert, oder das Teil wurde gelöscht, während das Foto noch vorbereitet wurde.
    @MainActor
    func store(photo data: Data?, in context: ModelContext) -> Bool {
        guard !isDeleted, modelContext != nil else { return false }
        photo = data
        return context.keep()
    }
}
