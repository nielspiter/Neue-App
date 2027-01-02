import Foundation

/// Prüft eine Antwort auf dem iPhone, ohne Netz: nur bei Aufgaben, die Margino eindeutig selbst nachrechnen kann
/// („7 · 8 =“). Bei allem anderen gibt es kein Eingabefeld, damit nie eine richtige Antwort als falsch gilt.
/// Die Eingabe wird nicht gespeichert, nicht gesendet und ändert weder Punkte noch Note. Das eigene Ergebnis ersetzt nie eine
/// Antwort oder Lösung; bei einem Widerspruch wartet die Aufgabe auf einen Menschen.
enum AnswerCheck {
    /// Ergebnis der Aufgabe, wenn sie eine reine Rechnung mit „=“ am Ende ist, die richtige Antwort eine einzelne ganze Zahl oder
    /// Dezimalzahl ist und beides genau übereinstimmt. Sonst `nil` = kein Eingabefeld.
    static func expected(for task: TaskResult) -> Decimal? { expectedNumber(for: task)?.decimal }

    private static func expectedNumber(for task: TaskResult) -> Fraction? {
        let solution = task.correctAnswer
        guard task.question.trimmingCharacters(in: .whitespacesAndNewlines).hasSuffix("="), !isFraction(solution),
              let sum = SumTask(task.question, answer: ""), sum.hasOneReading, sum.fit(solution) == .exact else { return nil }
        let fitting = SumReader.numbers(solution).filter { SumTask.isExact($0, in: sum) }
        return fitting.count == 1 ? fitting[0] : nil
    }

    /// Passt das Urteil der KI nicht zu dem, was sich auf dem iPhone prüfen lässt? Dann entscheidet ein Mensch; still
    /// umgedreht wird nichts, auch die Abschrift kann falsch sein.
    static func doubt(about task: TaskResult) -> TaskResult.Doubt {
        let answer = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let solution = task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let isRight = task.verdict == .correct
        // Kein Zweifel am „falsch“ der KI, wenn eine bestimmte Form gefragt war und nur sie fehlt („Kürze 12/18“: 6/9).
        let missesForm = !isRight && RequiredForm.missing(in: task) != nil
        let isOtherWriting = isOtherWriting(answer, solution)
        // Ein ungekürzter Bruch darf „teilweise richtig“ sein.
        let isUnreduced = task.verdict == .partly && answer != solution && (isFraction(answer) || isFraction(solution))
        let sum = sum(for: task)
        // „6 : 1/2 = 3“ stimmt nur in der unüblichen Lesart: Das entscheidet ein Mensch.
        if let sum, sum.fitsOnlyOther(answer) || sum.fitsOnlyOther(solution) { return .unclear }
        if contradictsSolution(task) { return .computed }
        if missesForm { return .none }
        // Gerundet oder ein Beispiel von vielen: Zwei verschiedene Zahlen können richtig sein.
        var isFree = mayBeRounded(task) || QuantityTask.isClose(lastPart(answer), lastPart(solution), within: tolerance(task.question))
            || asksForExample(task.question) || isRoughly(task)
        if isRight && forgetsRemainder(task, sum) { return .differs }
        // „24:5“ ohne „=“ mit 4: gilt als Teilung, sobald die Lösung der ganze Teil ist.
        if isRight, let sum, sum.isWholePart(solution), same(answer, solution) { return .computed }
        if let sum = usable(sum, solution), let fit = sum.fit(answer) {
            if isRight && fit == .no { return .computed }
            if !isRight && fit == .exact && !isUnreduced { return isOtherWriting ? .sameValue : .computed }
            // „3/8 = 0,375“ geht genau auf, 0,38 ist dann nicht gemeint.
            if fit == .rounded { isFree = !namesPrecision(task.question) && (sum.fit(solution) != .exact || isFraction(solution)) }
        }
        // „Rechne mit Rest: 50 : 6 =“
        if isRight, sum == nil, let division = remainderTask(task), division.fit(answer) == .no { return .computed }
        // „2 m“ und „200 cm“, ohne dass eine Einheit verlangt ist.
        if task.verdict == .wrong && !same(answer, solution) && sameValue(answer, solution) { return .sameValue }
        // Auch ohne eigene Rechnung: Urteil, Antwort und Lösung der KI passen nicht zusammen.
        if !isRight && !answer.isEmpty && !isUnreduced && same(answer, solution) { return isOtherWriting ? .sameValue : .same }
        if isRight && !isFree && differs(answer, solution) { return .differs }
        return sum?.isUnclear == true && !answer.isEmpty ? .unclear : .none
    }

