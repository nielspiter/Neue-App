import Foundation

/// WW-0276 (SOLL Abschnitt 3 „Sperrfehler“, Messlatte Nr. 14 und A12): Funktion und Sicherheit im Inseratstext.
///
/// 1. Elektro- und Elektronikgeräte: „funktioniert“, „voll funktionsfähig“, „works“ usw. steht nur im Text, wenn der
///    Verkäufer die Funktion selbst bestätigt hat (Angabe "function" in `confirmed`, wie Material oder Marke). Sonst
///    entfällt der Satz mit der Behauptung (wie bei unbelegtem Material) und die Zeile „Funktion nicht geprüft“ steht im Text.
///    Ehrliche Aussagen bleiben: verneint („funktioniert nicht“, „not tested“) oder eingeschränkt („nur auf Stufe 1“,
///    „Funktioniert, aber der Timer klemmt“).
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
/// `phrases` gelten als ganze Wörter im Text (klein geschrieben, mit Bindestrich), `unless` schließt Wörter aus, die so
/// anfangen oder enden; `blockers` (Wortanfänge) irgendwo in Art oder Name heben die Regel ganz auf („Fahrradkindersitz“).
struct SafetyWordRule {
    let exact: Set<String>
    let suffixes: [String]
    let prefixes: [String]
    let unless: [String]
    let blockers: [String]
    /// Alle Wendungen in einem einmal übersetzten Ausdruck (WW-0276 Prüfung Nr. 4: nicht bei jedem Aufruf neu).
    private let phraseRegex: NSRegularExpression?

    init(exact: Set<String> = [], suffixes: [String] = [], prefixes: [String] = [], phrases: [String] = [],
         unless: [String] = [], blockers: [String] = []) {
        self.exact = exact
        self.suffixes = suffixes
        self.prefixes = prefixes
        self.unless = unless
        self.blockers = blockers
        if phrases.isEmpty {
            phraseRegex = nil
        } else {
            let alternatives = phrases.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
            phraseRegex = try? NSRegularExpression(pattern: "(?<![\\p{L}\\p{N}])(" + alternatives + ")(?![\\p{L}\\p{N}])")
        }
    }

    func matches(word: String) -> Bool {
        if unless.contains(where: { word.hasSuffix($0) || word.hasPrefix($0) }) { return false }
        if exact.contains(word) { return true }
        if suffixes.contains(where: { word.hasSuffix($0) }) { return true }
        return prefixes.contains { word.hasPrefix($0) }
    }

    func matches(text: String) -> Bool {
        let lower = text.lowercased()
        if let phraseRegex, phraseRegex.firstMatch(in: lower, range: NSRange(lower.startIndex..., in: lower)) != nil { return true }
        return Selling.safetyWords(lower).contains { matches(word: $0) }
    }

