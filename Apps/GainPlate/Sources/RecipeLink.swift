import Foundation

// Gericht aus Link (Entscheidung des Inhabers 2.12.2026, Zeile 79): Wer einen Link zu einem Rezept oder Gericht
// einfügt, bekommt eine Schätzung für eine Portion. Hinaus geht nur die Adresse (ohne „?…“ und „#…“, dort stehen oft
// Werbe- und Nutzerkennungen) und, falls mit eingefügt, ein kurzer Titel. Der Vermittler öffnet die Seite nicht und
// speichert nichts; die KI schätzt aus den Wörtern der Adresse. Zählt wie eine Schätzung (Premium/Test, Tagesgrenze).

enum RecipeLink {
    /// Art an den Vermittler (`proxy/src/recipes/gainplate.ts`, `SCAN_KINDS.recipe_link`).
    static let kind = "recipe_link"
    /// Höchstlänge des Textes an den Vermittler (der Vermittler kürzt jeden Wert auf 300 Zeichen).
    static let maxLength = 300
    /// Höchstlänge des eingefügten Titels neben der Adresse.
    static let maxTitleLength = 120

    /// Die erste Web-Adresse (http oder https, mit Punkt im Namen) im eingefügten Text.
    static func url(in text: String) -> URL? {
        let parts: [Substring] = text.split(whereSeparator: { $0.isWhitespace })
        for part in parts {
            if let url = webURL(String(part)) { return url }
        }
        return nil
    }

    static func webURL(_ raw: String) -> URL? {
        guard let url = URL(string: raw) else { return nil }
        let scheme: String = (url.scheme ?? "").lowercased()
        guard scheme == "http" || scheme == "https" else { return nil }
        guard let host = url.host, host.contains(".") else { return nil }
        return url
    }

    /// Adresse ohne Anfrage-Teil („?…“), Sprungmarke („#…“) und Anmeldedaten.
    static func cleaned(_ url: URL) -> String {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url.absoluteString }
        parts.query = nil
        parts.fragment = nil
        parts.user = nil
        parts.password = nil
        return parts.string ?? url.absoluteString
    }

    /// Text, der zur Schätzung geht: Titel (die übrigen Wörter, gekürzt) und die bereinigte Adresse. Ohne Adresse: nil.
    static func message(from text: String) -> String? {
        guard let found: URL = Self.url(in: text) else { return nil }
        let words: [String] = text.split(whereSeparator: { $0.isWhitespace }).map { String($0) }
        let rest: [String] = words.filter { webURL($0) == nil }
        let title: String = String(rest.joined(separator: " ").prefix(maxTitleLength))
        let address: String = cleaned(found)
        let joined: String = title.isEmpty ? address : "\(title) \(address)"
        return String(joined.prefix(maxLength))
    }

    /// Zusammenhang an den Vermittler: nur die Art und `input = text`. Keine Tageswerte, kein Gewicht, kein Ziel.
    static func analysisContext() -> [String: String] {
        ["scan_kind": kind, "input": "text"]
    }
}
