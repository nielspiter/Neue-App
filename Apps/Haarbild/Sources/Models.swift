import Foundation
import SwiftData

/// Die drei Bereiche des Kopfes, die Haarbild beobachtet (Reihenfolge = Reihenfolge der Fotos).
enum HairZone: String, CaseIterable, Codable, Identifiable {
    case hairline, top, crown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hairline: return T("zone.hairline")
        case .top: return T("zone.top")
        case .crown: return T("zone.crown")
        }
    }

    var symbol: String {
        switch self {
        case .hairline: return "person.crop.circle"
        case .top: return "circle.dashed"
        case .crown: return "tornado"
        }
    }

    /// Position des Fotos in einem Check (0 = Hauptfoto).
    var photoIndex: Int {
        switch self {
        case .hairline: return 0
        case .top: return 1
        case .crown: return 2
        }
    }

    static func title(for raw: String) -> String {
        HairZone(rawValue: raw)?.title ?? raw.capitalized
    }
}

/// Grobe Dichte-Stufe in Worten. Eine genaue Zahl aus einem Handyfoto wäre Scheingenauigkeit.
enum DensityLevel: Int, CaseIterable, Comparable {
    case veryThin = 1, thin, medium, dense

    init(_ density: Double) {
        switch density {
        case 7.5...: self = .dense
        case 5.5..<7.5: self = .medium
        case 3.5..<5.5: self = .thin
        default: self = .veryThin
        }
    }

    var title: String {
        switch self {
        case .dense: return T("level.dense")
        case .medium: return T("level.medium")
        case .thin: return T("level.thin")
        case .veryThin: return T("level.veryThin")
        }
    }

    static func < (lhs: DensityLevel, rhs: DensityLevel) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Mittlerer Wert der Stufe auf der inneren Skala: für Kopf-Figur und Pfeile, wenn die gehaltene Stufe gezeigt wird.
    var representative: Double {
        switch self {
        case .dense: return 8.5
        case .medium: return 6.5
        case .thin: return 4.5
        case .veryThin: return 2
        }
    }
}

/// Skala für das Muster: Norwood (eher männlich, 1–7) oder Ludwig (eher weiblich, 1–3).
enum HairScale: String, Codable {
    case norwood, ludwig, none

    var maxStage: Int {
        switch self {
        case .norwood: return 7
        case .ludwig: return 3
        case .none: return 0
        }
    }

    var title: String {
        switch self {
        case .norwood: return T("scale.norwood")
        case .ludwig: return T("scale.ludwig")
        case .none: return T("scale.none")
        }
    }

    /// Anzeige einer Stufe: Norwood arabisch, Ludwig römisch.
    func label(_ stage: Int) -> String {
        switch self {
        case .ludwig: return ["I", "II", "III"][min(max(stage, 1), 3) - 1]
        default: return "\(stage)"
        }
    }

    /// Kurze Beschreibung der Stufe.
    func describe(_ stage: Int) -> String {
        switch self {
        case .norwood: return T("norwood.\(min(max(stage, 1), 7))")
        case .ludwig: return T("ludwig.\(min(max(stage, 1), 3))")
        case .none: return T("scale.none.d")
        }
    }
}

/// Antwort der KI (Format: proxy/src/recipes/hair.ts).
struct HairAnalysis: Codable, Equatable {
    var usable: Bool
    var issue: String
    var confidence: String
    var scale: String
    var stageLow: Int
    var stageHigh: Int
    var densityIndex: Double
    var zones: [ZoneRating]
    var pattern: String
    var hairType: String
    var scalp: String
    var scalpNote: String
    var carePlan: [CareSuggestion]
    var changeVsPrevious: String
    var comparable: String
    var comparableNote: String
    var seeDoctor: Bool
    var doctorReason: String
    var summary: String
    var note: String
    /// Direkte Antwort auf die Frage oder Ergänzung des Nutzers ("" ohne Frage). Ältere Checks haben das Feld nicht.
    var answer: String?
    /// Zustand der Haare selbst (Glanz, Trockenheit, Bruch, Spliss), ein Satz oder "".
    var hairCondition: String?

    enum CodingKeys: String, CodingKey {
        case usable, issue, confidence, scale, zones, pattern, scalp, summary, note
        case stageLow = "stage_low", stageHigh = "stage_high", densityIndex = "density_index"
        case hairType = "hair_type", scalpNote = "scalp_note", carePlan = "care_plan"
        case changeVsPrevious = "change_vs_previous", comparable, comparableNote = "comparable_note", seeDoctor = "see_doctor", doctorReason = "doctor_reason"
        case answer, hairCondition = "hair_condition"
    }

