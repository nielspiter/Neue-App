import Foundation
import PhotoCore

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1))) }
}

extension Int {
    /// "1:05" aus Sekunden.
    var clock: String { String(format: "%d:%02d", self / 60, self % 60) }
}

enum AppText {
    /// Sprache, in der die App gerade spricht („de“). Die KI, die Wortlisten und die Vorlesestimme nehmen dieselbe.
    static var language: String { String((Bundle.main.preferredLocalizations.first ?? "de").prefix(2)) }
    /// Land laut iPhone („DE“), für die Hinweise, wohin mit Batterien und Medikamenten.
    static var region: String { AppLanguage.region }

    /// Stimme zum Vorlesen: wie am iPhone eingestellt (z. B. „de-AT“), wenn das die Sprache der App ist, sonst die übliche dieser Sprache.
    static func voice(language: String, preferred: [String]) -> String {
        if let own = preferred.first(where: { $0.lowercased() == language || $0.lowercased().hasPrefix(language + "-") }), own.contains("-") { return own }
        let usual = ["de": "de-DE", "en": "en-US", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL"]
        return usual[language] ?? "de-DE"
    }
}
