import Foundation

/// Prüft eine Antwort auf dem iPhone, ohne Netz: nur bei Aufgaben, die Margino eindeutig selbst nachrechnen kann
/// („7 · 8 =“). Bei allem anderen gibt es kein Eingabefeld, damit nie eine richtige Antwort als falsch gilt.
/// Die Eingabe wird nicht gespeichert, nicht gesendet und ändert weder Punkte noch Note.
enum AnswerCheck {
    /// Ergebnis der Aufgabe, wenn sie eine reine Rechnung mit „=“ am Ende ist, die richtige Antwort eine einzelne Zahl ist
    /// und beides übereinstimmt. Sonst `nil` = kein Eingabefeld.
    static func expected(for task: TaskResult) -> Decimal? {
        guard let result = result(of: task.question) else { return nil }
        return readings(of: task.correctAnswer).contains(result) ? result : nil
    }

    /// Eigenes Ergebnis einer reinen Rechnung mit „=“ am Ende, unabhängig von der Lösung der KI; sonst `nil`.
    static func result(of question: String) -> Decimal? {
        let question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard question.hasSuffix("=") else { return nil }
        return value(of: String(question.dropLast()))
    }

    /// Passt das Urteil der KI nicht zu dem, was sich auf dem iPhone prüfen lässt? Dann entscheidet ein Mensch; still
    /// umgedreht wird nichts, auch die Abschrift kann falsch sein.
    static func doubt(about task: TaskResult) -> TaskResult.Doubt {
        let read = answers(in: task.studentAnswer)
        let solution = readings(of: task.correctAnswer)
        let isRight = task.verdict == .correct
        if let own = result(of: PracticeSheet.normalized(task.question)) {
            if !solution.isEmpty && !solution.contains(own) { return .computed }
            if !read.isEmpty && read.contains(own) != isRight { return .computed }
        }
        // Auch ohne eigene Rechnung: Antwort und Lösung sind gleich, das Urteil heißt trotzdem nicht „richtig“.
        let answer = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let same = answer == task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines) || !read.isDisjoint(with: solution)
        return !isRight && !answer.isEmpty && same ? .same : .none
    }

    /// Zahl der Antwort; bei einem Weg mit „=“ („12 + 2 = 14“) die letzte.
    static func answers(in text: String) -> Set<Decimal> {
        guard let last = text.lastIndex(of: "=") else { return readings(of: text) }
        return readings(of: String(text[text.index(after: last)...]))
    }

    /// Eigenes Ergebnis als Text, mit dem Komma oder Punkt der Aufgabe (sonst wie in der Sprache der App).
    static func text(_ value: Decimal, like question: String) -> String {
        let plain = NSDecimalNumber(decimal: value).stringValue
        let comma = question.contains(",") || (!question.contains(".") && AppSprache.locale.decimalSeparator == ",")
        return comma ? plain.replacingOccurrences(of: ".", with: ",") : plain
    }

    static func isRight(_ input: String, for task: TaskResult) -> Bool {
        guard let expected = expected(for: task) else { return false }
        return readings(of: input).contains(expected)
    }

    /// Welche Zahlen eine Schreibweise meinen kann: „1.200“ ist je nach Land 1200 oder 1,2.
    static func readings(of text: String) -> Set<Decimal> {
        let cleaned = clean(text)
        guard !cleaned.isEmpty else { return [] }
        var result = Set<Decimal>()
        // „.5“ und „,5“ gelten wie „0,5“ (in englischen Schulen üblich).
        if cleaned.range(of: "^-?([0-9]+([.,][0-9]+)?|[.,][0-9]+)$", options: .regularExpression) != nil,
           let number = decimal(cleaned.replacingOccurrences(of: ",", with: ".")) {
            result.insert(number)
        }
        if cleaned.range(of: "^-?[0-9]{1,3}([.,'’][0-9]{3})+$", options: .regularExpression) != nil,
           let number = decimal(cleaned.filter { $0.isNumber || $0 == "-" }) {
            result.insert(number)
        }
        return result
    }

    /// Wert einer Rechnung aus Zahlen und + − · : (Punkt vor Strich, von links). `nil`, sobald etwas anderes vorkommt
    /// oder eine Teilung nicht aufgeht.
    static func value(of expression: String) -> Decimal? {
        guard let tokens = tokens(expression), tokens.numbers.count >= 2 else { return nil }
        var sums: [Decimal] = [tokens.numbers[0]]
        for (index, sign) in tokens.signs.enumerated() {
            let next = tokens.numbers[index + 1]
            switch sign {
            case "+": sums.append(next)
            case "-": sums.append(-next)
            case "*": sums[sums.count - 1] *= next
            default:
                guard next != 0 else { return nil }
                let part = sums[sums.count - 1] / next
                guard part * next == sums[sums.count - 1] else { return nil }
                sums[sums.count - 1] = part
            }
        }
        return sums.reduce(0, +)
    }

    /// Ob für diese Zahl der Ziffernblock genügt.
    static func isPlainNumber(_ value: Decimal) -> Bool {
        value >= 0 && !NSDecimalNumber(decimal: value).stringValue.contains(".")
    }

    private static func tokens(_ expression: String) -> (numbers: [Decimal], signs: [Character])? {
        var numbers: [Decimal] = []
        var signs: [Character] = []
        var digits = ""
        for character in clean(expression) + "\n" {
            if character.isASCII && character.isNumber || character == "." || character == "," {
                digits.append(character)
                continue
            }
            // Mehrdeutige Zahlen („1.200“) rechnen wir nicht nach.
            let found = readings(of: digits)
            guard found.count == 1, let number = found.first else { return nil }
            numbers.append(number)
            digits = ""
            if character == "\n" { break }
            guard let sign = sign(character) else { return nil }
            signs.append(sign)
        }
        return numbers.count == signs.count + 1 ? (numbers, signs) : nil
    }

    private static func sign(_ character: Character) -> Character? {
        switch character {
        case "+": return "+"
        case "-": return "-"
        case "·", "×", "*", "x", "∙", "⋅": return "*"
        case ":", "÷", "/": return ":"
        default: return nil
        }
    }

    /// Leerzeichen weg, lange Striche als Minus.
    private static func clean(_ text: String) -> String {
        String(text.filter { !$0.isWhitespace }).replacingOccurrences(of: "−", with: "-").replacingOccurrences(of: "–", with: "-")
    }

    private static func decimal(_ text: String) -> Decimal? {
        let full = text.hasPrefix(".") ? "0" + text : text.hasPrefix("-.") ? "-0" + text.dropFirst() : text
        return Decimal(string: full, locale: Locale(identifier: "en_US_POSIX"))
    }
}

