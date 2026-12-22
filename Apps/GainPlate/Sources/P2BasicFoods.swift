import Foundation

// Paket P2 „Lebensmittel-Daten“ (Nr. 10): Grundlebensmittel ohne Netz. Die Liste liegt als `Resources/BasicFoods.json`
// in der App (erzeugt von `tools/basic_foods.py` aus Werten von USDA FoodData Central, gemeinfrei). Die Suche darin
// läuft nur auf dem iPhone: der Suchbegriff geht dafür nirgendwohin. Treffer stehen vor denen von Open Food Facts.

/// Gruppe eines Lebensmittels, für das kleine Symbol in Listen (Nr. 11) und die Ordnung der Liste.
enum FoodGroup: String, Codable, CaseIterable {
    case fruit, veg, sides, grain, dairy, cheese, egg, meat, poultry, fish, legume, nuts, fat, sweet, sauce, drink
}

/// Ein Grundlebensmittel mit Werten je 100 g (bei Getränken je 100 ml), gerundet aus USDA FoodData Central.
struct BasicFood: Decodable, Identifiable, Hashable {
    let id: String
    let group: FoodGroup
    /// Deutscher und englischer Name (beide immer da, `P2FoodDataTests`).
    let de: String
    let en: String
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    /// Nebenwerte je 100 g; fehlt ein Wert in der Liste, fehlt er in der App (nie geschätzt).
    let fiber: Double?
    let sugar: Double?
    let satFat: Double?
    /// Natrium in mg je 100 g.
    let sodium: Double?
    /// Übliche Portion bzw. ein Stück in Gramm (z. B. ein Apfel 180 g), falls sinnvoll.
    let serving: Double?
    /// Getränk oder Milch: Werte je 100 ml (1 ml zählt wie 1 g).
    let liquid: Bool?
    /// Alkohol in g je 100 ml (nur alkoholische Getränke).
    let alcohol: Double?
    /// Weitere Suchwörter (z. B. „Erdapfel“, „Semmel“), klein geschrieben, mit Leerzeichen getrennt.
    let keywords: String?
    /// Herkunft aus der USDA-Quelldatei (`tools/basic_foods.py`): FDC-Nummer und Datentyp („sr_legacy_food“,
    /// „foundation_food“). Fehlen in der alten, von Hand übertragenen Tabelle; `P2FoodDataTests` prüft, dass sie in der
    /// erzeugten Datei bei jedem Eintrag stehen.
    let fdcId: Int?
    let dataType: String?
    /// GP-0355 USDA: belegte Haushaltsmaße aus food_portion.csv (`tools/basic_foods.py`), nur Maße mit Gewicht in der
    /// Quelldatei (EL, TL, Stück, Scheibe, Tasse). Freiwillig: ältere Dateien ohne dieses Feld lesen sich weiter (nil).
    let portions: [Portion]?

    /// Ein USDA-Haushaltsmaß: `amount` Mal `label` (deutsch) bzw. `en` (englisch) wiegt `grams` Gramm, genau wie in der
    /// Quelldatei (z. B. 1 EL Olivenöl = 13,5 g). Nichts davon ist geschätzt.
    struct Portion: Decodable, Hashable {
        let label: String
        let en: String
        let amount: Double
        let grams: Double
    }

    /// Name in der Sprache der App.
    func name(language: String = BasicFoods.appLanguage) -> String { language == "en" ? en : de }

