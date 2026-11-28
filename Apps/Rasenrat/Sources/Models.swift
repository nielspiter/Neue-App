import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/lawn.ts)

struct LawnAnalysis: Codable, Equatable {
    var isLawn: Bool
    var view: String
    var photoQuality: String
    var rejectReason: String
    var headline: String
    var traits: LawnTraits
    var shareAffected: String
    var problems: [LawnProblem]
    var weeds: [Weed]
    var notFromPhoto: [String]
    var note: String

    enum CodingKeys: String, CodingKey {
        case isLawn = "is_lawn", view, photoQuality = "photo_quality", rejectReason = "reject_reason", headline, traits
        case shareAffected = "share_affected", problems, weeds, notFromPhoto = "not_from_photo", note
    }

    /// Brauchbar = Rasen oder Unkraut erkannt. Sonst kostet das Foto keine Gratis-Auswertung.
    var isUsable: Bool { isLawn && view != "none" }

    /// Nahaufnahme eines Unkrauts: Die Merkmale des Rasens zählen dann nicht für den Verlauf.
    var isWeedPhoto: Bool { view == "weed" }

    /// Aufgeräumt: höchstens drei Probleme mit je höchstens drei Ursachen (wahrscheinlichste zuerst),
    /// höchstens vier Unkräuter, Lösungen biologisch zuerst.
    var cleaned: LawnAnalysis {
        var copy = self
        copy.problems = Array(problems.prefix(3)).map { problem in
            var problem = problem
            problem.causes = Array(problem.causes
                .filter { !$0.name.isEmpty }
                .enumerated()
                .sorted { lhs, rhs in
                    lhs.element.level.rank != rhs.element.level.rank
                        ? lhs.element.level.rank > rhs.element.level.rank
                        : lhs.offset < rhs.offset
                }
                .prefix(3)
                .map { $0.element })
            return problem
        }
        copy.weeds = Array(weeds.prefix(4)).map { weed in
            var weed = weed
            weed.solutions = WeedMethod.ordered(weed.solutions.filter { !$0.step.isEmpty })
            return weed
        }
        copy.notFromPhoto = Array(notFromPhoto.filter { !$0.isEmpty }.prefix(3))
        return copy
    }
}

struct LawnTraits: Codable, Equatable {
    var density: Trait
    var color: Trait
    var moss: Trait
    var weeds: Trait

    /// In fester Reihenfolge, mit Schlüssel für Texte.
    var all: [(key: String, trait: Trait)] {
        [(key: "density", trait: density), (key: "color", trait: color), (key: "moss", trait: moss), (key: "weeds", trait: weeds)]
    }

    /// Schwächstes sichtbares Merkmal (für den Hinweis „hier anfangen“), `nil` wenn alles gut oder nicht sichtbar.
    var weakest: String? {
        let visible = all.filter { $0.trait.level != .notVisible && $0.trait.level != .good }
        return visible.min { $0.trait.level.rank < $1.trait.level.rank }?.key
    }

    var allGood: Bool { all.allSatisfy { $0.trait.level == .good } }
}

struct Trait: Codable, Equatable {
    var level: TraitLevel
    var reason: String
}

/// Stufe eines Merkmals. Bewusst keine Zahl (Messlatte A7).
enum TraitLevel: String, Codable, Equatable {
    case good, fair, weak, notVisible = "not_visible"

    /// Unbekannte Werte gelten als „nicht sichtbar“.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = TraitLevel(rawValue: raw) ?? .notVisible
    }

    var rank: Int {
        switch self {
        case .good: return 3
        case .fair: return 2
        case .weak: return 1
        case .notVisible: return 0
        }
    }

    /// Höhe des Grashalms in der Anzeige (0 bis 1).
    var height: Double {
        switch self {
        case .good: return 1
        case .fair: return 0.62
        case .weak: return 0.3
        case .notVisible: return 0.08
        }
    }
}

struct LawnProblem: Codable, Equatable, Hashable, Identifiable {
    var id: String { kind + title }
    var kind: String
    var severity: String
    var title: String
    var causes: [Cause]

    var problemKind: ProblemKind { ProblemKind(rawValue: kind) ?? .other }
    var level: Severity { Severity(rawValue: severity) ?? .low }
}

/// Eine mögliche Ursache mit Merkmal aus dem Bild und einer Probe zum Unterscheiden.
struct Cause: Codable, Equatable, Hashable {
    var name: String
    var likelihood: String
    var seen: String
    var check: String

    var level: Likelihood { Likelihood(rawValue: likelihood) ?? .possible }
}

enum Likelihood: String {
    case likely, possible, lessLikely = "less_likely"
    var rank: Int { self == .likely ? 2 : (self == .possible ? 1 : 0) }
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
        Array(solutions.enumerated()
            .sorted { lhs, rhs in
                lhs.element.kind.order != rhs.element.kind.order
                    ? lhs.element.kind.order < rhs.element.kind.order
                    : lhs.offset < rhs.offset
            }
            .prefix(4)
            .map { $0.element })
    }
}

enum Severity: String {
    case low, medium, high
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

/// Klima am Wohnort, von Hand gewählt (kein Standort). Verschiebt Frühjahr und Herbst im Kalender.
enum Climate: String, CaseIterable, Identifiable {
    case mild, normal, cold
    var id: String { rawValue }
}

struct LawnProfile: Equatable {
    var use: LawnUse
    var sun: Sun
    var soil: Soil
    var mower: Mower
    var climate: Climate
    var area: Double
    var worries: [String]

    init(answers: OnboardingAnswers) {
        use = LawnUse(rawValue: answers["use"] ?? "") ?? .family
        sun = Sun(rawValue: answers["sun"] ?? "") ?? .sunny
        soil = Soil(rawValue: answers["soil"] ?? "") ?? .unknown
        mower = Mower(rawValue: answers["mower"] ?? "") ?? .manual
        climate = Climate(rawValue: answers["climate"] ?? "") ?? .normal
        area = min(max(answers.double("area") ?? 150, 5), 20_000)
        worries = answers.list("worries").filter { $0 != "none" }
    }

    func apply(to answers: inout OnboardingAnswers) {
        answers.values["use"] = use.rawValue
        answers.values["sun"] = sun.rawValue
        answers.values["soil"] = soil.rawValue
        answers.values["mower"] = mower.rawValue
        answers.values["climate"] = climate.rawValue
        answers.values["area"] = String(Int(area))
    }
}

/// Was geprüft wird: Rasen (ganz oder eine Stelle) oder ein einzelnes Unkraut.
enum CheckMode: String {
    case lawn, weed
}

// MARK: - Gespeicherte Daten (nur auf dem iPhone)

@Model
final class LawnCheck {
    var id: UUID = UUID()
    var date: Date = Date.now
    var modeRaw: String = CheckMode.lawn.rawValue
    /// Name der Stelle („Am Zaun“); leer = ganzer Rasen.
    var spot: String = ""
    var headline: String = ""
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: LawnAnalysis, mode: CheckMode, spot: String, photo: Data?) {
        self.modeRaw = mode.rawValue
        self.spot = spot
        self.headline = analysis.headline
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var mode: CheckMode { CheckMode(rawValue: modeRaw) ?? .lawn }

    var analysis: LawnAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(LawnAnalysis.self, from: $0) }
    }

    /// Zählt für den Verlauf der Merkmale (kein Unkraut-Foto).
    var countsForTraits: Bool { mode == .lawn && !(analysis?.isWeedPhoto ?? false) }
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
