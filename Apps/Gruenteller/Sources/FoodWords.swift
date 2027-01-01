import Foundation

/// Liest einen Satz in ganzen Wörtern: „Preiselbeeren“ ist kein Reis, „ohne Brot“ kein Brot. Rechnet nur auf dem Gerät.
/// Die Wortlisten je Sprache stehen in `FoodLexicon`.
enum FoodWords {
    struct Token: Equatable, Sendable {
        /// Klein, ohne Akzente („Käse“ wird „kase“).
        var text: String
        var original: String
        /// Zwischen diesem und dem vorigen Wort steht ein Satzzeichen.
        var afterBreak: Bool
    }

    /// Muster aus ganzen Wörtern; ein Stern am Ende steht für jede Endung („linsen*“ trifft auch „Linsensuppe“),
    /// einer am Anfang für jede Zusammensetzung („*käse“ trifft „Bergkäse“).
    typealias Pattern = [String]

    /// Sprache, in der die App gerade spricht.
    static var appLanguage: String { String((Bundle.main.preferredLocalizations.first ?? "de").prefix(2)) }

    /// Erkannt werden die Sprache der App und Englisch; Deutsch und Englisch gelten immer zusammen.
    static func languages(_ language: String) -> [String] {
        language == "de" || language == "en" ? ["de", "en"] : [language, "en"]
    }

    static func fold(_ text: String) -> String {
        let special = ["ß": "ss", "œ": "oe", "æ": "ae", "ł": "l", "ø": "o"]
        var out = text.lowercased()
        for (from, to) in special { out = out.replacingOccurrences(of: from, with: to) }
        return out.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }

    static func tokens(_ sentence: String) -> [Token] {
        var out: [Token] = []
        var word = ""
        var isBreak = false
        func close() {
            guard !word.isEmpty else { return }
            out.append(Token(text: fold(word), original: word, afterBreak: isBreak))
            word = ""
            isBreak = false
        }
        for character in sentence {
            // Weiches Trennzeichen gehört zum Wort.
            if character == "\u{00AD}" { continue }
            if character.isLetter || character.isNumber || character == "*" {
                word.append(character)
            } else {
                close()
                if ",;.:!?()/+\n".contains(character) { isBreak = true }
            }
        }
        close()
        return out
    }

    /// Eine Liste „Hafermilch, lait d'avoine, linsen*“ als Muster.
    static func patterns(_ list: String) -> [Pattern] {
        list.split(separator: ",").map { tokens(String($0)).map(\.text) }.filter { !$0.isEmpty }
    }

    static func fits(_ part: String, _ word: String) -> Bool {
        if part.hasPrefix("*") { return word.count >= part.count && word.hasSuffix(part.dropFirst()) }
        return part.hasSuffix("*") ? word.hasPrefix(part.dropLast()) : word == part
    }

    /// Erste Stelle des Musters in noch freien Wörtern, ohne Satzzeichen dazwischen.
    static func find(_ pattern: Pattern, in tokens: [Token], used: Set<Int>, from start: Int = 0) -> Range<Int>? {
        guard !pattern.isEmpty, tokens.count >= pattern.count else { return nil }
        for first in start..<max(start, tokens.count - pattern.count + 1) {
            let range = first..<(first + pattern.count)
            let ok = range.allSatisfy { index in
                !used.contains(index) && fits(pattern[index - first], tokens[index].text) && (index == first || !tokens[index].afterBreak)
            }
            if ok { return range }
        }
        return nil
    }

    /// „ohne Brot“, „sans le pain“: Das Wort davor verneint; Artikel dazwischen zählen nicht.
    static func isNegated(_ index: Int, in tokens: [Token], words: Set<String>, skipping links: Set<String>) -> Bool {
        var at = index
        for _ in 0..<3 {
            guard at > 0, !tokens[at].afterBreak else { return false }
            at -= 1
            if words.contains(tokens[at].text) { return true }
            guard links.contains(tokens[at].text) else { return false }
        }
        return false
    }

