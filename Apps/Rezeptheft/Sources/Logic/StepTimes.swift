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
        "min", "mins", "minute", "minuten", "minutes", "minuto", "minutos", "minuti", "minuut", "minut", "minuty", "minutę", "minuta", "minutka", "minutek"
    ]
    private static let hourWords = [
        "std", "stdn", "stunde", "stunden", "h", "hr", "hrs", "hour", "hours", "heure", "heures", "hora", "horas", "ora", "ore",
        "uur", "uren", "uurtje", "godz", "godzina", "godziny", "godzin", "godzinę"
    ]
    private static let secondWords = [
        "sek", "sekunde", "sekunden", "sec", "secs", "second", "seconds", "seconde", "secondes", "segundo", "segundos",
        "secondo", "secondi", "seconden", "sekund", "sekundy", "sekundę"
    ]

    /// Wörter, die Stunden und Minuten verbinden („1 Std. und 30 Min.“, „1 hour and 30 minutes“).
    private static let joinWords: Set<String> = ["", "und", "and", "et", "y", "e", "en", "i", ",", "&"]

    /// Eigene Wörter für eine Dauer, mit oder ohne Zahl davor („Viertelstunde“, „mezz’ora“, „een kwartier“).
    private static let compounds: [String: Double] = [
        "viertelstunde": 900, "dreiviertelstunde": 2700, "halbstunde": 1800, "mezzora": 1800, "mezz'ora": 1800, "mezz’ora": 1800, "halfuur": 1800,
        "kwartier": 900, "kwadrans": 900, "kwadranse": 900
    ]

    private static let everyWords: Set<String> = ["co", "każdą", "cada", "ogni"]

    private static let units: [String: Int] = {
        var map: [String: Int] = [:]
        for word in minuteWords { map[word] = 60 }
        for word in hourWords { map[word] = 3600 }
        for word in secondWords { map[word] = 1 }
        return map
    }()

    /// Längste Dauer für einen Timer (drei Tage, z. B. Sauerteig oder Beize).
    static let longest = 72 * 3600

    private typealias Hit = (start: Int, end: Int, seconds: Double, unit: Int)

    /// Alle Zeitangaben im Text, in Lesereihenfolge. Stunden direkt gefolgt von Minuten werden zusammengefasst.
    /// Die Zahlen liest `NumberReader`; was nicht sicher zu lesen ist, wird kein Timer.
    static func find(in text: String) -> [StepTime] {
        let original = Array(text)
        let plain = NumberReader.normalized(text)
        let chars = Array(plain)
        guard chars.count == original.count else { return [] }
        var found: [Hit] = []
        var index = 0
        while index < chars.count {
            let previous = index > 0 ? chars[index - 1] : " "
            let blocked = previous.isLetter || previous.isNumber || previous == "/" || NumberReader.fractions[previous] != nil
                || ((previous == "," || previous == "." || previous == ":") && index > 1 && chars[index - 2].isNumber)
            guard !blocked, chars[index].isLetter || NumberReader.isNumeric(chars[index]) else { index += 1; continue }
            let rest = plain[plain.index(plain.startIndex, offsetBy: index)...]
            // „co godzinę“, „jede Stunde“ sagen, wie oft, nicht wie lange.
            let before = String(chars[..<index]).split(separator: " ").last.map { $0.lowercased() } ?? ""
            if !everyWords.contains(before), let hit = duration(rest, at: index, total: chars.count) {
                found.append(hit)
                index = hit.end
            } else if NumberReader.isNumeric(chars[index]), let (amount, after) = NumberReader.amount(rest, words: false), !amount.sure {
                index = max(index + 1, chars.count - after.count)
            } else {
                index += 1
            }
        }
        var result: [StepTime] = []
        var item = 0
        while item < found.count {
            var hit = found[item]
            // „1 Std. 30 Min.“ → eine Angabe (90 Minuten), ebenso „3 Minuten 30 Sekunden“.
            if item + 1 < found.count, hit.unit > 1, found[item + 1].unit == hit.unit / 60, found[item + 1].seconds < Double(hit.unit),
               found[item + 1].start - hit.end <= 6 {
                let gap = String(chars[hit.end..<found[item + 1].start]).trimmingCharacters(in: .whitespaces).lowercased()
                if joinWords.contains(gap) {
                    hit.seconds += found[item + 1].seconds
                    hit.end = found[item + 1].end
                    item += 1
                }
            }
            item += 1
            let seconds = Int(hit.seconds.rounded())
            guard seconds > 0, seconds <= longest else { continue }
            var shown = String(original[hit.start..<hit.end]).trimmingCharacters(in: .whitespaces)
            // „18 Minuten.“: Nach einem ausgeschriebenen Wort ist der Punkt das Satzende, nach „Min.“ gehört er dazu.
            if shown.hasSuffix("."), shown.dropLast().reversed().prefix(while: \.isLetter).count > 4 { shown.removeLast() }
            result.append(StepTime(seconds: seconds, text: shown))
        }
        return result
    }

    /// Eine Dauer am Anfang: Zahl oder Zahlwort mit Einheit, „1:30 Std.“, „1h30“, „Viertelstunde“.
    private static func duration(_ s: Substring, at start: Int, total: Int) -> Hit? {
        func hit(_ seconds: Double, _ rest: Substring, _ unit: Int) -> Hit { (start, total - rest.count, seconds, unit) }
        if let compound = compound(s) { return hit(compound.seconds, compound.rest, 60) }
        if let clock = clockTime(s) { return hit(clock.seconds, clock.rest, clock.unit) }
        if let bare = bareHour(s) { return hit(bare.seconds, bare.rest, 3600) }
        if let prime = primeMinutes(s) { return hit(prime.seconds, prime.rest, 60) }
        // „8/10 minuti“ sind acht bis zehn, „2/3 min“ zwei bis drei; vor Stunden bleiben ½, ⅔ und ¾ Brüche.
        if let range = NumberReader.slashRange(s), let unit = readUnit(range.rest) {
            let isFraction = NumberReader.amount(s, words: false)?.amount.sure ?? false
            if !isFraction || (unit.factor < 3600 && !(range.lower == 1 && [2, 4].contains(range.upper))) {
                return hit(range.lower * Double(unit.factor), unit.rest, unit.factor)
            }
        }
        guard let (read, first) = NumberReader.amount(s), read.sure else { return nil }
        let isWord = !(s.first.map(NumberReader.isNumeric) ?? false)
        // „eine knappe Stunde“, „eine gute halbe Stunde“, „une bonne heure“
        var after = first
        var amount = read
        if isWord, amount.lower == nil, amount.value == 1, let note = NumberReader.word(first), roughWords.contains(note.text) {
            after = note.rest
            if let half = NumberReader.single(after), half.value < 1 { (amount.value, after) = (half.value, half.rest) }
        }
        // „drei Viertelstunden“, „een kwartier“
        if let compound = compound(after) { return hit((amount.lower ?? amount.value) * compound.seconds, compound.rest, 60) }
        var rest = after
        var unit = readUnit(rest)
        if unit == nil, amount.value < 1 {
            // „un quart d’heure“, „a quarter of an hour“, „un cuarto de hora“
            for link in ["d'", "d’", "de ", "di ", "of an ", "of a "] where rest.drop(while: { $0 == " " }).lowercased().hasPrefix(link) {
                let next = rest.drop(while: { $0 == " " }).dropFirst(link.count)
                unit = readUnit(next)
                if unit != nil { rest = next }
                break
            }
        }
        guard let unit else { return nil }
        // „a second bowl“, „une seconde fois“
        if isWord, unit.factor == 1, amount.value <= 1 { return nil }
        var seconds = (amount.lower ?? amount.value) * Double(unit.factor)
        rest = unit.rest
        if unit.factor == 3600, amount.lower == nil {
            if let half = NumberReader.andHalf(rest) {
                // „1 heure et demie“, „una hora y media“
                return hit(seconds + half.value * 3600, half.rest, 3600)
            }
            // „une heure un quart“, „une heure trois quarts“
            if let part = NumberReader.threeQuarters(rest) ?? quarterAfterHour(rest) { return hit(seconds + part.value * 3600, part.rest, 3600) }
            // „1h30“, „1 h 30“, „1 Stunde 30“
            let next = rest.drop(while: { $0 == " " })
            let digits = next.prefix(while: NumberReader.isDigit)
            if digits.count == 2, let minutes = Double(digits), minutes < 60 {
                let tail = next.dropFirst(2)
                let follows = tail.drop(while: { $0 == " " })
                let isOther = tail.first.map { $0.isLetter || $0.isNumber || ",.–-/:".contains($0) && tail.dropFirst().first?.isNumber == true } ?? false
                // „1 Stunde 30 Kekse“: Nach einem ausgeschriebenen Wort nur am Ende oder vor einem Bindewort.
                let closes = ["h", "hr"].contains(unit.word) || follows.first.map { !$0.isLetter } ?? true
                    || NumberReader.word(follows).map { afterMinutes.contains($0.text) } ?? false
                if closes, !isOther, !(follows.first.map { "°%".contains($0) } ?? false), readUnit(tail) == nil {
                    seconds += minutes * 60
                    return hit(seconds, tail, 3600)
                }
            }
        }
        return hit(seconds, rest, unit.factor)
    }

    /// „knappe“, „gute“ … zwischen „eine“ und „Stunde“.
    private static let roughWords: Set<String> = [
        "knappe", "knappen", "gute", "guten", "ganze", "volle", "weitere", "good", "full", "whole", "bonne", "petite", "buona", "buen", "buena", "boa", "goed", "goede", "dobrą", "dobra"
    ]
    private static let afterMinutes: Set<String> = [
        "bei", "backen", "kochen", "garen", "ruhen", "im", "in", "at", "à", "au", "a", "de", "en", "al", "nel", "no", "na", "w", "op", "lang", "und", "and", "et", "y", "e", "i"
    ]

    /// „une heure un quart“ (ohne „et“). „une heure quarante“ bleibt eine Stunde.
    private static func quarterAfterHour(_ s: Substring) -> (value: Double, rest: Substring)? {
        guard let one = NumberReader.word(s), one.text == "un", let part = NumberReader.word(one.rest), ["quart", "quarto", "cuarto"].contains(part.text) else { return nil }
        return (0.25, part.rest)
    }

    /// Eine Stunde ohne Zahl: „hora y media“, „ora e mezza“ und das polnische „przez godzinę“.
    private static func bareHour(_ s: Substring) -> (seconds: Double, rest: Substring)? {
        guard let hour = NumberReader.word(s), units[hour.text] == 3600, hour.text.count > 2 else { return nil }
        if let more = NumberReader.andHalf(hour.rest) { return (3600 + more.value * 3600, more.rest) }
        return hour.text == "godzinę" ? (3600, hour.rest) : nil
    }

    /// „20'“ sind zwanzig Minuten, „20''“ und „20'er“ nicht.
    private static func primeMinutes(_ s: Substring) -> (seconds: Double, rest: Substring)? {
        let head = s.prefix(while: NumberReader.isDigit)
        guard (1...3).contains(head.count), let value = Double(head), value > 0, value <= 240 else { return nil }
        let mark = s.dropFirst(head.count)
        guard let sign = mark.first, "'’′".contains(sign) else { return nil }
        let rest = mark.dropFirst()
        if let next = rest.first, next.isLetter || next.isNumber || "'’′\"”x×".contains(next) { return nil }
        return (value * 60, rest)
    }

    /// Steht hier eine Einheit für Minuten oder Stunden? („60 Min.“, nicht „10-Minuten-Reis“)
    static func startsWithUnit(_ s: Substring) -> Bool {
        guard s.drop(while: { $0 == " " }).first != "-", let unit = readUnit(s), unit.factor > 1 else { return false }
        return unit.rest.first != "-"
    }

    private static func compound(_ s: Substring) -> (seconds: Double, rest: Substring)? {
        let t = s.drop(while: { $0 == " " })
        let word = t.prefix(while: { $0.isLetter || "'’".contains($0) })
        var token = word.lowercased()
        if token.hasSuffix("stunden") { token.removeLast() }
        guard let seconds = compounds[token] else { return nil }
        return (seconds, t.dropFirst(word.count))
    }

    /// „1:30 Stunden“, „0:45 h“, „12:30 Min.“. Ohne Einheit ist es eine Uhrzeit.
    private static func clockTime(_ s: Substring) -> (seconds: Double, rest: Substring, unit: Int)? {
        let head = s.prefix(while: NumberReader.isDigit)
        guard (1...2).contains(head.count), s.dropFirst(head.count).first == ":" else { return nil }
        let tail = s.dropFirst(head.count + 1).prefix(while: NumberReader.isDigit)
        guard tail.count == 2, let large = Double(head), let small = Double(tail), small < 60,
              let unit = readUnit(s.dropFirst(head.count + 3)), unit.factor > 1 else { return nil }
        // „14:30 Uhr“ hat keine dieser Einheiten; „um 12:30 h“ ist eine Uhrzeit.
        if unit.word == "h" || unit.word == "uur", large > 9 { return nil }
        return ((large * 60 + small) * Double(unit.factor / 60), unit.rest, unit.factor)
    }

    /// Einheit am Anfang; `rest` beginnt hinter dem Wort und seinem Punkt („Min.“).
    private static func readUnit(_ s: Substring) -> (factor: Int, word: String, rest: Substring)? {
        let t = s.drop(while: { $0 == " " || $0 == "-" })
        let word = t.prefix(while: \.isLetter)
        guard let factor = units[word.lowercased()] else { return nil }
        var rest = t.dropFirst(word.count)
        if rest.first == "." { rest = rest.dropFirst() }
        return (factor, word.lowercased(), rest)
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