    /// Weitere Nährwerte im Format von Open Food Facts, damit Mengen-Auswahl, Tagebuch und Nährstoff-Übersicht sie
    /// genauso zeigen und zusammenzählen. Salz wird aus Natrium gerechnet (Salz = Natrium × 2,5).
    var extras: [FoodNutrient] {
        var out: [FoodNutrient] = []
        func add(_ key: String, _ value: Double?) {
            guard let value, value >= 0, let spec = OpenFoodFacts.nutrientSpecs.first(where: { $0.key == key }) else { return }
            out.append(FoodNutrient(spec: spec, per100: value))
        }
        add("sugars", sugar)
        add("saturated-fat", satFat)
        add("fiber", fiber)
        if let sodium {
            add("salt", (sodium * 2.5 / 1000 * 100).rounded() / 100)
            add("sodium", sodium)
        }
        if let alcohol, alcohol > 0 {
            out.append(FoodNutrient(spec: NutrientCatalog.alcohol, per100: alcohol))
        }
        return out
    }

    /// Als Produkt für dieselbe Mengen-Auswahl wie bei Strichcode und Suche (`PortionSheet`).
    func product(language: String = BasicFoods.appLanguage) -> FoodProduct {
        FoodProduct(id: BasicFoods.idPrefix + id, name: name(language: language), brand: "", kcal100: kcal,
                    protein100: protein, carbs100: carbs, fat100: fat, servingGrams: serving,
                    unit: liquid == true ? .milliliters : .grams, extras: extras)
    }
}

enum BasicFoods {
    static let resourceName = "BasicFoods"
    /// Kennung eines Grundlebensmittels als Produkt: „basic-apple“. Nie eine Strichcode-Nummer.
    static let idPrefix = "basic-"

    /// Schalter (Anforderung 3.12.2026, Messlatte Nr. 38): An, seit `tools/basic_foods.py` die Tabelle aus der
    /// USDA-Quelldatei erzeugt hat (FoodData Central, SR Legacy 2018-04, Lauf 47184051124): jeder Eintrag trägt
    /// FDC-Nummer, Datentyp und Quelle. `P2FoodDataTests.testEveryRowComesFromTheGeneratedUSDAFile` prüft, dass der
    /// Schalter nur mit einer so erzeugten Datei an ist. Ist eine Datei wieder von Hand bearbeitet: zurück auf false.
    /// An seit 22.12.2026: Der USDA-Lauf mit dem Schritt „Abgleich mit dem Repo“ ist grün (Lauf 50998872430, Prüfer-Bedingung
    /// vom 3.12.2026 erfüllt). Vorher fehlten die Grundlebensmittel in der App-Store-Fassung.
    static let sourceVerified = true
    static var isEnabled: Bool {
        sourceVerified
    }

    private struct File: Decodable {
        let source: String
        let foods: [BasicFood]
    }

    /// Name eines Grundlebensmittels: Deutsch in der deutschen App, sonst Englisch (die Tabelle kennt nur diese zwei
    /// Sprachen; vorher sahen Französisch, Spanisch usw. deutsche Namen). Gesucht wird in beiden.
    static var appLanguage: String { tableLanguage(for: AppLanguage.effectiveCode() ?? "de") }

    static func tableLanguage(for app: String) -> String { app.lowercased().hasPrefix("de") ? "de" : "en" }

    static func decode(_ data: Data) -> [BasicFood] {
        (try? JSONDecoder().decode(File.self, from: data))?.foods ?? []
    }

    /// Quellenangabe im Kopf der Datei („USDA FoodData Central, SR Legacy 2018-04“), nil wenn nicht lesbar.
    static func source(_ data: Data) -> String? {
        (try? JSONDecoder().decode(File.self, from: data))?.source
    }