    /// Kommen Meeresalgen vor? Algenöl zählt nicht, darin steckt kein Jod in nennenswerter Menge.
    static func hasSeaweed(_ text: String, language: String = appLanguage) -> Bool {
        let list = tokens(text)
        var used: Set<Int> = []
        for code in Set(languages(language) + ["de"]) {
            for pattern in patterns(FoodLexicon.algaeOil[code] ?? "") {
                while let range = find(pattern, in: list, used: used) { used.formUnion(range) }
            }
        }
        for code in Set(languages(language) + ["de"]) {
            guard let words = FoodLexicon.foods[code]?["seaweed"] else { continue }
            let negating = Set((FoodLexicon.negations[code] ?? "").split(separator: " ").map { fold(String($0)) })
            for pattern in patterns(words) {
                guard let range = find(pattern, in: list, used: used) else { continue }
                if !isNegated(range.lowerBound, in: list, words: negating, skipping: links(code)) { return true }
            }
        }
        return false
    }

    static func links(_ language: String) -> Set<String> {
        Set((FoodLexicon.links[language] ?? "").split(separator: " ").map { fold(String($0)) })
    }
}

/// Liest, was neben einem Drink an Zusätzen steht: „Hafermilch mit Calcium und B12“, „calcium-fortified soy milk“.
struct DrinkExtras: Sendable {
    /// Je Drink derselbe mit Calcium, mit B12 und mit beidem.
    private static let families = [
        (plain: "soydrink", calcium: "calciumplain", b12: "b12plain", full: "calciumdrink"),
        (plain: "oatdrink", calcium: "oatcalcium", b12: "oatb12", full: "oatfortified"),
        (plain: "almonddrink", calcium: "almondcalcium", b12: "almondb12", full: "almondfortified")
    ]

    private let enriched: [String]
    private let joins: [String]
    private let ands: [String]
    private let calcium = Self.words(FoodLexicon.calcium)
    private let vitamins = Self.words(FoodLexicon.vitamins)
    private let pills = Self.words(FoodLexicon.pills)

    /// Einmal je Sprache gebaut, nicht bei jedem getippten Buchstaben.
    private static let known = Dictionary(uniqueKeysWithValues: FoodLexicon.languages.map { ($0, DrinkExtras(FoodWords.languages($0))) })
    static func of(_ language: String) -> DrinkExtras { known[language] ?? DrinkExtras(FoodWords.languages(language)) }

    private init(_ codes: [String]) {
        enriched = codes.flatMap { Self.words(FoodLexicon.enriched[$0] ?? "") }
        joins = codes.flatMap { Self.words((FoodLexicon.joins[$0] ?? "") + " " + (FoodLexicon.links[$0] ?? "")) }
        ands = codes.flatMap { Self.words(FoodLexicon.ands[$0] ?? "") }
    }

    private static func words(_ list: String) -> [String] { list.split(separator: " ").map { FoodWords.fold(String($0)) } }
    private func fits(_ list: [String], _ token: FoodWords.Token) -> Bool { list.contains { FoodWords.fits($0, token.text) } }

    /// „B12“, „B-12“ und „B 12“; Anzahl der Wörter oder 0.
    private func b12(at index: Int, in tokens: [FoodWords.Token]) -> Int {
        if tokens[index].text == "b12" { return 1 }
        return tokens[index].text == "b" && index + 1 < tokens.count && tokens[index + 1].text == "12" ? 2 : 0
    }

    /// Calcium oder B12, aber nicht „Calciumtofu“.
    func isExtra(_ index: Int, in tokens: [FoodWords.Token]) -> Bool {
        fits(calcium, tokens[index]) || b12(at: index, in: tokens) > 0
    }