/// „Was steht da?“: die beiden Lesarten einer unsicheren Stelle als zwei Flächen („124“ und „144“).
enum ReadingChoice {
    static let maxLength = 12

    /// Die beiden Lesarten aus dem Hinweis, auch wenn die KI schon die richtige gelesen hat; die kleinere zuerst, damit die
    /// Reihenfolge nichts verrät. Sonst `nil`: dann entscheidet man „richtig“ oder „falsch“.
    static func options(for task: TaskResult) -> [String]? {
        let read = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let right = task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !read.isEmpty, !task.readingNote.isEmpty else { return nil }
        let other: String
        if let found = alternative(to: read, in: task.readingNote) {
            other = found
        } else if !right.isEmpty, !same(read, right), mentions(read, in: task.readingNote), mentions(right, in: task.readingNote) {
            other = right
        } else {
            return nil
        }
        guard read.count <= maxLength, other.count <= maxLength else { return nil }
        if let a = AnswerCheck.readings(of: read).min(), let b = AnswerCheck.readings(of: other).min() {
            return a <= b ? [read, other] : [other, read]
        }
        return [read, other].sorted()
    }

    /// Richtig nach der eigenen Rechnung; kann Margino die Aufgabe nicht rechnen, nach der Lösung.
    static func isRight(_ option: String, for task: TaskResult) -> Bool {
        if let own = AnswerCheck.result(of: PracticeSheet.normalized(task.question)) {
            let numbers = AnswerCheck.answers(in: option)
            if !numbers.isEmpty { return numbers.contains(own) }
        }
        return same(option.trimmingCharacters(in: .whitespacesAndNewlines),
                    task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// Welche Antwort zur Entscheidung „richtig“ oder „falsch“ gehört, damit Text und Zeichen nie auseinanderlaufen.
    /// „?“: Die gelesene Zahl wäre richtig, auf dem Blatt steht aber etwas anderes, das niemand genannt hat.
    static func answer(for task: TaskResult, correct: Bool) -> String {
        if let options = options(for: task) {
            if isRight(task.studentAnswer, for: task) == correct { return task.studentAnswer }
            if let fitting = options.first(where: { isRight($0, for: task) == correct }) { return fitting }
        }
        guard let own = AnswerCheck.result(of: PracticeSheet.normalized(task.question)) else { return task.studentAnswer }
        let read = AnswerCheck.answers(in: task.studentAnswer)
        if correct {
            let isEmpty = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            return isEmpty || (!read.isEmpty && !read.contains(own)) ? AnswerCheck.text(own, like: task.question) : task.studentAnswer
        }
        return read.contains(own) ? "?" : task.studentAnswer
    }

    /// Gleiche Schreibweise oder dieselbe Zahl („1,5“ und „1.5“).
    static func same(_ a: String, _ b: String) -> Bool {
        a == b || !AnswerCheck.readings(of: a).isDisjoint(with: AnswerCheck.readings(of: b))
    }

    private static func isNumber(_ text: String) -> Bool { !AnswerCheck.readings(of: text).isEmpty }

    private static func mentions(_ text: String, in note: String) -> Bool {
        guard isNumber(text) else { return note.contains(text) }
        return matches("(?<![0-9])-?[0-9]+([.,'’][0-9]+)*", in: note).contains { same($0[0], text) }
    }

    /// Die andere Seite von „124 oder 144?“, wenn eine Seite genau so gelesen wurde.
    private static func alternative(to read: String, in note: String) -> String? {
        var words = ["oder", "or", "ou", "oppure", "lub", "albo", "czy"]
        // Kurze Wörter nur in ihrer Sprache: „2 of 144“ heißt im Englischen etwas anderes.
        if ["es", "it"].contains(AppSprache.code) { words.append("o") }
        if AppSprache.code == "nl" { words.append("of") }
        for part in matches("(?i)(\\S+)\\s+(?:" + words.joined(separator: "|") + ")\\s+(\\S+)", in: note) {
            let (a, b) = (bare(part[1]), bare(part[2]))
            guard !a.isEmpty, !b.isEmpty, !same(a, b), isNumber(a) == isNumber(b) else { continue }
            if same(a, read) { return b }
            if same(b, read) { return a }
        }
        return nil
    }

    /// Ohne Anführungszeichen, Klammern und Satzzeichen am Rand.
    private static func bare(_ text: String) -> String {
        let quotes = CharacterSet(charactersIn: "„“”\"«»‚‘’'‹›()[]")
        let marks = quotes.union(CharacterSet(charactersIn: "?!.,;:"))
        var scalars = Array(text.unicodeScalars)
        while let first = scalars.first, quotes.contains(first) { scalars.removeFirst() }
        while let last = scalars.last, marks.contains(last) { scalars.removeLast() }
        return String(String.UnicodeScalarView(scalars))
    }

    /// Treffer samt Gruppen; fehlende Gruppen sind leer.
    private static func matches(_ pattern: String, in text: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map { match in
            (0..<match.numberOfRanges).map { Range(match.range(at: $0), in: text).map { String(text[$0]) } ?? "" }
        }
    }
}
