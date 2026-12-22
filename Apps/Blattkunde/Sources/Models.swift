import Foundation
import SwiftData

/// Gift-Einstufung je Gruppe (Mensch/Kind, Hund, Katze). Format im Proxy unter recipes/pflanzen.ts.
enum ToxicLevel: String, Codable, CaseIterable {
    case safe, mild, toxic, unknown

    /// Unbekannte Werte aus älteren Antworten gelten als „unbekannt“ (nie als ungiftig).
    init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self)) ?? "unknown"
        self = ToxicLevel(rawValue: raw) ?? .unknown
    }

    /// Für die Gift-Ampel: alles außer „ungiftig“ zählt als Warnung.
    var warns: Bool { self != .safe }
}

struct Toxicity: Codable, Equatable {
    var humans: ToxicLevel
    var dogs: ToxicLevel
    var cats: ToxicLevel
    /// Was passiert, in einem Satz (z. B. „Saft reizt Mund und Rachen“).
    var note: String
    /// Quelle der Einstufung (z. B. ASPCA, Giftinformationszentrum).
    var source: String

    static let unknown = Toxicity(humans: .unknown, dogs: .unknown, cats: .unknown, note: "", source: "")

    init(humans: ToxicLevel, dogs: ToxicLevel, cats: ToxicLevel, note: String, source: String) {
        self.humans = humans
        self.dogs = dogs
        self.cats = cats
        self.note = note
        self.source = source
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        humans = (try? c.decode(ToxicLevel.self, forKey: .humans)) ?? .unknown
        dogs = (try? c.decode(ToxicLevel.self, forKey: .dogs)) ?? .unknown
        cats = (try? c.decode(ToxicLevel.self, forKey: .cats)) ?? .unknown
        note = (try? c.decode(String.self, forKey: .note)) ?? ""
        source = (try? c.decode(String.self, forKey: .source)) ?? ""
    }
}

struct Care: Codable, Equatable {
    /// Gießabstand in Tagen (Durchschnitt; 0 = nicht gießen, z. B. Wildpflanze).
    var waterEveryDays: Int
    var water: String
    var light: String
    var soil: String
    var temperature: String
    var fertilize: String
    /// Düngeabstand in Tagen (0 = nicht düngen / unbekannt), Prüfung 22.12. Blattkunde-P7.
    var fertilizeEveryDays: Int = 0
    /// Lichtbedarf 0–4 (wie der Lichtmesser: 0 dunkel … 4 volle Sonne), -1 = unbekannt. Blattkunde-P8.
    var lightLevel: Int = -1

    enum CodingKeys: String, CodingKey {
        case waterEveryDays = "water_every_days", water, light, soil, temperature, fertilize
        case fertilizeEveryDays = "fertilize_every_days", lightLevel = "light_level"
    }

    static let empty = Care(waterEveryDays: 0, water: "", light: "", soil: "", temperature: "", fertilize: "")

    init(waterEveryDays: Int, water: String, light: String, soil: String, temperature: String, fertilize: String,
         fertilizeEveryDays: Int = 0, lightLevel: Int = -1) {
        self.fertilizeEveryDays = fertilizeEveryDays
        self.lightLevel = lightLevel
        self.waterEveryDays = waterEveryDays
        self.water = water
        self.light = light
        self.soil = soil
        self.temperature = temperature
        self.fertilize = fertilize
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        waterEveryDays = min(max((try? c.decode(Int.self, forKey: .waterEveryDays)) ?? 0, 0), 60)
        water = (try? c.decode(String.self, forKey: .water)) ?? ""
        light = (try? c.decode(String.self, forKey: .light)) ?? ""
        soil = (try? c.decode(String.self, forKey: .soil)) ?? ""
        temperature = (try? c.decode(String.self, forKey: .temperature)) ?? ""
        fertilize = (try? c.decode(String.self, forKey: .fertilize)) ?? ""
        fertilizeEveryDays = min(max((try? c.decode(Int.self, forKey: .fertilizeEveryDays)) ?? 0, 0), 120)
        let level = (try? c.decode(Int.self, forKey: .lightLevel)) ?? -1
        lightLevel = (0...4).contains(level) ? level : -1
    }
}

struct Lookalike: Codable, Equatable, Hashable {
    var commonName: String
    var botanicalName: String
    /// Der eine Unterschied, an dem man sie auseinanderhält.
    var difference: String

    enum CodingKeys: String, CodingKey {
        case commonName = "common_name", botanicalName = "botanical_name", difference
    }
}