    /// Nennt der Text ein Wort, das die Regel aufhebt?
    func isBlocked(by text: String) -> Bool {
        guard !blockers.isEmpty else { return false }
        return Selling.safetyWords(text).contains { word in blockers.contains { word.hasPrefix($0) } }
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

    /// Kindersitze fürs Auto (auch Babyschale, Reboarder). Fahrrad-Kindersitze haben keine Autositz-Norm (ECE R44/R129):
    /// Sie bekommen diesen Hinweis nicht. Eine Sitzerhöhung zählt nur mit Auto-Bezug (`isCarBooster`).
    static let childSeatRule = SafetyWordRule(
        exact: ["kindersitz", "autokindersitz", "kinderautositz", "autositz", "babyschale", "reboarder", "carseat",
                "kindersitze", "babyschalen", "autositzerhöhung"],
        suffixes: ["kindersitz", "kindersitze", "babyschale", "autositzerhöhung"],
        phrases: ["car seat", "car-seat", "booster seat", "maxi-cosi", "maxi cosi", "baby seat", "child seat", "infant seat"],
        blockers: ["fahrrad", "rad", "bike", "bicycle", "velo"])

    /// Wörter, die eine „Sitzerhöhung“ zum Kindersitz fürs Auto machen.
    private static let carWords: [String] = ["auto", "kfz", "car", "isofix", "pkw"]

    /// Helme (Fahrrad, Ski, Reiten, Motorrad). „Wilhelm“ und „Schelm“ sind keine Helme, Spielzeug- und Kostümhelme
    /// schützen nicht und bekommen keinen Hinweis.
    static let helmetRule = SafetyWordRule(
        exact: ["helm", "helme", "helmet", "helmets"],
        suffixes: ["helm", "helme", "helmet", "helmets"],
        unless: ["wilhelm", "schelm", "spielzeug", "toy", "kostüm", "faschings"],
        blockers: ["spielzeug", "toy", "kostüm", "costume", "verkleidung", "fasching", "karneval"])

    /// Letzte Wörter der Art, bei denen es um Zubehör, Bild oder Kleidung geht, nicht um das Gerät selbst
    /// („Laptop bag“, „Kamera Tasche“, „Handyhülle“, „Buch“, „Unterziehmütze für Skihelm“).
    static let accessoryHeads: [String] = [
        "tasche", "taschen", "bag", "bags", "hülle", "hüllen", "case", "cover", "etui", "halter", "halterung", "holder",
        "ständer", "stand", "folie", "rucksack", "backpack", "sleeve", "armband", "strap", "buch", "book", "poster", "figur",
        "figure", "spiel", "game", "tasse", "mug", "becher", "aufkleber", "sticker", "bezug", "schoner", "mütze", "visier",
        "visor", "polster", "liner", "sturmhaube"
    ]

    /// Wörter eines Textes, klein geschrieben, nur Buchstaben und Ziffern.
    static func safetyWords(_ text: String) -> [String] {
        text.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    /// Ist das letzte Wort der Art Zubehör (Tasche, Hülle, Buch …)? Dann gilt das Teil nicht als Gerät, Sitz oder Helm.
    private static func namesAccessory(_ category: String) -> Bool {
        guard let head = safetyWords(category).last else { return false }
        return accessoryHeads.contains { head.hasSuffix($0) }
    }

    /// Trifft die Regel die Art (`item.category`) oder, wenn die Art nichts sagt und kein Kleidungsstück nennt, den Namen?
    private static func safetyRuleMatches(_ rule: SafetyWordRule, _ analysis: ResaleAnalysis, fashionBlocks: Bool) -> Bool {
        let category = analysis.item.category.trimmingCharacters(in: .whitespacesAndNewlines)
        if rule.isBlocked(by: category + " " + analysis.item.title) { return false }
        if !category.isEmpty {
            if namesAccessory(category) { return false }
            if rule.matches(text: category) { return true }
            // Kleidung, Schuhe, Taschen („Nintendo T-Shirt“): der Name allein macht daraus kein Gerät.
            if fashionBlocks, PlatformCategory.suggestedKind(category: category) != nil { return false }
        }
        return rule.matches(text: analysis.item.title)
    }

    /// „Sitzerhöhung“ nur mit Auto-Bezug in Art oder Name („Auto-Sitzerhöhung“, „Sitzerhöhung Isofix“).
    private static func isCarBooster(_ analysis: ResaleAnalysis) -> Bool {
        let category = analysis.item.category.trimmingCharacters(in: .whitespacesAndNewlines)
        if !category.isEmpty, namesAccessory(category) { return false }
        let words = safetyWords(category + " " + analysis.item.title)
        guard words.contains(where: { $0.hasSuffix("sitzerhöhung") }) else { return false }
        return words.contains { word in carWords.contains { word.hasPrefix($0) } }
    }

    // MARK: Erkennung

    /// Elektro- oder Elektronikgerät nach den Wörtern der Auswertung.
    static func isElectrical(_ analysis: ResaleAnalysis) -> Bool {
        safetyRuleMatches(electricalRule, analysis, fashionBlocks: true)
    }

    /// Feste Sicherheitshinweise für dieses Teil (Kindersitz, Helm); leer bei allen anderen.
    static func safetyNotes(_ analysis: ResaleAnalysis) -> [SafetyNote] {
        var notes: [SafetyNote] = []
        if safetyRuleMatches(childSeatRule, analysis, fashionBlocks: false) || isCarBooster(analysis) { notes.append(.childSeat) }
        if safetyRuleMatches(helmetRule, analysis, fashionBlocks: false) { notes.append(.helmet) }
        return notes
    }

    /// Gerät, dessen Funktion der Verkäufer nicht selbst bestätigt hat: Behauptungen entfallen, „Funktion nicht geprüft“ kommt dazu.
    static func needsFunctionNote(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        !confirmed.contains(functionFactID) && isElectrical(analysis)
    }

    // MARK: Behauptungen (Ausdrücke einmal übersetzt)

    /// „funktioniert“, „voll funktionsfähig“, „funktionstüchtig“, „läuft einwandfrei“, „getestet“, „works“, „fully functional“ …
    private static let functionClaimRegex = try? NSRegularExpression(pattern:
        "(?i)(?<![\\p{L}])(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*|funktionsbereit\\p{L}*"
        + "|voll\\s+funktion\\p{L}*|funktion\\s+(ist\\s+)?(einwandfrei|tadellos|gegeben|top|ok|okay|in\\s+ordnung)"
        + "|läuft\\s+(einwandfrei|tadellos|problemlos|perfekt|super|top|gut)|getestet"
        + "|works|working|worked|functional|functioning|fully\\s+operational|operational|tested"
        + "|runs\\s+(perfectly|fine|well|great))(?![\\p{L}])")

    /// Im Titel mit Verstärker davor („voll funktionsfähig“, „fully working“), damit nichts Halbes stehen bleibt.
    private static let titleClaimRegex = try? NSRegularExpression(pattern:
        "(?i)(?<![\\p{L}])((voll|fully|100\\s*%)\\s+)?(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*"
        + "|getestet|functional|functioning|working|works|tested)(?![\\p{L}])")

    /// Wörter, die ein Funktionswort direkt davor oder danach verneinen.
    private static let negationWords: Set<String> = [
        "nicht", "nie", "niemals", "kaum", "not", "never", "no", "cannot", "hardly", "nichts", "untested", "ungetestet",
        "ungeprüft", "unbekannt", "unknown", "defective", "broken"
    ]
    private static let negationPrefixes: [String] = ["kein", "defekt", "kaputt"]

    /// Einschränkungen: Ein Satz mit einem dieser Wörter ist eine ehrliche Teilaussage („nur noch auf Stufe 1“,
    /// „Funktioniert, aber der Timer klemmt“) und bleibt ganz stehen.
    private static let limitingWords: Set<String> = [
        "aber", "jedoch", "nur", "teilweise", "eingeschränkt", "bedingt", "manchmal", "zeitweise", "but", "however", "only",
        "partly", "partially", "sometimes", "limited"
    ]

    /// Wörter mit Apostroph (gerade oder typografisch), klein geschrieben.
    private static func plainWords(_ text: String) -> [String] {
        text.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber && $0 != "'" })
            .map(String.init)
    }

