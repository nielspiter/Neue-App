import Foundation

/// Die feste Gefahrgruppe, die die KI je Gegenstand und Aufgabe meldet (Feld `hazard`).
/// Fehlt das Feld, hat die KI nichts dazu gesagt; ein unbekannter Wert zählt als „unsicher“, nie als „keine“.
enum Hazard: String, Codable, CaseIterable {
    case gas, battery, paint, chemical, medicine, electronics, lamp, flammable, none, unsure

    init(from decoder: Decoder) throws {
        self = Hazard(rawValue: (try? decoder.singleValueContainer().decode(String.self)) ?? "") ?? .unsure
    }

    /// Welcher Satz dazu gehört.
    var care: Care? {
        switch self {
        case .gas, .flammable: return .gas
        case .battery: return .battery
        case .paint, .chemical: return .chemical
        case .medicine: return .medicine
        case .electronics, .lamp: return .electronics
        case .unsure: return .unsure
        case .none: return nil
        }
    }
}

/// Dinge, bei denen die App nie „Entsorgen“ vorschlägt. Stattdessen steht ein ruhiger Satz dabei, wohin damit.
/// Zwei Quellen: die Meldung der KI (`Hazard`, `care`) und die eigene Prüfung am Namen (Wortlisten in `Care.json`).
/// Es gilt immer die vorsichtigere Seite; keine hebt die Warnung der anderen auf.
/// Reihenfolge = Vorrang, wenn mehreres passt. `gas` ist alles unter Druck und alles Brennbare, `unsure` heißt: erst nachfragen.
enum Care: String, Codable, CaseIterable {
    case medicine, battery, gas, chemical, data, papers, foreign, memory, unsure, electronics

    /// Was die KI im Feld `care` meldet: „none“ und Fehlendes heißt nichts, ein unbekanntes Wort heißt „unsicher“.
    static func told(_ raw: String?) -> Care? {
        guard let raw, !raw.isEmpty, raw != "none" else { return nil }
        return Care(rawValue: raw) ?? .unsure
    }

    /// Der Satz dazu, je Land nur, was belegt ist (Quellen in `APP.md`), sonst der Verweis auf die örtliche Sammelstelle.
    func noteKey(region: String) -> String {
        switch self {
        case .medicine:
            if ["FR", "ES", "PT", "IT", "NL", "GB"].contains(region) { return "care.medicine.pharmacy" }
            return ["AT", "PL"].contains(region) ? "care.medicine.depot" : "care.medicine.local"
        case .battery:
            return ["DE", "CH", "FR", "ES", "IT", "NL", "PL"].contains(region) ? "care.battery.shop" : "care.battery.local"
        case .electronics:
            return region == "DE" ? "care.electronics.shop" : "care.electronics.local"
        case .gas, .chemical, .data, .papers, .foreign, .memory, .unsure:
            return "care.\(rawValue)"
        }
    }

    var note: String { T(noteKey(region: AppText.region)) }

    /// Bei Gefährlichem, Geräten und Fremdem sagt die App nur, wohin damit, und schlägt keinen Stapel vor.
    var hidesKeep: Bool {
        switch self {
        case .medicine, .battery, .gas, .chemical, .electronics, .foreign, .unsure: return true
        case .data, .papers, .memory: return false
        }
    }

    /// Ein funktionierendes Gerät darf weiter für „Verkaufen“ oder „Spenden“ vorgeschlagen werden, alles andere nicht.
    var allowsPassingOn: Bool { self == .electronics }

    /// Das mit dem höheren Vorrang.
    static func stronger(_ one: Care?, _ other: Care?) -> Care? {
        allCases.first { $0 == one || $0 == other }
    }
}

/// Erkennt am Namen, ob Vorsicht nötig ist.
struct CareWords {
    /// Ein Wort des Musters. Stern am Anfang oder Ende: davor oder danach darf etwas stehen; ein Stern allein passt immer.
    private struct Pattern {
        let core: String, openStart: Bool, openEnd: Bool

        init(_ text: String) {
            openStart = text.hasPrefix("*")
            openEnd = text.hasSuffix("*")
            core = text.trimmingCharacters(in: CharacterSet(charactersIn: "*"))
        }

