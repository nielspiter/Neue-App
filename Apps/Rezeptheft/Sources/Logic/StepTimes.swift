import Foundation

/// Eine Zeitangabe in einem Kochschritt („18 Minuten“, „1 Std.“, „10–12 Min“).
struct StepTime: Equatable, Sendable {
    /// Dauer für den Timer in Sekunden. Bei einer Spanne der untere Wert (lieber zu früh nachsehen).
    var seconds: Int
    /// Die Stelle im Text, so wie sie dort steht.
    var text: String
}

/// Erkennt Zeitangaben in Schritten, grob in 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL). Reine Funktion, ohne Zustand.
enum StepTimes {
    private static let minuteWords = [
        "min", "mins", "minute", "minuten", "minutes", "minuto", "minutos", "minuti", "minuut", "minut", "minuty", "minutę"
    ]
    private static let hourWords = [
        "std", "stdn", "stunde", "stunden", "h", "hr", "hrs", "hour", "hours", "heure", "heures", "hora", "horas", "ora", "ore",
        "uur", "godz", "godzina", "godziny", "godzin", "godzinę"
    ]
    private static let secondWords = [
        "sek", "sekunde", "sekunden", "sec", "secs", "second", "seconds", "seconde", "secondes", "segundo", "segundos",
        "secondo", "secondi", "seconden", "sekund", "sekundy", "sekundę"
    ]

    /// Wörter zwischen zwei Zahlen einer Spanne („10 bis 12“, „10 to 12“, „10 à 12“, „10 a 12“, „10 tot 12“, „10 do 12“).
    private static let rangeWords = ["bis", "to", "à", "a", "tot", "do", "al", "-", "–", "—"]

    /// Wörter, die Stunden und Minuten verbinden („1 Std. und 30 Min.“, „1 hour and 30 minutes“).
    private static let joinWords: Set<String> = ["", "und", "and", "et", "y", "e", "en", "i", ","]

    private static let regex: NSRegularExpression? = {
        let units = (minuteWords + hourWords + secondWords).sorted { $0.count > $1.count }
            .map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        let number = #"(?:\d+(?:[.,]\d+)?\s?[½¼¾]?|[½¼¾])"#
        let ranges = rangeWords.sorted { $0.count > $1.count }
            .map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        let pattern = #"(?<![\p{L}\d])("# + number + #")(?:\s*(?:"# + ranges + #")\s*("# + number + #"))?\s*("# + units + #")\.?(?![\p{L}])"#
        return try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    /// Alle Zeitangaben im Text, in Lesereihenfolge. Stunden direkt gefolgt von Minuten werden zusammengefasst.
    static func find(in text: String) -> [StepTime] {
        guard let regex = regex else { return [] }
        let ns = text as NSString
        var found: [(range: NSRange, seconds: Int, unit: Int)] = []
        for match in regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length)) {
            guard match.numberOfRanges >= 4 else { continue }
            let first = value(ns.substring(with: match.range(at: 1)))
            let unitText = ns.substring(with: match.range(at: 3)).lowercased()
            let factor: Int
            if hourWords.contains(unitText) { factor = 3600 } else if secondWords.contains(unitText) { factor = 1 } else { factor = 60 }
            guard let amount = first, amount > 0 else { continue }
            let seconds = Int((amount * Double(factor)).rounded())
            guard seconds > 0, seconds <= 24 * 3600 else { continue }
            found.append((range: match.range, seconds: seconds, unit: factor))
        }
        var result: [StepTime] = []
        var index = 0
        while index < found.count {
            var range = found[index].range
            var seconds = found[index].seconds
            // „1 Std. 30 Min.“ → eine Angabe (90 Minuten).
            if index + 1 < found.count, found[index].unit == 3600, found[index + 1].unit == 60 {
                let gapStart = range.location + range.length
                let gapLength = found[index + 1].range.location - gapStart
                if gapLength >= 0, gapLength <= 6 {
                    let gap = ns.substring(with: NSRange(location: gapStart, length: gapLength))
                        .trimmingCharacters(in: .whitespaces).lowercased()
                    if joinWords.contains(gap) {
                        let next = found[index + 1]
                        seconds += next.seconds
                        range = NSRange(location: range.location, length: next.range.location + next.range.length - range.location)
                        index += 1
                    }
                }
            }
            var shown = ns.substring(with: range).trimmingCharacters(in: .whitespaces)
            // „18 Minuten.“: Nach einem ausgeschriebenen Wort ist der Punkt das Satzende, nach „Min.“ gehört er dazu.
            if shown.hasSuffix("."), shown.dropLast().reversed().prefix(while: \.isLetter).count > 4 { shown.removeLast() }
            result.append(StepTime(seconds: seconds, text: shown))
            index += 1
        }
        return result
    }

    /// „18“, „1,5“, „1.5“, „1½“, „½“ → Zahl.
    static func value(_ raw: String) -> Double? {
        let fractions: [Character: Double] = ["½": 0.5, "¼": 0.25, "¾": 0.75]
        var total = 0.0
        var digits = ""
        var sawAny = false
        for ch in raw {
            if let f = fractions[ch] {
                total += f
                sawAny = true
            } else if ch.isNumber || ch == "," || ch == "." {
                digits.append(ch == "," ? "." : ch)
            }
        }
        if !digits.isEmpty {
            guard let n = Double(digits) else { return nil }
            total += n
            sawAny = true
        }
        return sawAny ? total : nil
    }

    /// Dauer in Worten: „18 Minuten“, „1 Stunde, 30 Minuten“.
    static func spoken(_ seconds: Int) -> String {
        let style = Duration.UnitsFormatStyle(allowedUnits: [.hours, .minutes, .seconds], width: .wide)
        return Duration.seconds(seconds).formatted(style.locale(AppLanguage.locale))
    }

    /// Anzeige der Restzeit: „4:05“ bzw. „1:02:30“.
    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, sec) }
        return String(format: "%d:%02d", m, sec)
    }
}
