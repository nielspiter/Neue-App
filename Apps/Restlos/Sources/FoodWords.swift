import Foundation
import PhotoCore

/// Wortgenauer Abgleich von Lebensmitteln. Früher wurden Wortteile verglichen: „Ei“ steckte in „Reis“ und „Weißwein“,
/// „ente“ in „al dente“, „Milch“ in „Hafermilch“. Jetzt zählen ganze Wörter; nur in Sprachen mit zusammengesetzten
/// Wörtern (Deutsch, Niederländisch, Englisch) auch Anfang und Ende („Thunfisch“, „Sojajoghurt“), mit Ausnahmen für
/// Pflanzliches und Fehlfreunde. Die Suchwörter liegen in `Resources/FoodWords.json`.
/// Die Regeln sind in Python nachgebaut und an über 100 Alltagsbeispielen geprüft; die Tests stehen in RestlosTests.
enum FoodWords {
    /// Kleinbuchstaben ohne Akzente, ß als ss.
    static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "ß", with: "ss")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Satzzeichen trennen Abschnitte: Nachbarwörter zählen nur innerhalb eines Abschnitts („Reis, Milch“ ≠ „Reismilch“).
    static let separators: Set<Character> = [",", ";", ".", ":", "(", ")", "[", "]", "/", "!", "?", "\n", "\t", "&", "+", "\""]

    /// Abschnitte aus Wörtern. Bindestriche bleiben im Wort („Soja-Joghurt“), Ziffern und Apostrophe trennen.
    static func segments(_ text: String) -> [[String]] {
        var result: [[String]] = []
        var segment: [String] = []
        var word = ""
        func flushWord() {
            let trimmed = word.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
            if !trimmed.isEmpty { segment.append(trimmed) }
            word = ""
        }
        for character in normalized(text) {
            if character.isLetter || character == "-" {
                word.append(character)
                continue
            }
            flushWord()
            if separators.contains(character) {
                if !segment.isEmpty { result.append(segment) }
                segment = []
            }
        }
        flushWord()
        if !segment.isEmpty { result.append(segment) }
        return result
    }

    /// Suchwort in derselben Form wie die Wörter eines Textes („jaune d'oeuf“ → „jaune d oeuf“).
    static func key(_ text: String) -> String {
        segments(text).flatMap { $0 }.joined(separator: " ")
    }

    /// Endungen, die ein Suchwort mit höchstens drei Buchstaben haben darf („ei“ → „eier“, „eiern“; „egg“ → „eggs“).
    /// Längere Wörter mit „ei“ darin („Reis“, „Weißwein“, „einweichen“) zählen nie.
    static let shortEndings = ["er", "s", "ern"]
    /// Endungen hinter einem Suchwort am Wortende („Thunfisch“, „Spiegeleiern“).
    static let tailEndings = ["", "n", "en", "e", "er", "s", "es"]
}

// MARK: Daten aus FoodWords.json

struct FoodWordData: Decodable {
    struct Group: Decodable {
        var keys: [String]
        var exempt: [String]?
        var exemptKeys: [String]?
        var markers: [String]?
        var allergyMarkers: [String]?
        var falseFriends: [String]?
    }

    struct Language: Decodable {
        var also: [String]?
        var falseFriends: [String]?
        var startOnly: [String]?
        var exact: [String]?
        var groups: [String: Group]
    }

    var compound: [String]
    var prepositions: [String]
    var none: [String]
    var lang: [String: Language]

    static let bundled: FoodWordData? = {
        guard let url = Bundle.main.url(forResource: "FoodWords", withExtension: "json"),
              let raw = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(FoodWordData.self, from: raw)
    }()
}

/// Suchwörter einer Sprache, fertig aufbereitet.
struct FoodLexicon {
    struct Group {
        var keys: [String] = []
        var exempt: [String] = []
        var exemptKeys: Set<String> = []
        var markers: [String] = []
        var allergyMarkers: [String] = []
        var falseFriends: [String] = []
    }