    private static func isNegation(_ word: String) -> Bool {
        negationWords.contains(word) || word.hasSuffix("n't") || negationPrefixes.contains { word.hasPrefix($0) }
    }

    private static func hasLimitation(_ text: String) -> Bool {
        plainWords(text).contains { limitingWords.contains($0) }
    }

    /// Satzteile: getrennt an Satzzeichen und Zeilenumbruch. Die Verneinung gilt nur im selben Satzteil.
    private static func clauses(_ text: String) -> [String] {
        text.split(whereSeparator: { ".!?,;:\n–—".contains($0) }).map(String.init)
    }

    /// Funktionswörter eines Satzteils, je mit „verneint“: zwei Wörter davor oder danach verneinen es
    /// („funktioniert nicht“, „nicht getestet“, „isn't working“, „not fully functional“, „funktioniert leider nicht“).
    private static func claims(in clause: String) -> [Bool] {
        guard let regex = functionClaimRegex else { return [] }
        let ns = clause as NSString
        return regex.matches(in: clause, range: NSRange(location: 0, length: ns.length)).map { match in
            let before = plainWords(ns.substring(to: match.range.location)).suffix(2)
            let after = plainWords(ns.substring(from: match.range.location + match.range.length)).prefix(2)
            return (Array(before) + Array(after)).contains(where: isNegation)
        }
    }

    /// Behauptet dieser Satz die Funktion? Nur, wenn ein Funktionswort unverneint dasteht, keines verneint ist
    /// („Getestet und funktioniert nicht“ ist ein Mangel) und keine Einschränkung im Satz steht.
    private static func sentenceClaimsFunction(_ sentence: String) -> Bool {
        let found = clauses(sentence).flatMap { claims(in: $0) }
        guard found.contains(false), !found.contains(true) else { return false }
        return !hasLimitation(sentence)
    }

    /// Behauptet der Text (Satz für Satz), dass das Gerät funktioniert?
    static func claimsFunction(_ text: String) -> Bool {
        text.split(whereSeparator: { ".!?\n".contains($0) }).contains { sentenceClaimsFunction(String($0)) }
    }

    /// Ein Satz der Beschreibung entfällt, wenn er für ein Gerät ohne Bestätigung die Funktion behauptet.
    static func dropsFunctionClaim(_ sentence: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        claimsFunction(sentence) && needsFunctionNote(analysis, confirmed: confirmed)
    }

    /// Titel ohne Funktions-Behauptung („Toaster voll funktionsfähig“ → „Toaster“). Verneinte oder eingeschränkte
    /// Aussagen („Radio funktioniert nicht“, „Lampe nicht getestet“) bleiben unangetastet. Aufgeräumt wird in `safeTitle`.
    static func removingFunctionClaims(fromTitle title: String) -> String {
        guard claimsFunction(title), let regex = titleClaimRegex else { return title }
        let ns = title as NSString
        let removed = regex.stringByReplacingMatches(in: title, range: NSRange(location: 0, length: ns.length), withTemplate: " ")
        return removed.split(separator: " ").joined(separator: " ")
    }

    /// Suchwort mit Funktions-Behauptung („#funktioniert“) entfällt bei einem Gerät ohne Bestätigung.
    static func dropsFunctionHashtag(_ tag: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        let plain = tag.replacingOccurrences(of: "#", with: "").lowercased()
        let claim = plain.hasPrefix("funktion") || claimsFunction(plain)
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
