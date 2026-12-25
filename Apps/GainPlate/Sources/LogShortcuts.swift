import Foundation

// Pflichtpunkte G-25 und G-26: Suchen und Strichcode ohne Umweg über das Tellerfoto, eigenes Lebensmittel aus einem
// unbekannten Strichcode, Menge nachträglich ändern rechnet alle Werte neu. Reine Regeln, damit Tests sie festhalten.

/// Strichcodes eigener Lebensmittel: ein Scan sucht zuerst hier, dann in Open Food Facts (geht auch ohne Netz).
enum OwnFoodBarcode {
    /// Nur Ziffern (Leerzeichen, Bindestriche und Ähnliches fallen weg).
    static func normalized(_ code: String) -> String {
        String(code.unicodeScalars.filter { CharacterSet.decimalDigits.contains($0) && $0.isASCII })
    }

    /// Ohne führende Nullen: UPC-A (12 Stellen) und dasselbe Produkt als EAN-13 mit führender 0 sind gleich.
    private static func core(_ code: String) -> String {
        let digits = normalized(code)
        let trimmed = digits.drop(while: { $0 == "0" })
        return String(trimmed)
    }

    /// Gleicher Code? Leere Codes passen nie.
    static func same(_ a: String, _ b: String) -> Bool {
        let x = core(a), y = core(b)
        return !x.isEmpty && x == y
    }

    /// Erstes eigenes Lebensmittel mit diesem Code (Index in `barcodes`), sonst nil.
    static func index(of code: String, in barcodes: [String]) -> Int? {
        barcodes.firstIndex { same($0, code) }
    }
}

/// Wie der Strichcode-Scan auf „Heute“ und im Tagebuch ausgeht (G-26).
enum BarcodeOutcome: Equatable {
    /// Eigenes Lebensmittel mit diesem Code: gleich die Menge wählen (ohne Netz).
    case ownFood(index: Int)
    /// In Open Food Facts nachsehen.
    case lookUp
    /// Kein gültiger Code.
    case invalid

    static func first(code: String, ownBarcodes: [String]) -> BarcodeOutcome {
        let digits = OwnFoodBarcode.normalized(code)
        if let i = OwnFoodBarcode.index(of: digits, in: ownBarcodes) { return .ownFood(index: i) }
        return OpenFoodFacts.isValidBarcode(digits) ? .lookUp : .invalid
    }

    /// Vorlage für ein neues eigenes Lebensmittel nach „nicht gefunden“: Code steht schon drin, Werte vom Etikett,
    /// falls gelesen. Name bleibt leer (das Etikett nennt ihn nicht verlässlich).
    static func newFoodDraft(code: String, label: NutritionLabel.Values? = nil) -> OwnFoodDraft {
        var draft = label.map { OwnFoodDraft.from(label: $0) } ?? OwnFoodDraft()
        draft.barcode = OwnFoodBarcode.normalized(code)
        return draft
    }
}

/// Menge eines gespeicherten Eintrags in Gramm oder ml ändern (G-26): alle Werte, Spannen, Posten und weitere
/// Nährwerte gehen anteilig mit (`Meal.scaleAmount`), der Name bekommt die neue Menge.
enum AmountChange {
    /// Faktor von der alten zur neuen Menge; nil ohne beide Mengen oder ohne Änderung.
    static func factor(from old: Double, to new: Double) -> Double? {
        guard old > 0, new > 0, old.isFinite, new.isFinite, abs(new - old) > 0.0001 else { return nil }
        return new / old
    }

    /// „Skyr (150 g)“ → „Skyr (200 g)“. Ohne Mengenangabe am Ende bleibt der Name, wie er ist.
    static func renamed(_ name: String, amount: Double) -> String {
        let pattern = #"\(\s*[0-9]+(?:[.,][0-9]+)?\s*(g|ml)\s*\)$"#
        guard let range = name.range(of: pattern, options: .regularExpression) else { return name }
        let unit = name[range].contains("ml") ? "ml" : "g"
        return name.replacingCharacters(in: range, with: "(\(amount.oneDecimal) \(unit))")
    }
}

extension Meal {
    /// Gegessene Menge in Gramm oder ml, wenn jeder Posten eine Grammzahl hat; sonst nil (dann nur Stufen ändern).
    var amountGrams: Double? {
        let parts = items
        guard !parts.isEmpty, parts.allSatisfy({ $0.grams > 0 }) else { return nil }
        return parts.reduce(0) { $0 + $1.grams }
    }

    /// Menge auf `grams` setzen: rechnet alles neu (kcal, Makros, Spannen, Posten, weitere Nährwerte) und
    /// passt die Mengenangabe im Namen an. Ohne bekannte Menge nichts.
    func setAmount(grams: Double) {
        guard let old = amountGrams, let factor = AmountChange.factor(from: old, to: grams) else { return }
        scaleAmount(by: factor)
        name = AmountChange.renamed(name, amount: grams)
    }
}

/// Eintragen aus dem Tagebuch für einen früheren Tag (G-25): der Eintrag landet an diesem Tag, zur jetzigen Uhrzeit;
/// heute oder ein späterer Tag ergibt „jetzt“ (Späteres wird im Tagebuch vorgeplant, nicht eingetragen).
enum LogEntryDay {
    static func date(on day: Date, now: Date = .now, calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: day)
        guard start < calendar.startOfDay(for: now) else { return now }
        let c = calendar.dateComponents([.hour, .minute], from: now)
        return calendar.date(bySettingHour: c.hour ?? 12, minute: c.minute ?? 0, second: 0, of: start) ?? start
    }
}

/// Portion bestätigen, bevor etwas gebucht wird (Fassung 2, G-24): „Oft gegessen“, Favoriten, Verlauf und das „+“ an
/// Treffern buchen nie blind. Ein Blatt zeigt die Portion: „Alles“ (vorausgewählt), „Etwa die Hälfte“ oder „Menge ändern“.
enum PortionConfirm {
    /// Stufen für „Menge ändern“, bezogen auf die gespeicherte Portion.
    static let factors: [Double] = RepeatToday.factors

    /// Der Eintrag für die gewählte Menge: alle Werte, Spannen, Posten und weitere Nährwerte anteilig; Herkunft bleibt.
    /// Die Mengenangabe im Namen folgt der neuen Menge, sonst steht „× 0,5“ dahinter.
    static func meal(_ values: MealValues, factor: Double, at date: Date) -> Meal {
        let f = factor > 0 && factor.isFinite ? factor : 1
        let meal = values.scaled(by: f).makeMeal(at: date)
        guard abs(f - 1) > 0.001 else { return meal }
        if let grams = meal.amountGrams, AmountChange.renamed(meal.name, amount: grams) != meal.name {
            meal.name = AmountChange.renamed(meal.name, amount: grams)
        } else {
            meal.name = "\(values.name) × \(f.oneDecimal)"
        }
        return meal
    }
}
