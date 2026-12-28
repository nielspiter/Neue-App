import Foundation

/// Dinge, bei denen die App nie „Entsorgen“ vorschlägt. Stattdessen steht ein ruhiger Satz dabei, wohin damit.
/// Die Regel rechnet das iPhone selbst (Wortlisten in `Care.json`); was die KI dazu meldet, kann sie nur ergänzen, nie aufheben.
/// Reihenfolge = Vorrang, wenn mehreres passt.
enum Care: String, Codable, CaseIterable {
    case medicine, battery, chemical, data, papers, foreign, memory, electronics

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
        case .chemical, .data, .papers, .foreign, .memory:
            return "care.\(rawValue)"
        }
    }

    var note: String { T(noteKey(region: AppText.region)) }

    /// Bei Gefährlichem, Geräten und Fremdem sagt die App nur, wohin damit, und schlägt keinen Stapel vor.
    var hidesKeep: Bool {
        switch self {
        case .medicine, .battery, .chemical, .electronics, .foreign: return true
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
    private struct Rule {
        let words: [[String]]
        /// Welche Wörter gemeint sind; ein alleinstehender Stern steht nur für „irgendein Wort danach“.
        let covers: [Bool]

        init(_ text: String) {
            let parts = text.split(separator: " ").map(String.init)
            words = parts.map { [$0] }
            covers = parts.map { $0 != "*" }
        }

        /// Stellen im Text, an denen die Regel passt.
        func hits(_ tokens: [String]) -> [Range<Int>] {
            guard !words.isEmpty, tokens.count >= words.count else { return [] }
            return (0...(tokens.count - words.count)).compactMap { start in
                let fits = words.indices.allSatisfy { CareWords.fits(tokens[start + $0], words[$0][0]) }
                return fits ? start..<(start + words.count) : nil
            }
        }
    }

    private var kinds: [Care: [Rule]] = [:]
    private var except: [Care: [Rule]] = [:]
    private var trash: [Rule] = []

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
    }

    /// Stern am Anfang oder Ende eines Musters: davor oder danach darf etwas stehen.
    fileprivate static func fits(_ word: String, _ pattern: String) -> Bool {
        if pattern == "*" { return true }
        let start = pattern.hasPrefix("*"), end = pattern.hasSuffix("*")
        let core = String(pattern.drop { $0 == "*" }.reversed().drop { $0 == "*" }.reversed())
        if start && end { return word.contains(core) }
        if start { return word.hasSuffix(core) }
        if end { return word.hasPrefix(core) }
        return word == core
    }

    static func tokens(_ text: String) -> [String] {
        text.precomposedStringWithCanonicalMapping.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    func care(for text: String) -> Care? {
        let tokens = Self.tokens(text)
        return Care.allCases.first { care in
            var masked = Set<Int>()
            for rule in except[care] ?? [] {
                for hit in rule.hits(tokens) { for index in hit where rule.covers[index - hit.lowerBound] { masked.insert(index) } }
            }
            return (kinds[care] ?? []).contains { rule in rule.hits(tokens).contains { masked.isDisjoint(with: $0) } }
        }
    }

    /// Sagt der Text „wegwerfen“?
    func saysTrash(_ text: String) -> Bool {
        let tokens = Self.tokens(text)
        return trash.contains { !$0.hits(tokens).isEmpty }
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
        item.care = Care.stronger(item.care, words?.care(for: item.name))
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
        guard let words else { return task }
        var task = task
        let inTitle = words.care(for: task.title)
        let inSteps = task.steps.map { words.care(for: $0) }
        task.care = ([inTitle] + inSteps).reduce(nil) { Care.stronger($0, $1) }
        guard task.care != nil, !task.isOwn else { return task }
        for index in task.steps.indices where words.saysTrash(task.steps[index]) {
            // Der Satz gilt auch, wenn das Ding im Titel oder im Schritt davor steht („Batterien sammeln“, „In den Müll“).
            if let hit = inSteps[index] ?? inTitle ?? (index > 0 ? inSteps[index - 1] : nil) { task.steps[index] = hit.note }
        }
        if let inTitle, words.saysTrash(task.title) { task.title = T("care.task.\(inTitle.rawValue)") }
        if words.saysTrash(task.why) { task.why = "" }
        return task
    }

    static func isTrashAdvice(_ text: String, _ words: CareWords?) -> Bool {
        guard let words else { return false }
        return words.care(for: text) != nil && words.saysTrash(text)
    }
}
