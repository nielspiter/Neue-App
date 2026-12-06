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
    /// Bleibt aus, bis der USDA-Lauf mit dem Schritt „Abgleich mit dem Repo“ grün ist (Prüfer-Bedingung 3.12.2026).
    static let sourceVerified = false
    static var isEnabled: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "p2BasicFoods") { return true }
        #endif
        // TestFlight-Fassung: schon an (Inhaber 5.12.2026: Suche zu schmal), App Store erst nach der Prüfer-Bedingung.
        return sourceVerified || NewSurface.testDefault
    }

    private struct File: Decodable {
        let source: String
        let foods: [BasicFood]
    }

    /// Sprache der App (nur Deutsch und Englisch). Bestimmt, welcher Name angezeigt wird; gesucht wird in beiden.
    static var appLanguage: String {
        (Bundle.main.preferredLocalizations.first ?? "de").hasPrefix("en") ? "en" : "de"
    }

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
    }

    private static let index: [Indexed] = all.map(indexed)

    private static func indexed(_ food: BasicFood) -> Indexed {
        Indexed(food: food, de: normalized(food.de), en: normalized(food.en), keywords: normalized(food.keywords ?? ""))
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
        let meant: Set<String> = grundlebensmittel.isEmpty ? [] : Grundlebensmittel.gemeinte(query, in: grundlebensmittel)
        let terms = words(query)
        let whole = normalized(query)
        guard whole.count >= 2, !terms.isEmpty else { return [] }
        let list: [Indexed] = foods.map { $0.map(indexed) } ?? index
        var scored: [(score: Int, length: Int, name: String, food: BasicFood)] = []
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
            // GP-0044: das gemeinte Grundlebensmittel vor allen Wortanfang-Treffern; sonst bleibt die Reihenfolge (Stufen x2).
            score = score > 0 && !meant.isEmpty && isMeant(entry.food, entry.keywords, meant) ? 1 : score * 2
            scored.append((score, shown.count, shown, entry.food))
        }
        scored.sort { a, b in
            if a.score != b.score { return a.score < b.score }
            if a.length != b.length { return a.length < b.length }
            return a.name < b.name
        }
        return scored.prefix(max(limit, 0)).map { $0.food }
    }

    /// Ist der Eintrag das gemeinte Grundlebensmittel? Name vor dem ersten Komma bzw. der ersten Klammer oder ein einzelnes
    /// Suchwort (z. B. „mischbrot“ bei Roggenbrot) steht in `meant` (GP-0044).
    private static func isMeant(_ food: BasicFood, _ keywords: String, _ meant: Set<String>) -> Bool {
        let head = food.de.split(maxSplits: 1, omittingEmptySubsequences: false) { $0 == "," || $0 == "(" }.first
            .map(String.init) ?? food.de
        if meant.contains(Grundlebensmittel.schluessel(head)) { return true }
        return keywords.split(separator: " ").contains { meant.contains(Grundlebensmittel.schluessel(String($0))) }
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
