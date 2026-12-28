import Foundation

/// Feste, geprüfte Sätze der App. Sie stehen überall dort, wo ein Fund nicht sicher harmlos ist: Dann zeigt die App keinen freien
/// Text der KI. Jeder Satz stimmt für alles in seiner Gruppe, auch wenn der Name falsch ist.
enum FindFacts {
    enum Group: String, CaseIterable { case animal, plant, fungus, vehicle, food, outside, building, danger, thing }

    static let perGroup = 4

    static func group(for find: FindAnalysis) -> Group {
        let isAnimalName = HazardWords.isAnimal(find.name, language: find.textLanguage)
        // Selbst benannt oder unbekannt: Was die KI für die Art hielt, gilt nicht mehr.
        if find.origin != nil { return isAnimalName ? .animal : find.effectiveSafety >= .askAdult ? .danger : .thing }
        if find.subjectKind == "fungus" { return .fungus }
        if find.subjectKind == "plant" || find.kind == .plants { return .plant }
        if find.subjectKind == "animal" || find.kind == .animals { return .animal }
        if find.effectiveSafety >= .askAdult { return isAnimalName ? .animal : .danger }
        switch (find.subjectKind, find.kind) {
        case ("vehicle", _): return .vehicle
        case ("food", _), (_, .food): return .food
        case ("building", _), (_, .buildings): return .building
        case ("rock", _), ("sky", _), (_, .nature): return .outside
        default: return .thing
        }
    }

    /// Je Name immer dieselben Sätze, über die Funde verteilt: zwei zum Vorlesen, einer für „Wusstest du?“.
    static func explanation(for find: FindAnalysis) -> [String] { [sentence(0, for: find), sentence(1, for: find)] }
    static func funFact(for find: FindAnalysis) -> String { sentence(2, for: find) }
    static func parentTip(for find: FindAnalysis) -> String { text("\(group(for: find).rawValue).tip", in: find.textLanguage) }
    static func question(for find: FindAnalysis) -> String { text("look", in: find.textLanguage) }

    static func unknownName(in language: String) -> String {
        BundleCache.shared.bundle(for: language).localizedString(forKey: "find.unknown", value: nil, table: nil)
    }

    static var allKeys: [String] {
        ["look"] + Group.allCases.flatMap { group in (1...perGroup).map { "\(group.rawValue).\($0)" } + ["\(group.rawValue).tip"] }
    }

    private static func sentence(_ offset: Int, for find: FindAnalysis) -> String {
        let start = find.name.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF }
        return text("\(group(for: find).rawValue).\((start + offset) % perGroup + 1)", in: find.textLanguage)
    }

    /// In der Sprache des Funds, nicht der Oberfläche: So liest die passende Stimme vor.
    private static func text(_ key: String, in language: String) -> String {
        BundleCache.shared.bundle(for: language).localizedString(forKey: "facts.\(key)", value: nil, table: nil)
    }
}
