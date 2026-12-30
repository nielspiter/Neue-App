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
    /// Fundstellen im ersten Foto. Freiwillig: Ältere Antworten und Befunde haben das Feld nicht.
    var marks: [PhotoMark]?
    /// Die KI hat in einem freien Satz vor Gift gewarnt, ohne eine Pflanze zu nennen. Setzt nur die App.
    var mayBePoisonous: Bool?
    /// Fassung der Regeln, nach denen die App die Texte schon ersetzt hat (`withoutAllClear`).
    var checkedBy: Int?
    /// Wo die Stelle liegt, als Kennung (`LawnPlace`). Freiwillig wie `marks`.
    var place: String?

    enum CodingKeys: String, CodingKey {
        case isLawn = "is_lawn", view, photoQuality = "photo_quality", rejectReason = "reject_reason", headline, traits
        case shareAffected = "share_affected", problems, weeds, notFromPhoto = "not_from_photo", note, marks
        case mayBePoisonous = "may_be_poisonous", checkedBy = "app_checked", place
    }

    /// Brauchbar = Rasen oder Unkraut erkannt. Sonst kostet das Foto keine Gratis-Auswertung.
    var isUsable: Bool { isLawn && view != "none" }

    /// Nahaufnahme eines Unkrauts: Die Merkmale des Rasens zählen dann nicht für den Verlauf.
    var isWeedPhoto: Bool { view == "weed" }

    /// Aufgeräumt: höchstens drei Probleme mit je höchstens drei Ursachen (wahrscheinlichste zuerst),
    /// höchstens vier Unkräuter, höchstens drei Fundstellen im Bild, jede Art einmal.
    var cleaned: LawnAnalysis {
        let source = withoutAllClear
        var copy = source
        copy.problems = Array(source.problems.prefix(3)).map { problem in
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
        copy.weeds = Array(source.weeds.prefix(4))
        copy.notFromPhoto = Array(source.notFromPhoto.filter { !$0.isEmpty }.prefix(3))
        var seen = Set<PhotoMark.Kind>()
        copy.marks = marks.map { list in
            Array(list.filter { mark in
                guard let known = mark.known, (0...1).contains(mark.x), (0...1).contains(mark.y) else { return false }
                return seen.insert(known).inserted
            }.prefix(3))
        }
        return copy
    }
}

/// Eine Fundstelle im Foto: was dort zu sehen ist und wo, als Anteil der Bildbreite und -höhe (0…1, oben links = 0).
struct PhotoMark: Codable, Equatable, Hashable {
    enum Kind: String, CaseIterable {
        case shade, moss, thin, bare, weeds, yellow, brown, fungus
    }

    var kind: String
    var x: Double
    var y: Double

    /// `nil` = Art, die diese Fassung der App nicht kennt; sie wird nicht gezeigt.
    var known: Kind? { Kind(rawValue: kind) }
    var title: String { T("mark.\(kind)") }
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
    /// Art der Ursache („light“, „compaction“ …). Freiwillig: Ältere Antworten und Befunde haben das Feld nicht.
    var kind: String?
    /// Was im Foto dafür spricht, als Kennungen (`Evidence`). Freiwillig wie `kind`.
    var evidence: [String]?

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
    /// Freier Satz der KI. Er wird nie gezeigt, nur nach Warnungen durchsucht und dann geleert.
    var indicator: String
    /// Freie Schritte der KI, wie `indicator` nie gezeigt. Gezeigt wird `steps`.
    var solutions: [WeedSolution]
    /// „yes“, „possible“ oder „unknown“. Freiwillig: Ältere Antworten und Befunde haben das Feld nicht.
    var toxic: String?
    /// Kennungen: was die Pflanze über den Boden sagt (`PlantSign`) und was hilft (`Measure`). Freiwillig wie `toxic`.
    var signs: [String]?
    var measures: [String]?
}

struct WeedSolution: Codable, Equatable, Hashable {
    var method: String
    var step: String

    var kind: WeedMethod { WeedMethod(rawValue: method) ?? .care }
}

/// Art eines Lösungswegs: das Gras stärken, von Hand, dauerhafte Pflege.
enum WeedMethod: String, CaseIterable {
    case natural, byHand = "by_hand", care

}

enum Severity: String {
    case low, medium, high
}

enum ProblemKind: String, CaseIterable {
    case moss, weeds, barePatches = "bare_patches", yellowing, brownPatches = "brown_patches", fungus, grubs
    case thatch, compaction, dogUrine = "dog_urine", drought, tooMuchShade = "too_much_shade", mowing, other
}

// MARK: - Profil aus dem Fragebogen

/// Ort der Stelle im Foto. Die KI wählt nur die Kennung, der Text steht fest in der App („place.<Kennung>“).
enum LawnPlace: String, CaseIterable {
    case fence, wall, hedge, tree, path, bed, terrace, slope

    var text: String { T("place.\(rawValue)") }
}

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
    /// Antwort auf die Frage zu gelben oder braunen Stellen (`SpotAnswer`); leer = noch keine.
    var answerRaw: String = ""
    /// Der Nutzer hat bestätigt, dass seit der vorigen Düngung noch einmal gedüngt wurde; zählt nur mit der Antwort „frisch gedüngt“.
    var fedAgain: Bool = false

    init(analysis given: LawnAnalysis, mode: CheckMode, spot: String, photo: Data?) {
        let analysis = given.withoutAllClear
        self.modeRaw = mode.rawValue
        self.spot = spot
        self.headline = analysis.headline
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    /// Ein gelöschter Befund kommt genau so zurück, wie er war.
    init(_ saved: Backup.Check) {
        id = saved.id
        date = saved.date
        modeRaw = saved.mode
        spot = saved.spot
        headline = saved.headline
        analysisData = saved.analysis
        photo = saved.photo
        answerRaw = saved.answer ?? ""
        fedAgain = saved.fedAgain ?? false
    }

    var mode: CheckMode { CheckMode(rawValue: modeRaw) ?? .lawn }
    var answer: SpotAnswer? { SpotAnswer(rawValue: answerRaw) }

    var analysis: LawnAnalysis? {
        // Befunde aus älteren Fassungen werden beim Lesen nach den heutigen Regeln aufgeräumt.
        analysisData.flatMap { try? JSONDecoder().decode(LawnAnalysis.self, from: $0) }?.withoutAllClear
    }

    /// Überschrift für Listen, auch bei älteren Befunden ohne freien Satz zu einer Pflanze.
    var title: String { analysis?.headline ?? T("home.history.untitled") }

    /// Zählt für den Verlauf der Merkmale (kein Unkraut-Foto).
    var countsForTraits: Bool { mode == .lawn && !(analysis?.isWeedPhoto ?? false) }
}

/// Ein erledigter Schritt im Pflegekalender, je Jahr und Zeitfenster.
@Model
final class CareMark {
    var key: String = ""
    var date: Date = Date.now
    /// Beim Düngen: Stickstoff dieser Gabe in g je m², wie ihn die App beim Abhaken geraten hat; 0 = nicht bekannt.
    /// Bleibt fest, auch wenn sich Packung, Fläche oder Tagebuch später ändern.
    var nitrogen: Double = 0

    init(key: String, date: Date, nitrogen: Double = 0) {
        self.key = key
        self.date = date
        self.nitrogen = nitrogen
    }

    /// „feed_spring-2026“; ab dem zweiten Zeitfenster im Jahr „overseed-w1-2026“.
    static func key(_ taskID: String, _ year: Int, window: Int = 0) -> String {
        window == 0 ? "\(taskID)-\(year)" : "\(taskID)-w\(window)-\(year)"
    }
}
