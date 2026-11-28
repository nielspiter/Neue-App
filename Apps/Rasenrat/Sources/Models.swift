import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/lawn.ts)

struct LawnAnalysis: Codable, Equatable {
    var isLawn: Bool
    var view: String
    var photoQuality: String
    var confidence: String
    var headline: String
    var scores: LawnScores
    var grassHeight: String
    var problems: [LawnProblem]
    var weeds: [Weed]
    var seasonTip: String
    var nextSteps: [String]
    var note: String

    enum CodingKeys: String, CodingKey {
        case isLawn = "is_lawn", view, photoQuality = "photo_quality", confidence, headline, scores
        case grassHeight = "grass_height", problems, weeds, seasonTip = "season_tip", nextSteps = "next_steps", note
    }

    /// Brauchbar = Rasen oder Unkraut erkannt. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isLawn && view != "none" }

    /// Nahaufnahme eines Unkrauts: Die Rasen-Note zählt dann nicht für den Verlauf.
    var isWeedPhoto: Bool { view == "weed" }

    /// Aufgeräumt: Teilnoten 0 bis 10, höchstens vier Probleme und Unkräuter, Lösungen biologisch zuerst.
    var cleaned: LawnAnalysis {
        var copy = self
        copy.scores = scores.clamped
        copy.problems = Array(problems.prefix(4)).map { problem in
            var problem = problem
            problem.fix = Array(problem.fix.filter { !$0.isEmpty }.prefix(4))
            return problem
        }
        copy.weeds = Array(weeds.prefix(4)).map { weed in
            var weed = weed
            weed.solutions = WeedMethod.ordered(weed.solutions.filter { !$0.step.isEmpty })
            return weed
        }
        copy.nextSteps = Array(nextSteps.filter { !$0.isEmpty }.prefix(3))
        return copy
    }
}

struct LawnScores: Codable, Equatable {
    var density: Int
    var color: Int
    var evenness: Int
    var weedFree: Int
    var mossFree: Int

    enum CodingKeys: String, CodingKey {
        case density, color, evenness, weedFree = "weed_free", mossFree = "moss_free"
    }

    var clamped: LawnScores {
        func c(_ v: Int) -> Int { min(max(v, 0), 10) }
        return LawnScores(density: c(density), color: c(color), evenness: c(evenness), weedFree: c(weedFree), mossFree: c(mossFree))
    }
}

struct LawnProblem: Codable, Equatable, Hashable, Identifiable {
    var id: String { kind + title }
    var kind: String
    var severity: String
    var title: String
    var cause: String
    var otherCauses: [String]
    var fix: [String]

    enum CodingKeys: String, CodingKey {
        case kind, severity, title, cause, otherCauses = "other_causes", fix
    }

    var problemKind: ProblemKind { ProblemKind(rawValue: kind) ?? .other }
    var level: Severity { Severity(rawValue: severity) ?? .low }
}

struct Weed: Codable, Equatable, Hashable, Identifiable {
    var id: String { name }
    var name: String
    var botanical: String
    var confidence: String
    var spread: String
    var indicator: String
    var solutions: [WeedSolution]
}

struct WeedSolution: Codable, Equatable, Hashable {
    var method: String
    var step: String

    var kind: WeedMethod { WeedMethod(rawValue: method) ?? .care }
}

/// Reihenfolge der Lösungswege: biologisch zuerst, dann von Hand, dann dauerhafte Pflege.
enum WeedMethod: String, CaseIterable {
    case natural, byHand = "by_hand", care

    var symbol: String {
        switch self {
        case .natural: return "leaf.fill"
        case .byHand: return "hand.raised.fill"
        case .care: return "arrow.triangle.2.circlepath"
        }
    }

    var order: Int { WeedMethod.allCases.firstIndex(of: self) ?? 0 }

    static func ordered(_ solutions: [WeedSolution]) -> [WeedSolution] {
        solutions.enumerated()
            .sorted { lhs, rhs in
                lhs.element.kind.order != rhs.element.kind.order
                    ? lhs.element.kind.order < rhs.element.kind.order
                    : lhs.offset < rhs.offset
            }
            .prefix(4)
            .map { $0.element }
    }
}

