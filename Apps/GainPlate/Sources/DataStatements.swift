import Foundation

/// Ein Wortlaut für Datenwege (G-26/G-34, Fassung 2 der Stellungnahme): Wo GainPlate über Daten spricht, steht derselbe
/// Satz. Nicht „alles bleibt auf dem iPhone“ (stimmt nicht: Foto und Beschreibung gehen zur Auswertung, die Suche fragt
/// einen Dienst, eine Sicherung geht dorthin, wohin man sie teilt).
enum GainPrivacy {
    /// Kurzer Satz, vor dem ersten Foto (Zustimmung, Kamera) und überall, wo es um Daten geht.
    static var sentence: String { T("priv9.sentence") }
    /// Lange Fassung für Hilfe und Datenblatt.
    static var full: String { T("priv9.full") }
    /// Sicherung, Export, Fehlerbericht als eigene Vorgänge.
    static var steps: String { T("priv9.steps") }

    /// Texte, die den kurzen Satz wörtlich enthalten müssen (`PrivacyStateTests` prüft das in beiden Sprachen).
    static let keysWithSentence = ["kern.capture.private", "q.welcome.foot", "text.consent.short", "priv9.full"]
    /// Texte, die die lange Fassung und die eigenen Vorgänge wörtlich enthalten müssen.
    static let keysWithFull = ["help3.data.body"]
    /// Gericht aus Link (Entscheidung 2.12.2026): Diese Texte nennen den Link als Weg nach außen (nur die Adresse).
    static let keysNamingLink = ["own4.data.photo.d", "gp375.consent.out.text", "rlink.footer"]
    /// Berichtigte Strichcode-Werte (2.12.2026): Diese Texte sagen, dass die Berichtigung nur lokal gespeichert wird.
    static let keysLocalCorrection = ["own4.data.search.d", "pcorr.footer"]
    /// Tiefensensor (Test, 2.12.2026): Diese Texte sagen, dass nur ein kurzer Text zu Größe und Entfernung mitgeht und
    /// die Tiefendaten auf dem iPhone bleiben.
    static let keysNamingDepth = ["own4.data.photo.d", "gp375.consent.depth", "depth6.footer"]
    /// KI-Dienste, die als Empfänger genannt werden (Datenblatt in APP.md). Kommt ein zweiter Dienst dazu (geplant:
    /// Google Gemini für kleine Portionen, Entscheidung 2.12.2026), wird er hier und in den Texten unten ergänzt;
    /// `AIRecipientTests` prüft, dass beide Sprachen genau diese Dienste nennen.
    static let aiServices: [String] = ["OpenAI"]
    /// Texte, die den KI-Dienst beim Namen nennen.
    static let keysNamingAIService = ["text.consent.short"]
    /// Namen, die nur stehen dürfen, wenn sie in `aiServices` stehen.
    static let knownAIServices: [String] = ["OpenAI", "Google", "Gemini", "Anthropic", "Claude", "Mistral"]
}

extension NutrientTotal {
    /// Datengrundlage einer Summe (Fassung 2, G-31): „mindestens 6 g bekannt, Angaben bei 2 von 4 Einträgen“.
    /// Eine Summe aus Lücken wird nie als Tageswert ausgegeben; „unbekannt“ ist nicht „0“.
    func basisText(_ format: (Double) -> String) -> String {
        guard totalEntries > 0 else { return T("basis9.empty") }
        guard isKnown else { return T("basis9.none", totalEntries) }
        if isComplete { return T("basis9.complete", format(value), totalEntries) }
        return T("basis9.partial", format(value), knownEntries, totalEntries)
    }
}
