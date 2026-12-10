import Foundation

/// WW-0276 (SOLL Abschnitt 3 „Sperrfehler“, Messlatte Nr. 14 und A12): Funktion und Sicherheit im Inseratstext.
///
/// 1. Elektro- und Elektronikgeräte: „funktioniert“, „voll funktionsfähig“, „works“ usw. steht nur im Text, wenn der
///    Verkäufer die Funktion selbst bestätigt hat (Angabe "function" in `confirmed`, wie Material oder Marke). Sonst
///    entfällt der behauptende Satzteil im Text der KI („Funktioniert tadellos, aber Gehäuse zerkratzt.“ → „Gehäuse
///    zerkratzt.“), die Zeile „Funktion nicht geprüft“ steht im Text, und bei der Angabe „Funktion“ steht, was entfernt
///    wurde (`functionRemovalNote`). Eigener Text des Verkäufers (Titel, Beschreibung) wird nie geändert, nur ergänzt.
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
/// anfangen oder enden. Irgendwo in Art oder Name heben `blockers` (ganze Wörter) und `blockerParts` (Wortteile) die
/// Regel ganz auf („Fahrradkindersitz“). Ganze Wörter, damit Marken nicht treffen („Radian“, „Velours“, „Toyota“).
struct SafetyWordRule {
    let exact: Set<String>
    let suffixes: [String]
    let prefixes: [String]
    let unless: [String]
    let blockers: Set<String>
    let blockerParts: [String]
    /// Alle Wendungen in einem einmal übersetzten Ausdruck (WW-0276 Prüfung Nr. 4: nicht bei jedem Aufruf neu).
    private let phraseRegex: NSRegularExpression?

    init(exact: Set<String> = [], suffixes: [String] = [], prefixes: [String] = [], phrases: [String] = [],
         unless: [String] = [], blockers: Set<String> = [], blockerParts: [String] = []) {
        self.exact = exact
        self.suffixes = suffixes
        self.prefixes = prefixes
        self.unless = unless
        self.blockers = blockers
        self.blockerParts = blockerParts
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
        guard !blockers.isEmpty || !blockerParts.isEmpty else { return false }
        return Selling.safetyWords(text).contains { word in
            blockers.contains(word) || blockerParts.contains { word.contains($0) }
        }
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
        blockers: ["rad", "velo", "bike", "bikes", "bicycle"], blockerParts: ["fahrrad", "bike", "bicycle", "velokinder"])

    /// Wörter, die eine „Sitzerhöhung“ zum Kindersitz fürs Auto machen.
    private static let carWords: [String] = ["auto", "kfz", "car", "isofix", "pkw"]

