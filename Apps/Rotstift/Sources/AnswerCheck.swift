import Foundation

/// Prüft eine Antwort auf dem iPhone, ohne Netz: nur bei Aufgaben, die Margino eindeutig selbst nachrechnen kann
/// („7 · 8 =“). Bei allem anderen gibt es kein Eingabefeld, damit nie eine richtige Antwort als falsch gilt.
/// Die Eingabe wird nicht gespeichert, nicht gesendet und ändert weder Punkte noch Note.
enum AnswerCheck {
    /// Ergebnis der Aufgabe, wenn sie eine reine Rechnung mit „=“ am Ende ist, die richtige Antwort eine einzelne Zahl ist
    /// und beides übereinstimmt. Sonst `nil` = kein Eingabefeld.
    static func expected(for task: TaskResult) -> Decimal? {
        let question = task.question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard question.hasSuffix("="), let result = value(of: String(question.dropLast())) else { return nil }
        return readings(of: task.correctAnswer).contains(result) ? result : nil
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
        if cleaned.range(of: "^-?[0-9]+([.,][0-9]+)?$", options: .regularExpression) != nil,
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
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))
    }
}

/// „Was steht da?“: die beiden Lesarten einer unsicheren Stelle als zwei Flächen („124“ und „144“).
enum ReadingChoice {
    static let maxLength = 12

    /// Gelesene und richtige Antwort, wenn beide kurz sind und beide im Hinweis stehen; die kleinere zuerst, damit die
    /// Reihenfolge nichts verrät. Sonst `nil`: dann entscheidet man „richtig“ oder „falsch“.
    static func options(for task: TaskResult) -> [String]? {
        let read = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let right = task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !read.isEmpty, !right.isEmpty, read != right,
              read.count <= maxLength, right.count <= maxLength,
              task.readingNote.contains(read), task.readingNote.contains(right) else { return nil }
        if let a = AnswerCheck.readings(of: read).first, let b = AnswerCheck.readings(of: right).first {
            return a <= b ? [read, right] : [right, read]
        }
        return [read, right].sorted()
    }

    static func isRight(_ option: String, for task: TaskResult) -> Bool {
        option == task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
