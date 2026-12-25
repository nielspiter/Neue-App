import Foundation

/// GP-0213 (Prüfung Robustheit/Barrierefreiheit 8.12.): kleine Regeln für „Heute“ und „Fortschritt“ der neuen Oberfläche.
enum Z2TodayRobust {
    /// Wisch-Seite immer gültig halten: fällt die dritte Seite weg (Wasser aus, „wenige Zahlen“), springt die Auswahl
    /// auf die letzte vorhandene Seite statt ins Leere („Seite 3 von 2“).
    static func clampedPage(_ page: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return min(max(page, 0), count - 1)
    }

    /// Mindest-Tippfläche nach Apple (44 × 44 pt); das Symbol darf kleiner sein.
    static let minTap: CGFloat = 44
}
