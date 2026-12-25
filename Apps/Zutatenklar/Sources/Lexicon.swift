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

    enum CodingKeys: String, CodingKey {
        case version, entries, plain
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
}

/// Die Zutaten-Tabelle der App. Namen und Nummern nach der EU-Zusatzstoffliste, Herkunft und Einstufung
/// von Zutatenklar zusammengestellt (Stand in `version`).
final class Lexicon {
    static let shared = Lexicon.load()

    let version: String
    let validUntil: String?
    let entries: [LexiconEntry]
    private let byENumber: [String: LexiconEntry]
    /// Alle Suchwörter, längste zuerst (damit "Kakaobutter" vor "Butter" greift).
    private let keyIndex: [(key: String, entry: LexiconEntry)]
    private let plainParts: Set<String>
    private let plainWords: Set<String>
    private let plainWeak: Set<String>
    private let lock = NSLock()
    /// Schon nachgeschlagene Texte: Listen fragen dieselben Zutaten sehr oft ab.
    private var found: [String: Hits] = [:]

    private struct Hits {
        var entries: [LexiconEntry] = []
        /// Alkohol steht nur als Trägerstoff dabei, z. B. „Aroma (mit Alkohol)“.
        var carrierAlcohol = false
    }

    init(file: LexiconFile) {
        version = file.version
        validUntil = file.validUntil
        entries = file.entries
        var map: [String: LexiconEntry] = [:]
        for entry in file.entries where !entry.e.isEmpty { map[entry.e.uppercased()] = entry }
        byENumber = map
        // Suchwörter: eigene Schlüssel (DE/EN) plus die übersetzten Namen aus `lexicon.<code>.json` (FR, ES, IT, PT, NL, PL),
        // damit auch Etiketten aus diesen Ländern (Importware) gefunden werden. Nur Namen ab 4 Zeichen (keine Zufallstreffer).
        let translated: [(key: String, entry: LexiconEntry)] = AppLanguageChoice.supported
            .filter { $0 != "de" && $0 != "en" }
            .flatMap { code -> [(key: String, entry: LexiconEntry)] in
                let table = LexiconTranslations.table(code)
                return file.entries.compactMap { entry in
                    guard let name = table[entry.id]?.name else { return nil }
                    let key = Lexicon.fold(name.components(separatedBy: "(").first ?? name)
                    return key.count >= 4 ? (key: key, entry: entry) : nil
                }
            }
        keyIndex = (file.entries.flatMap { entry in entry.keys.map { (key: Lexicon.fold($0), entry: entry) } } + translated)
            .filter { !$0.key.isEmpty }
            .sorted { $0.key.count > $1.key.count }
        plainParts = Set((file.plain?.parts ?? []).map { Lexicon.fold($0) })
        plainWords = Set((file.plain?.words ?? []).map { Lexicon.fold($0) })
        plainWeak = Set((file.plain?.weak ?? []).map { Lexicon.fold($0) })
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

    /// "e 471", "E-471", "e471 " → "E471"; alles andere → "".
    static func normalizedENumber(_ text: String) -> String {
        let compact = text.uppercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "-", with: "")
        guard let match = compact.range(of: #"^E\d{3,4}[A-J]?(\([IVX]+\))?$"#, options: .regularExpression) else { return "" }
        return String(compact[match]).replacingOccurrences(of: #"\(.*\)"#, with: "", options: .regularExpression)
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

    /// Wörter, die ein Suchwort nur zufällig enthalten ("Tomatenfruchtfleisch" enthält "fleisch", ist aber Tomate).
    /// Sie werden vor der Suche überdeckt. Echte Komposita (Schweinefleisch, Schweinegelatine) bleiben davon unberührt.
    /// Neue Fehltreffer hier ergänzen, in Kleinschreibung ohne Umlaute (so wie `fold` sie liefert).
    static let neutralCompounds = ["fruchtfleisch", "kokosfleisch", "fleischtomate", "flachs", "butternut", "butterkurbis",
                                   "butterbohne", "buttersaure", "honeydew", "honigtau", "hirschhornsalz", "mleczan",
                                   "ginger beer", "root beer", "zuckeralkohol", "alkoholfrei", "alcohol-free", "non-alcoholic"]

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

    private func search(in text: String) -> Hits {
        var list: [LexiconEntry] = []
        func add(_ entry: LexiconEntry) {
            if !list.contains(where: { $0.id == entry.id }) { list.append(entry) }
        }
        // E-Nummern im Text ("Emulgator E471"), aber nicht "Reife 200".
        let pattern = #"(?<![\p{L}\d])[Ee]\s?-?\d{3,4}[a-jA-J]?(?![\p{L}\d])"#
        var from = text.startIndex
        while from < text.endIndex,
              let range = text.range(of: pattern, options: .regularExpression, range: from..<text.endIndex) {
            if let entry = entry(forENumber: String(text[range])) { add(entry) }
            from = range.upperBound
        }
        var folded = " " + Self.fold(text) + " "
        // "#" statt Leerzeichen: Es darf kein neues "ganzes Wort" entstehen ("Eifruchtfleisch" → "ei#" ist kein "ei").
        for word in Self.neutralCompounds { folded = folded.replacingOccurrences(of: word, with: "#") }
        for item in keyIndex {
            // Kurze Wörter (Ei, Lab, Rum) nur als ganzes Wort, lange auch in Wortzusammensetzungen (Schweinegelatine).
            guard let range = Self.range(of: item.key, in: folded, wholeWord: item.key.count < 5) else { continue }
            folded.replaceSubrange(range, with: "#")
            add(item.entry)
        }
        // Vanilleextrakt in jeder Schreibweise („Vanille-Extrakt“, „extrait naturel de vanille“): Alkohol ist üblich, also nie
        // stillschweigend als schlichtes Lebensmittel durchgehen lassen.
        if !list.contains(where: { $0.id == "vanillaextract" }),
           Self.vanillaRoots.contains(where: { folded.contains($0) }),
           Self.extractRoots.contains(where: { folded.contains($0) }),
           let vanilla = entries.first(where: { $0.id == "vanillaextract" }) {
            add(vanilla)
        }
        // Käse mit ausdrücklich mikrobiellem Lab: Die Frage nach dem Lab ist beantwortet, es bleibt Milch.
        if list.contains(where: { $0.id == "microrennet" }), let cheese = list.firstIndex(where: { $0.id == "cheese" }) {
            list.remove(at: cheese)
            if let dairy = entries.first(where: { $0.id == "dairy" }) { add(dairy) }
        }
        // Alkohol im Aroma oder Vanilleextrakt ist Trägerstoff: Er wird über das Alkohol-Merkmal bewertet.
        let carried = list.contains { ["aroma", "vanillaextract"].contains($0.id) } && list.contains { $0.origins == [.alcohol] }
        if carried { list.removeAll { $0.origins == [.alcohol] } }
        return Hits(entries: list, carrierAlcohol: carried)
    }

    /// Wortstämme in allen acht Sprachen (so wie `fold` sie liefert).
    private static let vanillaRoots = ["vanil", "vainill", "vanigl", "baunilh", "wanili"]
    private static let extractRoots = ["extrak", "extrac", "extrai", "extrat", "ekstrak", "estratt"]

    private static func range(of key: String, in text: String, wholeWord: Bool) -> Range<String.Index>? {
        guard wholeWord else { return text.range(of: key, options: .literal) }
        var from = text.startIndex
        let edges: Set<Character> = [" ", "-"]
        while let range = text.range(of: key, options: .literal, range: from..<text.endIndex) {
            // Der Text beginnt und endet immer mit einem Leerzeichen, davor und danach steht also ein Zeichen.
            let before = range.lowerBound > text.startIndex ? text[text.index(before: range.lowerBound)] : " "
            let after = range.upperBound < text.endIndex ? text[range.upperBound] : " "
            if edges.contains(before), edges.contains(after) { return range }
            from = range.upperBound
        }
        return nil
    }

    // MARK: Schlichte Lebensmittel

    /// „Zucker“, „Weizenvollkornmehl“, „farine de blé“: Der Name sagt schon, dass nichts Tierisches darin ist.
    /// Nur wahr, wenn jedes Wort bekannt ist; „Zucker mit Xyz“ bleibt offen.
    func isPlain(_ ingredient: ReadIngredient) -> Bool {
        [ingredient.printed, ingredient.name].contains { isPlain($0) }
    }

    func isPlain(_ text: String) -> Bool {
        let bare = text.replacingOccurrences(of: #"\d+([.,]\d+)?\s*%?"#, with: " ", options: .regularExpression)
        let tokens = Self.fold(bare).split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
        var sure = false
        for token in tokens {
            guard let pieces = plainPieces(token) else { return false }
            if pieces.contains(where: { !plainWeak.contains($0) }) { sure = true }
        }
        return sure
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
        let starts = ["pflanzlich", "vegan", "vegetal", "vegetabl", "plantaardig", "roslinn", "plant-based"]
        return words.contains { word in starts.contains { word.hasPrefix($0) } }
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
