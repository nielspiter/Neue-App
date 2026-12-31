import Foundation
import PhotoCore

/// Wortgenauer Abgleich von Lebensmitteln. Früher wurden Wortteile verglichen: „Ei“ steckte in „Reis“ und „Weißwein“,
/// „ente“ in „al dente“, „Milch“ in „Hafermilch“. Jetzt zählen ganze Wörter; nur in Sprachen mit zusammengesetzten
/// Wörtern (Deutsch, Niederländisch, Englisch) auch Anfang und Ende („Thunfisch“, „Sojajoghurt“), mit Ausnahmen für
/// Pflanzliches und Fehlfreunde. Die Suchwörter liegen in `Resources/FoodWords.json`.
/// Die Regeln sind in Python nachgebaut und an über 100 Alltagsbeispielen geprüft; die Tests stehen in RestlosTests.
enum FoodWords {
    /// Kleinbuchstaben ohne Akzente, ß als ss, œ als oe und æ als ae („œufs“ = „oeufs“, „cœur de bœuf“ = „coeur de boeuf“).
    /// Die Ligaturen sind keine Akzente: `folding` lässt sie stehen, deshalb eigens ersetzt.
    static func normalized(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "Œ", with: "oe")
            .replacingOccurrences(of: "æ", with: "ae")
            .replacingOccurrences(of: "Æ", with: "ae")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Satzzeichen trennen Abschnitte: Nachbarwörter zählen nur innerhalb eines Abschnitts („Reis, Milch“ ≠ „Reismilch“).
    static let separators: Set<Character> = [",", ";", ".", ":", "(", ")", "[", "]", "/", "!", "?", "\n", "\t", "&", "+", "\""]

    /// Ein Abschnitt mit dem Satzzeichen, das ihn beendet (`nil` am Textende). „Nudeln (glutenfrei)“: „nudeln“ endet mit „(“.
    struct Piece {
        var words: [String]
        var end: Character?
    }

    /// Abschnitte aus Wörtern. Bindestriche bleiben im Wort („Soja-Joghurt“), Ziffern und Apostrophe trennen.
    /// Lauf 8 (U8): `fold: false` lässt die Akzente stehen (nur klein geschrieben), mit denselben Wortgrenzen: So lässt
    /// sich „pâté“ (Pastete) von „pâte“ (Teig) und „Brät“ von „braten“ unterscheiden (`accentKeys`).
    static func pieces(_ text: String, fold: Bool = true) -> [Piece] {
        var result: [Piece] = []
        var segment: [String] = []
        var word = ""
        func flushWord() {
            let trimmed = word.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
            if !trimmed.isEmpty { segment.append(trimmed) }
            word = ""
        }
        let source: String = fold ? normalized(text) : text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        for character in source {
            if character.isLetter || character == "-" {
                word.append(character)
                continue
            }
            flushWord()
            if separators.contains(character) {
                if !segment.isEmpty { result.append(Piece(words: segment, end: character)) }
                segment = []
            }
        }
        flushWord()
        if !segment.isEmpty { result.append(Piece(words: segment, end: nil)) }
        return result
    }

    /// Nur die Wörter der Abschnitte (`pieces`).
    static func segments(_ text: String) -> [[String]] {
        var result: [[String]] = []
        for piece: Piece in pieces(text) { result.append(piece.words) }
        return result
    }

    /// Suchwort in derselben Form wie die Wörter eines Textes („jaune d'oeuf“ → „jaune d oeuf“).
    static func key(_ text: String) -> String {
        segments(text).flatMap { $0 }.joined(separator: " ")
    }

    /// Das Wort im Originaltext zu einem Wort aus `segments` („speckwurfel“ → „Speckwürfel“): so stehen Treffer in
    /// Hinweisen und im Auftrag an die KI wie im Rezept, nicht klein geschrieben.
    static func original(_ token: String, in text: String) -> String {
        var candidates: [String] = []
        var word = ""
        for character in text {
            if character.isLetter || character == "-" {
                word.append(character)
            } else {
                if !word.isEmpty { candidates.append(word) }
                word = ""
            }
        }
        if !word.isEmpty { candidates.append(word) }
        for candidate in candidates {
            let trimmed = candidate.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
            if normalized(trimmed) == token { return trimmed }
        }
        return token
    }

    /// Endungen, die ein Suchwort mit höchstens drei Buchstaben haben darf („ei“ → „eier“, „eiern“; „egg“ → „eggs“).
    /// Längere Wörter mit „ei“ darin („Reis“, „Weißwein“, „einweichen“) zählen nie.
    static let shortEndings = ["er", "s", "ern"]
    /// Endungen hinter einem Suchwort am Wortende („Thunfisch“, „Spiegeleiern“).
    static let tailEndings = ["", "n", "en", "e", "er", "s", "es"]
    /// Endungen, die ein Wort aus `exact` haben darf („2 Eigelbe“, „3 Eiweiße“), außer es steht in `exactStrict`
    /// („hacken“ ist kein Hack, „wilde Kräuter“ kein Wild).
    static let exactEndings = ["e", "en", "s"]

    /// Lauf 10 (X4): Stelle eines Suchworts im Wort, in Zeichen: am Anfang, sonst das letzte Vorkommen.
    static func span(of key: String, in token: String) -> Range<Int>? {
        let characters: [Character] = Array(token)
        let keyCharacters: [Character] = Array(key)
        if token.hasPrefix(key) { return 0..<keyCharacters.count }
        guard let last: Int = occurrences(keyCharacters, in: characters).last else { return nil }
        return last..<(last + keyCharacters.count)
    }

