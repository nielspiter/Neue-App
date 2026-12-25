import Foundation
import SwiftData
import PhotoCore

/// Antwort der KI (Format im Proxy unter recipes/mold.ts).
struct MoldAnalysis: Codable, Equatable {
    var isWallIssue: Bool
    var finding: Finding
    var moldLikely: Bool
    var areaCm2: Double
    var depth: String
    var surface: String
    var causes: [CauseEstimate]
    var urgency: String
    var healthNote: String
    var immediateSteps: [String]
    var removal: Removal
    var professional: Professional
    var tenantNote: String
    var defectDescription: String
    var recheckDays: Int
    var confidence: String
    var note: String
    /// Was es stattdessen sein könnte, mit Unterscheidungsmerkmal (fehlt bei älteren Befunden).
    var alternativesRaw: [Alternative]?
    /// Fläche vom Nutzer nachgemessen (nicht von der KI). Fehlt bei älteren Befunden.
    var measuredRaw: Bool?
    /// Welches Foto noch fehlt, damit die Einschätzung sicherer wird (fehlt bei älteren Befunden).
    var missingPhotoRaw: String?
    /// Antwort auf eine Rückfrage zum Befund (fehlt ohne Rückfrage).
    var answerRaw: String?
    var answer: String { answerRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }
    var missingPhoto: String { missingPhotoRaw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" }

    enum CodingKeys: String, CodingKey {
        case alternativesRaw = "alternatives", measuredRaw = "measured_by_user", missingPhotoRaw = "missing_photo", answerRaw = "answer"
        case isWallIssue = "is_wall_issue", finding, moldLikely = "mold_likely", areaCm2 = "area_cm2", depth, surface
        case causes, urgency, healthNote = "health_note", immediateSteps = "immediate_steps", removal, professional
        case tenantNote = "tenant_note", defectDescription = "defect_description", recheckDays = "recheck_days"
        case confidence, note
    }

    /// Brauchbar heißt: Es ist wirklich eine Stelle an Wand, Decke, Fenster oder Fuge zu sehen.
    var isUsable: Bool { isWallIssue }

    var kind: FindingKind { FindingKind(rawValue: finding.kind) ?? .other }
    var aiUrgency: Urgency { Urgency(rawValue: urgency) ?? .actSoon }
    var isIntoMaterial: Bool { depth == "into_material" }
    /// Fläche mit Zollstock nachgemessen: dann gilt die Zahl, nicht die Spanne.
    var isMeasured: Bool { measuredRaw == true }
    /// Könnte die Fläche über der Grenze liegen? Bei gemessener Fläche zählt nur die Zahl.
    var mayExceedAreaLimit: Bool { !isMeasured && AreaText.mayExceedLimit(areaCm2) }

    /// Nachgemessene Größe übernehmen (Breite mal Höhe in Zentimetern).
    mutating func setMeasured(widthCm: Double, heightCm: Double) {
        areaCm2 = max(0, widthCm) * max(0, heightCm)
        measuredRaw = true
    }
    /// Andere mögliche Erklärungen, ohne die Hauptantwort selbst.
    var alternatives: [Alternative] { (alternativesRaw ?? []).filter { $0.kind != finding.kind && !$0.tellApart.isEmpty } }
}

struct Alternative: Codable, Equatable, Hashable {
    var kind: String
    var tellApart: String

    enum CodingKeys: String, CodingKey { case kind, tellApart = "tell_apart" }

    var findingKind: FindingKind { FindingKind(rawValue: kind) ?? .other }
}

struct Finding: Codable, Equatable {
    var kind: String
    var title: String
    var summary: String
    var look: String
}

struct CauseEstimate: Codable, Equatable, Hashable {
    var cause: String
    var likelihood: Int
    var reason: String
}

struct Removal: Codable, Equatable {
    var diyOk: Bool
    var steps: [String]
    var materials: [String]
    var avoid: [String]

    enum CodingKeys: String, CodingKey { case diyOk = "diy_ok", steps, materials, avoid }
}

struct Professional: Codable, Equatable {
    var needed: Bool
    var trade: String
    var reason: String
}

/// Was auf dem Foto zu sehen ist.
enum FindingKind: String, CaseIterable {
    case mold, dampStain = "damp_stain", condensation, efflorescence, waterDamage = "water_damage", crack
    case paintDamage = "paint_damage", other

    var title: String { T("kind.\(rawValue)") }
    /// Mit Vorbehalt, wie es nach außen geht: „Verdacht auf Schimmel“, „Vermutlich Feuchtefleck“ (Nr. 37, kein Gutachten).
    var suspectedTitle: String { T("kind.suspected.\(rawValue)") }

