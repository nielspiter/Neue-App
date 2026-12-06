import Foundation

/// GP-0093 (D263): kurze Hilfe-Artikel zu den neuen Funktionen der Stufe 2, in der vorhandenen Hilfe-Struktur
/// (`HelpCenter.Article`, `P8Help.isVisible`). Texte unter `ns.help3.<id>.title`, `.body` und `.where`, DE + EN.
/// Nur Stufe 2 der neuen Oberfläche (`NewSurface.isOn(defaults:)` und `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel
/// roh); Stufe 1 und alte Oberfläche sehen diese Artikel nicht. Jeder Artikel erscheint nur dort, wo es die Funktion
/// auch gibt. Im Schutzfall und in der zahlenarmen Ansicht bleibt nur der Artikel zu den Fotos: kein Ring, kein
/// Zielwert, kein Tempo, kein BMI. Höchstens vier Sätze je Artikel, keine Zusagen, kein „ca.“.
enum Z2Help {
    /// Die Artikel dieses Pakets in fester Reihenfolge.
    static let articles: [HelpCenter.Article] = [.weekStrip, .originValues, .pace, .bmi, .photoPrivacy]

    /// Stufe 2 der neuen Oberfläche, nur über `NewSurface.isOn` und `SurfaceStyle.isStage2`.
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Sichtbar nur in Stufe 2 und nur, wenn die Funktion für diesen Nutzer da ist (gleiche Regeln wie die Funktion selbst).
    static func isVisible(_ article: HelpCenter.Article, plan: GainPlan?, defaults: UserDefaults = .standard,
                          state: GateState? = nil) -> Bool {
        guard articles.contains(article) else { return true }
        guard isStage2(defaults: defaults) else { return false }
        let gate: GateState = state ?? GateState.current(plan: plan, defaults: defaults)
        switch article {
        case .weekStrip: return !gate.protection && ProtectionGate.showsNumbers(.todayDayCard, gate)
        case .originValues: return !gate.protection && ProtectionGate.showsNumbers(.entryValues, gate)
        case .pace: return Z2Pace.shows(plan: plan, state: gate, on: Z2Pace.isOn(defaults: defaults))
        case .bmi: return Z2BmiExplain.isAvailable(gate: gate, defaults: defaults)
        default: return true
        }
    }

    static func symbol(_ article: HelpCenter.Article) -> String {
        switch article {
        case .weekStrip: return "calendar"
        case .originValues: return "arrow.uturn.backward"
        case .pace: return "speedometer"
        case .bmi: return "ruler"
        case .photoPrivacy: return "lock.shield"
        default: return "questionmark.circle"
        }
    }

    static func title(_ article: HelpCenter.Article) -> String { articles.contains(article) ? T(key(article, "title")) : "" }
    static func body(_ article: HelpCenter.Article) -> String { articles.contains(article) ? T(key(article, "body")) : "" }
    static func whereToFind(_ article: HelpCenter.Article) -> String { articles.contains(article) ? T(key(article, "where")) : "" }

    static func key(_ article: HelpCenter.Article, _ part: String) -> String { "ns.help3.\(article.rawValue).\(part)" }
}

extension HelpCenter.Article {
    /// Im Schutzfall sind Fortschrittsfotos ausgeblendet: der Fotos-Artikel nennt dann nur „Foto: Essen schätzen“ und
    /// spricht von Fortschrittsfotos nur im Falls-Satz. Alle anderen Artikel: wie `body`.
    func bodyText(plan: GainPlan?, defaults: UserDefaults = .standard) -> String {
        self == .photoPrivacy && Z2Help.isProtected(plan: plan, defaults: defaults) ? T(Z2Help.key(self, "body.protected")) : body
    }

    func whereText(plan: GainPlan?, defaults: UserDefaults = .standard) -> String {
        self == .photoPrivacy && Z2Help.isProtected(plan: plan, defaults: defaults) ? T(Z2Help.key(self, "where.protected")) : whereToFind
    }
}

extension Z2Help {
    /// Schutzfall (Fortschrittsfotos ausgeblendet, `ProtectionGate` `.bodyPhotos`).
    static func isProtected(plan: GainPlan?, defaults: UserDefaults = .standard) -> Bool {
        !ProtectionGate.shows(.bodyPhotos, GateState.current(plan: plan, defaults: defaults))
    }
}
