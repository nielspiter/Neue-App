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

/// Eine Zahl, wie das Widget sie zeigt: gerundeter Wert und ob „ca.“ davor steht. Das Widget setzt nur noch seinen Text
/// darum; so ist die Regel ohne Widget prüfbar (Prüfer 2.12.2026, Punkt 8).
struct ApproxShown: Equatable {
    var value: Double
    var approx: Bool
}

extension GainWidgetValues {
    /// Gegessen: mit Schätzungen gerundet und mit „ca.“, sonst die gezählte Zahl.
    var eatenShown: ApproxShown {
        guard hasEstimates, high > low else { return ApproxShown(value: eaten, approx: false) }
        return ApproxShown(value: ApproxDisplay.kcal(eaten), approx: true)
    }

    /// Noch offen: mit Schätzungen gerundet und mit „ca.“, sonst die feste Zahl.
    var remainingShown: ApproxShown {
        guard hasEstimates else { return ApproxShown(value: remaining, approx: false) }
        return ApproxShown(value: ApproxDisplay.kcal(remaining), approx: true)
    }

    /// Eiweiß gegessen: mit geschätztem Eiweiß auf 5 g gerundet und mit „ca.“, sonst die gezählte Zahl.
    var proteinEatenShown: ApproxShown {
        guard proteinEstimated else { return ApproxShown(value: protein, approx: false) }
        return ApproxShown(value: ApproxDisplay.protein(protein), approx: true)
    }
}
