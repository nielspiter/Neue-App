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
        /// GP-0355 USDA: Name eines Maßes aus `BasicFoods.json` mit Menge, genau wie in der Liste („1 EL“, „1 Stück,
        /// groß“, englisch „1 tbsp“); nil bei den übrigen Maßen (Name dann aus `unit`).
        var title: String? = nil
        var id: String { title.map { "usda|\($0)|\(grams)" } ?? unit.rawValue }
    }

    /// GP-0355 USDA: so viele Maße stehen sofort da, der Rest unter „Weitere Maße“.
    static let visibleCount: Int = 5

    /// GP-0355 USDA: Reihenfolge der Maße aus `BasicFoods.json` nach dem Wort vor dem ersten Komma; Unbekanntes dahinter.
    static let usdaOrder: [String] = ["EL", "TL", "Stück", "Scheibe", "Tasse", "Glas"]

    /// Wort vor dem ersten Komma eines USDA-Maßes („Stück, groß“ → „Stück“).
    static func category(_ label: String) -> String {
        let head: Substring = label.split(separator: ",", maxSplits: 1, omittingEmptySubsequences: false).first ?? Substring(label)
        return head.trimmingCharacters(in: .whitespaces)
    }

    /// Einheit eines USDA-Maßes für die Anzahl-Zeile; Stück und Scheibe zählen als Stück.
    static func unit(forLabel label: String) -> HouseholdUnit {
        switch category(label) {
        case "EL": return .tablespoon
        case "TL": return .teaspoon
        case "Tasse": return .cup
        case "Glas": return .glass
        default: return .piece
        }
    }

    /// Menge vor dem Namen eines USDA-Maßes („1“, „0,5“; englisch „0.5“), höchstens zwei Nachkommastellen wie in der Liste.
    static func amountText(_ amount: Double, language: String) -> String {
        amount.formatted(.number.precision(.fractionLength(0...2)).grouping(.never)
            .locale(Locale(identifier: language == "en" ? "en_US" : "de_DE")))
    }

    /// GP-0355 USDA: die Maße eines Grundlebensmittels aus `BasicFoods.json` (food_portion), Name und Gramm genau aus der
    /// Liste, sortiert EL, TL, Stück, Scheibe, Tasse; innerhalb einer Art in der Reihenfolge der Liste. Ohne Feld: keine.
    static func usda(_ food: BasicFood?, language: String) -> [Measure] {
        guard let portions = food?.portions else { return [] }
        let valid: [(offset: Int, element: BasicFood.Portion)] = portions.enumerated()
            .filter { $0.element.grams > 0 && $0.element.grams.isFinite && $0.element.amount > 0 }
            .map { (offset: $0.offset, element: $0.element) }
        func rank(_ portion: BasicFood.Portion) -> Int {
            usdaOrder.firstIndex(of: category(portion.label)) ?? usdaOrder.count
        }
        let sorted = valid.sorted { a, b in
            let ra = rank(a.element), rb = rank(b.element)
            return ra != rb ? ra < rb : a.offset < b.offset
        }
        return sorted.map { item -> Measure in
            let portion = item.element
            let name: String = language == "en" ? portion.en : portion.label
            return Measure(unit: unit(forLabel: portion.label), grams: portion.grams,
                           title: amountText(portion.amount, language: language) + " " + name)
        }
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
    /// GP-0355 USDA: zuerst die Maße aus `BasicFoods.json` (`usda`), dahinter die bisher belegten aus `Ingredients.json`,
    /// soweit dasselbe Gewicht nicht schon als USDA-Maß dasteht (Ei 50 g = „1 Stück, groß“).
    static func forProduct(_ product: FoodProduct, foods: [BasicFood] = BasicFoods.all,
                           portions: [USDATables.Portion] = USDATables.file?.portions ?? [],
                           language: String = BasicFoods.appLanguage) -> [Measure] {
        if product.isBasicFood {
            let food: BasicFood? = foods.first { BasicFoods.idPrefix + $0.id == product.id }
            let labeled: [Measure] = usda(food, language: language)
            let older: [Measure] = documented(fdcId: food?.fdcId, portions: portions)
                .filter { measure in !labeled.contains { $0.grams == measure.grams } }
            return labeled + older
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