    struct Hit: Equatable {
        let key: String
        /// Harmlos gemacht durch Pflanzliches oder ein Beiwort („Hafermilch“, „lait de coco“, „veganer Käse“).
        let exempted: Bool
        /// Das Wort ist das Suchwort selbst (kein zusammengesetztes Wort): „Milch“, nicht „Kuhmilch“.
        let bare: Bool
    }

    let language: String
    let compound: Bool
    let prepositions: Set<String>
    let noneWords: Set<String>
    private(set) var falseFriends: [String] = []
    private(set) var startOnly: Set<String> = []
    private(set) var exact: Set<String> = []
    private(set) var groups: [String: Group] = [:]

    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private static let built: [String: FoodLexicon] = {
        var all: [String: FoodLexicon] = [:]
        for code in supported { all[code] = FoodLexicon(language: code, data: FoodWordData.bundled) }
        return all
    }()

    /// Sprache der Rezepte (die KI schreibt in der Sprache des iPhones). Andere Sprachen: keine Suchwörter, dann gilt nur
    /// die Liste `animal_products` der KI.
    static func forLanguage(_ language: String) -> FoodLexicon {
        built[language] ?? FoodLexicon(language: language, data: nil)
    }

    /// Wurde die Datei gefunden? (Test: ohne Datei gäbe es still keine Prüfung.)
    static var isLoaded: Bool { FoodWordData.bundled != nil }

    init(language: String, data: FoodWordData?) {
        self.language = language
        compound = data?.compound.contains(language) ?? false
        prepositions = Set((data?.prepositions ?? []).map(FoodWords.key))
        noneWords = Set((data?.none ?? []).map(FoodWords.normalized))
        guard let data, let entry = data.lang[language] else { return }
        var merged: [String: Group] = [:]
        for code in [language] + (entry.also ?? []) {
            guard let item = data.lang[code] else { continue }
            falseFriends += (item.falseFriends ?? []).map(FoodWords.key)
            startOnly.formUnion((item.startOnly ?? []).map(FoodWords.key))
            exact.formUnion((item.exact ?? []).map(FoodWords.key))
            for (name, source) in item.groups {
                var group = merged[name] ?? Group()
                group.keys += source.keys.map(FoodWords.key)
                group.exempt += (source.exempt ?? []).map(FoodWords.key)
                group.exemptKeys.formUnion((source.exemptKeys ?? []).map(FoodWords.key))
                group.markers += (source.markers ?? []).map(FoodWords.key)
                group.allergyMarkers += (source.allergyMarkers ?? []).map(FoodWords.key)
                group.falseFriends += (source.falseFriends ?? []).map(FoodWords.key)
                merged[name] = group
            }
        }
        // Längere Suchwörter zuerst („haselnuss“ vor „nuss“), bei gleicher Länge alphabetisch: immer dasselbe Ergebnis.
        for name in Array(merged.keys) {
            let unique = Set(merged[name]?.keys ?? []).filter { !$0.isEmpty }
            merged[name]?.keys = unique.sorted { $0.count != $1.count ? $0.count > $1.count : $0 < $1 }
        }
        groups = merged
    }

    func wordMatches(_ token: String, _ key: String, compound: Bool) -> Bool {
        if token == key { return true }
        if key.count <= 3 { return FoodWords.shortEndings.contains { token == key + $0 } }
        if exact.contains(key) { return false }
        if compound {
            if token.hasPrefix(key) { return true }
            if startOnly.contains(key) { return false }
            return FoodWords.tailEndings.contains { ending in
                let tail = key + ending
                return token.count > tail.count && token.hasSuffix(tail)
            }
        }
        return token.hasPrefix(key) && token.count - key.count <= 3
    }

    func phrase(_ phrase: String, at index: Int, in segment: [String]) -> Bool {
        let parts = phrase.split(separator: " ").map(String.init)
        guard !parts.isEmpty, index + parts.count <= segment.count else { return false }
        return parts.indices.allSatisfy { wordMatches(segment[index + $0], parts[$0], compound: false) }
    }

