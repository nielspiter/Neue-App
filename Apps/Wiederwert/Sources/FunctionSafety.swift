import Foundation

/// WW-0276 (SOLL Abschnitt 3 „Sperrfehler“, Messlatte Nr. 14 und A12): Funktion und Sicherheit im Inseratstext.
///
/// 1. Elektro- und Elektronikgeräte: „funktioniert“, „voll funktionsfähig“, „works“ usw. steht nur im Text, wenn der
///    Verkäufer die Funktion selbst bestätigt hat (Angabe "function" in `confirmed`, wie Material oder Marke). Sonst
///    entfällt der Satz mit der Behauptung (wie bei unbelegtem Material) und die Zeile „Funktion nicht geprüft“ steht im Text.
/// 2. Kindersitze fürs Auto und Helme: immer ein fester, kurzer Sicherheitshinweis (kein Versprechen, nur was der
///    Verkäufer nicht bestätigen kann und was der Käufer selbst prüfen sollte).
///
/// Erkannt wird nur an Wörtern der Auswertung (`item.category`, sonst `item.title`), nie am Foto. Lieber einmal zu
/// oft „Funktion nicht geprüft“ als ein unbelegtes „funktioniert“.
enum SafetyNote: String, CaseIterable, Equatable {
    case childSeat, helmet

    /// Feste Zeile im Inserat (DE/EN).
    var line: String {
        switch self {
        case .childSeat: return T("listing.f.safety.childSeat")
        case .helmet: return T("listing.f.safety.helmet")
        }
    }
}

/// Eine Wortregel: trifft ein Wort genau, über sein Ende (deutsche Zusammensetzungen) oder seinen Anfang;
/// `phrases` gelten im ganzen Text (klein geschrieben, mit Bindestrich), `unless` schließt Wortenden aus.
struct SafetyWordRule {
    var exact: Set<String> = []
    var suffixes: [String] = []
    var prefixes: [String] = []
    var phrases: [String] = []
    var unless: [String] = []

    func matches(word: String) -> Bool {
        if unless.contains(where: { word.hasSuffix($0) || word.hasPrefix($0) }) { return false }
        if exact.contains(word) { return true }
        if suffixes.contains(where: { word.hasSuffix($0) }) { return true }
        return prefixes.contains { word.hasPrefix($0) }
    }

    func matches(text: String) -> Bool {
        let lower = text.lowercased()
        // Wendungen nur als ganze Wörter („usb“ ja, „Busbahnhof“ nein).
        let phraseHit = phrases.contains { phrase in
            let pattern = "(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: phrase) + "(?![\\p{L}\\p{N}])"
            return lower.range(of: pattern, options: .regularExpression) != nil
        }
        if phraseHit { return true }
        return Selling.safetyWords(lower).contains { matches(word: $0) }
    }
}

extension Selling {
    /// Kennung der Bestätigung „Funktion selbst getestet“ (in `confirmed` bzw. `ClosetItem.confirmedFacts`).
    static let functionFactID = "function"

    // MARK: Wortlisten

    /// Elektro- und Elektronikgeräte (deutsch und englisch, klein geschrieben).
    static let electricalRule = SafetyWordRule(
        exact: ["tv", "pc", "fön", "föhn", "ipad", "iphone", "smartphone", "handy", "phone", "tablet", "tablets", "laptop",
                "computer", "monitor", "beamer", "projector", "router", "radio", "toaster", "mixer", "blender", "microwave",
                "mikrowelle", "console", "konsole", "xbox", "playstation", "nintendo", "gameboy", "kamera", "camera", "camcorder",
                "drohne", "drone", "speaker", "speakers", "lautsprecher", "headphone", "headphones", "earphones", "earbuds",
                "kopfhörer", "charger", "ladegerät", "netzteil", "verstärker", "amplifier", "subwoofer", "turntable",
                "plattenspieler", "dryer", "hairdryer", "straightener", "shaver", "epilator", "epilierer", "rasierapparat",
                "vacuum", "staubsauger", "machine", "maschine", "ventilator", "heizlüfter", "heater", "drucker", "printer",
                "scanner", "smartwatch", "fitnesstracker", "navi", "navigationsgerät", "ebike", "pedelec", "lamp", "lamps",
                "flashlight", "kindle", "ereader", "fernbedienung", "keyboard", "tastatur", "akku", "akkus", "babyphone",
                "schallzahnbürste"],
        suffixes: ["lampe", "lampen", "leuchte", "leuchten", "kopfhörer", "lautsprecher", "konsole", "kamera", "maschine",
                   "kocher", "staubsauger", "fernseher", "radio", "trockner", "schrauber", "lüfter", "drucker", "mixer",
                   "toaster", "automat", "ladegerät", "netzteil", "glätteisen", "lockenstab", "bügeleisen", "waffeleisen",
                   "mikrowelle", "kühlschrank", "gefrierschrank", "spülmaschine", "fernbedienung", "verstärker", "monitor",
                   "router", "beamer", "rasierapparat"],
        prefixes: ["elektr", "electr", "akku"],
        phrases: ["e-bike", "e-scooter", "e-roller", "e-reader", "e-book-reader", "ebook-reader", "hair dryer", "coffee maker",
                  "vacuum cleaner", "game boy", "bluetooth", "usb", "hdmi", "mp3", "dvd-player", "dvd player", "dvd-spieler",
                  "cd-player", "cd player", "cd-spieler", "blu-ray-player", "tv-gerät"],
        // „Akkustikgitarre“ (Schreibfehler für Akustik) ist kein Gerät. Eine bloße „Zahnbürste“ zählt nicht (meist von Hand);
        // „elektrische Zahnbürste“ trifft über „elektr“.
        unless: ["akkust"])

