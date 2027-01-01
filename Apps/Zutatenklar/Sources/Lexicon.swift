import Foundation

/// Regel einer Zutat für eine Ernährungsweise, wie sie in der Tabelle steht.
enum RuleValue: String, Codable {
    case ok, unclear, no
    /// Passt normalerweise, bei strenger Auslegung fraglich (wird unterschiedlich gesehen).
    case okStrictUnclear = "ok_strict_unclear"
    /// Fraglich, bei strenger Auslegung passt es nicht (wird unterschiedlich gesehen).
    case unclearStrictNo = "unclear_strict_no"

    func verdict(_ strictness: Strictness) -> Verdict {
        switch self {
        case .ok: return .fits
        case .unclear: return .unclear
        case .no: return .conflicts
        case .okStrictUnclear: return strictness == .strict ? .unclear : .fits
        case .unclearStrictNo: return strictness == .strict ? .conflicts : .unclear
        }
    }

    /// Strittig: Auslegungen unterscheiden sich.
    var isDisputed: Bool { self == .okStrictUnclear || self == .unclearStrictNo }
}

/// Ein Eintrag der Zutaten-Tabelle (Resources/Lexicon.json), auf dem Gerät, ohne Netz.
struct LexiconEntry: Codable, Identifiable, Hashable {
    let id: String
    let e: String
    let keys: [String]
    let de: String
    let en: String
    let origins: [Source]
    let halal: RuleValue
    let kosher: RuleValue
    let vegetarian: RuleValue
    let vegan: RuleValue
    let whyDe: String
    let whyEn: String
    let askDe: String
    let askEn: String
    let group: String

    enum CodingKeys: String, CodingKey {
        case id, e, keys, de, en, origins, halal, kosher, vegetarian, vegan, group
        case whyDe = "why_de", whyEn = "why_en", askDe = "ask_de", askEn = "ask_en"
    }

    func rule(_ diet: Diet) -> RuleValue {
        switch diet {
        case .halal: return halal
        case .kosher: return kosher
        case .vegetarian: return vegetarian
        case .vegan: return vegan
        }
    }

    /// Die Tabelle selbst hat Deutsch und Englisch; die übrigen App-Sprachen kommen aus `Resources/lexicon.<code>.json`
    /// (nur Anzeige: Name, Grund, Frage). Fehlt dort etwas, gilt Englisch.
    private static var isGerman: Bool { AppLanguageChoice.current == "de" }
    private var translated: LexiconTranslation? { LexiconTranslations.entry(id, language: AppLanguageChoice.current) }
    var name: String { Self.isGerman ? de : (translated?.name.nonEmpty ?? en) }
    var why: String { Self.isGerman ? whyDe : (translated?.why.nonEmpty ?? whyEn) }
    var ask: String { Self.isGerman ? askDe : (translated.map(\.ask) ?? askEn) }
    var isAdditive: Bool { !e.isEmpty }
    var title: String { e.isEmpty ? name : "\(e) · \(name)" }
    /// Mehrere mögliche Herkünfte: Die Angabe auf der Packung entscheidet.
    var isAmbiguous: Bool { origins.count > 1 }
}

struct LexiconFile: Codable {
    let version: String
    /// Letzter Monat, für den die Tabelle gilt ("2027-11"). Danach gibt die App keine Entwarnung mehr (Messlatte 3.0, Punkt 7).
    var validUntil: String? = nil
    let entries: [LexiconEntry]
    /// Schlichte Lebensmittel (Zucker, Mehl, Salz …), siehe `Lexicon.isPlain`.
    var plain: PlainWords? = nil
    /// Wie die Suchwörter gelesen werden; fehlt es, gilt jedes ab 5 Zeichen auch in Wortzusammensetzungen.
    var matching: MatchingRules? = nil

    enum CodingKeys: String, CodingKey {
        case version, entries, plain, matching
        case validUntil = "valid_until"
    }
}

/// Wörter, aus denen die Namen schlichter Lebensmittel bestehen (alle acht Sprachen).
struct PlainWords: Codable {
    /// Wortteile für Zusammensetzungen („weizen“, „mehl“).
    let parts: [String]
    /// Ganze Wörter.
    let words: [String]
    /// Wörter, die allein nichts beweisen („Fett“, „Extrakt“).
    let weak: [String]
    /// Ganze Namen, die nur genau so feststehen („Öl“, „Tahini“, „masa madre“): ein Wort mehr, und sie zählen nicht.
    var names: [String]? = nil
}

/// Je Sprache verschieden: Nur Deutsch und Niederländisch setzen Wörter zusammen („Schweinegelatine“). „Latte“ darf darum nicht in
/// „Blätterteig“ gefunden werden, „milch“ aber in „Vollmilchpulver“ (Nachprüfung N4, N5).
struct MatchingRules: Codable {
    /// Nur als ganzes Wort (Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Polnisch).
    let whole: [String]
    /// Wortanfang („wieprz“ → „wieprzowina“).
    let stems: [String]
    /// Als ganzes Wort sicher, in einer Zusammensetzung offen („Schmalz“ ist vom Schwein, „Zwiebelschmalz“ oft pflanzlich).
    let openInside: [String]
    /// Schon als ganzes Wort mehrdeutig („Crème“).
    let openAlways: [String]

    enum CodingKeys: String, CodingKey {
        case whole, stems, openInside = "open_inside", openAlways = "open_always"
    }
}

/// Die Zutaten-Tabelle der App. Namen und Nummern nach der EU-Zusatzstoffliste, Herkunft und Einstufung
/// von Zutatenklar zusammengestellt (Stand in `version`).
final class Lexicon {
    static let shared = Lexicon.load()