    /// Quellenangabe aus dem Kopf von `BasicFoods.json` im App-Bündel, z. B. „USDA FoodData Central, SR Legacy
    /// 2018-04“; nil, wenn die Datei fehlt oder nicht lesbar ist.
    static let sourceName: String? = {
        guard let url = Bundle.main.url(forResource: BasicFoods.resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return BasicFoods.source(data)
    }()

    /// Quellenzeile unter den Nährwerten eines Grundlebensmittels: „Quelle: USDA FoodData Central, SR Legacy 2018-04“,
    /// gelesen aus dem Kopf der Datei. Ohne lesbaren Kopf der allgemeine Text („Quelle: USDA FoodData Central“).
    static func sourceLine(_ name: String? = BasicFoods.sourceName) -> String {
        guard let name, !name.isEmpty else { return T("p2.basic.sourceTitle") }
        return T("usda.p2.sourceLine", name)
    }

    static func load(bundle: Bundle = .main) -> [BasicFood] {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return decode(data)
    }

    /// Einmal geladen, dann im Speicher (etwa 80 KB).
    static let all: [BasicFood] = load()

    private struct Indexed {
        let food: BasicFood
        let de: String
        let en: String
        let keywords: String
        /// Länge der Namen in `normalized`-Schreibweise (für „kürzerer Name zuerst“, unabhängig von ae/oe/ue).
        let deLength: Int
        let enLength: Int
    }

    private static let index: [Indexed] = all.map(indexed)

    private static func indexed(_ food: BasicFood) -> Indexed {
        Indexed(food: food, de: searchKey(food.de), en: searchKey(food.en), keywords: searchKey(food.keywords ?? ""),
                deLength: normalized(food.de).count, enLength: normalized(food.en).count)
    }

    /// DA-Z2-0009: Vergleichsschreibweise der Suche, auf beiden Seiten gleich (Name und Eingabe): wie `normalized`, dazu
    /// ae/oe/ue wie ä/ö/ü, also „Kaese“ und „Käse“ beide „kase“, „Muesli“ und „Müsli“ beide „musli“. Nur für die Suche;
    /// `normalized` (Symbole in Listen) bleibt unverändert.
    static func searchKey(_ text: String) -> String {
        normalized(text)
            .replacingOccurrences(of: "ae", with: "a")
            .replacingOccurrences(of: "oe", with: "o")
            .replacingOccurrences(of: "ue", with: "u")
    }

    static func searchWords(_ text: String) -> [String] {
        searchKey(text).split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    /// DA-Z2-0009: einfache Mehrzahl-Regel, nur als Rückfall. Gibt die Wörter der Suche mit abgeschnittener Endung zurück
    /// („tomaten“ → „tomate“, „eier“ → „ei“), je Regel eine Fassung, in fester Reihenfolge. Nur Wörter ab 4 Zeichen, der
    /// Rest muss mindestens 2 Zeichen lang bleiben.
    static func singularVariants(_ terms: [String]) -> [[String]] {
        var out: [[String]] = []
        for cut in ["n", "en", "er", "e", "s"] {
            var changed = false
            let variant = terms.map { term -> String in
                guard term.count >= 4, term.hasSuffix(cut), term.count - cut.count >= 2 else { return term }
                changed = true
                return String(term.dropLast(cut.count))
            }
            if changed, !out.contains(variant) { out.append(variant) }
        }
        return out
    }

    /// Klein, ohne Akzente und Umlaut-Punkte, ß als ss: „Äpfel“ findet „Apfel“, „Strasse“ findet „Straße“.
    static func normalized(_ text: String) -> String {
        text.replacingOccurrences(of: "ß", with: "ss")
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func words(_ text: String) -> [String] {
        normalized(text).split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    /// Suche ohne Netz in deutschen und englischen Namen und Suchwörtern. Jedes Wort der Suche muss vorkommen.
    /// Reihenfolge: genauer Name, Name beginnt mit dem Suchwort, ein Wort des Namens heißt so, ein Wort beginnt so,
    /// irgendwo im Namen, nur in den Suchwörtern; bei Gleichstand der kürzere Name zuerst. Ab 2 Zeichen.
    /// D45: passt das Lebensmittel zur Ernährungsform aus dem Fragebogen? Unbekannt oder „alles“: ja.
    static func fits(_ group: FoodGroup, diet: String?) -> Bool {
        switch diet {
        case "pescetarian": return ![FoodGroup.meat, .poultry].contains(group)
        case "vegetarian": return ![FoodGroup.meat, .poultry, .fish].contains(group)
        case "vegan": return ![FoodGroup.meat, .poultry, .fish, .dairy, .cheese, .egg].contains(group)
        default: return true
        }
    }

    /// D45: Passendes zuerst, sonst gleiche Reihenfolge. Nichts wird ausgeblendet.
    static func dietOrdered(_ foods: [BasicFood], diet: String?) -> [BasicFood] {
        foods.filter { fits($0.group, diet: diet) } + foods.filter { !fits($0.group, diet: diet) }
    }

    /// GP-0044 (D182): mit `grundlebensmittel` rückt der Eintrag nach vorn, der das gemeinte Grundlebensmittel ist (Name vor
    /// dem ersten Komma bzw. der ersten Klammer oder ein Suchwort ist Name oder Suchwort desselben Eintrags der Liste,
    /// z. B. „butter“ → „Butter, gesalzen“ statt „Butterkekse“). Es kommen keine neuen Treffer dazu; ohne Liste gilt die
    /// bisherige Reihenfolge.
    static func search(_ query: String, in foods: [BasicFood]? = nil, language: String = appLanguage,
                       limit: Int = 8, grundlebensmittel: [Grundlebensmittel] = []) -> [BasicFood] {
        guard normalized(query).count >= 2, !searchWords(query).isEmpty else { return [] }
        let list: [Indexed] = foods.map { $0.map(indexed) } ?? index
        func meantSet(_ text: String) -> Set<String> {
            grundlebensmittel.isEmpty ? [] : Grundlebensmittel.gemeinte(text, in: grundlebensmittel)
        }
        var scored = rank(searchWords(query), whole: searchKey(query), in: list, language: language, meant: meantSet(query))
        // DA-Z2-0009: Mehrzahl nur als Rückfall. Heißt kein Eintrag genau so wie die Eingabe (Stufe 0), kommen Einzahl-Treffer
        // davor: ein Eintrag, der genau so heißt („Tomaten“ → „Tomate“, „Birnen“ → „Birne“), immer; ein Name, der so beginnt
        // oder ein Wort so enthält („Eier“ → „Ei, roh“ statt „Eiernudeln“), nur wenn die Eingabe selbst keinen solchen
        // Treffer hat und kein Wort mit ihr endet („Nüsse“ → „Walnüsse“ bleibt vorn). Der erste Schnitt, der etwas findet,
        // gilt; die Treffer der Eingabe selbst bleiben dahinter.
        if !scored.contains(where: { $0.raw == 0 }) {
            let strong = scored.contains { $0.raw <= 2 || $0.tail }
            for variant in singularVariants(searchWords(query)) {
                let text = variant.joined(separator: " ")
                let extra = rank(variant, whole: text, in: list, language: language, meant: meantSet(text))
                    .filter { $0.raw == 0 || (!strong && $0.raw <= 2) }
                if extra.isEmpty { continue }
                let known = Set(extra.map { $0.food.id })
                scored = extra + scored.filter { !known.contains($0.food.id) }
                break
            }
        }
        // GP-0288 (Suche-Prüfsatz, Gruppe Tippfehler 2 von 28): findet die Eingabe gar nichts, wird jedes Suchwort ab 5 Zeichen,
        // das in keinem Eintrag vorkommt, durch das nächste Wort der Liste mit höchstens einem Fehler ersetzt („Kartofel“ →
        // „kartoffel“, „Schokolde“ → „schokolade“). Nur als Rückfall: Wer richtig schreibt, sieht dieselben Treffer wie vorher.
        if scored.isEmpty {
            let terms = searchWords(query)
            let fixed = typoCorrected(terms, in: list, vocabulary: foods == nil ? vocabulary : makeVocabulary(list))
            if fixed != terms {
                let text = fixed.joined(separator: " ")
                scored = rank(fixed, whole: text, in: list, language: language, meant: meantSet(text))
            }
        }
        scored.sort { a, b in
            if a.score != b.score { return a.score < b.score }
            if a.length != b.length { return a.length < b.length }
            return a.name < b.name
        }
        return scored.prefix(max(limit, 0)).map { $0.food }
    }

    private typealias Scored = (score: Int, raw: Int, tail: Bool, length: Int, name: String, food: BasicFood)

    /// Stufen 0 bis 5 (siehe oben) je Eintrag, der alle Wörter enthält; `score` ist die Ordnungszahl mit dem
    /// Grundlebensmittel-Signal (GP-0044), `raw` die Stufe ohne dieses Signal.
    private static func rank(_ terms: [String], whole: String, in list: [Indexed], language: String,
                             meant: Set<String>) -> [Scored] {
        guard !terms.isEmpty else { return [] }
        var scored: [Scored] = []
        for entry in list {
            let shown = language == "en" ? entry.en : entry.de
            let other = language == "en" ? entry.de : entry.en
            let haystack = shown + " " + other + " " + entry.keywords
            guard terms.allSatisfy({ haystack.contains($0) }) else { continue }
            let first = terms[0]
            let shownWords = shown.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            let otherWords = other.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            var score: Int
            if shown == whole || other == whole {
                score = 0
            } else if startsWithWord(shown, whole) || startsWithWord(other, whole) {
                score = 1
            } else if shownWords.contains(where: { $0 == first }) || otherWords.contains(where: { $0 == first }) {
                score = 2
            } else if shownWords.contains(where: { $0.hasPrefix(first) }) || otherWords.contains(where: { $0.hasPrefix(first) }) {
                score = 3
            } else if shown.contains(first) || other.contains(first) {
                score = 4
            } else {
                score = 5
            }
            let raw = score
            let tail = (shownWords + otherWords).contains { $0.hasSuffix(first) }
            // GP-0044: das gemeinte Grundlebensmittel vor allen Wortanfang-Treffern; sonst bleibt die Reihenfolge (Stufen x2).
            score = score > 0 && !meant.isEmpty && isMeant(entry.food, entry.keywords, meant) ? 1 : score * 2
            scored.append((score, raw, tail, language == "en" ? entry.enLength : entry.deLength, shown, entry.food))
        }
        return scored
    }

    /// Ist der Eintrag das gemeinte Grundlebensmittel? Name vor dem ersten Komma bzw. der ersten Klammer oder ein einzelnes
    /// Suchwort (z. B. „mischbrot“ bei Roggenbrot) steht in `meant` (GP-0044).
    private static func isMeant(_ food: BasicFood, _ keywords: String, _ meant: Set<String>) -> Bool {
        let head = food.de.split(maxSplits: 1, omittingEmptySubsequences: false) { $0 == "," || $0 == "(" }.first
            .map(String.init) ?? food.de
        if meant.contains(Grundlebensmittel.schluessel(head)) { return true }
        return keywords.split(separator: " ").contains { meant.contains(Grundlebensmittel.schluessel(String($0))) }
    }

    /// GP-0288: alle Wörter ab 4 Zeichen aus deutschen und englischen Namen und Suchwörtern, in Suchschreibweise.
    private static let vocabulary: [String] = makeVocabulary(index)

    private static func makeVocabulary(_ list: [Indexed]) -> [String] {
        var words = Set<String>()
        for entry in list {
            for text in [entry.de, entry.en, entry.keywords] {
                for word in text.split(whereSeparator: { !$0.isLetter && !$0.isNumber }) where word.count >= 4 {
                    words.insert(String(word))
                }
            }
        }
        return words.sorted()
    }

    /// GP-0288: Suchwörter ab 5 Zeichen, die in keinem Eintrag vorkommen, durch das nächste Wort der Liste ersetzen:
    /// erst ein ganzes Wort mit höchstens einem Fehler (Buchstabe fehlt, zu viel, falsch oder vertauscht), sonst der Anfang
    /// eines längeren Wortes („hanchen“ → „hahnchen“ aus „hahnchenbrust“). Bei mehreren das kürzere, dann das alphabetisch
    /// erste Wort, damit die Suche fest bleibt. Ohne passendes Wort bleibt das Suchwort, wie es ist.
    static func typoCorrected(_ terms: [String], vocabulary: [String], contains: (String) -> Bool) -> [String] {
        terms.map { term in
            guard term.count >= 5, !contains(term) else { return term }
            let chars = Array(term)
            var whole: [String] = []
            var prefixes: [String] = []
            var far: [String] = []
            for word in vocabulary {
                let wordChars = Array(word)
                if abs(wordChars.count - chars.count) <= 1 {
                    let distance = editDistance(chars, wordChars)
                    if distance <= 1 { whole.append(word) } else if distance == 2, chars.count >= 8 { far.append(word) }
                } else if abs(wordChars.count - chars.count) == 2, chars.count >= 8, editDistance(chars, wordChars) == 2 {
                    far.append(word)
                }
                if wordChars.count > chars.count + 1 {
                    for length in [chars.count, chars.count - 1, chars.count + 1]
                    where editDistance(chars, Array(wordChars.prefix(length))) <= 1 {
                        prefixes.append(String(wordChars.prefix(length)))
                        break
                    }
                }
            }
            let order: (String, String) -> Bool = { $0.count != $1.count ? $0.count < $1.count : $0 < $1 }
            // GP-0290: lange Wörter (ab 8 Zeichen) dürfen zwei Fehler haben („Champions“ → „champignons“), aber nur als
            // letzter Versuch, nach ganzen Wörtern mit einem Fehler und nach Wortanfängen.
            return whole.sorted(by: order).first ?? prefixes.sorted(by: order).first ?? far.sorted(by: order).first ?? term
        }
    }

    private static func typoCorrected(_ terms: [String], in list: [Indexed], vocabulary: [String]) -> [String] {
        typoCorrected(terms, vocabulary: vocabulary) { term in
            list.contains { $0.de.contains(term) || $0.en.contains(term) || $0.keywords.contains(term) }
        }
    }

    /// Abstand nach Damerau-Levenshtein (Einfügen, Löschen, Ersetzen, zwei Nachbarn vertauscht).
    static func editDistance(_ a: [Character], _ b: [Character]) -> Int {
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var d = Array(repeating: Array(repeating: 0, count: b.count + 1), count: a.count + 1)
        for i in 0...a.count { d[i][0] = i }
        for j in 0...b.count { d[0][j] = j }
        for i in 1...a.count {
            for j in 1...b.count {
                let cost = a[i - 1] == b[j - 1] ? 0 : 1
                d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost)
                if i > 1, j > 1, a[i - 1] == b[j - 2], a[i - 2] == b[j - 1] {
                    d[i][j] = min(d[i][j], d[i - 2][j - 2] + 1)
                }
            }
        }
        return d[a.count][b.count]
    }

    /// Beginnt der Name mit der Suche als ganzem Wort („reis, weiss“ ja, „reisnudeln“ nein)?
    static func startsWithWord(_ name: String, _ query: String) -> Bool {
        guard name.hasPrefix(query) else { return false }
        guard let next = name.dropFirst(query.count).first else { return true }
        return !next.isLetter && !next.isNumber
    }

    /// Grundlebensmittel zu einer Produkt-Kennung („basic-apple“), sonst nil.
    static func food(productID: String) -> BasicFood? {
        guard productID.hasPrefix(idPrefix) else { return nil }
        let id = String(productID.dropFirst(idPrefix.count))
        return all.first { $0.id == id }
    }
}

extension FoodProduct {
    /// Aus der Liste der Grundlebensmittel (USDA), nicht aus Open Food Facts und nicht vom Etikett.
    var isBasicFood: Bool { id.hasPrefix(BasicFoods.idPrefix) }
}
