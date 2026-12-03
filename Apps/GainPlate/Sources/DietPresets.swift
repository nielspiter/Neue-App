import Foundation

/// Paket P8 (Nr. 45): Vorlagen für die Ernährungsform im Programm (Kooperativ und Manuell). Eine Vorlage setzt nur das
/// Verhältnis von Kohlenhydraten zu Fett in den Kalorien, die nach dem Eiweiß übrig bleiben (`DayTarget.carbShare`).
/// Eiweiß bleibt, wie der Nutzer es gewählt hat; Fett bleibt mindestens bei 0,6 g je kg (`ProgramRules.minFatPerKg`),
/// deshalb wird ein zu hoher Kohlenhydrat-Anteil auf `maxCarbShare` gekappt. Keine Gesundheitsversprechen in den Texten.
/// Im Schutzfall nicht angezeigt (keine Diät-Namen, kein Druck).
enum DietPreset: String, CaseIterable, Identifiable {
    case balanced, lowerCarb, lowFat, keto

    var id: String { rawValue }

    /// Aufteilung der Kalorien nach dem Eiweiß in ganzen Prozent; die Summe ist immer 100.
    var split: (carbs: Int, fat: Int) {
        switch self {
        case .balanced: return (60, 40)
        case .lowerCarb: return (35, 65)
        case .lowFat: return (75, 25)
        case .keto: return (5, 95)
        }
    }

    /// Anteil der Kohlenhydrate (0 bis 1) wie in `DayTarget.carbShare`.
    var carbShare: Double { Double(split.carbs) / 100 }

    /// Anteil, der gesetzt wird: höchstens so viel, dass Fett 0,6 g je kg behält.
    func share(limitedTo maxShare: Double) -> Double {
        let limit: Double = min(max(maxShare, 0), 1)
        guard carbShare > limit else { return carbShare }
        // Abrunden, damit der Regler nie über der Fett-Untergrenze steht.
        return (limit * 100).rounded(.down) / 100
    }

    /// Wird die Vorlage an diesem Tag gekappt (Fett-Untergrenze)?
    func isLimited(by maxShare: Double) -> Bool { carbShare > maxShare + 0.005 }

    /// Vorlage, die zum jetzigen Anteil passt (erste in fester Reihenfolge), sonst `nil` (eigene Aufteilung).
    static func matching(share: Double, maxShare: Double) -> DietPreset? {
        allCases.first { abs($0.share(limitedTo: maxShare) - share) < 0.005 }
    }

    /// Vorlagen nur ohne Schutzfall.
    static func isOffered(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    var title: String {
        switch self {
        case .balanced: return T("p8.preset.balanced")
        case .lowerCarb: return T("p8.preset.lowerCarb")
        case .lowFat: return T("p8.preset.lowFat")
        case .keto: return T("p8.preset.keto")
        }
    }

    var detail: String {
        switch self {
        case .balanced: return T("p8.preset.balanced.d")
        case .lowerCarb: return T("p8.preset.lowerCarb.d")
        case .lowFat: return T("p8.preset.lowFat.d")
        case .keto: return T("p8.preset.keto.d")
        }
    }

    /// „60 : 40“ für die Kachel (Kohlenhydrate : Fett).
    var splitText: String { T("p8.preset.split", String(split.carbs), String(split.fat)) }
}
