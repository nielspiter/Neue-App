import Foundation

/// Welche Schreibweise eine Aufgabe ausdrücklich verlangt („kürze“, „als Dezimalzahl“, „in cm“). Dann genügt derselbe Wert nicht.
enum RequiredForm: Equatable {
    case reduced, decimal, mixed, improper, fraction, percent
    case unit(String)

    /// „Der Wert stimmt, gefragt war gekürzt.“
    var note: String {
        switch self {
        case .reduced: return T("form.reduced")
        case .decimal: return T("form.decimal")
        case .mixed: return T("form.mixed")
        case .improper: return T("form.improper")
        case .fraction: return T("form.fraction")
        case .percent: return T("form.percent")
        case .unit(let name): return T("form.unit", name)
        }
    }

    /// „als“, „in eine“, „as a“, „sous forme de“ … mit höchstens zwei Wörtern davor, damit „die Dezimalzahl als Bruch“ den Bruch meint.
    private static let into = "(?:als|in|as|to|into|en|sous forme|como|em|a|come|naar|jako|na|w postaci) (?:(?:ein|eine|einen|einem|einer|an?|the|un|una|une|um|uma|de|d'un|een|nombre|número|numero|liczbę) ){0,2}(?:d')?"

    /// Alle verlangten Formen in den acht Sprachen der App.
    static func all(in question: String) -> [RequiredForm] {
        let text = question.lowercased().replacingOccurrences(of: "’", with: "'")
        func has(_ pattern: String) -> Bool { text.range(of: pattern, options: .regularExpression) != nil }
        var found: [RequiredForm] = []
        if has("\\b(?:kürze|kürzen|kürzt|gekürzt\\w*|vereinfach\\w*|simplif\\w+|simplest|lowest terms|reduce|irréductible|irreducible|irreductible|irredutível|semplific\\w+|minimi termini|vereenvoudig\\w*|skróć|skróci\\w*|nieskracaln\\w+)\\b") {
            found.append(.reduced)
        }
        if has("\\b" + into + "(?:dezimal\\w*|kommazahl|décimal\\w*|decima\\w*|kommagetal|(?:ułam\\w+ )?dziesiętn\\w+)")
            || has("^\\W*(?:dezimalzahl|kommazahl|decimal|nombre décimal|número decimal|numero decimale|kommagetal|ułamek dziesiętny) ?:") {
            found.append(.decimal)
        }
        if has("\\b" + into + "(?:gemischte\\w* (?:zahl|bruch)|mixed (?:number|fraction)|mixte|fractionnaire|mixto|misto|gemengd getal|(?:liczb\\w+ )?mieszan\\w+)") {
            found.append(.mixed)
        }
        if has("\\bunechte\\w* bruch|\\bimproper fraction|\\bfraction impropre|\\bfracción impropia|\\bfrazione impropria|\\bfração imprópria|\\bonechte breuk|\\bułam\\w+ niewłaściw") {
            found.append(.improper)
        }
        if has("\\b" + into + "(?:bruch|fraction|fracción|fração|frazione|breuk|ułam\\w+ zwykł\\w+)\\b(?! décimale)") { found.append(.fraction) }
        // „in cm“, „in Metern“, „Wie viele Minuten …“ und „3 m = __ cm“
        let short = "(?:mm|cm|dm|km|m|mg|kg|g|t|ml|cl|dl|l|min|h|s|€|£|ct|%)(?![\\p{L}])"
        let long = "(?:" + words.map(\.0).joined(separator: "|") + ")(?![\\p{L}])"
        let ask = "(?:wie viele?|how many|what|combien de|quel|cuánt[oa]s|qué|quant[ieoa]s?|che|que|hoeveel|ile) "
        for pattern in ["\\b(?:" + into + "|in |em |w )(?:" + short + "|" + long + ")", "\\b" + ask + long, "= ?" + SumReader.blankPattern + " ?" + short] {
            guard let range = text.range(of: pattern, options: .regularExpression) else { continue }
            let part = String(text[range])
            let name = words.first { part.range(of: "(?<![\\p{L}])" + $0.0 + "$", options: .regularExpression) != nil }?.1 ?? QuantityTask.unitName(part)
            found.append(name == "%" || part.hasSuffix("%") ? .percent : .unit(name))
            break
        }
        return found
    }

