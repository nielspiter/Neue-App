import Foundation
import Observation

/// Einheit, in der ein weiterer Nährwert gezeigt wird. Open Food Facts liefert `…_100g` immer in Gramm;
/// für die Anzeige wird auf Milligramm oder Mikrogramm umgerechnet.
enum NutrientUnit: String, Hashable {
    case g, mg, ug

    var symbol: String {
        switch self {
        case .g: return "g"
        case .mg: return "mg"
        case .ug: return "µg"
        }
    }

    /// Faktor von Gramm (Datenbank) zur Anzeige-Einheit.
    var factorFromGrams: Double {
        switch self {
        case .g: return 1
        case .mg: return 1_000
        case .ug: return 1_000_000
        }
    }
}

/// Wohin ein Wert in der Nährwert-Liste gehört: unter Kohlenhydrate, unter Fett, sonstige, Vitamine und Mineralstoffe.
enum NutrientGroup: Int, Hashable {
    case carbs, fat, other, micro
}

/// Ein Nährwert, den Open Food Facts kennt: Schlüssel in `nutriments` (ohne `_100g`), Name für den Text, Einheit.
struct NutrientSpec: Hashable {
    let key: String
    /// Teil des Text-Schlüssels `nutr.<name>`.
    let name: String
    let unit: NutrientUnit
    let group: NutrientGroup
}

/// Weiterer Nährwert eines Produkts, je 100 g in der Anzeige-Einheit. Kommt nur aus der Datenbank.
struct FoodNutrient: Hashable, Identifiable {
    let spec: NutrientSpec
    let per100: Double

    var id: String { spec.key }
    var label: String { T("nutr.\(spec.name)") }

    /// Wert für die gegessene Menge (Gramm oder ml), wie die vier Hauptwerte: Menge / 100 × Wert je 100.
    func value(amount: Double) -> Double { per100 * max(amount, 0) / 100 }

    /// „3,2 g“, „120 mg“, „2,5 µg“: kleine Werte mit Nachkommastellen, damit nichts zu „0“ wird.
    func text(amount: Double) -> String {
        let v = value(amount: amount)
        let digits = v >= 10 ? 0...0 : (v >= 1 ? 0...1 : 0...2)
        return "\(v.formatted(.number.precision(.fractionLength(digits)))) \(spec.unit.symbol)"
    }
}

extension OpenFoodFacts {
    /// Alle weiteren Nährwerte, die GainPlate aus Open Food Facts zeigt, in der Reihenfolge der Anzeige.
    static let nutrientSpecs: [NutrientSpec] = [
        .init(key: "sugars", name: "sugars", unit: .g, group: .carbs),
        .init(key: "added-sugars", name: "addedSugars", unit: .g, group: .carbs),
        .init(key: "starch", name: "starch", unit: .g, group: .carbs),
        .init(key: "polyols", name: "polyols", unit: .g, group: .carbs),
        .init(key: "saturated-fat", name: "saturatedFat", unit: .g, group: .fat),
        .init(key: "monounsaturated-fat", name: "monoFat", unit: .g, group: .fat),
        .init(key: "polyunsaturated-fat", name: "polyFat", unit: .g, group: .fat),
        .init(key: "trans-fat", name: "transFat", unit: .g, group: .fat),
        .init(key: "omega-3-fat", name: "omega3", unit: .g, group: .fat),
        .init(key: "omega-6-fat", name: "omega6", unit: .g, group: .fat),
        .init(key: "fiber", name: "fiber", unit: .g, group: .other),
        .init(key: "salt", name: "salt", unit: .g, group: .other),
        .init(key: "sodium", name: "sodium", unit: .mg, group: .other),
        .init(key: "cholesterol", name: "cholesterol", unit: .mg, group: .other),
        .init(key: "caffeine", name: "caffeine", unit: .mg, group: .other),
        .init(key: "potassium", name: "potassium", unit: .mg, group: .micro),
        .init(key: "calcium", name: "calcium", unit: .mg, group: .micro),
        .init(key: "magnesium", name: "magnesium", unit: .mg, group: .micro),
        .init(key: "iron", name: "iron", unit: .mg, group: .micro),
        .init(key: "zinc", name: "zinc", unit: .mg, group: .micro),
        .init(key: "phosphorus", name: "phosphorus", unit: .mg, group: .micro),
        .init(key: "iodine", name: "iodine", unit: .ug, group: .micro),
        .init(key: "selenium", name: "selenium", unit: .ug, group: .micro),
        .init(key: "vitamin-a", name: "vitaminA", unit: .ug, group: .micro),
        .init(key: "vitamin-d", name: "vitaminD", unit: .ug, group: .micro),
        .init(key: "vitamin-e", name: "vitaminE", unit: .mg, group: .micro),
        .init(key: "vitamin-k", name: "vitaminK", unit: .ug, group: .micro),
        .init(key: "vitamin-c", name: "vitaminC", unit: .mg, group: .micro),
        .init(key: "vitamin-b1", name: "vitaminB1", unit: .mg, group: .micro),
        .init(key: "vitamin-b2", name: "vitaminB2", unit: .mg, group: .micro),
        .init(key: "vitamin-pp", name: "niacin", unit: .mg, group: .micro),
        .init(key: "vitamin-b6", name: "vitaminB6", unit: .mg, group: .micro),
        .init(key: "vitamin-b9", name: "folate", unit: .ug, group: .micro),
        .init(key: "vitamin-b12", name: "vitaminB12", unit: .ug, group: .micro)
    ]

