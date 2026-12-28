import Foundation

/// Die feste Gefahrgruppe, die die KI je Gegenstand und Aufgabe meldet (Feld `hazard`).
/// Fehlt das Feld, hat die KI nichts dazu gesagt; ein unbekannter Wert zählt als „unsicher“, nie als „keine“.
enum Hazard: String, Codable, CaseIterable {
    case gas, battery, paint, chemical, medicine, electronics, lamp, flammable, ammunition, none, unsure

    init(from decoder: Decoder) throws {
        self = Hazard(rawValue: (try? decoder.singleValueContainer().decode(String.self)) ?? "") ?? .unsure
    }

    /// Welcher Satz dazu gehört.
    var care: Care? {
        switch self {
        case .gas, .flammable: return .gas
        case .ammunition: return .ammunition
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
/// Reihenfolge = Vorrang, wenn mehreres passt. `gas` ist alles unter Druck und alles Brennbare, Munition hat einen eigenen Satz, `unsure` heißt: erst nachfragen.
enum Care: String, Codable, CaseIterable {
    case ammunition, medicine, battery, gas, chemical, data, papers, foreign, memory, unsure, electronics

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
        case .ammunition, .gas, .chemical, .data, .papers, .foreign, .memory, .unsure:
            return "care.\(rawValue)"
        }
    }

    var note: String { T(noteKey(region: AppText.region)) }

    /// Bei Gefährlichem, Geräten und Fremdem sagt die App nur, wohin damit, und schlägt keinen Stapel vor.
    var hidesKeep: Bool {
        switch self {
        case .ammunition, .medicine, .battery, .gas, .chemical, .electronics, .foreign, .unsure: return true
        case .data, .papers, .memory: return false
        }
    }

    /// Ein funktionierendes Gerät darf weiter für „Verkaufen“ oder „Spenden“ vorgeschlagen werden, alles andere nicht.
    var allowsPassingOn: Bool { self == .electronics }

    /// Kann jemandem schaden (anders als Papiere, Erinnerungen und Fremdes).
    var isDangerous: Bool { [.ammunition, .medicine, .battery, .gas, .chemical].contains(self) }

    /// Das mit dem höheren Vorrang.
    static func stronger(_ one: Care?, _ other: Care?) -> Care? {
        allCases.first { $0 == one || $0 == other }
    }
}

/// Feste Liste harmloser Gruppen (Kleidung, Bücher und Papier, Geschirr, Spielzeug, Möbel, Textilien, Deko, Werkzeug von Hand), je Sprache in `Care.json`.
/// Nur was hier steht, darf ohne Satz „Entsorgen“ oder „Spenden“ heißen. Behälter (Flasche, Kanister, Dose, Tube, Fass) stehen bewusst nicht darin,
/// außer sie sind klar leer oder für Essen und Trinken.
private struct HarmlessWords {
    private var words: Set<String> = [], stems: Set<String> = []
    private var phrases = CareWords.Rules(), unclear = CareWords.Rules(), block = CareWords.Rules()
    private var alone: Set<String> = [], holder: Set<String> = [], holderStems: Set<String> = []
    private var plain: Set<String> = [], join: Set<String> = [], link: Set<String> = [], nounOnly: Set<String> = []
    private var endings: [String] = [""]
    private var isCompounding = false, isHeadLast = false

    init(_ table: [String: Any]) {
        func list(_ key: String) -> [String] { table[key] as? [String] ?? [] }
        phrases = CareWords.Rules(list("words").filter { $0.contains(" ") })
        for word in list("words") where !word.contains(" ") {
            if word.hasSuffix("*") { stems.insert(String(word.dropLast())) } else { words.insert(word) }
        }
        for word in list("holder") { if word.hasSuffix("*") { holderStems.insert(String(word.dropLast())) } else { holder.insert(word) } }
        unclear = CareWords.Rules(list("unclear"))
        alone = Set(list("alone"))
        plain = Set(list("plain"))
        join = Set(list("join"))
        link = Set(list("link"))
        block = CareWords.Rules(list("block"))
        nounOnly = Set(list("nounOnly"))
        endings = list("endings")
        isCompounding = table["compound"] as? Bool ?? false
        isHeadLast = table["headLast"] as? Bool ?? false
    }

