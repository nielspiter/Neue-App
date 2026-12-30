import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/antique.ts).
struct AntiqueAnalysis: Codable, Equatable {
    var isAntiqueOrArt: Bool
    var object: ObjectFacts
    var period: Period
    var reproductionRisk: String
    var authenticitySignals: [String]
    var marks: [Mark]
    var checklist: [CheckItem]
    var condition: ObjectCondition
    var value: PriceEstimate
    var appraisal: Appraisal
    var selling: SellingAdvice
    var careTips: [String]
    var searchQuery: String
    var note: String
    /// Neuere Felder (Runde 1): optional, damit früher gespeicherte Stücke lesbar bleiben.
    var identification: Identification?
    var valueConfidence: String?
    var valueBasis: String?
    var dealerPrice: DealerPrice?
    var periodReason: String?
    /// Runde 3: „Könnte auch sein“ und Wert nach Zustand.
    var alternatives: [Alternative]?
    var valueByCondition: ConditionValues?
    /// Antwort auf eine Frage des Besitzers (nur bei „Frage zum Stück“).
    var answer: String?
    /// 22.12.2026 (freiwillige Felder): wo ein sichtbarer Schaden auf dem ersten Foto liegt, und wie oft solche Stücke vorkommen.
    /// Fehlen sie, zeigt die App nichts dazu.
    var damageSpots: [DamageSpot]?
    var rarity: String?
    /// 28.12.2026 (freiwillig): was vor einem Verkauf mit einer Behörde zu klären ist (`Klaerung`).
    var clarify: [String]?

    enum CodingKeys: String, CodingKey {
        case isAntiqueOrArt = "is_antique_or_art", object, period, reproductionRisk = "reproduction_risk"
        case authenticitySignals = "authenticity_signals", marks, checklist, condition, value, appraisal, selling
        case careTips = "care_tips", searchQuery = "search_query", note
        case identification, valueConfidence = "value_confidence", valueBasis = "value_basis", dealerPrice = "dealer_price"
        case periodReason = "period_reason", alternatives, valueByCondition = "value_by_condition", answer
        case damageSpots = "damage_spots", rarity, clarify = "clarify_before_sale"
    }

    /// Brauchbar heißt: Fundstück erkannt und eine Wertspanne größer null.
    var isUsable: Bool { isAntiqueOrArt && !value.isZero }

    /// Marke erkannt, aber kein Wert zu nennen (Foto nur von der Unterseite): Ergebnis ohne Preis statt „kein Fundstück“.
    var isMarkOnly: Bool { isAntiqueOrArt && value.isZero && !marks.isEmpty }

    /// Kann gezeigt und gespeichert werden.
    var isShowable: Bool { isUsable || isMarkOnly }

    /// Schadstellen mit brauchbarem Ort (0 bis 1 im Foto), höchstens drei.
    var visibleSpots: [DamageSpot] { Array((damageSpots ?? []).filter(\.isValid).prefix(3)) }

    /// Seltenheit in Worten; `nil`, wenn unbekannt oder nicht geliefert.
    var rarityTitle: String? {
        guard let rarity, ["common", "uncommon", "rare"].contains(rarity) else { return nil }
        return T("rarity.\(rarity)")
    }
}

/// Ort eines sichtbaren Schadens im ersten Foto (Anteile der Breite und Höhe, 0 bis 1).
struct DamageSpot: Codable, Equatable, Hashable {
    var label: String
    var x: Double
    var y: Double

    var isValid: Bool { x.isFinite && y.isFinite && (0...1).contains(x) && (0...1).contains(y) && !(x == 0 && y == 0) }
}

/// Wie sicher die Bestimmung ist und woran das Stück erkannt wurde.
struct Identification: Codable, Equatable {
    var confidence: String
    var reason: String
}

/// Eine Frage des Besitzers zum Stück und die Antwort.
struct PieceQuestion: Codable, Equatable, Identifiable {
    var id = UUID()
    var question: String
    var answer: String
    var date: Date
}

/// Was das Stück sonst noch sein könnte, mit dem sichtbaren Grund.
struct Alternative: Codable, Equatable, Hashable {
    var title: String
    var why: String
}