    /// Helme (Fahrrad, Ski, Reiten, Motorrad). „Wilhelm“ und „Schelm“ sind keine Helme, Spielzeug- und Kostümhelme
    /// schützen nicht und bekommen keinen Hinweis.
    static let helmetRule = SafetyWordRule(
        exact: ["helm", "helme", "helmet", "helmets"],
        suffixes: ["helm", "helme", "helmet", "helmets"],
        unless: ["wilhelm", "schelm", "spielzeug", "toy", "kostüm", "faschings"],
        blockers: ["toy", "toys"], blockerParts: ["spielzeug", "kostüm", "costume", "verkleidung", "fasching", "karneval"])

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
    /// Nicht, wenn „mit“/„with“ davor steht: „Skihelm mit Visier“ ist ein Helm, „Kamera mit Tasche“ eine Kamera.
    private static func namesAccessory(_ category: String) -> Bool {
        let words = safetyWords(category)
        guard let head = words.last, accessoryHeads.contains(where: { head.hasSuffix($0) }) else { return false }
        return !words.dropLast().contains { $0 == "mit" || $0 == "with" }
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
    /// „untested“, „ungetestet“ und „nicht geprüft“ treffen nicht (kein Buchstabe direkt davor, „geprüft“ steht nicht in der Liste).
    private static let functionClaimRegex = try? NSRegularExpression(pattern:
        "(?i)(?<![\\p{L}])(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*|funktionsbereit\\p{L}*"
        + "|voll\\s+funktion\\p{L}*|funktion\\s+(ist\\s+)?(einwandfrei|tadellos|gegeben|top|ok|okay|in\\s+ordnung)"
        + "|läuft\\s+(einwandfrei|tadellos|problemlos|perfekt|super|top|gut)|getestet"
        + "|works|working|worked|functional|functioning|fully\\s+operational|operational|tested"
        + "|runs\\s+(perfectly|fine|well|great))(?![\\p{L}])")

    /// Im Titel mit Verstärker davor und danach („voll funktionsfähig“, „fully working“, „funktioniert einwandfrei“),
    /// damit nichts Halbes stehen bleibt.
    private static let titleClaimRegex = try? NSRegularExpression(pattern:
        "(?i)(?<![\\p{L}])((voll|fully|100\\s*%)\\s+)?(funktionier\\p{L}*|funktionsfähig\\p{L}*|funktionstüchtig\\p{L}*"
        + "|getestet|functional|functioning|working|works|tested)"
        + "(\\s+(einwandfrei|tadellos|perfekt|super|top|gut|perfectly|fine|well|great))?(?![\\p{L}])")

    /// Wörter, die ein Funktionswort verneinen, wenn sie höchstens zwei Wörter davor stehen
    /// („nicht getestet“, „isn't working“, „not fully functional“, „no longer works“).
    private static let negationWords: Set<String> = [
        "nicht", "nie", "niemals", "kaum", "not", "never", "no", "cannot", "hardly", "nichts", "untested", "ungetestet",
        "ungeprüft", "unbekannt", "unknown", "defective", "broken"
    ]
    private static let negationPrefixes: [String] = ["kein", "defekt", "kaputt"]

    /// Wörter, die ein Funktionswort verneinen, wenn sie irgendwo danach im selben Satzteil stehen („funktioniert nicht“,
    /// „funktioniert seit gestern nicht mehr“). Nicht „no“ oder „keine“: „Works great no scratches“ verneint nichts.
    private static let trailingNegationWords: Set<String> = [
        "nicht", "nie", "niemals", "nimmer", "kaum", "nichts", "not", "never", "hardly"
    ]

    /// Einschränkungen: Ein Satzteil mit einem dieser Wörter ist eine ehrliche Teilaussage („nur noch auf Stufe 1“,
    /// „only partly works“) und bleibt ganz stehen. Bindewörter („aber“, „but“) trennen Satzteile und zählen hier nicht.
    private static let limitingWords: Set<String> = [
        "nur", "teilweise", "eingeschränkt", "bedingt", "manchmal", "zeitweise", "only", "partly", "partially",
        "sometimes", "limited"
    ]

    /// Bindewörter, an denen ein neuer Satzteil beginnt („Funktioniert tadellos, aber Gehäuse zerkratzt“).
    private static let connectiveWords: Set<String> = ["aber", "but", "jedoch", "however", "allerdings"]

    /// Leerraum vor einem Bindewort: dort beginnt ein neuer Satzteil, auch ohne Komma.
    private static let connectiveSplitRegex = try? NSRegularExpression(pattern:
        "(?i)\\s+(?=(aber|but|jedoch|however|allerdings)(?![\\p{L}]))")

    /// Trennzeichen zwischen Satzteilen.
    private static let clauseSeparators: Set<Character> = [",", ";", ":", "–", "—"]

    /// Satzende: Punkt, Ausrufe- und Fragezeichen, Auslassung.
    private static let sentenceEnd: Set<Character> = [".", "!", "?", "…"]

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

    private static func isTrailingNegation(_ word: String) -> Bool {
        trailingNegationWords.contains(word) || word.hasSuffix("n't")
    }

    private static func hasLimitation(_ text: String) -> Bool {
        plainWords(text).contains { limitingWords.contains($0) }
    }

    /// Ein Satzteil und das Trennzeichen samt Leerraum, das ihm folgt. Alle Teile hintereinander ergeben den Text
    /// Zeichen für Zeichen.
    struct FunctionClause: Equatable {
        var text: String
        var separator: String
    }

    /// Satzteile eines Satzes: getrennt an Komma, Semikolon, Doppelpunkt, Gedankenstrich und vor „aber“/„but“.
    static func functionClauses(_ text: String) -> [FunctionClause] {
        var raw: [FunctionClause] = []
        var current = ""
        var separator = ""
        var inSeparator = false
        for char in text {
            if clauseSeparators.contains(char) {
                if !inSeparator {
                    var moved = ""
                    while let last = current.last, last.isWhitespace {
                        moved.insert(last, at: moved.startIndex)
                        current.removeLast()
                    }
                    separator = moved
                }
                separator.append(char)
                inSeparator = true
            } else if inSeparator && char.isWhitespace {
                separator.append(char)
            } else {
                if inSeparator {
                    raw.append(FunctionClause(text: current, separator: separator))
                    current = ""
                    separator = ""
                    inSeparator = false
                }
                current.append(char)
            }
        }
        raw.append(FunctionClause(text: current, separator: separator))
        guard let regex = connectiveSplitRegex else { return raw }
        // Vor einem Bindewort im Satzteil beginnt ein neuer; der Leerraum davor wird zum Trennzeichen.
        return raw.flatMap { clause -> [FunctionClause] in
            let ns = clause.text as NSString
            let matches = regex.matches(in: clause.text, range: NSRange(location: 0, length: ns.length))
            guard !matches.isEmpty else { return [clause] }
            var parts: [FunctionClause] = []
            var start = 0
            for match in matches where match.range.location > start {
                parts.append(FunctionClause(text: ns.substring(with: NSRange(location: start, length: match.range.location - start)),
                                            separator: ns.substring(with: match.range)))
                start = match.range.location + match.range.length
            }
            parts.append(FunctionClause(text: ns.substring(from: start), separator: clause.separator))
            return parts
        }
    }

    /// Funktionswörter eines Satzteils, je mit „verneint“: zwei Wörter davor („nicht getestet“, „isn't working“,
    /// „not fully functional“) oder ein klares Nein danach im selben Satzteil („funktioniert leider nicht“).
    private static func claims(in clause: String) -> [Bool] {
        guard let regex = functionClaimRegex else { return [] }
        let ns = clause as NSString
        return regex.matches(in: clause, range: NSRange(location: 0, length: ns.length)).map { match in
            let before = plainWords(ns.substring(to: match.range.location)).suffix(2)
            let after = plainWords(ns.substring(from: match.range.location + match.range.length))
            return before.contains(where: isNegation) || after.contains(where: isTrailingNegation)
        }
    }

    /// Schränkt der folgende Satzteil die Behauptung davor ein? „…, aber nur mit Netzteil“, „…, but only on battery“,
    /// „…, nur nicht auf Stufe 2“. Nicht: „…, nur leichte Gebrauchsspuren“ (eine eigene Aussage zum Aussehen).
    private static func limitsPrevious(_ clause: String) -> Bool {
        var words = plainWords(clause)
        var connective = false
        if let first = words.first, connectiveWords.contains(first) {
            words.removeFirst()
            connective = true
        }
        guard let first = words.first, limitingWords.contains(first) else { return false }
        return connective || words.contains(where: isNegation) || !claims(in: clause).isEmpty
    }

    /// Behauptet dieser Satzteil die Funktion? Nur, wenn ein Funktionswort unverneint dasteht, keines verneint ist
    /// („Getestet und funktioniert nicht“ ist ein Mangel), keine Einschränkung darin steht und der nächste Satzteil
    /// die Aussage nicht einschränkt.
    private static func isClaimClause(_ clause: String, next: String?) -> Bool {
        let found = claims(in: clause)
        guard found.contains(false), !found.contains(true), !hasLimitation(clause) else { return false }
        if let next, limitsPrevious(next) { return false }
        return true
    }

    /// Satzteil ohne Bindewort am Anfang und ohne Leerraum („aber Gehäuse zerkratzt“ → „Gehäuse zerkratzt“).
    private static func droppingLeadingConnective(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = plainWords(trimmed).first, connectiveWords.contains(first),
              trimmed.lowercased().hasPrefix(first) else { return trimmed }
        return String(trimmed.dropFirst(first.count)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Ein Satz der KI ohne die Satzteile, die bei einem Gerät ohne Bestätigung die Funktion behaupten. Alles andere
    /// bleibt: Mängel, Verneinungen („funktioniert nicht“), Einschränkungen („nur mit Netzteil“) und ehrliche Aussagen
    /// („Funktion nicht geprüft“, „untested“). Ohne Behauptung kommt der Satz Zeichen für Zeichen unverändert zurück.
    /// „Funktioniert tadellos, aber Gehäuse zerkratzt.“ → „Gehäuse zerkratzt.“; „Funktioniert einwandfrei.“ → leer.
    /// `removed`: die entfernten Satzteile, wie sie dastanden (für den Hinweis bei der Angabe „Funktion“).
    static func removingFunctionClaims(fromSentence sentence: String) -> (text: String, removed: [String]) {
        var body = sentence
        var tail = ""
        while let last = body.last, last.isWhitespace || sentenceEnd.contains(last) {
            tail.insert(last, at: tail.startIndex)
            body.removeLast()
        }
        let clauses = functionClauses(body)
        var kept: [FunctionClause] = []
        var removed: [String] = []
        var firstRemoved = false
        for (index, clause) in clauses.enumerated() {
            let next = index + 1 < clauses.count ? clauses[index + 1].text : nil
            if isClaimClause(clause.text, next: next) {
                let shown = droppingLeadingConnective(clause.text)
                if !shown.isEmpty { removed.append(shown) }
                if index == 0 { firstRemoved = true }
                // Das Trennzeichen vor dem entfernten Teil entfällt mit ihm.
                if !kept.isEmpty { kept[kept.count - 1].separator = clause.separator }
            } else {
                kept.append(clause)
            }
        }
        guard !removed.isEmpty else { return (sentence, []) }
        var text = kept.map { $0.text + $0.separator }.joined()
        if firstRemoved {
            text = droppingLeadingConnective(text)
            if let first = text.first { text = String(first).uppercased() + text.dropFirst() }
        }
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.contains(where: { $0.isLetter || $0.isNumber }) else { return ("", removed) }
        return (text + tail.trimmingCharacters(in: .whitespacesAndNewlines), removed)
    }

    /// Behauptet der Text (Satz für Satz, Satzteil für Satzteil), dass das Gerät funktioniert?
    static func claimsFunction(_ text: String) -> Bool {
        text.split(whereSeparator: { ".!?\n".contains($0) }).contains {
            !removingFunctionClaims(fromSentence: String($0)).removed.isEmpty
        }
    }

    /// Ein Satz der Beschreibung behauptet für ein Gerät ohne Bestätigung die Funktion (mindestens ein Satzteil fällt weg).
    static func dropsFunctionClaim(_ sentence: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        claimsFunction(sentence) && needsFunctionNote(analysis, confirmed: confirmed)
    }

    /// Titel ohne Funktions-Behauptung („Toaster voll funktionsfähig“ → „Toaster“). Verneinte oder eingeschränkte
    /// Aussagen („Radio funktioniert nicht“, „Lampe nicht getestet“) bleiben unangetastet. Aufgeräumt wird in `safeTitle`.
    static func removingFunctionClaims(fromTitle title: String) -> String {
        guard let regex = titleClaimRegex else { return title }
        let clauses = functionClauses(title)
        var kept: [FunctionClause] = []
        var changed = false
        for (index, clause) in clauses.enumerated() {
            let next = index + 1 < clauses.count ? clauses[index + 1].text : nil
            guard isClaimClause(clause.text, next: next) else {
                kept.append(clause)
                continue
            }
            changed = true
            let ns = clause.text as NSString
            let stripped = regex.stringByReplacingMatches(in: clause.text, range: NSRange(location: 0, length: ns.length),
                                                          withTemplate: " ")
                .split(separator: " ").joined(separator: " ")
            if stripped.contains(where: { $0.isLetter || $0.isNumber }) {
                kept.append(FunctionClause(text: stripped, separator: clause.separator))
            } else if !kept.isEmpty {
                kept[kept.count - 1].separator = clause.separator
            }
        }
        guard changed else { return title }
        return kept.map { $0.text + $0.separator }.joined().split(separator: " ").joined(separator: " ")
    }

    /// Die Behauptungen, die `removingFunctionClaims(fromTitle:)` aus einem Titel nimmt („voll funktionsfähig“).
    static func functionClaimSnippets(inTitle title: String) -> [String] {
        guard let regex = titleClaimRegex else { return [] }
        let clauses = functionClauses(title)
        var snippets: [String] = []
        for (index, clause) in clauses.enumerated() {
            let next = index + 1 < clauses.count ? clauses[index + 1].text : nil
            guard isClaimClause(clause.text, next: next) else { continue }
            let ns = clause.text as NSString
            for match in regex.matches(in: clause.text, range: NSRange(location: 0, length: ns.length)) {
                snippets.append(ns.substring(with: match.range).trimmingCharacters(in: .whitespacesAndNewlines))
            }
        }
        return snippets
    }

    /// Suchwörter, die ehrlich von einem Mangel oder fehlender Prüfung sprechen („#funktioniertnicht“), bleiben.
    private static let honestTagParts: [String] = [
        "nicht", "kaputt", "defekt", "ungeprüft", "ungetestet", "untested", "notworking", "broken", "defect"
    ]

    /// Suchwort mit Funktions-Behauptung („#funktioniert“) entfällt bei einem Gerät ohne Bestätigung.
    static func dropsFunctionHashtag(_ tag: String, analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        let plain = tag.replacingOccurrences(of: "#", with: "").lowercased()
        if honestTagParts.contains(where: { plain.contains($0) }) { return false }
        let claim = plain.hasPrefix("funktion") || claimsFunction(plain)
        return claim && needsFunctionNote(analysis, confirmed: confirmed)
    }

    // MARK: Hinweis bei der Angabe „Funktion“ (nichts verschwindet still)

    /// Was die App aus dem Vorschlag der KI (Beschreibung, Titel, Suchwörter, auch die Fassungen je Börse) entfernt,
    /// solange die Funktion nicht bestätigt ist; wörtlich, ohne Doppelte, höchstens drei. Leer, wenn nichts entfernt wird.
    static func removedFunctionClaims(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> [String] {
        guard needsFunctionNote(analysis, confirmed: confirmed) else { return [] }
        let listingTitle = analysis.listing.title.trimmingCharacters(in: .whitespacesAndNewlines)
        var titles = [listingTitle.isEmpty ? analysis.item.title : listingTitle]
        var texts = [analysis.listing.description]
        if let variants = analysis.listingVariants {
            for key in variants.keys.sorted() {
                guard let variant = variants[key] else { continue }
                titles.append(variant.title)
                texts.append(variant.description)
            }
        }
        var found: [String] = []
        for text in texts {
            var sentences: [String] = []
            text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .bySentences) { sentence, _, _, _ in
                if let sentence { sentences.append(sentence) }
            }
            for sentence in sentences { found += removingFunctionClaims(fromSentence: sentence).removed }
        }
        for title in titles { found += functionClaimSnippets(inTitle: title) }
        for tag in analysis.listing.hashtags where dropsFunctionHashtag(tag, analysis: analysis, confirmed: confirmed) {
            found.append("#" + tag.replacingOccurrences(of: "#", with: "").replacingOccurrences(of: " ", with: ""))
        }
        var unique: [String] = []
        for snippet in found {
            let lower = snippet.lowercased()
            if unique.contains(where: { $0.lowercased().contains(lower) }) { continue }
            unique.append(snippet)
        }
        return Array(unique.prefix(3))
    }

    /// Kurzer Hinweis bei der Angabe „Funktion“: „Aus dem Vorschlag entfernt: „funktioniert einwandfrei“. …“;
    /// `nil`, wenn nichts entfernt wurde.
    static func functionRemovalNote(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> String? {
        let snippets = removedFunctionClaims(analysis, confirmed: confirmed)
        guard !snippets.isEmpty else { return nil }
        return T("check.function.removed", snippets.map { T("check.function.quote", $0) }.joined(separator: ", "))
    }

    // MARK: Eigener Titel

    /// Ist ein gespeicherter Titel der Vorschlag der App (mit oder ohne Funktions-Behauptung, auch aus der Zeit vor
    /// WW-0276) und nicht vom Verkäufer selbst geschrieben? Nur Vorschläge prüft die App auf „funktioniert“.
    static func isSuggestedTitle(_ stored: String, analysis: ResaleAnalysis) -> Bool {
        stored == safeTitle(analysis) || stored == safeTitle(analysis, checksFunction: false)
    }
    // MARK: Zeilen im Inserat

    /// Zeilen für die Angaben-Liste: „Funktion nicht geprüft“ (nur Geräte ohne Bestätigung), dann die Sicherheitshinweise.
    static func functionSafetyLines(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> [String] {
        var lines: [String] = []
        if needsFunctionNote(analysis, confirmed: confirmed) { lines.append(T("listing.f.functionUntested")) }
        lines.append(contentsOf: safetyNotes(analysis).map(\.line))
        return lines
    }

    /// Wie `ensuringFlaws`: Auch nach eigenen Textänderungen fehlen die Zeilen nicht. Fehlt eine, wird sie angehängt;
    /// kein Satz des Textes wird entfernt oder geändert (eigener Text des Verkäufers bleibt Zeichen für Zeichen).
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