    /// Kindersitze fürs Auto (auch Babyschale, Sitzerhöhung).
    static let childSeatRule = SafetyWordRule(
        exact: ["kindersitz", "autokindersitz", "kinderautositz", "autositz", "babyschale", "reboarder", "sitzerhöhung",
                "carseat", "kindersitze", "babyschalen"],
        suffixes: ["kindersitz", "kindersitze", "babyschale", "sitzerhöhung"],
        phrases: ["car seat", "car-seat", "booster seat", "maxi-cosi", "maxi cosi", "baby seat", "child seat", "infant seat"])

    /// Helme (Fahrrad, Ski, Reiten, Motorrad). „Wilhelm“ und „Schelm“ sind keine Helme.
    static let helmetRule = SafetyWordRule(
        exact: ["helm", "helme", "helmet", "helmets"],
        suffixes: ["helm", "helme", "helmet", "helmets"],
        unless: ["wilhelm", "schelm"])

    /// Letzte Wörter der Art, bei denen es um Zubehör, Bild oder Kleidung geht, nicht um das Gerät selbst
    /// („Laptop bag“, „Kamera Tasche“, „Handyhülle“, „Nintendo T-Shirt“, „Buch“).
    static let accessoryHeads: [String] = [
        "tasche", "taschen", "bag", "bags", "hülle", "hüllen", "case", "cover", "etui", "halter", "halterung", "holder",
        "ständer", "stand", "folie", "rucksack", "backpack", "sleeve", "armband", "strap", "buch", "book", "poster", "figur",
        "figure", "spiel", "game", "tasse", "mug", "becher", "aufkleber", "sticker", "bezug", "schoner"
    ]