    func read(_ food: String, at range: Range<Int>, in tokens: [FoodWords.Token], used: Set<Int>) -> (food: String, words: Set<Int>) {
        guard let family = Self.families.first(where: { [$0.plain, $0.calcium, $0.b12].contains(food) }) else { return (food, []) }
        var hasCalcium = food == family.calcium
        var hasB12 = food == family.b12
        // „Angereichert“ allein heißt mit Calcium. Nennt der Satz den Zusatz, zählt nur der genannte.
        var isEnriched = false
        var words: Set<Int> = []

        // Davor, ohne Lücke: „angereicherte Hafermilch“, „Calcium-Sojadrink“.
        var before = range.lowerBound - 1
        while before >= 0, !tokens[before + 1].afterBreak, !used.contains(before), fits(enriched, tokens[before]) || fits(calcium, tokens[before]) {
            if fits(enriched, tokens[before]) { isEnriched = true } else { hasCalcium = true }
            words.insert(before)
            before -= 1
        }

        // Dahinter: höchstens Bindewörter bis zum nächsten Zusatz. Ein „und“ zählt erst nach dem ersten Zusatz.
        var index = range.upperBound
        var pending: Set<Int> = []
        var hasAny = hasCalcium || hasB12
        while index < tokens.count, !tokens[index].afterBreak, !used.contains(index) {
            let token = tokens[index]
            let size = b12(at: index, in: tokens)
            if size > 0 || fits(calcium, token) {
                let next = index + max(size, 1)
                if next < tokens.count, !tokens[next].afterBreak, fits(pills, tokens[next]) { break }
                if size > 0 { hasB12 = true } else { hasCalcium = true }
                words.formUnion(pending)
                words.formUnion(index..<next)
                pending = []
                hasAny = true
                index = next
                continue
            }
            if fits(enriched, token) {
                isEnriched = true
                hasAny = true
                words.insert(index)
            } else if fits(joins, token) || fits(vitamins, token) || (hasAny && fits(ands, token)) {
                pending.insert(index)
            } else {
                break
            }
            index += 1
        }
        if hasB12 { return (hasCalcium ? family.full : family.b12, words) }
        return hasCalcium || isEnriched ? (family.calcium, words) : (food, [])
    }
}

/// Ist neben einem tierischen Wort die pflanzliche Sorte gemeint? „vegane Butter“, „oat milk“ und „lait de coco“ ja,
/// „Haferflocken Milch“, „Lachs Reis“ und „Joghurt Mandeln“ nein: Das sind zwei Zutaten nebeneinander. Im Zweifel fragt die App.
struct PlantVersions: Sendable {
    private struct Grammar: Sendable {
        let plant: [String]
        let soy: [String]
        let mock: [String]
        let of: [String]
        let sources: [String]
        let bases: [String: [String]]
        /// Die Grundzutat steht davor („Hafer Milch“), im Polnischen als Eigenschaftswort dahinter („mleko kokosowe“).
        let hasBaseFirst: Bool

        init(_ code: String) {
            plant = PlantVersions.words(FoodLexicon.plantWords[code])
            soy = PlantVersions.words(FoodLexicon.soyWords[code])
            mock = PlantVersions.words(FoodLexicon.mockWords[code])
            of = PlantVersions.words(FoodLexicon.ofWords[code])
            sources = PlantVersions.words(FoodLexicon.plantSources[code])
            bases = (FoodLexicon.plantBases[code] ?? [:]).mapValues { PlantVersions.words($0) }
            hasBaseFirst = PlantVersions.adjectiveFirst.contains(code)
        }
    }

    /// Hier stehen Eigenschaftswörter vor dem Hauptwort: „Hähnchen vegane Mayo“ meint die Mayo.
    private static let adjectiveFirst: Set<String> = ["de", "en", "nl"]
    private static let kinds: [String: [String]] = FoodLexicon.animalKinds.mapValues { Self.words($0) }
    private static let known = Dictionary(uniqueKeysWithValues: FoodLexicon.languages.map { ($0, PlantVersions(FoodWords.languages($0))) })
    static func of(_ language: String) -> PlantVersions { known[language] ?? PlantVersions(FoodWords.languages(language)) }

    private let grammars: [Grammar]
    private let hasAdjectiveFirst: Bool

    private init(_ codes: [String]) {
        grammars = codes.map { Grammar($0) }
        hasAdjectiveFirst = Self.adjectiveFirst.contains(codes.first ?? "de")
    }

    private static func words(_ list: String?) -> [String] { (list ?? "").split(separator: " ").map { FoodWords.fold(String($0)) } }
    private static func has(_ list: [String], _ word: String) -> Bool { list.contains { FoodWords.fits($0, word) } }

    /// `small`: Wörter wie „mit“ und „und“, `isAnimal`: Beginnt an dieser Stelle selbst etwas Tierisches?
    func isPlant(_ range: Range<Int>, in tokens: [FoodWords.Token], used: Set<Int>, links: Set<String>, small: Set<String>,
                 isAnimal: (Int) -> Bool) -> Bool {
        let name: String = tokens[range.lowerBound].text
        let kind: String? = Self.kinds.first { Self.has($0.value, name) }?.key
        let before = range.lowerBound - 1
        if before >= 0, !tokens[range.lowerBound].afterBreak {
            let word: String = tokens[before].text
            let startsPhrase: Bool = before == 0 || tokens[before].afterBreak || small.contains(tokens[before - 1].text)
            for grammar in grammars {
                if hasAdjectiveFirst || startsPhrase, isQuality(word, grammar, kind) { return true }
                if let kind, grammar.hasBaseFirst || startsPhrase, Self.has(grammar.bases[kind] ?? [], word) { return true }
            }
        }
        return grammars.contains { isPlantBehind(range.upperBound, $0, kind, in: tokens, used: used, links: links, small: small, isAnimal: isAnimal) }
    }