/// Antwort der KI beim Bestimmen (Proxy: recipes/pflanzen.ts).
/// Felder fehlertolerant: Die Demo-Datei enthält zugleich die Felder der Diagnose (ein Beispiel für beide Abläufe).
struct PlantID: Codable, Equatable {
    var isPlant: Bool
    var isFungus: Bool
    var commonName: String
    var botanicalName: String
    var family: String
    /// "high", "medium", "low"
    var confidence: String
    /// Welcher Teil die Bestimmung sicherer machen würde: none, flower, leaf_underside, whole_plant, bark, fruit.
    var needMore: String
    /// 2–4 Merkmale, an denen die Pflanze erkannt wurde (nummeriert).
    var features: [String]
    var lookalikes: [Lookalike]
    var toxicity: Toxicity
    var care: Care
    /// houseplant, garden, wild, tree, other
    var kind: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isPlant = "is_plant", isFungus = "is_fungus", commonName = "common_name", botanicalName = "botanical_name",
             family, confidence, needMore = "need_more", features, lookalikes, toxicity, care, kind, tip
    }

    init(isPlant: Bool, isFungus: Bool = false, commonName: String, botanicalName: String, family: String = "",
         confidence: String, needMore: String = "none", features: [String] = [], lookalikes: [Lookalike] = [],
         toxicity: Toxicity = .unknown, care: Care = .empty, kind: String = "other", tip: String = "") {
        self.isPlant = isPlant
        self.isFungus = isFungus
        self.commonName = commonName
        self.botanicalName = botanicalName
        self.family = family
        self.confidence = confidence
        self.needMore = needMore
        self.features = features
        self.lookalikes = lookalikes
        self.toxicity = toxicity
        self.care = care
        self.kind = kind
        self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isPlant = (try? c.decode(Bool.self, forKey: .isPlant)) ?? false
        isFungus = (try? c.decode(Bool.self, forKey: .isFungus)) ?? false
        commonName = (try? c.decode(String.self, forKey: .commonName)) ?? ""
        botanicalName = (try? c.decode(String.self, forKey: .botanicalName)) ?? ""
        family = (try? c.decode(String.self, forKey: .family)) ?? ""
        let level = (try? c.decode(String.self, forKey: .confidence)) ?? "low"
        confidence = ["high", "medium", "low"].contains(level) ? level : "low"
        needMore = (try? c.decode(String.self, forKey: .needMore)) ?? "none"
        features = Array(((try? c.decode([String].self, forKey: .features)) ?? []).prefix(4))
        lookalikes = Array(((try? c.decode([Lookalike].self, forKey: .lookalikes)) ?? []).prefix(2))
        toxicity = (try? c.decode(Toxicity.self, forKey: .toxicity)) ?? .unknown
        care = (try? c.decode(Care.self, forKey: .care)) ?? .empty
        kind = (try? c.decode(String.self, forKey: .kind)) ?? "other"
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }

    /// Brauchbar: eine Pflanze (kein Pilz) mit Namen. Nur dann zählt die Bestimmung.
    var isUsable: Bool { isPlant && !isFungus && !commonName.isEmpty }

    /// Sicherheitsstufe 1–3 (für die drei Balken).
    var confidenceLevel: Int {
        switch confidence {
        case "high": return 3
        case "medium": return 2
        default: return 1
        }
    }

    /// Unter „sicher“ bittet die App gezielt um ein weiteres Foto (Soll V1).
    var asksForMorePhotos: Bool { confidence != "high" && needMore != "none" }
}

struct Cause: Codable, Equatable, Hashable {
    var title: String
    /// "high", "medium", "low"
    var likelihood: String
    /// Woran man es prüft.
    var check: String

    var level: Int {
        switch likelihood {
        case "high": return 3
        case "medium": return 2
        default: return 1
        }
    }
}

/// Antwort der KI beim Pflanzen-Doktor (Proxy: recipes/pflanzen-doktor.ts).
struct Diagnosis: Codable, Equatable {
    var isPlant: Bool
    var plantName: String
    /// Kurzer Titel des Problems („Gelbe Blätter, braune Ränder“).
    var problem: String
    /// Das eine, das jetzt hilft.
    var quickFix: String
    var causes: [Cause]
    var steps: [String]
    /// Nach wie vielen Tagen ein Kontrollfoto sinnvoll ist (3–30).
    var recheckDays: Int
    /// "healthy", "mild", "serious"
    var severity: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isPlant = "is_plant", plantName = "plant_name", problem, quickFix = "quick_fix", causes, steps,
             recheckDays = "recheck_days", severity, tip
    }

    init(isPlant: Bool, plantName: String, problem: String, quickFix: String, causes: [Cause], steps: [String],
         recheckDays: Int, severity: String, tip: String = "") {
        self.isPlant = isPlant
        self.plantName = plantName
        self.problem = problem
        self.quickFix = quickFix
        self.causes = causes
        self.steps = steps
        self.recheckDays = recheckDays
        self.severity = severity
        self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isPlant = (try? c.decode(Bool.self, forKey: .isPlant)) ?? false
        plantName = (try? c.decode(String.self, forKey: .plantName)) ?? ""
        problem = (try? c.decode(String.self, forKey: .problem)) ?? ""
        quickFix = (try? c.decode(String.self, forKey: .quickFix)) ?? ""
        let raw = (try? c.decode([Cause].self, forKey: .causes)) ?? []
        causes = Array(raw.sorted { $0.level > $1.level }.prefix(3))
        steps = Array(((try? c.decode([String].self, forKey: .steps)) ?? []).prefix(6))
        recheckDays = min(max((try? c.decode(Int.self, forKey: .recheckDays)) ?? 7, 3), 30)
        severity = (try? c.decode(String.self, forKey: .severity)) ?? "mild"
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }

    var isUsable: Bool { isPlant && (!causes.isEmpty || severity == "healthy") }
}

