import Foundation

// Navigationskarte Fassung 4.1, Teil F Schritt 8 „Plan-Zuständigkeiten und eigene Speisen“ (68, 71, 76a, 76b, 77–79,
// 83, 92, 93, E-08, G-33, G-39). Regeln ohne Ansicht:
// - Zielverlauf `PL-ZV` mit Filter (alle / Tagesziel / Nährstoff), auch vorgefiltert aus `FS-NAE-D` „Frühere Ziele“.
// - Eigene Lebensmittel und Gerichte `PL-EIG` mit Filter (Lebensmittel / Gerichte / Favoriten) und „Verträglich“.
// - „Als Datei teilen“ (76a, 76b) mit Vorschau; ohne „Werte einschließen“ nur Namen und Mengen.

// MARK: - Zielverlauf mit Filter (`PL-ZV`)

enum GoalTimeline {
    /// Filter laut C0 `PL-ZV`.
    enum Filter: String, CaseIterable, Identifiable, Equatable {
        case all, dailyTargets, nutrients

        var id: String { rawValue }

        var title: String { T("own4.zv.filter.\(rawValue)") }

        /// Anker aus der Suche oder einem Direktsprung (`PL-ZV#nutrients`).
        static func from(anchor: String?) -> Filter {
            guard let anchor, let filter = Filter(rawValue: anchor) else { return .all }
            return filter
        }
    }

    /// Eine Fassung im Verlauf: eine Planänderung oder ein geändertes Nährstoffziel.
    struct Item: Identifiable, Equatable {
        enum Kind: Equatable {
            case goal(GoalRecord)
            case nutrient(NutrientTargetChange)
        }

        let id: String
        let date: Date
        let kind: Kind
    }

    /// Planänderungen, die die Tagesziele betreffen (Filter „Tagesziel“).
    static let dailyTargetKinds: Set<GoalRecord.Kind> = [.newPlan, .restart, .kcal, .weeklyCheck, .program, .budget,
                                                          .training]

    /// Welche Filter der Zustand anbietet: im Schutzfall sind Nährstoffe ausgeblendet (V3), also auch ihr Filter.
    static func filters(_ state: GateState) -> [Filter] {
        ProtectionGate.shows(.nutrients, state) ? Filter.allCases : [.all, .dailyTargets]
    }

    /// Fassungen nach Filter, neueste zuerst. `nutrientKey` grenzt den Filter „Nährstoff“ auf einen Nährstoff ein
    /// (vorgefiltert aus `FS-NAE-D`). Im Schutzfall nie Nährstoff-Fassungen.
    static func items(records: [GoalRecord], nutrientChanges: [NutrientTargetChange], filter: Filter,
                      nutrientKey: String? = nil, state: GateState) -> [Item] {
        var out: [Item] = []
        if filter != .nutrients {
            for record in records where filter == .all || dailyTargetKinds.contains(record.kind) {
                out.append(Item(id: "goal:" + record.id.uuidString, date: record.date, kind: .goal(record)))
            }
        }
        if filter != .dailyTargets && ProtectionGate.shows(.nutrients, state) {
            for (index, change) in nutrientChanges.enumerated() {
                if let nutrientKey, filter == .nutrients, change.key != nutrientKey { continue }
                let id: String = "nutrient:\(change.key):\(index)"
                out.append(Item(id: id, date: change.date, kind: .nutrient(change)))
            }
        }
        return out.sorted { $0.date > $1.date }
    }

    /// Zahlen nur, wenn der Zustand sie erlaubt: zahlenarm Fassungen mit Datum ohne Zahlen, Schutzfall nur Datum und Art.
    static func showsValues(_ state: GateState) -> Bool { ProtectionGate.showsNumbers(.goalHistory, state) }
}

// MARK: - „Gilt ab …“ (131, G-33) und Ziele ab Datum (92)

enum ValidFrom {
    /// „Gilt ab heute, Mo., 30. Nov. Frühere Tage bleiben, wie sie waren.“ für Tagesziele und Nährstoffziele.
    static func today(now: Date = .now) -> String {
        T("own4.validFrom", now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
    }
}

// MARK: - Eigene Lebensmittel und Gerichte (`PL-EIG`)

enum OwnLibrary {
    /// Filter laut C0 `PL-EIG`.
    enum Filter: String, CaseIterable, Identifiable, Equatable {
        case foods, dishes, favorites

        var id: String { rawValue }
        var title: String { T("own4.eig.filter.\(rawValue)") }
        var purpose: String { T("own4.eig.filter.\(rawValue).d") }

        static func from(anchor: String?) -> Filter {
            guard let anchor, let filter = Filter(rawValue: anchor) else { return .foods }
            return filter
        }
    }

