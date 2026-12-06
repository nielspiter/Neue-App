import Foundation

/// GP-0087 (D257): Chips „Zuletzt“ und „Gespeichert“ über der Liste im Suchen-Blatt, nur Stufe 2. Rein rechnend, ohne
/// Oberfläche. Es sind dieselben Daten wie bisher (zuletzt Eingetragenes, Lesezeichen); die Chips wählen nur aus, welcher
/// der beiden Abschnitte steht. Kein Chip gewählt: wie bisher beide. Stufe 1 und die alte Oberfläche bleiben unverändert.
enum Z2SearchChip: String, CaseIterable, Identifiable, Equatable {
    case recent, saved
    var id: String { rawValue }

    /// Beschriftung: „Zuletzt“ und (Stufe 2) „Gemerkt“ aus den vorhandenen Schlüsseln.
    var titleKey: String {
        switch self {
        case .recent: return "ns.search.recent"
        case .saved: return "ns.search.saved"
        }
    }

    /// Leerer Zustand des Chips: ein ruhiger Satz mit Symbol. „Gemerkt“ nutzt den Satz der Liste „Gemerkt“ (D62/D248),
    /// „Zuletzt“ den dazu passenden. Beide nennen keine Zahl, kein Ziel und keinen Wert (gelten auch im Schutzfall).
    var emptyKey: String {
        switch self {
        case .recent: return "s2.ns.search.recent.empty"
        case .saved: return "s2.ns.search.saved.empty"
        }
    }

    /// Symbol des leeren Zustands.
    var emptySymbol: String {
        switch self {
        case .recent: return "clock"
        case .saved: return "bookmark"
        }
    }

    /// Chips nur mit neuer Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2`, nie den Schlüssel roh.
    static func isShown(defaults: UserDefaults = .standard, fallback: Bool = NewSurface.testDefault,
                        stage2Fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults, fallback: fallback) && SurfaceStyle.isStage2(defaults: defaults, fallback: stage2Fallback)
    }

    /// Antippen: derselbe Chip noch einmal hebt die Auswahl auf.
    static func toggled(_ current: Z2SearchChip?, tapped: Z2SearchChip) -> Z2SearchChip? {
        current == tapped ? nil : tapped
    }

    /// Abschnitte bei leerem Feld mit Auswahl: Ohne Auswahl bleibt alles wie in `NewSearchLogic.idleSections`; mit Auswahl
    /// erscheint nur der gewählte Abschnitt (auch ohne Einträge, dann kommt der leere Zustand) plus „Mit Worten beschreiben“.
    static func sections(selected: Z2SearchChip?, savedCount: Int, recentCount: Int,
                         describeOffered: Bool) -> [NewSearchLogic.Section] {
        guard let selected else {
            return NewSearchLogic.idleSections(savedCount: savedCount, recentCount: recentCount, describeOffered: describeOffered)
        }
        var sections: [NewSearchLogic.Section] = []
        switch selected {
        case .recent: if recentCount > 0 { sections.append(.recent) }
        case .saved: if savedCount > 0 { sections.append(.saved) }
        }
        if describeOffered { sections.append(.describe) }
        return sections
    }

    /// Leerer Zustand des gewählten Chips (nil: kein Chip gewählt oder der Abschnitt hat Einträge).
    static func emptyChip(selected: Z2SearchChip?, savedCount: Int, recentCount: Int) -> Z2SearchChip? {
        switch selected {
        case .recent where recentCount <= 0: return .recent
        case .saved where savedCount <= 0: return .saved
        default: return nil
        }
    }
}