        func fits(_ word: String) -> Bool {
            switch (openStart, openEnd) {
            case (false, false): return word == core
            case (false, true): return word.hasPrefix(core)
            case (true, false): return word.hasSuffix(core)
            case (true, true): return core.isEmpty || word.contains(core)
            }
        }
    }

    private struct Rule {
        let words: [Pattern]
        /// Welche Wörter gemeint sind; ein alleinstehender Stern steht nur für „irgendein Wort danach“.
        let covers: [Bool]

        init(_ text: String) {
            words = text.split(separator: " ").map { Pattern(String($0)) }
            covers = words.map { !$0.core.isEmpty }
        }

        /// Wie genau die Regel ist: „pila de botón“ (drei Wörter) gilt vor der Ausnahme „pila de *“ (zwei).
        var weight: Int { covers.filter { $0 }.count }

        /// Stellen im Text, an denen die Regel passt.
        func hits(_ tokens: [String]) -> [Range<Int>] {
            guard !words.isEmpty, tokens.count >= words.count else { return [] }
            return (0...(tokens.count - words.count)).compactMap { start in
                let fits = words.indices.allSatisfy { words[$0].fits(tokens[start + $0]) }
                return fits ? start..<(start + words.count) : nil
            }
        }
    }

    private var kinds: [Care: [Rule]] = [:]
    private var except: [Care: [Rule]] = [:]
    private var trash: [Rule] = []
    private var trashExcept: [Rule] = []
    private var filler: Set<String> = []

    /// `json` ist der Inhalt von `Care.json`, `language` der Sprachcode („de“).
    init?(json: Data, language: String) {
        guard let all = try? JSONSerialization.jsonObject(with: json) as? [String: [String: Any]],
              let table = all[String(language.prefix(2))] else { return nil }
        let exceptions = table["not"] as? [String: [String]] ?? [:]
        for care in Care.allCases {
            kinds[care] = (table[care.rawValue] as? [String] ?? []).map(Rule.init)
            except[care] = ((exceptions["*"] ?? []) + (exceptions[care.rawValue] ?? [])).map(Rule.init)
        }
        trash = (table["trash"] as? [String] ?? []).map(Rule.init)
        trashExcept = (exceptions["trash"] ?? []).map(Rule.init)
        filler = Set(table["filler"] as? [String] ?? [])
    }

    static func tokens(_ text: String) -> [String] {
        text.precomposedStringWithCanonicalMapping.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// Treffer der Regeln, die keine mindestens gleich genaue Ausnahme trifft (ganze Wörter und ihr Zusammenhang, nie Wortteile).
    private static func hits(_ rules: [Rule], except: [Rule], _ tokens: [String]) -> [Range<Int>] {
        var masked: [Int: Int] = [:]
        for rule in except {
            for hit in rule.hits(tokens) {
                for index in hit where rule.covers[index - hit.lowerBound] { masked[index] = max(masked[index] ?? 0, rule.weight) }
            }
        }
        return rules.flatMap { rule in rule.hits(tokens).filter { hit in hit.allSatisfy { (masked[$0] ?? 0) < rule.weight } } }
    }

    func care(for text: String) -> Care? {
        let tokens = Self.tokens(text)
        return Care.allCases.first { !Self.hits(kinds[$0] ?? [], except: except[$0] ?? [], tokens).isEmpty }
    }

    /// Sagt der Text „wegwerfen“?
    func saysTrash(_ text: String) -> Bool { !Self.hits(trash, except: trashExcept, Self.tokens(text)).isEmpty }

    /// Nennt der Text außer dem Wegwerfen selbst nichts („Alles in den Müll“)? Dann meint er das Ding aus dem Titel oder dem Schritt davor.
    func namesNothing(_ text: String) -> Bool {
        let tokens = Self.tokens(text)
        let said = Set(Self.hits(trash, except: trashExcept, tokens).flatMap { Array($0) })
        return tokens.indices.allSatisfy { said.contains($0) || filler.contains(tokens[$0]) }
    }
}

/// Wendet die Vorsicht-Regel auf den Plan an, bevor er gezeigt und gespeichert wird.
enum CareGuard {
    /// Wortlisten in der Sprache der App (in ihr schreibt auch die KI).
    static let words: CareWords? = Bundle.main.url(forResource: "Care", withExtension: "json")
        .flatMap { try? Data(contentsOf: $0) }
        .flatMap { CareWords(json: $0, language: AppText.language) }