    /// Die Lösung der KI passt nicht zur eigenen Rechnung. Sie bleibt stehen, gilt aber nirgends als richtig.
    static func contradictsSolution(_ task: TaskResult) -> Bool {
        guard let sum = sum(for: task), !sum.needsAgreement else { return false }
        return sum.fit(task.correctAnswer) == .no
    }

    private static func sum(for task: TaskResult) -> SumTask? {
        SumTask.isClock(task.question, task.correctAnswer) ? nil : SumTask(task.question, answer: task.studentAnswer)
    }

    /// Die Lösung hat einen Rest, die Antwort ist nur eine Zahl („8“ statt „8 Rest 2“).
    private static func forgetsRemainder(_ task: TaskResult, _ sum: SumTask?) -> Bool {
        guard let rest = remainder(lastPart(task.correctAnswer)), rest.1 > 0 else { return false }
        // „8 R“: Der Rest fehlt.
        if SumReader.matches(lastPart(task.studentAnswer).lowercased(), "[0-9]+,? ?(?:rest|r|rem|remainder|reste|resto|reszta|reszty)[.:]?") { return true }
        guard !answers(in: task.studentAnswer).isEmpty else { return false }
        // „17 : 5 = 3,4“ und gerundet „80 : 9 = 8,89“ sind auch richtig, wenn kein Rest verlangt ist.
        return ![.exact, .rounded].contains(sum?.fit(task.studentAnswer))
    }

    /// Die Teilung aus „Rechne mit Rest: 50 : 6 =“.
    private static func remainderTask(_ task: TaskResult) -> SumTask? {
        guard let words = task.question.range(of: "^[^0-9]*\\b(?:mit rest|with (?:a )?remainders?|avec reste|con (?:il )?resto|com resto|met rest|z resztą)\\b[^0-9]*", options: [.regularExpression, .caseInsensitive])
        else { return nil }
        return SumTask(String(task.question[words.upperBound...]), answer: task.studentAnswer)
    }

    /// Gleicher Wert, auch als Bruch, Kommazahl, Prozent oder in einer anderen Einheit.
    static func sameValue(_ a: String, _ b: String) -> Bool {
        if same(a, b) { return true }
        let (a, b) = (lastPart(a).lowercased(), lastPart(b).lowercased())
        if a.hasSuffix("%") != b.hasSuffix("%") { return !percentValues(a).isDisjoint(with: percentValues(b)) }
        guard let x = QuantityTask.read(a), let y = QuantityTask.read(b) else { return false }
        return x == y
    }

    /// „50 %“ → 1/2, „0,5“ → 1/2
    private static func percentValues(_ text: String) -> Set<Fraction> {
        guard text.hasSuffix("%") else { return readings(of: text) }
        return Set(SumReader.numbers(String(text.dropLast())).compactMap { number in Fraction(1, 100).flatMap { Fraction.product(number, $0) } })
    }

    /// Sieht anders aus, obwohl der Wert gleich ist: „6/8“ und „3/4“, „3,4“ und „3 Rest 2“, „3 m“ und „300 cm“.
    private static func isOtherWriting(_ a: String, _ b: String) -> Bool {
        let (a, b) = (lastPart(a), lastPart(b))
        return a != b && (isFraction(a) || isFraction(b) || (remainder(a) == nil) != (remainder(b) == nil)
            || QuantityTask.unitName(a.lowercased()) != QuantityTask.unitName(b.lowercased()))
    }

    /// Eine der beiden Zahlen ist die gerundete andere („0,67“ und „2/3“, „67 %“ und „66,7 %“).
    static func isRounded(_ a: String, _ b: String) -> Bool {
        var (a, b) = (lastPart(a), lastPart(b))
        let isPercent = a.hasSuffix("%") && b.hasSuffix("%")
        if isPercent {
            a = a.dropLast().trimmingCharacters(in: .whitespaces)
            b = b.dropLast().trimmingCharacters(in: .whitespaces)
        }
        guard let x = SumReader.numbers(a).first, let y = SumReader.numbers(b).first, let apart = Fraction.sum(x, y.negative) else { return false }
        let halves = [a, b].compactMap { SumTask.half($0) ?? (isPercent && SumReader.matches($0, "[0-9]+") ? Fraction(1, 2) : nil) }
        // Beide mit gleich vielen Stellen („0,67“ und „0,68“) ist keine Rundung.
        guard let half = halves.max(), halves.count == 1 || halves[0] != halves[1] else { return false }
        return max(apart, apart.negative) <= half
    }

