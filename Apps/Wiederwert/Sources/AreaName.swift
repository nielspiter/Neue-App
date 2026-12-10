import Foundation

/// WW-0204 (Inhaber-Video 9.12.2026, A2: „nicht Stapel, wir nennen es anders“): Der Name des Bereichs steht an EINER
/// Stelle. Die Texte (`Localizable.strings`) enthalten statt „Stapel“/„stack“ Platzhalter wie `{area.in}`; `T()` setzt hier
/// die Wörter ein. Weil ein neuer Name im Deutschen andere Artikel und Fälle braucht („im Stapel“, „in der Kiste“,
/// „bei meinen Sachen“), steht je Sprache eine kleine Tabelle mit den wenigen vorkommenden Wendungen: Umbenennen heißt,
/// nur diese Tabelle zu ändern. Heute: „Stapel“ / „stack“ (noch nicht umbenannt).
enum AreaName {
    /// Platzhalter → Wendung, je Sprache. Groß geschriebene Schlüssel (`Area…`) für den Satzanfang bzw. das Hauptwort allein.
    static let table: [String: [String: String]] = [
        "de": [
            "{Area}": "Stapel",
            "{Area.in}": "Im Stapel",
            "{area.in}": "im Stapel",
            "{Area.your}": "Dein Stapel",
            "{area.your}": "dein Stapel",
            "{Area.your.acc}": "Deinen Stapel",
            "{area.your.acc}": "deinen Stapel",
            "{area.your.dat}": "deinem Stapel",
            "{area.your.whole.acc}": "deinen ganzen Stapel",
            "{area.the.dat}": "dem Stapel",
            "{Area.to}": "Zum Stapel",
        ],
        "en": [
            "{Area}": "Stack",
            "{area}": "stack",
            "{Area.your}": "Your stack",
            "{area.your}": "your stack",
            "{area.the}": "the stack",
            "{area.your.whole}": "your whole stack",
        ],
    ]

    static var language: String {
        let first = Bundle.main.preferredLocalizations.first ?? "de"
        return table[first] != nil ? first : "de"
    }

    /// Platzhalter im Text ersetzen; Texte ohne `{` bleiben unberührt (schnell).
    static func apply(_ text: String, language: String = AreaName.language) -> String {
        guard text.contains("{"), let forms = table[language] else { return text }
        var result = text
        for (token, words) in forms where result.contains(token) {
            result = result.replacingOccurrences(of: token, with: words)
        }
        return result
    }
}
