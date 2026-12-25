import SwiftUI

/// GP-0131 (Inventar Nr. 57, 61, 62, Stufe 2): Suche und Lebensmittel-Detail wie im Vorbild, mit eigenen Texten.
/// - Nr. 57: Bei leerem Suchfeld eine Liste „Vorschläge“ aus der vorhandenen Grundlebensmittel-Tabelle (`BasicFoods`,
///   nur lokal, keine Netzabfrage), je mit üblicher Portion und kcal aus den Daten; über der Tastatur zwei Knöpfe
///   „Selbst anlegen“ (vorhandener Weg `OwnFoodEditor` mit dem Suchwort) und „Einsprechen“ (vorhandenes Blatt
///   „Mit Worten beschreiben“ mit Diktier-Knopf).
/// - Nr. 61: Im Lebensmittel-Detail stehen alle weiteren Nährwerte hinter einer Zeile „Weitere Nährwerte“.
/// - Nr. 62: Portionen als Zahl, wahlweise als Bruch (ganze Zahl plus ¼, ⅓, ½, ⅔, ¾) oder als Dezimalzahl.
/// Reine Regeln ohne Oberfläche. Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
enum Z2SearchExtras {
    /// Gemerkte Stückzahl-Art (Bruch/Dezimal, `@AppStorage` in `Z2SearchExtrasViews`); Löschen und Sicherung (GP-0344).
    static let modeStorageKey = "gp131.portion.mode"
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Kleinste Tippfläche (pt).
    static let minTap: CGFloat = 44

    // MARK: Vorschläge (Nr. 57)

    /// Feste Reihenfolge häufiger Grundlebensmittel (Kennungen der Tabelle `BasicFoods.json`, alle mit Portion).
    static let suggestionIDs: [String] = [
        "banana", "peanutbutter", "egg", "oats", "greekyogurt", "avocado", "apple", "milkwhole", "almonds", "wwbread",
        "chickenbreastcooked", "whey",
    ]

    /// So viele Vorschläge höchstens.
    static let suggestionLimit = 8

    /// Vorschläge: in fester Reihenfolge, nur vorhandene Einträge mit Portion, nur was zur Ernährungsform passt
    /// (`BasicFoods.fits`), höchstens `limit`. Ohne Tabelle (abgeschaltet) leer, also keine Liste.
    static func suggestions(from foods: [BasicFood], ids: [String] = suggestionIDs, diet: String?,
                            limit: Int = suggestionLimit) -> [BasicFood] {
        let byID = Dictionary(foods.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let picked = ids.compactMap { byID[$0] }.filter { ($0.serving ?? 0) > 0 && BasicFoods.fits($0.group, diet: diet) }
        return Array(picked.prefix(limit))
    }

    /// Zeile unter dem Namen: übliche Portion und kcal dafür, gerundet wie überall im Lebensmittel-Detail.
    static func suggestionDetail(_ product: FoodProduct) -> String {
        let grams = product.defaultGrams
        return T("gp131.suggest.detail", product.amountText(grams), Int(product.amount(grams: grams).kcal))
    }

    // MARK: Portionen (Nr. 62)

    enum CountMode: String, CaseIterable, Identifiable {
        case fraction, decimal
        var id: String { rawValue }
        var titleKey: String { "gp131.portion.mode." + rawValue }
    }

    /// Bruchteile hinter der ganzen Zahl.
    static let fractions: [Double] = [0, 0.25, 1.0 / 3.0, 0.5, 2.0 / 3.0, 0.75]

    /// Zeichen für einen Bruchteil („“ für keinen).
    static func fractionSymbol(_ value: Double) -> String {
        switch nearestFraction(value) {
        case 0.25: return "¼"
        case 0.5: return "½"
        case 0.75: return "¾"
        case let f where abs(f - 1.0 / 3.0) < 0.001: return "⅓"
        case let f where abs(f - 2.0 / 3.0) < 0.001: return "⅔"
        default: return ""
        }
    }

    /// Nächster Bruchteil aus `fractions`.
    static func nearestFraction(_ value: Double) -> Double {
        fractions.min { abs($0 - value) < abs($1 - value) } ?? 0
    }

    /// Größte Zahl an Portionen.
    static let maxServings = 20.0

    /// Portionen aus der Menge; ohne Portion laut Packung oder ohne Menge nil.
    static func servings(grams: Double?, serving: Double?) -> Double? {
        guard let grams, let serving, serving > 0, grams > 0, grams.isFinite else { return nil }
        return grams / serving
    }

    /// Menge aus Portionen, begrenzt auf 0 bis `maxServings` Portionen, auf 0,1 gerundet.
    static func grams(servings: Double, serving: Double) -> Double {
        guard servings.isFinite, serving > 0 else { return 0 }
        let clamped = min(max(servings, 0), maxServings)
        return (clamped * serving * 10).rounded() / 10
    }

    /// Ganze Zahl und Bruchteil (der nächste aus `fractions`; 0,9 wird zu 1).
    static func split(_ servings: Double) -> (whole: Int, fraction: Double) {
        guard servings.isFinite, servings > 0 else { return (0, 0) }
        var whole = Int(servings.rounded(.down))
        var fraction = nearestFraction(servings - Double(whole))
        if servings - Double(whole) > 0.875 { whole += 1; fraction = 0 }
        return (whole, fraction)
    }

    /// Text der Portionen: „1 ½“ als Bruch, „1,5“ als Dezimalzahl (Format der Sprache).
    static func text(_ servings: Double, mode: CountMode, locale: Locale = .current) -> String {
        switch mode {
        case .fraction:
            let parts = split(servings)
            let symbol = fractionSymbol(parts.fraction)
            if parts.whole == 0 { return symbol.isEmpty ? "0" : symbol }
            return symbol.isEmpty ? String(parts.whole) : "\(parts.whole) \(symbol)"
        case .decimal:
            return servings.formatted(.number.precision(.fractionLength(0...2)).locale(locale))
        }
    }

    /// Bruch-Eingabe zu Portionen.
    static func servings(whole: Int, fraction: Double) -> Double {
        Double(max(whole, 0)) + nearestFraction(fraction)
    }

    /// Alle neuen Texte (Test: DE und EN vorhanden).
    static let keys: [String] = CountMode.allCases.map(\.titleKey) + [
        "gp131.suggest.title", "gp131.suggest.detail", "gp131.suggest.a11y", "gp131.keyboard.manual",
        "gp131.keyboard.voice", "gp131.more.title", "gp131.more.a11y", "gp131.portion.title", "gp131.portion.serving",
        "gp131.portion.whole", "gp131.portion.field", "gp131.portion.fraction.a11y",
    ]
}
