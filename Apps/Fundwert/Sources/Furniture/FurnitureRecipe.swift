import SwiftUI
import PhotoCore

/// Bereich „Möbel“ (übernommen aus Möbelwert, Entscheidung des Inhabers vom 28.11.2026): eigenes Proxy-Rezept
/// `furniture`, eigene Fotos und eigenes Ergebnis mit Herrichten-Rechnung. Gespeichert wird als `Piece`.
enum FurnitureRecipe {
    static let recipeID = "furniture"

    /// Nur für Beispiel-Ergebnisse ohne eingerichteten Vermittler (Bildschirmfotos): Der Dienst der App kennt nur ein Beispiel.
    /// Sonst läuft der Bereich Möbel über den Dienst der App (`ScanFlowConfig.recipeID`), damit Abo und Gratis-Zähler sofort stimmen.
    @MainActor
    static func makeCore(defaults: UserDefaults = .standard) -> CoreServices {
        AppRecipe.applyLanguage()
        var config = AppRecipe.config
        config.id = recipeID
        return CoreServices(config: config, paywall: AppRecipe.paywall, demoResult: Beispiel.daten("DemoPiece", defaults: defaults))
    }

    /// Die Reihenfolge der Fotos, damit die KI weiß, was sie sieht.
    static let photoOrder = "1 whole piece, 2 label/stamp/underside, 3 joints/drawer/hardware, 4 damage close-up (each optional after the first)"

    static func scanConfig(answers: OnboardingAnswers, knownFacts: String = "", modes: [CaptureFace.Mode] = []) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("mw.scan.title"),
            tips: [T("mw.scan.tip.1"), T("mw.scan.tip.2"), T("mw.scan.tip.3")],
            analyzingSteps: [T("mw.scan.step.1"), T("mw.scan.step.2"), T("mw.scan.step.3"), T("mw.scan.step.4")],
            descriptionPrompt: T("mw.scan.describe"),
            extraShots: [
                ExtraShot(title: T("mw.scan.extra.label"), hint: T("mw.scan.extra.label.hint")),
                ExtraShot(title: T("mw.scan.extra.joints"), hint: T("mw.scan.extra.joints.hint")),
                ExtraShot(title: T("mw.scan.extra.damage"), hint: T("mw.scan.extra.damage.hint"))
            ],
            consentNote: T("mw.consent.note"),
            recipeID: recipeID,
            context: {
                var context: [String: String] = ["photos": photoOrder]
                if let goal = Goal(rawValue: answers["goal"] ?? "") { context["goal"] = goal.promptText }
                context["skill"] = Skill(answers: answers).promptText
                let channels = answers.list("channels").filter { $0 != "none" }
                if !channels.isEmpty { context["preferred_channels"] = channels.joined(separator: ", ") }
                if !knownFacts.isEmpty { context["description"] = knownFacts }
                return context
            },
            captureFace: AppRecipe.kamera(modes: modes)
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_piece", title: T("mw.badge.first_piece"), detail: T("mw.badge.first_piece.d"), systemImage: "chair.lounge.fill"),
        Badge(id: "detective", title: T("mw.badge.detective"), detail: T("mw.badge.detective.d"), systemImage: "magnifyingglass"),
        Badge(id: "decided", title: T("mw.badge.decided"), detail: T("mw.badge.decided.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "measured", title: T("mw.badge.measured"), detail: T("mw.badge.measured.d"), systemImage: "ruler.fill"),
        Badge(id: "first_sale", title: T("mw.badge.first_sale"), detail: T("mw.badge.first_sale.d"), systemImage: "banknote.fill"),
        Badge(id: "rescued", title: T("mw.badge.rescued"), detail: T("mw.badge.rescued.d"), systemImage: "hammer.fill"),
        Badge(id: "pieces_10", title: T("mw.badge.collection_10"), detail: T("mw.badge.collection_10.d"), systemImage: "square.grid.3x3.fill")
    ] }

}

/// Holt das bekannte Wissen des Nutzers in den nächsten Möbel-Scan (z. B. "Stempel: Thonet").
@Observable
final class ScanRequest {
    var knownFacts = ""
}

/// Was der Nutzer mit seinen Möbeln vorhat (Fragebogen).
enum Goal: String, CaseIterable {
    case decide, sell, buy, restore

    var symbol: String {
        switch self {
        case .decide: return "archivebox.fill"
        case .sell: return "eurosign.circle.fill"
        case .buy: return "cart.fill"
        case .restore: return "hammer.fill"
        }
    }

    var promptText: String {
        switch self {
        case .decide: return "inherited or clearing a household, wants to decide: keep, restore or sell"
        case .sell: return "wants to sell for a fair price"
        case .buy: return "considering buying this piece at a flea market or online; wants to know a fair purchase price"
        case .restore: return "wants to restore it and keep or resell it"
        }
    }
}

/// Wie geschickt der Nutzer mit Werkzeug ist. Bestimmt, welche Arbeiten die Rechnung als "selbst machen" zählt.
enum Skill: String, CaseIterable {
    case noTools = "none", basic = "some", experienced

    init(answers: OnboardingAnswers) {
        self = Skill(rawValue: answers["skill"] ?? "") ?? .basic
    }

    var symbol: String {
        switch self {
        case .noTools: return "hand.raised.fill"
        case .basic: return "wrench.adjustable.fill"
        case .experienced: return "hammer.fill"
        }
    }

    var promptText: String {
        switch self {
        case .noTools: return "no tools, prefers a workshop"
        case .basic: return "can clean, oil, glue and tighten"
        case .experienced: return "experienced, can refinish and repair veneer"
        }
    }

    /// Darf der Nutzer eine Arbeit dieser Schwierigkeit selbst machen?
    func canDo(_ difficulty: String) -> Bool {
        switch self {
        case .noTools: return difficulty == "easy"
        case .basic: return difficulty != "hard"
        case .experienced: return true
        }
    }
}

/// Abzeichen auswerten.
@MainActor
enum FurnitureAchievements {
    static func evaluate(pieces: [Piece], badges: BadgeStore) {
        let pieces = pieces.filter { !$0.beispiel }
        badges.evaluate("first_piece", when: !pieces.isEmpty)
        badges.evaluate("detective", when: pieces.contains { $0.photoCount >= 3 })
        badges.evaluate("decided", when: pieces.contains { $0.decision != .open })
        badges.evaluate("measured", when: pieces.contains { $0.hasMeasurements })
        badges.evaluate("first_sale", when: pieces.contains { $0.decision == .sold })
        badges.evaluate("rescued", when: pieces.contains { $0.workDone })
        badges.evaluate("pieces_10", when: pieces.count >= 10)
    }
}
