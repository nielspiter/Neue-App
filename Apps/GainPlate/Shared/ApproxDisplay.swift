import Foundation

/// Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis; Gegenprüfung
/// G-15 Fassung d). Nur die Anzeige wird gerundet; gespeichert bleiben der Schätzwert und die Spanne (`kcalLow` …).
/// Diese Datei gehört zu App und Widget, darum ohne Texte: das „ca.“ setzt jedes Ziel mit seinen eigenen Texten.
enum ApproxDisplay {
    /// Ab dieser Zahl wird auf 50 kcal gerundet, darunter auf 25 kcal.
    static let kcalCoarseFrom = 300.0
    static let kcalCoarseStep = 50.0
    static let kcalFineStep = 25.0
    /// Eiweiß auf 5 g gerundet.
    static let proteinStep = 5.0

    /// Angezeigte Kalorien einer Schätzung: ab 300 kcal auf 50, darunter auf 25 gerundet; nie unter null.
    static func kcal(_ value: Double) -> Double {
        let v: Double = max(value, 0)
        let step: Double = v >= kcalCoarseFrom ? kcalCoarseStep : kcalFineStep
        let steps: Double = (v / step).rounded()
        return steps * step
    }

    /// Angezeigtes Eiweiß einer Schätzung: auf 5 g gerundet; nie unter null.
    static func protein(_ grams: Double) -> Double {
        let g: Double = max(grams, 0)
        let steps: Double = (g / proteinStep).rounded()
        return steps * proteinStep
    }

    /// Ganze Zahl mit Tausenderpunkt, wie überall in der App.
    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }
}