    /// „80 : 9 ≈ 9“ bei Lösung 8,9: Wie grob, ist nicht gesagt. Bis zu fünf Prozent Abstand keine Rückfrage.
    private static func isRoughly(_ task: TaskResult) -> Bool {
        guard task.question.contains("≈"), let a = answers(in: task.studentAnswer).first, let b = answers(in: task.correctAnswer).first,
              let apart = Fraction.sum(a, b.negative), let limit = Fraction(1, 20).flatMap({ Fraction.product($0, max(b, b.negative)) }) else { return false }
        return max(apart, apart.negative) <= limit
    }

    /// Ohne eigene Rechnung gilt nur Prozent oder Bruch gegen Kommazahl als gerundet, und nur ohne genannte Genauigkeit.
    private static func mayBeRounded(_ task: TaskResult) -> Bool {
        let (a, b) = (lastPart(task.studentAnswer), lastPart(task.correctAnswer))
        guard !namesPrecision(task.question), (a.hasSuffix("%") && b.hasSuffix("%")) || isFraction(a) != isFraction(b) else { return false }
        return isRounded(a, b)
    }

    private static func has(_ pattern: String, _ question: String) -> Bool {
        question.lowercased().range(of: pattern, options: .regularExpression) != nil
    }

    /// „auf zwei Stellen“, „auf Hundertstel“, „runde“.
    private static func namesPrecision(_ question: String) -> Bool {
        has("\\b(?:runde|runden|rundet|gerundet\\w*|aufrunden|abrunden|(?:nachkomma|dezimal|komma)?stellen?|\\w*(?:zehntel|hundertstel|tausendstel)"
            + "|round(?:ed|ing)?|decimal places?|d\\.?p|significant figures?|(?:nearest|to) (?:the )?(?:whole|tenths?|hundredths?|thousandths?)"
            + "|arrondi\\w*|décimales|chiffres? après|dixièmes?|centièmes?|redonde\\w*|decimales|décimas?|centésim[ao]s?|cifras?"
            + "|arrotond\\w*|decimali|cifre|decim[io]|centesim[io]|arredond\\w*|casas? decima\\w*|afrond\\w*|rond|decimalen|cijfers?|tienden?|honderdsten?"
            + "|zaokrągl\\w*|miejsc\\w*|części (?:dziesiąt\\w*|setn\\w*))\\b", question)
    }

    /// Gemessenes, Gezeichnetes und Geschätztes darf um 2,5 % abweichen, Kreise um 1 % (3,14 oder π). Sonst nichts.
    private static func tolerance(_ question: String) -> Fraction? {
        if has("\\bmiss nach\\b|(?:^|[.:!;),]|\\b(?:bitte|und|dann|please|and|then)) *(?:miss|messe|messt|zeichne|zeichnet|schätze|schätzt|measure|draw|estimate|mesure[rz]?|dessine[rz]?|trace[rz]?|estime[rz]?"
            + "|mide|dibuja|estima|misura|disegna|stima|mede|desenha|meet|teken|schat|zmierz|narysuj|oszacuj)\\b", question) { return Fraction(1, 40) }
        return has("\\b(?:kreis\\w*|circles?|circumference|cercles?|círculos?|circunferencia\\w*|circunferência\\w*|cerchi\\w*|circonferenz\\w*|cirkel\\w*|kół|koł[aoe]\\w*|okrę?ąg|okręg\\w*)\\b", question)
            ? Fraction(1, 100) : nil
    }

    /// „Nenne eine gerade Zahl“, „ein Beispiel“: Die Lösung der KI ist nur eine von vielen.
    private static func asksForExample(_ question: String) -> Bool {
        has("\\b(?:nenne|nennt|name|give|nomme|donne|nombra|di|escribe|nomina|indica|dai|noem|geef|podaj|wymień) (?:mir |me )?(?:(?:ein|eine|einen|an?|any|un|una|une|um|uma|een|jakąś|dowoln\\w+) )?(?:\\w+ )?"
            + "(?:gerade|ungerade|primzahl|beispiel|even|odd|prime|example|pair|impair|premier|exemple|par|impar|primo|ejemplo|pari|dispari|esempio|exemplo|oneven|priemgetal|voorbeeld|parzyst\\w+|nieparzyst\\w+|pierwsz\\w+|przykład|vielfaches|teiler|multiple|factor|diviseur|divisor|múltiplo|multiplo|divisore|veelvoud|deler|wielokrotność|dzielnik"
            + "|(?:zahl|number|nombre|número|numero|getal|liczbę),? (?:größer|kleiner|zwischen|greater|bigger|larger|less|smaller|between|plus|entre|mayor|menor|maggiore|minore|tra|maior|groter|kleiner|tussen|większą|mniejszą|między))\\b", question)
            && !has("\\b(?:nenne|nennt|name|give|nomme|donne|nombra|di|nomina|indica|dai|noem|geef) (?:die|der|das|the|le|la|les|el|il|o|de|het) ", question)
    }

