import Foundation

/// Paket P11: reine Regeln für den Strichcode-Ablauf der neuen Oberfläche (`NewBarcodeFlowView`), ohne Bildschirm und
/// ohne Ablage, damit Tests sie festhalten. Gebucht wird nicht hier, sondern über `Booking.commit`.
enum NewBarcodeLogic {
    static let minGrams: Double = 1
    static let maxGrams: Double = 5000
    /// Größte Portion, der wir aus der Packung glauben (wie `OpenFoodFacts.servingGrams`).
    static let maxServing: Double = 2000

    /// Werte je 100 g oder 100 ml.
    struct Per100: Equatable {
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double
    }

    /// Werte für die gewählte Menge.
    struct Amount: Equatable {
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double
    }

    /// Menge auf den erlaubten Bereich bringen; ungültige Zahlen werden zu 100.
    static func clamp(_ grams: Double) -> Double {
        guard grams.isFinite else { return 100 }
        return min(max(grams, minGrams), maxGrams)
    }

    /// Gültige Portion der Packung, sonst nil.
    static func validServing(_ grams: Double?) -> Double? {
        guard let grams, grams.isFinite, grams > 0, grams <= maxServing else { return nil }
        return grams
    }

    /// Vorgeschlagene Menge: Portion laut Packung, sonst 100.
    static func defaultGrams(servingGrams: Double?) -> Double {
        validServing(servingGrams) ?? 100
    }

    /// Werte für eine Menge, gerechnet wie `FoodProduct.amount(grams:)`: kcal auf 5, Eiweiß, Kohlenhydrate, Fett auf 1 g.
    static func scaled(_ per100: Per100, grams: Double) -> Amount {
        let f: Double = max(grams.isFinite ? grams : 0, 0) / 100
        func r(_ value: Double, _ step: Double) -> Double { (value * f / step).rounded() * step }
        return Amount(kcal: r(per100.kcal, 5), protein: r(per100.protein, 1), carbs: r(per100.carbs, 1), fat: r(per100.fat, 1))
    }

    /// Schnellwahl der Menge unter dem Regler.
    struct Choice: Equatable {
        enum Kind: Equatable { case lastTime, serving, twoServings, hundred }
        let kind: Kind
        let grams: Double
    }

    /// Knöpfe: Portion und zwei Portionen, nur wenn die Packung eine nennt, dazu 100, falls nicht schon eine der beiden 100 ist.
    /// Mit `lastGrams` (Stufe 2, bekanntes Produkt) steht „Wie letztes Mal“ vorn, außer die Menge gibt es schon als andere Wahl.
    static func choices(servingGrams: Double?, lastGrams: Double? = nil) -> [Choice] {
        var list: [Choice] = []
        if let serving = validServing(servingGrams) {
            list.append(Choice(kind: .serving, grams: serving))
            if serving * 2 <= maxGrams { list.append(Choice(kind: .twoServings, grams: serving * 2)) }
        }
        if !list.contains(where: { abs($0.grams - 100) < 0.01 }) { list.append(Choice(kind: .hundred, grams: 100)) }
        if let last = lastGrams, last.isFinite, last >= minGrams, last <= maxGrams,
           !list.contains(where: { abs($0.grams - last) < 0.01 }) {
            list.insert(Choice(kind: .lastTime, grams: last), at: 0)
        }
        return list
    }

    /// Ein früherer Tagebuch-Eintrag, nur das, was für „Wie letztes Mal“ nötig ist (ohne Ablage testbar).
    struct HistoryEntry: Equatable {
        var name: String
        var grams: Double
        var date: Date
        var origin: Meal.Origin
    }

