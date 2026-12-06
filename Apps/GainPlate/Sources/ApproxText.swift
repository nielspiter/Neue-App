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

    /// „690“ eines erkannten Bestandteils im Foto-Ergebnis als „700 kcal“: gerundet wie die große Zahl, ohne „ca.“
    /// (das eine „ca.“ steht an der großen Zahl; Prüfer 5.12.2026: jede Foto-Zahl gerundet, auch je Bestandteil).
    static func itemKcalText(_ value: Double) -> String {
        "\(kcal(value).whole) kcal"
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

    /// Eiweiß, Kohlenhydrate oder Fett als Kachel im Foto-Ergebnis: auf der neuen Oberfläche ohne „ca.“ (das eine „ca.“
    /// steht an der großen Zahl), sonst wie `gramsText`.
    static func tileGramsText(_ grams: Double) -> String {
        guard NewSurface.isOn else { return gramsText(grams) }
        let shown: Double = protein(grams)
        return "\(shown.whole) g"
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
    static var photoHint: String { T(NewSurfaceWording.key("one.hint")) }

    /// Gleiche Zeile für Schätzungen aus einer Beschreibung.
    static var textHint: String { T(NewSurfaceWording.key("one.text.hint")) }

    /// Sehr grobe Schätzung: Die angezeigte Stufe ist „niedrig“ (Spanne breit). Gezeigt statt einer Stufe.
    static func isVeryRough(_ shown: Confidence) -> Bool { shown == .low }

    // MARK: Absicherung K (Prüfer 2.12.2026): kleine Portionen

    /// Unter so viel angezeigten kcal gilt eine Schätzung als klein: Dort schätzt das Foto oft zu hoch (G-15).
    static let smallShownKcal: Double = 300

    /// Ist die angezeigte (gerundete) Zahl klein? Null zählt nicht (kein Essen, nichts zu schätzen).
    static func isSmallShown(_ kcalValue: Double) -> Bool {
        guard kcalValue.isFinite else { return false }
        let shown: Double = kcal(kcalValue)
        return shown > 0 && shown < smallShownKcal
    }

    /// „Sehr grobe Schätzung“ an der Zahl: immer unter 300 angezeigten kcal (auch bei offener Frage), sonst nur bei
    /// Stufe „niedrig“, wenn keine Frage diese Aufgabe übernimmt.
    static func showsVeryRough(shown: Confidence, kcal kcalValue: Double, questionOpen: Bool = false) -> Bool {
        if isSmallShown(kcalValue) { return true }
        return isVeryRough(shown) && !questionOpen
    }

    /// Circa-Zeile zum Foto passend zur Zahl: unter 300 kcal ohne „ein Viertel bis ein Drittel“ (die Aussage hält
    /// bei kleinen Portionen nicht), immer mit dem Satz zu kleinen Portionen.
    static func photoHint(kcal kcalValue: Double) -> String {
        isSmallShown(kcalValue) ? T(NewSurfaceWording.key("one.hint.small")) : photoHint
    }

    /// Gleiche Regel für Schätzungen aus einer Beschreibung.
    static func textHint(kcal kcalValue: Double) -> String {
        isSmallShown(kcalValue) ? T(NewSurfaceWording.key("one.text.hint.small")) : textHint
    }

    // MARK: Nachsehen 2.12.2026 (Prüfer, Abschnitt 1, Punkte 1 bis 7)

    /// Zusatz zur Herkunft einer Schätzung: nur „Sehr grobe Schätzung“ bei niedriger Stufe, sonst keiner. Stufen wie
    /// „Recht sicher“ oder „Mittel sicher“ stehen an reinen Schätzungen nicht mehr (Lauf 1: sie halten nicht).
    static func levelNote(_ shown: Confidence) -> String? {
        isVeryRough(shown) ? T("one.rough") : nil
    }

    /// Zähler der Erfassungsleiste: „ca. 1.600 / 3.210 kcal“, sobald der Tag Schätzungen enthält, sonst die feste Zahl.
    static func counterText(eaten: Double, target: Double, estimate: Bool) -> String {
        let eatenPart: String = kcalNumber(eaten, estimate: estimate)
        return T("log.counter", eatenPart, target.whole)
    }

    /// Vorlesetext zum Zähler, gleiche Zahl wie sichtbar.
    static func counterA11y(eaten: Double, target: Double, estimate: Bool) -> String {
        let eatenPart: String = kcalNumber(eaten, estimate: estimate)
        return T("log.counter.a11y", eatenPart, target.whole)
    }

    /// Menge einer Schätzung wird auf 10 g gerundet gezeigt (statt „167,5 g“).
    static let amountStep = 10.0

    /// Angezeigte Menge einer Schätzung: auf 10 g gerundet, nie unter null.
    static func amount(_ grams: Double) -> Double {
        let g: Double = max(grams, 0)
        let steps: Double = (g / amountStep).rounded()
        return steps * amountStep
    }

    /// Startwert im Mengenfeld: Schätzung auf 10 g gerundet, feste Werte mit einer Nachkommastelle.
    static func amountField(_ grams: Double, estimate: Bool) -> Double {
        if estimate { return amount(grams) }
        let tenths: Double = (grams * 10).rounded()
        return tenths / 10
    }

    /// Erst eine echte Änderung rechnet um: Der gerundete Startwert einer Schätzung zählt nicht als neue Menge.
    static func amountChanged(entered: Double, current: Double, estimate: Bool) -> Bool {
        guard entered > 0 else { return false }
        let shown: Double = amountField(current, estimate: estimate)
        return abs(entered - shown) > 0.01
    }

    /// Fett-Antwort im Foto-Ergebnis mit Einheit: „ca. +45 kcal“, ohne Fett „±0 kcal“.
    static func fatExtraText(_ extraKcal: Double) -> String {
        guard extraKcal > 0 else { return T("gp2.fat.zero") }
        return T("gp2.fat.extra", extraKcal.whole)
    }

    /// Zahl im Feld „Werte“ der Einzelansicht: Schätzung gerundet (kcal wie überall, Gramm auf 5 g), sonst die Zahl.
    static func fieldValue(_ value: Double, estimate: Bool, isKcal: Bool) -> Double {
        guard estimate else { return value }
        return isKcal ? kcal(value) : protein(value)
    }

    /// Eine Eingabe im Feld zählt nur, wenn sie vom gezeigten Wert abweicht: Antippen allein bestätigt nichts.
    static func fieldChanged(_ entered: Double, shown: Double) -> Bool {
        abs(entered - shown) > 0.01
    }

    /// „ca. 50“ als Tabellenzelle: gerundet wie in der App, ohne Tausenderpunkt (Export).
    static func exportCell(_ value: Double, estimate: Bool, isKcal: Bool) -> String {
        let shown: Double = fieldValue(value, estimate: estimate, isKcal: isKcal)
        let cell: String = String(Int(shown.rounded()))
        return estimate ? T("one.ca", cell) : cell
    }
}

/// Beispiel auf der Begrüßungsseite: der gegrillte Teller aus dem Beispielfoto, gerundet wie jede Schätzung in der App
/// („ca. 750 kcal“, „ca. 70 g Eiweiß“), ohne Spanne und ohne Sicherheitsstufe.
enum WelcomeExample {
    static let kcal = 750.0
    static let protein = 72.0

    /// „Gegrillte Hähnchenschenkel: ca. 750 kcal“.
    static var line: String { T("gp2.welcome.l1", ApproxDisplay.kcalText(kcal)) }

    /// „ca. 70 g Eiweiß. Geschätzt, nicht gewogen: …“.
    static var detail: String { T("gp2.welcome.l1.d", ApproxDisplay.gramsText(protein)) }
}

/// Zahlen an Einträgen nach der Schutzmatrix V3 (Zeilen „Tagebuch: Summen“ und „Eintrag“; Prüfer 2.12.2026,
/// Abschnitt 2): Zeilen, Tagessumme und Zähler der Erfassungsleiste zahlenarm und im Schutzfall ohne Zahlen; der
/// geöffnete Eintrag zahlenarm mit Werten („auf Tippen“), im Schutzfall nur Name und Menge.
enum EntryNumbers {
    /// Zahlen in Zeilen, Tagessumme und Zähler (Summen gibt es zahlenarm und im Schutzfall nicht).
    static func inRows(_ gate: GateState) -> Bool { !gate.numberFree }

    /// Werte im geöffneten Eintrag: nur im Schutzfall nicht.
    static func inDetail(_ gate: GateState) -> Bool { !gate.protection }

    static func inRows(plan: GainPlan?, fewNumbers: Bool) -> Bool {
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers)
        return inRows(gate)
    }

    static func inDetail(plan: GainPlan?, fewNumbers: Bool) -> Bool {
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers)
        return inDetail(gate)
    }
}
