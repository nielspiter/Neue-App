import Foundation
import PhotoCore

// MARK: - Die 14 Hauptallergene der EU

/// Die 14 Hauptallergene nach EU-Verordnung 1169/2011, Anhang II. Die Kennungen sind dieselben wie im Proxy
/// (`proxy/src/recipes/allergy.ts`).
enum Allergen: String, CaseIterable, Identifiable, Codable {
    case gluten, crustaceans, eggs, fish, peanuts, soy, milk, nuts, celery, mustard, sesame, sulphites, lupin, molluscs

    var id: String { rawValue }

    var title: String { T("allergen.\(rawValue)") }
    /// Kurzer Name nur für den Start-Satz (D8): "Nüsse" statt "Schalenfrüchte (Nüsse)". Sonst wie `title`.
    var shortTitle: String { self == .nuts ? T("allergen.nuts.short") : title }
    /// Beispiele, woran man es erkennt (z. B. "Weizen, Roggen, Gerste, Hafer").
    var examples: String { T("allergen.\(rawValue).ex") }

    /// Buchstabe der österreichischen Allergen-Kennzeichnung (A bis R), die auch viele Speisekarten in Deutschland nutzen.
    var letter: String {
        switch self {
        case .gluten: return "A"
        case .crustaceans: return "B"
        case .eggs: return "C"
        case .fish: return "D"
        case .peanuts: return "E"
        case .soy: return "F"
        case .milk: return "G"
        case .nuts: return "H"
        case .celery: return "L"
        case .mustard: return "M"
        case .sesame: return "N"
        case .sulphites: return "O"
        case .lupin: return "P"
        case .molluscs: return "R"
        }
    }

    var symbol: String {
        switch self {
        case .gluten: return "laurel.leading"
        case .crustaceans: return "water.waves"
        // D10: eindeutige Bilder (Pfanne für Eier, Muschel für Weichtiere), kein Symbol doppelt mit der Stärke.
        // Lauf 7 (D47): alle als Umriss, gleich schwer (vorher gefüllte und Umriss-Symbole gemischt).
        case .eggs: return "frying.pan"
        case .fish: return "fish"
        case .peanuts: return "allergens"
        case .soy: return "leaf"
        case .milk: return "drop"
        case .nuts: return "tree"
        case .celery: return "carrot"
        case .mustard: return "circle.hexagongrid"
        case .sesame: return "circle.grid.3x3"
        case .sulphites: return "wineglass"
        case .lupin: return "camera.macro"
        case .molluscs: return "fossil.shell"
        }
    }

    /// Begriff für die KI.
    var promptValue: String { rawValue }
}

// MARK: - Wie stark die Reaktion ist

enum Severity: String, CaseIterable, Identifiable, Codable {
    case intolerance, allergy, severe
    var id: String { rawValue }

    var title: String { T("severity.\(rawValue)") }
    var subtitle: String { T("severity.\(rawValue).sub") }
    var symbol: String {
        switch self {
        case .intolerance: return "stomach"
        case .allergy: return "exclamationmark.circle.fill"
        case .severe: return "exclamationmark.octagon.fill"
        }
    }
    /// Lauf 7 (D48): Stufen-Symbol im Fragebogen, ein Zeiger, der mit der Stärke steigt (ein Drittel, zwei Drittel,
    /// voll). Eindeutig als Stufe lesbar, anders als die früheren Bildchen (D10: Magen, Ausrufezeichen).
    /// Lauf 11 (H12): Die drei Tacho-Zeiger (33/67/100 %) sahen in 22 pt fast gleich aus. Jetzt ein, zwei, drei
    /// Ausrufezeichen: die Stufe ist schon an der Zahl der Zeichen zu sehen (SF Symbols 2, ab iOS 14).
    /// Lauf 15 (O6, App-Teil): statt roher Ausrufezeichen „! / !! / !!!“ gefüllte Stufen-Kreise 1, 2, 3 – ruhig, gleich
    /// groß und gleich schwer, die Stufe steht als Zahl im Kreis. Eine Reihe aus 1–3 Punkten bräuchte eine eigene
    /// Ansicht im Fragebogen des Kerns (`OnboardingOption` nimmt nur einen SF-Symbol-Namen) – als Kern-Teil notiert.
    var levelSymbol: String {
        switch self {
        case .intolerance: return "1.circle.fill"
        case .allergy: return "2.circle.fill"
        case .severe: return "3.circle.fill"
        }
    }