    /// Menge vom letzten Mal: jüngster Eintrag mit Herkunft Packung, Liste, Etikett oder eigene Zahl, dessen Name
    /// „Produkt (Menge)“ lautet. Nur aus dem lokalen Verlauf, kein neues Feld. Unbekanntes Produkt oder ungültige Menge: nil.
    static func lastAmount(productName: String, history: [HistoryEntry]) -> Double? {
        let name: String = productName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        let prefix: String = name + " ("
        let allowed: [Meal.Origin] = [.package, .list, .label, .own]
        let hits = history.filter { entry in
            guard allowed.contains(entry.origin), entry.name.hasPrefix(prefix), entry.name.hasSuffix(")") else { return false }
            // „Riegel (Schoko) (30 g)“ gehört nicht zu „Riegel“: nach dem Namen nur noch die Menge.
            return !entry.name.dropFirst(prefix.count).contains("(")
        }
        guard let latest = hits.max(by: { $0.date < $1.date }),
              latest.grams.isFinite, latest.grams >= minGrams, latest.grams <= maxGrams else { return nil }
        return latest.grams
    }

    /// GP-0057 (D227): Stufe 2 zeigt „Je 100 g“ neben „Deine Menge“. Im Schutzfall nicht: dort keine zusätzlichen
    /// Zahlen über die Fassung 1 hinaus (wie die Werte im geöffneten Eintrag, `EntryNumbers.inDetail`). Stufe 1: nie.
    static func showsCompareColumns(stage2: Bool, gate: GateState) -> Bool {
        stage2 && EntryNumbers.inDetail(gate)
    }

    /// Ist diese Schnellwahl gerade die eingestellte Menge?
    static func isSelected(_ choice: Choice, grams: Double) -> Bool {
        abs(choice.grams - grams) < 0.01
    }

    /// Ein Schritt mit „+“ oder „−“: 5 bis 50, 10 bis 200, darüber 25. Nie unter 1, nie über das Höchstmaß.
    static func stepped(_ grams: Double, up: Bool) -> Double {
        let current: Double = clamp(grams)
        let size: Double = current < 50 ? 5 : (current < 200 ? 10 : 25)
        // Auf das Raster legen, damit nach einer Portion wie 33 g wieder runde Zahlen kommen.
        let snapped: Double = up ? (floor(current / size) + 1) * size : (ceil(current / size) - 1) * size
        return clamp(snapped < minGrams ? minGrams : snapped)
    }

    /// Menge aus einem getippten Text („150“, „150,5“); leer oder unlesbar ergibt nil.
    static func parseGrams(_ text: String) -> Double? {
        let cleaned: String = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let value = Double(cleaned), value.isFinite, value > 0 else { return nil }
        return clamp(value)
    }

    /// Was nach einem erkannten Code geschieht.
    enum Step: Equatable {
        /// Eigenes Lebensmittel mit diesem Code (Index in der Liste): gleich die Menge wählen, auch ohne Netz.
        case ownFood(index: Int)
        /// Bei Open Food Facts nachsehen.
        case lookUp(code: String)
        /// Kein gültiger Code.
        case invalid
    }

    static func step(code: String, ownBarcodes: [String]) -> Step {
        let digits: String = OwnFoodBarcode.normalized(code)
        switch BarcodeOutcome.first(code: digits, ownBarcodes: ownBarcodes) {
        case .ownFood(let index): return .ownFood(index: index)
        case .lookUp: return .lookUp(code: digits)
        case .invalid: return .invalid
        }
    }

    /// Ausgang der Suche bei Open Food Facts.
    enum Failure: Equatable {
        /// Die Datenbank kennt den Code nicht: Etikett lesen oder von Hand anlegen.
        case unknown
        /// Keine Verbindung: Hinweis, erneut versuchen oder von Hand anlegen.
        case offline
    }

    /// Wahlmöglichkeiten nach einem Fehlschlag, in dieser Reihenfolge. Von Hand geht immer; das Etikett braucht die Kamera.
    enum Option: Equatable { case readLabel, enterByHand, retry, scanAgain }

    static func options(for failure: Failure, cameraAvailable: Bool) -> [Option] {
        switch failure {
        case .unknown:
            return (cameraAvailable ? [.readLabel] : []) + [.enterByHand, .scanAgain]
        case .offline:
            return [.retry, .enterByHand, .scanAgain]
        }
    }
}