    /// Lauf 10 (X2, X4): Alle Anfangsstellen von `needle` in `hay`.
    static func occurrences(_ needle: [Character], in hay: [Character]) -> [Int] {
        guard !needle.isEmpty, needle.count <= hay.count else { return [] }
        var result: [Int] = []
        for start: Int in 0...(hay.count - needle.count) where Array(hay[start..<(start + needle.count)]) == needle {
            result.append(start)
        }
        return result
    }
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
        /// Lauf 7 (S1): Fehlfreunde nur als ganzes Wort („Buchweizen“, „Buchweizenmehl“), nicht als Wortanfang: sonst
        /// blendete „buchweizen“ auch „Buchweizenbrot“ und „Buchweizen-Weizen-Mischbrot“ aus (Brot, Weizen = Gluten).
        var falseFriendWords: [String]?
        /// Lauf 7 (S3): Wendungen, die auch über ein Komma oder eine Klammer gelten („celery, 2 ribs“ = „celery ribs“).
        var falseFriendsAcross: [String]?
        /// Lauf 8 (U2): Suchwörter, die ein pflanzlicher Wortanfang nicht harmlos macht („Mandel-Pesto“ enthält meist Käse),
        /// nur ein Merkmal („veganes Pesto“).
        var strictKeys: [String]?
        /// Lauf 8 (U4, U8): Beiwörter, die nur dieses Suchwort harmlos machen („Gemüsebrühe“, „bouillon de légumes“,
        /// „Spinat-Ricotta-Maultaschen“), im Wort, daneben, nach einer Präposition oder in der Klammer danach.
        var keyMarkers: [String: [String]]?
        /// Lauf 8 (U8): Suchwörter, die nur als Hauptwort zählen (it „il macinato“, nicht „pepe macinato“): davor nichts oder
        /// ein Wort aus `nounLead`.
        var nounKeys: [String]?
        /// Lauf 8 (U8): Suchwörter, die nur mit Akzent zählen („pâté“, „Brät“), weil sie ohne Akzent etwas anderes sind.
        var accentKeys: [String]?
        /// Lauf 10 (X2): Suchwörter, die auch mitten im Wort zählen („Kräuterbutterbaguette“, „Vollmilchschokolade“), mit den
        /// pflanzlichen Wortanfängen direkt davor, die sie harmlos machen („Kokosmilchreis“, „Sojajoghurtdrink“).
        var middleKeys: [String: [String]]?
        /// Lauf 10 (X6): Wörter nach einem Wort aus `nounKeys`, die es zum Beiwort machen („Gehacktes Basilikum“).
        var nounStops: [String]?
    }

    struct Language: Decodable {
        var also: [String]?
        /// Lauf 8 (U5): Wörter aus `exact` und `ingredientOnly` der Sprachen unter `also`, die hier nicht gelten (en „toast“
        /// nur ganz; deutsch zählt auch „Vollkorntoast“).
        var notInherited: [String]?
        /// Lauf 8 (U6): bestimmte Artikel. „Die Milch erwärmen“ nach „Hafermilch“ ist ein Rückbezug, „1 EL Butter“ nach
        /// „Erdnussbutter“ nicht.
        var articles: [String]?
        /// Lauf 8 (U8): Wörter, die vor einem Wort aus `nounKeys` stehen dürfen („il“, „di“, „g“).
        var nounLead: [String]?
        var falseFriends: [String]?
        /// Lauf 6 (Q7): Wortanfänge, für die kein Fehlfreund gilt („panettone“ trotz „panetto“, „Buchweizennudeln“ trotz
        /// „Buchweizen“: Soba-Nudeln enthalten oft Weizen).
        var notFalseFriends: [String]?
        /// Lauf 6 (Q5): Suchwörter, die nur in den Zutaten zählen, nicht in Titel und Schritten („Eis“ ist dort meist
        /// Eiswürfel, „Töpfen“ ohne Umlaut „topfen“, pt „sirva gelado“ heißt „kalt servieren“).
        var ingredientOnly: [String]?
        var startOnly: [String]?
        var exact: [String]?
        var exactStrict: [String]?
        var groups: [String: Group]
    }

    var compound: [String]
    var prepositions: [String]
    /// Lauf 8 (U8): Präpositionen für „mit“ („poulet au soja“ ist Hähnchen mit Sojasauce, „steak de soja“ ist aus Soja).
    var withPrepositions: [String]?
    /// Lauf 8 (U7): „und“, „mit“, „ohne“: Ein Merkmal zwei Wörter davor gilt nicht über diese Wörter hinweg.
    var linkWords: [String]?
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
        var falseFriendWords: Set<String> = []
        var falseFriendsAcross: [String] = []
        var strictKeys: Set<String> = []
        var keyMarkers: [String: [String]] = [:]
        var nounKeys: Set<String> = []
        /// Suchwort (ohne Akzent) → Schreibweise mit Akzent, klein („pate“ → „pâté“).
        var accentKeys: [String: String] = [:]
        /// Lauf 10 (X2): Suchwort → pflanzliche Wortanfänge direkt davor („milch“ → „kokos“, „soja“ …).
        var middleKeys: [String: [String]] = [:]
        var nounStops: [String] = []
    }

    struct Hit: Equatable {
        let key: String
        /// Harmlos gemacht durch Pflanzliches oder ein Beiwort („Hafermilch“, „lait de coco“, „veganer Käse“).
        var exempted: Bool
        /// Das Wort ist das Suchwort selbst (kein zusammengesetztes Wort): „Milch“, nicht „Kuhmilch“.
        let bare: Bool
        /// Das gefundene Wort in Originalschreibweise („Speck“, nicht „speck“).
        var word: String = ""
        /// Lauf 8 (U6): Ein bestimmter Artikel steht davor („die Milch“), das Wort kann auf eine Zutat zurückverweisen.
        var afterArticle: Bool = false
        /// Lauf 8 (U8): Suchwort mit eigenen Beiwörtern (`keyMarkers`, „Brühe“): im Schritt meist die Brühe der Zutaten.
        var referable: Bool = false
        /// Lauf 9 (W1): Nur ein Merkmal macht harmlos („Nudeln (glutenfrei)“, „Sahne (vegan)“), kein pflanzliches
        /// Nachbarwort („peanut butter“, „lait de coco“, „Kokos-Milch“).
        var byMarker: Bool = false
        /// Lauf 13 (AA4, AA6): Harmlos durch ein eigenes Beiwort am ganzen Wort („Puten-Schnitzel“, „Soja-Pudding“): Die
        /// Bindestrich-Teile („Schnitzel“) zählen für dieses Suchwort dann nicht mehr einzeln.
        var byKeyMarker: Bool = false
    }

    let language: String
    let compound: Bool
    let prepositions: Set<String>
    let withPrepositions: Set<String>
    let linkWords: Set<String>
    let noneWords: Set<String>
    private(set) var articles: Set<String> = []
    private(set) var nounLead: Set<String> = []
    private(set) var falseFriends: [String] = []
    private(set) var notFalseFriends: [String] = []
    private(set) var ingredientOnly: Set<String> = []
    private(set) var startOnly: Set<String> = []
    private(set) var exact: Set<String> = []
    private(set) var exactStrict: Set<String> = []
    private(set) var groups: [String: Group] = [:]
    /// Alle Gruppen ohne die Allergien aus `AllergyCheck.wordOnly`.
    private(set) var pantryGroups: [Group] = []

    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private static let built: [String: FoodLexicon] = {
        var all: [String: FoodLexicon] = [:]
        for code in supported { all[code] = FoodLexicon(language: code, data: FoodWordData.bundled) }
        return all
    }()

    /// Sprache der Rezepte (die KI schreibt in der Sprache des iPhones). Andere Sprachen (z. B. Schwedisch): englische
    /// Suchwörter, damit die Allergieprüfung nie still wegfällt; dazu zählt die Liste `animal_products` der KI.
    static func forLanguage(_ language: String) -> FoodLexicon {
        built[language] ?? built["en"] ?? FoodLexicon(language: "en", data: FoodWordData.bundled)
    }

    /// Wurde die Datei gefunden? (Test: ohne Datei gäbe es still keine Prüfung.)
    static var isLoaded: Bool { FoodWordData.bundled != nil }

    init(language: String, data: FoodWordData?) {
        self.language = language
        compound = data?.compound.contains(language) ?? false
        prepositions = Set((data?.prepositions ?? []).map(FoodWords.key))
        withPrepositions = Set((data?.withPrepositions ?? []).map(FoodWords.key))
        linkWords = Set((data?.linkWords ?? []).map(FoodWords.key))
        noneWords = Set((data?.none ?? []).map(FoodWords.normalized))
        guard let data, let entry = data.lang[language] else { return }
        var merged: [String: Group] = [:]
        let notInherited: Set<String> = Set((entry.notInherited ?? []).map(FoodWords.key))
        for code in [language] + (entry.also ?? []) {
            guard let item = data.lang[code] else { continue }
            let own: Bool = code == language
            falseFriends += (item.falseFriends ?? []).map(FoodWords.key)
            notFalseFriends += (item.notFalseFriends ?? []).map(FoodWords.key)
            let onlyIngredients: [String] = (item.ingredientOnly ?? []).map(FoodWords.key)
            ingredientOnly.formUnion(onlyIngredients.filter { own || !notInherited.contains($0) })
            startOnly.formUnion((item.startOnly ?? []).map(FoodWords.key))
            let exactWords: [String] = (item.exact ?? []).map(FoodWords.key)
            exact.formUnion(exactWords.filter { own || !notInherited.contains($0) })
            exactStrict.formUnion((item.exactStrict ?? []).map(FoodWords.key))
            articles.formUnion((item.articles ?? []).map(FoodWords.key))
            nounLead.formUnion((item.nounLead ?? []).map(FoodWords.key))
            for (name, source) in item.groups {
                var group = merged[name] ?? Group()
                group.keys += source.keys.map(FoodWords.key)
                group.exempt += (source.exempt ?? []).map(FoodWords.key)
                group.exemptKeys.formUnion((source.exemptKeys ?? []).map(FoodWords.key))
                group.markers += (source.markers ?? []).map(FoodWords.key)
                group.allergyMarkers += (source.allergyMarkers ?? []).map(FoodWords.key)
                group.falseFriends += (source.falseFriends ?? []).map(FoodWords.key)
                group.falseFriendWords.formUnion((source.falseFriendWords ?? []).map(FoodWords.key))
                group.falseFriendsAcross += (source.falseFriendsAcross ?? []).map(FoodWords.key)
                group.strictKeys.formUnion((source.strictKeys ?? []).map(FoodWords.key))
                group.nounKeys.formUnion((source.nounKeys ?? []).map(FoodWords.key))
                for (word, list) in source.keyMarkers ?? [:] {
                    let normalizedKey: String = FoodWords.key(word)
                    let extra: [String] = list.map(FoodWords.key)
                    group.keyMarkers[normalizedKey] = (group.keyMarkers[normalizedKey] ?? []) + extra
                }
                for word: String in source.accentKeys ?? [] {
                    group.accentKeys[FoodWords.key(word)] = word.lowercased()
                }
                for (word, list) in source.middleKeys ?? [:] {
                    let normalizedKey: String = FoodWords.key(word)
                    let cover: [String] = list.map(FoodWords.key)
                    group.middleKeys[normalizedKey] = (group.middleKeys[normalizedKey] ?? []) + cover
                }
                group.nounStops += (source.nounStops ?? []).map(FoodWords.key)
                merged[name] = group
            }
        }
        // Längere Suchwörter zuerst („haselnuss“ vor „nuss“), bei gleicher Länge alphabetisch: immer dasselbe Ergebnis.
        for name in Array(merged.keys) {
            let unique = Set(merged[name]?.keys ?? []).filter { !$0.isEmpty }
            merged[name]?.keys = unique.sorted { $0.count != $1.count ? $0.count > $1.count : $0 < $1 }
        }
        groups = merged
        pantryGroups = merged.filter { !AllergyCheck.wordOnly.contains($0.key) }.map { $0.value }
    }

    func wordMatches(_ token: String, _ key: String, compound: Bool) -> Bool {
        if token == key { return true }
        if key.count <= 3 { return FoodWords.shortEndings.contains { token == key + $0 } }
        if exact.contains(key) {
            guard !exactStrict.contains(key) else { return false }
            return FoodWords.exactEndings.contains { token == key + $0 }
        }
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

    /// Fehlfreund an dieser Stelle? Wendungen zählen für jedes ihrer Wörter („fijn gehakt“ schützt auch „gehakt“),
    /// Bindestriche zählen nicht („Rinderherz-Tomaten“ wie „Rinderherztomaten“).
    func isFalseFriend(_ segment: [String], _ index: Int, extra: [String], words: Set<String>) -> Bool {
        let token = segment[index]
        let forms = Set([token, token.replacingOccurrences(of: "-", with: "")])
        // Lauf 6 (Q7): Ausnahmen zuerst. Sonst blendete das Wort „panetto“ (Hefewürfel) als Wortanfang „panettone“ aus.
        for exception: String in notFalseFriends where forms.contains(where: { $0.hasPrefix(exception) }) { return false }
        // Lauf 7 (S1): nur ganze Wörter („buchweizen“, „buchweizenmehl“). „Buchweizen-Weizen-Mischbrot“ bleibt ein Treffer.
        if forms.contains(where: { words.contains($0) }) { return true }
        for friend in falseFriends + extra {
            if friend.contains(" ") {
                let count = friend.split(separator: " ").count
                for offset in 0..<count where index - offset >= 0 {
                    if phrase(friend, at: index - offset, in: segment) { return true }
                }
            } else if forms.contains(where: { $0 == friend || $0.hasSuffix(friend) || (friend.count >= 6 && $0.hasPrefix(friend)) }) {
                return true
            }
        }
        return false
    }

    /// Lauf 7 (S3): Wendung über ein Komma oder eine Klammer hinweg, wie Zutaten oft geschrieben werden: „celery, 2 ribs“
    /// ist „celery ribs“ (Selleriestangen). Nur Wendungen aus `falseFriendsAcross`, die mit dem letzten Wort des vorigen
    /// Abschnitts beginnen, und nur für die Wörter danach: „ribs, celery“ bleibt ein Treffer für „ribs“.
    func isFalseFriendAcross(previous: String, _ segment: [String], _ index: Int, friends: [String]) -> Bool {
        let joined: [String] = [previous] + segment
        for friend in friends where friend.contains(" ") {
            let count = friend.split(separator: " ").count
            if index <= count - 2 && phrase(friend, at: 0, in: joined) { return true }
        }
        return false
    }

    /// Ist das Wort ein Lebensmittel aus den Suchwörtern („noodles“, „Mozzarella“)? Für den Abgleich im Vorrat.
    /// Die Wörter aus `AllergyCheck.wordOnly` zählen hier nicht (`pantryGroups`): Der Abgleich bleibt, wie er war.
    func isFoodWord(_ word: String) -> Bool {
        pantryGroups.contains { group in
            group.keys.contains { !$0.contains(" ") && wordMatches(word, $0, compound: compound) }
        }
    }

    /// Lauf 13 (AC5): wie `isFoodWord`, aber ohne Suchwörter, die nur mit Akzent zählen: „brät“ ohne Akzent steckt in
    /// „anbraten“ („Gehacktes anbraten“ bleibt Fleisch).
    func isPlainFoodWord(_ word: String) -> Bool {
        pantryGroups.contains { group in
            group.keys.contains { !$0.contains(" ") && group.accentKeys[$0] == nil && wordMatches(word, $0, compound: compound) }
        }
    }

    private func startsWithAny(_ word: String, _ prefixes: [String]) -> Bool {
        prefixes.contains { !$0.isEmpty && word.hasPrefix($0) }
    }

    /// Macht ein Nachbarwort oder der Wortanfang den Treffer harmlos?
    func isExempt(_ segment: [String], _ index: Int, key: String, group: Group, allergy: Bool) -> Bool {
        let token = segment[index]
        let plant = group.exempt
        let markers = group.markers + (allergy ? group.allergyMarkers : [])
        // Lauf 8 (U2): `strictKeys` macht kein pflanzlicher Wortanfang harmlos („Mandel-Pesto“), nur ein Merkmal.
        let eligible = (group.exemptKeys.isEmpty || group.exemptKeys.contains(key)) && !group.strictKeys.contains(key)
        let keyParts = key.split(separator: " ").map(String.init)
        let head = keyParts.first ?? key
        if !token.hasPrefix(head) {
            if eligible && startsWithAny(token, plant) { return true }
            if startsWithAny(token, markers) { return true }
        }
        if index > 0 {
            let previous = segment[index - 1]
            if (eligible && startsWithAny(previous, plant)) || startsWithAny(previous, markers) { return true }
            // Lauf 8 (U7): Merkmal zwei Wörter davor, dazwischen nur ein Beiwort („vegane rote Currypaste“), kein „und“
            // und kein zweites Lebensmittel.
            if index >= 2 && startsWithAny(segment[index - 2], markers) && !linkWords.contains(previous) && !isFoodWord(previous) {
                return true
            }
        }
        let next = index + keyParts.count
        if next < segment.count {
            let following = segment[next]
            if startsWithAny(following, markers) { return true }
            if prepositions.contains(following), next + 1 < segment.count {
                let afterPreposition = segment[next + 1]
                // Lauf 8 (U8): „poulet au soja“ ist Hähnchen mit Sojasauce; nur „de“ („steak de soja“) nennt den Stoff.
                let plantAfter: Bool = eligible && !withPrepositions.contains(following) && startsWithAny(afterPreposition, plant)
                if plantAfter || startsWithAny(afterPreposition, markers) { return true }
            }
        }
        // Verneinung als Wendung aus zwei Wörtern: „pasta sin gluten“, „lait sans lactose“, „mleko bez laktozy“ danach,
        // „gluten free pasta“ davor. Zählt wie das Beiwort mit Bindestrich („sin-gluten“).
        if next + 1 < segment.count, isJoinedMarker(segment[next], segment[next + 1], markers) { return true }
        if index >= 2, isJoinedMarker(segment[index - 2], segment[index - 1], markers) { return true }
        return false
    }

    /// Lauf 9 (W1): Steht ein pflanzliches Wort am Treffer (Wortanfang, davor, nach „de“)? Dieselben Prüfungen wie in
    /// `isExempt`, ohne die Merkmale. Ist eins da, verweist ein bloßes Wort im Schritt nicht auf diese Zutat.
    func hasPlantNeighbor(_ segment: [String], _ index: Int, key: String, group: Group) -> Bool {
        let eligible: Bool = (group.exemptKeys.isEmpty || group.exemptKeys.contains(key)) && !group.strictKeys.contains(key)
        guard eligible else { return false }
        let token: String = segment[index]
        let keyParts: [String] = key.split(separator: " ").map(String.init)
        let head: String = keyParts.first ?? key
        if !token.hasPrefix(head) && isPlantWord(token, group: group) { return true }
        if index > 0 && isPlantWord(segment[index - 1], group: group) { return true }
        let next: Int = index + keyParts.count
        if next + 1 < segment.count && prepositions.contains(segment[next]) && !withPrepositions.contains(segment[next])
            && isPlantWord(segment[next + 1], group: group) {
            return true
        }
        return false
    }

    /// Lauf 10 (X3): Pflanzliches Wort, aber kein Merkmal. „glutenfrei“, „vegan“, „pflanzlich“, „dairy-free“ stehen auch
    /// unter `exempt`; als Merkmal gilt der Rückbezug im Schritt („glutenfreie Nudeln“ + „Nudeln kochen.“).
    func isPlantWord(_ word: String, group: Group) -> Bool {
        startsWithAny(word, group.exempt) && !startsWithAny(word, group.markers + group.allergyMarkers)
    }

    /// Zwei Wörter, mit Bindestrich verbunden, ergeben ein Beiwort mit Bindestrich („sin“ + „gluten“ = „sin-gluten“).
    func isJoinedMarker(_ first: String, _ second: String, _ markers: [String]) -> Bool {
        let joined: String = first + "-" + second
        return markers.contains { marker in marker.contains("-") && joined.hasPrefix(marker) }
    }

    /// Klammer nur aus Beiwörtern („(glutenfrei)“, „(sans gluten)“, „(vegan)“, „(laktosefrei)“)? Sie gilt für das Wort
    /// davor (Lauf 5, L2). Gegenprobe: „Nudeln (Weizen)“ bleibt ein Treffer.
    func isMarkerNote(_ words: [String], markers: [String]) -> Bool {
        guard !words.isEmpty else { return false }
        var index = 0
        while index < words.count {
            if startsWithAny(words[index], markers) {
                index += 1
            } else if index + 1 < words.count, isJoinedMarker(words[index], words[index + 1], markers) {
                index += 2
            } else {
                return false
            }
        }
        return true
    }

    /// Alle Treffer einer Gruppe („gluten“, „meat“ …) in einem Text.
    func scan(_ text: String, group name: String, allergy: Bool) -> [Hit] {
        scan(text, group: name, allergy: allergy, skipping: [])
    }

    /// Lauf 7 (S3): `skipping` lässt Suchwörter aus und sucht im selben Wort weiter. In Titel und Schritten fällt so nur
    /// „Buletten formen“ weg (`ingredientOnly`), „Rinderfrikadellen braten“ bleibt über „rind“ ein Treffer.
    func scan(_ text: String, group name: String, allergy: Bool, skipping: Set<String>) -> [Hit] {
        guard let group = groups[name] else { return [] }
        var hits: [Hit] = []
        let markers: [String] = group.markers + (allergy ? group.allergyMarkers : [])
        let pieces: [FoodWords.Piece] = FoodWords.pieces(text)
        let originals: [FoodWords.Piece] = group.accentKeys.isEmpty ? [] : FoodWords.pieces(text, fold: false)
        for (number, piece) in pieces.enumerated() {
            let segment: [String] = piece.words
            let opensNote: Bool = piece.end == Character("(")
            let note: [String] = opensNote && number + 1 < pieces.count ? pieces[number + 1].words : []
            var noted: Bool = !note.isEmpty && isMarkerNote(note, markers: markers)
            // Lauf 10 (P2): „Nudeln, glutenfrei“: Ein Abschnitt nur aus Merkmalen nach dem Komma gilt fürs Wort davor
            // (nicht für Beiwörter aus `keyMarkers`: „Brühe, Gemüse und Kartoffeln“ bleibt ein Treffer).
            if piece.end == Character(","), number + 1 < pieces.count, isMarkerNote(pieces[number + 1].words, markers: markers) {
                noted = true
            }
            // Gleiche Wortgrenzen mit und ohne Akzente; sonst (nie erwartet) zählt das Suchwort ohne Akzentprüfung.
            let originalWords: [String]? = number < originals.count && originals[number].words.count == segment.count
                ? originals[number].words : nil
            let previousEnd: Character? = number > 0 ? pieces[number - 1].end : nil
            let previousWord: String? = (previousEnd == Character(",") || previousEnd == Character("(")) ? pieces[number - 1].words.last : nil
            for index in segment.indices {
                if let previousWord, isFalseFriendAcross(previous: previousWord, segment, index, friends: group.falseFriendsAcross) { continue }
                let token: String = segment[index]
                var wholeKeys = Set<String>()
                let wholeFriend: Bool = isFalseFriend(segment, index, extra: group.falseFriends, words: group.falseFriendWords)
                if !wholeFriend, var hit = match(segment, index, group: group, allergy: allergy, noted: noted, note: note,
                                                skipping: skipping, original: originalWords?[index]) {
                    hit.word = FoodWords.original(token, in: text)
                    hits.append(hit)
                    // Lauf 13: auch ein über sein eigenes Beiwort harmloses ganzes Wort deckt seine Teile („Puten-Schnitzel“).
                    if !hit.exempted || hit.byKeyMarker { wholeKeys.insert(hit.key) }
                }
                // Lauf 8 (U1): Bindestrich-Teile einzeln, auch die Mitte („Spinat-Ricotta-Tortellini“, „Gemüse-Lachs-Lasagne“,
                // „Mais-Weizen-Tortillas“), mit den Teilen als Nachbarn („Soja-Joghurt“ bleibt harmlos). Ein Merkmal am Wort
                // gilt für alle Teile („vegetarische Spinat-Schinken-Röllchen“), Fehlfreunde auch über Teile hinweg.
                var parts: [String] = []
                for part: Substring in token.split(separator: Character("-")) where !part.isEmpty { parts.append(String(part)) }
                guard parts.count >= 2 else { continue }
                var originalParts: [String]? = nil
                if let originalToken: String = originalWords?[index] {
                    var list: [String] = []
                    for part: Substring in originalToken.split(separator: Character("-")) where !part.isEmpty { list.append(String(part)) }
                    if list.count == parts.count { originalParts = list }
                }
                let expanded: [String] = Array(segment[..<index]) + parts + Array(segment[(index + 1)...])
                let marked: Bool = isMarkedWord(segment, index, parts: parts, markers: markers)
                for offset in parts.indices {
                    let position: Int = index + offset
                    if isPartFalseFriend(parts, offset, group: group) { continue }
                    if isFalseFriend(expanded, position, extra: group.falseFriends, words: group.falseFriendWords) { continue }
                    guard var hit = match(expanded, position, group: group, allergy: allergy, noted: noted, note: note,
                                          skipping: skipping, original: originalParts?[offset]) else { continue }
                    if wholeKeys.contains(hit.key) { continue }
                    if marked {
                        if !hit.exempted { hit.byMarker = !hasPlantNeighbor(expanded, position, key: hit.key, group: group) }
                        hit.exempted = true
                    }
                    hit.word = FoodWords.original(token, in: text)
                    hits.append(hit)
                }
            }
        }
        return hits
    }

    /// Erstes passendes Suchwort an dieser Stelle (längere zuerst), mit allen Ausnahmen.
    func match(_ segment: [String], _ index: Int, group: Group, allergy: Bool, noted: Bool, note: [String],
               skipping: Set<String>, original: String?) -> Hit? {
        let token: String = segment[index]
        // Lauf 10 (X4): Ausgelassene Suchwörter (`ingredientOnly`) decken ihre Stelle im Wort: Im Titel „Apfelpfannkuchen“
        // zählt dann auch „kuchen“ darin nicht. „Rinderfrikadellen“ bleibt über „rind“ (außerhalb) ein Treffer.
        var skippedSpans: [Range<Int>] = []
        for skipped: String in skipping.sorted() where !skipped.contains(" ") && wordMatches(token, skipped, compound: compound) {
            if let span: Range<Int> = FoodWords.span(of: skipped, in: token) { skippedSpans.append(span) }
        }
        for key in group.keys where !skipping.contains(key) {
            var middle: Int? = nil
            if key.contains(" ") {
                guard phrase(key, at: index, in: segment) else { continue }
            } else {
                if !wordMatches(token, key, compound: compound) {
                    guard let position: Int = middlePosition(token, key: key, group: group) else { continue }
                    middle = position
                }
                var span: Range<Int>? = FoodWords.span(of: key, in: token)
                if let middle { span = middle..<(middle + key.count) }
                if let span, skippedSpans.contains(where: { $0.lowerBound <= span.lowerBound && span.upperBound <= $0.upperBound }) {
                    continue
                }
            }
            // Lauf 8 (U8): „pâté“ nur mit Akzent (nicht „pâtes“, „pâte“), „Brät“ nicht „braten“.
            if let accented: String = group.accentKeys[key], let original, !original.contains(accented) { continue }
            // Lauf 8 (U8): „macinato“ nur als Hauptwort („il macinato“), nicht „pepe macinato“.
            if group.nounKeys.contains(key) && index > 0 && !nounLead.contains(segment[index - 1]) { continue }
            // Lauf 10 (X6): „Gehacktes Basilikum“ ist gehacktes Kraut, kein Hackfleisch. Lauf 13 (AC5): jedes
            // Lebensmittel-Wort danach („gehackte Schalotten“, „gehackte Haselnüsse“): Liste `nounStops` oder ein Suchwort
            // einer Gruppe. Fleisch danach („Gehacktes Rind“) ist selbst ein Treffer.
            if group.nounKeys.contains(key) && index + 1 < segment.count {
                let following: String = segment[index + 1]
                if group.nounStops.contains(where: { wordMatches(following, $0, compound: true) }) || isPlainFoodWord(following) {
                    continue
                }
            }
            let head = key.split(separator: " ").first.map(String.init) ?? key
            // Lauf 8 (U1): Ein Bindestrich-Teil zählt wie das Wort allein („Joghurt-Bowl“ im Titel nach „Sojajoghurt“).
            var bare: Bool = token == head || (token.hasPrefix(key) && token.count - key.count <= 2)
                || token.split(separator: Character("-")).contains { String($0) == head }
            // Lauf 10 (X2): Mitten im Wort zählt nur der Rest ab dem Suchwort für die Nachbarprüfung („Dinkelmilchbrötchen“:
            // „dinkel“ macht die Milch nicht harmlos).
            var checked: [String] = segment
            if let middle {
                bare = false
                checked[index] = String(Array(token)[middle...])
            }
            var exempted: Bool = noted || isExempt(checked, index, key: key, group: group, allergy: allergy)
            let byMarker: Bool = exempted && !hasPlantNeighbor(checked, index, key: key, group: group)
            var byKeyMarker: Bool = false
            if !exempted, let extra: [String] = group.keyMarkers[key],
               hasKeyMarker(segment, index, key: key, extra: extra, note: note) {
                exempted = true
                byKeyMarker = true
            }
            let afterArticle: Bool = (index > 0 && articles.contains(segment[index - 1]))
                || (index > 1 && articles.contains(segment[index - 2]))
            var hit = Hit(key: key, exempted: exempted, bare: bare, word: token, afterArticle: afterArticle,
                          referable: group.keyMarkers[key] != nil, byMarker: byMarker)
            hit.byKeyMarker = byKeyMarker
            return hit
        }
        return nil
    }

    /// Lauf 10 (X2): Stelle eines Suchworts aus `middleKeys` mitten im Wort (nicht am Anfang, nicht am Ende): „Kräuter|butter|
    /// baguette“, „Voll|milch|schokolade“. Nicht, wenn ein Fehlfreund die Stelle deckt („Dosenbutterbohnen“) oder ein
    /// pflanzlicher Wortanfang direkt davor steht („Kokosmilchreis“). Wörter mit Bindestrich prüft `scan` Teil für Teil.
    func middlePosition(_ token: String, key: String, group: Group) -> Int? {
        guard let cover: [String] = group.middleKeys[key], compound, !token.contains("-"), token.count > key.count else { return nil }
        let characters: [Character] = Array(token)
        let keyCharacters: [Character] = Array(key)
        var friends: [[Character]] = []
        for friend: String in falseFriends + group.falseFriends where !friend.contains(" ") {
            let plain: String = friend.replacingOccurrences(of: "-", with: "")
            if !plain.isEmpty { friends.append(Array(plain)) }
        }
        for position: Int in FoodWords.occurrences(keyCharacters, in: characters) {
            guard position >= 1 && position + keyCharacters.count < characters.count else { continue }
            var covered: Bool = false
            for friend: [Character] in friends {
                for start: Int in FoodWords.occurrences(friend, in: characters)
                where start <= position && start + friend.count >= position + keyCharacters.count {
                    covered = true
                }
            }
            if covered { continue }
            let before: String = String(characters[0..<position])
            if cover.contains(where: { before.hasSuffix($0) }) { continue }
            return position
        }
        return nil
    }

    /// Lauf 8 (U4, U8): Beiwort nur für dieses Suchwort („Gemüsebrühe“, „vegetable stock“, „bouillon de légumes“,
    /// „Spinat-Ricotta-Maultaschen“, „Brühe (Gemüse)“).
    func hasKeyMarker(_ segment: [String], _ index: Int, key: String, extra: [String], note: [String]) -> Bool {
        let token: String = segment[index]
        var single: [String] = []
        for marker: String in extra where !marker.contains(" ") { single.append(marker) }
        // Lauf 13 (AA4, AA6): Beiwörter mit Bindestrich („puten-schnitzel“, „soja-pudding“) gelten für das ganze Wort; der
        // Bindestrich wird nicht weggelassen, denn „Mandel-Milchreis“ (Milchreis mit Mandeln) ist nicht „Mandelmilchreis“.
        var candidates: [String] = [token]
        for piece: Substring in token.split(separator: Character("-")) where !piece.isEmpty { candidates.append(String(piece)) }
        if index > 0 { candidates.append(segment[index - 1]) }
        let next: Int = index + key.split(separator: " ").count
        if next < segment.count {
            candidates.append(segment[next])
            if prepositions.contains(segment[next]) && next + 1 < segment.count { candidates.append(segment[next + 1]) }
        }
        candidates += note
        if candidates.contains(where: { startsWithAny($0, single) }) { return true }
        // Lauf 13 (AC3, AA6): Wendungen direkt nach dem Suchwort („Tatar von der Tomate“, „Pudding mit Hafermilch“);
        // „Tatar mit Tomaten“ bleibt ein Treffer (keine solche Wendung).
        for marker: String in extra where marker.contains(" ") && next < segment.count {
            if phrase(marker, at: next, in: segment) { return true }
        }
        return false
    }

    /// Lauf 8 (U1): Merkmal am ganzen Wort mit Bindestrich, an einem seiner Teile oder direkt daneben.
    func isMarkedWord(_ segment: [String], _ index: Int, parts: [String], markers: [String]) -> Bool {
        if startsWithAny(segment[index], markers) || parts.contains(where: { startsWithAny($0, markers) }) { return true }
        if index > 0 && startsWithAny(segment[index - 1], markers) { return true }
        if index + 1 < segment.count && startsWithAny(segment[index + 1], markers) { return true }
        if index + 2 < segment.count && isJoinedMarker(segment[index + 1], segment[index + 2], markers) { return true }
        if index >= 2 && isJoinedMarker(segment[index - 2], segment[index - 1], markers) { return true }
        return false
    }

    /// Lauf 8 (U1): Fehlfreund über mehrere Bindestrich-Teile („Burrata-Rinderherz-Tomaten“: „rinderherztomate“ deckt
    /// „rinderherz“), aber nur für die Teile, die er wirklich überdeckt („Lachs-Sole“: „sole“ deckt den Lachs nicht).
    func isPartFalseFriend(_ parts: [String], _ offset: Int, group: Group) -> Bool {
        var starts: [Int] = []
        var position: Int = 0
        for part: String in parts {
            starts.append(position)
            position += part.count
        }
        var single: [String] = []
        for friend: String in falseFriends + group.falseFriends where !friend.contains(" ") {
            single.append(friend.replacingOccurrences(of: "-", with: ""))
        }
        for first in 0...offset {
            for last in offset..<parts.count where last > first {
                let run: String = parts[first...last].joined()
                if notFalseFriends.contains(where: { run.hasPrefix($0) }) { continue }
                let partStart: Int = starts[offset] - starts[first]
                let partEnd: Int = partStart + parts[offset].count
                if group.falseFriendWords.contains(run) { return true }
                for friend: String in single {
                    if run == friend { return true }
                    if run.hasSuffix(friend) && partEnd > run.count - friend.count { return true }
                    if friend.count >= 6 && run.hasPrefix(friend) && partStart < friend.count { return true }
                }
            }
        }
        return false
    }

    /// Echte Treffer: in den Zutaten jeder nicht harmlose; im Titel ohne bloßen Rückbezug auf eine harmlose Zutat
    /// („Sojajoghurt“ in den Zutaten, Titel „Joghurt-Bowl“). Lauf 8 (U6): in den Schritten nur noch mit Artikel
    /// („die Milch erwärmen“ nach „Hafermilch“) oder bei Wörtern mit eigenen Beiwörtern („Brühe“ nach „Gemüsebrühe“);
    /// „1 EL Butter schmelzen“ nach „Erdnussbutter“ ist ein Treffer.
    func found(parts: [String], title: String?, texts: [String], groups names: [String], allergy: Bool)
        -> (parts: [String], words: [String])
    {
        var realParts: [String] = []
        var exemptedKeys = Set<String>()
        /// Harmlos gemachte Zutaten, die selbst das bloße Suchwort sind („Nudeln (glutenfrei)“): Der Schritt
        /// „Nudeln kochen.“ meint genau sie, auch ohne Artikel. „Erdnussbutter“ zählt nicht dazu (U6), Lauf 9 (W1) auch
        /// kein Suchwort mit pflanzlichem Nachbarwort („peanut butter“, „lait de coco“, „Soja-Joghurt“): nur mit Merkmal.
        var exemptedBareKeys = Set<String>()
        var realKeys = Set<String>()
        for part in parts {
            var hit = false
            for name in names {
                for match in scan(part, group: name, allergy: allergy) {
                    if match.exempted {
                        exemptedKeys.insert(match.key)
                        if match.bare && match.byMarker { exemptedBareKeys.insert(match.key) }
                    } else {
                        realKeys.insert(match.key)
                        hit = true
                    }
                }
            }
            if hit { realParts.append(part) }
        }
        var words: [String] = []
        var all: [(text: String, isTitle: Bool)] = []
        if let title { all.append((text: title, isTitle: true)) }
        for text: String in texts { all.append((text: text, isTitle: false)) }
        // Lauf 10 (X5): Harmloses aus dem Titel gilt auch in den Schritten („Vegane Sahnesoße“ + „Die Sahne unterrühren“).
        var titleHarmless = Set<String>()
        if let title {
            for name in names {
                for match: Hit in scan(title, group: name, allergy: allergy, skipping: ingredientOnly) where match.exempted {
                    titleHarmless.insert(match.key)
                }
            }
        }
        for entry in all {
            for name in names {
                // Lauf 6 (Q5): „Eis“, „Topfen“, „ijs“, „gelado“ nur in den Zutaten (`ingredientOnly`); Lauf 7: auch
                // Formwörter („Buletten formen“, „balletjes draaien“), „batter“, „dorada“ („hasta que esté dorada“).
                let matches: [Hit] = scan(entry.text, group: name, allergy: allergy, skipping: ingredientOnly)
                // Lauf 8 (U6): Auch eine im selben Satz genannte harmlose Zutat zählt („Gemüsebrühe angießen und die Brühe
                // aufkochen“).
                var harmless: Set<String> = exemptedKeys.union(titleHarmless)
                for match: Hit in matches where match.exempted { harmless.insert(match.key) }
                for match: Hit in matches where !match.exempted {
                    let onlyHarmless: Bool = match.bare && harmless.contains(match.key) && !realKeys.contains(match.key)
                    if onlyHarmless && (entry.isTitle || match.afterArticle || match.referable
                                        || exemptedBareKeys.contains(match.key)) { continue }
                    words.append(match.word.isEmpty ? match.key : match.word)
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
    /// Die Allergien, die man im Fragebogen wählen kann (Recipe.swift baut die Auswahl daraus). Dieselbe Liste steht im
    /// Proxy als erlaubte Werte von `allergens` (proxy/src/recipes/fridge.ts); der Proxy-Test liest diese Zeile.
    static let selectable: [String] = ["gluten", "lactose", "nuts", "eggs", "fish"]

    /// FM1: Weitere Allergene. Der veröffentlichte Proxy meldet sie noch nicht unter `allergens` (vorbereitet auf claude/proxy-sammel); bis dahin prüft die App sie nur mit Suchwörtern
    /// und sagt das (`isLimited`). „Nüsse“ schließt Erdnüsse weiter ein, „Fisch“ weiter die Meeresfrüchte.
    static let wordOnly: [String] = ["peanuts", "soy", "sesame", "crustaceans", "molluscs", "celery", "mustard"]

    /// Alles, was man wählen kann.
    static let choices: [String] = selectable + wordOnly

    static let groups: [String: [String]] = Dictionary(uniqueKeysWithValues: choices.map { ($0, [$0]) })

    static func hasWordOnly(_ allergies: [String]) -> Bool {
        allergies.contains { wordOnly.contains($0) }
    }

    /// Andere Schreibweisen, falls ein KI-Dienst das Schema nicht streng einhält („milk“ statt „lactose“).
    static let aliases: [String: String] = [
        "milk": "lactose", "dairy": "lactose", "egg": "eggs", "nut": "nuts", "peanut": "nuts", "peanuts": "nuts",
        "tree nuts": "nuts", "wheat": "gluten", "seafood": "fish", "shellfish": "fish", "crustaceans": "fish"
    ]

    /// Angaben der KI (`allergens`) als Schlüssel aus `choices`; Unbekanntes fällt weg, nichts doppelt.
    static func allergenKeys(_ values: [String]) -> [String] {
        var result: [String] = []
        for value: String in values {
            let word: String = FoodWords.normalized(value)
            // „peanuts“ zählt für die Gruppe „Nüsse“ und für sich selbst.
            for key: String in [aliases[word] ?? word, word] where choices.contains(key) && !result.contains(key) {
                result.append(key)
            }
        }
        return result
    }

    /// Allergien, die in der Liste `animal_products` der KI stehen können (Milch, Ei, Fisch).
    static let animalAllergies: Set<String> = ["lactose", "eggs", "fish", "crustaceans", "molluscs"]

    /// Welche der Allergien (Schlüssel wie "gluten") könnten im Rezept stecken? Drei Netze: die eigene Angabe der KI
    /// je Rezept (`allergens`, gilt in jeder Sprache, auch Schwedisch), die Suchwörter der Sprache und, für Milch, Ei und
    /// Fisch, die tierischen Zutaten laut KI (`animal_products`, Lauf 5, L1: „Parmesan“ dort, „Käse“ fehlt in den Zutaten).
    static func hits(in idea: RecipeIdea, allergies: [String], language: String = AppLanguage.current) -> [String] {
        let lexicon = FoodLexicon.forLanguage(language)
        let reported: [String] = allergenKeys(idea.allergens)
        let animal: [String] = idea.animalProducts.filter { !lexicon.isNoneWord($0) }
        return allergies.filter { allergy in
            if reported.contains(allergy) { return true }
            let extra: [String] = animalAllergies.contains(allergy) ? animal : []
            let result = lexicon.found(parts: idea.uses + idea.missing + extra, title: idea.title, texts: idea.steps,
                                       groups: groups[allergy] ?? [], allergy: true)
            return !result.parts.isEmpty || !result.words.isEmpty
        }
    }

    /// Nur eingeschränkt geprüft? Fehlt `allergens` in der Antwort (Proxy ohne das Feld, alte gespeicherte Rezepte), darf
    /// das nicht wie „keine Allergene“ aussehen. Lauf 5, L1: in jeder Sprache, nicht nur ohne Suchwörter, denn der
    /// veröffentlichte Proxy meldet `allergens` noch nicht; Suchwörter allein übersehen manches.
    static func isLimited(_ ideas: [RecipeIdea], allergies: [String]) -> Bool {
        guard !allergies.isEmpty, !ideas.isEmpty else { return false }
        return hasWordOnly(allergies) || ideas.contains { $0.allergensMissing }
    }

    /// Ältere Form mit Sprache (Tests, Aufrufer): Die Sprache ändert nur den Text (`limitedNote`), nicht ob der Hinweis kommt.
    static func isLimited(_ ideas: [RecipeIdea], allergies: [String], language: String) -> Bool {
        isLimited(ideas, allergies: allergies)
    }

    /// Text des Hinweises: In den acht Sprachen mit Suchwörtern „nur mit Suchwörtern geprüft“, sonst „keine Suchwörter“.
    /// `unreported`: Fehlt die Angabe `allergens` ganz? Sonst liegt es an einer Allergie aus `wordOnly`.
    static func limitedNote(language: String = AppLanguage.current, unreported: Bool = true) -> String {
        guard FoodLexicon.supported.contains(language) else { return T("result.allergy.limited") }
        return unreported ? T("result.allergy.unreported") : T("result.allergy.wordonly")
    }
}

/// Steht in der Notiz an der Kamera etwas zu Allergien? Die Notiz gilt der KI nur als Liste von Lebensmitteln; geprüft
/// wird, was im Küchenprofil gewählt ist.
enum NoteCheck {
    static let stems: [String] = ["allerg", "alerg", "intoler", "unvertrag", "vertrage kein", "nietoleran", "uczul",
                                  "coeliac", "celiac", "coeliaq", "celiaq", "zoliak", "celiach"]

    static func mentionsAllergy(_ note: String) -> Bool {
        let text: String = FoodWords.normalized(note)
        return stems.contains { text.contains($0) }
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
        let result = lexicon.found(parts: idea.uses + idea.missing, title: nil, texts: idea.steps, groups: names, allergy: false)
        var found = result.parts
        // Auch in den Schritten („mit etwas Butter verfeinern“); dort wird das gefundene Wort genannt.
        for word in result.words where !found.contains(where: { $0 == word || Pantry.matches(word, $0, language: language) }) {
            found.append(word)
        }
        // Lauf 8 (U8): auch der Titel („Hähnchen-Curry“ mit „Tofu“ in den Zutaten), als letztes Netz: nur wenn Zutaten und
        // Schritte nichts zeigen, sonst stünde dasselbe doppelt da. Rückbezug wie dort („Joghurt-Bowl“ nach „Sojajoghurt“).
        if found.isEmpty {
            let fromTitle = lexicon.found(parts: idea.uses + idea.missing, title: idea.title, texts: [], groups: names, allergy: false)
            for word in fromTitle.words where !found.contains(word) { found.append(word) }
        }
        for entry in idea.animalProducts {
            let text = entry.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, !lexicon.isNoneWord(text) else { continue }
            let hits = names.flatMap { lexicon.scan(text, group: $0, allergy: false) }
            let real = hits.contains { !$0.exempted }
            let conflict: Bool
            if diet == "vegan" {
                // Vegan: Was die KI selbst als tierisch nennt, zählt, außer es ist erkennbar pflanzlich („Hafermilch“).
                conflict = real || hits.isEmpty
            } else {
                // Vegetarisch: Milch, Ei, Honig und Ghee sind erlaubt. Anderes Tierisches ohne Suchwort (Kaviar, Schmalz) zählt.
                let allowed = vegetarianAllowed.contains { !lexicon.scan(text, group: $0, allergy: false).isEmpty }
                conflict = real || (hits.isEmpty && !allowed)
            }
            if conflict && !found.contains(where: { Pantry.matches(text, $0, language: language) }) { found.append(text) }
        }
        return found
    }

    /// Gruppen mit Tierischem, das vegetarisch erlaubt ist.
    static let vegetarianAllowed = ["lactose", "eggs", "vegetarianOk"]

    /// Lauf 11 (AA1): Nur eingeschränkt geprüft? Fehlt `animal_products` in der Antwort (Proxy ohne das Feld, alte
    /// gespeicherte Rezepte) und ist eine Ernährung gewählt, prüfen nur Suchwörter; Wörter ohne Suchwort („Kasseler“ vor
    /// Lauf 11) gingen dann still durch. Wie bei den Allergien: Hinweis „bitte selbst prüfen“.
    static func isLimited(_ ideas: [RecipeIdea], diet: String?) -> Bool {
        guard !groups(for: diet).isEmpty else { return false }
        return ideas.contains { $0.animalProductsMissing }
    }

    /// Text des Hinweises: in den acht Sprachen mit Suchwörtern „nur mit Suchwörtern geprüft“, sonst „keine Suchwörter“.
    static func limitedNote(language: String = AppLanguage.current) -> String {
        FoodLexicon.supported.contains(language) ? T("result.diet.unreported") : T("result.diet.limited")
    }
}

/// Ein Rezept wird nur gezeigt, wenn es zur Ernährung und zu den Allergien passt.
enum RecipeSafety {
    static func isSafe(_ idea: RecipeIdea, diet: String?, allergies: [String], language: String = AppLanguage.current) -> Bool {
        DietCheck.conflicts(in: idea, diet: diet, language: language).isEmpty
            && AllergyCheck.hits(in: idea, allergies: allergies, language: language).isEmpty
    }

    /// Zählt eine Auswertung als Gratis-Auswertung? Nur wenn Essen erkannt wurde und mindestens ein Rezept zur
    /// Ernährung und zu den Allergien passt; sonst bekommt der Nutzer nichts und soll nichts verlieren.
    static func countsAsScan(_ output: FridgeAnalysis, diet: String?, allergies: [String], language: String = AppLanguage.current) -> Bool {
        output.isFoodScene && output.recipes.contains { isSafe($0, diet: diet, allergies: allergies, language: language) }
    }

    /// „Andere Rezepte vorschlagen“ erscheint, wenn es Rezepte gab, aber keines passt.
    static func offersRetry(_ output: FridgeAnalysis, diet: String?, allergies: [String], language: String = AppLanguage.current) -> Bool {
        output.isFoodScene && !output.recipes.isEmpty
            && !output.recipes.contains { isSafe($0, diet: diet, allergies: allergies, language: language) }
    }

    /// Auftrag an die KI bei „Andere Rezepte vorschlagen“: Ernährung, Allergien und was die vorigen Rezepte falsch hatten
    /// (in Originalschreibweise, höchstens sechs).
    static func retryRules(_ recipes: [RecipeIdea], diet: String?, allergies: [String], language: String = AppLanguage.current) -> String {
        var parts: [String] = []
        switch diet {
        case "vegan": parts.append(T("q.diet.vegan"))
        case "vegetarian": parts.append(T("q.diet.vegetarian"))
        default: break
        }
        let names = allergies.map { T("q.allergies.\($0)") }
        if !names.isEmpty { parts.append(T("result.refresh.without", names.joined(separator: ", "))) }
        var found: [String] = []
        for recipe in recipes {
            for word in DietCheck.conflicts(in: recipe, diet: diet, language: language) {
                guard isConfirmed(word, in: recipe, diet: diet, language: language) else { continue }
                if !found.contains(where: { $0.lowercased() == word.lowercased() }) { found.append(word) }
            }
        }
        if !found.isEmpty { parts.append(T("result.refresh.avoid", found.sorted().prefix(6).joined(separator: ", "))) }
        return parts.joined(separator: "; ")
    }

    /// Nur echte Konflikte gehen als „nicht verwenden“ an die KI: ein Suchwort für sich („Joghurt“, „Speck“) oder etwas,
    /// das die KI selbst als tierisch nennt (`animal_products`). Ein Treffer nur in einem zusammengesetzten Wort ohne
    /// Bestätigung der KI („Putenbrust“, aber auch ein Fehlalarm wie früher „Schweineohren“, ein Gebäck) kann falsch sein:
    /// Er blendet das Rezept weiter aus, verbietet der KI aber nicht genau dieses Gericht. Die Ernährungsregel geht immer mit.
    static func isConfirmed(_ word: String, in idea: RecipeIdea, diet: String?, language: String = AppLanguage.current) -> Bool {
        let lexicon = FoodLexicon.forLanguage(language)
        let names: [String] = DietCheck.groups(for: diet)
        var keys = Set<String>()
        for name in names {
            for hit in lexicon.scan(word, group: name, allergy: false) where !hit.exempted {
                if hit.bare { return true }
                keys.insert(hit.key)
            }
        }
        let target = FoodWords.normalized(word)
        for entry in idea.animalProducts {
            if FoodWords.normalized(entry) == target || Pantry.matches(entry, word, language: language) { return true }
            for name in names {
                if lexicon.scan(entry, group: name, allergy: false).contains(where: { !$0.exempted && keys.contains($0.key) }) { return true }
            }
        }
        return false
    }

    /// Gespeichertes Rezept mit den heutigen Angaben neu geprüft: Ernährung oder Allergien können sich seit dem Speichern
    /// geändert haben (Fragebogen neu). Hinweise wie auf den Rezeptkarten, leer, wenn alles passt.
    /// Lauf 13 (AC1): Reihenfolge Allergie-Treffer, Ernährungs-Konflikt, Hinweis „eingeschränkt“. Sind Allergie- und
    /// Ernährungs-Prüfung beide eingeschränkt, steht das in einem Satz (`limitedNote(allergy:diet:language:)`): Karten und
    /// Start-Empfehlung zeigen nur den ersten Hinweis (`note`), sonst fiele der zweite still weg.
    static func warnings(for idea: RecipeIdea, diet: String?, allergies: [String], language: String = AppLanguage.current) -> [String] {
        var result: [String] = []
        let hits: [String] = AllergyCheck.hits(in: idea, allergies: allergies, language: language)
        if !hits.isEmpty {
            let names: [String] = hits.map { T("q.allergies.\($0)") }
            result.append(T("recipe.allergyWarn", names.joined(separator: ", ")))
        }
        let conflicts: [String] = DietCheck.conflicts(in: idea, diet: diet, language: language)
        if !conflicts.isEmpty { result.append(T("recipe.dietWarn", conflicts.joined(separator: ", "))) }
        let allergyLimited: Bool = AllergyCheck.isLimited([idea], allergies: allergies)
        let dietLimited: Bool = DietCheck.isLimited([idea], diet: diet)
        if allergyLimited && !idea.allergensMissing {
            // Nur wegen einer Allergie, die die KI noch nicht meldet: eigener Satz.
            result.append(AllergyCheck.limitedNote(language: language, unreported: false))
            if dietLimited { result.append(DietCheck.limitedNote(language: language)) }
        } else if let limited: String = limitedNote(allergy: allergyLimited, diet: dietLimited, language: language) {
            result.append(limited)
        }
        return result
    }

    /// Lauf 13 (AC1): ein Satz für „eingeschränkt“: Allergie, Ernährung oder beides; `nil`, wenn nichts eingeschränkt ist.
    static func limitedNote(allergy: Bool, diet: Bool, language: String) -> String? {
        switch (allergy, diet) {
        case (true, true):
            return FoodLexicon.supported.contains(language) ? T("result.checks.unreported") : T("result.checks.limited")
        case (true, false): return AllergyCheck.limitedNote(language: language)
        case (false, true): return DietCheck.limitedNote(language: language)
        case (false, false): return nil
        }
    }

    /// Lauf 13 (AC1): Der eine Hinweis auf Karte und Start-Empfehlung: Allergie-Treffer vor Ernährungs-Konflikt vor
    /// „eingeschränkt“ (beides in einem Satz). Ein Treffer oder Konflikt warnt schon; nichts davon fällt still weg.
    static func note(for idea: RecipeIdea, diet: String?, allergies: [String], language: String = AppLanguage.current) -> String? {
        warnings(for: idea, diet: diet, allergies: allergies, language: language).first
    }

    /// Antworten aus dem Fragebogen.
    static func profile(_ answers: OnboardingAnswers = OnboardingStore.load()) -> (diet: String?, allergies: [String]) {
        #if DEBUG
        // Nur für Bildschirmfotos: `-seedDemo YES -shotRules vegan+gluten`, dann passt kein Beispiel-Rezept.
        if UserDefaults.standard.bool(forKey: "seedDemo"), UserDefaults.standard.string(forKey: "shotRules") == "vegan+gluten" {
            return ("vegan", ["gluten"])
        }
        #endif
        return (answers["diet"], answers.list("allergies").filter { $0 != "none" })
    }
}
