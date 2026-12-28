import Foundation

/// Antwort auf die eine kurze Frage zu gelben oder braunen Stellen.
enum SpotAnswer: String, CaseIterable, Identifiable {
    /// Boden trocken, Tiere, frisch gedüngt, nichts davon (überall blass), weiß nicht.
    case dry, animals, fed, pale, unsure
    var id: String { rawValue }
}

/// Macht aus dem Befund das, wonach der Plan sich richtet. Gelb allein heißt nicht „düngen“: Trockenheit, Hundeurin und eine
/// frische Düngung sehen auf dem Foto genauso aus, und Dünger macht sie schlimmer. Darum fragt die App vorher.
struct Diagnosis: Equatable {
    /// Probleme nach Ursache, in der Reihenfolge des Befunds. „unclear“ und „fed“ haben keinen Schritt.
    let kinds: [String]
    /// Vor dem Rat fehlt die Antwort des Nutzers.
    let asks: Bool

    static func make(_ analysis: LawnAnalysis, answer: SpotAnswer?, recentlyFed: Bool = false) -> Diagnosis {
        var kinds: [String] = []
        var asks = false
        for problem in analysis.problems {
            if let kind = resolve(problem, answer: answer, recentlyFed: recentlyFed) {
                kinds.append(kind)
            } else {
                if !kinds.contains(where: { !(MainStep.taskFor[$0] ?? []).isEmpty }) { asks = true }
                kinds.append("unclear")
            }
        }
        if kinds.isEmpty && !analysis.weeds.isEmpty { kinds = ["weeds"] }
        return Diagnosis(kinds: kinds, asks: asks)
    }

    /// Ob es zu diesem Befund die Frage gibt (auch nach der Antwort, zum Ändern).
    static func canAsk(_ analysis: LawnAnalysis) -> Bool { make(analysis, answer: nil).asks }

    /// `nil` = erst fragen.
    private static func resolve(_ problem: LawnProblem, answer: SpotAnswer?, recentlyFed: Bool) -> String? {
        guard problem.kind == "yellowing" || problem.kind == "brown_patches" else { return problem.kind }
        let plausible = problem.causes.filter { $0.level != .lessLikely }
        let isUnknown = problem.causes.allSatisfy { $0.kind == nil }
        let mayHunger = isUnknown || plausible.contains { $0.kind == "nutrients" }
        switch answer {
        case .dry: return "drought"
        case .animals: return "dog_urine"
        case .fed: return "fed"
        case .unsure: return "unclear"
        case .pale:
            if mayHunger { return recentlyFed ? "fed" : "yellowing" }
            let excluded: Set<String> = ["drought", "heat", "animals", "nutrients"]
            return fromCause(plausible.first { !excluded.contains($0.kind ?? "") }?.kind)
        case nil:
            guard mayHunger else { return fromCause(plausible.first?.kind) }
            if let top = plausible.first, top.level == .likely, let kind = top.kind, kind != "nutrients" { return fromCause(kind) }
            return recentlyFed ? "fed" : nil
        }
    }

    /// Ursache im Rezept `lawn` → Problem, zu dem es einen Schritt gibt. Krankheit, Nässe und Schädlinge klärt erst die Probe.
    private static func fromCause(_ cause: String?) -> String {
        switch cause {
        case "drought", "heat": return "drought"
        case "animals": return "dog_urine"
        case "mowing": return "mowing"
        case "compaction": return "compaction"
        case "light": return "too_much_shade"
        case "wear": return "bare_patches"
        case "age": return "thatch"
        default: return "unclear"
        }
    }

    /// Diese Befunde gelten nur kurz; danach hat sich das Wetter geändert oder der Rasen erholt.
    static let shortLived: Set<String> = ["drought", "mowing", "fed"]
}