    /// Lauf 11 (H12): Zahl der Zeichen im Stufen-Symbol (getestet: steigt mit der Stärke).
    var levelMarks: Int {
        switch self {
        case .intolerance: return 1
        case .allergy: return 2
        case .severe: return 3
        }
    }
    var promptValue: String {
        switch self {
        case .intolerance: return "intolerance (small amounts may be tolerated)"
        case .allergy: return "allergy"
        case .severe: return "severe allergy, risk of anaphylaxis: even traces matter"
        }
    }
    /// Bei schwerer Allergie zählen auch Spuren als "meiden".
    var tracesMatter: Bool { self == .severe }
}

// MARK: - Eigenes Allergenprofil (nur auf dem iPhone)

/// Was die Person meiden muss: Hauptallergene, eigene Einträge (z. B. "Kiwi") und die Stärke der Reaktion.
/// Gespeichert in den Fragebogen-Antworten (nur lokal).
struct AllergyProfile: Equatable, Codable {
    var allergens: [Allergen]
    var custom: [String]
    var severity: Severity

    static let maxCustom = 12

    enum CodingKeys: String, CodingKey {
        case allergens, custom, severity
    }

    init(allergens: [Allergen], custom: [String] = [], severity: Severity = .allergy) {
        self.allergens = allergens
        self.custom = custom
        self.severity = severity
    }

