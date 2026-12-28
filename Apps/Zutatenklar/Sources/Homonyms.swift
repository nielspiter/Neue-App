import Foundation

/// Gleich geschrieben, zwei Dinge (Nachprüfung R1, R2): „peperoni“ ist Gemüse oder Salami, „anís“ Gewürz oder Likör. Was gemeint ist, sagt der
/// Zusatz („peperoni rossi“, „semillas de anís“) oder die Sprache der Liste. Sagt es keins von beiden, bleibt die Zutat offen und die App fragt.
enum Homonyms {
    private static func regex(_ pattern: String) -> NSRegularExpression {
        // Die Muster stehen fest im Code; ein Tippfehler fällt im ersten Test sofort auf.
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: #"(?<![\p{L}])"# + pattern + #"(?![\p{L}])"#, options: [.caseInsensitive])
    }

    private static func replace(_ pattern: NSRegularExpression, in text: String, with template: String) -> String {
        pattern.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: template)
    }

    // MARK: Sprache der Liste

    private static let anyPeperoni = regex("peperoni")
    private static let singular = regex("peperone")
    private static let bareAnis = regex("anis")

    /// Setzt ein Zeichen, wo die Sprache den Ausschlag gibt: „peperoní“ zählt trotz Zusatz als offen (die Liste ist weder deutsch noch
    /// italienisch), „anis“ wie „anís“, solange nicht feststeht, dass es das Gewürz ist (Rest r1). Nur zum Nachschlagen, nie zur Anzeige.
    static func localized(_ text: String, language: String) -> String {
        let codes = Set(language.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
        var text = text
        if codes.isEmpty || !codes.isSubset(of: spiceLanguages) { text = replace(bareAnis, in: text, with: "anís") }
        guard !codes.isEmpty else { return text }
        if codes.isDisjoint(with: ["de", "it"]) { text = replace(anyPeperoni, in: text, with: "peperoní") }
        if codes == ["it"] { text = replace(singular, in: text, with: "peperone rosso") }
        return text
    }

    /// Sprachen, in denen „Anis“ nur das Gewürz ist.
    private static let spiceLanguages: Set<String> = ["de", "fr", "nl", "en", "pl"]
    /// Wörter, die nur auf spanischen und portugiesischen Listen stehen (gefaltet).
    private static let iberian = Set(["harina", "azúcar", "aceite", "trigo", "leche", "huevo", "huevos", "semillas", "ingredientes", "açúcar", "farinha", "leite", "ovo", "ovos",
                                      "óleo", "contener", "conter"].map(Lexicon.fold))

    /// Die Sprache der Liste. Steht auf der Packung auch Spanisch oder Portugiesisch, zählt das mit, egal was die Auswertung nennt (Rest r1).
    static func language(of reading: LabelReading) -> String {
        let text = ([reading.rawText] + reading.ingredients.map(\.printed)).joined(separator: " ")
        guard isCandidate(text) else { return reading.product.labelLanguage }
        let words = Set(Lexicon.fold(text).split(whereSeparator: { !$0.isLetter }).map(String.init))
        return words.isDisjoint(with: iberian) ? reading.product.labelLanguage : reading.product.labelLanguage + " es"
    }

    static func localized(_ item: ReadIngredient, language: String) -> ReadIngredient {
        var item = item
        item.printed = localized(item.printed, language: language)
        item.name = localized(item.name, language: language)
        return item
    }

    // MARK: Eindeutige Zusätze

    /// Muster und Ersatz: ein schlichtes Wort, das die Tabelle kennt.
    private static let clear: [(NSRegularExpression, String)] = [
        (regex(#"peperoni\s+(?:(?:piccanti|dolci|a\s+(?:fette|strisce|cubetti))\s+)?(?:sott\s?['’]\s?aceto|sott\s?['’]\s?olio|in\s+agrodolce)"#), "paprika"),
        (regex(#"peperoni\s+(?:rossi|verdi|gialli|dolci|grigliati|arrostiti|essiccati|freschi)(?:\s+(?:e|ed)\s+(?:rossi|verdi|gialli))?"#), "paprika"),
        (regex(#"peperone\s+(?:rosso|verde|giallo|dolce|grigliato|crusco)"#), "paprika"),
        (regex(#"peperoni\s*-?\s*schoten?"#), "paprika"),
        (regex(#"(?:rote|grüne|gelbe|eingelegte|frische)\s+peperoni(?!\s*-?\s*\p{L})"#), "paprika"),
        // Samen, Sternanis, ganze Körner
        (regex(#"(?:semillas?|granos?|sementes?|semi|semini)\s+(?:de\s+|di\s+|d['’]\s?)an(?:[ií]s|ice)"#), "fenchel"),
        (regex(#"an(?:[ií]s|ice)\s+(?:en\s+(?:grano|semilla)s?|in\s+(?:semi|grani)|em\s+grão|verde|vert|molido|estrellado|estrelado|stellato)"#), "fenchel"),
        // Nur der Geschmack: Die Frage stellt schon der Eintrag „Aroma“.
        (regex(#"((?:aromas?|sabor|gusto)(?:\s+natural\p{L}*)?\s+(?:a|al|de|di|all['’])\s*)an(?:[ií]s|ice)"#), "$1 fenchel")
    ]
    private static let doubtful: [(NSRegularExpression, String)] = [(regex("peperon[iíeé]"), "peperoni"), (regex("an(?:ís|ice)"), "anis")]
    private static let ids = Set(doubtful.map(\.1))

    /// Ersetzt eindeutige Formen durch ein schlichtes Wort.
    static func cleared(_ text: String) -> String {
        guard isCandidate(text) else { return text }
        return clear.reduce(text.precomposedStringWithCanonicalMapping) { replace($1.0, in: $0, with: $1.1) }
    }

    /// Nimmt die offenen Wörter aus dem Text und nennt ihre Einträge in der Tabelle.
    static func open(in text: String) -> (text: String, ids: [String]) {
        guard isCandidate(text) else { return (text, []) }
        var text = text
        var found: [String] = []
        for (pattern, id) in doubtful {
            let new = replace(pattern, in: text, with: " ")
            if new != text { found.append(id); text = new }
        }
        return (text, found)
    }

    /// Schnelle Vorprüfung: Fast keine Zutat ist betroffen.
    private static func isCandidate(_ text: String) -> Bool {
        text.range(of: "peperon", options: .caseInsensitive) != nil || text.range(of: "ani", options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    /// Bei solchen Wörtern zählt auch der Verdacht der Auswertung: Meldet sie Schwein oder Alkohol, bleibt es dabei.
    static func trustsGuess(_ entries: [LexiconEntry]) -> Bool { entries.contains { ids.contains($0.id) } }
}