enum Severity: String, Comparable {
    case low, medium, high
    var rank: Int { self == .high ? 2 : (self == .medium ? 1 : 0) }
    static func < (lhs: Severity, rhs: Severity) -> Bool { lhs.rank < rhs.rank }
}

enum ProblemKind: String, CaseIterable {
    case moss, weeds, barePatches = "bare_patches", yellowing, brownPatches = "brown_patches", fungus, grubs
    case thatch, compaction, dogUrine = "dog_urine", drought, tooMuchShade = "too_much_shade", mowing, other

    var symbol: String {
        switch self {
        case .moss: return "aqi.medium"
        case .weeds: return "camera.macro"
        case .barePatches: return "circle.dashed"
        case .yellowing, .brownPatches, .dogUrine: return "drop.halffull"
        case .fungus: return "circle.hexagongrid.fill"
        case .grubs: return "ladybug.fill"
        case .thatch: return "line.3.horizontal.decrease"
        case .compaction: return "square.stack.3d.down.forward.fill"
        case .drought: return "sun.max.fill"
        case .tooMuchShade: return "cloud.sun.fill"
        case .mowing: return "scissors"
        case .other: return "questionmark.circle"
        }
    }
}

// MARK: - Profil aus dem Fragebogen

enum LawnUse: String, CaseIterable, Identifiable {
    case ornamental, family, shade, new
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .ornamental: return "sparkles"
        case .family: return "figure.and.child.holdinghands"
        case .shade: return "tree.fill"
        case .new: return "leaf.arrow.triangle.circlepath"
        }
    }
}

enum Sun: String, CaseIterable, Identifiable {
    case sunny, partial, shady
    var id: String { rawValue }
}

enum Soil: String, CaseIterable, Identifiable {
    case loam, sand, clay, unknown
    var id: String { rawValue }
}

enum Mower: String, CaseIterable, Identifiable {
    case manual, robot
    var id: String { rawValue }
}

struct LawnProfile: Equatable {
    var use: LawnUse
    var sun: Sun
    var soil: Soil
    var mower: Mower
    var area: Double
    var worries: [String]

    init(answers: OnboardingAnswers) {
        use = LawnUse(rawValue: answers["use"] ?? "") ?? .family
        sun = Sun(rawValue: answers["sun"] ?? "") ?? .sunny
        soil = Soil(rawValue: answers["soil"] ?? "") ?? .unknown
        mower = Mower(rawValue: answers["mower"] ?? "") ?? .manual
        area = min(max(answers.double("area") ?? 150, 5), 20_000)
        worries = answers.list("worries").filter { $0 != "none" }
    }

    func apply(to answers: inout OnboardingAnswers) {
        answers.values["use"] = use.rawValue
        answers.values["sun"] = sun.rawValue
        answers.values["soil"] = soil.rawValue
        answers.values["mower"] = mower.rawValue
        answers.values["area"] = String(Int(area))
    }
}

/// Was geprüft wird: ganzer Rasen oder ein einzelnes Unkraut.
enum CheckMode: String {
    case lawn, weed
}

// MARK: - Gespeicherte Daten (nur auf dem iPhone)

@Model
final class LawnCheck {
    var id: UUID = UUID()
    var date: Date = Date.now
    var modeRaw: String = CheckMode.lawn.rawValue
    var score: Int = 0
    var headline: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: LawnAnalysis, mode: CheckMode, photo: Data?) {
        self.modeRaw = mode.rawValue
        self.score = LawnGrade.score(analysis.scores)
        self.headline = analysis.headline
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var mode: CheckMode { CheckMode(rawValue: modeRaw) ?? .lawn }

    var analysis: LawnAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(LawnAnalysis.self, from: $0) }
    }

    /// Zählt für die Rasen-Note (kein Unkraut-Foto).
    var countsForGrade: Bool { mode == .lawn && !(analysis?.isWeedPhoto ?? false) }
}

/// Ein erledigter Schritt im Pflegekalender, je Jahr.
@Model
final class CareMark {
    var key: String = ""
    var date: Date = Date.now

    init(taskID: String, year: Int) {
        self.key = CareMark.key(taskID, year)
    }

    static func key(_ taskID: String, _ year: Int) -> String { "\(taskID)-\(year)" }
}
