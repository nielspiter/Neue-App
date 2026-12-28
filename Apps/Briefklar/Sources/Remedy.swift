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
                                     "Kündigungsschutzklage", "Berufung", "Revision", "Nichtzulassungsbeschwerde", "Rechtsbeschwerde"]
    private static let otherWords = ["Vorlageantrag", "Rechtsvorschlag", "Rekurs"]

    /// Ganze Wörter, auch gebeugt. „Widerspruchsbescheid“ und „Klageschrift“ sind kein Rechtsmittel.
    private static func position(of word: String, in text: String) -> Int? {
        let stem = word.replacingOccurrences(of: "ruch", with: "r[uü]ch").replacingOccurrences(of: "schlag", with: "schl[aä]g")
            .replacingOccurrences(of: "antrag", with: "antr[aä]g")
        guard let range = text.range(of: "(?<!\\p{L})\(stem)(?:e|es|s|en|n)?(?!\\p{L})", options: [.regularExpression, .caseInsensitive]) else { return nil }
        return text.distance(from: text.startIndex, to: range.lowerBound)
    }

    /// Alle Rechtsmittel im Satz, in der Reihenfolge des Briefs.
    static func words(in quote: String) -> [String] {
        // Weiche Trennstellen und Zeilenenden aus dem Foto stören die Suche nicht.
        let text = quote.replacingOccurrences(of: "\u{00AD}", with: "")
            .replacingOccurrences(of: #"(\p{L})[-‐]\s+(\p{Ll})"#, with: "$1$2", options: .regularExpression)
        return (letterWords + courtWords + otherWords)
            .compactMap { word in position(of: word, in: text).map { (word: word, at: $0) } }
            .sorted { $0.at < $1.at }.map { $0.word }
    }

    static func find(in quote: String) -> Remedy? {
        let words = words(in: quote)
        guard let first = words.first else { return nil }
        let place = place(in: quote)
        guard words.count > 1 else {
            return Remedy(word: first, way: courtWords.contains(first) ? .court : otherWords.contains(first) ? .other : .letter, place: place)
        }
        // „Klage oder Berufung“ bleibt beim Gericht; gemischt entscheidet der Leser am Brief, nicht die App.
        let isCourt = words.allSatisfy(courtWords.contains)
        return Remedy(word: words.joined(separator: " / "), way: isCourt ? .court : .other, place: place)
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
        guard let told = find(in: deadline.action + ". " + deadline.description), !told.hasTemplate else { return nil }
        return told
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
        if !word.localizedCaseInsensitiveContains("klage") { return T("remedy.help.appeal") }
        switch country {
        case "AT": return T("remedy.help.AT")
        case "CH": return T("remedy.help.CH")
        default: return T("remedy.help.DE")
        }
    }
}

/// Kündigung durch den Arbeitgeber: Die Frist dafür steht oft nicht im Brief, sondern im Gesetz.
/// DE: 3 Wochen ab Zugang (§ 4 KSchG). AT: Anfechtung meist in ein bis zwei Wochen (§ 105 ArbVG).
/// CH: Einsprache bis zum Ende der Kündigungsfrist, Klage in 180 Tagen danach (Art. 336b OR).
/// Bewusst kein gerechnetes Datum: Ob und ab wann die Frist läuft, hängt vom Einzelfall ab.
enum Termination {
    private static let words = ["kündig", "kuendig", "entlass", "terminat", "dismiss", "licenci", "despid", "despedi", "licenzia",
                                "ontslag", "ontslaan", "wypowiedz", "zwolnie"]

    static func applies(to analysis: LetterAnalysis) -> Bool {
        guard analysis.sender.kind == "employer" || (analysis.help.topic == "labour" && analysis.sender.kind == "other") else { return false }
        let text = ([analysis.subject, analysis.inOneSentence, analysis.summary, analysis.deadline.quote] + analysis.keyPoints)
            .joined(separator: " ").lowercased()
        return words.contains { text.contains($0) }
    }

    static func text(country: String) -> String {
        switch country {
        case "AT": return T("termination.AT")
        case "CH": return T("termination.CH")
        default: return T("termination.DE")
        }
    }
}

extension LetterAnalysis {
    /// Beratung, die zum Brief passt: Muss man vor Gericht oder ist gekündigt, steht sie immer da.
    var neededHelp: HelpAdvice {
        var result = help
        if Termination.applies(to: self) {
            result.level = "lawyer"
            result.topic = "labour"
        } else if Remedy.find(for: self).map({ !$0.hasTemplate }) ?? false {
            result.level = "lawyer"
        }
        return result
    }
}
