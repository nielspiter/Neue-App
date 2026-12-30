import Foundation
import PhotoCore

/// Die Antworten aus dem Fragebogen als kleiner Aufschlag auf die Kombis, alles auf dem iPhone. Anlass und Wetter gehen
/// immer vor: Der Aufschlag ordnet nur unter Kombis, die gleich gut passen. Ohne Antwort ändert sich nichts.
struct Taste: Equatable {
    var style: String? = nil
    var colors: Set<String> = []
    var goal: String? = nil

    init(style: String? = nil, colors: Set<String> = [], goal: String? = nil) {
        self.style = style
        self.colors = colors
        self.goal = goal
    }

    init(_ answers: OnboardingAnswers) {
        self.init(style: answers["style"], colors: Set(answers.list("colors")), goal: answers["goal"])
    }

    /// Die Farbgruppen aus dem Fragebogen, zu denen eine Farbe gehört.
    static func families(_ hex: String) -> Set<String> {
        guard let c = ColorHarmony.hsb(hex: hex) else { return [] }
        var out = Set<String>()
        if ColorHarmony.isNeutral(c) && !(c.brightness < 0.45 && c.saturation >= 0.18) { out.insert("neutral") }
        if (15...100).contains(c.hue) && c.saturation >= 0.3 && (0.25...0.8).contains(c.brightness) { out.insert("earth") }
        if c.brightness < 0.45 && c.saturation >= 0.3 { out.insert("dark") }
        if c.brightness > 0.7 && (0.08...0.45).contains(c.saturation) { out.insert("pastel") }
        if c.saturation >= 0.55 && c.brightness >= 0.6 { out.insert("bright") }
        return out
    }

    /// 0 bis 0,26: weniger als der Abzug für „nicht schon wieder“.
    func bonus(_ pieces: [PlannerPiece], now: Date) -> Double {
        guard !pieces.isEmpty else { return 0 }
        func average(_ value: (PlannerPiece) -> Double) -> Double { pieces.map(value).reduce(0, +) / Double(pieces.count) }
        func near(_ target: Int) -> Double { average { 1 - Double(abs($0.formality - target)) / 4 } }
        func neutral(_ piece: PlannerPiece) -> Bool { ColorHarmony.hsb(hex: piece.hex).map(ColorHarmony.isNeutral) ?? false }
        var total = 0.0
        switch style {
        case "classic": total += 0.08 * near(4)
        case "casual": total += 0.08 * near(2)
        case "sporty": total += 0.08 * near(1)
        case "minimal": total += 0.08 * average { neutral($0) ? 1 : 0 }
        case "creative": total += 0.08 * average { neutral($0) ? 0 : 1 }
        default: break
        }
        if !colors.isEmpty {
            total += 0.12 * average { Taste.families($0.hex).isDisjoint(with: colors) ? 0 : 1 }
        }
        switch goal {
        // Mehr aus dem Schrank: was lange hängt.
        case "wear_more": total += 0.06 * average { OutfitPlanner.restedDays($0, now: now) == nil ? 0 : 1 }
        // Sparen: was sich noch nicht bezahlt gemacht hat.
        case "save": total += 0.06 * average { Double(max(WearMath.wearGoal - $0.wearCount, 0)) / Double(WearMath.wearGoal) }
        case "polished": total += 0.06 * average { Double($0.formality - 1) / 4 }
        // Morgens schnell: Bewährtes.
        case "morning": total += 0.06 * average { Double(min($0.wearCount, 10)) / 10 }
        default: break
        }
        return total
    }

    func apply(to item: OutfitSuggestion, now: Date) -> OutfitSuggestion {
        let extra = bonus(item.pieces, now: now)
        guard extra > 0 else { return item }
        return OutfitSuggestion(pieces: item.pieces, score: item.score + extra, reasons: item.reasons, misfits: item.misfits,
                                strains: item.strains, isOwn: item.isOwn)
    }
}