/// Dieselbe Art Stück in drei Zuständen (sehr gut, gebraucht, beschädigt).
struct ConditionValues: Codable, Equatable {
    var veryGood: DealerPrice
    var used: DealerPrice
    var damaged: DealerPrice

    enum CodingKeys: String, CodingKey { case veryGood = "very_good", used, damaged }

    var isZero: Bool { veryGood.high <= 0 && used.high <= 0 && damaged.high <= 0 }
}

/// Was ein Händler für ein vergleichbares Stück typischerweise verlangt (Ladenpreis).
struct DealerPrice: Codable, Equatable {
    var low: Double
    var high: Double
}

/// Sicherheitsstufe in Worten: sicher, wahrscheinlich, unklar.
enum Certainty: String {
    case high, medium, low

    init(_ raw: String?) { self = Certainty(rawValue: raw ?? "") ?? .low }

    var title: String { T("certainty.\(rawValue)") }
    /// Bestimmung: höchste Stufe heißt „gut erkennbar“, nie „sicher“ oder „echt“.
    var identityTitle: String { T("certainty.identity.\(rawValue)") }
    var symbol: String {
        switch self {
        case .high: return "checkmark.circle.fill"
        case .medium: return "circle.lefthalf.filled"
        case .low: return "questionmark.circle.fill"
        }
    }
}

struct ObjectFacts: Codable, Equatable {
    var title: String
    var category: String
    var material: String
    var maker: String
    var style: String
    var origin: String

    static let categories = ["furniture", "porcelain_ceramics", "glass", "silver_metal", "painting", "print_graphic",
                             "sculpture", "clock_watch", "jewelry", "toy", "book_paper", "textile", "other"]

    var categoryTitle: String { T("cat.\(Self.categories.contains(category) ? category : "other")") }

    var categorySymbol: String {
        switch category {
        case "furniture": return "chair.lounge.fill"
        case "porcelain_ceramics": return "cup.and.saucer.fill"
        case "glass": return "wineglass.fill"
        case "silver_metal": return "fork.knife"
        case "painting": return "photo.artframe"
        case "print_graphic": return "doc.richtext.fill"
        case "sculpture": return "figure.stand"
        case "clock_watch": return "clock.fill"
        case "jewelry": return "sparkle"
        case "toy": return "teddybear.fill"
        case "book_paper": return "book.closed.fill"
        case "textile": return "scissors"
        default: return "shippingbox.fill"
        }
    }
}

struct Period: Codable, Equatable {
    var label: String
    var yearFrom: Int
    var yearTo: Int
    var confidence: String

    enum CodingKeys: String, CodingKey {
        case label, yearFrom = "year_from", yearTo = "year_to", confidence
    }

    /// Mitte der Zeitspanne, für den Zeitstrahl der Sammlung; `nil` ohne Jahresangabe.
    var midYear: Int? {
        let from = min(yearFrom, yearTo), to = max(yearFrom, yearTo)
        guard to > 0 else { return nil }
        return from > 0 ? (from + to) / 2 : to
    }
}

/// Erkannte Marke, Signatur, Stempel oder Punze.
struct Mark: Codable, Equatable, Hashable {
    var name: String
    var location: String
    var meaning: String
}

/// Ein Merkmal, das der Besitzer am Stück prüfen soll.
struct CheckItem: Codable, Equatable, Hashable, Identifiable {
    var id: String
    var title: String
    var place: String
    var why: String
    var status: String

    enum CodingKeys: String, CodingKey {
        case id, title, place = "where", why, status
    }

    var symbol: String {
        switch id {
        case "maker_mark": return "seal.fill"
        case "signature": return "signature"
        case "hallmark": return "checkmark.seal.fill"
        case "label": return "tag.fill"
        case "construction": return "hammer.fill"
        case "material": return "cube.fill"
        case "wear": return "hand.raised.fill"
        case "damage": return "bandage.fill"
        default: return "magnifyingglass"
        }
    }
}

struct ObjectCondition: Codable, Equatable {
    var grade: String
    var damages: [String]
    var summary: String

    var title: String { T("condition.\(["excellent", "good", "fair", "poor"].contains(grade) ? grade : "good")") }