    /// Gespeicherte Profile weiterer Personen: Gruppen mit altem Titel ("Lattosio") werden dabei auf die Kennung umgestellt.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        allergens = try container.decodeIfPresent([Allergen].self, forKey: .allergens) ?? []
        custom = AllergyProfile.cleanedCustom(try container.decodeIfPresent([String].self, forKey: .custom) ?? [])
        severity = try container.decodeIfPresent(Severity.self, forKey: .severity) ?? .allergy
    }

    init(answers: OnboardingAnswers) {
        let ids = answers.list("allergens")
        allergens = Allergen.allCases.filter { ids.contains($0.rawValue) }
        severity = Severity(rawValue: answers["severity"] ?? "") ?? .allergy
        if let raw = answers["custom"], let data = raw.data(using: .utf8),
           let list = try? JSONDecoder().decode([String].self, from: data) {
            custom = AllergyProfile.cleanedCustom(list)
        } else {
            custom = []
        }
    }

    static func load() -> AllergyProfile { AllergyProfile(answers: OnboardingStore.load()) }

    /// Schlüssel, unter dem der Kern die Antworten speichert. Ansichten beobachten ihn über `@AppStorage`,
    /// damit Änderungen im Profil sofort überall sichtbar sind.
    static let storageKey = "core.onboarding.answers"

    init(storedData: Data) {
        let answers = (try? JSONDecoder().decode(OnboardingAnswers.self, from: storedData)) ?? OnboardingAnswers()
        self.init(answers: answers)
    }

    func save() {
        var answers = OnboardingStore.load()
        apply(to: &answers)
        OnboardingStore.save(answers)
    }

    func apply(to answers: inout OnboardingAnswers) {
        answers["allergens"] = allergens.isEmpty ? "none" : allergens.map(\.rawValue).joined(separator: ",")
        answers["severity"] = severity.rawValue
        let list = AllergyProfile.cleanedCustom(custom)
        answers["custom"] = (try? JSONEncoder().encode(list)).flatMap { String(data: $0, encoding: .utf8) }
    }

    /// So wird ein eigener Eintrag gezeigt: Gruppen mit ihrem Titel in der Sprache der App (oder der Karte), sonst wie eingegeben.
    /// Für die Karte kommen die Titel aus `CardLanguage.groups`, damit auch Türkisch und Griechisch (keine Sprachen der
    /// App) nicht auf die Sprache der App zurückfallen (Lauf 4, N11).
    static func displayName(_ entry: String, language: String? = nil) -> String {
        guard let group = IntoleranceGroup.group(for: entry) else { return entry }
        guard let code = language else { return group.title }
        if let card = CardLanguage.find(code), let title = card.groups[group.id] { return title }
        return group.localizedTitle(language: code)
    }

    /// Eigene Einträge, wie sie gezeigt werden.
    var customTitles: [String] { custom.map { AllergyProfile.displayName($0) } }

    var isEmpty: Bool { allergens.isEmpty && custom.isEmpty }
    var count: Int { allergens.count + custom.count }

    /// Eigene Einträge ohne Leerzeichen am Rand, ohne Dopplungen (auch nicht zu Hauptallergenen), höchstens 12.
    /// Fertige Gruppen werden als Kennung gespeichert (`group:lactose`), auch wenn sie noch mit Titel in irgendeiner
    /// der acht Sprachen gespeichert waren (Prüfrunde 26.12., Lauf 2, F2).
    static func cleanedCustom(_ list: [String]) -> [String] {
        var seen = Set<String>()
        var out: [String] = []
        for entry in list.flatMap({ splitEntry($0) }) {
            let raw = String(entry.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
            let trimmed = IntoleranceGroup.group(for: raw)?.storageKey ?? raw
            let key = Matching.key(trimmed)
            guard !key.isEmpty, !seen.contains(key) else { continue }
            seen.insert(key)
            out.append(trimmed)
            if out.count == maxCustom { break }
        }
        return out
    }

    /// „Kiwi, Erdbeere“ in einem Zug eingetippt sind zwei Einträge. Vorher wurde nach genau dieser Wortfolge gesucht, und
    /// eine Packung mit Kiwi hieß „kein Treffer“. Gilt auch für schon gespeicherte Einträge. Fertige Gruppen bleiben ganz.
    static func splitEntry(_ text: String) -> [String] {
        if IntoleranceGroup.group(for: text) != nil { return [text] }
        var rest: String = text
        for word in joiners { rest = rest.replacingOccurrences(of: word, with: ",") }
        return rest.components(separatedBy: entrySeparators)
    }

    /// Bindewörter der acht Sprachen („Kiwi und Erdbeere“).
    static let joiners: [String] = [" und ", " oder ", " and ", " or ", " et ", " ou ", " y ", " e ", " en ", " i ", " lub "]
    static let entrySeparators = CharacterSet(charactersIn: ",;/+&\n•·")

    /// Was von der Eingabe nicht mehr hineinpasste (höchstens zwölf Einträge): Das sagt die Seite, statt es wegzulassen.
    static func leftOut(_ text: String, from saved: [String]) -> [String] {
        let known = Set(saved.map { Matching.key($0) })
        return splitEntry(text).compactMap { part -> String? in
            let raw = String(part.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
            let key = Matching.key(IntoleranceGroup.group(for: raw)?.storageKey ?? raw)
            return key.isEmpty || known.contains(key) ? nil : raw
        }
    }

    // Lauf 18 (G11): `context` (Profil als Text für die KI) entfernt. Es wurde nicht genutzt und wäre eine
    // Datenschutz-Falle: Das Profil verlässt das iPhone nicht (APP.md, Datenblatt). Kein gespeichertes Feld.

    func contains(_ allergen: Allergen) -> Bool { allergens.contains(allergen) }

    func containsCustom(_ name: String) -> Bool {
        let key = Matching.key(name)
        return custom.contains { Matching.key($0) == key }
    }
}

/// Vergleich von Namen unabhängig von Groß-/Kleinschreibung, Akzenten und Satzzeichen.
/// Lauf 7 (Q12): "ß" wird ausdrücklich zu "ss" ("Haselnuß" = "Haselnuss"), unabhängig davon, was `folding` damit macht.
enum Matching {
    static func key(_ text: String) -> String {
        text.replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ẞ", with: "ss")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
