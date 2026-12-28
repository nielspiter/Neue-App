import Foundation

/// „Das esse ich nicht“ (G-A19): einmal im Profil wählen, gilt überall, wo GainPlate etwas vorschlägt:
/// Wochenplan, Auffüll-Idee auf „Heute“ und „Teller aufwerten“ im Ergebnis. Ein ausgeschlossenes Lebensmittel wird nie
/// vorgeschlagen. Eintragen bleibt frei (was gegessen wurde, darf immer ins Tagebuch).
/// Gespeichert nur auf dem iPhone (`UserDefaults`), getrennt vom Plan, damit ein neuer Fragebogen die Auswahl nicht löscht.
enum FoodExclusion: String, CaseIterable, Identifiable, Hashable {
    case meat, fish, dairy, gluten, nuts, eggs, soy

    var id: String { rawValue }
    var title: String { T("exclude.\(rawValue)") }

    static let storageKey = "gain.exclusions"

    /// Zutaten-Kennungen der festen Listen (Wochenplan), die zu diesem Ausschluss gehören.
    var ingredients: Set<String> {
        switch self {
        case .meat: return DishTag.meat
        case .fish: return DishTag.ingredients[.fish] ?? []
        case .dairy: return DishTag.ingredients[.lactose] ?? []
        case .gluten: return DishTag.ingredients[.gluten] ?? []
        case .nuts: return DishTag.ingredients[.nuts] ?? []
        case .eggs: return DishTag.ingredients[.eggs] ?? []
        case .soy: return DishTag.ingredients[.soy] ?? []
        }
    }

    /// „meat,nuts“ ↔ Menge. Unbekannte Teile werden übergangen.
    static func decode(_ raw: String) -> Set<FoodExclusion> {
        Set(raw.split(separator: ",").compactMap { FoodExclusion(rawValue: String($0)) })
    }

    static func encode(_ set: Set<FoodExclusion>) -> String {
        allCases.filter { set.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    /// Gespeicherte Auswahl (leer, solange nichts gewählt ist).
    static var saved: Set<FoodExclusion> {
        decode(UserDefaults.standard.string(forKey: storageKey) ?? "")
    }

    /// Enthält eine Zutatenliste etwas Ausgeschlossenes?
    static func blocks(ingredients ids: Set<String>, _ excluded: Set<FoodExclusion>) -> Bool {
        excluded.contains { !$0.ingredients.isDisjoint(with: ids) }
    }
}

extension PlanDish {
    func isExcluded(by excluded: Set<FoodExclusion>) -> Bool {
        guard !excluded.isEmpty else { return false }
        return FoodExclusion.blocks(ingredients: Set(ingredients.map(\.id)), excluded)
    }
}

extension FillUpFood {
    /// Was in den Auffüll-Ideen steckt (übliche Zubereitung, vorsichtig gezählt).
    static let exclusionsByID: [String: Set<FoodExclusion>] = [
        "shake": [.dairy, .gluten, .nuts], "milk": [.dairy], "nuts": [.nuts], "pbtoast": [.nuts, .gluten],
        "skyr": [.dairy], "trail": [.nuts], "cheesebread": [.dairy, .gluten], "eggs": [.eggs], "cocoa": [.dairy],
        "ricepudding": [.dairy], "avocadobread": [.gluten], "datespb": [.nuts], "cheesecubes": [.dairy],
        "cream": [.dairy], "smoothie": [.dairy, .gluten]
    ]

    func isExcluded(by excluded: Set<FoodExclusion>) -> Bool {
        !(Self.exclusionsByID[id] ?? []).isDisjoint(with: excluded)
    }
}

extension PlateBoost {
    /// Was in den Zugaben steckt. Soße oder Dip kann Milch oder Ei enthalten: vorsichtig gezählt.
    static let exclusionsByID: [String: Set<FoodExclusion>] = [
        "parmesan": [.dairy], "butter": [.dairy], "cheese": [.dairy], "milk": [.dairy], "pb": [.nuts],
        "nuts": [.nuts], "egg": [.eggs], "sauce": [.dairy, .eggs]
    ]

    func isExcluded(by excluded: Set<FoodExclusion>) -> Bool {
        !(Self.exclusionsByID[id] ?? []).isDisjoint(with: excluded)
    }
}

/// Abneigungen gegen einzelne Zutaten (Soll G-A19, „Abneigungen gegen einzelne Lebensmittel“): z. B. „keine Linsen“.
/// Anders als die Ausschlüsse oben ein Wunsch, keine Unverträglichkeit: Der Wochenplan meidet Gerichte damit, solange
/// danach noch ein Gericht für den Platz bleibt; nie fällt deswegen eine Mahlzeit weg. Ein selbst getauschtes Gericht
/// bleibt. Nur auf dem iPhone gespeichert (unter „gain.“, kommt mit der Sicherung mit).
enum FoodDislikes {
    static let storageKey = "gain.food.dislikes"

    static func decode(_ raw: String) -> Set<String> {
        Set(raw.split(separator: ",").map { String($0) }.filter { choices.contains($0) })
    }

    static func encode(_ set: Set<String>) -> String { set.sorted().joined(separator: ",") }

    static var saved: Set<String> { decode(UserDefaults.standard.string(forKey: storageKey) ?? "") }

    /// Alle Zutaten der festen Gerichte außer Öl (steckt fast überall drin und ist kein „Geschmack“).
    static let choices: Set<String> = Set(PlanDish.all.flatMap(\.ingredients).map(\.id)).subtracting(["oil"])
}

extension PlanDish {
    func containsDisliked(_ disliked: Set<String>) -> Bool {
        !disliked.isEmpty && ingredients.contains { disliked.contains($0.id) }
    }
}
