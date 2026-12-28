import Foundation

/// Rechtsmittel, wörtlich aus dem Brief („Klage“, „Widerspruch“). Die App deutet nie um: Wer klagen muss,
/// verliert mit einem Widerspruch beim Amt womöglich die Frist.
struct Remedy: Equatable {
    enum Way: Equatable {
        /// Einspruch, Widerspruch, Beschwerde, Einsprache: Dafür gibt es eine Vorlage.
        case letter
        /// Klage, Berufung, Revision: nur beim Gericht, keine Vorlage.
        case court
        /// Vorlageantrag, Rechtsvorschlag, Rekurs oder mehrere Wege im selben Satz: keine Vorlage.
        case other
    }

    /// So, wie es im Brief steht; bei mehreren „Widerspruch oder Klage“.
    var word: String
    var way: Way
    /// Dort genanntes Gericht oder Betreibungsamt, leer, wenn der Satz keines nennt.
    var place: String
    /// Steht nur fest, wer schon etwas erhoben hat, oder nennt der Satz mehrere Wege: Diese stehen zur Wahl, entschieden wird am Brief.
    var choices: [String] = []
    /// Steht das Wort so im Brief? Sonst weiß die App nur, wohin es geht (Gericht, Behörde), oder gar nichts.
    var isNamed = true
    /// „Réclamation“, „bezwaar“: ein Schreiben ans Amt in einer anderen Sprache. Unsere Vorlagen sind deutsch, der Entwurf der KI kann passen.
    var isForeignLetter = false

    var hasTemplate: Bool { way == .letter }

    /// Wege zur Wahl, wenn der Satz kein Rechtsmittel nennt, und die beiden Auswege, die immer dabeistehen.
    enum Route: String, CaseIterable {
        case office = "route:office", court = "route:court", other = "route:other", unknown = "route:unknown"
        var title: String {
            switch self {
            case .office: return T("route.office")
            case .court: return T("route.court")
            case .other: return T("route.other")
            case .unknown: return T("route.unknown")
            }
        }
    }

    /// Was bei „Welcher Weg gilt?“ zur Wahl steht: Kennung und Beschriftung. Das Wort im Brief kann keines der gefundenen sein.
    var options: [(id: String, title: String)] {
        guard !choices.isEmpty else { return [] }
        let known = choices.filter { Route(rawValue: $0) == nil }.map { (id: $0, title: $0) }
        let routes = choices.compactMap(Route.init(rawValue:)) + [.other, .unknown]
        return known + routes.map { (id: $0.rawValue, title: $0.title) }
    }

    /// Der Weg steht nicht fest: fragen, bis dahin keine Vorlage und kein Entwurf mit Rechtsmittel.
    private static func ask(_ choices: [String]) -> Remedy {
        Remedy(word: T("remedy.which"), way: .other, place: "", choices: choices, isNamed: false)
    }

    /// Groß im Brief, was zu tun ist.
    var actionText: String {
        if !choices.isEmpty { return T("remedy.which") }
        if way == .court, !isNamed { return T("action.court") }
        if !isNamed { return way == .letter || isForeignLetter ? T("action.objection") : T("remedy.which") }
        return T("action.remedy", word)
    }

    private static let letterWords = ["Einspruch", "Widerspruch", "Beschwerde", "Einsprache"]
    private static let courtWords = ["Klage", "Anfechtungsklage", "Verpflichtungsklage", "Feststellungsklage", "Leistungsklage",
                                     "Kündigungsschutzklage", "Berufung", "Revision", "Nichtzulassungsbeschwerde", "Rechtsbeschwerde", "Antrag auf gerichtliche Entscheidung"]
    private static let otherWords = ["Vorlageantrag", "Rechtsvorschlag", "Rekurs"]

    /// Ganze Wörter, auch gebeugt. „Widerspruchsbescheid“ und „Klageschrift“ sind kein Rechtsmittel.
    private static func position(of word: String, in text: String) -> Int? {
        let stem = word.replacingOccurrences(of: "ruch", with: "r[uü]ch").replacingOccurrences(of: "schlag", with: "schl[aä]g")
            .replacingOccurrences(of: "antrag", with: "antr[aä]g")
        guard let range = text.range(of: "(?<!\\p{L})\(stem)(?:e|es|s|en|n)?(?!\\p{L})", options: [.regularExpression, .caseInsensitive]) else { return nil }
        return text.distance(from: text.startIndex, to: range.lowerBound)
    }