    /// „vegan“ gilt für alles, „Soja“ nur für Milchiges und Ersatz wie Wurst, „Tofu“ nur für Ersatz: „Tofu Hähnchen“ bleibt eine Frage.
    private func isQuality(_ word: String, _ grammar: Grammar, _ kind: String?) -> Bool {
        if Self.has(grammar.plant, word) { return true }
        guard let kind else { return false }
        return Self.has(grammar.soy, word) || (kind == "mock" && Self.has(grammar.mock, word))
    }

    private func isPlantBehind(_ first: Int, _ grammar: Grammar, _ kind: String?, in tokens: [FoodWords.Token], used: Set<Int>,
                               links: Set<String>, small: Set<String>, isAnimal: (Int) -> Bool) -> Bool {
        guard first < tokens.count, !tokens[first].afterBreak else { return false }
        let word: String = tokens[first].text
        if !links.contains(word) {
            guard !used.contains(first), !belongsToNext(first, in: tokens, small: small, isAnimal: isAnimal) else { return false }
            if isQuality(word, grammar, kind) { return true }
            guard let kind else { return false }
            return !grammar.hasBaseFirst && Self.has(grammar.bases[kind] ?? [], word)
        }
        // „lait de coco“ ist Kokosmilch, „yaourt aux amandes“ ein Joghurt mit Mandeln.
        let isOf: Bool = grammar.of.contains(word)
        var index = first + 1
        while index < tokens.count, index < first + 3, !tokens[index].afterBreak {
            let next: String = tokens[index].text
            if Self.has(grammar.plant, next) { return true }
            if let kind {
                // „poulet au soja“ liegt in Sojasoße, „steak de soja“ ist aus Soja.
                if Self.has(grammar.soy, next) { return isOf || kind != "mock" }
                if isOf, Self.has(kind == "mock" ? grammar.mock : grammar.sources, next) { return true }
            }
            guard links.contains(next) else { return false }
            index += 1
        }
        return false
    }

    /// „Hähnchen vegane Mayo“, „Milch Soja Flocken“: Das Wort gehört zum nächsten. Ein bloßes „vegan“ nur, wenn dort etwas Tierisches steht.
    private func belongsToNext(_ index: Int, in tokens: [FoodWords.Token], small: Set<String>, isAnimal: (Int) -> Bool) -> Bool {
        let next = index + 1
        guard hasAdjectiveFirst, next < tokens.count, !tokens[next].afterBreak, !small.contains(tokens[next].text) else { return false }
        return tokens[index].text != "vegan" || isAnimal(next)
    }
}

/// Was in einem Satz steckt: Lebensmittel aus der Tabelle, mögliche Tierprodukte und Wörter, die die App nicht kennt.
struct SentenceReading: Equatable, Sendable {
    var foods: [QuickFood] = []
    /// Wörter wie „Butter“ oder „Honig“ ohne pflanzlichen Zusatz, so geschrieben wie im Satz.
    var animals: [String] = []
    var unknown: [String] = []
}

