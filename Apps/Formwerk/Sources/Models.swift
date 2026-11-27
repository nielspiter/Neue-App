import Foundation
import SwiftData

/// Muskelgruppen, die die KI bewertet.
enum BodyRegion: String, CaseIterable, Codable {
    case shoulders, chest, back, arms, core, legs, glutes

    /// Auswahl im Fragebogen (Gesäß zählt dort zu den Beinen).
    static let selectable: [BodyRegion] = [.shoulders, .chest, .back, .arms, .core, .legs]

    var title: String {
        switch self {
        case .shoulders: return T("region.shoulders")
        case .chest: return T("region.chest")
        case .back: return T("region.back")
        case .arms: return T("region.arms")
        case .core: return T("region.core")
        case .legs: return T("region.legs")
        case .glutes: return T("region.glutes")
        }
    }

    var symbol: String {
        switch self {
        case .shoulders: return "figure.arms.open"
        case .chest: return "figure.strengthtraining.traditional"
        case .back: return "figure.rower"
        case .arms: return "dumbbell.fill"
        case .core: return "figure.core.training"
        case .legs: return "figure.step.training"
        case .glutes: return "figure.cross.training"
        }
    }

    static func title(for raw: String) -> String {
        BodyRegion(rawValue: raw)?.title ?? raw.capitalized
    }

    static func symbol(for raw: String) -> String {
        BodyRegion(rawValue: raw)?.symbol ?? "figure.stand"
    }
}

/// Antwort der KI (Format: proxy/src/recipes/physique.ts).
struct PhysiqueAnalysis: Codable, Equatable {
    var usable: Bool
    var issue: String
    var bodyFat: BodyFatRange
    var confidence: String
    var summary: String
    var regions: [RegionRating]
    var strengths: [String]
    var focus: [FocusArea]
    var posture: String
    var changeVsPrevious: String
    var wellbeingFlag: Bool
    var note: String

    enum CodingKeys: String, CodingKey {
        case usable, issue, bodyFat = "body_fat", confidence, summary, regions, strengths, focus, posture
        case changeVsPrevious = "change_vs_previous", wellbeingFlag = "wellbeing_flag", note
    }

    /// Ergebnis zählt nur, wenn ein Mensch gut erkennbar war und eine Spanne geliefert wurde.
    var isUsable: Bool { usable && issue == "none" && bodyFat.high > 0 }

    /// Nur sichtbare Bereiche (Bewertung 1 bis 10), in fester Reihenfolge.
    var visibleRegions: [RegionRating] {
        let order = BodyRegion.allCases.map(\.rawValue)
        return regions
            .filter { $0.score >= 1 }
            .sorted { (order.firstIndex(of: $0.region) ?? 99) < (order.firstIndex(of: $1.region) ?? 99) }
    }

    /// Durchschnitt der sichtbaren Bereiche, 0 bis 10 ("Form-Index").
    var formIndex: Double {
        let visible = visibleRegions
        guard !visible.isEmpty else { return 0 }
        return visible.reduce(0) { $0 + min($1.score, 10) } / Double(visible.count)
    }
}

struct BodyFatRange: Codable, Equatable {
    var low: Double
    var high: Double

    var mid: Double { (low + high) / 2 }
    var text: String { "\(Int(low.rounded()))–\(Int(high.rounded())) %" }
}

struct RegionRating: Codable, Equatable, Identifiable {
    var id: String { region }
    var region: String
    var score: Double
    var comment: String
}

struct FocusArea: Codable, Equatable, Identifiable {
    var id: String { region }
    var region: String
    var why: String
    var exercises: [String]
}

/// Ein gespeicherter Check-in. Fotos und Werte liegen nur auf dem iPhone.
@Model
final class CheckIn {
    var id: UUID = UUID()
    var date: Date = Date()
    @Attribute(.externalStorage) var photo: Data?
    @Attribute(.externalStorage) var extraPhotos: Data?
    var bfLow: Double = 0
    var bfHigh: Double = 0
    var formIndex: Double = 0
    /// 0 = nicht eingetragen.
    var weightKg: Double = 0
    var analysisData: Data?

    init(date: Date = .now, photo: Data?, extraPhotos: [Data] = [], analysis: PhysiqueAnalysis, weightKg: Double = 0) {
        self.date = date
        self.photo = photo
        self.extraPhotos = extraPhotos.isEmpty ? nil : try? JSONEncoder().encode(extraPhotos)
        self.bfLow = analysis.bodyFat.low
        self.bfHigh = analysis.bodyFat.high
        self.formIndex = analysis.formIndex
        self.weightKg = weightKg
        self.analysisData = try? JSONEncoder().encode(analysis)
    }

    var analysis: PhysiqueAnalysis? {
        guard let analysisData else { return nil }
        return try? JSONDecoder().decode(PhysiqueAnalysis.self, from: analysisData)
    }

    var otherPhotos: [Data] {
        guard let extraPhotos else { return [] }
        return (try? JSONDecoder().decode([Data].self, from: extraPhotos)) ?? []
    }

    var bodyFat: BodyFatRange { BodyFatRange(low: bfLow, high: bfHigh) }

    func score(for region: String) -> Double? {
        analysis?.regions.first { $0.region == region && $0.score >= 1 }?.score
    }
}

/// Eine erledigte Trainingseinheit.
@Model
final class Workout {
    var date: Date = Date()
    /// Komma-Liste der trainierten Bereiche (kann leer sein).
    var focus: String = ""

    init(date: Date = .now, focus: [String] = []) {
        self.date = date
        self.focus = focus.joined(separator: ",")
    }
}

extension Array where Element == Workout {
    func inWeek(of day: Date, calendar: Calendar = .current) -> [Workout] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: day) else { return [] }
        return filter { week.contains($0.date) }
    }
}