    /// Kandidaten für Ideen (E-08): bei wenig Appetit kommen die als „Verträglich“ markierten eigenen Speisen zuerst,
    /// sonst bleibt die Reihenfolge. Stabil: innerhalb der Gruppen ändert sich nichts.
    static func ordered(_ own: [TodayIdeas.Own], tolerable: Set<String>, tolerableFirst: Bool) -> [TodayIdeas.Own] {
        guard tolerableFirst, !tolerable.isEmpty else { return own }
        let first: [TodayIdeas.Own] = own.filter { tolerable.contains($0.id) }
        let rest: [TodayIdeas.Own] = own.filter { !tolerable.contains($0.id) }
        return first + rest
    }
}

// MARK: - Als Datei teilen (76a, 76b)

/// Inhalt einer geteilten Datei. Ohne „Werte einschließen“ stehen nur Name, Marke, Portion und Zutaten mit Menge drin.
struct OwnShareFile: Codable, Equatable {
    static let format = 1

    struct Ingredient: Codable, Equatable {
        var name: String
        var grams: Double
        var kcal: Double?
        var protein: Double?
        var carbs: Double?
        var fat: Double?
    }

    var format: Int = OwnShareFile.format
    var app: String = AppName.display
    /// "food" oder "dish".
    var kind: String
    var name: String
    var brand: String?
    var isLiquid: Bool?
    var servingGrams: Double?
    var servingName: String?
    /// Werte je 100 g bzw. 100 ml (nur mit „Werte einschließen“).
    var kcal100: Double?
    var protein100: Double?
    var carbs100: Double?
    var fat100: Double?
    var portions: Int?
    var cookedGrams: Double?
    var link: String?
    var ingredients: [Ingredient]?
    /// Zubereitungsschritte eines Gerichts (P3 Nr. 16), in ihrer Reihenfolge.
    var steps: [String]?
    var includesValues: Bool

    static func food(_ food: OwnFood, includeValues: Bool) -> OwnShareFile {
        var file = OwnShareFile(kind: "food", name: food.name, includesValues: includeValues)
        file.brand = food.brand.isEmpty ? nil : food.brand
        file.isLiquid = food.isLiquid
        file.servingGrams = food.servingGrams > 0 ? food.servingGrams : nil
        file.servingName = food.servingName.isEmpty ? nil : food.servingName
        if includeValues {
            file.kcal100 = food.kcal100
            file.protein100 = food.protein100
            file.carbs100 = food.carbs100
            file.fat100 = food.fat100
        }
        return file
    }

    static func dish(_ dish: OwnDish, includeValues: Bool) -> OwnShareFile {
        var file = OwnShareFile(kind: "dish", name: dish.name, includesValues: includeValues)
        file.portions = dish.portions
        file.cookedGrams = dish.cookedGrams > 0 ? dish.cookedGrams : nil
        file.link = dish.link.isEmpty ? nil : dish.link
        file.steps = dish.steps.isEmpty ? nil : dish.steps
        file.ingredients = dish.items.map { item in
            var part = Ingredient(name: item.name, grams: item.grams)
            if includeValues {
                part.kcal = item.kcal
                part.protein = item.protein
                part.carbs = item.carbs
                part.fat = item.fat
            }
            return part
        }
        return file
    }

    func encoded() -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? encoder.encode(self)) ?? Data()
    }

    /// Dateiname ohne Zeichen, die Dateien-Apps stören, z. B. „Haferbrei.gainplate.json“.
    static func fileName(_ name: String) -> String {
        let bad = CharacterSet(charactersIn: "/\\:?%*|\"<>")
        let cleaned: String = name.components(separatedBy: bad).joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let base: String = cleaned.isEmpty ? AppName.display : String(cleaned.prefix(60))
        return base + ".gainplate.json"
    }

    /// Was die Vorschau zeigt: genau das, was die Datei enthält.
    var previewLines: [String] {
        var lines: [String] = [name]
        if let brand { lines.append(brand) }
        if let servingGrams {
            let unit: String = (isLiquid ?? false) ? "ml" : "g"
            lines.append(T("own4.share.p.serving", servingName ?? T("own4.share.p.portion"), servingGrams.whole, unit))
        }
        if let kcal100 {
            lines.append(T("own4.share.p.per100", kcal100.whole, (protein100 ?? 0).oneDecimal))
        }
        if let portions { lines.append(T("own4.share.p.portions", portions)) }
        if let cookedGrams { lines.append(T("own4.share.p.cooked", cookedGrams.whole)) }
        for part in ingredients ?? [] {
            if let kcal = part.kcal {
                lines.append(T("own4.share.p.ingredientValues", part.name, part.grams.whole, kcal.whole))
            } else {
                lines.append(T("own4.share.p.ingredient", part.name, part.grams.whole))
            }
        }
        for (index, step) in (steps ?? []).enumerated() { lines.append("\(index + 1). \(step)") }
        if let link { lines.append(link) }
        return lines
    }

    /// Werte ab Werk einschließen? Nur, wenn der Zustand Zahlen zeigt (V3 „Teilen, Export“): sonst erst nach
    /// ausdrücklichem „Werte einschließen“.
    static func includesValuesByDefault(_ state: GateState) -> Bool { ProtectionGate.showsNumbers(.shareExport, state) }
}