    private static func usable(_ sum: SumTask?, _ solution: String) -> SumTask? {
        guard let sum, !sum.isUnclear else { return nil }
        if sum.needsAgreement, ![.exact, .rounded].contains(sum.fit(solution)) { return nil }
        return sum.narrowed(to: solution)
    }

    /// Ist diese Antwort richtig? Zuerst nach der eigenen Rechnung, sonst nach der Lösung der KI. `nil`: lässt sich nicht sagen
    /// (freie Antworten können auch in anderen Worten stimmen).
    static func judge(_ answer: String, for task: TaskResult) -> Bool? {
        let answer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        let solution = task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !answer.isEmpty else { return nil }
        var read = task
        read.studentAnswer = answer
        if RequiredForm.missing(in: read) != nil { return false }
        let sum = usable(sum(for: read), solution)
        if let sum, sum.fitsOnlyOther(answer) { return differs(answer, solution) ? false : nil }
        let fit = sum?.fit(answer)
        if fit == .exact { return true }
        if fit == .no { return false }
        if same(answer, solution) { return true }
        return differs(answer, solution) ? false : nil
    }

    /// Gleicher Text oder dieselbe Zahl („1,5“ und „1.5“, „2/4“ und „1/2“).
    static func same(_ a: String, _ b: String) -> Bool {
        a == b || !answers(in: a).isDisjoint(with: answers(in: b))
    }

    /// Verschiedene Zahlen, sonst gleich geschrieben: „48 cm“ und „345 cm“, „3 Rest 1“ und „3 R 2“. Verschiedene Wörter oder
    /// Einheiten („60 min“ und „1 h“) sagen nichts; dieselben Zahlen in anderer Reihenfolge auch nicht.
    static func differs(_ a: String, _ b: String) -> Bool {
        // „5 + 7 = 12“ und „7“: Die gesuchte Zahl steht mitten im Weg.
        if a.contains("=") != b.contains("=") {
            let (way, number) = a.contains("=") ? (a, readings(of: b)) : (b, readings(of: a))
            if number.isEmpty || skeleton(way).numbers.contains(where: { !number.isDisjoint(with: $0) }) { return false }
        }
        let (a, b) = (lastPart(a), lastPart(b))
        guard !a.isEmpty, !b.isEmpty, !same(a, b) else { return false }
        if !SumReader.numbers(a).isEmpty && !SumReader.numbers(b).isEmpty { return true }
        if let x = remainder(a), let y = remainder(b) { return x != y }
        if case .value(let x) = SumReader.outcome(a), case .value(let y) = SumReader.outcome(b) { return Set(x).isDisjoint(with: y) }
        let (x, y) = (skeleton(a), skeleton(b))
        guard x.words == y.words, x.numbers.count == y.numbers.count else { return false }
        var rest = y.numbers
        for number in x.numbers {
            guard let index = rest.firstIndex(where: { !Set($0).isDisjoint(with: number) }) else { return true }
            rest.remove(at: index)
        }
        return false
    }

    /// „345 cm“ → „#cm“ und 345.
    private static func skeleton(_ text: String) -> (words: String, numbers: [[Fraction]]) {
        var numbers: [[Fraction]] = []
        var words = ""
        var rest = Substring(SumReader.plain(text))
        while let range = rest.range(of: "[1-9][0-9]{0,2}( [0-9]{3})+(?![0-9])|[0-9]+([.,'’][0-9]+)*", options: .regularExpression) {
            words += rest[..<range.lowerBound] + "#"
            numbers.append(SumReader.numbers(String(rest[range])))
            rest = rest[range.upperBound...]
        }
        return ((words + rest).filter { !$0.isWhitespace }.lowercased(), numbers)
    }

