import Foundation

/// Nachprüfung 28.12. (K4): Fehlt ein Nährwert in der Datenbank oder auf dem Etikett, steht „keine Angabe“ da, nie „0 g“.
/// Gerechnet wird weiter mit 0 (nichts wird geschätzt); nur die Anzeige sagt, dass der Wert unbekannt ist.
enum MissingMacros {
    /// Welche der drei Nährwerte fehlen (nicht genannt oder unmöglich, Regel wie `OpenFoodFacts.macro`).
    static func from(protein: Double?, carbs: Double?, fat: Double?) -> Set<SurfaceMacro> {
        var out: Set<SurfaceMacro> = []
        if !known(protein) { out.insert(.protein) }
        if !known(carbs) { out.insert(.carbs) }
        if !known(fat) { out.insert(.fat) }
        return out
    }

    private static func known(_ value: Double?) -> Bool {
        guard let value else { return false }
        return value.isFinite && value >= 0 && value <= 100
    }

    /// „keine Angabe“, sonst der schon fertige Text.
    static func text(_ macro: SurfaceMacro, in missing: Set<SurfaceMacro>, else shown: String) -> String {
        missing.contains(macro) ? T("gp408.na.long") : shown
    }

    /// Satz unter den Werten: was fehlt und dass es nicht mitzählt. Nichts, wenn alles da ist.
    static func note(_ missing: Set<SurfaceMacro>) -> String? {
        guard !missing.isEmpty else { return nil }
        let names: [String] = SurfaceMacro.allCases.filter { missing.contains($0) }.map { name($0) }
        return T("gp408.na.note", names.joined(separator: ", "))
    }

    /// Nachprüfung 28.12. (K12): Summe eines Tages mit fehlenden Werten, z. B. „Eiweiß: 2 Einträge ohne Angabe“. Der fehlende Wert
    /// zählt 0, also ist die Summe eher zu klein. Nichts, wenn alles da ist.
    static func dayNote(_ entries: [Set<SurfaceMacro>]) -> String? {
        let parts: [String] = SurfaceMacro.allCases.compactMap { macro in
            let count: Int = entries.filter { $0.contains(macro) }.count
            if count == 0 { return nil }
            return count == 1 ? T("gp409.day.missing.one", name(macro)) : T("gp409.day.missing.many", name(macro), count)
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    static func name(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    /// Fehlende Werte eines Eintrags aus seinen Zutaten. Hat der Nutzer den Wert selbst nachgetragen, fehlt er nicht mehr.
    static func ofEntry(items: [MealItem], protein: Double, carbs: Double, fat: Double) -> Set<SurfaceMacro> {
        let marked: Set<SurfaceMacro> = Set(items.flatMap { $0.missing ?? [] }.compactMap { SurfaceMacro(rawValue: $0) })
        return marked.filter { macro in
            switch macro {
            case .protein: return protein == 0
            case .carbs: return carbs == 0
            case .fat: return fat == 0
            }
        }
    }
}

extension FoodProduct {
    /// Kurzzeile der Trefferliste: kcal und Eiweiß je 100 g oder ml, bei fehlendem Eiweiß „k. A.“.
    var per100Text: String {
        if missing.contains(.protein) {
            return "\(Int(kcal100)) kcal · \(T("gp408.na.short")) \(T("macro.proteinShort"))\n\(T("s2.barcode.per100", unit.symbol))"
        }
        return unit == .milliliters
            ? T("food.per100ml", Int(kcal100), Int(protein100.rounded()))
            : T("food.per100", Int(kcal100), Int(protein100.rounded()))
    }
}

extension Array where Element == Meal {
    /// K12: Hinweis unter der Summe dieser Einträge.
    var missingNote: String? { MissingMacros.dayNote(map(\.missingMacros)) }
}

extension Meal {
    var missingMacros: Set<SurfaceMacro> {
        // Ohne eine Null fehlt nichts; dann müssen die Zutaten nicht gelesen werden (Listen mit vielen Zeilen).
        guard protein == 0 || carbs == 0 || fat == 0 else { return [] }
        return MissingMacros.ofEntry(items: items, protein: protein, carbs: carbs, fat: fat)
    }
}