    /// Brauchbar ist auch eine Nahaufnahme von Kopfhaut oder Längen ohne Zone (Frage zu Schuppen, Spliss ...).
    var isUsable: Bool {
        usable && issue == "none" && (hasZones || scalp != "not_visible" || !(hairCondition ?? "").isEmpty)
    }

    /// Mindestens eine Zone (Ansatz, Oberkopf, Hinterkopf) bewertet: zählt für den Verlauf.
    var hasZones: Bool { !visibleZones.isEmpty }

    /// Auswertung für sich: brauchbar, mit Zonen, vergleichbar (gleiche Regel wie `HairCheck.countsForTrend`).
    var countsForTrend: Bool { isUsable && hasZones && comparable != "no" }

    /// Fotos sind laut KI nicht gut mit dem letzten Check vergleichbar (Licht, Winkel, nasses Haar).
    var weakComparison: Bool { comparable == "no" || comparable == "partly" }

    var hairScale: HairScale { HairScale(rawValue: scale) ?? .none }

    var hasStage: Bool { hairScale != .none && stageLow >= 1 }

    /// Stufe als Text, z. B. "2–3" oder "II".
    var stageText: String {
        guard hasStage else { return "–" }
        let s = hairScale
        let low = min(stageLow, s.maxStage), high = min(max(stageHigh, stageLow), s.maxStage)
        return low == high ? s.label(low) : "\(s.label(low))–\(s.label(high))"
    }

    /// Nur sichtbare Zonen (Dichte 1 bis 10) in fester Reihenfolge.
    var visibleZones: [ZoneRating] {
        let order = HairZone.allCases.map(\.rawValue)
        return zones
            .filter { $0.density >= 1 }
            .sorted { (order.firstIndex(of: $0.zone) ?? 9) < (order.firstIndex(of: $1.zone) ?? 9) }
    }

    func density(_ zone: HairZone) -> Double? {
        visibleZones.first { $0.zone == zone.rawValue }.map { min($0.density, 10) }
    }

    /// Dichte-Index aus den Zonen (falls die KI keinen sinnvollen Wert geliefert hat).
    var index: Double {
        if densityIndex >= 1 { return min(densityIndex, 10) }
        let visible = visibleZones
        guard !visible.isEmpty else { return 0 }
        return visible.reduce(0) { $0 + min($1.density, 10) } / Double(visible.count)
    }
}

struct ZoneRating: Codable, Equatable, Identifiable {
    var id: String { zone }
    var zone: String
    var density: Double
    var comment: String
}

struct CareSuggestion: Codable, Equatable, Identifiable {
    var id: String { title }
    var title: String
    var detail: String
    /// Warum dieser Schritt, mit Bezug auf Foto, Fragebogen oder Protokoll.
    var reason: String
    var frequency: String
}

/// Ein gespeicherter Haar-Check. Fotos und Werte liegen nur auf dem iPhone.
@Model
final class HairCheck {
    var id: UUID = UUID()
    var date: Date = Date()
    /// Foto des Haaransatzes (Hauptfoto).
    @Attribute(.externalStorage) var photo: Data?
    /// Weitere Fotos in Zonen-Reihenfolge (Oberkopf, Wirbel), als JSON-Liste.
    @Attribute(.externalStorage) var extraPhotos: Data?
    var densityIndex: Double = 0
    var stageLow: Int = 0
    var stageHigh: Int = 0
    var scale: String = "none"
    var analysisData: Data?
    /// Korrektur durch die Person (`CheckCorrection`), leer = keine. Ein korrigierter Check zählt nicht für Trends.
    var correction: String = ""

    init(date: Date = .now, photo: Data?, extraPhotos: [Data] = [], analysis: HairAnalysis) {
        self.date = date
        self.photo = photo
        self.extraPhotos = extraPhotos.isEmpty ? nil : try? JSONEncoder().encode(extraPhotos)
        self.densityIndex = analysis.index
        self.stageLow = analysis.stageLow
        self.stageHigh = analysis.stageHigh
        self.scale = analysis.scale
        self.analysisData = try? JSONEncoder().encode(analysis)
    }

    /// Älteres Foto aus der Mediathek, ohne KI-Einschätzung: nur zum Ansehen und Überblenden.
    init(importedOn date: Date, photos: [HairZone: Data]) {
        self.date = date
        self.photo = photos[.hairline]
        let extras = [photos[.top] ?? Data(), photos[.crown] ?? Data()]
        let trimmed = photos[.crown] == nil ? (photos[.top] == nil ? [] : [extras[0]]) : extras
        self.extraPhotos = trimmed.isEmpty ? nil : try? JSONEncoder().encode(trimmed)
    }

    var isImported: Bool { analysisData == nil }