    let version: String
    let validUntil: String?
    let entries: [LexiconEntry]
    private let byENumber: [String: LexiconEntry]
    private enum KeyMode { case whole, stem, inside }
    private struct SearchKey {
        let key: String
        let mode: KeyMode
        var openInside = false
        var openAlways = false
        var entries: [LexiconEntry]
    }
    /// Alle Suchwörter, längste zuerst (damit "Kakaobutter" vor "Butter" greift).
    private let keyIndex: [SearchKey]
    /// Namen mit Komma („Natrium-, Kalium- und Calciumsalze von Speisefettsäuren“): Sie gehen über Abschnitte hinweg.
    private let commaKeys: [(key: String, entry: LexiconEntry)]
    private let plainParts: Set<String>
    private let plainWords: Set<String>
    private let plainWeak: Set<String>
    private let plainNames: Set<String>
    private let lock = NSLock()
    /// Schon nachgeschlagene Texte: Listen fragen dieselben Zutaten sehr oft ab.
    private var found: [String: Hits] = [:]
    /// Abgleich mit dem Volltext je Prüfung: Der Verlauf fragt ihn für jede Zeile bei jedem Zeichnen.
    private var gaps: [String: [ReadIngredient]] = [:]

    private struct Hits {
        var entries: [LexiconEntry] = []
        /// Alkohol steht nur als Trägerstoff dabei, z. B. „Aroma (mit Alkohol)“.
        var carrierAlcohol = false
        /// Einträge, bei denen der Name offenlässt, ob sie wirklich gemeint sind („Käsearoma“, „Zwiebelschmalz“).
        var open: Set<String> = []
        /// Ein Teil des Namens steht nicht in der Tabelle („Vollmilchschokolade“: „schokolade“).
        var unknownPart = false
    }

    init(file: LexiconFile) {
        version = file.version
        validUntil = file.validUntil
        entries = file.entries
        var map: [String: LexiconEntry] = [:]
        for entry in file.entries where !entry.e.isEmpty { map[entry.e.uppercased()] = entry }
        // Gelatine ist in der EU kein Zusatzstoff; auf Importware steht sie als „E441“.
        for entry in file.entries where entry.e.isEmpty && map[Lexicon.normalizedENumber(entry.id)] == nil {
            let number = Lexicon.normalizedENumber(entry.id)
            if !number.isEmpty { map[number] = entry }
        }
        byENumber = map
        // Suchwörter: eigene Schlüssel plus die übersetzten Namen aus `lexicon.<code>.json` (FR, ES, IT, PT, NL, PL),
        // damit auch Etiketten aus diesen Ländern (Importware) gefunden werden. Nur Namen ab 4 Zeichen (keine Zufallstreffer).
        let rules = file.matching ?? MatchingRules(whole: [], stems: [], openInside: [], openAlways: [])
        let whole = Set(rules.whole.map(Lexicon.fold)), stems = Set(rules.stems.map(Lexicon.fold))
        let openInside = Set(rules.openInside.map(Lexicon.fold)), openAlways = Set(rules.openAlways.map(Lexicon.fold))
        var index: [String: SearchKey] = [:]
        func add(_ key: String, _ mode: KeyMode, _ entry: LexiconEntry) {
            guard !key.isEmpty else { return }
            if index[key] == nil {
                index[key] = SearchKey(key: key, mode: mode, openInside: openInside.contains(key), openAlways: openAlways.contains(key), entries: [])
            }
            if index[key]?.entries.contains(where: { $0.id == entry.id }) == false { index[key]?.entries.append(entry) }
        }
        for entry in file.entries {
            for name in entry.keys {
                let key = Lexicon.fold(name)
                // Kurze Wörter (Ei, Lab, Rum) immer nur als ganzes Wort, lange auch in Wortzusammensetzungen (Schweinegelatine).
                add(key, stems.contains(key) ? .stem : key.count < 5 || whole.contains(key) ? .whole : .inside, entry)
            }
        }
        for code in AppLanguageChoice.supported where code != "de" && code != "en" {
            let table = LexiconTranslations.table(code)
            for entry in file.entries {
                guard let name = table[entry.id]?.name else { continue }
                let key = Lexicon.fold(name.components(separatedBy: "(").first ?? name)
                if key.count >= 4 { add(key, .whole, entry) }
            }
        }
        keyIndex = index.values.sorted { $0.key.count == $1.key.count ? $0.key < $1.key : $0.key.count > $1.key.count }
        commaKeys = file.entries.flatMap { entry in entry.keys.filter { $0.contains(",") }.map { (key: Lexicon.fold($0), entry: entry) } }
        plainParts = Set((file.plain?.parts ?? []).map { Lexicon.fold($0) })
        plainWords = Set((file.plain?.words ?? []).map { Lexicon.fold($0) })
        plainWeak = Set((file.plain?.weak ?? []).map { Lexicon.fold($0) })
        plainNames = Set((file.plain?.names ?? []).map { Lexicon.fold($0) })
    }