    var symbol: String {
        switch self {
        case .mold: return "allergens.fill"
        case .dampStain: return "drop.circle.fill"
        case .condensation: return "humidity.fill"
        case .efflorescence: return "snowflake"
        case .waterDamage: return "drop.triangle.fill"
        case .crack: return "bolt.horizontal.fill"
        case .paintDamage: return "paintbrush.pointed.fill"
        case .other: return "questionmark.square.dashed"
        }
    }
}

/// Wie dringend: drei Stufen, die die App selbst nachschärft (siehe `Rules`).
enum Urgency: String, CaseIterable, Comparable {
    case observe
    case actSoon = "act_soon"
    case actNow = "act_now"

    var rank: Int { Urgency.allCases.firstIndex(of: self) ?? 1 }
    static func < (lhs: Urgency, rhs: Urgency) -> Bool { lhs.rank < rhs.rank }

    var title: String { T("urg.\(rawValue)") }
    var detail: String { T("urg.\(rawValue).d") }
}

/// Mögliche Ursachen.
enum Cause: String, CaseIterable {
    case ventilation, thermalBridge = "thermal_bridge", leak, risingDamp = "rising_damp", newBuilding = "new_building", other

    var title: String { T("cause.\(rawValue)") }
    var fix: String { T("cause.\(rawValue).fix") }

    var symbol: String {
        switch self {
        case .ventilation: return "wind"
        case .thermalBridge: return "thermometer.snowflake"
        case .leak: return "drop.fill"
        case .risingDamp: return "arrow.up.to.line"
        case .newBuilding: return "building.2.crop.circle"
        case .other: return "questionmark.circle"
        }
    }

    /// Ursachen, bei denen richtiges Lüften und Heizen der wichtigste Hebel ist.
    var airingHelps: Bool { [.ventilation, .thermalBridge, .newBuilding].contains(self) }
}

/// Räume für die Stellen.
enum Room: String, CaseIterable, Identifiable {
    case bedroom, living, kids, bathroom, kitchen, hallway, basement, other
    var id: String { rawValue }
    var title: String { T("room.\(rawValue)") }
    /// Am Satzanfang: „Im Bad“, „In der Küche“, „An einer Stelle“.
    var inRoom: String { T("room.in.\(rawValue)") }

    var symbol: String {
        switch self {
        case .bedroom: return "bed.double.fill"
        case .living: return "sofa.fill"
        case .kids: return "teddybear.fill"
        case .bathroom: return "shower.fill"
        case .kitchen: return "frying.pan.fill"
        case .hallway: return "door.left.hand.open"
        case .basement: return "stairs"
        case .other: return "square.dashed"
        }
    }

    /// Englischer Name für die KI (nichts Persönliches).
    var aiName: String {
        switch self {
        case .bedroom: return "bedroom"
        case .living: return "living room"
        case .kids: return "children's room"
        case .bathroom: return "bathroom"
        case .kitchen: return "kitchen"
        case .hallway: return "hallway"
        case .basement: return "basement"
        case .other: return "other room"
        }
    }
}

/// Eine Stelle in der Wohnung, die man über die Zeit beobachtet. Liegt nur auf dem iPhone.
@Model
final class Spot {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var roomRaw: String = "other"
    /// Eigene Bezeichnung, z. B. "Ecke hinter dem Schrank".
    var label: String = ""
    var kindRaw: String = "other"
    /// Antworten im Ursachen-Check, z. B. "outer_wall:y,laundry:n".
    var causeAnswersRaw: String = ""
    /// Von Hand erledigte Schritte des Fahrplans.
    var doneStepsRaw: String = ""
    var landlordNotifiedAt: Date?
    var nextCheckAt: Date?
    var resolvedAt: Date?
    /// Will der Nutzer für diese Stelle an das Kontrollfoto erinnert werden?
    var remindsMe: Bool = true
    /// Eigene Fassung der Mängelanzeige (leer = Vorlage), mit gewählter Frist und dem Datum, das dafür im Text steht.
    var letterDraft: String = ""
    var letterDays: Int = 14
    var letterDeadline: String = ""
    @Relationship(deleteRule: .cascade, inverse: \SpotCheck.spot) var checks: [SpotCheck] = []

    init(room: Room, label: String, kind: FindingKind) {
        self.roomRaw = room.rawValue
        self.label = label
        self.kindRaw = kind.rawValue
    }

    var room: Room { Room(rawValue: roomRaw) ?? .other }
    var kind: FindingKind { FindingKind(rawValue: kindRaw) ?? .other }
    var isResolved: Bool { resolvedAt != nil }

    var title: String { label.isEmpty ? room.title : "\(room.title) · \(label)" }
    /// Nur die Stelle, wenn der Raum schon dasteht; ohne eigenen Namen die Art mit Vorbehalt.
    var name: String { label.isEmpty ? kind.suspectedTitle : label }

    /// „Wirkt größer als am 18. Dez.“ für Listen; bei einem Foto „Erst ein Foto“.
    var trendLine: String {
        let points = timeline
        guard points.count >= 2 else { return T("spots.trend.single") }
        let before = points[points.count - 2]
        return Growth.compare(before.sample, points[points.count - 1].sample).sentence(before.date.shortDay)
    }