    /// Wörter eines Textes, klein geschrieben, nur Buchstaben und Ziffern.
    static func safetyWords(_ text: String) -> [String] {
        text.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    /// Ist das letzte Wort der Art Zubehör (Tasche, Hülle, Buch …)? Dann gilt das Teil nicht als Gerät oder Sitz.
    private static func namesAccessory(_ category: String) -> Bool {
        guard let head = safetyWords(category).last else { return false }
        return accessoryHeads.contains { head.hasSuffix($0) }
    }

    /// Trifft die Regel die Art (`item.category`) oder, wenn die Art nichts sagt und kein Kleidungsstück nennt, den Namen?
    private static func safetyRuleMatches(_ rule: SafetyWordRule, _ analysis: ResaleAnalysis, fashionBlocks: Bool) -> Bool {
        let category = analysis.item.category.trimmingCharacters(in: .whitespacesAndNewlines)
        if !category.isEmpty {
            if namesAccessory(category) { return false }
            if rule.matches(text: category) { return true }
            // Kleidung, Schuhe, Taschen („Nintendo T-Shirt“): der Name allein macht daraus kein Gerät.
            if fashionBlocks, PlatformCategory.suggestedKind(category: category) != nil { return false }
        }
        return rule.matches(text: analysis.item.title)
    }

    // MARK: Erkennung

    /// Elektro- oder Elektronikgerät nach den Wörtern der Auswertung.
    static func isElectrical(_ analysis: ResaleAnalysis) -> Bool {
        safetyRuleMatches(electricalRule, analysis, fashionBlocks: true)
    }

    /// Feste Sicherheitshinweise für dieses Teil (Kindersitz, Helm); leer bei allen anderen.
    static func safetyNotes(_ analysis: ResaleAnalysis) -> [SafetyNote] {
        var notes: [SafetyNote] = []
        if safetyRuleMatches(childSeatRule, analysis, fashionBlocks: false) { notes.append(.childSeat) }
        if safetyRuleMatches(helmetRule, analysis, fashionBlocks: false) { notes.append(.helmet) }
        return notes
    }

    /// Gerät, dessen Funktion der Verkäufer nicht selbst bestätigt hat: Behauptungen entfallen, „Funktion nicht geprüft“ kommt dazu.
    static func needsFunctionNote(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        !confirmed.contains(functionFactID) && isElectrical(analysis)
    }

    // MARK: Behauptungen

    /// „funktioniert“, „voll funktionsfähig“, „funktionstüchtig“, „läuft einwandfrei“, „getestet“, „works“, „fully functional“ …
    private static let functionClaimPattern =
        "(?i)(?<![\\p{L}])(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*|funktionsbereit\\p{L}*"
        + "|voll\\s+funktion\\p{L}*|funktion\\s+(ist\\s+)?(einwandfrei|tadellos|gegeben|top|ok|okay|in\\s+ordnung)"
        + "|läuft\\s+(einwandfrei|tadellos|problemlos|perfekt|super|top|gut)|getestet"
        + "|works|working|worked|functional|functioning|fully\\s+operational|operational|tested"
        + "|runs\\s+(perfectly|fine|well|great))(?![\\p{L}])"

    /// Verneinung oder Mangel im selben Satz („funktioniert nicht“, „not working“, „defekt“): Das ist keine Behauptung,
    /// sondern ein ehrlicher Hinweis und bleibt stehen.
    private static let functionNegationPattern =
        "(?i)(?<![\\p{L}])(nicht|kein|keine|keinen|nie|not|no|never|defekt\\p{L}*|defective|broken|kaputt\\p{L}*"
        + "|untested|ungetestet|ungeprüft|unbekannt|unknown)(?![\\p{L}])|n't"

    /// Satzteile: getrennt an Satzzeichen, Zeilenumbruch und „aber“/„but“. Die Verneinung zählt nur im selben Satzteil
    /// („Keine Kratzer, funktioniert einwandfrei“ behauptet die Funktion; „Funktioniert nicht“ nicht).
    private static func clauses(_ text: String) -> [String] {
        text.replacingOccurrences(of: "(?i)\\s(aber|but)\\s", with: ",", options: .regularExpression)
            .split(whereSeparator: { ".!?,;:\n–—".contains($0) })
            .map(String.init)
    }

    /// Behauptet der Text, dass das Gerät funktioniert (in einem Satzteil ohne Verneinung)?
    static func claimsFunction(_ text: String) -> Bool {
        clauses(text).contains { clause in
            clause.range(of: functionClaimPattern, options: .regularExpression) != nil
                && clause.range(of: functionNegationPattern, options: .regularExpression) == nil
        }
    }

    /// Ein Satz der Beschreibung entfällt, wenn er für ein Gerät ohne Bestätigung die Funktion behauptet.
    static func dropsFunctionClaim(_ sentence: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        claimsFunction(sentence) && needsFunctionNote(analysis, confirmed: confirmed)
    }

    /// Titel ohne Funktions-Behauptung („Toaster voll funktionsfähig“ → „Toaster“). Aufgeräumt wird danach in `safeTitle`.
    static func removingFunctionClaims(fromTitle title: String) -> String {
        let pattern = "(?i)(?<![\\p{L}])((voll|fully|100\\s*%)\\s+)?(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*"
            + "|getestet|functional|functioning|working|works|tested)(?![\\p{L}])"
        let removed = title.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
        return removed.split(separator: " ").joined(separator: " ")
    }

    /// Suchwort mit Funktions-Behauptung („#funktioniert“) entfällt bei einem Gerät ohne Bestätigung.
    static func dropsFunctionHashtag(_ tag: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        let plain = tag.replacingOccurrences(of: "#", with: "")
        let claim = plain.range(of: functionClaimPattern, options: .regularExpression) != nil
            || plain.lowercased().hasPrefix("funktion")
        return claim && needsFunctionNote(analysis, confirmed: confirmed)
    }

    // MARK: Zeilen im Inserat

    /// Zeilen für die Angaben-Liste: „Funktion nicht geprüft“ (nur Geräte ohne Bestätigung), dann die Sicherheitshinweise.
    static func functionSafetyLines(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> [String] {
        var lines: [String] = []
        if needsFunctionNote(analysis, confirmed: confirmed) { lines.append(T("listing.f.functionUntested")) }
        lines.append(contentsOf: safetyNotes(analysis).map(\.line))
        return lines
    }

    /// Wie `ensuringFlaws`: Auch nach eigenen Textänderungen fehlen die Zeilen nicht. Fehlt eine, wird sie angehängt.
    /// „Funktion nicht geprüft“ nur, wenn der Text selbst keine Funktion behauptet (eigene Aussage des Verkäufers;
    /// sonst stünde beides widersprüchlich da). Ohne Gerät, Kindersitz oder Helm bleibt der Text unverändert.
    static func ensuringFunctionSafety(in text: String, analysis: ResaleAnalysis?, confirmed: Set<String>) -> String {
        guard let analysis else { return text }
        var result = text
        for line in functionSafetyLines(analysis, confirmed: confirmed) where !result.contains(line) {
            if line == T("listing.f.functionUntested"), claimsFunction(result) { continue }
            result = result.isEmpty ? line : result + "\n" + line
        }
        return result
    }

    /// Angabe zum Bestätigen: „Funktion: selbst getestet“. Unsicher, also nie über den Sammel-Knopf, nur einzeln angetippt.
    static func functionFact(_ analysis: ResaleAnalysis) -> CheckedFact? {
        guard isElectrical(analysis) else { return nil }
        return CheckedFact(id: functionFactID, label: T("check.function"), value: T("check.function.value"),
                           hint: T("check.function.hint"), isUnsure: true)
    }
}
