import Foundation

// GP-0355 Stufe 2 (Video des Inhabers 10.12.2026, F15–F19 und G20–G24): Regeln der Suche und des Lebensmittel-Blatts in
// der Werks-Ansicht der Testversion (neue Oberfläche, Stufe 2). Reine Regeln ohne Oberfläche; Stufe 1 und die alte
// Oberfläche bleiben unverändert (dort gelten weiter `NewSearchTab` und die bisherigen Abschnitte).

/// F16: Reiter der Suche in Stufe 2: Alle, Lebensmittel, Mahlzeiten, Gemerkt und „Zuletzt“ als eigener Reiter.
enum Z2SearchTab: String, CaseIterable, Identifiable {
    case all, foods, dishes, saved, recent
    var id: String { rawValue }

    /// Vorhandene Texte: „Alle“, „Lebensmittel“, „Mahlzeiten“, „Gemerkt“, „Zuletzt“.
    var titleKey: String {
        switch self {
        case .all: return "ns.search.tab.all"
        case .foods: return "ns.search.tab.foods"
        case .dishes: return "ns.search.tab.dishes"
        case .saved: return "s2.ns.search.tab.saved"
        case .recent: return "ns.search.recent"
        }
    }

    /// Start-Reiter aus dem bisherigen Wert (Plus-Blatt „Gemerkt“ öffnet weiter „Gemerkt“).
    init(_ tab: NewSearchTab) {
        switch tab {
        case .all: self = .all
        case .dishes: self = .dishes
        case .foods: self = .foods
        case .saved: self = .saved
        }
    }

    /// Nur neue Oberfläche mit Stufe 2.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }
}

/// F17: kurze Listen: drei, vier Einträge, dann „Weitere“, das die lange Liste öffnet.
enum Z2ShortList {
    static let size = 4
    /// So viele Einträge im Reiter „Zuletzt“ (die lange Liste).
    static let recentLongLimit = 30

    static func shown<Element>(_ items: [Element], expanded: Bool, limit: Int = size) -> [Element] {
        expanded ? items : Array(items.prefix(max(limit, 0)))
    }

    /// Wie viele noch hinter „Weitere“ stehen (0 = kein Knopf).
    static func moreCount(total: Int, expanded: Bool, limit: Int = size) -> Int {
        expanded ? 0 : max(total - max(limit, 0), 0)
    }

    /// F19: Indizes der Namen, die nicht schon in `excluding` stehen (gleicher Name zählt als dasselbe, wie
    /// `NewSearchLogic.key`), Reihenfolge bleibt.
    static func unique(_ names: [String], excluding: [String]) -> [Int] {
        let shown: Set<String> = Set(excluding.map { NewSearchLogic.key($0) })
        return names.indices.filter { !shown.contains(NewSearchLogic.key(names[$0])) }
    }
}

/// G22: Haushaltsmaße nur, wenn für genau dieses Lebensmittel ein Gewicht belegt ist: USDA food_portion aus
/// `Resources/Ingredients.json` (gleiche FDC-Nummer) bzw. die Portion laut Packung bei Produkten mit Strichcode.
/// Keine festen Gramm für alle Lebensmittel (ein EL Mehl wiegt nicht so viel wie ein EL Milch).
enum Z2Measures {
    struct Measure: Equatable, Identifiable {
        let unit: HouseholdUnit
        let grams: Double
        var id: String { unit.rawValue }
    }

    /// Reihenfolge wie im Video: EL, Tasse, Stück, TL, Glas; dahinter die Portion laut Packung.
    static let order: [HouseholdUnit] = [.tablespoon, .cup, .piece, .teaspoon, .glass, .serving]

    /// Einheit eines USDA-Maßes nach dem Ende der Kennung („milk.tbsp“, „egg.large“, „water.cup“).
    static func unit(forPortionID id: String) -> HouseholdUnit? {
        guard let suffix = id.split(separator: ".").last.map(String.init) else { return nil }
        switch suffix {
        case "tbsp": return .tablespoon
        case "tsp": return .teaspoon
        case "cup": return .cup
        case "glass": return .glass
        case "large", "medium", "small", "piece", "slice": return .piece
        default: return nil
        }
    }

    /// Belegte Maße für eine FDC-Nummer, je Einheit das erste, in fester Reihenfolge.
    static func documented(fdcId: Int?, portions: [USDATables.Portion]) -> [Measure] {
        guard let fdcId else { return [] }
        var found: [HouseholdUnit: Double] = [:]
        for portion in portions where portion.fdcId == fdcId && portion.grams > 0 {
            guard let unit = unit(forPortionID: portion.id), found[unit] == nil else { continue }
            found[unit] = portion.grams
        }
        return order.compactMap { unit in found[unit].map { Measure(unit: unit, grams: $0) } }
    }

    /// Maße für ein Produkt der Suche: Grundlebensmittel über die FDC-Nummer, sonst die Portion laut Packung.
    static func forProduct(_ product: FoodProduct, foods: [BasicFood] = BasicFoods.all,
                           portions: [USDATables.Portion] = USDATables.file?.portions ?? []) -> [Measure] {
        if product.isBasicFood {
            let food: BasicFood? = foods.first { BasicFoods.idPrefix + $0.id == product.id }
            return documented(fdcId: food?.fdcId, portions: portions)
        }
        if let serving = product.servingGrams, serving > 0, serving.isFinite {
            return [Measure(unit: .serving, grams: serving)]
        }
        return []
    }

    /// Anzahl für ein Maß in halben Schritten (mindestens ½); Gramm auf 1 g gerundet.
    static func grams(count: Double, measure: Measure) -> Double {
        (max(count, 0.5) * measure.grams).rounded()
    }

    /// Wie viele Maße die Grammzahl ist (auf ½ gerundet); nil ohne Menge.
    static func count(grams: Double?, measure: Measure) -> Double? {
        guard let grams, grams > 0, measure.grams > 0 else { return nil }
        return max((grams / measure.grams * 2).rounded() / 2, 0.5)
    }
}

/// G20–G24: Aufbau des Lebensmittel-Blatts aus der Suche in Stufe 2 (Menge zuerst, ohne Vorgabe; Nährwerte darunter;
/// Quelle im Profil unter „Quellen und Methoden“).
enum Z2AmountFirst {
    /// Nur Detail aus der Suche (nicht nach einem Scan) und nur Stufe 2, wie `Z2SearchAmount`.
    static func isOn(scanned: Bool, defaults: UserDefaults = .standard) -> Bool {
        !scanned && Z2SearchAmount.isOn(defaults: defaults)
    }

    /// G21: keine voreingestellte Menge (leer, bis der Nutzer wählt); sonst wie bisher die Portion bzw. 100 g.
    static func startGrams(_ product: FoodProduct, amountFirst: Bool) -> Double? {
        amountFirst ? nil : product.defaultGrams
    }

    /// Eintragen erst mit einer Menge über 0.
    static func canAdd(_ grams: Double?) -> Bool {
        guard let grams, grams.isFinite else { return false }
        return grams > 0
    }

    /// G24: Quelle unter dem Blatt nur noch bei Produkten mit Packungswerten (Open Food Facts, Lizenzpflicht), nicht bei
    /// Grundlebensmitteln (USDA steht im Profil unter „Quellen und Methoden“).
    static func showsSourceOnSheet(_ product: FoodProduct) -> Bool { !product.isBasicFood }
}