    /// „3 Rest 2“, „3 R2“, „3 remainder 2“.
    static func remainder(_ text: String) -> (Int, Int)? {
        let text = SumReader.plain(text).lowercased()
        guard SumReader.matches(text, "[0-9]+,? ?(?:rest|r\\.?|rem\\.?|remainder|reste|resto|reszta|reszty)[: ]*[0-9]+") else { return nil }
        let numbers = text.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        return numbers.count == 2 ? (numbers[0], numbers[1]) : nil
    }

    /// Bei einem Weg mit „=“ („12 + 2 = 14“) der letzte Teil.
    static func lastPart(_ text: String) -> String {
        SumReader.plain(text.lastIndex(of: "=").map { String(text[text.index(after: $0)...]) } ?? text)
    }

    /// Zahl der Antwort; bei einem Weg mit „=“ die letzte.
    static func answers(in text: String) -> Set<Fraction> { readings(of: lastPart(text)) }

    static func isRight(_ input: String, for task: TaskResult) -> Bool {
        guard let expected = expectedNumber(for: task) else { return false }
        return readings(of: input).contains(expected)
    }

    /// Welche Zahlen eine Schreibweise meinen kann: „1.200“ ist je nach Land 1200 oder 1,2.
    static func readings(of text: String) -> Set<Fraction> { Set(SumReader.numbers(text)) }

    private static func isFraction(_ text: String) -> Bool { SumReader.plain(text).contains { "/⁄".contains($0) } }

    /// Ob für diese Zahl der Ziffernblock genügt.
    static func isPlainNumber(_ value: Decimal) -> Bool {
        value >= 0 && !NSDecimalNumber(decimal: value).stringValue.contains(".")
    }
}

/// „Was steht da?“: die beiden Lesarten einer unsicheren Stelle als zwei Flächen („124“ und „144“). Die Stelle kann die ganze
/// Antwort sein oder ein Teil davon („ligt“ im Satz, „1“ in „x = 1“).
enum ReadingChoice {
    static let maxLength = 12

    private struct Pair {
        /// So gelesen, wie es in der Antwort steht.
        let read: String
        let other: String
        let isWhole: Bool
    }

    /// Die beiden Lesarten aus dem Hinweis, auch wenn die KI schon die richtige gelesen hat; die kleinere zuerst, damit die
    /// Reihenfolge nichts verrät. Sonst `nil`: dann entscheidet man „richtig“ oder „falsch“.
    static func options(for task: TaskResult) -> [String]? {
        guard let pair = pair(for: task) else { return nil }
        if let a = AnswerCheck.readings(of: pair.read).min(), let b = AnswerCheck.readings(of: pair.other).min() {
            return a <= b ? [pair.read, pair.other] : [pair.other, pair.read]
        }
        return [pair.read, pair.other].sorted()
    }