    /// Abgelaufen oder ohne Ablaufdatum: Die Tabelle ist keine belastbare Grundlage mehr.
    func isExpired(now: Date = Date()) -> Bool {
        guard let validUntil, !validUntil.isEmpty else { return true }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let parts = calendar.dateComponents([.year, .month], from: now)
        let current = String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 0)
        return current > validUntil
    }

    static func load(bundle: Bundle = .main) -> Lexicon {
        guard let url = bundle.url(forResource: "Lexicon", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(LexiconFile.self, from: data) else {
            return Lexicon(file: LexiconFile(version: "", entries: []))
        }
        return Lexicon(file: file)
    }

    /// Klein, ohne Akzente, Satzzeichen als Leerzeichen.
    static func fold(_ text: String) -> String {
        let folded = text.replacingOccurrences(of: "’", with: "'").folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de"))
        let cleaned = folded.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) || $0 == "-" || $0 == "'" ? Character($0) : " " }
        let joined = String(cleaned).split(separator: " ").joined(separator: " ")
        // "Mono - und Diglyceride" (Leerzeichen vor dem Bindestrich) wie "Mono- und Diglyceride" behandeln.
        return joined.replacingOccurrences(of: #" -(?= |$)"#, with: "-", options: .regularExpression)
    }

    /// "e 471", "E-471", "e471 ", "INS 471" → "E471"; alles andere → "".
    static func normalizedENumber(_ text: String) -> String {
        // Auch geschütztes Leerzeichen und langer Strich („E–471“).
        let compact = text.uppercased().replacingOccurrences(of: #"[\s‐‑–-]"#, with: "", options: .regularExpression)
        guard let match = compact.range(of: #"^(E|INS|SIN)\d{3,4}[A-J]?(\([IVX]+\))?$"#, options: .regularExpression) else { return "" }
        // „INS 120“ und „SIN 120“ (Importware) meinen dieselbe Nummer wie „E 120“.
        return String(compact[match]).replacingOccurrences(of: "^(INS|SIN)", with: "E", options: .regularExpression).replacingOccurrences(of: #"\(.*\)"#, with: "", options: .regularExpression)
    }

    func entry(forENumber e: String) -> LexiconEntry? {
        let key = Self.normalizedENumber(e)
        guard !key.isEmpty else { return nil }
        if let exact = byENumber[key] { return exact }
        // "E472f" ist nicht einzeln geführt, aber wie die Familie E472 zu behandeln. Nur der Buchstabe darf abweichen:
        // E110 (Gelborange) gehört nicht zu E1105 (Lysozym), E151 (Brillantschwarz) nicht zu E1510 (Alkohol).
        let family = String(key.prefix { $0.isNumber || $0 == "E" })
        guard family.count >= 4 else { return nil }
        return byENumber.filter { $0.key.prefix { $0.isNumber || $0 == "E" } == family }.min { $0.key < $1.key }?.value
    }

    /// Wichtigster Eintrag für eine Zutat (für Anzeige und Lexikon-Verweis).
    func match(_ ingredient: ReadIngredient) -> LexiconEntry? { matches(ingredient).first }

    /// Alle Einträge für eine Zutat: E-Nummer zuerst, dann die Wörter im gedruckten Text, sonst die im Namen.
    /// „Gelatine (Schwein)“ und „Rindfleisch, Schweinefett“ haben zwei; für das Urteil zählt der strengste.
    func matches(_ ingredient: ReadIngredient) -> [LexiconEntry] {
        var list: [LexiconEntry] = []
        if let entry = entry(forENumber: ingredient.eNumber) { list.append(entry) }
        for entry in hits(ingredient.printed).entries where !list.contains(where: { $0.id == entry.id }) { list.append(entry) }
        return list.isEmpty ? hits(ingredient.name).entries : list
    }

    /// Steht Alkohol nur als Trägerstoff im Text?
    func mentionsCarrierAlcohol(_ ingredient: ReadIngredient) -> Bool { hits(ingredient.printed).carrierAlcohol }

    /// Lässt der Name offen, ob dieser Eintrag wirklich gemeint ist („Käsearoma“, „Zwiebelschmalz“)? Dann nie „passt nicht“ und nie Entwarnung.
    func isOpen(_ entry: LexiconEntry, in ingredient: ReadIngredient) -> Bool {
        if self.entry(forENumber: ingredient.eNumber)?.id == entry.id { return false }
        let printed = hits(ingredient.printed)
        return (printed.entries.isEmpty ? hits(ingredient.name) : printed).open.contains(entry.id)
    }

    /// Steht neben dem Bekannten noch etwas, das die Tabelle nicht kennt („Vollmilchschokolade“, „Reisprotein mit Xyz“)?
    func hasUnknownPart(_ ingredient: ReadIngredient) -> Bool { hits(ingredient.printed).unknownPart }

    func cachedGaps(_ key: String, _ find: () -> [ReadIngredient]) -> [ReadIngredient] {
        lock.lock()
        let known = gaps[key]
        lock.unlock()
        if let known { return known }
        let result = find()
        lock.lock()
        gaps[key] = result
        lock.unlock()
        return result
    }

    /// Alle Einträge zu einem beliebigen Textstück (für den Abgleich mit dem Volltext).
    func entries(inText text: String) -> [LexiconEntry] { hits(text).entries }

    /// Wörter, die ein Suchwort nur zufällig enthalten ("Tomatenfruchtfleisch" enthält "fleisch", ist aber Tomate).
    /// Sie werden vor der Suche überdeckt. Echte Komposita (Schweinefleisch, Schweinegelatine) bleiben davon unberührt.
    /// Neue Fehltreffer hier ergänzen, in Kleinschreibung ohne Umlaute (so wie `fold` sie liefert).
    static let neutralCompounds = [
        "fruchtfleisch", "kokosfleisch", "fleischtomate", "flachs", "butternut", "butternuss", "butternuß", "butterkurbis", "butterbohne", "buttersaure", "honeydew", "honigtau",
        "ginger beer", "root beer", "zuckeralkohol", "non-alcoholic",
        // Pflanzen und Pilze mit tierischem Namen
        "butterkohl", "butterpilz", "butterblume", "champagnerhefe", "buttersalat", "butterhauptel", "butterbirne", "butterrube", "butterfly", "buttercup", "butterhead", "butter bean",
        "butter lettuce", "milchling", "milk thistle", "honigpomelo", "honigbusch", "honeybush", "honeynut", "speckstein", "speckbirne", "wurstkraut",
        "austernpilz", "austernseitling", "austernsaitling", "oyster mushroom", "oesterzwam", "muschelnudel", "crab apple", "ziegenbart",
        "ochsenherz", "coeur de boeuf", "cœur de bœuf", "corazon de buey", "cuore di bue", "coracao de boi", "carne de membrillo", "haricots beurre",
        "haricot beurre", "couve manteiga", "couve-manteiga", "feijao manteiga", "feijao-manteiga", "alface manteiga", "boterbo", "botersla", "boterham",
        "orange rind", "lemon rind", "lime rind", "citrus rind", "wine gum", "weingummi",
        "vleestomat", "vleestomaat", "milchdistel", "milchstern", "apple butter", "buttermilk squash", "boterbloem", "lamb's lettuce", "lambs lettuce", "chicken of the woods",
        "egg fruit", "fish mint", "wine leaves", "pindakaas", "miel de cana", "mel de cana", "abobora manteiga", "creme de tartre", "cream soda", "blood orange", "bloedsinaasappel",
        // Kidneybohnen sind Bohnen; „kidney“ allein bleibt offen
        "kidneybohne", "kidney-bohne", "kidney bean", "kidneyboon", "kidneybon", "haricots kidney", "haricot kidney", "fagioli kidney",
        // Küchenkräuter heißen in den romanischen Sprachen „aromatisch“ und sind kein Aroma
        "herbes aromatiques", "plantes aromatiques", "hierbas aromaticas", "erbe aromatiche", "piante aromatiche", "ervas aromaticas",
        // Bierhefe ist Hefe; ob sie aus einer Brauerei stammt, steht nicht da
        "bierhefe", "beer yeast", "levure de biere", "levadura de cerveza", "lievito di birra", "levedura de cerveja", "biergist"
    ]
    /// Überdeckt solche Wörter. Es darf kein neues „ganzes Wort“ entstehen („Eifruchtfleisch“ → „ei~“ ist kein „ei“).
    static let neutralMark = "~"
    private static let foundMark = "#"

    func entry(forText text: String) -> LexiconEntry? {
        let list = hits(text).entries
        return list.first { $0.origins != [.alcohol] } ?? list.first
    }

    /// Alle Einträge, deren Suchwort im Text steckt. Längste Wörter zuerst; ein gefundenes Wort wird überdeckt,
    /// damit „Kakaobutter“ nicht auch noch „Butter“ trifft.
    private func hits(_ text: String) -> Hits {
        lock.lock()
        let known = found[text]
        lock.unlock()
        if let known { return known }
        let result = search(in: text)
        lock.lock()
        found[text] = result
        lock.unlock()
        return result
    }

    private static let numberWord = "Farbstoffe?|Emulgator(?:en)?|Stabilisator(?:en)?|Verdickungsmittel|Geliermittel|Konservierungsstoffe?|Antioxidationsmittel"
        + "|Säuerungsmittel|Säureregulator(?:en)?|Geschmacksverstärker|Süßungsmittel|Backtriebmittel|Trennmittel|Überzugsmittel|Feuchthaltemittel"
        + "|colou?rs?|emulsifiers?|stabili[sz]ers?|thickeners?|preservatives?|antioxidants?|acidity regulators?|flavou?r enhancers?|sweeteners?"
        + "|raising agents?|anti-?caking agents?|glazing agents?|humectants?|colorante?s?|émulsifiants?|stabilisants?|épaississants?|gélifiants?"
        + "|conservateurs?|antioxydants?|acidifiants?|exhausteurs? de goût|emulgentes?|estabilizantes?|espesantes?|conservadore?s?|conservantes?"
        + "|antioxidantes?|acidulantes?|potenciadore?s? del sabor|emulsionant[ei]|stabilizzant[ei]|addensant[ei]|conservant[ei]|antiossidant[ei]"
        + "|acidificant[ei]|corantes?|estabilizadore?s?|espessantes?|kleurstof(?:fen)?|stabilisatore?n?|verdikkingsmiddel(?:en)?|conserveermiddel(?:en)?"
        + "|barwniki?|emulgatory?|stabilizatory?"

    /// E-Nummern im Text: „Emulgator E471“, „INS 120“, „Farbstoff (120)“; aber nicht „Reife 200“ oder „Emulgator 200 mg“.
    private static func numbers(in text: String) -> [String] {
        func all(_ pattern: String, in text: String) -> [String] {
            var list: [String] = []
            var from = text.startIndex
            while from < text.endIndex, let range = text.range(of: pattern, options: .regularExpression, range: from..<text.endIndex) {
                list.append(String(text[range]))
                from = range.upperBound
            }
            return list
        }
        let amount = #"(?!\s*(?:%|m?g\b|ml\b|kcal|kJ))"#
        // „161g“ ist eine Nummer, „500g“ eine Menge; „100,120“ sind zwei Nummern, „120,5“ eine Zahl.
        let bare = #"(?:161g|\d{3,4}[a-fh-j]?)(?![\p{L}\d])(?![.,]\d{1,2}(?!\d))"# + amount
        let more = "(?:\\s*(?:,|;|/|und|and|et|y|e|en|i)\\s*\(bare))*"
        // „E160a, 120“: Nur die erste Nummer trägt das E.
        let direct = all(#"(?<![\p{L}\d])(?:[Ee]|INS|Ins|SIN)\s?[-‐‑–]?\s?\d{3,4}[a-jA-J]?(?![\p{L}\d])"# + amount + "(?i:\(more))", in: text)
        let classed = all("(?i)(?<![\\p{L}])(?:\(numberWord))[\\s:(\\[]*\(bare)\(more)", in: text)
        return (direct + classed).flatMap { all(#"\d{3,4}[a-jA-J]?"#, in: $0) }.map { "E" + $0 }
    }

    /// E-Nummern im Text, zu denen die Tabelle nichts sagt („E630“).
    func unknownNumbers(in text: String) -> [String] { Self.numbers(in: text).filter { entry(forENumber: $0) == nil }.map(Self.normalizedENumber) }

    /// Abschnitte, in denen gesucht wird: Ein Wort hinter dem Komma gehört nicht zum Wort davor.
    private static let breaks = CharacterSet(charactersIn: ",;:()[]{}/•·*")

    private func search(in printed: String) -> Hits {
        var result = Hits()
        let (text, homonyms) = Homonyms.open(in: Homonyms.cleared(printed))
        var sure = Set<String>()
        func add(_ entry: LexiconEntry, open: Bool = false) {
            if !result.entries.contains(where: { $0.id == entry.id }) { result.entries.append(entry) }
            if open { result.open.insert(entry.id) } else { sure.insert(entry.id) }
        }
        for id in homonyms { if let entry = entries.first(where: { $0.id == id }) { add(entry) } }
        for number in Self.numbers(in: text) { if let entry = entry(forENumber: number) { add(entry) } }
        let whole = " " + Self.fold(text) + " "
        // „Met“ ist nur allein der Honigwein; auf Niederländisch heißt es „mit“.
        if whole == " met " { for entry in entries where ["honey", "wine"].contains(entry.id) { add(entry) } }
        for item in commaKeys where whole.contains(item.key) { add(item.entry) }

        var rest: [String] = []
        for part in text.components(separatedBy: Self.breaks) {
            let folded = Self.fold(part)
            guard !folded.isEmpty else { continue }
            rest.append(search(segment: folded, add: add))
        }
        let folded = rest.joined(separator: " ")
        // Vanilleextrakt in jeder Schreibweise („Vanille-Extrakt“, „extrait naturel de vanille“): Alkohol ist üblich, also nie
        // stillschweigend als schlichtes Lebensmittel durchgehen lassen.
        if !result.entries.contains(where: { $0.id == "vanillaextract" }),
           Self.vanillaRoots.contains(where: { folded.contains($0) }),
           Self.extractRoots.contains(where: { folded.contains($0) }),
           let vanilla = entries.first(where: { $0.id == "vanillaextract" }) {
            add(vanilla)
        }
        // Käse mit ausdrücklich mikrobiellem Lab: Die Frage nach dem Lab ist beantwortet, es bleibt Milch.
        if result.entries.contains(where: { $0.id == "microrennet" }), let cheese = result.entries.firstIndex(where: { $0.id == "cheese" }) {
            let open = !sure.contains("cheese")
            result.entries.remove(at: cheese)
            if let dairy = entries.first(where: { $0.id == "dairy" }) { add(dairy, open: open) }
        }
        // Alkohol im Aroma oder Vanilleextrakt ist Trägerstoff: Er wird über das Alkohol-Merkmal bewertet.
        let flavoured = result.entries.contains { ["aroma", "vanillaextract", "rumaroma"].contains($0.id) }
        result.carrierAlcohol = flavoured && result.entries.contains { $0.origins == [.alcohol] }
        if result.carrierAlcohol { result.entries.removeAll { $0.origins == [.alcohol] } }
        result.open.subtract(sure)
        result.unknownPart = !result.entries.isEmpty && (rest.contains { !isExplained($0) } || holdsOpen(text, found: rest) || !unknownNumbers(in: text).isEmpty)
        return result
    }

    /// Ein Abschnitt ohne Komma und Klammer. Gibt zurück, was nach dem Überdecken der Funde übrig bleibt.
    private func search(segment: String, add: (LexiconEntry, Bool) -> Void) -> String {
        var folded = " " + segment + " "
        for word in Self.neutralCompounds { folded = folded.replacingOccurrences(of: word, with: Self.neutralMark) }
        // „Kokosmilchschokolade“, „coconut milk chocolate“: Milchschokolade mit Kokos, keine Kokosmilch. „Plant-based“ ist ein Wort.
        for (word, split) in [("milchschokolade", "~ milchschokolade"), (" milk chocolate", " ~ milk chocolate"), ("melkchocolade", "~ melk chocolade"),
                              ("plant-based", "plantbased"), ("plant based", "plantbased")] {
            folded = folded.replacingOccurrences(of: word, with: split)
        }
        if let plant = entries.first(where: { $0.id == "plantmilk" }), let dairy = entries.first(where: { $0.id == "dairy" }) {
            let masked = PlantWording.mask(folded)
            folded = masked.text
            if masked.plant { add(plant, false) }
            if masked.open { add(dairy, true) }
        }
        // „Alkoholfreies Bier“: Rest-Alkohol ist möglich, sicher ist er nicht.
        let alcoholFree = segment.contains("alkoholfrei") || segment.contains("alcohol-free") || segment.contains("alcohol free")
            || segment.contains("sans alcool") || segment.contains("sin alcohol")
        for item in keyIndex {
            while let range = Self.range(of: item, in: folded) {
                let words = Self.words(in: folded, around: range)
                let isAnimal = item.entries.allSatisfy { !$0.origins.contains(.plant) && $0.vegan != .ok }
                let inside = words.inside
                if isAnimal, !item.entries.contains(where: { $0.origins.contains(.alcohol) }),
                   PlantWording.statesPlant(words: words.list, around: words.index), let plant = entries.first(where: { $0.id == "plantmilk" }) {
                    add(plant, false)
                    // „vegane Butter“ ganz überdecken, sonst bliebe „vegane“ als unbekannter Rest.
                    folded.replaceSubrange(range, with: PlantWording.plantMark)
                    continue
                }
                for entry in item.entries {
                    let taste = isAnimal && PlantWording.isOnlyTaste(words: words.list, at: words.index)
                    let open = item.openAlways || (item.openInside && inside) || taste || (alcoholFree && entry.origins == [.alcohol])
                    add(entry, open)
                }
                folded.replaceSubrange(range, with: Self.foundMark)
            }
        }
        // „Rumaroma“, „Weinschorle“: Was neben dem Fund steht, kann selbst ein kurzes Suchwort sein.
        for token in folded.split(whereSeparator: { $0 == " " || $0 == "-" }) where token.contains(Self.foundMark) && !token.contains(Self.neutralMark) {
            for piece in token.split(separator: Character(Self.foundMark)) where piece.count < 5 {
                for item in keyIndex where item.key == piece { item.entries.forEach { add($0, true) } }
            }
        }
        return folded
    }

    /// Die Wörter des Abschnitts und das, in dem der Fund steckt.
    private static func words(in text: String, around range: Range<String.Index>) -> (list: [String], index: Int, inside: Bool) {
        let isEdge: (Character) -> Bool = { $0 == " " || $0 == "-" || $0 == "'" }
        let before = text[..<range.lowerBound], after = text[range.upperBound...]
        let head = before.split(whereSeparator: isEdge).map(String.init)
        let tail = after.split(whereSeparator: isEdge).map(String.init)
        let opensWord = before.last.map(isEdge) ?? true, closesWord = after.first.map(isEdge) ?? true
        var word = String(text[range])
        var left = head, right = tail
        if !opensWord, let last = left.popLast() { word = last + word }
        if !closesWord, let first = right.first { word += first; right.removeFirst() }
        return (left + [word] + right, left.count, !(opensWord && closesWord))
    }

    /// Ist jedes übrige Wort bekannt („#pulver“, „entrahmt“)? Sonst steckt im Namen etwas, das niemand geprüft hat.
    private func isExplained(_ rest: String) -> Bool {
        var known = rest
        for name in Self.enhancers { known = known.replacingOccurrences(of: name, with: " ") }
        let bare = known.replacingOccurrences(of: #"(?<![\p{L}\d])(?:e|ins|sin)\s?-?\d{3,4}[a-j]?(?![\p{L}\d])|\d+([.,]\d+)?[a-j]?"#, with: " ", options: .regularExpression)
        let marks = Set(Self.foundMark + PlantWording.plantMark + PlantWording.openMark)
        return bare.split(whereSeparator: { $0 == " " || $0 == "-" || $0 == "'" }).allSatisfy { token in
            // Ohne Fugen und Endungen: „Butter|n“, „Schwein|e|fett“.
            token.split(whereSeparator: marks.contains).allSatisfy { piece in
                (token.contains(where: marks.contains) && Self.joints.contains(String(piece))) || Self.small.contains(String(piece))
                    || plainPieces(String(piece)) != nil
            }
        }
    }

    /// „Geschmacksverstärker“ in Sprachen, in denen er aus mehreren Wörtern besteht. „Geschmack“ allein bleibt unbekannt.
    private static let enhancers = ["flavour enhancer", "flavor enhancer", "exhausteur de goût", "potenciador del sabor", "potenciadores del sabor",
                                    "esaltatore di sapidità", "esaltatori di sapidità", "intensificador de sabor", "wzmacniacz smaku"].map { Lexicon.fold($0) }
    private static let joints: Set<String> = ["n", "s", "e", "en", "er", "es", "ern", "x", "le", "a", "u", "y", "i", "em", "ow", "owa", "owe", "owy"]
    private static let small: Set<String> = ["l", "d", "of", "from", "vom", "von", "der", "aus", "e", "a", "o", "y", "i", "und", "and", "et", "en", "w", "z", "ze", "da", "do", "di", "de"]

    /// Wortstämme in allen acht Sprachen (so wie `fold` sie liefert).
    private static let vanillaRoots = ["vanil", "vainill", "vanigl", "baunilh", "wanili"]
    private static let extractRoots = ["extrak", "extrac", "extrai", "extrat", "ekstrak", "estratt"]

    private static func range(of item: SearchKey, in text: String) -> Range<String.Index>? {
        guard item.mode != .inside else { return text.range(of: item.key, options: .literal) }
        var from = text.startIndex
        let edges: Set<Character> = [" ", "-", "'"]
        while let range = text.range(of: item.key, options: .literal, range: from..<text.endIndex) {
            // Der Text beginnt und endet immer mit einem Leerzeichen, davor und danach steht also ein Zeichen.
            let before = range.lowerBound > text.startIndex ? text[text.index(before: range.lowerBound)] : " "
            if edges.contains(before) {
                if item.mode == .stem { return range }
                let tail = text[range.upperBound...].prefix { !edges.contains($0) }
                // Einfache Mehrzahl langer Wörter: „carmines“, „fromages“.
                if tail.isEmpty || (item.key.count >= 5 && (tail == "s" || tail == "es")) { return range.lowerBound..<tail.endIndex }
            }
            from = range.upperBound
        }
        return nil
    }

    // MARK: Schlichte Lebensmittel

    /// „Zucker“, „Weizenvollkornmehl“, „farine de blé“: Der Name sagt schon, dass nichts Tierisches darin ist.
    /// Nur wahr, wenn jedes Wort bekannt ist; „Zucker mit Xyz“ bleibt offen.
    func isPlain(_ ingredient: ReadIngredient) -> Bool {
        // „Salz (E630)“: Steht irgendwo eine Nummer, die die Tabelle nicht kennt, entwarnt auch der schlichte Name nicht.
        let hasUnknownNumber = [ingredient.printed, ingredient.name, ingredient.eNumber].contains { !unknownNumbers(in: $0).isEmpty }
        return !hasUnknownNumber && [ingredient.printed, ingredient.name].contains { isPlain($0) }
    }

    /// Nur Bezeichnungen wie „Säuerungsmittel“ oder „entrahmt“, keine Zutat für sich.
    func isLabel(_ text: String) -> Bool { isExplained(Self.fold(text)) && !isPlain(text) }

    /// Ein einzelnes gefaltetes Wort, das die Liste der schlichten Lebensmittel kennt.
    func isKnownWord(_ word: String) -> Bool { plainPieces(word) != nil }

    /// Nur bekannte Wörter, auch wenn sie nichts beweisen: „pflanzliche Öle“, „Gewürze“ vor einer Klammer.
    func isGeneric(_ text: String) -> Bool { isKnown(Self.fold(text)).known }

    func isPlain(_ printed: String) -> Bool {
        guard unknownNumbers(in: printed).isEmpty else { return false }
        if plainNames.contains(Self.fold(printed)) { return true }
        let text = Homonyms.cleared(printed)
        guard !holdsOpen(text) else { return false }
        let bare = text.replacingOccurrences(of: #"\d+([.,]\d+)?\s*%?"#, with: " ", options: .regularExpression)
        // „Natursauerteig (Roggen, Wasser)“, „Trennmittel: Reismehl“: Jeder Abschnitt muss für sich feststehen, bloße Bezeichnungen dürfen dabei sein.
        let sections = bare.components(separatedBy: Self.breaks).map { Self.fold($0) }.filter { !$0.isEmpty }
        let named = sections.filter { plainNames.contains($0) }
        if !named.isEmpty { return sections.allSatisfy { plainNames.contains($0) || isKnown($0).known } }
        return isKnown(Self.fold(bare)).sure
    }

    // MARK: Vage Wörter, die einen Abschnitt offen halten (Nachprüfung k1)

    private static func words(_ text: String) -> Set<String> { Set(text.split(whereSeparator: \.isWhitespace).map { fold(String($0)) }) }
    /// Fleisch oder Gemüse, auch neben anderem: „Filet mit Pfeffer“.
    private static let alwaysVague = words("hack gehakt filet filets fillet fillets filete filetes filetto filetti filé filés")
    /// Offen, wenn der Abschnitt sonst nichts sagt: „Weizenmehl, Fett“, „farina, grassi“.
    private static let vagueAlone = words("""
    fett fette haut rind hart eiweiß eiweiss protein proteine proteins fat fats skin graisse graisses peau protéine protéines grasa grasas piel proteína proteínas grasso grassi pelle proteina
    gordura gorduras pele vet vetten huid eiwit eiwitten tłuszcz tłuszcze skóra białko białka crudo cotto
    """)
    private static let emulsifiers = words("emulgator emulgatoren emulgatory emulsifier emulsifiers émulsifiant émulsifiants emulgente emulgentes emulsionante emulsionantes emulsionanti")
    private static let proteinStarts = ["protein", "eiweiss", "eiweiß", "eiwit", "bialk"].map(fold)
    private static let tasteStarts = ["vanil", "vainill", "vanigl", "baunilh", "wanili", "kakao", "cacao", "cocoa", "cacau", "schoko", "choco", "erdbeer", "strawberr", "fraise", "fresa", "fragol",
                                      "morango", "aardbei", "truskawk", "banan", "kaffee", "coffee", "zimt"].map(fold)
    /// Fertige Mischungen, deren Rezept offen ist: Currypaste enthält oft Garnelen (k6).
    private static let openDishes = ["curry paste", "currypaste", "curry-paste", "curry pasta", "pasta de curry", "pâte de curry", "pasta di curry", "pasta curry", "kerriepasta"].map(fold)

    /// „Speisefett“, „bakvet“: Fett ohne Herkunft, auch zusammengesetzt.
    private static let vagueEnds = ["speisefett", "backfett", "bratfett", "siedefett", "frittierfett", "kochfett", "streichfett", "bakvet", "frituurvet"]
    /// Haut und Schale: „Mandeln mit Haut“ sagt nichts Offenes.
    private static let coats = words("haut skin peau piel pelle pele huid skóra rind")
    /// Bindewörter, hinter denen eine weitere Zutat steht, und solche, hinter denen auch eine Eigenschaft stehen kann.
    private static let joiners = words("und and et y e i en ed oder or ou o of lub")
    private static let withs = words("mit in with con avec com met z w dans em nel")

    /// „Fett“, „Haut“, „Protein“ allein: Woher es kommt, steht nicht da. Mengen zählen nicht mit.
    func isVague(_ text: String) -> Bool {
        let tokens = Self.fold(text).split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init).filter { $0.contains(where: \.isLetter) }
        let state = isKnown(tokens.joined(separator: " "))
        guard state.known else { return false }
        if tokens.count == 1, Self.vagueEnds.contains(tokens[0]) { return true }
        return !state.sure && tokens.contains { Self.vagueAlone.contains($0) || Self.vagueEnds.contains($0) }
    }

    /// Steht das Wort für sich allein da und sagt nicht, woraus es ist („Hack“, „Korn“, „Emulgator“, „Speisefett“)? Für den Abgleich mit dem Volltext (Rest r2).
    func isOpenAlone(_ text: String) -> Bool { isVague(text) || holdsOpen(text) }

    /// Ein Stück ohne Komma zerfällt an „und“ und „mit“ in weitere Zutaten: „Zucker und Fett“, „Kartoffeln in Fett gebraten“ (Rest r3).
    /// Sagt das Stück selbst, dass es pflanzlich ist, oder gehört ein Bindestrich dazu („Sonnenblumenöl und -fett“), bleibt es ganz.
    private func hidesVague(_ section: String) -> Bool {
        guard !Self.statesPlant(section) else { return false }
        var parts: [(words: [String], isAdded: Bool)] = [([], false)]
        for word in section.split(separator: " ").map(String.init) {
            if Self.joiners.contains(word) { parts.append(([], false)) } else if Self.withs.contains(word) { parts.append(([], true)) } else { parts[parts.count - 1].words.append(word) }
        }
        guard parts.count > 1 else { return false }
        return parts.contains { part in
            guard let first = part.words.first, !first.hasPrefix("-") else { return false }
            if part.words.filter({ $0.contains(where: \.isLetter) }) == ["korn"] { return true }
            // „Kakao mit 10 % Fett“ nennt den Gehalt, „Mandeln mit Haut“ die Schale.
            if part.isAdded, part.words.contains(where: { $0.contains(where: \.isNumber) || Self.coats.contains($0) }) { return false }
            return isVague(part.words.joined(separator: " "))
        }
    }

    /// Steht in einem Abschnitt nur ein vages Wort, beweist das Bekannte daneben nichts dafür. `found`: die Abschnitte nach der Suche in der
    /// Tabelle; was dort gefunden wurde („filet de saumon“), erklärt das Wort. Ohne Funde zählt auch „Emulgator“ allein.
    private func holdsOpen(_ text: String, found: [String]? = nil) -> Bool {
        let whole = Self.fold(text)
        if Self.openDishes.contains(where: { (" " + whole + " ").contains(" " + $0) }) { return true }
        var sections: [(folded: String, end: Character)] = []
        var current = ""
        for sign in text + "," {
            guard sign.unicodeScalars.allSatisfy(Self.breaks.contains) else { current.append(sign); continue }
            let folded = Self.fold(current)
            if !folded.isEmpty { sections.append((folded, sign)) } else if let last = sections.indices.last, "([".contains(sign) { sections[last].end = sign }
            current = ""
        }
        for (index, section) in sections.enumerated() {
            if let found, found.indices.contains(index), found[index].contains(where: { "#§¿".contains($0) }) {
                // Neben dem Fund kann in demselben Stück noch Vages stehen: „Milch und Fett“.
                if hidesVague(found[index]) { return true }
                continue
            }
            let tokens = section.folded.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init).filter { $0.contains(where: \.isLetter) }
            // „Korn“ allein ist Getreide oder Schnaps.
            if tokens == ["korn"] || tokens.contains(where: Self.alwaysVague.contains) { return true }
            // „Vanille Proteinpulver“: Der Geschmack sagt nicht, woraus das Eiweiß ist.
            let sure = tokens.filter { isKnown($0).sure }
            if tokens.contains(where: { token in Self.proteinStarts.contains { token.hasPrefix($0) } && !isKnown(token).sure }),
               sure.allSatisfy({ token in Self.tasteStarts.contains { token.hasPrefix($0) } }), sections.count > 1 || !sure.isEmpty {
                if !isAnnounced(section.end, next: index + 1 < sections.count ? sections[index + 1].folded : nil) { return true }
            }
            // „Kakaopulver (Fett 10 %)“: der Gehalt, keine weitere Zutat.
            if index > 0, "([".contains(sections[index - 1].end), section.folded.contains(where: \.isNumber), isKnown(sections[index - 1].folded).sure { continue }
            guard isVague(section.folded) || hidesVague(section.folded) || (found == nil && isKnown(section.folded).known && !isKnown(section.folded).sure && tokens.contains(where: Self.emulsifiers.contains)) else { continue }
            if !isAnnounced(section.end, next: index + 1 < sections.count ? sections[index + 1].folded : nil) { return true }
        }
        return false
    }

    /// „Fett (Palm)“, „Emulgator: Sonnenblume“: Was gemeint ist, folgt gleich.
    private func isAnnounced(_ end: Character, next: String?) -> Bool {
        guard "([:{".contains(end), let next else { return false }
        return plainNames.contains(next) || isKnown(next).sure || !entries(inText: next).isEmpty
    }

    /// Ist jedes Wort bekannt, und ist eines dabei, das für sich etwas beweist?
    private func isKnown(_ folded: String) -> (known: Bool, sure: Bool) {
        let tokens = folded.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
        var sure = false
        for token in tokens {
            guard let pieces = plainPieces(token) else { return (false, false) }
            if pieces.contains(where: { !plainWeak.contains($0) }) { sure = true }
        }
        return (true, sure)
    }

    /// Zerlegt ein Wort in bekannte Teile („weizen“ + „mehl“), auch mit Fugen-n/-s („Sonnenblume-n-öl“). `nil` = unbekannt.
    private func plainPieces(_ word: String) -> [String]? {
        if plainWords.contains(word) || plainParts.contains(word) { return [word] }
        let letters = Array(word)
        var best = [[String]?](repeating: nil, count: letters.count + 1)
        best[0] = []
        for end in letters.indices.map({ $0 + 1 }) {
            for start in 0..<end where best[end] == nil {
                guard let before = best[start] else { continue }
                let piece = String(letters[start..<end])
                if plainParts.contains(piece) {
                    best[end] = before + [piece]
                } else if !before.isEmpty, end < letters.count, piece == "n" || piece == "s" {
                    best[end] = before
                }
            }
        }
        return best[letters.count]
    }

    /// Sagt der Text selbst, dass die Zutat pflanzlich ist („E471 (pflanzlich)“)?
    static func statesPlant(_ text: String) -> Bool {
        let words = fold(text).split(separator: " ").map(String.init)
        guard !words.contains(where: { ["nicht", "not", "non", "no", "pas", "niet", "nie"].contains($0) }) else { return false }
        let starts = ["pflanzlich", "vegan", "plantaardig", "roslinn", "plant-based"]
        let exact: Set<String> = ["vegetal", "vegetale", "vegetable"]
        // „vegetales“, „vegetali“ heißen auch „Gemüse“: Nur nach einer Mehrzahl ist es das Eigenschaftswort („grasas vegetales“).
        let plural: Set<String> = ["vegetales", "vegetais", "vegetali", "vegetaux"]
        return words.enumerated().contains { index, word in
            if exact.contains(word) || starts.contains(where: { word.hasPrefix($0) }) { return true }
            guard plural.contains(word), index > 0, let last = words[index - 1].last else { return false }
            return word == "vegetali" ? last == "i" : last == "s" || last == "x"
        }
    }

    /// Suche im Lexikon (Name, Nummer, Suchwort).
    func search(_ query: String) -> [LexiconEntry] {
        let q = Self.fold(query).replacingOccurrences(of: " ", with: "")
        guard !q.isEmpty else { return entries }
        return entries.filter { entry in
            entry.e.lowercased().replacingOccurrences(of: " ", with: "").contains(q)
                || Self.fold(entry.de).replacingOccurrences(of: " ", with: "").contains(q)
                || Self.fold(entry.en).replacingOccurrences(of: " ", with: "").contains(q)
                || Self.fold(entry.name).replacingOccurrences(of: " ", with: "").contains(q)
                || entry.keys.contains { Self.fold($0).replacingOccurrences(of: " ", with: "").contains(q) }
        }
    }
}


/// Übersetzung eines Tabellen-Eintrags in eine weitere App-Sprache (FR, ES, IT, PT, NL, PL).
struct LexiconTranslation: Codable, Equatable {
    let name: String
    let why: String
    let ask: String
}

/// Lädt `Resources/lexicon.<code>.json` einmal je Sprache (nur Anzeige; die Einstufung bleibt in `Lexicon.json`).
enum LexiconTranslations {
    private static var cache: [String: [String: LexiconTranslation]] = [:]
    private static let lock = NSLock()

    static func entry(_ id: String, language: String, bundle: Bundle = .main) -> LexiconTranslation? {
        guard language != "de", language != "en" else { return nil }
        return table(language, bundle: bundle)[id]
    }

    static func table(_ language: String, bundle: Bundle = .main) -> [String: LexiconTranslation] {
        lock.lock(); defer { lock.unlock() }
        if let cached = cache[language] { return cached }
        let loaded = bundle.url(forResource: "lexicon.\(language)", withExtension: "json")
            .flatMap { try? Data(contentsOf: $0) }
            .flatMap { try? JSONDecoder().decode([String: LexiconTranslation].self, from: $0) } ?? [:]
        cache[language] = loaded
        return loaded
    }
}

private extension String {
    var nonEmpty: String? { isEmpty ? nil : self }
}