    /// Alle Fotos, ältestes zuerst.
    var timeline: [SpotCheck] { checks.sorted { $0.date < $1.date } }
    var first: SpotCheck? { timeline.first }
    var latest: SpotCheck? { timeline.last }
    var latestAnalysis: MoldAnalysis? { latest?.analysis }
    /// Befunde aller Fotos vor dem neuesten.
    var earlierAnalyses: [MoldAnalysis] { timeline.dropLast().compactMap(\.analysis) }
    var allAnalyses: [MoldAnalysis] { timeline.compactMap(\.analysis) }

    var trend: Growth.Trend {
        let points = timeline
        guard points.count >= 2 else { return .unknown }
        return Growth.compare(points[points.count - 2].sample, points[points.count - 1].sample).trend
    }

    /// Erstes gegen letztes Foto (für die Mängelanzeige).
    var trendSinceFirst: Growth.Comparison? {
        guard checks.count >= 2, let first, let latest else { return nil }
        return Growth.compare(first.sample, latest.sample)
    }

    var causeAnswers: [String: CauseCheck.Answer] {
        get { CauseCheck.decode(causeAnswersRaw) }
        set { causeAnswersRaw = CauseCheck.encode(newValue) }
    }

    /// Die Stelle ist wieder da: Fachleute und Entfernen stehen neu an.
    func reopen() {
        guard isResolved else { return }
        resolvedAt = nil
        doneSteps = []
    }

    /// Ein einzelnes Foto entfernen. Das letzte Foto bleibt immer; dann wird die ganze Stelle gelöscht.
    func remove(_ check: SpotCheck, from context: ModelContext) {
        guard checks.count >= 2 else { return }
        checks.removeAll { $0.id == check.id }
        context.delete(check)
        if let kind = latestAnalysis?.kind { kindRaw = kind.rawValue }
    }

    var doneSteps: Set<String> {
        get { Set(doneStepsRaw.split(separator: ",").map(String.init)) }
        set { doneStepsRaw = newValue.sorted().joined(separator: ",") }
    }

    /// Ursachen nach KI-Einschätzung und eigenem Check, wahrscheinlichste zuerst.
    var rankedCauses: [CauseCheck.Ranked] {
        CauseCheck.rank(ai: latestAnalysis?.causes ?? [], answers: causeAnswers)
    }

    var isCheckDue: Bool {
        guard !isResolved, let nextCheckAt else { return false }
        return Calendar.current.startOfDay(for: nextCheckAt) <= Calendar.current.startOfDay(for: .now)
    }
}

/// Ein Foto einer Stelle mit Einschätzung.
@Model
final class SpotCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    var analysisData: Data?
    var areaCm2: Double = 0
    /// Umriss, den der Nutzer selbst um den Fleck gezogen hat (`Outline.encoded`); fehlt bei älteren Fotos.
    var outlineRaw: String?
    var spot: Spot?

    init(analysis: MoldAnalysis, photo: Data?, date: Date = .now, outline: Outline? = nil) {
        self.date = date
        self.photo = photo
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.areaCm2 = max(0, analysis.areaCm2)
        self.outlineRaw = outline?.encoded
    }

    var outline: Outline? {
        get { Outline(encoded: outlineRaw) }
        set { outlineRaw = newValue?.encoded }
    }

    var sample: Growth.Sample { Growth.Sample(areaCm2: areaCm2, measured: isMeasured, outline: outline) }

    /// Später nachgemessen: Die eigene Messung ersetzt die Schätzung aus dem Foto, auch für die Regeln.
    func setMeasured(widthCm: Double, heightCm: Double) {
        guard var changed = analysis else { return }
        changed.setMeasured(widthCm: widthCm, heightCm: heightCm)
        analysisData = try? JSONEncoder().encode(changed)
        areaCm2 = changed.areaCm2
    }

    var analysis: MoldAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(MoldAnalysis.self, from: $0) }
    }

    /// Fläche mit dem Zollstock nachgemessen (sonst aus dem Foto geschätzt).
    var isMeasured: Bool { analysis?.isMeasured ?? false }
    /// Herkunft der Fläche: „selbst gemessen“ oder „aus dem Foto geschätzt“.
    var areaSource: String { isMeasured ? T("area.source.self") : T("area.source.photo") }
    /// Fläche mit Herkunft: geschätzt „etwa 900 cm²“, gemessen „900 cm²“.
    var areaText: String { AreaText.label(areaCm2, measured: isMeasured) }
}

/// Ein Messwert vom Hygrometer (Luftfeuchte und Temperatur).
@Model
final class ClimateReading {
    var id: UUID = UUID()
    var date: Date = Date()
    var roomRaw: String = "living"
    var humidity: Double = 50
    var temperature: Double = 20

    init(room: Room, humidity: Double, temperature: Double, date: Date = .now) {
        self.roomRaw = room.rawValue
        self.humidity = humidity
        self.temperature = temperature
        self.date = date
    }

    var room: Room { Room(rawValue: roomRaw) ?? .other }
}