    func isFalseFriend(_ segment: [String], _ index: Int, extra: [String]) -> Bool {
        let token = segment[index]
        for friend in falseFriends + extra {
            if friend.contains(" ") {
                if phrase(friend, at: index, in: segment) { return true }
            } else if token == friend || token.hasSuffix(friend) || (friend.count >= 6 && token.hasPrefix(friend)) {
                return true
            }
        }
        return false
    }

    private func startsWithAny(_ word: String, _ prefixes: [String]) -> Bool {
        prefixes.contains { !$0.isEmpty && word.hasPrefix($0) }
    }

    /// Macht ein Nachbarwort oder der Wortanfang den Treffer harmlos?
    func isExempt(_ segment: [String], _ index: Int, key: String, group: Group, allergy: Bool) -> Bool {
        let token = segment[index]
        let plant = group.exempt
        let markers = group.markers + (allergy ? group.allergyMarkers : [])
        let eligible = group.exemptKeys.isEmpty || group.exemptKeys.contains(key)
        let keyParts = key.split(separator: " ").map(String.init)
        let head = keyParts.first ?? key
        if !token.hasPrefix(head) {
            if eligible && startsWithAny(token, plant) { return true }
            if startsWithAny(token, markers) { return true }
        }
        if index > 0 {
            let previous = segment[index - 1]
            if (eligible && startsWithAny(previous, plant)) || startsWithAny(previous, markers) { return true }
        }
        let next = index + keyParts.count
        if next < segment.count {
            let following = segment[next]
            if startsWithAny(following, markers) { return true }
            if prepositions.contains(following), next + 1 < segment.count {
                let afterPreposition = segment[next + 1]
                if (eligible && startsWithAny(afterPreposition, plant)) || startsWithAny(afterPreposition, markers) { return true }
            }
        }
        return false
    }

    /// Alle Treffer einer Gruppe („gluten“, „meat“ …) in einem Text.
    func scan(_ text: String, group name: String, allergy: Bool) -> [Hit] {
        guard let group = groups[name] else { return [] }
        var hits: [Hit] = []
        for segment in FoodWords.segments(text) {
            for index in segment.indices {
                if isFalseFriend(segment, index, extra: group.falseFriends) { continue }
                let token = segment[index]
                for key in group.keys {
                    if key.contains(" ") {
                        guard phrase(key, at: index, in: segment) else { continue }
                    } else {
                        guard wordMatches(token, key, compound: compound) else { continue }
                    }
                    let head = key.split(separator: " ").first.map(String.init) ?? key
                    let bare = token == head || (token.hasPrefix(key) && token.count - key.count <= 2)
                    hits.append(Hit(key: key, exempted: isExempt(segment, index, key: key, group: group, allergy: allergy), bare: bare))
                    break
                }
            }
        }
        return hits
    }

    /// Echte Treffer: in den Zutaten jeder nicht harmlose; in Titel und Schritten ohne bloßen Rückbezug auf eine
    /// harmlose Zutat („Hafermilch“ in den Zutaten, „die Milch erwärmen“ im Schritt).
    func found(parts: [String], texts: [String], groups names: [String], allergy: Bool) -> (parts: [String], words: [String]) {
        var realParts: [String] = []
        var exemptedKeys = Set<String>()
        var realKeys = Set<String>()
        for part in parts {
            var hit = false
            for name in names {
                for match in scan(part, group: name, allergy: allergy) {
                    if match.exempted {
                        exemptedKeys.insert(match.key)
                    } else {
                        realKeys.insert(match.key)
                        hit = true
                    }
                }
            }
            if hit { realParts.append(part) }
        }
        var words: [String] = []
        for text in texts {
            for name in names {
                for match in scan(text, group: name, allergy: allergy) where !match.exempted {
                    if match.bare && exemptedKeys.contains(match.key) && !realKeys.contains(match.key) { continue }
                    words.append(match.key)
                }
            }
        }
        return (realParts, words)
    }