    /// Nur die gelesene Lesart, ohne die andere: Steht die Lösung daneben, verrät schon die Auswahl, was richtig ist.
    /// Immer die ganze Antwort, auch wenn der Hinweis nur eine Ziffer darin meint.
    static func read(for task: TaskResult) -> String? {
        guard !task.unreadable, pair(for: task) != nil else { return nil }
        return task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func pair(for task: TaskResult) -> Pair? {
        let read = task.studentAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        let right = task.correctAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        // Schon gewählt: Dann bleibt nur noch „richtig“ oder „falsch“.
        guard !read.isEmpty, !task.readingNote.isEmpty, task.chosenReading.isEmpty else { return nil }
        let found = alternatives(in: task.readingNote)
        var pair: Pair?
        if let (_, other) = found.first(where: { same($0.0, read) }) {
            pair = Pair(read: read, other: other, isWhole: true)
        } else if !right.isEmpty, !same(read, right), mentions(read, in: task.readingNote), mentions(right, in: task.readingNote) {
            pair = Pair(read: read, other: right, isWhole: true)
        } else if let (part, other) = found.first(where: { found in
            guard !places(of: found.0, in: read).isEmpty else { return false }
            // Bei einer Ziffer in einer Zahl nur, wenn die andere nirgends steht („17“, „7 oder 1?“).
            return !isNumber(found.0) || !numbers(found.0, in: read).isEmpty || !read.contains(found.1)
        }) {
            pair = Pair(read: part, other: other, isWhole: false)
        }
        return pair.flatMap { $0.read.count <= maxLength && $0.other.count <= maxLength ? $0 : nil }
    }

    /// Die ganze Antwort mit der gewählten Lesart. `nil`: Es ist nicht sicher, welche Stelle gemeint ist.
    static func answer(with option: String, for task: TaskResult) -> String? {
        // Selbst eingetippt ist immer die ganze Antwort, nur eine Lesart aus dem Hinweis ersetzt ihren Teil.
        guard let pair = pair(for: task), !pair.isWhole, option == pair.read || option == pair.other else { return option }
        let read = task.studentAnswer
        guard let place = places(of: pair.read, in: read).first, places(of: pair.other, in: read).isEmpty else { return nil }
        if option == pair.read { return read }
        guard places(of: pair.read, in: read).count == 1 else { return nil }
        return read.replacingCharacters(in: place, with: option)
    }

    /// Richtig nach der eigenen Rechnung; kann Margino die Aufgabe nicht rechnen, nach der Lösung.
    static func isRight(_ option: String, for task: TaskResult) -> Bool {
        answer(with: option, for: task).flatMap { AnswerCheck.judge($0, for: task) } ?? false
    }

    /// Welche Antwort zur Entscheidung „richtig“ oder „falsch“ gehört: die gelesene oder, wenn nur sie passt, die andere Lesart
    /// aus dem Hinweis. Nie etwas, das niemand gelesen hat.
    static func answer(for task: TaskResult, correct: Bool) -> String {
        guard let options = options(for: task), AnswerCheck.judge(task.studentAnswer, for: task) != correct else { return task.studentAnswer }
        let whole = options.compactMap { answer(with: $0, for: task) }
        return whole.first { AnswerCheck.judge($0, for: task) == correct } ?? task.studentAnswer
    }

    /// Gleiche Schreibweise oder dieselbe Zahl („1,5“ und „1.5“).
    static func same(_ a: String, _ b: String) -> Bool {
        a == b || !AnswerCheck.readings(of: a).isDisjoint(with: AnswerCheck.readings(of: b))
    }

    private static func isNumber(_ text: String) -> Bool { !AnswerCheck.readings(of: text).isEmpty }

    /// Fundstellen als ganze Zahl oder ganzes Wort („1“ nicht in „1,5“, „go“ nicht in „good“).
    private static func places(of part: String, in text: String) -> [Range<String.Index>] {
        guard isNumber(part) else { return TextReview.wholeWords(part, in: text) }
        let whole = numbers(part, in: text)
        // „4 oder 8?“ bei „24 cm“: eine einzelne Ziffer, wenn sie nur einmal vorkommt.
        guard whole.isEmpty, part.count == 1 else { return whole }
        let digits = text.indices.filter { String(text[$0]) == part }
        return digits.count == 1 ? [digits[0]..<text.index(after: digits[0])] : []
    }

    private static func numbers(_ part: String, in text: String) -> [Range<String.Index>] {
        var result: [Range<String.Index>] = []
        var from = text.startIndex
        while let range = text.range(of: "[0-9]+([.,'’/][0-9]+)*", options: .regularExpression, range: from..<text.endIndex) {
            if text[range] == part { result.append(range) }
            from = range.upperBound
        }
        return result
    }

    private static func mentions(_ text: String, in note: String) -> Bool {
        guard isNumber(text) else { return note.contains(text) }
        return matches("(?<![0-9])-?[0-9]+([.,'’][0-9]+)*", in: note).contains { same($0[0], text) }
    }

    /// Beide Seiten von „124 oder 144?“, je einmal in beiden Richtungen.
    private static func alternatives(in note: String) -> [(String, String)] {
        var words = ["oder", "or", "ou", "oppure", "lub", "albo", "czy"]
        // Kurze Wörter nur in ihrer Sprache: „2 of 144“ heißt im Englischen etwas anderes.
        if ["es", "it"].contains(AppSprache.code) { words.append("o") }
        if AppSprache.code == "nl" { words.append("of") }
        return matches("(?i)(\\S+)\\s+(?:" + words.joined(separator: "|") + ")\\s+(\\S+)", in: note).flatMap { part -> [(String, String)] in
            let (a, b) = (bare(part[1]), bare(part[2]))
            guard !a.isEmpty, !b.isEmpty, !same(a, b), isNumber(a) == isNumber(b) else { return [] }
            return [(a, b), (b, a)]
        }
    }

    /// Ohne Anführungszeichen, Klammern und Satzzeichen am Rand.
    private static func bare(_ text: String) -> String {
        let quotes = CharacterSet(charactersIn: "„“”\"«»‚‘’'‹›()[]¿¡")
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
