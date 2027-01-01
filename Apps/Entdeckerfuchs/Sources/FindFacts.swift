import Foundation

/// Feste, geprüfte Sätze der App. Sie stehen überall dort, wo ein Fund nicht sicher harmlos ist: Dann zeigt die App keinen freien
/// Text der KI. Jeder Satz stimmt für alles in seiner Gruppe, auch wenn der Name falsch ist.
enum FindFacts {
    enum Group: String, CaseIterable { case animal, plant, fungus, vehicle, food, outside, building, battery, danger, thing }

    static let perGroup = 4

    static func group(for find: FindAnalysis) -> Group {
        let isAnimalName = HazardWords.isAnimal(find.name, language: find.textLanguage)
        // Selbst benannt oder unbekannt: Was die KI für die Art hielt, gilt nicht mehr.
        let danger: Group = isBattery(find) ? .battery : .danger
        if find.origin != nil { return isAnimalName ? .animal : find.effectiveSafety >= .askAdult ? danger : .thing }
        if find.subjectKind == "fungus" { return .fungus }
        if find.subjectKind == "plant" || find.kind == .plants { return .plant }
        if find.subjectKind == "animal" || find.kind == .animals { return .animal }
        if find.effectiveSafety >= .askAdult { return isAnimalName ? .animal : danger }
        switch (find.subjectKind, find.kind) {
        case ("vehicle", _): return .vehicle
        case ("food", _), (_, .food): return .food
        case ("building", _), (_, .buildings): return .building
        case ("rock", _), ("sky", _), (_, .nature): return .outside
        default: return .thing
        }
    }

    /// Batterien liegen in fast jedem Haushalt, und ein Kind sieht ihnen die Gefahr nicht an: Dort sagt der Fuchs genau, warum.
    /// Nur der ganze Name zählt; was auch Schlagzeug oder Wasserhahn heißt („batterie“, „batería“), steht nicht in der Liste.
    private static let batteries: [String: Set<String>] = [
        "de": ["batterie", "batterien", "knopfzelle", "knopfzellen", "knopfbatterie", "knopfbatterien"],
        "en": ["battery", "batteries", "button battery", "button batteries", "button cell", "button cells"],
        "fr": ["pile", "piles", "pile bouton", "piles bouton"],
        "es": ["pila", "pilas", "pila de boton", "pilas de boton"],
        "it": ["pila", "pile", "pila a bottone", "pile a bottone"],
        "pt": ["pilha", "pilhas", "pilha botao", "pilhas botao", "pilha de botao", "pilhas de botao"],
        "nl": ["batterij", "batterijen", "knoopcel", "knoopcellen"],
        "pl": ["bateria", "baterie", "bateria guzikowa", "baterie guzikowe"]
    ]

    private static func isBattery(_ find: FindAnalysis) -> Bool {
        batteries[find.textLanguage]?.contains(WordPattern.plain(find.name)) == true
    }

    /// Je Name immer dieselben Sätze, über die Funde verteilt: zwei zum Vorlesen, einer für „Wusstest du?“.
    static func explanation(for find: FindAnalysis) -> [String] { [sentence(0, for: find), sentence(1, for: find)] }
    static func funFact(for find: FindAnalysis) -> String { sentence(2, for: find) }
    static func parentTip(for find: FindAnalysis) -> String { text("\(group(for: find).rawValue).tip", in: find.textLanguage) }
    /// Ohne den Namen könnte ein Kind „Ja“ oder „Nein“ nicht beantworten. Bei Gefahr bleibt er weg.
    static func question(for find: FindAnalysis, isNamed: Bool = false) -> String {
        let name: String = find.displayName.isEmpty ? find.name : find.displayName
        guard isNamed, !name.isEmpty else { return text("look", in: find.textLanguage) }
        return String(format: text("look.name", in: find.textLanguage), name)
    }

    static func unknownName(in language: String) -> String {
        BundleCache.shared.bundle(for: language).localizedString(forKey: "find.unknown", value: nil, table: nil)
    }

    static var allKeys: [String] {
        ["look", "look.name"] + Group.allCases.flatMap { group in (1...perGroup).map { "\(group.rawValue).\($0)" } + ["\(group.rawValue).tip"] }
    }

    private static func sentence(_ offset: Int, for find: FindAnalysis) -> String {
        let group = group(for: find)
        // Bei Batterien steht immer zuerst, was daran gefährlich ist.
        let start = group == .battery ? 0 : find.name.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF }
        return text("\(group.rawValue).\((start + offset) % perGroup + 1)", in: find.textLanguage)
    }

    /// In der Sprache des Funds, nicht der Oberfläche: So liest die passende Stimme vor.
    private static func text(_ key: String, in language: String) -> String {
        BundleCache.shared.bundle(for: language).localizedString(forKey: "facts.\(key)", value: nil, table: nil)
    }
}