    /// Nie „Entsorgen“; bei allem außer Geräten auch nicht „Verkaufen“ oder „Spenden“.
    static func item(_ item: PlanItem, _ words: CareWords?) -> PlanItem {
        var item = item
        item.care = Care.stronger(Care.stronger(item.care, item.hazard?.care), words?.care(for: item.name))
        // Alte Antwort ohne Gefahrgruppe, und die Wortliste kennt das Ding nicht: nicht weggeben, ohne nachzufragen.
        if item.care == nil, item.suggestion == .trash || item.suggestion == .donate, item.hazard == nil { item.care = .unsure }
        guard let care = item.care else { return item }
        if item.suggestion == .trash || !care.allowsPassingOn {
            if item.suggestion != .keep { item.reason = "" }
            item.suggestion = .keep
            item.worthALook = item.worthALook && care.allowsPassingOn
        }
        // Bei Batterien, Medikamenten, Farben, Geräten und Fremdem steht statt einer Begründung der Satz, wohin damit.
        if care.hidesKeep && item.suggestion == .keep || words?.saysTrash(item.reason) == true { item.reason = "" }
        return item
    }

    /// Eine Aufgabe schickt nichts davon in den Müll: Der Schritt wird zum Satz, wohin damit. Eigene Aufgaben behalten ihren Wortlaut.
    static func task(_ task: PlanTask, _ words: CareWords?) -> PlanTask {
        var task = task
        // Die Meldung der KI gilt immer mit, auch wenn das iPhone nichts oder etwas anderes erkennt.
        let told = Care.stronger(task.care, task.hazard?.care)
        guard let words else { task.care = told; return task }
        let inTitle = words.care(for: task.title)
        let inSteps = task.steps.map { words.care(for: $0) }
        task.care = ([inTitle] + inSteps).reduce(told) { Care.stronger($0, $1) }
        guard !task.isOwn else { return task }
        guard task.care != nil else {
            // Alte Antwort ohne Gefahrgruppe, und etwas soll weg: wenigstens der Satz, im Zweifel nachzufragen.
            if task.hazard == nil, ([task.title] + task.steps).contains(where: words.saysTrash) { task.care = .unsure }
            return task
        }
        // Warnt die KI vor etwas, das im Text nicht zu erkennen ist, kann jeder Schritt „in den Müll“ gemeint sein.
        // (Ein Schritt, der schon der Satz dazu ist, zählt als erkennbar: So ändert noch einmal prüfen nichts.)
        let isNamed = inTitle == told || inSteps.contains(told) || task.steps.contains { $0 == told?.note }
        let hidden = isNamed || (task.hazard == nil && told == .unsure) ? nil : told
        var before: Care?
        for index in task.steps.indices {
            // Der Satz gilt auch, wenn das Ding im Titel oder im Schritt davor steht („Batterien sammeln“, „In den Müll“),
            // aber nicht, wenn der Schritt selbst etwas anderes nennt („Verpackungen in den Müll“).
            let isBin = words.saysTrash(task.steps[index])
            let meant = inSteps[index] ?? (isBin && words.namesNothing(task.steps[index]) ? inTitle ?? before : nil)
            if isBin, let hit = meant ?? hidden { task.steps[index] = hit.note }
            before = meant
        }
        if let hit = inTitle ?? hidden, words.saysTrash(task.title) { task.title = T("care.task.\(hit.rawValue)") }
        if words.saysTrash(task.why) { task.why = "" }
        return task
    }

    static func isTrashAdvice(_ text: String, _ words: CareWords?) -> Bool {
        guard let words else { return false }
        return words.care(for: text) != nil && words.saysTrash(text)
    }
}