/// Herbar-Beleg: jede gesicherte Bestimmung mit fortlaufender Nummer (nur auf dem Gerät).
@Model
final class Specimen {
    var number: Int = 0
    var createdAt: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data?
    /// Im Garten (mit Gieß-Plan) oder nur im Herbar.
    var inGarden: Bool = false
    /// Eigener Gießabstand (Tage). 0 = Vorschlag der KI.
    var waterEveryDaysOverride: Int = 0
    var lastWatered: Date?
    /// Eigener Name („Monstera im Flur“), leer = Name aus der Bestimmung.
    var nickname: String = ""
    var place: String = ""
    /// Pflegeverlauf (Blattkunde-P7): Gieß- und Düngetage, als JSON gespeichert, damit ältere Daten ohne Umbau weiterlaufen.
    var careLogData: Data?
    var lastFertilized: Date?
    /// Eigener Düngeabstand (Tage). 0 = Vorschlag der KI.
    var fertilizeEveryDaysOverride: Int = 0

    init(number: Int, analysis: PlantID, photo: Data?, inGarden: Bool, createdAt: Date = .now) {
        self.number = number
        self.createdAt = createdAt
        self.photo = photo
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.inGarden = inGarden
        self.lastWatered = inGarden ? createdAt : nil
    }

    var analysis: PlantID? { analysisData.flatMap { try? JSONDecoder().decode(PlantID.self, from: $0) } }

    var displayName: String {
        if !nickname.isEmpty { return nickname }
        return analysis?.commonName ?? ""
    }

    var waterEveryDays: Int {
        waterEveryDaysOverride > 0 ? waterEveryDaysOverride : (analysis?.care.waterEveryDays ?? 0)
    }

    var fertilizeEveryDays: Int {
        fertilizeEveryDaysOverride > 0 ? fertilizeEveryDaysOverride : (analysis?.care.fertilizeEveryDays ?? 0)
    }

    var careLog: [CareEvent] {
        get { careLogData.flatMap { try? JSONDecoder().decode([CareEvent].self, from: $0) } ?? [] }
        set { careLogData = try? JSONEncoder().encode(Array(newValue.sorted { $0.date > $1.date }.prefix(200))) }
    }
}

/// Ein Eintrag im Pflegeverlauf.
struct CareEvent: Codable, Equatable, Identifiable {
    enum Kind: String, Codable { case water, fertilize }
    var kind: Kind
    var date: Date
    var id: String { "\(kind.rawValue)-\(date.timeIntervalSince1970)" }
}

/// Fall des Pflanzen-Doktors mit Nachkontrolle.
@Model
final class DoctorCase {
    var number: Int = 0
    var createdAt: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var diagnosisData: Data?
    var recheckAt: Date?
    var closedAt: Date?
    /// Kontrollfoto der Nachkontrolle (Blattkunde-P5): zweites Foto mit Datum, vorher/nachher im Fall.
    @Attribute(.externalStorage) var followUpPhoto: Data?
    var followUpAt: Date?
    /// Abgehakte Schritte (Nummern, durch Komma getrennt), Blattkunde-D6.
    var doneStepsRaw: String = ""

    var doneSteps: Set<Int> {
        get { Set(doneStepsRaw.split(separator: ",").compactMap { Int($0) }) }
        set { doneStepsRaw = newValue.sorted().map(String.init).joined(separator: ",") }
    }

    init(number: Int, diagnosis: Diagnosis, photo: Data?, createdAt: Date = .now) {
        self.number = number
        self.createdAt = createdAt
        self.photo = photo
        self.diagnosisData = try? JSONEncoder().encode(diagnosis)
        self.recheckAt = Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: createdAt)
    }

    var diagnosis: Diagnosis? { diagnosisData.flatMap { try? JSONDecoder().decode(Diagnosis.self, from: $0) } }
    var isOpen: Bool { closedAt == nil }
}