    /// Zahl aus `nutriments`: Zahl oder Text („4,2“). Leer oder unlesbar: nil.
    static func number(_ value: Any?) -> Double? {
        if let d = value as? Double { return d }
        if let i = value as? Int { return Double(i) }
        if let s = value as? String {
            return Double(s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
        }
        return nil
    }

    /// Weitere Nährwerte je 100 g aus `nutriments`. Nur, was dort steht: negative Werte und mehr als 100 g je 100 g
    /// (Tippfehler in der Datenbank) fallen weg; nichts wird ergänzt oder geschätzt.
    static func extraNutrients(_ nutriments: [String: Any]) -> [FoodNutrient] {
        let listed: [FoodNutrient] = nutrientSpecs.compactMap { spec in
            guard let grams = number(nutriments["\(spec.key)_100g"]), grams.isFinite, grams >= 0, grams <= 100 else { return nil }
            return FoodNutrient(spec: spec, per100: grams * spec.unit.factorFromGrams)
        }
        // Alkohol steht in % vol in der Datenbank und wird in Gramm umgerechnet (Nährstoff-Übersicht, `NutrientCatalog`).
        return listed + [alcoholNutrient(nutriments)].compactMap { $0 }
    }
}

/// Verlauf im Blatt „Eintragen“ (Vorlage MacroFactor „Suchen“): zuletzt eingetragene Lebensmittel zuerst, jedes nur
/// einmal, beim Tippen gefiltert. Rechnet nur auf dem iPhone, aus dem eigenen Tagebuch.
enum LogHistory {
    /// Indizes der Einträge: je Name (ohne Groß/klein und Leerzeichen am Rand) der jüngste, neueste zuerst.
    /// Mit Suchwort nur Einträge, deren Name alle Wörter enthält.
    static func recent(names: [String], dates: [Date], query: String = "", limit: Int = 8) -> [Int] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        var latest: [String: Int] = [:]
        for i in names.indices where i < dates.count {
            let key = names[i].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !key.isEmpty, words.allSatisfy({ key.contains($0) }) else { continue }
            if let j = latest[key], dates[j] >= dates[i] { continue }
            latest[key] = i
        }
        return latest.values
            .sorted { dates[$0] != dates[$1] ? dates[$0] > dates[$1] : $0 < $1 }
            .prefix(limit)
            .map { $0 }
    }
}

/// Wunsch aus dem Blatt „Eintragen“, den Foto-Ablauf zu starten. `RootView` schließt erst das Blatt und öffnet dann
/// die Kamera (zwei Blätter gleichzeitig gehen sonst verloren). Nur im Arbeitsspeicher.
@MainActor
@Observable
final class LogSheetRouter {
    static let shared = LogSheetRouter()
    var wantsPhoto = false
}
