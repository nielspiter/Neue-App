import Foundation
import PhotoCore

/// Texte zur einen Zahl mit „ca.“ (Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis). Die Rundung steht in
/// `ApproxDisplay` (Shared, auch fürs Widget); hier nur die Texte der App. Feste Werte (eigene Zahl, Packung, Liste,
/// bestätigt) stehen ohne „ca.“ und ungerundet.
extension ApproxDisplay {
    /// „ca. 650 kcal“: Schätzung gerundet (ab 300 auf 50, darunter auf 25).
    static func kcalText(_ value: Double) -> String {
        let shown: Double = kcal(value)
        return T("one.kcal", shown.whole)
    }

    /// „ca. 650“ ohne Einheit (für Ringe, Zeilen mit eigener Einheit).
    static func kcalNumber(_ value: Double) -> String {
        let shown: Double = kcal(value)
        return T("one.ca", shown.whole)
    }

    /// „ca. 40 g“: Eiweiß einer Schätzung, auf 5 g gerundet.
    static func gramsText(_ grams: Double) -> String {
        let shown: Double = protein(grams)
        return T("one.g", shown.whole)
    }

    /// „ca. 40 g Eiweiß“ (Foto-Ergebnis).
    static func proteinText(_ grams: Double) -> String {
        let shown: Double = protein(grams)
        return T("one.protein", shown.whole)
    }

    /// Kalorien je nach Herkunft: Schätzung mit „ca.“, sonst die feste Zahl.
    static func kcalText(_ value: Double, estimate: Bool) -> String {
        estimate ? kcalText(value) : Units.energyText(value)
    }

    /// Eiweiß je nach Herkunft: Schätzung mit „ca.“, sonst die feste Zahl in g.
    static func gramsText(_ grams: Double, estimate: Bool) -> String {
        estimate ? gramsText(grams) : "\(grams.whole) g"
    }

    /// Zahl ohne Einheit für Summen: „ca. 1.850“ bei Schätzungen (gerundet), sonst „1.843“.
    static func kcalNumber(_ value: Double, estimate: Bool) -> String {
        estimate ? kcalNumber(value) : value.whole
    }

    /// Gramm ohne Einheit für Summen: „ca. 95“ bei Schätzungen (auf 5 g gerundet), sonst „93“.
    static func gramsNumber(_ grams: Double, estimate: Bool) -> String {
        guard estimate else { return grams.whole }
        let shown: Double = protein(grams)
        return T("one.ca", shown.whole)
    }

    /// Die ruhige Zeile unter den Zahlen im Foto-Ergebnis: geschätzt, nicht gewogen, etwa ein Viertel bis ein Drittel.
    static var photoHint: String { T("one.hint") }

    /// Gleiche Zeile für Schätzungen aus einer Beschreibung.
    static var textHint: String { T("one.text.hint") }

    /// Sehr grobe Schätzung: Die angezeigte Stufe ist „niedrig“ (Spanne breit). Gezeigt statt einer Stufe.
    static func isVeryRough(_ shown: Confidence) -> Bool { shown == .low }
}
