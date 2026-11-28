import Foundation

/// Lebensmittel-Liste zum Nachschlagen, ohne Foto und ohne Internet.
/// Einstufung nach den Empfehlungen des Netzwerks „Gesund ins Leben“ (BZfE); Texte unter `lex.<id>` und `lex.<id>.d`.
struct LexiconEntry: Identifiable, Hashable {
    let id: String
    let verdict: Verdict
    let category: Category

    enum Category: String, CaseIterable, Identifiable {
        case dairy, meat, fish, eggs, drinks, plants
        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .dairy: return "drop.fill"
            case .meat: return "fork.knife"
            case .fish: return "fish.fill"
            case .eggs: return "oval.fill"
            case .drinks: return "cup.and.saucer.fill"
            case .plants: return "carrot.fill"
            }
        }
    }

    var name: String { T("lex.\(id)") }
    var detail: String { T("lex.\(id).d") }
}

enum Lexicon {
    static let entries: [LexiconEntry] = [
        // Milch und Käse
        LexiconEntry(id: "rawmilk", verdict: .avoid, category: .dairy),
        LexiconEntry(id: "rawmilkcheese", verdict: .avoid, category: .dairy),
        LexiconEntry(id: "softcheese", verdict: .caution, category: .dairy),
        LexiconEntry(id: "bluecheese", verdict: .avoid, category: .dairy),
        LexiconEntry(id: "hardcheese", verdict: .ok, category: .dairy),
        LexiconEntry(id: "mozzarella", verdict: .ok, category: .dairy),
        LexiconEntry(id: "feta", verdict: .caution, category: .dairy),
        LexiconEntry(id: "yogurt", verdict: .ok, category: .dairy),
        LexiconEntry(id: "softice", verdict: .caution, category: .dairy),
        // Fleisch und Wurst
        LexiconEntry(id: "mett", verdict: .avoid, category: .meat),
        LexiconEntry(id: "salami", verdict: .avoid, category: .meat),
        LexiconEntry(id: "rawham", verdict: .avoid, category: .meat),
        LexiconEntry(id: "cookedham", verdict: .ok, category: .meat),
        LexiconEntry(id: "steakrare", verdict: .avoid, category: .meat),
        LexiconEntry(id: "steakdone", verdict: .ok, category: .meat),
        LexiconEntry(id: "liver", verdict: .avoid, category: .meat),
        LexiconEntry(id: "doener", verdict: .caution, category: .meat),
        // Fisch
        LexiconEntry(id: "sushiraw", verdict: .avoid, category: .fish),
        LexiconEntry(id: "sushiveg", verdict: .ok, category: .fish),
        LexiconEntry(id: "smokedsalmon", verdict: .avoid, category: .fish),
        LexiconEntry(id: "hotsmoked", verdict: .caution, category: .fish),
        LexiconEntry(id: "tuna", verdict: .caution, category: .fish),
        LexiconEntry(id: "salmoncooked", verdict: .ok, category: .fish),
        LexiconEntry(id: "oysters", verdict: .avoid, category: .fish),
        LexiconEntry(id: "swordfish", verdict: .avoid, category: .fish),
        // Eier und Süßes
        LexiconEntry(id: "softegg", verdict: .avoid, category: .eggs),
        LexiconEntry(id: "hardegg", verdict: .ok, category: .eggs),
        LexiconEntry(id: "homemayo", verdict: .avoid, category: .eggs),
        LexiconEntry(id: "jarmayo", verdict: .ok, category: .eggs),
        LexiconEntry(id: "tiramisu", verdict: .avoid, category: .eggs),
        LexiconEntry(id: "dough", verdict: .avoid, category: .eggs),
        LexiconEntry(id: "liquorice", verdict: .caution, category: .eggs),
        // Getränke
        LexiconEntry(id: "alcohol", verdict: .avoid, category: .drinks),
        LexiconEntry(id: "alcfreebeer", verdict: .avoid, category: .drinks),
        LexiconEntry(id: "coffee", verdict: .caution, category: .drinks),
        LexiconEntry(id: "energy", verdict: .avoid, category: .drinks),
        LexiconEntry(id: "tonic", verdict: .avoid, category: .drinks),
        LexiconEntry(id: "herbaltea", verdict: .caution, category: .drinks),
        LexiconEntry(id: "water", verdict: .ok, category: .drinks),
        // Obst, Gemüse, Sonstiges
        LexiconEntry(id: "baggedsalad", verdict: .avoid, category: .plants),
        LexiconEntry(id: "sprouts", verdict: .avoid, category: .plants),
        LexiconEntry(id: "frozenberries", verdict: .caution, category: .plants),
        LexiconEntry(id: "fruit", verdict: .ok, category: .plants),
        LexiconEntry(id: "delisalad", verdict: .caution, category: .plants),
        LexiconEntry(id: "honey", verdict: .ok, category: .plants)
    ]

    static func search(_ query: String, in category: LexiconEntry.Category? = nil) -> [LexiconEntry] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return entries.filter { entry in
            (category == nil || entry.category == category)
                && (trimmed.isEmpty || entry.name.lowercased().contains(trimmed) || entry.detail.lowercased().contains(trimmed))
        }
    }
}