    /// Das Wort selbst, auch in der Mehrzahl.
    private func fits(_ word: String, _ words: Set<String>, _ stems: Set<String>, notAlone: Bool = false) -> Bool {
        for end in endings where word.hasSuffix(end) && word.count > end.count {
            let base = String(word.dropLast(end.count))
            if words.contains(base), !notAlone || (base.count >= 4 && !alone.contains(base)) { return true }
        }
        if notAlone || stems.isEmpty { return false }
        return (2...max(2, word.count)).contains { stems.contains(String(word.prefix($0))) }
    }

    /// Ein bekanntes harmloses Wort. Zusammengesetzte Wörter zählen nach ihrem Ende („Leinenhosen“), außer der Anfang nennt eine Gefahr („Batteriespiel“).
    private func isKnown(_ word: String, _ words: Set<String>, _ stems: Set<String>, isDanger: (String) -> Bool) -> Bool {
        if fits(word, words, stems) { return true }
        guard isCompounding, word.count >= 7 else { return false }
        return (3...(word.count - 4)).contains { cut in
            fits(String(word.dropFirst(cut)), words, [], notAlone: true) && !isDanger(String(word.prefix(cut)))
                && unclear.hits([String(word.prefix(cut))]).isEmpty
        }
    }

    /// Steht das Ding ganz sicher in einer harmlosen Gruppe? Bei „X und Y“ müssen beide darin stehen; `ignoring` sind Wörter, die nichts nennen.
    func contains(_ text: String, ignoring: (String) -> Bool, isDanger: (String) -> Bool) -> Bool {
        var found = false
        for piece in text.split(whereSeparator: { ",;/+&()".contains($0) }) {
            let tokens = CareWords.tokens(String(piece))
            // Warnwörter sperren jede Entwarnung, gleich was sonst noch dasteht („Schuhkarton mit Hülsen“, „Bleifiguren“).
            if !block.hits(tokens).isEmpty { return false }
            var known = Set(tokens.indices.filter { isKnown(tokens[$0], words, stems, isDanger: isDanger) })
            // „Glazen“ heißt Gläser und „aus Glas“: Vor einem unbekannten Wort ist es kein Ding.
            known = known.filter { index in
                guard nounOnly.contains(tokens[index]), index + 1 < tokens.count else { return true }
                let next = tokens[index + 1]
                return known.contains(index + 1) || link.contains(next) || join.contains(next) || plain.contains(next)
            }
            var inPhrase = Set<Int>()
            for hit in phrases.hits(tokens) { inPhrase.formUnion(hit.range) }
            known.formUnion(inPhrase)
            if unclear.hits(tokens).contains(where: { !known.isSuperset(of: $0.range) }) { return false }
            var part: [Int] = []
            for index in Array(tokens.indices) + [tokens.count] {
                if index < tokens.count, !join.contains(tokens[index]) || inPhrase.contains(index) { part.append(index); continue }
                defer { part = [] }
                func saysNothing(_ index: Int) -> Bool {
                    plain.contains(tokens[index]) || ignoring(tokens[index]) || tokens[index].allSatisfy(\.isNumber)
                }
                // Es zählt das Hauptwort: „Creme für Schuhe“ nennt zwar Schuhe, ist aber keiner.
                let head = part.prefix { !link.contains(tokens[$0]) || inPhrase.contains($0) }
                func isNamed(_ index: Int) -> Bool { known.contains(index) || isKnown(tokens[index], holder, holderStems, isDanger: isDanger) }
                // Im Englischen steht es hinten: „Boot wax“ ist Wachs.
                let isHeadClear = head.allSatisfy(saysNothing) || (isHeadLast ? head.last { !saysNothing($0) || isNamed($0) }.map(isNamed) == true : head.contains(where: isNamed))
                if !isHeadClear { return false }
                if part.contains(where: { known.contains($0) }) { found = true; continue }
                // Eine Kiste oder Tasche ist harmlos, solange nichts Unbekanntes dabeisteht („Karton mit Nadeln“).
                let holders = Set(part.filter { isKnown(tokens[$0], holder, holderStems, isDanger: isDanger) })
                if !holders.isEmpty, part.allSatisfy({ holders.contains($0) || saysNothing($0) }) { found = true; continue }
                if part.allSatisfy(saysNothing) { continue }
                return false
            }
        }
        return found
    }
}

/// Erkennt am Namen, ob Vorsicht nötig ist.
struct CareWords {
    /// Ein Wort des Musters. Stern am Anfang oder Ende: davor oder danach darf etwas stehen; ein Stern allein passt immer.
    fileprivate struct Pattern {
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

    fileprivate struct Rule {
        let words: [Pattern]
        /// Welche Wörter gemeint sind; ein alleinstehender Stern steht nur für „irgendein Wort danach“.
        let covers: [Bool]

        init(_ text: String) {
            words = text.split(separator: " ").map { Pattern(String($0)) }
            covers = words.map { !$0.core.isEmpty }
        }

        /// Wie genau die Regel ist: „pila de botón“ (drei Wörter) gilt vor der Ausnahme „pila de *“ (zwei).
        var weight: Int { covers.filter { $0 }.count }

        /// Passt die Regel ab dieser Stelle?
        func hit(_ tokens: [String], at start: Int) -> Range<Int>? {
            guard !words.isEmpty, start + words.count <= tokens.count,
                  words.indices.allSatisfy({ words[$0].fits(tokens[start + $0]) }) else { return nil }
            return start..<(start + words.count)
        }
    }

    /// Viele Regeln, nach dem Anfang ihres ersten Wortes sortiert, damit nicht jede an jedem Wort probiert wird.
    fileprivate struct Rules {
        private var byStart: [String: [Rule]] = [:]
        private var others: [Rule] = []

        init(_ texts: [String] = []) {
            for text in texts {
                let rule = Rule(text)
                guard let first = rule.words.first else { continue }
                if first.openStart || first.core.count < 3 && first.openEnd { others.append(rule) } else { byStart[String(first.core.prefix(3)), default: []].append(rule) }
            }
        }

        /// Stellen im Text, an denen eine Regel passt.
        func hits(_ tokens: [String]) -> [(rule: Rule, range: Range<Int>)] {
            tokens.indices.flatMap { start in
                ((byStart[String(tokens[start].prefix(3))] ?? []) + others).compactMap { rule in rule.hit(tokens, at: start).map { (rule, $0) } }
            }
        }
    }

    private var kinds: [Care: Rules] = [:]
    private var except: [Care: Rules] = [:]
    private var trash = Rules()
    private var trashExcept = Rules()
    private var filler: Set<String> = []
    private var harmless: HarmlessWords?

    /// `json` ist der Inhalt von `Care.json`, `language` der Sprachcode („de“).
    init?(json: Data, language: String) {
        guard let all = try? JSONSerialization.jsonObject(with: json) as? [String: [String: Any]],
              let table = all[String(language.prefix(2))] else { return nil }
        let exceptions = table["not"] as? [String: [String]] ?? [:]
        for care in Care.allCases {
            kinds[care] = Rules(table[care.rawValue] as? [String] ?? [])
            except[care] = Rules((exceptions["*"] ?? []) + (exceptions[care.rawValue] ?? []))
        }
        trash = Rules(table["trash"] as? [String] ?? [])
        trashExcept = Rules(exceptions["trash"] ?? [])
        filler = Set(table["filler"] as? [String] ?? [])
        harmless = (table["harmless"] as? [String: Any]).map(HarmlessWords.init)
    }

    static func tokens(_ text: String) -> [String] {
        text.precomposedStringWithCanonicalMapping.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// Treffer der Regeln, die keine mindestens gleich genaue Ausnahme trifft (ganze Wörter und ihr Zusammenhang, nie Wortteile).
    private static func hits(_ rules: Rules?, except: Rules?, _ tokens: [String]) -> [Range<Int>] {
        guard let found = rules?.hits(tokens), !found.isEmpty else { return [] }
        var masked: [Int: Int] = [:]
        for (rule, range) in except?.hits(tokens) ?? [] {
            for index in range where rule.covers[index - range.lowerBound] { masked[index] = max(masked[index] ?? 0, rule.weight) }
        }
        return found.filter { hit in hit.range.allSatisfy { (masked[$0] ?? 0) < hit.rule.weight } }.map(\.range)
    }

    func care(for text: String) -> Care? {
        let tokens = Self.tokens(text)
        return Care.allCases.first { !Self.hits(kinds[$0], except: except[$0], tokens).isEmpty }
    }

    /// Sicher harmlos: nichts aus der Gefahrenliste und ein Treffer in der festen Liste harmloser Gruppen. Alles andere ist unbekannt.
    /// Wörter fürs Wegwerfen zählen nicht mit („Altes Papier in den Müll“).
    func isHarmless(_ text: String) -> Bool {
        guard let harmless, care(for: text)?.isDangerous != true else { return false }
        let tokens = Self.tokens(text)
        let bin = Set(Self.hits(trash, except: trashExcept, tokens).flatMap { Array($0) }.map { tokens[$0] })
        return harmless.contains(text, ignoring: { bin.contains($0) || filler.contains($0) }, isDanger: { care(for: $0)?.isDangerous == true })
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
        let known = words?.care(for: item.name)
        item.care = Care.stronger(Care.stronger(item.care, item.hazard == .unsure ? nil : item.hazard?.care), known)
        // „Keine“ der KI entwarnt nicht: Harmlos ist nur, was in der festen Liste steht. Dort steht es auch dann, wenn die KI unsicher war oder nichts gemeldet hat.
        if words?.isHarmless(item.name) != true {
            if item.hazard == .unsure { item.care = Care.stronger(item.care, .unsure) }
            // Verkaufen gibt das Ding genauso weiter wie Spenden.
            if item.care == nil, item.suggestion != .keep { item.care = .unsure }
        }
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
        var told = Care.stronger(task.care, task.hazard?.care)
        guard let words else { task.care = told; return task }
        let inTitle = words.care(for: task.title)
        let inSteps = task.steps.map { words.care(for: $0) }
        // Was ein Schritt wegwerfen will: das genannte Ding, bei „Alles in den Müll“ das aus dem Schritt davor und dem Titel.
        let texts = [task.title] + task.steps
        let binned = texts.indices.filter { words.saysTrash(texts[$0]) }.flatMap { index -> [String] in
            guard words.namesNothing(texts[index]) else { return [texts[index]] }
            return index > 1 ? [task.title, task.steps[index - 2]] : index == 1 ? [task.title] : []
        }.filter { !words.namesNothing($0) }
        let isClear = !binned.isEmpty && binned.allSatisfy(words.isHarmless)
        // Auch „unsicher“ hält nichts auf, was sicher harmlos ist.
        if told == .unsure, task.care != .unsure, isClear { told = nil }
        task.care = ([inTitle] + inSteps).reduce(told) { Care.stronger($0, $1) }
        guard !task.isOwn else { return task }
        guard task.care != nil else {
            // Etwas soll weg, und niemand weiß sicher, dass es harmlos ist: Der Schritt bleibt, der Satz zum Nachfragen steht dabei.
            if !isClear, texts.contains(where: words.saysTrash) { task.care = .unsure }
            return task
        }
        // Warnt die KI vor etwas, das im Text nicht zu erkennen ist, kann jeder Schritt „in den Müll“ gemeint sein.
        // (Ein Schritt, der schon der Satz dazu ist, zählt als erkennbar: So ändert noch einmal prüfen nichts.)
        let isNamed = inTitle == told || inSteps.contains(told) || task.steps.contains { $0 == told?.note }
        let hidden = isNamed || (told == .unsure && task.hazard != .unsure) ? nil : told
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
