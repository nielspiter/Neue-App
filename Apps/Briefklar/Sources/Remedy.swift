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

    var hasTemplate: Bool { way == .letter }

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

    static func find(in quote: String) -> Remedy? {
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
        return Remedy(word: words.joined(separator: " / "), way: isCourt ? .court : .other, place: place)
    }

    /// Der eine Weg, den der Text ausdrücklich eröffnet. Eröffnet er zwei verschiedene oder keinen, bleibt es offen.
    private static func opened(in quote: String) -> (word: String, source: String)? {
        let opens = #"(?<!\p{L})(?:gegeben|zulässig|statthaft|eingelegt|einlegen|einzulegen|erhoben|erheben|zu erheben)(?!\p{L})"#
        let closes = #"(?<!\p{L})(?:nicht|kein|keine|keinen|ausgeschlossen|unzulässig|zurückgewiesen|abgewiesen|erfolglos\p{L}*)(?!\p{L})"#
        let parts = plain(quote).replacingOccurrences(of: #"(?<=\p{Ll}{2})[.;,] "#, with: "\n", options: .regularExpression).components(separatedBy: "\n")
        let open = parts.filter { part in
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
        return Remedy(word: isChallenge ? "Anfechtung" : place.isEmpty ? String(text[range]) : place, way: .court, place: place)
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
        if let printed = find(in: deadline.quote) { return printed }
        if let told = find(in: deadline.action + ". " + deadline.description), !told.hasTemplate { return told }
        return deadline.kind == "objection" ? atCourt(deadline.quote) : nil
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
        switch way {
        case .court: return place.isEmpty ? T("remedy.court.where") : T("remedy.court.named", place)
        case .other: return place.isEmpty ? T("remedy.other.where", word) : T("remedy.other.named", word, place)
        case .letter: return place.isEmpty ? "" : T("remedy.letter.named", place)
        }
    }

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

/// Kündigung durch Arbeitgeber oder Vermieter: Die Frist dafür steht oft nicht im Brief, sondern im Gesetz.
/// Arbeit. DE: 3 Wochen ab Zugang (§ 4 KSchG). AT: Anfechtung meist in ein bis zwei Wochen (§ 105 ArbVG).
/// CH: Einsprache bis zum Ende der Kündigungsfrist, Klage in 180 Tagen danach (Art. 336b OR).
/// Wohnung. DE: Widerspruch meist bis zwei Monate vor dem Ende (§ 574b BGB). AT: Einwendungen in vier Wochen gegen die
/// gerichtliche Aufkündigung (§ 33 MRG). CH: Anfechtung in 30 Tagen (Art. 273 OR).
/// Bewusst kein gerechnetes Datum: Ob und ab wann die Frist läuft, hängt vom Einzelfall ab.
enum Termination {
    enum Kind: Equatable { case job, home }

    /// Wörter für „kündigen“ in acht Sprachen.
    private static let words = ["kündig", "kuendig", "entlass", "terminat", "dismiss", "licenci", "despid", "despedi", "licenzia",
                                "ontslag", "ontslaan", "wypowiedz", "wypowiada", "zwolnie", "disdett", "résili", "opzeg", "évict", "evict"]
    /// „endet“, „aufgelöst“ und dergleichen; zählt nur zusammen mit dem Vertrag.
    private static let ends = #"beend|endet|enden|zu ende|auflös|aufgelöst|gelöst|\bends?\b|\bending\b|\bended\b|terminat|rupture|rompre|rompu|résili|met(?:tre|tons|tent)? fin|prend(?:ra)? fin|\bcess|risol|disdett|recess|\bfinisce|rescind|rescis|extin|\btermina|finaliz|\bcesa|denúncia|denunci|beëindig|beeindig|eindig|ontbind|ontbond|opzeg|opgezegd|rozwiąz|wypowi|zakończ|ustaj|ustan|wygaś"#
    private static let jobs = #"arbeitsverhältnis|arbeitsvertrag|dienstverhältnis|dienstvertrag|anstellung|beschäftigungsverhältnis|employment|\bjob\b|contrat de travail|rapports? de travail|\bemploi\b|rapporto di lavoro|contratto di lavoro|\bimpiego|contrato laboral|contrato de trabajo|relación laboral|\bempleo|contrato de trabalho|relação de trabalho|\bemprego|arbeidsovereenkomst|arbeidscontract|dienstverband|umow\p{L}+ o pracę|stosunek pracy|stosunku pracy|zatrudnieni"#
    private static let leases = #"mietverhältnis|mietvertrag|tenancy|\blease\b|rental (?:contract|agreement)|\bbail\b|contrat de location|contratto d(?:i |')affitto|locazione|contrato de alquiler|arrendamiento|arrendamento|huurovereenkomst|huurcontract|umow\p{L}+ najmu|\bnajem|\bnajmu"#
    private static let homes = #"wohnung|\bflat\b|apartment|\bhome\b|logement|appartement|appartamento|alloggio|vivienda|\bpiso\b|habitação|\bcasa\b|apartamento|woning|mieszkani|\blokal"#
    private static let leaves = #"\bräum(?:en|ung|e|t)?\b|geräumt|ausziehen|auszuziehen|verlassen|herausgeben|herauszugeben|move out|vacate|\bleave\b|quitter|libérer|expuls|lasciare|liberare|sfratt|rilasci|desaloj|abandonar|\bdejar|desahuci|desocup|\bsair\b|deixar|despej|verlaten|ontruim|opuści|opuszcz|opróżni|eksmis|wyprowadz"#
    /// Nur angedroht, möglich oder die eigene Kündigung des Mieters: keine Kündigung vom Vermieter.
    private static let onlyMentioned = #"droh|andernfalls|\bsonst\b|könn|\bkann\b|würd|vorbehalt|behalten uns|\bfalls\b|\bwenn\b|bestätig|kündigungsfrist|(?:ihre|deine|eure)r? kündigung (?:erhalten|bekommen)|threat|otherwise|\bmay\b|\bcould\b|\bif\b|confirm|menac|sinon|pourr|\bpeut|\bsi\b|minacc|altrimenti|\bpuò|potrebb|\bse\b|conferm|amenaz|podr|\bpuede|de lo contrario|ameaç|caso contrário|\bpode|dreig|anders|\bkan\b|\bkunnen|\bals\b|bevestig|groz|groź|\bmoże|\bjeśli|\bjeżeli|potwierdz|inaczej"#

    private static func has(_ pattern: String, _ text: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// Beide Wörter im selben Satz, nicht weiter als eine Zeile auseinander.
    private static func pair(_ a: String, _ b: String, _ text: String) -> Bool {
        has("(?:\(a)).{0,70}(?:\(b))|(?:\(b)).{0,70}(?:\(a))", text)
    }

    static func kind(of analysis: LetterAnalysis) -> Kind? {
        let sender = analysis.sender.kind, topic = analysis.help.topic
        let parts = [analysis.subject, analysis.inOneSentence, analysis.summary, analysis.deadline.quote] + analysis.keyPoints
        // Satz für Satz; „31. Januar“ und „z. B.“ trennen nicht.
        let sentences = parts.flatMap {
            $0.lowercased().replacingOccurrences(of: #"(?<=\p{L}{3})[.!?;]\s+|\n"#, with: "\u{1}", options: .regularExpression).components(separatedBy: "\u{1}")
        }
        func names(_ text: String) -> Bool { words.contains { text.contains($0) } }
        if sender == "employer" || (topic == "labour" && ["other", "court"].contains(sender)) {
            return sentences.contains { names($0) || (pair(ends, jobs, $0) && !has(onlyMentioned, $0)) } ? .job : nil
        }
        if sender == "landlord" || (topic == "tenancy" && ["other", "court"].contains(sender)) {
            return sentences.contains { !has(onlyMentioned, $0) && (names($0) || pair(ends, leases, $0) || pair(leaves, homes, $0)) } ? .home : nil
        }
        return nil
    }

    static func applies(to analysis: LetterAnalysis) -> Bool { kind(of: analysis) != nil }

    static func title(_ kind: Kind = .job) -> String { kind == .job ? T("termination.title") : T("termination.home.title") }

    static func text(country: String, kind: Kind = .job) -> String {
        switch (kind, country) {
        case (.job, "AT"): return T("termination.AT")
        case (.job, "CH"): return T("termination.CH")
        case (.job, _): return T("termination.DE")
        case (.home, "AT"): return T("termination.home.AT")
        case (.home, "CH"): return T("termination.home.CH")
        case (.home, _): return T("termination.home.DE")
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
            result.topic = kind == .job ? "labour" : "tenancy"
        } else if Remedy.find(for: self).map({ !$0.hasTemplate }) ?? false {
            result.level = "lawyer"
        }
        return result
    }
}