    /// Ausgeschriebene Einheiten der acht Sprachen.
    private static let words: [(String, String)] = [
        ("mill?im[eèé]t(?:er|r)\\w*", "mm"), ("[zc]ent[iyí]m[eèé]t(?:er|r)\\w*", "cm"), ("d[eéè][czs][iyí]m[eèé]t(?:er|r)\\w*", "dm"),
        ("(?:k|qu|ch)il[oóô]m[eèé]t(?:er|r)\\w*", "km"), ("m[eè]t(?:ern?|ers|res?|ros?|ri|rach|ry)", "m"),
        ("(?:k|qu|ch)ilogram\\w*", "kg"), ("gram\\w*", "g"), ("(?:tonnen?|tonnes?|tons|toneladas|tonnellate|ton|tonach)", "t"),
        ("mill?ilit(?:er|r)\\w*", "ml"), ("lit(?:ern?|ers|res?|ros?|ri|rach|ry)", "l"),
        ("minut\\w*", "min"), ("(?:stunden|hours|heures|horas|ore|uren|uur|godzin\\w*)", "h"), ("(?:sekunden|seconds|secondes|segundos|secondi|seconden|sekund\\w*)", "s"),
        ("euros?", "€"), ("(?:cents?|centimes|céntimos|cêntimos|centesimi|centach)", "ct"), ("(?:pounds|£)", "£"),
        ("(?:prozent\\w*|percent(?:age)?|pourcent\\w*|porcentaje|percentuale|percentagem|procent\\w*)", "%")
    ]

    private static func shortName(_ unit: String) -> String {
        ["euro": "€", "cent": "ct"][unit] ?? unit
    }

    /// Hat die Antwort diese Form? Eine Zahl ganz ohne Einheit gilt nicht als falsche Einheit.
    func isMet(by answer: String) -> Bool {
        let text = SumReader.plain(answer).lowercased()
        switch self {
        case .reduced:
            guard text.contains("/") || text.contains("⁄") else { return SumReader.matches(text, "-? ?[0-9]+") }
            let numbers = text.split { !$0.isNumber }.compactMap { Int($0) }
            guard numbers.count >= 2, let bottom = numbers.last, let part = Fraction(numbers[numbers.count - 2], bottom) else { return false }
            return part.bottom == bottom && bottom > 1
        case .decimal: return !text.hasSuffix("%") && !text.contains("/") && !text.contains("⁄")
        case .mixed: return SumReader.matches(text, "-? ?[0-9]+(?: [0-9]+[/⁄][0-9]+)?")
        case .improper: return SumReader.matches(text, "-? ?[0-9]+ ?[/⁄] ?[0-9]+")
        case .percent: return text.hasSuffix("%")
        case .fraction: return text.contains("/") || text.contains("⁄")
        case .unit(let name):
            let written = QuantityTask.unitName(text)
            return written.isEmpty || RequiredForm.shortName(written) == name
        }
    }

    /// Die verlangte Form, wenn nur sie fehlt: gleicher Wert wie die Lösung, und die Lösung hat die Form.
    static func missing(in task: TaskResult) -> RequiredForm? {
        let (answer, solution) = (AnswerCheck.lastPart(task.studentAnswer), AnswerCheck.lastPart(task.correctAnswer))
        guard !answer.isEmpty, answer != solution, AnswerCheck.sameValue(answer, solution) else { return nil }
        return all(in: task.question).first { !$0.isMet(by: answer) && $0.isMet(by: solution) }
    }
}