    /// 1 (stark beschädigt) bis 4 (hervorragend).
    var level: Int {
        switch grade {
        case "excellent": return 4
        case "good": return 3
        case "fair": return 2
        default: return 1
        }
    }
}

struct Appraisal: Codable, Equatable {
    var recommended: Bool
    var reason: String
    var expert: String

    var expertTitle: String { T("expert.\(["auction_house", "certified_appraiser", "specialist_dealer"].contains(expert) ? expert : "none")") }
}

struct SellingAdvice: Codable, Equatable {
    var bestChannel: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case bestChannel = "best_channel", note
    }

    static let channels = ["auction_house", "online_auction", "specialist_dealer", "flea_market", "classifieds", "keep"]

    var channelTitle: String { T("channel.\(Self.channels.contains(bestChannel) ? bestChannel : "keep")") }
}

/// Wie weit der Besitzer mit einem Stück ist.
enum FindStage: Int, CaseIterable, Comparable {
    /// Von der KI eingeschätzt.
    case estimated = 0
    /// Merkmale am Stück geprüft.
    case checked = 1
    /// Belegfotos gesammelt (Mappe vollständig).
    case documented = 2
    /// Bei Gutachter, Auktionshaus oder Händler vorgelegt.
    case appraised = 3
    /// Entschieden: behalten, versichern oder verkaufen.
    case decided = 4

    static func < (lhs: FindStage, rhs: FindStage) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// Was der Besitzer mit dem Stück macht.
enum FindDecision: String, CaseIterable, Identifiable {
    case keep, insure, sell, sold
    var id: String { rawValue }
    var title: String { T("decision.\(rawValue)") }
    var symbol: String {
        switch self {
        case .keep: return "house.fill"
        case .insure: return "lock.shield.fill"
        case .sell: return "building.columns.fill"
        case .sold: return "checkmark.seal.fill"
        }
    }
}

/// Ein Fundstück mit Einschätzung, Merkmal-Prüfung und Belegfotos. Liegt nur auf dem iPhone.
@Model
final class Find {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?
    /// Belegfotos je Merkmal (Kennung → JPEG), als JSON gespeichert.
    @Attribute(.externalStorage) var evidenceData: Data?
    /// Vom Besitzer abgehakte Merkmale (Kennungen, mit Komma getrennt).
    var checkedRaw: String = ""
    var stageRaw: Int = 0
    var decisionRaw: String = ""
    /// Gehört zur Sammlung (im Flohmarkt-Modus erst nach dem Kauf).
    var inCollection: Bool = true
    /// Flohmarkt: verlangter Preis am Stand (0 = kein Flohmarkt-Fund).
    var askingPrice: Double = 0
    /// Flohmarkt: tatsächlich bezahlt (0 = nicht gekauft).
    var paidPrice: Double = 0
    /// Ergebnis eines Gutachtens, falls eingetragen (0 = keins).
    var appraisedValue: Double = 0
    /// Selbst nachgesehener Wert (z. B. bei verkauften Stücken auf eBay), ersetzt die Schätzung (0 = keiner).
    var checkedValue: Double = 0
    /// Eigene Rückmeldung zur Spanne („yes“ = passt, „no“ = passt nicht, leer = keine). Bleibt nur auf dem iPhone.
    var valueFeedback: String = ""
    /// Eigenes Regal (Ort oder Thema), leer = kein Regal.
    var shelf: String = ""
    var notes: String = ""
    /// Eigene Angaben des Besitzers (Marke, Material, Maße …), mit denen neu eingeschätzt wurde.
    var ownerFacts: String = ""
    /// Fragen des Besitzers zu diesem Stück mit den Antworten (JSON, nur auf dem Gerät).
    var questionsData: Data?
    /// Nachlass aufteilen: wer das Stück bekommt (Kennung der Person, leer = noch offen).
    var heirRaw: String = ""
    /// Nachlass aufteilen: wer sich das Stück wünscht (Kennungen, mit Komma getrennt).
    var wishRaw: String = ""
    /// Weitere Fotos derselben Einschätzung (Marke, Unterseite, Schaden), als JSON gespeichert.
    @Attribute(.externalStorage) var morePhotosData: Data?
    /// Gesichertes Beispiel-Ergebnis einer früheren Fassung: kein eigenes Stück, zählt nirgends mit (`Beispiel`).
    var beispiel: Bool = false
    /// Hinweis „Vor dem Verkauf klären“ vom Menschen aufgehoben (`Klaerung.freigabe`); leer = nicht aufgehoben.
    var klaerungRaw: String = ""