    /// Ein einzelnes Zonen-Foto löschen; die anderen bleiben an ihrem Platz.
    func removePhoto(_ zone: HairZone) {
        if zone == .hairline { photo = nil; return }
        var others = otherPhotos
        let index = zone.photoIndex - 1
        guard index < others.count else { return }
        others[index] = Data()
        extraPhotos = others.allSatisfy(\.isEmpty) ? nil : try? JSONEncoder().encode(others)
    }

    var photoCount: Int { HairZone.allCases.filter { zonePhoto($0) != nil }.count }

    var analysis: HairAnalysis? {
        guard let analysisData, var analysis = try? JSONDecoder().decode(HairAnalysis.self, from: analysisData) else { return nil }
        if let fix = CheckCorrection(rawValue: correction) {
            analysis.comparable = "no"
            analysis.comparableNote = fix.title
        }
        return analysis
    }

    var isCorrected: Bool { CheckCorrection(rawValue: correction) != nil }

    /// Messlatte Nr. 37: die eine Grundmenge für Verlauf, Vergleich, Diagramm, Abzeichen und Bericht.
    /// Nicht dabei: korrigierte, eingelesene (ohne Auswertung), nicht vergleichbare Checks und Nahaufnahmen ohne Zone.
    var countsForTrend: Bool { trendExclusion == nil }

    /// Warum ein Check nicht für den Verlauf zählt (Text für Zeile und Bericht), `nil` = zählt.
    var trendExclusion: String? {
        if isImported { return T("import.row") }
        if let fix = CheckCorrection(rawValue: correction) { return T("exclude.corrected", fix.title) }
        guard let analysis, analysis.isUsable else { return T("exclude.unusable") }
        if !analysis.hasZones { return T("exclude.closeUp") }
        if analysis.comparable == "no" { return T("exclude.notComparable") }
        return nil
    }

    private var otherPhotos: [Data] {
        guard let extraPhotos else { return [] }
        return (try? JSONDecoder().decode([Data].self, from: extraPhotos)) ?? []
    }

    /// Foto einer Zone, falls aufgenommen.
    func zonePhoto(_ zone: HairZone) -> Data? {
        if zone == .hairline { return photo }
        let others = otherPhotos
        let index = zone.photoIndex - 1
        guard index < others.count, !others[index].isEmpty else { return nil }
        return others[index]
    }

    func density(_ zone: HairZone) -> Double? { analysis?.density(zone) }

    func level(_ zone: HairZone) -> DensityLevel? { density(zone).map(DensityLevel.init) }

    var stageText: String { analysis?.stageText ?? "–" }
}

/// Eine Behandlung oder Pflege-Änderung mit Start (und Ende), damit man Wirkung und Zeitraum zusammen sieht.
/// Haarbild bewertet oder empfiehlt keine Behandlung, es hält nur fest.
@Model
final class Treatment {
    var id: UUID = UUID()
    var name: String = ""
    var start: Date = Date()
    var end: Date?

    init(name: String, start: Date, end: Date? = nil) {
        self.name = name
        self.start = start
        self.end = end
    }

    var isActive: Bool { end == nil }
}

/// Ein abgehakter Pflegeschritt.
@Model
final class CareLog {
    var date: Date = Date()
    var itemID: String = ""

    init(date: Date = .now, itemID: String) {
        self.date = date
        self.itemID = itemID
    }
}

extension Array where Element == CareLog {
    func inWeek(of day: Date, calendar: Calendar = .current) -> [CareLog] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: day) else { return [] }
        return filter { week.contains($0.date) }
    }

    func count(for itemID: String, inWeekOf day: Date) -> Int {
        inWeek(of: day).filter { $0.itemID == itemID }.count
    }

    func doneToday(_ itemID: String, now: Date = .now, calendar: Calendar = .current) -> Bool {
        contains { $0.itemID == itemID && calendar.isDate($0.date, inSameDayAs: now) }
    }
}

/// Was die Person an einem Ergebnis korrigiert. Die Einschätzung wird nicht verändert, aber nicht mehr verglichen.
enum CheckCorrection: String, CaseIterable, Identifiable {
    case wet, light, angle, zone

    var id: String { rawValue }
    var title: String { T("correction.\(rawValue)") }
    var symbol: String {
        switch self {
        case .wet: return "drop.fill"
        case .light: return "lightbulb.fill"
        case .angle: return "camera.rotate"
        case .zone: return "circle.grid.3x3"
        }
    }
}

extension Array where Element == HairCheck {
    /// Neuester Check, der für Vergleiche taugt (Liste neueste zuerst).
    var latestReliable: HairCheck? { first { $0.countsForTrend } }

    /// Dieselbe Grundmenge für alle Ansichten (Messlatte Nr. 37).
    var forTrend: [HairCheck] { filter(\.countsForTrend) }
}
