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
struct LexiconEntry: Codable, Identifiable, Equatable {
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

    enum CodingKeys: String, CodingKey {
        case version, entries
        case validUntil = "valid_until"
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
    /// Alle Suchwörter, längste zuerst (damit "Kakaobutter" vor "Butter" greift).
    private let keyIndex: [(key: String, entry: LexiconEntry)]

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
            .sorted { $0.key.count > $1.key.count }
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
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de"))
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
        // "E472f" ist nicht einzeln geführt, aber wie die Familie E472 zu behandeln.
        let family = String(key.prefix { $0.isNumber || $0 == "E" })
        guard family.count >= 4 else { return nil }
        // Fester Treffer statt zufälliger Reihenfolge des Wörterbuchs: das kleinste Familienmitglied (E472a vor E472b).
        return byENumber.filter { $0.key.hasPrefix(family) }.min { $0.key < $1.key }?.value
    }

    /// Eintrag für eine Zutat: zuerst die E-Nummer, dann das längste passende Wort im gedruckten Text, dann im Namen.
    func match(_ ingredient: ReadIngredient) -> LexiconEntry? {
        if let entry = entry(forENumber: ingredient.eNumber) { return entry }
        for text in [ingredient.printed, ingredient.name] {
            if let entry = entry(forText: text) { return entry }
        }
        return nil
    }

    /// Wörter, die ein Suchwort nur zufällig enthalten ("Tomatenfruchtfleisch" enthält "fleisch", ist aber Tomate).
    /// Sie werden vor der Suche überdeckt. Echte Komposita (Schweinefleisch, Schweinegelatine) bleiben davon unberührt.
    /// Neue Fehltreffer hier ergänzen, in Kleinschreibung ohne Umlaute (so wie `fold` sie liefert).
    static let neutralCompounds = ["fruchtfleisch", "kokosfleisch", "fleischtomate"]

    func entry(forText text: String) -> LexiconEntry? {
        var folded = " " + Self.fold(text) + " "
        // "#" statt Leerzeichen: Es darf kein neues "ganzes Wort" entstehen ("Eifruchtfleisch" → "ei#" ist kein "ei").
        for word in Self.neutralCompounds {
            folded = folded.replacingOccurrences(of: word, with: "#")
        }
        // Eine E-Nummer im Text ("Emulgator E471")?
        if let range = text.range(of: #"[Ee]\s?-?\d{3,4}[a-jA-J]?"#, options: .regularExpression),
           let entry = entry(forENumber: String(text[range])) {
            return entry
        }
        // Alkohol in einer Zusammensetzung ("Aroma (mit Alkohol)") ist meist nur Trägerstoff:
        // dann zählt die eigentliche Zutat, der Alkohol wird über das Alkohol-Merkmal bewertet.
        var alcoholOnly: LexiconEntry?
        for item in keyIndex {
            // Kurze Wörter (Ei, Lab, Rum) nur als ganzes Wort, lange auch in Wortzusammensetzungen (Schweinegelatine).
            let hit = item.key.count < 5 ? folded.contains(" \(item.key) ") : folded.contains(item.key)
            guard hit else { continue }
            if item.entry.origins == [.alcohol] {
                if alcoholOnly == nil { alcoholOnly = item.entry }
                continue
            }
            return item.entry
        }
        return alcoholOnly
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