    func isNoneWord(_ text: String) -> Bool {
        noneWords.contains(FoodWords.normalized(text))
    }
}

// MARK: Ernährung und Allergie

/// Prüfung auf dem Gerät: Enthält ein Rezept etwas, das der Nutzer nicht verträgt?
/// Ergänzt die Anweisung an die KI, ersetzt aber nicht das eigene Prüfen der Packung.
enum AllergyCheck {
    static let groups: [String: [String]] = ["gluten": ["gluten"], "lactose": ["lactose"], "nuts": ["nuts"], "eggs": ["eggs"], "fish": ["fish"]]

    /// Welche der Allergien (Schlüssel wie "gluten") könnten im Rezept stecken?
    static func hits(in idea: RecipeIdea, allergies: [String], language: String = AppLanguage.current) -> [String] {
        let lexicon = FoodLexicon.forLanguage(language)
        return allergies.filter { allergy in
            let result = lexicon.found(parts: idea.uses + idea.missing, texts: [idea.title] + idea.steps,
                                       groups: groups[allergy] ?? [], allergy: true)
            return !result.parts.isEmpty || !result.words.isEmpty
        }
    }
}

/// Prüft Rezepte auf dem iPhone gegen die Ernährungsweise (vegan, vegetarisch). Die KI hält sich nicht immer
/// daran (Testfoto: Joghurt bei „vegan“), deshalb wird hier doppelt geprüft (Messlatte A12). Dazu zählt die eigene
/// Liste der KI (`animal_products`), damit auch Sprachen und Wörter ohne Suchwort abgedeckt sind.
enum DietCheck {
    static func groups(for diet: String?) -> [String] {
        switch diet {
        case "vegan": return ["meat", "fish", "lactose", "eggs", "otherAnimal"]
        case "vegetarian": return ["meat", "fish"]
        default: return []
        }
    }

    /// Zutaten im Rezept, die nicht zur Ernährungsweise passen ("vegan", "vegetarian").
    static func conflicts(in idea: RecipeIdea, diet: String?, language: String = AppLanguage.current) -> [String] {
        let names = groups(for: diet)
        guard !names.isEmpty else { return [] }
        let lexicon = FoodLexicon.forLanguage(language)
        let result = lexicon.found(parts: idea.uses + idea.missing, texts: idea.steps, groups: names, allergy: false)
        var found = result.parts
        // Auch in den Schritten („mit etwas Butter verfeinern“); dort wird das gefundene Wort genannt.
        for word in result.words where !found.contains(where: { $0 == word || Pantry.matches(word, $0) }) { found.append(word) }
        for entry in idea.animalProducts {
            let text = entry.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, !lexicon.isNoneWord(text) else { continue }
            let hits = names.flatMap { lexicon.scan(text, group: $0, allergy: false) }
            let real = hits.contains { !$0.exempted }
            // Vegan: Was die KI selbst als tierisch nennt, zählt, außer es ist erkennbar pflanzlich („Hafermilch“).
            // Vegetarisch: nur Fleisch und Fisch (Eier, Milch und Honig sind erlaubt).
            let conflict = diet == "vegan" ? (real || hits.isEmpty) : real
            if conflict && !found.contains(where: { Pantry.matches(text, $0) }) { found.append(text) }
        }
        return found
    }
}

/// Ein Rezept wird nur gezeigt, wenn es zur Ernährung und zu den Allergien passt.
enum RecipeSafety {
    static func isSafe(_ idea: RecipeIdea, diet: String?, allergies: [String], language: String = AppLanguage.current) -> Bool {
        DietCheck.conflicts(in: idea, diet: diet, language: language).isEmpty
            && AllergyCheck.hits(in: idea, allergies: allergies, language: language).isEmpty
    }

    /// Antworten aus dem Fragebogen.
    static func profile(_ answers: OnboardingAnswers = OnboardingStore.load()) -> (diet: String?, allergies: [String]) {
        (answers["diet"], answers.list("allergies").filter { $0 != "none" })
    }
}
