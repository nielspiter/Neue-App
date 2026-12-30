import SwiftUI

/// GP-0131 (Inventar Nr. 74, Stufe 2): Eintrag-Detail mit „Menge“ und Umschalter Portion / g / oz wie im Vorbild,
/// mit eigenen Texten. Es gibt keine neue Rechnung: geändert wird über die vorhandenen Wege `Meal.setAmount(grams:)`
/// bzw. `Meal.scaleAmount(by:)`, „Rückgängig“ über die eine Leiste (`UndoBar.mealAmountChanged`). Gespeichert wird
/// weiter metrisch; Unzen sind nur Anzeige und Eingabe. Reine Regeln ohne Oberfläche.
/// Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
enum Z2EntryAmount {
    /// Gemerkte Mengen-Einheit (`@AppStorage` in `Z2EntryAmountSection`); Löschen und Sicherung (GP-0344).
    static let unitStorageKey = "gp131.entry.unit"
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Kleinste Tippfläche (pt).
    static let minTap: CGFloat = 44

    /// Gramm je Unze (internationale Unze, 28,349523125 g).
    static let gramsPerOunce = 28.349523125

    enum Unit: String, CaseIterable, Identifiable {
        case portion, grams, ounces
        var id: String { rawValue }
        var titleKey: String { "gp131.entry.unit." + rawValue }
    }

    /// Unzen nur, wenn das iPhone nicht metrisch eingestellt ist oder jemand selbst Pfund gewählt hat.
    static func offersOunces(system: Locale.MeasurementSystem = Locale.current.measurementSystem,
                             mass: Units.Mass = Units.mass) -> Bool {
        system != .metric || mass == .lb
    }

    /// Angebotene Einheiten: Portion immer; g (bzw. ml) nur, wenn jeder Posten eine Menge hat; oz nur bei Gramm
    /// (bei Getränken in ml gäbe es sonst Flüssig-Unzen, die die App nicht führt) und nur nach `offersOunces`.
    static func units(amountGrams: Double?, isLiquid: Bool, ounces: Bool = Z2EntryAmount.offersOunces()) -> [Unit] {
        guard let amountGrams, amountGrams > 0 else { return [.portion] }
        return isLiquid || !ounces ? [.portion, .grams] : [.portion, .grams, .ounces]
    }

    /// Bezugsgröße „1 Portion“: bei Einträgen in Portionen die gespeicherte Zahl, sonst die Menge beim Öffnen des
    /// Details (dann heißt „2“ doppelt so viel wie beim Öffnen).
    static func portions(storedAmount: Double, storedUnit: String, grams: Double?, gramsAtOpen: Double?) -> Double {
        if storedUnit == "portion", storedAmount > 0 { return storedAmount }
        guard let grams, let gramsAtOpen, gramsAtOpen > 0 else { return 1 }
        return grams / gramsAtOpen
    }

    /// Angezeigte Zahl in der gewählten Einheit.
    static func shown(_ unit: Unit, grams: Double?, portions: Double) -> Double? {
        switch unit {
        case .portion: return portions
        case .grams: return grams
        case .ounces: return grams.map { $0 / gramsPerOunce }
        }
    }

    /// Faktor für eine eingetippte Zahl; nil, wenn leer, ungültig oder unverändert (`AmountChange.factor`).
    static func factor(_ unit: Unit, entered: Double?, grams: Double?, portions: Double) -> Double? {
        guard let entered, entered > 0, entered.isFinite else { return nil }
        switch unit {
        case .portion:
            return AmountChange.factor(from: portions, to: entered)
        case .grams:
            guard let grams else { return nil }
            return AmountChange.factor(from: grams, to: entered)
        case .ounces:
            guard let grams else { return nil }
            return AmountChange.factor(from: grams, to: entered * gramsPerOunce)
        }
    }

    /// Text der Zahl: Portionen und Unzen mit bis zu zwei, Gramm mit höchstens einer Nachkommastelle.
    static func text(_ value: Double, unit: Unit, locale: Locale = .current) -> String {
        let digits = unit == .grams ? 0...1 : 0...2
        return value.formatted(.number.precision(.fractionLength(digits)).locale(locale))
    }

    /// Plakette am Kopf: Änderung der kcal seit dem Öffnen (nil = keine Änderung, also keine Plakette).
    static func kcalDelta(now: Double, atOpen: Double?) -> Double? {
        guard let atOpen else { return nil }
        let delta = now - atOpen
        return abs(delta) < 0.5 ? nil : delta
    }

    /// Alle neuen Texte (Test: DE und EN vorhanden).
    static let keys: [String] = Unit.allCases.map(\.titleKey) + [
        "gp131.entry.amount", "gp131.entry.field", "gp131.entry.portionNote", "gp131.entry.apply",
    ]
}
