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

    /// WW-0216 (Vorschau, nur Test-Fassungen): Namens-Kandidaten aus den Entwürfen (docs/entwuerfe/wiederwert-2026-12-09,
    /// Reiter „Name“, Reihenfolge wie dort), damit der Inhaber sie in der App liest. Ab Werk „Stapel“ (`table`). Jeder Kandidat
    /// hat dieselben Platzhalter wie `table` (Test WW0216).
    struct Candidate: Identifiable {
        let id: String
        let forms: [String: [String: String]]
    }

    static let choiceKey = "areaNameChoice"

    private static func german(_ name: String, in inForm: String, your: String, yourDat: String, whole: String,
                               theDat: String, to: String) -> [String: String] {
        let inUpper: String = capitalized(inForm)
        let yourUpper: String = capitalized(your)
        return ["{Area}": name, "{Area.in}": inUpper, "{area.in}": inForm,
                "{Area.your}": yourUpper, "{area.your}": your,
                "{Area.your.acc}": yourUpper, "{area.your.acc}": your,
                "{area.your.dat}": yourDat, "{area.your.whole.acc}": whole, "{area.the.dat}": theDat, "{Area.to}": to]
    }

    private static func capitalized(_ text: String) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased() + String(text.dropFirst())
    }

    private static func english(_ name: String, the: String, whole: String) -> [String: String] {
        let lower: String = name.lowercased()
        return ["{Area}": name, "{area}": lower, "{Area.your}": "Your " + lower,
                "{area.your}": "your " + lower, "{area.the}": the, "{area.your.whole}": whole]
    }

    static let candidates: [Candidate] = [
        Candidate(id: "things", forms: [
            "de": german("Meine Sachen", in: "bei deinen Sachen", your: "deine Sachen", yourDat: "deinen Sachen",
                         whole: "alle deine Sachen", theDat: "deinen Sachen", to: "Zu deinen Sachen"),
            "en": english("My things", the: "your things", whole: "all your things")
                .merging(["{Area.your}": "Your things", "{area.your}": "your things"]) { $1 },
        ]),
        Candidate(id: "saleList", forms: [
            "de": german("Verkaufsliste", in: "in der Verkaufsliste", your: "deine Verkaufsliste", yourDat: "deiner Verkaufsliste",
                         whole: "deine ganze Verkaufsliste", theDat: "der Verkaufsliste", to: "Zur Verkaufsliste"),
            "en": english("Sale list", the: "the sale list", whole: "your whole sale list"),
        ]),
        Candidate(id: "box", forms: [
            "de": german("Kiste", in: "in der Kiste", your: "deine Kiste", yourDat: "deiner Kiste",
                         whole: "deine ganze Kiste", theDat: "der Kiste", to: "Zur Kiste"),
            "en": english("Box", the: "the box", whole: "your whole box"),
        ]),
        Candidate(id: "overview", forms: [
            "de": german("Übersicht", in: "in der Übersicht", your: "deine Übersicht", yourDat: "deiner Übersicht",
                         whole: "deine ganze Übersicht", theDat: "der Übersicht", to: "Zur Übersicht"),
            "en": english("Overview", the: "the overview", whole: "your whole overview"),
        ]),
        Candidate(id: "shelf", forms: [
            "de": german("Regal", in: "im Regal", your: "dein Regal", yourDat: "deinem Regal",
                         whole: "dein ganzes Regal", theDat: "dem Regal", to: "Zum Regal"),
            "en": english("Shelf", the: "the shelf", whole: "your whole shelf"),
        ]),
        Candidate(id: "storage", forms: [
            "de": german("Lager", in: "im Lager", your: "dein Lager", yourDat: "deinem Lager",
                         whole: "dein ganzes Lager", theDat: "dem Lager", to: "Zum Lager"),
            "en": english("Storage", the: "the storage", whole: "your whole storage"),
        ]),
    ]

    /// Gewählter Kandidat, nur wenn die Seite „Vorschau“ erlaubt ist; sonst `nil` (= „Stapel“).
    static var choice: String? {
        guard PreviewPage.isAvailable else { return nil }
        return UserDefaults.standard.string(forKey: choiceKey)
    }

    /// Wendungen einer Sprache: gewählter Kandidat oder ab Werk `table`.
    static func forms(_ language: String, choice: String?) -> [String: String]? {
        if let choice, let candidate = candidates.first(where: { $0.id == choice }), let forms = candidate.forms[language] {
            return forms
        }
        return table[language]
    }

    static var language: String {
        // Sprachauswahl in der App: gewählte Sprache vor der des iPhones. Die übrigen Sprachen haben keine Platzhalter.
        let first = AppLanguage.current()
        return table[first] != nil ? first : "de"
    }

    /// Platzhalter im Text ersetzen; Texte ohne `{` bleiben unberührt (schnell).
    static func apply(_ text: String, language: String = AreaName.language) -> String {
        // Gewählten Namen erst lesen, wenn der Text überhaupt einen Platzhalter hat (T() läuft sehr oft).
        guard text.contains("{") else { return text }
        return apply(text, language: language, choice: AreaName.choice)
    }

    /// Wie oben, mit ausdrücklich gewähltem Kandidaten (`nil` = ab Werk); für Tests.
    static func apply(_ text: String, language: String, choice: String?) -> String {
        guard text.contains("{"), let forms = AreaName.forms(language, choice: choice) else { return text }
        var result = text
        for (token, words) in forms where result.contains(token) {
            result = result.replacingOccurrences(of: token, with: words)
        }
        return result
    }
}