    /// Weiche Trennstellen und Zeilenenden aus dem Foto stören die Suche nicht.
    private static func plain(_ quote: String) -> String {
        quote.replacingOccurrences(of: "\u{00AD}", with: "")
            .replacingOccurrences(of: #"(\p{L})[-‐]\s+(\p{Ll})"#, with: "$1$2", options: .regularExpression)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: "Klageerhebung", with: "Klage")
    }

    /// Alle Rechtsmittel im Satz, in der Reihenfolge des Briefs.
    static func words(in quote: String) -> [String] {
        let text = plain(quote)
        return (letterWords + courtWords + otherWords)
            .compactMap { word in position(of: word, in: text).map { (word: word, at: $0) } }
            .sorted { $0.at < $1.at }.map { $0.word }
    }

    /// Sätze und Satzteile; „31. Januar“ trennt nicht.
    private static func clauses(_ quote: String) -> [String] {
        plain(quote).replacingOccurrences(of: #"(?<=\p{Ll}{2})[.;,:] "#, with: "\n", options: .regularExpression).components(separatedBy: "\n")
    }

    private static func has(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// „Sie haben Widerspruch erhoben“, „über Ihren Widerspruch“, „Die Gegenseite hat Klage eingereicht“: schon geschehen, kein offener Weg.
    private static func isDone(_ clause: String) -> Bool {
        let done = #"(?:erhoben|eingelegt|eingereicht|gestellt|zurückgewiesen|abgewiesen|entschieden)"#
        if has(#"(?<!\p{L})(?:kann|können|könnte\p{L}*) .*"# + done + #" werden(?!\p{L})"#, clause) { return false }
        let helper = #"(?:haben|habe|hat|hatten|hatte|wurde|wurden|worden)(?!\p{L})"#
        if has(#"(?<!\p{L})"# + helper + ".*" + done, clause) || has(done + #"\s+"# + helper, clause) { return true }
        let own = #"(?<!\p{L})(?:(?:ihr|dein)(?:e|en|em|es|er)?|von ihnen (?:erhobene|eingelegte|eingereichte)[nr]?)\s+(?:\p{L}+\s+)?(?:widerspr[uü]ch|einspr[uü]ch|klage|beschwerde|berufung|einsprache)"#
        let opens = #"(?<!\p{L})(?:kann|können|könnte\p{L}*|möglich|zulässig|statthaft|gegeben|einlegen|einzulegen|einreichen|einzureichen|erheben|binnen|innerhalb|innert)(?!\p{L})"#
        return has(own, clause) && !has(opens, clause)
    }

    static func find(in quote: String) -> Remedy? {
        // Was schon erhoben ist, ist kein Weg, der jetzt offensteht.
        let parts = clauses(quote), open = parts.filter { !isDone($0) }
        let quote = open.count == parts.count ? quote : open.joined(separator: ". ")
        var words = words(in: quote)
        var source = quote
        // Bescheide erwähnen oft nebenbei die Klage. Es zählt der Weg, den der Brief eröffnet („ist der Einspruch gegeben“).
        if words.count > 1, let opened = opened(in: quote) { (words, source) = ([opened.word], opened.source) }
        guard let first = words.first else { return nil }
        let place = place(in: source)
        guard words.count > 1 else {
            return Remedy(word: first, way: courtWords.contains(first) ? .court : otherWords.contains(first) ? .other : .letter, place: place)
        }
        // „Klage oder Berufung“ bleibt beim Gericht; gemischt entscheidet der Leser am Brief, nicht die App.
        let isCourt = words.allSatisfy(courtWords.contains)
        return Remedy(word: words.joined(separator: " / "), way: isCourt ? .court : .other, place: place, choices: isCourt ? [] : words)
    }

    /// Der eine Weg, den der Text ausdrücklich eröffnet. Eröffnet er zwei verschiedene oder keinen, bleibt es offen.
    private static func opened(in quote: String) -> (word: String, source: String)? {
        let opens = #"(?<!\p{L})(?:gegeben|zulässig|statthaft|eingelegt|einlegen|einzulegen|eingereicht|einreichen|einzureichen|erhoben|erheben|zu erheben)(?!\p{L})"#
        let closes = #"(?<!\p{L})(?:nicht|kein|keine|keinen|ausgeschlossen|unzulässig|zurückgewiesen|abgewiesen|erfolglos\p{L}*)(?!\p{L})"#
        let open = clauses(quote).filter { part in
            !words(in: part).isEmpty && part.range(of: opens, options: [.regularExpression, .caseInsensitive]) != nil
                && part.range(of: closes, options: [.regularExpression, .caseInsensitive]) == nil
        }
        let found = Set(open.flatMap(words(in:)))
        guard found.count == 1, let word = found.first else { return nil }
        return (word, open.joined(separator: ". "))
    }

    /// Ein Gericht ohne Wort für das Rechtsmittel („beim Verwaltungsgericht angefochten“): wie eine Klage behandeln.
    private static func atCourt(_ quote: String) -> Remedy? {
        let text = plain(quote)
        guard let range = text.range(of: #"(?<!\p{L})\p{L}*gericht(?:s|e|en|shofs?)?(?!\p{L})"#, options: [.regularExpression, .caseInsensitive]) else { return nil }
        let isChallenge = text.range(of: #"anfecht|angefochten"#, options: [.regularExpression, .caseInsensitive]) != nil
        let place = place(in: text)
        return Remedy(word: isChallenge ? "Anfechtung" : place.isEmpty ? String(text[range]) : place, way: .court, place: place, isNamed: isChallenge)
    }

    // MARK: Belehrung in einer anderen Sprache

    /// Gerichte und Klagen auf Französisch, Italienisch, Rätoromanisch, Englisch, Spanisch, Portugiesisch, Niederländisch, Polnisch und Türkisch.
    private static let foreignCourt = #"(?<!\p{L})(?:tribuna(?:l|le|ux|li|is|les|lului|ls?|l'|w)?(?!\p{L})|cour (?:d['’]appel|administrative|cantonale|de |des |suprême)|greffe|juge(?!\p{L})|corte (?:d['’]|di |de )|giudice|dretgira|(?:the|district|county|administrative|labour|labor|employment|high|local|social|regional|federal|competent) court|court of |lawsuit|judge(?!\p{L})|juzgado|audiencia |juez(?!\p{L})|contencioso|juiz(?:o)?(?!\p{L})|rechtbank|gerechtshof|rechter(?!\p{L})|sąd(?:u|em|zie|owi|y|ów)?(?!\p{L})|sądow|mahkeme)"#
    /// Ein Schreiben an die Stelle, die entschieden hat, oder an die nächste Behörde.
    private static let foreignLetter = #"(?<!\p{L})(?:réclamations?|oppositions?|objections?|recours (?:gracieux|administratif|hiérarchique)|reclami?o?(?!\p{L})|opposizion[ei]|reclamaci(?:ón|ones)|recurso de (?:reposición|alzada)|oposici(?:ón|ones)|reclamaç(?:ão|ões)|oposição|recurso hierárquico|bezwaar(?:schrift)?|sprzeciwu?|odwołani[ae]|itiraz)(?!\p{L})"#
    /// Wort, das je nach Land und Stelle ans Gericht oder an eine Behörde führt.
    private static let foreignOpen = #"(?<!\p{L})(?:recours|ricors[oi]|recurs|recursos?|appeals?|appel|appello|beroep|skarg[aęi]|dava)(?!\p{L})"#

    private static func first(_ pattern: String, _ text: String) -> String? {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]).map { String(text[$0]).trimmingCharacters(in: .whitespaces) }
    }

    /// „Votre réclamation est rejetée“: schon erhoben, kein offener Weg.
    private static func isForeignDone(_ clause: String) -> Bool {
        has(#"(?<!\p{L})(?:votre|vostr[oa]|su[oa]?|seu|sua|your|uw|je|jouw|pana|pani|twój|twoje)\s+(?:\p{L}+\s+){0,2}(?:"# + foreignLetter + "|" + foreignOpen + ")", clause)
            && !has(#"(?<!\p{L})(?:peut|peuvent|pouvez|puoi?|può|possono|possibile|may|can|must|puede|podrá|pode|poderá|kunt|kan|moet|można|może|doit|deve|debe)(?!\p{L})"#, clause)
    }

    /// Fremdsprachiger Satz: ein Gericht führt zum Gericht, ein eindeutiges Wort ans Amt, sonst entscheidet der Leser.
    private static func foreign(_ quote: String) -> Remedy? {
        let open = clauses(quote).filter { !isForeignDone($0) }
        let court = open.filter { has(foreignCourt, $0) }, office = open.filter { !has(foreignCourt, $0) && has(foreignLetter, $0) }
        // Beides im selben Text: „Opposition à l'office … recours au tribunal“.
        if !court.isEmpty, !office.isEmpty { return ask([Route.office.rawValue, Route.court.rawValue]) }
        if let clause = court.first {
            let word = first(foreignLetter, clause) ?? first(foreignOpen, clause) ?? first(foreignCourt, clause) ?? ""
            return Remedy(word: word.sentenceStart, way: .court, place: "", isNamed: false)
        }
        if let clause = office.first, let word = first(foreignLetter, clause) {
            return Remedy(word: word.sentenceStart, way: .other, place: "", isForeignLetter: true)
        }
        return nil
    }

    /// Ist der Satz deutsch? Nur dann passt eine deutsche Vorlage.
    private static func isGerman(_ quote: String) -> Bool {
        let common = #"(?<!\p{L})(?:der|die|das|dem|den|diese[nmrs]?|innerhalb|binnen|innert|nach|gegen|und|eine[smnr]?|tagen?|monat(?:s|en|e)?|wochen?|bescheid|können|kann|sie|ist|bei)(?!\p{L})"#
        guard let regex = try? NSRegularExpression(pattern: common, options: [.caseInsensitive]) else { return false }
        return regex.numberOfMatches(in: quote, range: NSRange(quote.startIndex..., in: quote)) >= 3
    }

    /// „beim Verwaltungsgericht Düsseldorf“ → „Verwaltungsgericht Düsseldorf“
    static func place(in quote: String) -> String {
        let pattern = #"(?<!\p{L})(?:beim|bei dem|bei der|zum|vor dem|an das)\s+(?:(?:zuständigen|örtlich zuständigen|dem|genannten)\s+)?((?:\p{Lu}[\p{L}\-]*\s)?\p{Lu}[\p{L}\-]*(?:gericht|gerichtshof|betreibungsamt)s?(?:\s(?:am\s|in\s)?\p{Lu}[\p{L}\-]+)?|Betreibungsamt(?:\s\p{Lu}[\p{L}\-]+)?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: quote, range: NSRange(quote.startIndex..., in: quote)),
              let range = Range(match.range(at: 1), in: quote) else { return "" }
        return String(quote[range])
    }

    /// Rechtsmittel zu einer Frist. Steht keines im zitierten Satz, zählt die kurze Handlung nur, wenn sie zum Gericht führt:
    /// So wird aus „Klage erheben“ nie eine Vorlage ans Amt.
    static func find(for deadline: LetterAnalysis.Deadline) -> Remedy? {
        guard let chosen = deadline.chosenRemedy else { return printed(for: deadline) }
        switch Route(rawValue: chosen) {
        case .office:
            // Das Wort bleibt offen: Die Vorlage hat dafür eine Lücke. Zu einem fremdsprachigen Bescheid passt keine deutsche Vorlage.
            let german = isGerman(deadline.quote)
            return Remedy(word: T("deadline.kind.objection").sentenceStart, way: german ? .letter : .other, place: "", isNamed: false, isForeignLetter: !german)
        case .court:
            return Remedy(word: T("route.court.short"), way: .court, place: place(in: deadline.quote), isNamed: false)
        case .other, .unknown:
            return Remedy(word: T("remedy.which"), way: .other, place: "", isNamed: false)
        case nil: break
        }
        let place = place(in: deadline.quote), isCourt = courtWords.contains(chosen)
        return Remedy(word: chosen, way: isCourt ? .court : otherWords.contains(chosen) ? .other : .letter,
                      place: place.localizedCaseInsensitiveContains("gericht") == isCourt ? place : "")
    }

    /// Wie `find(for:)`, aber ohne die Antwort des Nutzers.
    static func printed(for deadline: LetterAnalysis.Deadline) -> Remedy? {
        if let printed = find(in: deadline.quote) { return printed }
        if let told = find(in: deadline.action + ". " + deadline.description), !told.hasTemplate { return told }
        guard deadline.kind == "objection" else { return nil }
        if let court = atCourt(deadline.quote) { return court }
        if let foreign = foreign(deadline.quote) { return foreign }
        // Auch die kurze Handlung darf nur strenger machen: Nennt sie ein Gericht, geht es dorthin.
        let told = deadline.action + ". " + deadline.description
        if let court = atCourt(told) ?? (has(foreignCourt, told) ? Remedy(word: T("route.court.short"), way: .court, place: "", isNamed: false) : nil) { return court }
        // Kein Wort erkannt, oder der Satz nennt nur, was schon erhoben ist: nicht raten, welcher Weg jetzt gilt, sondern fragen.
        var found = words(in: deadline.quote)
        guard !found.isEmpty else { return ask([Route.office.rawValue, Route.court.rawValue]) }
        if !found.contains(where: letterWords.contains) { found.insert("Widerspruch", at: 0) }
        if !found.contains(where: courtWords.contains) { found.append("Klage") }
        return ask(found)
    }

    /// Das Rechtsmittel des Briefs: aus der Einspruchsfrist, sonst aus irgendeinem Fristsatz.
    static func find(for analysis: LetterAnalysis) -> Remedy? {
        let own = analysis.allDeadlines.filter { $0.kind == "objection" }
        if let first = own.compactMap({ find(for: $0) }).first { return first }
        return own.isEmpty ? analysis.allDeadlines.compactMap { find(in: $0.quote) }.first : nil
    }

    /// Name in der Zeile und Überschrift: das Wort aus dem Brief, sonst neutral „Einspruch oder Widerspruch“.
    static func label(for deadline: LetterAnalysis.Deadline) -> String {
        find(for: deadline)?.word ?? T("deadline.kind.objection").sentenceStart
    }

    /// Wohin damit.
    var whereText: String {
        if !choices.isEmpty { return T("remedy.ask") }
        if way != .court, !isNamed { return T("remedy.unnamed") }
        switch way {
        case .court: return place.isEmpty ? T("remedy.court.where") : T("remedy.court.named", place)
        case .other: return place.isEmpty ? T("remedy.other.where", word) : T("remedy.other.named", word, place)
        case .letter: return place.isEmpty ? "" : T("remedy.letter.named", place)
        }
    }

    /// Nennt der Text genau ein Rechtsmittel, das mit einem Brief ans Amt geht?
    static func isOneLetterWord(_ words: [String]) -> Bool { Set(words).count == 1 && words.allSatisfy(letterWords.contains) }

    /// Fremdsprachige Wörter im Entwurf der KI, die ein Rechtsmittel nennen.
    static func hasForeignWord(_ text: String) -> Bool { has(foreignLetter, text) || has(foreignOpen, text) }

    /// Wer hilft, je Land. Berufung und Revision gehen meist nur mit Anwalt.
    func helpText(country: String) -> String {
        if way != .court { return T("remedy.help.other") }
        let isAppeal = ["berufung", "revision", "beschwerde"].contains { word.localizedCaseInsensitiveContains($0) }
        if isAppeal, !word.localizedCaseInsensitiveContains("klage") { return T("remedy.help.appeal") }
        switch country {
        case "AT": return T("remedy.help.AT")
        case "CH": return T("remedy.help.CH")
        default: return T("remedy.help.DE")
        }
    }
}

extension LetterAnalysis {
    /// „Seite 2 fehlt“ und dergleichen, für die Hauptseite. `nil`, wenn alles lesbar war.
    var pageHint: String? {
        let text = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    /// Beratung, die zum Brief passt: Muss man vor Gericht oder ist gekündigt, steht sie immer da.
    var neededHelp: HelpAdvice {
        var result = help
        if let kind = Termination.kind(of: self) {
            result.level = "lawyer"
            result.topic = kind == .job ? "labour" : kind == .home ? "tenancy" : result.topic
        } else if Remedy.find(for: self).map({ !$0.hasTemplate }) ?? false {
            result.level = "lawyer"
        }
        return result
    }
}
