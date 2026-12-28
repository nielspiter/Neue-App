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

    /// Muster aus ganzen Wörtern; ein Stern am Ende steht für jede Endung („linsen*“ trifft auch „Linsensuppe“).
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
        part.hasSuffix("*") ? word.hasPrefix(part.dropLast()) : word == part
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

    /// „vegane Butter“, „lait de coco“: ein pflanzliches Wort direkt daneben, auch mit „de“ dazwischen.
    static func isPlantVersion(_ range: Range<Int>, in tokens: [Token], words: [String], links: Set<String>) -> Bool {
        func isPlant(_ index: Int) -> Bool { words.contains { fits($0, tokens[index].text) } }
        let before = range.lowerBound - 1
        if before >= 0, !tokens[range.lowerBound].afterBreak, isPlant(before) { return true }
        var after = range.upperBound
        for _ in 0..<3 {
            guard after < tokens.count, !tokens[after].afterBreak else { return false }
            if isPlant(after) { return true }
            guard links.contains(tokens[after].text) else { return false }
            after += 1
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

        // Längere Treffer zuerst: „Hafermilch“ vor „Hafer“, „Süßkartoffel“ vor „Kartoffel“.
        for (food, pattern) in FoodLexicon.sorted(codes) {
            while let range = FoodWords.find(pattern, in: tokens, used: used) {
                used.formUnion(range)
                guard !negated(range.lowerBound), !found.contains(where: { $0.food.id == food.id }) else { continue }
                found.append((food, range.lowerBound))
            }
        }

        var animals: [(word: String, position: Int)] = []
        let plantWords = codes.flatMap { (FoodLexicon.plantWords[$0] ?? "").split(separator: " ").map { FoodWords.fold(String($0)) } }
        let animalPatterns = codes.flatMap { FoodWords.patterns(FoodLexicon.animals[$0] ?? "") }.sorted { $0.count > $1.count }
        for pattern in animalPatterns {
            while let range = FoodWords.find(pattern, in: tokens, used: used) {
                if negated(range.lowerBound) {
                    used.formUnion(range)
                    skipped.formUnion(range)
                } else if FoodWords.isPlantVersion(range, in: tokens, words: plantWords, links: links) {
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

        let ordinary = words(FoodLexicon.ordinary).union(links).union(negations)
        // Im Deutschen beginnen Lebensmittel groß; „frisch gebraten“ ist dann nichts Vergessenes.
        let hasSmall = tokens.contains { $0.original.first?.isLowercase == true }
        let hasCapital = tokens.contains { $0.original.first?.isUppercase == true }
        var unknown: [String] = []
        for (index, token) in tokens.enumerated() {
            guard !used.contains(index) || open.contains(index), !skipped.contains(index) else { continue }
            guard token.text.count >= 3, !token.text.contains(where: \.isNumber), !ordinary.contains(token.text), !negated(index) else { continue }
            if language == "de", hasSmall, hasCapital, token.original.first?.isUppercase != true { continue }
            if plantWords.contains(where: { $0.hasPrefix("vega") || $0.hasPrefix("wega") ? FoodWords.fits($0, token.text) : false }) { continue }
            if !unknown.contains(token.original) { unknown.append(token.original) }
        }
        return SentenceReading(foods: found.sorted { $0.position < $1.position }.map(\.food),
                               animals: animals.sorted { $0.position < $1.position }.map(\.word), unknown: unknown)
    }
}