    init(analysis: AntiqueAnalysis, photo: Data?, askingPrice: Double = 0) {
        self.title = analysis.object.title
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
        self.askingPrice = askingPrice
        self.inCollection = askingPrice <= 0
    }

    /// Frisch nachgesehen; `nil`, wenn es den Eintrag nicht (mehr) gibt. Aus einem gelöschten Eintrag darf keine Seite lesen.
    static func mit(_ id: UUID?, in context: ModelContext) -> Find? {
        guard let id else { return nil }
        return try? context.fetch(FetchDescriptor<Find>(predicate: #Predicate<Find> { $0.id == id })).first
    }

    var analysis: AntiqueAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(AntiqueAnalysis.self, from: $0) }
    }

    var stage: FindStage {
        get { FindStage(rawValue: stageRaw) ?? .estimated }
        set { stageRaw = newValue.rawValue }
    }

    var decision: FindDecision? {
        get { FindDecision(rawValue: decisionRaw) }
        set { decisionRaw = newValue?.rawValue ?? "" }
    }

    var checked: Set<String> {
        get { Set(checkedRaw.split(separator: ",").map(String.init)) }
        set { checkedRaw = newValue.sorted().joined(separator: ",") }
    }

    var evidence: [String: Data] {
        get { evidenceData.flatMap { try? JSONDecoder().decode([String: Data].self, from: $0) } ?? [:] }
        set { evidenceData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    var morePhotos: [Data] {
        get { Fotoliste.lesen(morePhotosData) }
        set { morePhotosData = Fotoliste.schreiben(newValue) }
    }

    /// Fotos für „Neu einschätzen“ und Fragen, höchstens vier: das Hauptfoto, dann Belegfotos (später und gezielt aufgenommen),
    /// dann die weiteren Fotos der ersten Einschätzung.
    var sendefotos: [Data] {
        guard let photo else { return [] }
        let belege = evidence.sorted { $0.key < $1.key }.map(\.value)
        return Array(([photo] + belege + morePhotos).prefix(4))
    }

    var isFleaFind: Bool { askingPrice > 0 }

    var questions: [PieceQuestion] {
        get { questionsData.flatMap { try? JSONDecoder().decode([PieceQuestion].self, from: $0) } ?? [] }
        set { questionsData = try? JSONEncoder().encode(newValue) }
    }

    /// Belegfotos zu Merkmalen, die die jetzige Checkliste nicht mehr nennt. Sie bleiben sichtbar und lassen sich einzeln entfernen.
    var looseEvidence: [String] {
        let ids = Set(analysis?.checklist.map(\.id) ?? [])
        return evidence.keys.filter { !ids.contains($0) }.sorted()
    }

    /// Neue Einschätzung übernehmen: Ergebnis ersetzen; einen selbst vergebenen Namen, abgehakte Merkmale (soweit noch auf der Liste)
    /// und alle Belegfotos behalten. Die Rückmeldung galt der alten Spanne und fällt weg.
    func apply(_ newAnalysis: AntiqueAnalysis) {
        let renamed = analysis.map { $0.object.title != title } ?? false
        analysisData = try? JSONEncoder().encode(newAnalysis)
        // Ab jetzt eine echte Einschätzung zum eigenen Foto.
        beispiel = false
        klaerungRaw = Klaerung.nachNeuerEinschaetzung(klaerungRaw, gemeldet: newAnalysis.clarify ?? [])
        if !renamed { title = newAnalysis.object.title }
        valueFeedback = ""
        let ids = Set(newAnalysis.checklist.map(\.id))
        checked = checked.intersection(ids)
    }
}

/// Mehrere Fotos in einem Feld.
enum Fotoliste {
    static func lesen(_ data: Data?) -> [Data] { data.flatMap { try? JSONDecoder().decode([Data].self, from: $0) } ?? [] }
    static func schreiben(_ fotos: [Data]) -> Data? { fotos.isEmpty ? nil : try? JSONEncoder().encode(fotos) }
}