extension QuickFoods {
    static func read(_ sentence: String, language: String = FoodWords.appLanguage) -> SentenceReading {
        let codes = FoodWords.languages(language)
        let tokens = FoodWords.tokens(sentence)
        var used: Set<Int> = []
        var skipped: Set<Int> = []
        var found: [(food: QuickFood, position: Int)] = []

        func words(_ table: [String: String]) -> Set<String> {
            Set(codes.flatMap { (table[$0] ?? "").split(separator: " ").map { FoodWords.fold(String($0)) } })
        }
        let negations = words(FoodLexicon.negations)
        let links = words(FoodLexicon.links)
        func negated(_ index: Int) -> Bool { FoodWords.isNegated(index, in: tokens, words: negations, skipping: links) }

        // Was wie ein Lebensmittel der Tabelle klingt, aber keines ist: „Kaffeebohnen“, „grüne Bohnen“.
        for pattern in codes.flatMap({ FoodWords.patterns(FoodLexicon.lookalikes[$0] ?? "") }) {
            while let range = FoodWords.find(pattern, in: tokens, used: used) {
                used.formUnion(range)
                if negated(range.lowerBound) { skipped.formUnion(range) }
            }
        }
        var open = used

        let drinkExtras = DrinkExtras.of(language)
        // Längere Treffer zuerst: „Hafermilch“ vor „Hafer“, „Süßkartoffel“ vor „Kartoffel“.
        for (food, pattern) in FoodLexicon.sorted(codes) {
            while let range = FoodWords.find(pattern, in: tokens, used: used) {
                used.formUnion(range)
                guard !negated(range.lowerBound) else { continue }
                let extras = drinkExtras.read(food.id, at: range, in: tokens, used: used)
                used.formUnion(extras.words)
                let food = QuickFoods.food(extras.food) ?? food
                guard !found.contains(where: { $0.food.id == food.id }) else { continue }
                found.append((food, range.lowerBound))
            }
        }

        var animals: [(word: String, position: Int)] = []
        let plantWords = codes.flatMap { (FoodLexicon.plantWords[$0] ?? "").split(separator: " ").map { FoodWords.fold(String($0)) } }
        let plants = PlantVersions.of(language)
        let small = words(FoodLexicon.ordinary).union(links).union(negations)
        // „Kokosmilch“ und „Fruchtfleisch“ enden nur wie etwas Tierisches.
        let plantStems = codes.flatMap { (FoodLexicon.plantStems[$0] ?? "").split(separator: " ").map { FoodWords.fold(String($0)) } }
        let plantCompounds = Set(tokens.indices.filter { index in plantStems.contains { tokens[index].text.hasPrefix($0) } })
        let animalPatterns = codes.flatMap { FoodWords.patterns(FoodLexicon.animals[$0] ?? "") }.sorted { $0.count > $1.count }
        func isAnimal(_ index: Int) -> Bool {
            animalPatterns.contains { pattern in FoodWords.fits(pattern[0], tokens[index].text) }
        }
        for pattern in animalPatterns {
            let isCompound: Bool = pattern[0].hasPrefix("*")
            while let range = FoodWords.find(pattern, in: tokens, used: isCompound ? used.union(plantCompounds) : used) {
                if negated(range.lowerBound) {
                    used.formUnion(range)
                    skipped.formUnion(range)
                } else if plants.isPlant(range, in: tokens, used: used, links: links, small: small, isAnimal: isAnimal) {
                    // Pflanzlicher Ersatz ohne eigenen Eintrag („vegane Butter“): nicht tierisch, aber auch nicht gerechnet.
                    used.formUnion(range)
                    open.formUnion(range)
                } else {
                    used.formUnion(range)
                    skipped.formUnion(range)
                    animals.append((range.map { tokens[$0].original }.joined(separator: " "), range.lowerBound))
                }
            }
        }

        // Im Deutschen beginnen Lebensmittel groß; „frisch gebraten“ ist dann nichts Vergessenes.
        let hasSmall = tokens.contains { $0.original.first?.isLowercase == true }
        let hasCapital = tokens.contains { $0.original.first?.isUppercase == true }
        var unknown: [String] = []
        for (index, token) in tokens.enumerated() {
            guard !used.contains(index) || open.contains(index), !skipped.contains(index) else { continue }
            // Ein Zusatz, der zu keinem Drink gehört, wird genannt statt still übergangen.
            if drinkExtras.isExtra(index, in: tokens), !negated(index) {
                if !unknown.contains(token.original) { unknown.append(token.original) }
                continue
            }
            guard token.text.count >= 3, !token.text.contains(where: \.isNumber), !small.contains(token.text), !negated(index) else { continue }
            if language == "de", hasSmall, hasCapital, token.original.first?.isUppercase != true { continue }
            if plantWords.contains(where: { $0.hasPrefix("vega") || $0.hasPrefix("wega") ? FoodWords.fits($0, token.text) : false }) { continue }
            if !unknown.contains(token.original) { unknown.append(token.original) }
        }
        return SentenceReading(foods: found.sorted { $0.position < $1.position }.map(\.food),
                               animals: animals.sorted { $0.position < $1.position }.map(\.word), unknown: unknown)
    }
}
