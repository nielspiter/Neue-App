import XCTest
import PhotoCore
@testable import Restlos

final class RestlosTests: XCTestCase {
    private func idea(_ title: String = "Rezept", uses: [String] = [], missing: [String] = [], steps: [String] = [],
                      animal: [String] = []) -> RecipeIdea {
        RecipeIdea(title: title, minutes: 15, difficulty: "easy", servings: 2, uses: uses, missing: missing, steps: steps,
                   kcalPerServing: 300, animalProducts: animal)
    }

    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let analysis = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isFoodScene)
        XCTAssertEqual(analysis.recipes.count, 3)
        XCTAssertFalse(analysis.recipes[0].steps.isEmpty)
        XCTAssertTrue(analysis.ingredients.contains { $0.useWithinDays <= 2 })
        // Design D3: „Demo“ steht nicht mehr in jedem Titel, sondern einmal als Hinweis „Beispieldaten“.
        XCTAssertFalse(analysis.recipes.contains { $0.title.hasPrefix("Demo") })
    }

    func testOldAnswerWithoutShelfLifeStillDecodes() throws {
        let json = #"{"name":"Milch","amount":"1 l"}"#.data(using: .utf8)!
        let item = try JSONDecoder().decode(Ingredient.self, from: json)
        XCTAssertEqual(item.category, "other")
        XCTAssertEqual(item.useWithinDays, 5)
        XCTAssertEqual(item.estValue, 0)
    }

    /// Gespeicherte Rezepte älterer Fassungen haben kein `animal_products`: bleiben lesbar.
    func testOldSavedRecipeWithoutAnimalProductsDecodes() throws {
        let json = #"{"title":"Suppe","minutes":20,"difficulty":"easy","servings":2,"uses":["Lauch"],"missing":[],"steps":["Kochen"],"kcal_per_serving":200}"#
        let decoded = try JSONDecoder().decode(RecipeIdea.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.animalProducts, [])
        XCTAssertEqual(decoded.uses, ["Lauch"])
        let roundTrip = try JSONDecoder().decode(RecipeIdea.self, from: JSONEncoder().encode(idea(uses: ["Ei"], animal: ["Ei"])))
        XCTAssertEqual(roundTrip.animalProducts, ["Ei"])
    }

    func testUrgency() {
        XCTAssertEqual(Pantry.urgency(daysLeft: -1), .expired)
        XCTAssertEqual(Pantry.urgency(daysLeft: 0), .today)
        XCTAssertEqual(Pantry.urgency(daysLeft: 2), .soon)
        XCTAssertEqual(Pantry.urgency(daysLeft: 3), .fine)
    }

    // MARK: P1 Vorrat: ganze Wörter statt Wortteile

    func testMatchingUsesWholeWords() {
        // Gegenproben: echte Treffer bleiben.
        XCTAssertTrue(Pantry.matches("Eier", "eier"))
        XCTAssertTrue(Pantry.matches("Ei", "Eier"))
        XCTAssertTrue(Pantry.matches("Reis", "Reis vom Vortag"))
        XCTAssertTrue(Pantry.matches("Gekochter Reis", "Reis vom Vortag"))
        XCTAssertTrue(Pantry.matches("Möhren", "mohren"))
        XCTAssertTrue(Pantry.matches("Zwiebeln", "Rote Zwiebel"))
        XCTAssertTrue(Pantry.matches("Eier, Größe M", "Eier"))
        XCTAssertTrue(Pantry.matches("eggs", "Egg"))
        // Früher Fehltreffer über Wortteile.
        XCTAssertFalse(Pantry.matches("Reis", "Ei"))
        XCTAssertFalse(Pantry.matches("Ei", "Weißwein"))
        XCTAssertFalse(Pantry.matches("Ei", "Eis"))
        XCTAssertFalse(Pantry.matches("Milch", "Hafermilch"))
        XCTAssertFalse(Pantry.matches("Butter", "Erdnussbutter"))
        XCTAssertFalse(Pantry.matches("Rote Paprika", "Rote Bete"))
        XCTAssertFalse(Pantry.matches("Feta", "Zucchini"))
        XCTAssertFalse(Pantry.matches("", "Zucchini"))
    }

    /// Abnahme P1: Vorrat „Ei“, ein Reisgericht wird fertig gekocht → „Ei“ bleibt offen, „Reis“ wird abgebucht.
    func testCookingBooksOnlyWhatTheRecipeUses() {
        let egg = PantryItem(name: "Ei", amount: "", category: "other", useBy: .now, estValue: 0.3)
        let rice = PantryItem(name: "Reis vom Vortag", amount: "", category: "grains", useBy: .now, estValue: 0.3)
        let wine = PantryItem(name: "Weißwein", amount: "", category: "other", useBy: .now, estValue: 4)
        let fried = idea("Gebratener Reis", uses: ["Reis", "Erbsen", "Sojasauce"])
        XCTAssertEqual(Pantry.usedBy(fried, in: [egg, rice, wine]).map(\.name), ["Reis vom Vortag"])
        let omelette = idea("Omelett", uses: ["Ei", "Schnittlauch"])
        XCTAssertEqual(Pantry.usedBy(omelette, in: [egg, rice, wine]).map(\.name), ["Ei"])
        // Schon verbraucht: wird nicht noch einmal gebucht.
        egg.usedAt = .now
        XCTAssertTrue(Pantry.usedBy(omelette, in: [egg]).isEmpty)
    }

    func testMergeDoesNotDuplicateAndKeepsEarlierDate() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let existing = PantryItem(name: "Feta", amount: "1 Packung", category: "dairy",
                                  useBy: now.addingTimeInterval(86_400), estValue: 1.2, addedAt: now)
        let result = Pantry.merge([
            Ingredient(name: "feta", amount: "1/2 Packung", category: "dairy", useWithinDays: 5, estValue: 1),
            Ingredient(name: "Spinat", amount: "", category: "produce", useWithinDays: 2, estValue: 1.5)
        ], into: [existing], now: now)
        XCTAssertEqual(result.refreshed, 1)
        XCTAssertEqual(result.new.map(\.name), ["Spinat"])
        XCTAssertEqual(existing.useBy, now.addingTimeInterval(86_400))
        XCTAssertEqual(existing.amount, "1/2 Packung")
    }

    func testBalance() {
        let a = PantryItem(name: "A", amount: "", category: "other", useBy: .now, estValue: 2)
        a.usedAt = .now
        let b = PantryItem(name: "B", amount: "", category: "other", useBy: .now, estValue: 1)
        b.discardedAt = .now
        let c = PantryItem(name: "C", amount: "", category: "other", useBy: .now, estValue: 5)
        let balance = Pantry.balance([a, b, c])
        XCTAssertEqual(balance.usedCount, 1)
        XCTAssertEqual(balance.wastedCount, 1)
        XCTAssertEqual(balance.usedValue, 2)
        XCTAssertEqual(balance.rescueRate, 0.5)
    }

    func testTimerMinutes() {
        XCTAssertEqual(Pantry.timerMinutes(in: "In der Pfanne 4 Minuten anbraten."), 4)
        XCTAssertEqual(Pantry.timerMinutes(in: "Bake for 20 minutes."), 20)
        XCTAssertEqual(Pantry.timerMinutes(in: "8-10 Min. köcheln lassen"), 8)
        XCTAssertNil(Pantry.timerMinutes(in: "Zucchini würfeln."))
        XCTAssertNil(Pantry.timerMinutes(in: "Ofen auf 200 Grad vorheizen."))
    }

    // MARK: P2 Ernährung und Allergie ohne Wortteil-Fehlalarme

    func testFoodWordsFileLoadsForAllLanguages() {
        XCTAssertTrue(FoodLexicon.isLoaded, "Ohne FoodWords.json gäbe es still keine Prüfung")
        for code in FoodLexicon.supported {
            let lexicon = FoodLexicon.forLanguage(code)
            for group in ["gluten", "lactose", "nuts", "eggs", "fish", "meat", "otherAnimal"] {
                XCTAssertFalse(lexicon.groups[group]?.keys.isEmpty ?? true, "\(code)/\(group) fehlt")
            }
        }
    }

    func testAllergyCheck() {
        let omelette = idea("Omelett", uses: ["Eier", "Feta"], steps: ["Eier verquirlen."])
        XCTAssertEqual(Set(AllergyCheck.hits(in: omelette, allergies: ["eggs", "lactose", "nuts"], language: "de")), ["eggs", "lactose"])
        let soup = idea("Bohnen-Eintopf", uses: ["Bohnen"], steps: ["Kurz einweichen."])
        XCTAssertTrue(AllergyCheck.hits(in: soup, allergies: ["eggs"], language: "de").isEmpty, "'einweichen' ist kein Ei")
        let rice = idea("Gebratener Reis", uses: ["Reis", "Weißwein", "Brei"])
        XCTAssertTrue(AllergyCheck.hits(in: rice, allergies: ["eggs"], language: "de").isEmpty, "Reis und Weißwein sind kein Ei")
    }

    /// Abnahme P2: Alltagsbeispiele, die früher fälschlich ausgeblendet wurden, bleiben sichtbar.
    func testNoFalseAlarmsFromWordParts() {
        let pasta = idea("Spaghetti al dente", uses: ["Spaghetti", "Tomaten"], steps: ["Spaghetti al dente kochen.", "Einen Moment ruhen lassen."])
        XCTAssertTrue(DietCheck.conflicts(in: pasta, diet: "vegetarian", language: "de").isEmpty, "al dente ist keine Ente")
        let moments = idea("Pasta", uses: ["Nudeln"], steps: ["Ein paar Momente warten."])
        XCTAssertTrue(DietCheck.conflicts(in: moments, diet: "vegetarian", language: "de").isEmpty)
        let melon = idea("Obstsalat", uses: ["Honigmelone", "Minze"])
        XCTAssertTrue(DietCheck.conflicts(in: melon, diet: "vegan", language: "de").isEmpty, "Honigmelone ist kein Honig")
        let squash = idea("Suppe", uses: ["Butternutkürbis"], steps: ["Butternut würfeln."])
        XCTAssertTrue(DietCheck.conflicts(in: squash, diet: "vegan", language: "de").isEmpty, "Butternut ist keine Butter")
        let porridge = idea("Porridge", uses: ["Haferflocken", "Hafermilch"], steps: ["Die Milch erwärmen.", "Haferflocken einrühren."])
        XCTAssertTrue(AllergyCheck.hits(in: porridge, allergies: ["lactose"], language: "de").isEmpty, "Hafermilch ist laktosefrei")
        let curry = idea("Curry", uses: ["Kokosmilch", "Linsen"])
        XCTAssertTrue(AllergyCheck.hits(in: curry, allergies: ["lactose"], language: "de").isEmpty)
        let toast = idea("Brot", uses: ["Erdnussbutter"])
        XCTAssertTrue(AllergyCheck.hits(in: toast, allergies: ["lactose"], language: "de").isEmpty)
        let onions = idea("Salat", uses: ["Zwiebeln"], steps: ["Zwiebeln hacken."])
        XCTAssertTrue(DietCheck.conflicts(in: onions, diet: "vegetarian", language: "de").isEmpty, "hacken ist kein Hack")
        let mash = idea("Püree", uses: ["Kartoffeln"], steps: ["Mit Muskatnuss würzen."])
        XCTAssertTrue(AllergyCheck.hits(in: mash, allergies: ["nuts"], language: "de").isEmpty)
        let noodles = idea("Pfanne", uses: ["Reisnudeln"], steps: ["Nudeln einweichen."])
        XCTAssertTrue(AllergyCheck.hits(in: noodles, allergies: ["gluten"], language: "de").isEmpty)
        let bowl = idea("Bowl", uses: ["Haferdrink", "Sojajoghurt", "Petersilie, gehackt", "Gemüsebrühe"])
        XCTAssertTrue(DietCheck.conflicts(in: bowl, diet: "vegan", language: "de").isEmpty)
        let cheese = idea("Toast", uses: ["veganer Käse"])
        XCTAssertTrue(DietCheck.conflicts(in: cheese, diet: "vegan", language: "de").isEmpty)
    }

    /// Gegenproben: echte Treffer werden weiter gefunden.
    func testRealHitsStillFound() {
        let salad = idea("Gurkensalat", uses: ["Gurke", "Joghurt", "Dill"])
        XCTAssertEqual(DietCheck.conflicts(in: salad, diet: "vegan", language: "de"), ["Joghurt"])
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "vegetarian", language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "all", language: "de").isEmpty)
        let ham = idea("Nudeln", uses: ["Nudeln", "Schinken"])
        XCTAssertEqual(DietCheck.conflicts(in: ham, diet: "vegetarian", language: "de"), ["Schinken"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Rinderhack"]), diet: "vegetarian", language: "de"), ["Rinderhack"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Hähnchenbrust"]), diet: "vegetarian", language: "de"), ["Hähnchenbrust"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Entenbrust"]), diet: "vegetarian", language: "de"), ["Entenbrust"])
        // Tierprodukt nur in den Schritten wird auch gefunden.
        let soup = idea("Suppe", uses: ["Kartoffeln", "Lauch"], steps: ["Gemüse kochen", "Mit einem Schuss Sahne verfeinern"])
        XCTAssertFalse(DietCheck.conflicts(in: soup, diet: "vegan", language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: soup, diet: "vegetarian", language: "de").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Haselnüsse"]), allergies: ["nuts"], language: "de"), ["nuts"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Erdnussbutter"]), allergies: ["nuts"], language: "de"), ["nuts"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Thunfisch"]), allergies: ["fish"], language: "de"), ["fish"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Milchreis"]), allergies: ["lactose"], language: "de"), ["lactose"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Hafermilch", "Milch"]), allergies: ["lactose"], language: "de"), ["lactose"])
        // „Milch, Haferflocken“ im Schritt: Komma trennt, die Milch bleibt Milch.
        let oats = idea(uses: ["Haferflocken"], steps: ["Milch, Haferflocken und Zimt aufkochen."])
        XCTAssertEqual(AllergyCheck.hits(in: oats, allergies: ["lactose"], language: "de"), ["lactose"])
        XCTAssertEqual(Set(AllergyCheck.hits(in: idea("Pfannkuchen", uses: ["Mehl", "Eier"]), allergies: ["gluten", "eggs"], language: "de")),
                       ["gluten", "eggs"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Muschelnudeln"]), allergies: ["gluten", "fish"], language: "de"), ["gluten"])
    }

    /// Die eigene Liste der KI (`animal_products`) zählt mit, auch für Wörter ohne Suchwort.
    func testAnimalProductsFromTheAIAreChecked() {
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Honig"]), diet: "vegan", language: "de"), ["Honig"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Kaviar"]), diet: "vegan", language: "de"), ["Kaviar"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Hafermilch"], animal: ["Hafermilch"]), diet: "vegan", language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["keine"]), diet: "vegan", language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Eier"], animal: ["Ei", "Milch"]), diet: "vegetarian", language: "de").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Speck"]), diet: "vegetarian", language: "de"), ["Speck"])
        // Französisch ohne passendes Suchwort: die Liste der KI genügt.
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["lentilles"], animal: ["caviar"]), diet: "vegan", language: "fr"), ["caviar"])
    }

    func testLactoseFreeMilkIsFineForAllergyButNotVegan() {
        let milk = idea(uses: ["laktosefreie Milch"])
        XCTAssertTrue(AllergyCheck.hits(in: milk, allergies: ["lactose"], language: "de").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: milk, diet: "vegan", language: "de"), ["laktosefreie Milch"])
    }

    /// Je Sprache eigene Suchwörter, ohne Fehlfreunde aus anderen Sprachen.
    func testOtherLanguages() {
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["oats", "oat milk"], steps: ["Warm the milk."]), allergies: ["lactose"], language: "en").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["carrots"], steps: ["Blend until creamy."]), allergies: ["lactose"], language: "en").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["tofu", "minced garlic"]), diet: "vegetarian", language: "en").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea("Eggplant curry", uses: ["eggplant"]), allergies: ["eggs"], language: "en").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["chicken thighs"]), diet: "vegetarian", language: "en"), ["chicken thighs"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["lait de coco"], steps: ["Ajouter le lait de coco."]), allergies: ["lactose"], language: "fr").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["laitue"]), allergies: ["lactose"], language: "fr").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["beurre"]), allergies: ["lactose"], language: "fr"), ["lactose"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["oignon"], steps: ["Hachez l'oignon."]), diet: "vegetarian", language: "fr").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["lechuga"]), allergies: ["lactose"], language: "es").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["cebolla picada"]), diet: "vegetarian", language: "es").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["pollo"]), diet: "vegetarian", language: "es"), ["pollo"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["latte di soia"]), allergies: ["lactose"], language: "it").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["lattuga"]), allergies: ["lactose"], language: "it").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea("Bacalhau de Natal", uses: ["bacalhau"]), allergies: ["lactose"], language: "pt").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["bloemkool"]), allergies: ["gluten"], language: "nl").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["groente"]), diet: "vegetarian", language: "nl").isEmpty, "groente ist keine Ente")
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["kipfilet"]), diet: "vegetarian", language: "nl"), ["kipfilet"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["cebula"], steps: ["Wszystko dobrze mieszać."]), diet: "vegetarian", language: "pl").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["mleko owsiane"]), allergies: ["lactose"], language: "pl").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["mleko"]), allergies: ["lactose"], language: "pl"), ["lactose"])
    }

    func testRecipeSafety() {
        let salad = idea("Gurkensalat", uses: ["Gurke", "Joghurt"])
        XCTAssertFalse(RecipeSafety.isSafe(salad, diet: "vegan", allergies: [], language: "de"))
        XCTAssertTrue(RecipeSafety.isSafe(salad, diet: "vegetarian", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.isSafe(salad, diet: "all", allergies: ["lactose"], language: "de"))
        XCTAssertTrue(RecipeSafety.isSafe(idea(uses: ["Spaghetti"], steps: ["al dente kochen"]), diet: "vegetarian", allergies: [], language: "de"))
    }

    // MARK: Rezepte ordnen, Titel, Böden

    func testGrouping() {
        let a = idea("A", missing: ["x", "y"])
        let b = idea("B")
        let c = idea("C", missing: ["x"])
        let g = [a, b, c].groupedByMissing()
        XCTAssertEqual(g.complete.map(\.title), ["B"])
        XCTAssertEqual(g.needsShopping.map(\.title), ["C", "A"])
    }

    /// Soll „rettet am meisten“: oben steht, was die meisten bald fälligen Dinge verbraucht.
    func testRescueOrdering() {
        let few = idea("Wenig", uses: ["Nudeln", "Spinat"])
        let most = idea("Viel", uses: ["Spinat", "Reis vom Vortag", "Feta"])
        let none = idea("Nichts", uses: ["Nudeln"])
        let urgent = ["Spinat", "Reis", "Feta"]
        XCTAssertEqual(Pantry.rescueCount(most, urgent: urgent), 3)
        let g = [none, few, most].groupedByMissing { Pantry.rescueCount($0, urgent: urgent) }
        XCTAssertEqual(g.complete.map(\.title), ["Viel", "Wenig", "Nichts"])
    }

    func testTitleNamesWhatMustGoToday() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let day: TimeInterval = 86_400
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now, estValue: 1)
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now.addingTimeInterval(-day), estValue: 1)
        let feta = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now.addingTimeInterval(2 * day), estValue: 1)
        let oats = PantryItem(name: "Hafer", amount: "", category: "grains", useBy: now.addingTimeInterval(20 * day), estValue: 1)
        XCTAssertEqual(Pantry.todayNames([spinach, rice, feta, oats], now: now), ["Reis", "Spinat"])
        XCTAssertEqual(Pantry.urgentNames([spinach, rice, feta, oats], now: now), ["Reis", "Spinat", "Feta"])
        let shelves = FridgeShelf.shelves([oats, feta, spinach, rice], now: now)
        XCTAssertEqual(shelves.map { $0.items.map(\.name) }, [["Reis", "Spinat"], ["Feta"], ["Hafer"]])
    }

    func testGuessCategoryForHandAddedItems() {
        XCTAssertEqual(Pantry.guessCategory("Hähnchenbrust", language: "de"), "meat_fish")
        XCTAssertEqual(Pantry.guessCategory("Lachsfilet", language: "de"), "meat_fish")
        XCTAssertEqual(Pantry.guessCategory("Milch", language: "de"), "dairy")
        XCTAssertEqual(Pantry.guessCategory("Hafermilch", language: "de"), "other")
        XCTAssertEqual(Pantry.guessCategory("Gurke", language: "de"), "other")
    }

    func testKcalShownAsRange() {
        let pan = RecipeIdea(title: "Pfanne", minutes: 15, difficulty: "easy", servings: 2, uses: [], missing: [], steps: [], kcalPerServing: 523)
        XCTAssertEqual(pan.kcalRange.low, 410)
        XCTAssertEqual(pan.kcalRange.high, 630)
        let none = RecipeIdea(title: "?", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: [], steps: [], kcalPerServing: 0)
        XCTAssertEqual(none.kcalText, T("recipe.kcal.unknown"))
    }

    // MARK: P5 Grundvorrat, P6 Löschen

    func testStaplesParsing() {
        XCTAssertEqual(Staples.parse("Salz, Öl,, salz\nReis "), ["Salz", "Öl", "Reis"])
        XCTAssertTrue(Staples.parse("  ").isEmpty)
    }

    /// Abnahme P5: Grundvorrat „Mehl“ kommt nicht auf die Einkaufsliste, anderes schon.
    func testStaplesNeverGoOnTheShoppingList() {
        let staples = Staples.parse("Salz, Öl, Mehl, Zwiebeln")
        XCTAssertEqual(Staples.toBuy(["Mehl", "Sojasauce", "Zwiebel"], staples: staples), ["Sojasauce"])
        XCTAssertEqual(Staples.toBuy(["Weizenmehl"], staples: staples), ["Weizenmehl"], "nur ganze Wörter")
        XCTAssertEqual(Staples.toBuy(["Basilikum"], staples: []), ["Basilikum"])
    }

    /// Abnahme P6: „Alle Daten löschen“ entfernt jeden eigenen Schlüssel, auch den Grundvorrat.
    func testDeleteAllWipesEveryOwnKey() throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("Salz, Öl", forKey: Staples.key)
        defaults.set(true, forKey: RestlosKeys.reminder)
        RestlosData.wipeDefaults(defaults)
        let left = (defaults.persistentDomain(forName: suite) ?? [:]).keys.filter { $0.hasPrefix("restlos.") }
        XCTAssertTrue(left.isEmpty, "übrig: \(left)")
        XCTAssertTrue(Staples.load(defaults).isEmpty)
    }

    func testExportContainsShoppingList() {
        let item = ShoppingItem(name: "Basilikum")
        let csv = KitchenExport.make(pantry: [], recipes: [], shopping: [item]).csv
        XCTAssertTrue(csv.contains("Basilikum"))
        XCTAssertTrue(csv.contains(T("export.toBuy")))
    }

    // MARK: P4 Erinnerungen

    private var berlin: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }

    private func date(_ day: Int, _ hour: Int) -> Date {
        berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? .now
    }

    /// Je Ding eine Erinnerung am Vortag und am Tag selbst um 17 Uhr, Dinge vom selben Tag in einer Mitteilung.
    func testUseByPlanRemindsDayBeforeAndOnTheDay() {
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: date(28, 12), estValue: 1)
        let feta = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: date(28, 9), estValue: 1)
        let batches = UseByPlan.plan([spinach, feta], now: date(26, 10), calendar: berlin)
        XCTAssertEqual(batches.map(\.date), [date(27, 17), date(28, 17)])
        XCTAssertEqual(UseByPlan.body(for: batches[0], calendar: berlin), T("rem.useby.tomorrow", "Spinat, Feta"))
        XCTAssertEqual(UseByPlan.body(for: batches[1], calendar: berlin), T("rem.useby.today", "Spinat, Feta"))
        // Verbrauchtes wird nicht erinnert.
        spinach.usedAt = .now
        feta.usedAt = .now
        XCTAssertTrue(UseByPlan.plan([spinach, feta], now: date(26, 10), calendar: berlin).isEmpty)
    }

    /// Heute fällig und es ist schon nach dem Vortag: nur „heute verbrauchen“, nie ein falsches „morgen“.
    func testUseByPlanTodayOnly() {
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: date(26, 9), estValue: 1)
        let batches = UseByPlan.plan([rice], now: date(26, 10), calendar: berlin)
        let bodies = batches.map { UseByPlan.body(for: $0, calendar: berlin) }.filter { !$0.isEmpty }
        XCTAssertEqual(bodies, [T("rem.useby.today", "Reis")])
    }
}
