import Foundation
import SwiftData

/// Antwort der KI (Format im Proxy unter recipes/fridge.ts).
struct FridgeAnalysis: Codable, Equatable {
    var isFoodScene: Bool
    var ingredients: [Ingredient]
    var recipes: [RecipeIdea]
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isFoodScene = "is_food_scene", ingredients, recipes, tip
    }
}

struct Ingredient: Codable, Equatable, Hashable {
    var name: String
    var amount: String
}

struct RecipeIdea: Codable, Equatable, Hashable, Identifiable {
    var id: String { title }
    var title: String
    var minutes: Int
    var difficulty: String
    var servings: Int
    var uses: [String]
    var missing: [String]
    var steps: [String]
    var kcalPerServing: Int

    enum CodingKeys: String, CodingKey {
        case title, minutes, difficulty, servings, uses, missing, steps, kcalPerServing = "kcal_per_serving"
    }
}

/// Gespeichertes oder gekochtes Rezept. Liegt nur auf dem iPhone.
@Model
final class SavedRecipe {
    var title: String = ""
    var savedAt: Date = Date()
    var cookedAt: Date?
    var ideaData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(idea: RecipeIdea, photo: Data?) {
        self.title = idea.title
        self.ideaData = try? JSONEncoder().encode(idea)
        self.photo = photo
    }

    var idea: RecipeIdea? {
        ideaData.flatMap { try? JSONDecoder().decode(RecipeIdea.self, from: $0) }
    }
}
