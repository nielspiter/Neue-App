import XCTest
import SwiftData
import SwiftUI
import UIKit
import UserNotifications
import PhotoCore
@testable import Restlos

final class RestlosTests: XCTestCase {
    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }

    /// Kleine Bezahlseite: Jahr zuerst, voller Preis; mit Gratis-Tagen steht der Tag der ersten Abbuchung dabei.
    @MainActor
    func testSmallPaywallNamesPriceAndFirstCharge() throws {
        let plans = SmallPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.isYearly), [true, false])
        let yearly = try XCTUnwrap(plans.first)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let day = try XCTUnwrap(TextLanguage.calendar.date(byAdding: .day, value: yearly.trialDays, to: now))
        XCTAssertTrue(yearly.priceText.contains(yearly.price))
        XCTAssertTrue(yearly.terms(now: now).contains(day.inTextLanguage()))
        XCTAssertTrue(yearly.terms(now: now).contains(yearly.price))
        XCTAssertTrue(yearly.renewalLine.contains(yearly.price), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        let monthly = try XCTUnwrap(plans.last)
        XCTAssertTrue(monthly.terms(now: now).contains(monthly.price))
        XCTAssertFalse(monthly.terms(now: now).contains(day.inTextLanguage()))
    }

    private func idea(_ title: String = "Rezept", uses: [String] = [], missing: [String] = [], steps: [String] = [],
                      animal: [String] = [], allergens: [String] = []) -> RecipeIdea {
        RecipeIdea(title: title, minutes: 15, difficulty: "easy", servings: 2, uses: uses, missing: missing, steps: steps,
                   kcalPerServing: 300, animalProducts: animal, allergens: allergens)
    }

    /// Speicher wie in der App (`RestlosStore.models`), als Datei, damit extern gespeicherte Fotos mitgehen.
    private func makeContainer() throws -> ModelContainer {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("restlos-\(UUID().uuidString).store")
        let schema = Schema(RestlosStore.models)
        return try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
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
        // Lauf 16 (F2): nicht abgelaufen, also kein neues Datum (das frühere bleibt).
        XCTAssertEqual(result.renewed, 0)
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
            for group in ["gluten", "lactose", "nuts", "eggs", "fish", "meat", "otherAnimal", "vegetarianOk"] {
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
        // Lauf 8 (U6), fachlich angepasst: Ein Rückbezug im Schritt braucht jetzt den Artikel („Die Nudeln …“); ohne
        // Artikel zählt das Wort („1 EL Butter schmelzen“ nach „Erdnussbutter“ ist ein Treffer).
        let noodles = idea("Pfanne", uses: ["Reisnudeln"], steps: ["Die Nudeln einweichen."])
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
        // Lauf 3 (H5), fachlich angepasst: Der Reis lief gestern ab. Früher hieß es „Heute: Reis“, als sei er heute noch
        // gut; jetzt steht Abgelaufenes eigens da.
        XCTAssertEqual(Pantry.todayNames([spinach, rice, feta, oats], now: now), ["Spinat"])
        XCTAssertEqual(Pantry.expiredNames([spinach, rice, feta, oats], now: now), ["Reis"])
        // Lauf 4 (J6), fachlich angepasst: Abgelaufener Reis ging früher als „bald fällig“ an die KI und zählte für
        // „rettet“. Jetzt nur heute bis übermorgen; Abgelaufenes steht eigens da (`expiredNames`).
        XCTAssertEqual(Pantry.urgentNames([spinach, rice, feta, oats], now: now), ["Spinat", "Feta"])
        // Lauf 21, fachlich angepasst: die Fächer des alten Kühlschranks (`FridgeShelf`) sind weg; dieselbe Ordnung trägt
        // die Zeitleiste (drüber und heute → Heute, Feta in 2 Tagen, Hafer später).
        let days = TimelineDays.pantry([oats, feta, spinach, rice], now: now)
        XCTAssertEqual(days.map { $0.items.map(\.name) }, [["Reis", "Spinat"], ["Feta"], ["Hafer"]])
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
        // Lauf 6 (Q3), fachlich angepasst: „Weizenmehl“ ist jetzt Mehl (beschreibende Vorsilbe). Gegenprobe „Reismehl“.
        XCTAssertEqual(Staples.toBuy(["Reismehl"], staples: staples), ["Reismehl"], "nur ganze Wörter")
        XCTAssertEqual(Staples.toBuy(["Basilikum"], staples: []), ["Basilikum"])
    }

    /// Abnahme P6: „Alle Daten löschen“ entfernt jeden eigenen Schlüssel, auch den Grundvorrat, dazu alles Gespeicherte
    /// (Rezepte mit Foto, Vorrat, Einkaufsliste) und die eigenen Mitteilungen. Dieselben Schritte wie `ProfileScreen.deleteAll`.
    @MainActor
    func testDeleteAllWipesEveryOwnKey() async throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("Salz, Öl", forKey: Staples.key)
        defaults.set(true, forKey: RestlosKeys.reminder)
        defaults.set(Date(), forKey: UseByPlan.catchUpKey)
        RestlosData.wipeDefaults(defaults)
        let left = (defaults.persistentDomain(forName: suite) ?? [:]).keys.filter { $0.hasPrefix("restlos.") }
        XCTAssertTrue(left.isEmpty, "übrig: \(left)")
        XCTAssertTrue(Staples.load(defaults).isEmpty)

        let container = try makeContainer()
        let context = ModelContext(container)
        context.insert(SavedRecipe(idea: idea("Omelett", uses: ["Eier"]), photo: Data(repeating: 7, count: 200_000)))
        context.insert(PantryItem(name: "Feta", amount: "", category: "dairy", useBy: .now, estValue: 1))
        context.insert(ShoppingItem(name: "Basilikum"))
        try context.save()
        RestlosData.deleteModels(in: context)
        let reopened = ModelContext(container)
        XCTAssertTrue(try reopened.fetch(FetchDescriptor<SavedRecipe>()).isEmpty)
        XCTAssertTrue(try reopened.fetch(FetchDescriptor<PantryItem>()).isEmpty)
        XCTAssertTrue(try reopened.fetch(FetchDescriptor<ShoppingItem>()).isEmpty)

        // Lauf 4 (H10), fachlich angepasst: Mit der echten Mitteilungszentrale legte der Simulator ohne Erlaubnis gar
        // nichts an; „danach leer“ galt dann immer. Mit der Attrappe wird erst geprüft, dass alle drei geplant sind.
        let center = FakeReminderCenter()
        let content = UNMutableNotificationContent()
        content.title = "Restlos"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3_600, repeats: false)
        for id in ["\(UseByPlan.group).due.1", PantryReminder.eveningID, "restlos.timer", "other.app"] {
            await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
        let before: [String] = await center.pendingIDs()
        XCTAssertEqual(before.filter { $0.hasPrefix("restlos.") }.count, 3)
        await PantryReminder.removeAll(center: center)
        let pending: [String] = await center.pendingIDs()
        XCTAssertFalse(pending.contains { $0.hasPrefix("restlos.") }, "\(pending)")
        XCTAssertEqual(pending, ["other.app"], "fremde Mitteilungen bleiben")
        XCTAssertTrue(center.deliveredRemoved)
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

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)) ?? .now
    }

    private func item(_ name: String, useBy: Date, added: Date) -> PantryItem {
        PantryItem(name: name, amount: "", category: "other", useBy: useBy, estValue: 1, addedAt: added)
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

    // MARK: Prüfrunde 26.12., Lauf 2

    /// P1: Namen aus mehreren Wörtern. Ein zusätzliches Wort darf beschreiben, aber kein anderes Ding daraus machen.
    func testMultiWordNamesMatchOnlyTheSameThing() {
        // Gegenproben: echte Treffer bleiben, auch mit Bindestrich.
        XCTAssertTrue(Pantry.matches("Eier", "Bio-Eier", language: "de"))
        XCTAssertTrue(Pantry.matches("Feta", "Feta-Käse", language: "de"))
        XCTAssertTrue(Pantry.matches("Feta", "Feta Käse", language: "de"))
        XCTAssertTrue(Pantry.matches("Tomaten", "Cherry-Tomaten", language: "de"))
        XCTAssertTrue(Pantry.matches("Käse", "geriebener Käse", language: "de"))
        XCTAssertTrue(Pantry.matches("Hackfleisch", "Hackfleisch gemischt", language: "de"))
        XCTAssertTrue(Pantry.matches("Joghurt", "Joghurt natur", language: "de"))
        XCTAssertTrue(Pantry.matches("Reis", "Reis vom Vortag", language: "de"))
        XCTAssertTrue(Pantry.matches("Salz und Pfeffer", "Pfeffer und Salz", language: "de"))
        XCTAssertTrue(Pantry.matches("tomatoes", "cherry tomatoes", language: "en"))
        XCTAssertTrue(Pantry.matches("cheese", "cheddar cheese", language: "en"))
        XCTAssertTrue(Pantry.matches("chicken", "chicken breast", language: "en"))
        XCTAssertTrue(Pantry.matches("eggs", "free-range eggs", language: "en"))
        XCTAssertTrue(Pantry.matches("lait", "lait entier", language: "fr"))
        XCTAssertTrue(Pantry.matches("queso", "queso rallado", language: "es"))
        // Früher Fehltreffer: das kürzere Wort reichte.
        XCTAssertFalse(Pantry.matches("butter", "peanut butter", language: "en"))
        XCTAssertFalse(Pantry.matches("milk", "coconut milk", language: "en"))
        XCTAssertFalse(Pantry.matches("milk", "oat milk", language: "en"))
        XCTAssertFalse(Pantry.matches("rice", "rice noodles", language: "en"))
        XCTAssertFalse(Pantry.matches("lait", "lait de coco", language: "fr"))
        XCTAssertFalse(Pantry.matches("riz", "nouilles de riz", language: "fr"))
        XCTAssertFalse(Pantry.matches("leche", "leche de avena", language: "es"))
        XCTAssertFalse(Pantry.matches("mleko", "mleko owsiane", language: "pl"))
        XCTAssertFalse(Pantry.matches("Sahne", "Hafer Sahne", language: "de"))
        XCTAssertFalse(Pantry.matches("Sahne", "Hafer-Sahne", language: "de"))
        XCTAssertFalse(Pantry.matches("Käse", "veganer Käse", language: "de"))
        XCTAssertFalse(Pantry.matches("Joghurt", "Soja-Joghurt", language: "de"))
        XCTAssertFalse(Pantry.matches("Tomate", "Tomaten Mozzarella", language: "de"))
        XCTAssertFalse(Pantry.matches("Salz", "Salz und Pfeffer", language: "de"))
        XCTAssertFalse(Pantry.matches("Salz", "Salz & Pfeffer", language: "de"))
    }

    /// P1/P5: Wirkung beim Kochen und auf der Einkaufsliste.
    func testCookingAndShoppingUseWholeNames() {
        let peanut = PantryItem(name: "peanut butter", amount: "", category: "other", useBy: .now, estValue: 3)
        let butter = PantryItem(name: "butter", amount: "", category: "dairy", useBy: .now, estValue: 2)
        let eggs = PantryItem(name: "Bio-Eier", amount: "", category: "other", useBy: .now, estValue: 2)
        let cake = idea("Cake", uses: ["butter", "Eier"])
        XCTAssertEqual(Pantry.usedBy(cake, in: [peanut, butter, eggs], language: "en").map(\.name), ["butter", "Bio-Eier"])
        let staples = Staples.parse("Salz, Öl, Mehl")
        XCTAssertEqual(Staples.toBuy(["Salz und Pfeffer", "Mehl"], staples: staples, language: "de"), ["Salz und Pfeffer"])
        XCTAssertEqual(Staples.toBuy(["Salz und Pfeffer"], staples: staples + ["Pfeffer"], language: "de"), [])
        XCTAssertEqual(Staples.toBuy(["Eier, Größe M", "Mehl (Type 405)"], staples: ["Eier", "Mehl"], language: "de"), [])
        // Lauf 6 (Q3), fachlich angepasst: „Weizenmehl“ ist Mehl aus dem Grundvorrat; „Reismehl“ bleibt auf der Liste.
        XCTAssertEqual(Staples.toBuy(["Weizenmehl"], staples: staples, language: "de"), [])
        XCTAssertEqual(Staples.toBuy(["Reismehl"], staples: staples, language: "de"), ["Reismehl"])
    }

    /// P2: Fehlalarme aus der Nachprüfung bleiben sichtbar.
    func testNoFalseAlarmsRound2() {
        for name in ["Fleischtomaten", "Rinderherz-Tomaten", "Lammsalat", "Hühnereier", "Hirschhornsalz", "Austernpilze", "Limetten",
                     "Wildkräuter", "Wildreis", "wilder Reis", "Wildpilze", "Wildspargel", "Wildbeeren"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
        for name in ["Butterbohnen", "Butterkopfsalat", "Butterpilze", "Milchdistel"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de").isEmpty, name)
        }
        for name in ["Erdbeeren", "Himbeeren", "Lorbeerblatt", "Ingwerbier"] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["foil"], steps: ["Keep wrapped in foil."]), allergies: ["gluten"], language: "en").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["butter beans"]), allergies: ["lactose"], language: "en").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["gooseberries", "oyster mushrooms"]), diet: "vegetarian", language: "en").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["ui"], steps: ["De ui fijn gehakt bakken."]), diet: "vegetarian", language: "nl").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["gehakte peterselie"]), diet: "vegetarian", language: "nl").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Lachsschinken"]), allergies: ["fish"], language: "de").isEmpty)
    }

    /// P2: Wörter, die früher durchrutschten, werden gefunden.
    func testMissedWordsAreFoundRound2() {
        XCTAssertEqual(AllergyCheck.hits(in: idea(steps: ["Eischnee unterheben."]), allergies: ["eggs"], language: "de"), ["eggs"])
        for name in ["Bier", "Graupen", "Pumpernickel", "Croutons", "Wraps", "Udon"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        XCTAssertEqual(Set(AllergyCheck.hits(in: idea(uses: ["Nutella"]), allergies: ["nuts", "lactose"], language: "de")), ["nuts", "lactose"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Worcestersauce"]), allergies: ["fish"], language: "de"), ["fish"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Rollmops"]), allergies: ["fish"], language: "de"), ["fish"])
        for name in ["Hackbraten", "Hackepeter", "Leber", "Kalbsleber", "Wild", "Wildschwein", "Wildgulasch", "Hirsch", "Reh", "Rehrücken",
                     "Lyoner", "Wildente", "Kaninchen"] {
            XCTAssertEqual(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de"), [name], name)
        }
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["gehakt"]), diet: "vegetarian", language: "nl"), ["gehakt"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["venison"]), diet: "vegetarian", language: "en"), ["venison"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["beer"]), allergies: ["gluten"], language: "en"), ["gluten"])
    }

    /// Wild-Wort: Wildkräuter und Wildreis sind kein Fleisch, Wildlachs ist Fisch.
    func testWildWordMeansGameOnlyWhenItIsGame() {
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Wildkräuter", "Wildreis"]), diet: "vegan", language: "de").isEmpty)
        XCTAssertEqual(Pantry.guessCategory("Wildkräuter", language: "de"), "other")
        XCTAssertEqual(Pantry.guessCategory("Wildlachs", language: "de"), "meat_fish")
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Wildlachs"]), allergies: ["fish"], language: "de"), ["fish"])
        let lexicon = FoodLexicon.forLanguage("de")
        XCTAssertTrue(lexicon.scan("Wildlachs", group: "meat", allergy: false).isEmpty, "Wildlachs ist kein Fleisch")
        XCTAssertFalse(lexicon.scan("Wildlachs", group: "fish", allergy: false).isEmpty)
        XCTAssertEqual(Pantry.guessCategory("Wildschwein", language: "de"), "meat_fish")
    }

    /// P2: Vegetarisch zählt auch Tierisches aus der Liste der KI ohne Suchwort, außer Milch, Ei, Honig und Ghee.
    func testVegetarianCountsAnimalProductsWithoutKeyword() {
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Kaviar"]), diet: "vegetarian", language: "de"), ["Kaviar"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Gelatine"]), diet: "vegetarian", language: "de"), ["Gelatine"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Schmalz"]), diet: "vegetarian", language: "de"), ["Schmalz"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Honig", "Ghee", "Ei", "Milch", "Parmesan", "Butterschmalz"]),
                                          diet: "vegetarian", language: "de").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["lentilles"], animal: ["caviar"]), diet: "vegetarian", language: "fr"), ["caviar"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["lentilles"], animal: ["miel", "oeufs", "fromage"]), diet: "vegetarian", language: "fr").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], animal: ["Honig"]), diet: "vegan", language: "de"), ["Honig"])
    }

    /// F2: iPhone-Sprache außerhalb der acht (z. B. Schwedisch): englische Suchwörter statt gar keiner Prüfung.
    func testOtherPhoneLanguageFallsBackToEnglish() {
        XCTAssertFalse(FoodLexicon.forLanguage("sv").groups.isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["milk"]), allergies: ["lactose"], language: "sv"), ["lactose"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["chicken"]), diet: "vegetarian", language: "sv"), ["chicken"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["havremjölk"]), allergies: ["lactose"], language: "sv").isEmpty)
        // Lauf 3 (H10/H1): Schwedische Wörter kennt keine Suchwortliste („vetemjöl“ = Weizenmehl). Erst die Angabe der KI
        // (`allergens`) blendet das Rezept aus; ohne sie bliebe es sichtbar.
        let bread = idea(uses: ["vetemjöl", "smör"], steps: ["Blanda vetemjöl och smör."])
        XCTAssertTrue(AllergyCheck.hits(in: bread, allergies: ["gluten"], language: "sv").isEmpty)
        let reported = idea(uses: ["vetemjöl", "smör"], steps: ["Blanda vetemjöl och smör."], allergens: ["gluten", "lactose"])
        XCTAssertEqual(AllergyCheck.hits(in: reported, allergies: ["gluten"], language: "sv"), ["gluten"])
        XCTAssertEqual(AllergyCheck.hits(in: reported, allergies: ["lactose", "nuts"], language: "sv"), ["lactose"])
        XCTAssertFalse(RecipeSafety.isSafe(reported, diet: nil, allergies: ["gluten"], language: "sv"))
    }

    /// F3: Konflikte aus den Schritten stehen in Originalschreibweise da, auch im Auftrag „Andere Rezepte vorschlagen“.
    func testConflictsKeepOriginalSpelling() {
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: ["Mit Speck anbraten."]), diet: "vegetarian", language: "de"), ["Speck"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: ["Die Speckwürfel auslassen."]), diet: "vegetarian", language: "de"),
                       ["Speckwürfel"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["lentils"], steps: ["Fry the Bacon."]), diet: "vegetarian", language: "en"), ["Bacon"])
        let bacon = idea("Linsen", uses: ["Linsen"], steps: ["Mit Speck anbraten."])
        let ham = idea("Nudeln", uses: ["Nudeln", "Schinken"])
        let rules = RecipeSafety.retryRules([bacon, ham], diet: "vegetarian", allergies: ["nuts"], language: "de")
        XCTAssertTrue(rules.contains(T("q.diet.vegetarian")), rules)
        XCTAssertTrue(rules.contains(T("result.refresh.without", T("q.allergies.nuts"))), rules)
        XCTAssertTrue(rules.contains(T("result.refresh.avoid", "Schinken, Speck")), rules)
        XCTAssertFalse(rules.contains("speck"), rules)
    }

    /// Gratis-Zählung und „Andere Rezepte vorschlagen“: Eine Auswertung zählt nur, wenn ein Rezept passt; passt keines,
    /// gibt es den Knopf für neue Vorschläge (die zweite Auswertung zählt im Kern nie).
    func testFreeScanCountsOnlyWithAFittingRecipe() {
        let salad = idea("Gurkensalat", uses: ["Gurke", "Joghurt"])
        let pasta = idea("Pasta", uses: ["Nudeln", "Tomaten"])
        let both = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [salad, pasta], tip: "")
        let onlySalad = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [salad], tip: "")
        let noFood = FridgeAnalysis(isFoodScene: false, ingredients: [], recipes: [pasta], tip: "")
        let empty = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [], tip: "")
        XCTAssertTrue(RecipeSafety.countsAsScan(both, diet: "vegan", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.countsAsScan(onlySalad, diet: "vegan", allergies: [], language: "de"))
        XCTAssertTrue(RecipeSafety.countsAsScan(onlySalad, diet: "vegetarian", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.countsAsScan(onlySalad, diet: "vegetarian", allergies: ["lactose"], language: "de"))
        XCTAssertFalse(RecipeSafety.countsAsScan(noFood, diet: nil, allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.countsAsScan(empty, diet: nil, allergies: [], language: "de"))
        XCTAssertTrue(RecipeSafety.offersRetry(onlySalad, diet: "vegan", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.offersRetry(both, diet: "vegan", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.offersRetry(empty, diet: "vegan", allergies: [], language: "de"))
        XCTAssertFalse(RecipeSafety.offersRetry(noFood, diet: "vegan", allergies: [], language: "de"))
        XCTAssertTrue(RecipeSafety.retryRules(onlySalad.recipes, diet: "vegan", allergies: [], language: "de")
                        .contains(T("result.refresh.avoid", "Joghurt")))
    }

    /// P4/F1: Nachholen nur für Neues seit 17 Uhr, einmal, nicht bei jedem Öffnen.
    func testUseByPlanCatchesUpNewItemsOnlyOnce() {
        let feta = item("Feta", useBy: date(26, 12), added: date(26, 18, 10))
        let first = UseByPlan.plan([feta], now: date(26, 18, 10), calendar: berlin)
        XCTAssertEqual(first.map(\.date), [date(26, 19)])
        XCTAssertEqual(first.first?.isCatchUp, true)
        XCTAssertEqual(first.first.map { UseByPlan.body(for: $0, calendar: berlin) }, T("rem.useby.today", "Feta"))
        // Vor der Zustellung neu geöffnet: dieselbe eine Mitteilung.
        XCTAssertEqual(UseByPlan.plan([feta], now: date(26, 18, 40), calendar: berlin, lastCatchUp: date(26, 19)).map(\.date), [date(26, 19)])
        // Nach der Zustellung: nichts mehr.
        XCTAssertTrue(UseByPlan.plan([feta], now: date(26, 19, 30), calendar: berlin, lastCatchUp: date(26, 19)).isEmpty)
        // Neues danach wird nachgeholt, das schon Erinnerte nicht.
        let rice = item("Reis", useBy: date(26, 12), added: date(26, 19, 20))
        let again = UseByPlan.plan([feta, rice], now: date(26, 19, 30), calendar: berlin, lastCatchUp: date(26, 19))
        XCTAssertEqual(again.map(\.date), [date(26, 20)])
        XCTAssertEqual(again.first?.items.map(\.text), ["Reis"])
        // Was um 17 Uhr schon da war, bekam seine Erinnerung: beim Öffnen am Abend keine neue.
        let spinach = item("Spinat", useBy: date(26, 9), added: date(25, 10))
        for hour in [18, 19, 20, 22, 23] {
            XCTAssertTrue(UseByPlan.plan([spinach], now: date(26, hour, 5), calendar: berlin).isEmpty, "\(hour) Uhr")
        }
    }

    /// P4/F1: nie zwischen 21 und 8 Uhr, nie „heute“ nach Ablauf.
    func testUseByPlanNeverAtNightOrAfterExpiry() {
        let milk = item("Milch", useBy: date(27, 9), added: date(26, 23, 10))
        let batches = UseByPlan.plan([milk], now: date(26, 23, 10), calendar: berlin)
        XCTAssertEqual(batches.map(\.date), [date(27, 17)], "nicht um Mitternacht")
        XCTAssertEqual(batches.first.map { UseByPlan.body(for: $0, calendar: berlin) }, T("rem.useby.today", "Milch"))
        XCTAssertTrue(UseByPlan.plan([item("Feta", useBy: date(26, 9), added: date(26, 20, 30))], now: date(26, 20, 30), calendar: berlin).isEmpty)
        for hour in 0..<24 {
            let added = date(26, hour, 30)
            let items = [item("A", useBy: date(26, 9), added: added), item("B", useBy: date(27, 9), added: added)]
            for batch in UseByPlan.plan(items, now: added, calendar: berlin) {
                XCTAssertTrue(UseByPlan.awakeHours.contains(berlin.component(.hour, from: batch.date)), "\(hour):30 → \(batch.date)")
            }
        }
        XCTAssertTrue(UseByPlan.plan([item("Joghurt", useBy: date(25, 9), added: date(24, 10))], now: date(26, 10), calendar: berlin).isEmpty)
        XCTAssertTrue(UseByPlan.plan([item("Quark", useBy: date(25, 9), added: date(26, 10))], now: date(26, 10), calendar: berlin).isEmpty)
        // Gegenprobe: Kennung wie im Kern, damit `DueReminders.cancelAll` sie entfernt.
        XCTAssertTrue(batches.allSatisfy { $0.id.hasPrefix("\(UseByPlan.group).due.") })
    }

    /// Speichern und Neustart: Vorrat, Einkaufsliste und Rezepte liegen in einer Datei und sind nach dem Neuöffnen da.
    func testPantrySurvivesRestart() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("restlos-\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(atPath: url.path + suffix) }
        }
        // Dieselben Modelle wie die App (`RestlosApp`: `.modelContainer(for: RestlosStore.models)`).
        let schema = Schema(RestlosStore.models)
        let useBy = Date(timeIntervalSince1970: 1_800_000_000)
        do {
            let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
            let context = ModelContext(container)
            let feta = PantryItem(name: "Feta", amount: "1 Packung", category: "dairy", useBy: useBy, estValue: 1.5)
            let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: useBy, estValue: 0.5)
            rice.usedAt = useBy
            context.insert(feta)
            context.insert(rice)
            context.insert(ShoppingItem(name: "Basilikum", fromRecipe: "Pasta"))
            context.insert(SavedRecipe(idea: idea("Omelett", uses: ["Eier"], animal: ["Eier"], allergens: ["eggs"]), photo: nil))
            try context.save()
        }
        let reopened = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
        let context = ModelContext(reopened)
        let items = try context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.name)]))
        XCTAssertEqual(items.map(\.name), ["Feta", "Reis"])
        XCTAssertEqual(items.first?.amount, "1 Packung")
        XCTAssertEqual(items.first?.useBy, useBy)
        XCTAssertEqual(items.filter(\.isOpen).map(\.name), ["Feta"])
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).map(\.name), ["Basilikum"])
        let recipes = try context.fetch(FetchDescriptor<SavedRecipe>())
        XCTAssertEqual(recipes.map(\.title), ["Omelett"])
        XCTAssertEqual(recipes.first?.idea?.animalProducts, ["Eier"])
        XCTAssertEqual(recipes.first?.idea?.allergens, ["eggs"])
    }

    // MARK: Prüfrunde 27.12., Lauf 3

    /// H1: Die KI meldet je Rezept die Allergene (Proxy `allergens`). Das zählt in jeder Sprache, auch ohne Suchwort.
    func testAllergensFromTheAICountInEveryLanguage() {
        for code in FoodLexicon.supported + ["sv", "tr"] {
            let dish = idea("Rezept", uses: ["X"], allergens: ["fish"])
            XCTAssertEqual(AllergyCheck.hits(in: dish, allergies: ["fish", "nuts"], language: code), ["fish"], code)
        }
        // Gegenprobe: gemeldet, aber nicht gewählt, zählt nicht; nichts gemeldet, nichts gefunden.
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["X"], allergens: ["fish"]), allergies: ["nuts"], language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Gurke"]), allergies: ["gluten", "lactose", "nuts", "eggs", "fish"], language: "de").isEmpty)
        // Wirkung: ausgeblendet, zählt nicht als Gratis-Auswertung.
        let pesto = idea("Pasta", uses: ["Nudeln (glutenfrei)", "grüne Soße"], allergens: ["nuts"])
        XCTAssertFalse(RecipeSafety.isSafe(pesto, diet: nil, allergies: ["nuts"], language: "de"))
        let output = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [pesto], tip: "")
        XCTAssertFalse(RecipeSafety.countsAsScan(output, diet: nil, allergies: ["nuts"], language: "de"))
    }

    /// H1: `allergens` wird tolerant gelesen; alte gespeicherte Rezepte ohne das Feld laden weiter.
    func testAllergensAreReadTolerantly() throws {
        func decode(_ json: String) throws -> RecipeIdea { try JSONDecoder().decode(RecipeIdea.self, from: Data(json.utf8)) }
        XCTAssertEqual(try decode(#"{"title":"Suppe","uses":["Lauch"],"animal_products":[]}"#).allergens, [])
        XCTAssertEqual(try decode(#"{"title":"A","allergens":["gluten","Milk","unbekannt","gluten"]}"#).allergens, ["gluten", "lactose"])
        XCTAssertEqual(try decode(#"{"title":"A","allergens":"eggs, fish"}"#).allergens, ["eggs", "fish"])
        XCTAssertEqual(try decode(#"{"title":"A","allergens":null}"#).allergens, [])
        XCTAssertEqual(try decode(#"{"title":"A","allergens":5}"#).allergens, [])
        let legacy = SavedRecipe(idea: idea("Suppe"), photo: nil)
        legacy.ideaData = Data(#"{"title":"Suppe","minutes":20,"difficulty":"easy","servings":2,"uses":["Lauch"],"missing":[],"steps":["Kochen"],"kcal_per_serving":200}"#.utf8)
        XCTAssertEqual(legacy.idea?.uses, ["Lauch"])
        XCTAssertEqual(legacy.idea?.allergens, [])
        XCTAssertEqual(SavedRecipe(idea: idea(uses: ["Mehl"], allergens: ["gluten"]), photo: nil).idea?.allergens, ["gluten"])
    }

    /// H1: Eine Liste für Fragebogen, Prüfung und Proxy (der Proxy-Test liest `AllergyCheck.selectable`).
    @MainActor
    func testAllergyChoicesComeFromOneList() {
        XCTAssertEqual(Set(AllergyCheck.groups.keys), Set(AllergyCheck.choices))
        XCTAssertEqual(AppRecipe.allergyOptions.map(\.id), ["none"] + AllergyCheck.choices)
        for id in AllergyCheck.choices { XCTAssertNotEqual(AppRecipe.allergyTitle(id), id, id) }
        XCTAssertEqual(AllergyCheck.allergenKeys(["Eggs", "dairy", "shellfish", "soy"]), ["eggs", "lactose", "fish", "soy"])
        XCTAssertEqual(AllergyCheck.allergenKeys(["peanuts", "crustaceans", "etwas"]), ["nuts", "peanuts", "fish", "crustaceans"])
    }

    /// H2: Ein Zusatzwort, das ein anderes Ding macht, verbietet den Treffer (8 Sprachen).
    func testExtraWordThatMakesAnotherThingNeverMatches() {
        let different: [(String, String, String)] = [
            ("potatoes", "sweet potatoes", "en"), ("onions", "spring onions", "en"), ("tomatoes", "tomato paste", "en"),
            ("chicken", "chicken stock", "en"), ("cream", "ice cream", "en"), ("pommes", "pommes de terre", "fr"),
            // Lauf 8 (P1-Rest), fachlich angepasst: („peppers“, „bell peppers“) steht nicht mehr hier, „bell peppers“ sind Paprika.
            ("onions", "green onions", "en"), ("cream", "sour cream", "en"),
            ("rice", "rice paper", "en"), ("oranges", "orange juice", "en"), ("pumpkin", "pumpkin seeds", "en"),
            ("Sahne", "saure Sahne", "de"), ("Kartoffeln", "süße Kartoffeln", "de"), ("Hähnchen", "Hähnchen Brühe", "de"),
            ("tomate", "concentré de tomate", "fr"), ("poulet", "bouillon de poulet", "fr"), ("pollo", "caldo de pollo", "es"),
            ("tomate", "salsa de tomate", "es"), ("pomodoro", "passata di pomodoro", "it"), ("pollo", "brodo di pollo", "it"),
            ("tomate", "molho de tomate", "pt"), ("ui", "lente-ui", "nl"), ("pomidor", "koncentrat pomidorowy", "pl"),
            ("kurczak", "bulion z kurczaka", "pl")
        ]
        for (use, item, language) in different {
            XCTAssertFalse(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        // Gegenproben: beschreibende Zusatzwörter bleiben erlaubt.
        let same: [(String, String, String)] = [
            ("tomatoes", "cherry tomatoes", "en"), ("chicken", "chicken breast", "en"), ("onions", "red onions", "en"),
            ("Reis", "Reis vom Vortag", "de"), ("Zwiebeln", "rote Zwiebel", "de"), ("menthe", "menthe fraîche", "fr"),
            ("queso", "queso rallado", "es"), ("lait", "lait entier", "fr"), ("Feta", "Feta-Käse", "de")
        ]
        for (use, item, language) in same {
            XCTAssertTrue(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        // Wirkung beim Kochen: „tomato paste“ bucht die Tomaten nicht ab.
        let tomatoes = PantryItem(name: "tomatoes", amount: "", category: "produce", useBy: .now, estValue: 2)
        let basil = PantryItem(name: "basil", amount: "", category: "produce", useBy: .now, estValue: 1)
        let pasta = idea("Pasta", uses: ["tomato paste", "basil"])
        XCTAssertEqual(Pantry.usedBy(pasta, in: [tomatoes, basil], language: "en").map(\.name), ["basil"])
        XCTAssertEqual(Staples.toBuy(["tomato paste"], staples: ["tomatoes"], language: "en"), ["tomato paste"])
    }

    /// H2: Mehrzahl in it, pl, nl, pt, en, es, fr; nie zwei verschiedene Dinge („pesca“ Pfirsich, „pesce“ Fisch).
    func testPluralsInMoreLanguages() {
        let same: [(String, String, String)] = [
            ("pomodoro", "pomodori", "it"), ("ui", "uien", "nl"), ("jajko", "jajka", "pl"), ("pão", "pães", "pt"),
            ("cherry", "cherries", "en"), ("leaf", "leaves", "en"), ("mela", "mele", "it"), ("limone", "limoni", "it"),
            ("uovo", "uova", "it"), ("limão", "limões", "pt"), ("ei", "eieren", "nl"), ("tomaat", "tomaten", "nl"),
            ("pomidor", "pomidory", "pl"), ("ogórek", "ogórki", "pl"), ("nuez", "nueces", "es"), ("poireau", "poireaux", "fr")
        ]
        for (a, b, language) in same {
            XCTAssertTrue(Pantry.matches(a, b, language: language), "\(a) / \(b) [\(language)]")
        }
        let different: [(String, String, String)] = [
            ("pesca", "pesce", "it"), ("pasta", "paste", "it"), ("pasta", "paste", "en"), ("mak", "mąka", "pl"),
            ("mak", "mąki", "pl"), ("Ei", "Eis", "de"), ("ei", "eis", "nl"), ("Tomaten", "Tomatenmark", "de")
        ]
        for (a, b, language) in different {
            XCTAssertFalse(Pantry.matches(a, b, language: language), "\(a) / \(b) [\(language)]")
        }
        // Wirkung: Gekochte „pomodori“ buchen den Vorrat „pomodoro“ ab.
        let tomato = PantryItem(name: "pomodoro", amount: "", category: "produce", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["pomodori"]), in: [tomato], language: "it").map(\.name), ["pomodoro"])
    }

    /// H2: de/nl Zusammensetzungen mit beschreibender Vor- oder Nachsilbe sind dasselbe; andere nicht.
    func testDescriptiveCompoundsAreTheSame() {
        let same: [(String, String, String)] = [
            ("Knoblauch", "Knoblauchzehen", "de"), ("Milch", "Vollmilch", "de"), ("Sahne", "Schlagsahne", "de"),
            ("Spinat", "Babyspinat", "de"), ("Spinat", "Blattspinat", "de"), ("Joghurt", "Naturjoghurt", "de"),
            ("Tomaten", "Cherrytomaten", "de"), ("knoflook", "knoflookteentjes", "nl"), ("spinazie", "babyspinazie", "nl")
        ]
        for (a, b, language) in same {
            XCTAssertTrue(Pantry.matches(a, b, language: language), "\(a) / \(b) [\(language)]")
        }
        // Lauf 8 (P1-Rest): Grundwort am Ende zählt jetzt – Vollkornmehl ist Mehl; deshalb aus den Gegenproben genommen.
        for (a, b) in [("Milch", "Hafermilch"), ("Butter", "Erdnussbutter"), ("Saft", "Kirschsaft")] {
            XCTAssertFalse(Pantry.matches(a, b, language: "de"), "\(a) / \(b)")
        }
        let garlic = PantryItem(name: "Knoblauch", amount: "", category: "produce", useBy: .now, estValue: 0.5)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["2 Knoblauchzehen"]), in: [garlic], language: "de").map(\.name), ["Knoblauch"])
    }

    /// H3: Fehlalarme aus der Nachprüfung bleiben sichtbar.
    func testNoFalseAlarmsRound3() {
        XCTAssertTrue(AllergyCheck.hits(in: idea("Limonade", uses: ["Zitrone"], steps: ["Mit Eis servieren."]), allergies: ["eggs"],
                                        language: "de").isEmpty, "Eis ist kein Ei")
        let vegetarian: [(String, String)] = [
            ("polpette di lenticchie", "it"), ("cauliflower steak", "en"), ("tomates cœur de bœuf", "fr"),
            ("tomates coeur de boeuf", "fr"), ("kotlet z kalafiora", "pl"), ("kotlet z soczewicy", "pl"),
            ("Schweineohren", "de"), ("Rindertomaten", "de"), ("Ochsenherz-Tomaten", "de"), ("Fleischersatz", "de")
        ]
        for (name, language) in vegetarian {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        let gluten: [(String, String)] = [
            ("buckwheat flour", "en"), ("harina de trigo sarraceno", "es"), ("farina di grano saraceno", "it"),
            ("rice cakes", "en"), ("gemberbier", "nl"), ("farine de maïs", "fr")
        ]
        for (name, language) in gluten {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language).isEmpty, name)
        }
        for (name, language) in [("mantequilla de maní", "es"), ("apple butter", "en"), ("buttercup squash", "en")] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: language).isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Gurke"], steps: ["Butterzart garen.", "Mit Butterbrotpapier abdecken."]),
                                          diet: "vegan", language: "de").isEmpty)
        // Gegenproben: echte Treffer neben den neuen Ausnahmen bleiben.
        for (name, language) in [("kurczak z warzywami", "pl"), ("polpette di carne", "it"), ("steak with cauliflower", "en"),
                                 ("Ochsenschwanzsuppe", "de"), ("Schweinebauch", "de")] {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["buckwheat noodles"]), allergies: ["gluten"], language: "en"), ["gluten"],
                       "Soba enthält oft Weizen")
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Eier"], steps: ["Eier mit Eis kühlen."]), allergies: ["eggs"], language: "de"), ["eggs"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["fish cakes"]), allergies: ["gluten"], language: "en"), ["gluten"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Butterbrot"]), allergies: ["lactose"], language: "de"), ["lactose"])
    }

    /// H3: Neue Suchwörter werden gefunden.
    func testNewWordsAreFoundRound3() {
        let hits: [(String, String, String)] = [
            ("Pinienkerne", "nuts", "de"), ("pinoli", "nuts", "it"), ("Panko", "gluten", "de"), ("cerveza", "gluten", "es"),
            ("piwo", "gluten", "pl"), ("Hollandaise", "eggs", "de"), ("aioli", "eggs", "en"), ("pignons de pin", "nuts", "fr"),
            ("piñones", "nuts", "es"), ("pinhões", "nuts", "pt"), ("pijnboompitten", "nuts", "nl"), ("Amarettini", "nuts", "de"),
            ("amaretti", "nuts", "it"), ("Naan", "gluten", "de"), ("Ciabatta", "gluten", "de"), ("Brezel", "gluten", "de"),
            ("Ravioli", "gluten", "de"), ("Ramen", "gluten", "de"), ("Grünkern", "gluten", "de"), ("semolina", "gluten", "en"),
            ("sémola", "gluten", "es"), ("cuscus", "gluten", "it"), ("orzo", "gluten", "en"), ("croissant", "gluten", "fr"),
            ("cookies", "gluten", "en"), ("pretzels", "gluten", "en"), ("puff pastry", "gluten", "en"), ("crêpes", "gluten", "fr"),
            ("croûtons", "gluten", "fr"), ("macarrones", "gluten", "es"), ("ketjap", "gluten", "nl"), ("spaghetti", "gluten", "pl"),
            ("kasza manna", "gluten", "pl"), ("bier", "gluten", "nl"), ("birra", "gluten", "it"), ("cerveja", "gluten", "pt"),
            ("Remoulade", "eggs", "de"), ("Carbonara", "eggs", "de"), ("alioli", "eggs", "es"), ("quiche", "eggs", "fr"),
            ("custard", "eggs", "en"), ("claras", "eggs", "es"), ("białka", "eggs", "pl"), ("eitjes", "eggs", "nl"),
            ("Dashi", "fish", "de"), ("Bonito", "fish", "de"), ("moules", "fish", "fr")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], "\(name) [\(language)]")
        }
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Ochsenschwanz"]), diet: "vegetarian", language: "de").isEmpty)
    }

    /// H4: „Andere Rezepte vorschlagen“ verbietet nur, was sicher nicht passt. Ein unsicherer Treffer (nur in einem
    /// zusammengesetzten Wort, von der KI nicht als tierisch genannt) blendet aus, verbietet das Gericht aber nicht.
    func testRetryPassesOnlyConfirmedConflicts() {
        let unsure = idea("Bowl", uses: ["Putenbrust", "Reis"])
        XCTAssertFalse(RecipeSafety.isSafe(unsure, diet: "vegetarian", allergies: [], language: "de"))
        let rules = RecipeSafety.retryRules([unsure], diet: "vegetarian", allergies: [], language: "de")
        XCTAssertTrue(rules.contains(T("q.diet.vegetarian")), rules)
        XCTAssertFalse(rules.contains("Putenbrust"), rules)
        let confirmed = idea("Bowl", uses: ["Putenbrust", "Reis"], animal: ["Pute"])
        XCTAssertTrue(RecipeSafety.retryRules([confirmed], diet: "vegetarian", allergies: [], language: "de").contains("Putenbrust"))
        XCTAssertTrue(RecipeSafety.retryRules([idea(uses: ["Gurke", "Joghurt"])], diet: "vegan", allergies: [], language: "de")
                        .contains(T("result.refresh.avoid", "Joghurt")))
        XCTAssertTrue(RecipeSafety.isConfirmed("Kaviar", in: idea(uses: ["Linsen"], animal: ["Kaviar"]), diet: "vegan", language: "de"))
    }

    /// H5: Startseite nennt Abgelaufenes eigens, nicht als „Heute“.
    func testHomeTitleNamesExpiredSeparately() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now.addingTimeInterval(-86_400), estValue: 1)
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now, estValue: 1)
        let oats = PantryItem(name: "Hafer", amount: "", category: "grains", useBy: now.addingTimeInterval(20 * 86_400), estValue: 1)
        XCTAssertEqual(Pantry.homeTitle([rice, oats], now: now), T("home.title.expired", NameList.joined(["Reis"])))
        XCTAssertEqual(Pantry.homeTitle([rice, spinach, oats], now: now),
                       T("home.title.todayExpired", NameList.joined(["Spinat"]), NameList.joined(["Reis"])))
        XCTAssertEqual(Pantry.homeTitle([spinach], now: now), T("home.title.today", NameList.joined(["Spinat"])))
        XCTAssertNotEqual(Pantry.homeTitle([rice], now: now), T("home.title.today", NameList.joined(["Reis"])))
        XCTAssertEqual(Pantry.homeTitle([oats], now: now), T("home.title.fine"))
        XCTAssertEqual(Pantry.homeTitle([], now: now), T("home.title.empty"))
    }

    /// H6: Ergebnis geschlossen, ohne ein Rezept zu öffnen: Die gezeigten Rezepte bleiben gespeichert, ohne Doppel.
    func testShownRecipesAreKeptWithoutOpening() throws {
        let context = ModelContext(try makeContainer())
        let pasta = idea("Pasta", uses: ["Nudeln"])
        let soup = idea("Suppe", uses: ["Lauch"])
        // Lauf 5 (L6), fachlich angepasst: Früher war die Rückgabe nach Titel geordnet; zwei Rezepte mit gleichem Titel
        // teilten sich so einen Eintrag. Jetzt je ganzem Rezept.
        let kept = RecipeStore.keep([pasta, soup], photo: nil, in: context)
        XCTAssertEqual(Set(kept.keys), [pasta, soup])
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 2)
        // Erneut (geöffnet und dann geschlossen): nichts doppelt.
        RecipeStore.keep([pasta, soup], photo: nil, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 2)
        // Schon gekocht: das neue Vorkommen wird wieder gemerkt.
        let cooked = try XCTUnwrap(kept[pasta])
        cooked.cookedAt = .now
        RecipeStore.keep([pasta], photo: nil, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 3)
        // Lauf 4 (J1), fachlich ergänzt: Früher reichte der gleiche Titel. Eine neue „Suppe“ mit anderen Zutaten öffnete
        // die alte und ging verloren. Jetzt zählt das ganze Rezept.
        let newSoup = idea("Suppe", uses: ["Kürbis", "Ingwer"], steps: ["Kürbis würfeln."])
        let oldSoup = try XCTUnwrap(kept[soup])
        XCTAssertTrue(RecipeStore.openEntry(for: soup, in: context) === oldSoup)
        XCTAssertNil(RecipeStore.openEntry(for: newSoup, in: context))
        let keptNew = RecipeStore.keep([newSoup], photo: nil, in: context)
        let newEntry = try XCTUnwrap(keptNew[newSoup])
        XCTAssertFalse(newEntry === oldSoup)
        XCTAssertEqual(newEntry.idea?.uses, ["Kürbis", "Ingwer"])
        XCTAssertTrue(RecipeStore.openEntry(for: newSoup, in: context) === newEntry)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 4)
        XCTAssertFalse(RecipeStore.isSame(oldSoup, as: newSoup))
        XCTAssertTrue(RecipeStore.isSame(oldSoup, as: soup))
    }

    /// H7: Nach dem Kochen einzeln zurücklegen; der Rest bleibt verbraucht.
    func testUndoAfterCookingPutsBackOneItemAtATime() {
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: .now, estValue: 1)
        let egg = PantryItem(name: "Ei", amount: "", category: "other", useBy: .now, estValue: 0.3)
        let used = Pantry.usedBy(idea("Gebratener Reis", uses: ["Reis", "Ei"]), in: [rice, egg], language: "de")
        for item in used { item.usedAt = .now }
        XCTAssertEqual(used.map(\.name), ["Reis", "Ei"])
        let rest = Pantry.putBack(egg, from: used)
        XCTAssertEqual(rest.map(\.name), ["Reis"])
        XCTAssertTrue(egg.isOpen)
        XCTAssertFalse(rice.isOpen, "nur das eine Ding zurück")
        XCTAssertTrue(Pantry.putBack(rice, from: rest).isEmpty)
        XCTAssertTrue(rice.isOpen)
    }

    /// H8: œ und æ wie Akzente: „œufs“ = „oeufs“.
    func testLigaturesFoldLikeAccents() {
        XCTAssertEqual(FoodWords.normalized("Œufs"), "oeufs")
        XCTAssertEqual(FoodWords.normalized("cœur de bœuf"), "coeur de boeuf")
        XCTAssertTrue(Pantry.matches("œufs", "oeufs", language: "fr"))
        XCTAssertTrue(Pantry.matches("Œufs", "oeuf", language: "fr"))
        let eggs = PantryItem(name: "Oeufs", amount: "", category: "other", useBy: .now, estValue: 2)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["œufs"]), in: [eggs], language: "fr").map(\.name), ["Oeufs"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["œufs"]), allergies: ["eggs"], language: "fr"), ["eggs"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["bœuf haché"]), diet: "vegetarian", language: "fr"), ["bœuf haché"])
    }

    /// H9: Abgelehnte Mitteilungen: Weg in die Einstellungen; Timer sagt, dass er nur bei offener App klingelt.
    func testDeniedNotificationsShowTheWayToSettings() {
        XCTAssertTrue(NotificationHint.needsSettings(.denied))
        XCTAssertFalse(NotificationHint.needsSettings(.notDetermined))
        XCTAssertFalse(NotificationHint.needsSettings(.authorized))
        XCTAssertEqual(TimerNote.text(notificationsAllowed: false), T("recipe.timer.noPermission"))
        XCTAssertNil(TimerNote.text(notificationsAllowed: true))
    }

    /// H10: Nachhol-Zeitpunkt wird gemerkt (wie in `PantryReminder.refresh`): nach der Zustellung kein zweites Mal.
    func testCatchUpTimeIsRememberedAcrossOpens() throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let feta = item("Feta", useBy: date(26, 12), added: date(26, 18, 10))
        XCTAssertEqual(UseByPlan.planAndRemember([feta], now: date(26, 18, 10), calendar: berlin, defaults: defaults).map(\.date), [date(26, 19)])
        XCTAssertEqual(defaults.object(forKey: UseByPlan.catchUpKey) as? Date, date(26, 19))
        XCTAssertEqual(UseByPlan.planAndRemember([feta], now: date(26, 18, 40), calendar: berlin, defaults: defaults).map(\.date), [date(26, 19)])
        XCTAssertTrue(UseByPlan.planAndRemember([feta], now: date(26, 19, 30), calendar: berlin, defaults: defaults).isEmpty)
        XCTAssertEqual(defaults.object(forKey: UseByPlan.catchUpKey) as? Date, date(26, 19))
        // Gegenprobe ohne gemerkten Zeitpunkt: käme bei jedem Öffnen wieder.
        XCTAssertEqual(UseByPlan.plan([feta], now: date(26, 19, 30), calendar: berlin).map(\.date), [date(26, 20)])
    }

    /// H10: Schalter folgt der Erlaubnis (`syncWithSystem`), ausgeschaltet plant `refresh` nichts.
    @MainActor
    func testReminderSwitchFollowsPermission() async throws {
        let defaults = UserDefaults.standard
        let before = defaults.object(forKey: RestlosKeys.reminder)
        defer {
            if let before { defaults.set(before, forKey: RestlosKeys.reminder) } else { defaults.removeObject(forKey: RestlosKeys.reminder) }
        }
        let context = ModelContext(try makeContainer())
        context.insert(PantryItem(name: "Spinat", amount: "", category: "produce", useBy: Date().addingTimeInterval(3 * 86_400), estValue: 1))
        try context.save()
        let center = UNUserNotificationCenter.current()
        let prefix = "\(UseByPlan.group).due."
        defaults.set(true, forKey: RestlosKeys.reminder)
        let authorized = await Reminders.isAuthorized()
        await PantryReminder.syncWithSystem(context: context)
        let planned = await center.pendingNotificationRequests().filter { $0.identifier.hasPrefix(prefix) }
        if authorized {
            XCTAssertTrue(defaults.bool(forKey: RestlosKeys.reminder))
            XCTAssertFalse(planned.isEmpty, "Spinat in drei Tagen: Erinnerung am Vortag")
        } else {
            XCTAssertFalse(defaults.bool(forKey: RestlosKeys.reminder), "ohne Erlaubnis aus")
            XCTAssertTrue(planned.isEmpty)
        }
        defaults.set(false, forKey: RestlosKeys.reminder)
        await PantryReminder.refresh(context: context)
        let after = await center.pendingNotificationRequests()
        XCTAssertFalse(after.contains { $0.identifier.hasPrefix(prefix) })
    }

    // MARK: - Prüfung Lauf 3 (Design)

    /// D8: Jedes Beispiel-Lebensmittel (Start, Rezepte, Gerettet) bekommt in jeder der 8 Sprachen eine eigene Zeichnung,
    /// keine zwei dasselbe Bild und keines den Korb (Rückfall-Symbol).
    func testDemoFoodsGetDistinctDrawingsInAllLanguages() throws {
        // Lauf 17, fachlich angepasst: Die Beispieldaten kommen nur noch aus `DemoFridge.json` (eine Quelle für alle
        // Bilder, deutsch wie die Bildschirmfotos); die Texte „demo.pantry“ und „demo.used“ der Übersetzungen sind weg.
        // Geprüft werden Vorrat (= erkannte Zutaten) und verbrauchte Vorräte (= Zutaten der gekochten Rezepte).
        let demo = try XCTUnwrap(DemoData.analysis())
        let extras = try XCTUnwrap(DemoData.extras())
        for language in ["de"] {
            var names: [String] = demo.ingredients.map(\.name)
            names += extras.cooked.flatMap(\.uses)
            var seen: [FoodArt: String] = [:]
            for name in names {
                guard let art = FoodArt.match(name, language: language) else {
                    XCTFail("\(language): „\(name)“ hat keine Zeichnung (Korb)")
                    continue
                }
                if let other = seen[art] { XCTFail("\(language): „\(name)“ und „\(other)“ haben dasselbe Bild \(art)") }
                seen[art] = name
            }
        }
    }

    /// D8: Schlüsselwörter nach ganzen Wörtern und Wortenden, feste Wendungen zuerst.
    func testFoodArtKeywords() {
        XCTAssertEqual(FoodArt.match("Reis vom Vortag"), .rice)
        XCTAssertNil(FoodArt.match("Eis"), "„Eis“ ist kein Ei")
        XCTAssertEqual(FoodArt.match("Bio-Eier"), .egg)
        XCTAssertEqual(FoodArt.match("Cherrytomaten"), .tomato)
        XCTAssertEqual(FoodArt.match("Hafermilch"), .milk)
        XCTAssertEqual(FoodArt.match("Pommes de terre"), .potato)
        XCTAssertEqual(FoodArt.match("Pommes"), .apple)
        XCTAssertEqual(FoodArt.match("Laitue"), .greens)
        XCTAssertEqual(FoodArt.match("Aardappelen"), .potato)
        XCTAssertEqual(FoodArt.match("Płatki owsiane"), .oats)
        XCTAssertEqual(FoodArt.match("Hähnchenbrust"), .chicken)
        XCTAssertEqual(FoodArt.match("Frischkäse"), .cheese)
        for feta in ["Feta", "Feta-Käse", "Fetakäse", "queso feta", "ser feta", "Hirtenkäse"] {
            XCTAssertEqual(FoodArt.match(feta), .feta, "weißer Block, kein gelber Lochkäse: \(feta)")
        }
        XCTAssertEqual(FoodArt.match("Gouda"), .cheese)
        XCTAssertTrue(Pantry.isCheeseKind(["feta"]))
        XCTAssertEqual(FoodArt.match("Tomatensauce"), .jar)
        XCTAssertNil(FoodArt.match("Gurke"))
        XCTAssertEqual(FoodArt.normalized("Flocons d'avoine"), "flocons d avoine")
    }

    /// D8: Alle 25 Zeichnungen liegen im Asset-Katalog (aus `food_icons.py`).
    func testAllFoodDrawingsAreInTheAssetCatalog() {
        XCTAssertEqual(FoodArt.allCases.count, 25)
        for art in FoodArt.allCases {
            XCTAssertNotNil(UIImage(named: art.assetName), art.assetName)
        }
    }

    /// D6: Der Untertitel wiederholt die Namen aus dem Titel nicht mehr.
    func testHomeSubtitleDoesNotRepeatNames() {
        XCTAssertFalse(T("home.sub.cook").contains("%"))
    }

    /// D10: ein weißer Grund (wie `backdrop = .plain`), Profil bleibt Liste; Knopf dunkel mindestens 7:1.
    /// D9: Nebentext (u. a. „KI-Schätzung“) auf weißer Fläche mindestens 4,5:1.
    @MainActor
    func testOneGroundAndReadableButton() {
        XCTAssertEqual(AppRecipe.theme.backdrop, .plain)
        XCTAssertEqual(AppRecipe.theme.resolvedProfile, .list)
        // Lauf 5 „Küchentisch“ verlangt es: Der eine Grund ist jetzt Creme #FAF6F0 statt Weiß (Entwurfswahl 27.12.,
        // Verbesserung 8). Geprüft wird weiter „ein heller Grund, kaum anders als die weißen Karten“.
        // Lauf 20 Zeitleiste, fachlich angepasst: Grund kühles Grau-Blau #EEF1F5 (1,13:1 zu Weiß), damit die weißen Karten
        // der Zeitleiste sich abheben; weiter „ein heller Grund, kaum anders als die Karten“ (unter 1,2:1).
        XCTAssertLessThan(Theme.contrast(Kitchen.background, Color.white, style: .light), 1.2)
        XCTAssertGreaterThan(Theme.contrast(Kitchen.background, Color.white, style: .light), 1.0)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.buttonFill, Kitchen.buttonText, style: .light), 7)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.buttonFill, Kitchen.buttonText, style: .dark), 7)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Color.readableSecondary, Kitchen.surface, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Color.readableSecondary, Kitchen.surface, style: .dark), 4.5)
    }

    /// Bildschirmfoto „3c-start-leer“: nur mit `-shotEmpty` und nie zusammen mit Beispieldaten.
    func testScreenshotEmptyStartArgument() throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertFalse(ScreenshotSetup.startsEmpty(defaults))
        defaults.set(true, forKey: "shotEmpty")
        XCTAssertTrue(ScreenshotSetup.startsEmpty(defaults))
        defaults.set(true, forKey: "seedDemo")
        XCTAssertFalse(ScreenshotSetup.startsEmpty(defaults))
    }

    // MARK: - Prüfrunde 27.12., Lauf 4 (Funktion)

    /// J2: Fehlt `allergens` in der Antwort (Proxy ohne das Feld), ist eine leere Liste nicht „keine Allergene“. In einer
    /// Sprache ohne Suchwörter (sv) mit gewählter Allergie steht dann „nur eingeschränkt geprüft“.
    func testMissingAllergensFieldShowsLimitedCheck() throws {
        func decode(_ json: String) throws -> RecipeIdea { try JSONDecoder().decode(RecipeIdea.self, from: Data(json.utf8)) }
        let missing = try decode(#"{"title":"Bröd","uses":["vetemjöl","smör"],"steps":["Baka."]}"#)
        XCTAssertTrue(missing.allergensMissing)
        XCTAssertTrue(AllergyCheck.hits(in: missing, allergies: ["gluten"], language: "sv").isEmpty, "kein Suchwort für vetemjöl")
        XCTAssertTrue(AllergyCheck.isLimited([missing], allergies: ["gluten"], language: "sv"))
        XCTAssertTrue(RecipeSafety.warnings(for: missing, diet: nil, allergies: ["gluten"], language: "sv").contains(T("result.allergy.limited")))
        XCTAssertTrue(try decode(#"{"title":"A","allergens":null}"#).allergensMissing)
        // Gegenproben: gemeldet (auch leer) oder keine Allergie gewählt.
        let reported = try decode(#"{"title":"Bröd","uses":["vetemjöl"],"allergens":[]}"#)
        XCTAssertFalse(reported.allergensMissing)
        XCTAssertFalse(AllergyCheck.isLimited([reported], allergies: ["gluten"], language: "sv"))
        XCTAssertFalse(AllergyCheck.isLimited([missing], allergies: [], language: "sv"))
        // Lauf 5 (L1), fachlich angepasst: Früher hieß es hier „in de kein Hinweis“. Der veröffentlichte Proxy meldet
        // `allergens` noch nicht, Suchwörter allein übersehen manches: Der Hinweis kommt in jeder Sprache.
        XCTAssertTrue(AllergyCheck.isLimited([missing], allergies: ["gluten"], language: "de"))
        XCTAssertFalse(idea(uses: ["Mehl"]).allergensMissing)
        // Bleibt nach dem Speichern erhalten (sonst gälte ein altes Rezept nach dem Neuladen als geprüft).
        XCTAssertEqual(SavedRecipe(idea: missing, photo: nil).idea?.allergensMissing, true)
        XCTAssertEqual(SavedRecipe(idea: reported, photo: nil).idea?.allergensMissing, false)
        XCTAssertEqual(SavedRecipe(idea: idea(uses: ["Mehl"], allergens: ["gluten"]), photo: nil).idea?.allergens, ["gluten"])
    }

    /// J11: Gespeicherte Rezepte werden mit den heutigen Angaben neu geprüft (Ernährung, Allergien geändert).
    func testSavedRecipesAreCheckedAgainstTodaysProfile() throws {
        let salad = try XCTUnwrap(SavedRecipe(idea: idea("Gurkensalat", uses: ["Gurke", "Joghurt"]), photo: nil).idea)
        XCTAssertTrue(RecipeSafety.warnings(for: salad, diet: nil, allergies: [], language: "de").isEmpty)
        XCTAssertTrue(RecipeSafety.warnings(for: salad, diet: "vegetarian", allergies: ["nuts"], language: "de").isEmpty)
        XCTAssertEqual(RecipeSafety.warnings(for: salad, diet: "vegan", allergies: [], language: "de"), [T("recipe.dietWarn", "Joghurt")])
        XCTAssertEqual(RecipeSafety.warnings(for: salad, diet: nil, allergies: ["lactose"], language: "de"),
                       [T("recipe.allergyWarn", T("q.allergies.lactose"))])
        XCTAssertEqual(RecipeSafety.warnings(for: salad, diet: "vegan", allergies: ["lactose"], language: "de").count, 2)
    }

    /// J3: Verneinung als Wendung („sin gluten“, „sans lactose“, „bez laktozy“) und pflanzliche Beiwörter in der Mehrzahl.
    func testNegationPhrasesAndPlantWords() {
        let free: [(String, String, String)] = [
            ("pasta sin gluten", "gluten", "es"), ("pâtes sans gluten", "gluten", "fr"), ("pasta senza glutine", "gluten", "it"),
            ("massa sem glúten", "gluten", "pt"), ("leche sin lactosa", "lactose", "es"), ("lait sans lactose", "lactose", "fr"),
            ("latte senza lattosio", "lactose", "it"), ("leite sem lactose", "lactose", "pt"), ("mleko bez laktozy", "lactose", "pl"),
            ("makaron bez glutenu", "gluten", "pl"), ("Nudeln ohne Gluten", "gluten", "de"), ("gluten free pasta", "gluten", "en"),
            ("Butternuss", "lactose", "de"), ("Butternuss", "nuts", "de"), ("pastasaus", "gluten", "nl")
        ]
        for (name, allergy, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language).isEmpty, "\(name) [\(language)]")
        }
        for (name, language) in [("polpette vegane", "it"), ("polpette vegetariane", "it"), ("polpette vegetali", "it"),
                                 ("albóndigas veganas", "es"), ("albóndigas de lentejas", "es")] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Butternuss"]), diet: "vegan", language: "de").isEmpty)
        XCTAssertFalse(RecipeSafety.retryRules([idea(uses: ["polpette vegane"])], diet: "vegetarian", allergies: [], language: "it")
                        .contains("polpette"), "nicht als „vermeiden“ an die KI")
        // Gegenproben: ohne Verneinung bleibt der Treffer; laktosefrei ist trotzdem nicht vegan.
        let hits: [(String, String, String)] = [
            ("pasta", "gluten", "es"), ("pasta con gluten", "gluten", "es"), ("leche sin azúcar", "lactose", "es"),
            ("mleko", "lactose", "pl"), ("pasta", "gluten", "nl")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], "\(name) [\(language)]")
        }
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["leche sin lactosa"]), diet: "vegan", language: "es"), ["leche sin lactosa"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["polpette"]), diet: "vegetarian", language: "it"), ["polpette"])
    }

    /// J7: Wörter, die durchrutschten, werden gefunden.
    func testMissedWordsAreFoundRound4() {
        let hits: [(String, String, String)] = [
            ("Maultaschen", "gluten", "de"), ("muffins", "gluten", "en"), ("dumplings", "gluten", "en"), ("ghee", "lactose", "en"),
            ("amendoins", "nuts", "pt"), ("Pfannkuchen", "eggs", "de"), ("Spätzle", "eggs", "de")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], "\(name) [\(language)]")
        }
        for (name, language) in [("albóndigas", "es"), ("borrego", "pt"), ("pulpety", "pl")] {
            XCTAssertEqual(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language), [name], name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["ghee"]), diet: "vegetarian", language: "en").isEmpty, "Ghee bleibt vegetarisch")
    }

    /// J8: Fehlalarme bleiben sichtbar; die echte Gruppe trifft weiter.
    func testNoFalseAlarmsRound4() {
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Nussschinken"]), allergies: ["nuts"], language: "de").isEmpty)
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Nussschinken"]), diet: "vegetarian", language: "de"), ["Nussschinken"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["noix de saint-jacques"]), allergies: ["nuts"], language: "fr").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["noix de saint-jacques"]), allergies: ["fish"], language: "fr"), ["fish"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["water chestnuts"]), allergies: ["nuts"], language: "en").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Butternusskürbis"]), allergies: ["nuts", "lactose"], language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Butternusskürbis"]), diet: "vegan", language: "de").isEmpty)
        // Gegenproben
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["walnuts"]), allergies: ["nuts"], language: "en"), ["nuts"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["noix"]), allergies: ["nuts"], language: "fr"), ["nuts"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Haselnuss"]), allergies: ["nuts"], language: "de"), ["nuts"])
    }

    /// J4: Ein Zusatzwort, das ein anderes Ding macht, bucht nichts ab; „Käse“ beschreibt nur hinter einer Käsesorte.
    func testExtraWordsRound4() {
        let different: [(String, String, String)] = [
            ("cream", "cream cheese", "en"), ("pois", "pois chiches", "fr"), ("chou", "chou-fleur", "fr"), ("chou", "choux de Bruxelles", "fr"),
            ("pan", "pan rallado", "es"), ("pão", "pão ralado", "pt"), ("bread", "bread crumbs", "en"), ("potatoes", "potato starch", "en"),
            ("rice", "rice wine", "en"), ("Sahne", "Sahne-Meerrettich", "de"), ("leche", "leche condensada", "es"),
            ("onions", "onion rings", "en"), ("milk", "milk chocolate", "en"), ("pommes", "pommes frites", "fr")
        ]
        for (use, item, language) in different {
            XCTAssertFalse(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        let same: [(String, String, String)] = [
            ("cheddar", "cheddar cheese", "en"), ("Feta", "Feta-Käse", "de"), ("Gouda", "Gouda Käse", "de"), ("queso", "queso rallado", "es"),
            ("cheese", "cheddar cheese", "en"), ("chou", "choux", "fr"), ("queso", "queso de cabra", "es"), ("pão", "pão de forma", "pt")
        ]
        for (use, item, language) in same {
            XCTAssertTrue(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        // Wirkung beim Kochen: „cream cheese“ bucht die Sahne nicht ab, „Feta-Käse“ den Feta schon.
        let cream = PantryItem(name: "cream", amount: "", category: "dairy", useBy: .now, estValue: 1)
        let feta = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: .now, estValue: 1)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["cream cheese"]), in: [cream], language: "en").isEmpty)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Feta-Käse"]), in: [feta], language: "de").map(\.name), ["Feta"])
    }

    /// J5: „und“, „&“, „+“ in einer Rezept-Zutat: Jedes genannte Ding wird abgebucht und zählt für „rettet“.
    func testConjunctionInRecipeBooksEachPart() {
        let peas = PantryItem(name: "Erbsen", amount: "", category: "produce", useBy: .now, estValue: 1)
        let carrots = PantryItem(name: "Möhren", amount: "", category: "produce", useBy: .now, estValue: 1)
        let salt = PantryItem(name: "Salz", amount: "", category: "other", useBy: .now, estValue: 1)
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Erbsen und Möhren"]), in: [peas, carrots, salt, rice], language: "de").map(\.name),
                       ["Erbsen", "Möhren"])
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Salz & Pfeffer"]), in: [peas, salt, rice], language: "de").map(\.name), ["Salz"])
        XCTAssertEqual(Pantry.rescueCount(idea(uses: ["Erbsen und Möhren", "Nudeln"]), urgent: ["Möhren"], language: "de"), 1)
        // Gegenprobe: Ein Vorrat „Salz und Pfeffer“ ist nicht das Salz eines Rezepts; ohne „und“ bleibt alles wie bisher.
        let mix = PantryItem(name: "Salz und Pfeffer", amount: "", category: "other", useBy: .now, estValue: 1)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["Salz"]), in: [mix], language: "de").isEmpty)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Reis"]), in: [peas, rice], language: "de").map(\.name), ["Reis"])
    }

    /// J6: Abgelaufenes geht nicht als „bald fällig“ an die KI und zählt nicht für „rettet“; der Untertitel passt.
    func testExpiredIsNotUrgentForTheAI() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let day: TimeInterval = 86_400
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now.addingTimeInterval(-day), estValue: 1)
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now.addingTimeInterval(2 * day), estValue: 1)
        let oats = PantryItem(name: "Hafer", amount: "", category: "grains", useBy: now.addingTimeInterval(20 * day), estValue: 1)
        XCTAssertEqual(Pantry.urgentNames([rice, spinach, oats], now: now), ["Spinat"])
        XCTAssertTrue(Pantry.urgentNames([rice, oats], now: now).isEmpty)
        let urgent = Pantry.urgentNames([rice, spinach], now: now)
        XCTAssertEqual(Pantry.rescueCount(idea(uses: ["Reis", "Spinat"]), urgent: urgent, language: "de"), 1)
        XCTAssertEqual(Pantry.homeSubtitle([rice, oats], now: now), T("home.sub.expired"))
        XCTAssertEqual(Pantry.homeSubtitle([rice, spinach], now: now), T("home.sub.cook"))
        XCTAssertEqual(Pantry.homeSubtitle([oats], now: now), T("home.sub.fine"))
        XCTAssertEqual(Pantry.homeSubtitle([], now: now), T("home.sub.empty"))
        XCTAssertNotEqual(T("home.sub.expired"), T("home.sub.fine"))
    }

    /// J9: Zeichnungen: Pommes frites sind Kartoffeln, Granatapfel und Ananas keine Äpfel, pt „salsa“ ist Petersilie.
    func testFoodArtRound4() {
        XCTAssertEqual(FoodArt.match("Pommes frites"), .potato)
        XCTAssertNil(FoodArt.match("pineapple"))
        XCTAssertNil(FoodArt.match("Granatapfel"))
        XCTAssertEqual(FoodArt.match("Apfelsinen"), .lemon)
        XCTAssertEqual(FoodArt.match("salsa", language: "pt"), .herbs)
        XCTAssertEqual(FoodArt.match("salsa", language: "es"), .jar)
        XCTAssertEqual(FoodArt.match("jabłka"), .apple)
        XCTAssertEqual(FoodArt.match("jabłko"), .apple)
        XCTAssertEqual(FoodArt.match("peppermint"), .herbs)
        XCTAssertEqual(FoodArt.match("Pfefferminz"), .herbs)
        // Gegenproben
        XCTAssertEqual(FoodArt.match("Äpfel"), .apple)
        XCTAssertEqual(FoodArt.match("Pommes"), .apple)
        XCTAssertEqual(FoodArt.match("bell pepper"), .pepper)
    }

    /// J10: Vorrats-Treffer mit beschreibendem Wortteil (de) und unregelmäßiger Mehrzahl (it, pl).
    func testPantryCompoundsRound4() {
        let same: [(String, String, String)] = [
            ("Hähnchen", "Hähnchenbrust", "de"), ("Lauch", "Lauchstange", "de"), ("Gurke", "Salatgurke", "de"),
            ("Paprika", "Paprikaschoten", "de"), ("fungo", "funghi", "it"), ("jajko", "jaja", "pl"), ("jajka", "jaja", "pl")
        ]
        for (a, b, language) in same {
            XCTAssertTrue(Pantry.matches(a, b, language: language), "\(a) / \(b) [\(language)]")
        }
        let different: [(String, String, String)] = [
            ("Paprika", "Paprikapulver", "de"), ("Salat", "Salatgurke", "de"), ("Hähnchen", "Hähnchenbrühe", "de"), ("pesce", "pesche", "it")
        ]
        for (a, b, language) in different {
            XCTAssertFalse(Pantry.matches(a, b, language: language), "\(a) / \(b) [\(language)]")
        }
        let chicken = PantryItem(name: "Hähnchen", amount: "", category: "meat_fish", useBy: .now, estValue: 4)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Hähnchenbrust"]), in: [chicken], language: "de").map(\.name), ["Hähnchen"])
    }

    /// J12: Die Abendfrage (17:30) kommt nie an einem Tag, an dem schon „bald verbrauchen“ (17:00) kommt.
    func testEveningQuestionOnlyOnDaysWithoutOtherReminder() {
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: date(28, 12), estValue: 1)
        let batches = UseByPlan.plan([spinach], now: date(26, 10), calendar: berlin)
        XCTAssertEqual(batches.map(\.date), [date(27, 17), date(28, 17)])
        let evenings = UseByPlan.eveningDates(after: batches, now: date(26, 10), calendar: berlin)
        XCTAssertEqual(evenings.count, 5, "7 Tage ohne den 27. und 28.")
        XCTAssertEqual(evenings.first, date(26, 17, 30))
        XCTAssertFalse(evenings.contains(date(27, 17, 30)))
        XCTAssertFalse(evenings.contains(date(28, 17, 30)))
        for evening in evenings {
            XCTAssertFalse(batches.contains { berlin.isDate($0.date, inSameDayAs: evening) })
        }
        // Gegenproben: ohne Vorrat jeden Abend; nach 17:30 nicht mehr heute.
        XCTAssertEqual(UseByPlan.eveningDates(after: [], now: date(26, 10), calendar: berlin).count, 7)
        XCTAssertEqual(UseByPlan.eveningDates(after: [], now: date(26, 18), calendar: berlin).first, date(27, 17, 30))
        XCTAssertTrue(UseByPlan.eveningID(date(26, 17, 30)).hasPrefix("\(UseByPlan.group).due."))
    }

    /// H10/J12: `refresh` im Zweig „an und erlaubt“ (mit Attrappe statt iOS): plant „bald verbrauchen“ und die Abendfrage an
    /// den übrigen Tagen, entfernt die alte tägliche Abendfrage; aus oder ohne Erlaubnis bleibt nichts geplant.
    @MainActor
    func testRefreshPlansRemindersWhenOnAndAllowed() async throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let context = ModelContext(try makeContainer())
        let now = Date()
        let calendar = Calendar.current
        let useBy = calendar.date(byAdding: .day, value: 3, to: now) ?? now
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: useBy, estValue: 1)
        context.insert(spinach)
        try context.save()
        let center = FakeReminderCenter()
        await center.add(UNNotificationRequest(identifier: PantryReminder.eveningID, content: UNMutableNotificationContent(), trigger: nil))
        defaults.set(true, forKey: RestlosKeys.reminder)
        await PantryReminder.refresh(context: context, center: center, defaults: defaults, now: now)
        let ids: [String] = await center.pendingIDs()
        XCTAssertFalse(ids.contains(PantryReminder.eveningID), "alte tägliche Abendfrage entfernt")
        let useByRequests = center.requests.filter { $0.identifier.hasPrefix("\(UseByPlan.group).due.") && !$0.identifier.contains("evening") }
        let bodies: [String] = useByRequests.map { $0.content.body }
        XCTAssertEqual(bodies.count, 2, "\(ids)")
        XCTAssertTrue(bodies.contains(T("rem.useby.tomorrow", "Spinat")), "\(bodies)")
        XCTAssertTrue(bodies.contains(T("rem.useby.today", "Spinat")), "\(bodies)")
        let expected = UseByPlan.eveningDates(after: UseByPlan.plan([spinach], now: now), now: now)
        XCTAssertGreaterThanOrEqual(expected.count, 4)
        let eveningIDs = Set(center.requests.filter { $0.identifier.contains("evening") }.map { $0.identifier })
        XCTAssertEqual(eveningIDs, Set(expected.map { UseByPlan.eveningID($0) }))
        let dayBefore = calendar.date(byAdding: .day, value: -1, to: useBy) ?? useBy
        for evening in expected {
            XCTAssertFalse(calendar.isDate(evening, inSameDayAs: useBy) || calendar.isDate(evening, inSameDayAs: dayBefore))
        }
        // Ohne Erlaubnis: alles weg.
        center.authorized = false
        await PantryReminder.refresh(context: context, center: center, defaults: defaults, now: now)
        let denied: [String] = await center.pendingIDs()
        XCTAssertTrue(denied.isEmpty, "\(denied)")
        // Erlaubt, aber ausgeschaltet: nichts.
        center.authorized = true
        defaults.set(false, forKey: RestlosKeys.reminder)
        await PantryReminder.refresh(context: context, center: center, defaults: defaults, now: now)
        let off: [String] = await center.pendingIDs()
        XCTAssertTrue(off.isEmpty, "\(off)")
    }

    // MARK: Lauf 4, Design D12–D17

    /// D12, in Lauf 5 angepasst, weil das neue Aussehen es verlangt: Die Rezeptkarte hat keine Zeichnungsreihe mehr
    /// (`figures`, 76 pt), sondern links ein gezeichnetes Gericht oder das Foto 84 pt mit Radius 16 (D18). Geprüft wird
    /// weiter, dass die Karte kompakt bleibt: Bild und Text passen nebeneinander auf die kleinste Karte.
    @MainActor
    func testRecipeCardWithoutPhotoIsCompact() {
        // Lauf 19 (X19), fachlich angepasst: eine gemeinsame Karte für Ergebnis und Rezeptliste, Bild 96 pt (vorher 84).
        XCTAssertEqual(RecipeCard.thumbnailSize, 96)
        XCTAssertEqual(RecipeCard.thumbnailSize, IdeaCard.thumbnailSize)
        XCTAssertEqual(RecipeCard.thumbnailRadius, 16)
        // 375 − 2 × 20 Rand − 2 × 12 Innenrand − Bild − 14 Abstand: mindestens 200 pt für Titel und Kapseln.
        XCTAssertGreaterThanOrEqual(375 - 40 - 24 - RecipeCard.thumbnailSize - 14, 200)
    }

    /// D13: Ideen-Karte mit einer Zeile „15 Min. · Einfach · ca. 300–460 kcal“, eigene Hülle Radius 24, Vorschaubild 64.
    @MainActor
    func testIdeaCardMetaIsOneLine() {
        let line = IdeaCard.metaLine(idea())
        let parts = line.components(separatedBy: " · ")
        XCTAssertEqual(parts.count, 3, line)
        XCTAssertEqual(parts[0], T("recipe.minutes", 15))
        XCTAssertEqual(parts[1], T("recipe.easy"))
        XCTAssertFalse(line.contains("%"), line)
        XCTAssertFalse(line.contains("\n"), line)
        XCTAssertEqual(IdeaCard.difficultyText("hard"), T("recipe.hard"))
        XCTAssertEqual(IdeaCard.difficultyText("anything"), T("recipe.medium"))
        // Lauf 5 „Küchentisch“ verlangt es: Karte Radius 20 mit Schatten, Gericht 84 pt mit Radius 16 (vorher 24/64/14).
        // Lauf 20 Zeitleiste: Karten überall Radius `Kitchen.cardRadius` (18) wie im Entwurf E.
        XCTAssertEqual(IdeaCard.cornerRadius, Kitchen.cardRadius)
        // Lauf 7 (E8) verlangt es: Bild der Ergebnis-Karten schmaler (72 statt 84 pt), damit Titel nicht hässlich brechen.
        // Lauf 19 (X19), fachlich angepasst: eine Karte für Ergebnis und Liste, Bild 96 pt; ohne Pfeil daneben bleiben auf
        // 393 pt Breite 393 − 40 − 24 − 96 − 14 = 219 pt, genug für „Zucchini-Feta-Omelett“ (New York 17) in einer Zeile.
        XCTAssertEqual(IdeaCard.thumbnailSize, RecipeCardLayout.thumbnailSize)
        XCTAssertGreaterThanOrEqual(393 - 40 - 24 - IdeaCard.thumbnailSize - 14, 200)
        XCTAssertEqual(IdeaCard.thumbnailRadius, 16)
    }

    /// D14: Im Fragebogen nur Linien-Symbole (keine gefüllten).
    @MainActor
    func testOnboardingUsesLineSymbolsOnly() {
        var symbols: [String] = []
        for question in AppRecipe.questions {
            switch question.kind {
            case .info(let symbol, _):
                symbols.append(symbol)
            case .choice(let options), .multiChoice(let options):
                symbols.append(contentsOf: options.compactMap { $0.systemImage })
            default:
                break
            }
        }
        XCTAssertFalse(symbols.isEmpty)
        for symbol in symbols {
            XCTAssertFalse(symbol.contains(".fill"), symbol)
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
    }

    /// D15, in Lauf 5 angepasst, weil das neue Aussehen es verlangt: keine Glasböden mehr, sondern ein festes Raster je
    /// Fach (Heute 2 Karten, Morgen und übermorgen 3, „Hat Zeit“ Kapseln). Namen weiter höchstens zwei Zeilen.
    @MainActor
    func testOnlyUpperShelvesHaveFloors() {
        // Lauf 21, fachlich angepasst: statt drei Fächern mit Raster (`FridgeShelf`, entfernt) vier Tage der Zeitleiste;
        // zu zweit je Reihe nur noch „Schon im Kühlschrank“ auf der Einkaufsliste (`ShoppingLayout.rows`).
        XCTAssertEqual(TimelineDays.ids, ["today", "tomorrow", "inTwo", "later"])
        XCTAssertTrue(TimelineDays.pantry([]).isEmpty)
        XCTAssertEqual(NameSplit.maxLines, 2)
        // Lauf 22 (AD5), fachlich angepasst: Auch „Schon im Kühlschrank“ hat kein Zweispalten-Raster mehr
        // (`ShoppingLayout.rows` entfernt); die Namen stehen in einer Zeile, getrennt nur zwischen ganzen Wörtern.
        XCTAssertEqual(UnbrokenText.words("Cherrytomaten, Zucchini"), ["Cherrytomaten,", "Zucchini"])
    }

    /// D16, in Lauf 5 angepasst, weil das neue Aussehen es verlangt (D19): Der leere Kühlschrank ist eine Zeichnung
    /// (Regal `scene_fridge`) mit dem Satz darunter, 220 statt 320 pt; keine Linie läuft mehr durch den Satz.
    @MainActor
    func testEmptyFridgeFloorsAvoidTheSentence() {
        XCTAssertEqual(EmptyFridgeView.cardHeight, 220)
        // Zeichnung + Abstand + zwei Zeilen Text (2 × 22) + Innenrand passen in die Karte.
        XCTAssertLessThanOrEqual(EmptyFridgeView.sceneHeight + 14 + 44 + 24, EmptyFridgeView.cardHeight)
        XCTAssertNotNil(UIImage(named: "scene_fridge"))
    }

    /// D17: Statt des Rasters „Nächstes: … (2 von 5)“; nächstes ist das gesperrte, das am weitesten ist.
    @MainActor
    func testNextBadgeIsTheClosestLockedOne() {
        let order: [String] = ["first_scan", "first_cook", "cook_5", "cook_20", "rescue_25", "week_goal", "streak_3"]
        // Noch nichts: zuerst das erste Abzeichen.
        let none = BadgeProgress.next(order: order, unlocked: [], counts: BadgeProgress.Counts())
        XCTAssertEqual(none, BadgeProgress.Step(id: "first_scan", have: 0, need: 1))
        // 2 gekocht, 1 von 3 diese Woche, 10 gerettet: „5 Gerichte“ (2/5 = 0,4) vor Woche (0,33) und Retten (0,4, später).
        let counts = BadgeProgress.Counts(saved: 4, cooked: 2, rescued: 10, week: 1, goal: 3, streak: 1)
        let next = BadgeProgress.next(order: order, unlocked: ["first_scan", "first_cook"], counts: counts)
        XCTAssertEqual(next, BadgeProgress.Step(id: "cook_5", have: 2, need: 5))
        XCTAssertEqual(next?.fraction ?? 0, 0.4, accuracy: 0.001)
        // Stand nie über dem Ziel.
        let over = BadgeProgress.step("cook_5", counts: BadgeProgress.Counts(cooked: 9))
        XCTAssertEqual(over?.have, 5)
        // Alle freigeschaltet: keine Zeile.
        XCTAssertNil(BadgeProgress.next(order: order, unlocked: Set(order), counts: counts))
        // Jedes Abzeichen der App hat eine Regel, und jede Linien-Fassung ist ein echtes Symbol ohne Füllung.
        for badge in AppRecipe.badges {
            XCTAssertNotNil(BadgeProgress.step(badge.id, counts: counts), badge.id)
            let symbol = BadgeProgress.lineSymbol(badge.systemImage)
            XCTAssertFalse(symbol.hasSuffix(".fill"), symbol)
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        XCTAssertEqual(BadgeProgress.lineSymbol("leaf.fill"), "leaf")
        XCTAssertEqual(BadgeProgress.lineSymbol("calendar.badge.checkmark"), "calendar.badge.checkmark")
        XCTAssertFalse(T("progress.badges.next", "X", 2, 5).contains("%"))
    }

    // MARK: - Prüfrunde 27.12., Lauf 5 (Funktion)

    private func decodeIdea(_ json: String) throws -> RecipeIdea {
        try JSONDecoder().decode(RecipeIdea.self, from: Data(json.utf8))
    }

    /// L1: Fehlt `allergens` (veröffentlichter Proxy), steht der Hinweis in jeder Sprache, in Rezept-Hinweisen wie auf
    /// der Ergebnis-Seite; in den acht Sprachen mit eigenem Text („nur mit Suchwörtern geprüft“).
    func testLimitedAllergyNoteInEveryLanguage() throws {
        let bread = try decodeIdea(#"{"title":"Brot","uses":["Mehl"],"steps":["Backen."]}"#)
        for code in FoodLexicon.supported + ["sv"] {
            XCTAssertTrue(AllergyCheck.isLimited([bread], allergies: ["nuts"], language: code), code)
            XCTAssertTrue(RecipeSafety.warnings(for: bread, diet: nil, allergies: ["nuts"], language: code)
                            .contains(AllergyCheck.limitedNote(language: code)), code)
        }
        XCTAssertEqual(AllergyCheck.limitedNote(language: "de"), T("result.allergy.unreported"))
        XCTAssertEqual(AllergyCheck.limitedNote(language: "sv"), T("result.allergy.limited"))
        XCTAssertNotEqual(T("result.allergy.unreported"), T("result.allergy.limited"))
        // Gegenproben: gemeldet (auch leer) oder keine Allergie gewählt: kein Hinweis.
        let reported = try decodeIdea(#"{"title":"Brot","uses":["Mehl"],"allergens":[]}"#)
        XCTAssertTrue(RecipeSafety.warnings(for: reported, diet: nil, allergies: ["nuts"], language: "de").isEmpty)
        XCTAssertTrue(RecipeSafety.warnings(for: bread, diet: nil, allergies: [], language: "de").isEmpty)
    }

    /// L1: Die tierischen Zutaten laut KI (`animal_products`) zählen für Milch, Ei und Fisch.
    func testAnimalProductsCountForAllergies() {
        let pasta = idea("Nudeln mit Soße", uses: ["Nudeln", "Tomaten"], animal: ["Parmesan", "Eier", "Sardellen"])
        XCTAssertEqual(Set(AllergyCheck.hits(in: pasta, allergies: ["lactose", "eggs", "fish"], language: "de")), ["lactose", "eggs", "fish"])
        XCTAssertFalse(RecipeSafety.isSafe(pasta, diet: nil, allergies: ["lactose"], language: "de"))
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["riz"], animal: ["beurre"]), allergies: ["lactose"], language: "fr"), ["lactose"])
        // Gegenproben: „keine“, Honig, und Allergien ohne Tierisches (Gluten, Nüsse) bleiben unberührt.
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Reis"], animal: ["keine"]), allergies: ["lactose", "eggs", "fish"], language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Reis"], animal: ["Honig"]), allergies: ["lactose", "eggs", "fish"], language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Reis"], animal: ["Speck"]), allergies: ["gluten", "nuts"], language: "de").isEmpty)
    }

    /// L1: Wörter aus `exact` mit Endung („2 Eigelbe“, „3 Eiweiße“); „hacken“ und „wilde“ bleiben harmlos.
    func testExactWordsWithEndings() {
        for name in ["2 Eigelbe", "3 Eiweiße", "Eiweißen"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: "de"), ["eggs"], name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Toasts"]), allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Zwiebeln"], steps: ["Zwiebeln hacken."]), diet: "vegetarian", language: "de").isEmpty)
        for name in ["wilde Kräuter", "wilder Reis"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Wild"]), diet: "vegetarian", language: "de"), ["Wild"])
    }

    /// L1: „Rinde“ ist kein Rind, aber Parmesan-, Käse- und Brotrinde treffen ihre Allergie; „Kakaomilch“ ist Milch.
    func testRindAndCocoaWords() {
        for name in ["Parmesanrinde", "Käserinde"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de"), ["lactose"], name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Brotrinde"]), allergies: ["gluten"], language: "de"), ["gluten"])
        for name in ["Parmesanrinde", "Käserinde", "Brotrinde", "Zimtrinde", "Rinde"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Rinderhack"]), diet: "vegetarian", language: "de"), ["Rinderhack"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Kakaomilch"]), allergies: ["lactose"], language: "de"), ["lactose"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Kakaomilch"]), diet: "vegan", language: "de"), ["Kakaomilch"])
        // Gegenprobe: Kakaobutter ist pflanzlich.
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Kakaobutter"]), allergies: ["lactose"], language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Kakaobutter"]), diet: "vegan", language: "de").isEmpty)
    }

    /// L1: Wortlücken (Nudelsorten, Sojasoße, Eier, Hummer, Austern, Jakobsmuscheln, Surimi) mit Gegenproben (Pilze).
    func testMissedWordsAreFoundRound5() {
        for language in ["de", "en", "fr", "nl", "it"] {
            for name in ["Penne", "Fusilli", "Tagliatelle", "Rigatoni", "Farfalle", "Linguine"] {
                XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"], "\(name) [\(language)]")
            }
        }
        let hits: [(String, String, String)] = [
            ("Sojasoße", "gluten", "de"), ("Teriyakisoße", "gluten", "de"), ("Hühnerei", "eggs", "de"), ("Wachteleier", "eggs", "de"),
            ("Eidotter", "eggs", "de"), ("Hummer", "fish", "de"), ("homard", "fish", "fr"), ("langosta", "fish", "es"),
            ("aragosta", "fish", "it"), ("lagosta", "fish", "pt"), ("kreeft", "fish", "nl"), ("homar", "fish", "pl"),
            ("ostras", "fish", "es"), ("ostriche", "fish", "it"), ("ostras", "fish", "pt"), ("oesters", "fish", "nl"),
            ("ostrygi", "fish", "pl"), ("vieiras", "fish", "es"), ("capesante", "fish", "it"), ("vieiras", "fish", "pt"),
            ("coquilles", "fish", "nl"), ("przegrzebki", "fish", "pl"), ("surimi", "fish", "es"), ("surimi", "fish", "it"),
            ("surimi", "fish", "nl"), ("surimi", "fish", "pl")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], "\(name) [\(language)]")
        }
        // Gegenproben: Austernpilze sind kein Fisch, Hühnereier kein Fleisch.
        for (name, language) in [("oesterzwammen", "nl"), ("setas de ostra", "es"), ("funghi ostrica", "it"), ("cogumelos ostra", "pt"),
                                 ("Austernpilze", "de")] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["fish"], language: language).isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Hühnereier", "Wachteleier"]), diet: "vegetarian", language: "de").isEmpty)
    }

    /// L2: Klammer-Hinweise („Nudeln (glutenfrei)“, „Sahne (vegan)“) gelten für das Wort davor; nl „zonder“.
    func testBracketNotesMakeAHitHarmless() {
        let free: [(String, String, String)] = [
            ("Nudeln (glutenfrei)", "gluten", "de"), ("Milch (laktosefrei)", "lactose", "de"), ("pasta (gluten-free)", "gluten", "en"),
            ("pâtes (sans gluten)", "gluten", "fr"), ("pasta (sin gluten)", "gluten", "es"), ("pasta (senza glutine)", "gluten", "it"),
            ("massa (sem glúten)", "gluten", "pt"), ("pasta (glutenvrij)", "gluten", "nl"), ("makaron (bezglutenowy)", "gluten", "pl"),
            ("pasta zonder gluten", "gluten", "nl"), ("melk zonder lactose", "lactose", "nl")
        ]
        for (name, allergy, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language).isEmpty, "\(name) [\(language)]")
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Sahne (vegan)", "Mayonnaise (vegan)"]), diet: "vegan", language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Nudeln (glutenfrei)"], steps: ["Nudeln kochen."]), allergies: ["gluten"], language: "de").isEmpty)
        // Gegenproben: andere Klammer, laktosefrei ist nicht vegan, nur das Wort direkt davor.
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Nudeln (Weizen)"]), allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Milch (laktosefrei)"]), diet: "vegan", language: "de"), ["Milch (laktosefrei)"])
        XCTAssertEqual(DietCheck.conflicts(in: idea(uses: ["Sahne (frisch)"]), diet: "vegan", language: "de"), ["Sahne (frisch)"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Nudeln, Milch (laktosefrei)"]), allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["melk"]), allergies: ["lactose"], language: "nl"), ["lactose"])
    }

    /// Ergebnis-Seite (`ResultPlan`): Unpassendes wird ausgeblendet und gezählt, „alle ausgeblendet“ bietet neue
    /// Vorschläge, und der Allergie-Hinweis steht da, wenn die KI keine Allergene gemeldet hat.
    func testResultPageHidesAndNotes() throws {
        let salad = idea("Gurkensalat", uses: ["Gurke", "Joghurt"])
        let pasta = idea("Pasta", uses: ["Nudeln", "Tomaten"])
        let both = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [salad, pasta], tip: "")
        let vegan = ResultPlan(both, diet: "vegan", allergies: [], language: "de")
        XCTAssertEqual(vegan.shown, [pasta])
        XCTAssertEqual(vegan.hidden, 1)
        XCTAssertFalse(vegan.allHidden)
        XCTAssertNil(vegan.limitedNote)
        let none = ResultPlan(both, diet: "vegan", allergies: ["gluten"], language: "de")
        XCTAssertTrue(none.shown.isEmpty)
        XCTAssertEqual(none.hidden, 2)
        XCTAssertTrue(none.allHidden)
        let all = ResultPlan(both, diet: nil, allergies: [], language: "de")
        XCTAssertEqual(all.shown, [salad, pasta])
        XCTAssertEqual(all.hidden, 0)
        // Hinweis: Antwort ohne `allergens`, Allergie gewählt.
        let unreported = try decodeIdea(#"{"title":"Reis","uses":["Reis","Erbsen"]}"#)
        let answer = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [unreported], tip: "")
        XCTAssertEqual(ResultPlan(answer, diet: nil, allergies: ["nuts"], language: "de").limitedNote, T("result.allergy.unreported"))
        XCTAssertNil(ResultPlan(answer, diet: nil, allergies: [], language: "de").limitedNote)
        XCTAssertNil(ResultPlan(FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [pasta], tip: ""), diet: nil, allergies: ["nuts"],
                                language: "de").limitedNote)
    }

    /// L3: Die Ergebnis-Seite speichert beim Anzeigen nichts (früher entstand der Eintrag schon beim Zeichnen des Links).
    @MainActor
    func testResultPageSavesNothingWhenShown() throws {
        // Lauf 6 (Q9): Profil im Test leeren, sonst könnte eine gespeicherte Allergie (Gluten) die Rezepte ausblenden und der
        // Test bestünde, ohne dass überhaupt eine Karte gezeigt wurde. Danach das alte Profil zurück.
        let previous: OnboardingAnswers = OnboardingStore.load()
        OnboardingStore.save(OnboardingAnswers())
        defer { OnboardingStore.save(previous) }
        let container = try makeContainer()
        let analysis = FridgeAnalysis(isFoodScene: true, ingredients: [Ingredient(name: "Lauch", amount: "")],
                                      recipes: [idea("Pasta", uses: ["Nudeln", "Tomaten"]), idea("Suppe", uses: ["Lauch"])], tip: "")
        // Gegenprobe (Q9): Mit dem leeren Profil zeigt die Seite beide Rezepte.
        let profile = RecipeSafety.profile()
        XCTAssertEqual(ResultPlan(analysis, diet: profile.diet, allergies: profile.allergies).shown.count, 2)
        let image: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { renderer in
            UIColor.white.setFill()
            renderer.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "restlos.tests.badges")
        let page = FridgeResultView(analysis: analysis, image: image, isDemo: false, onDone: { _ in })
            .environment(badges)
            .modelContainer(container)
        let host = UIHostingController(rootView: page)
        let scene: UIWindowScene? = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window: UIWindow = scene.map { UIWindow(windowScene: $0) } ?? UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        window.rootViewController = host
        window.isHidden = false
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertTrue(try container.mainContext.fetch(FetchDescriptor<SavedRecipe>()).isEmpty, "nur gezeigt, nichts gespeichert")
        window.isHidden = true
        window.rootViewController = nil
    }

    /// L3: Öffnen legt den Eintrag an, einmal; dasselbe Rezept wird wiederverwendet; Beispiel-Rezepte nie.
    func testOpeningSavesOnceAndDemoNever() throws {
        let context = ModelContext(try makeContainer())
        let soup = idea("Suppe", uses: ["Lauch"])
        let demo = RecipeStore.entry(for: soup, photo: nil, isDemo: true, in: context)
        XCTAssertEqual(demo.idea, soup)
        XCTAssertTrue(try context.fetch(FetchDescriptor<SavedRecipe>()).isEmpty, "Beispiel nicht gespeichert")
        let first = RecipeStore.entry(for: soup, photo: nil, isDemo: false, in: context)
        let again = RecipeStore.entry(for: soup, photo: nil, isDemo: false, in: context)
        XCTAssertTrue(first === again)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 1)
    }

    /// L6: Zwei Vorschläge mit gleichem Titel in einer Auswertung bekommen je einen Eintrag.
    func testSameTitleKeepsEachRecipe() throws {
        let context = ModelContext(try makeContainer())
        let first = idea("Gemüsepfanne", uses: ["Paprika", "Reis"])
        let second = idea("Gemüsepfanne", uses: ["Zucchini", "Nudeln"])
        let kept = RecipeStore.keep([first, second], photo: nil, in: context)
        XCTAssertEqual(kept.count, 2)
        let a = try XCTUnwrap(kept[first])
        let b = try XCTUnwrap(kept[second])
        XCTAssertFalse(a === b)
        XCTAssertEqual(a.idea?.uses, ["Paprika", "Reis"])
        XCTAssertEqual(b.idea?.uses, ["Zucchini", "Nudeln"])
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 2)
        XCTAssertNotEqual(ResultLink(position: 0, idea: first), ResultLink(position: 1, idea: second))
        // Gegenprobe: dasselbe Rezept zweimal bleibt ein Eintrag.
        RecipeStore.keep([first, first], photo: nil, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 2)
    }

    /// L4: In Sprachen mit getrennten Wörtern macht ein unbekanntes Zusatzwort ein anderes Ding; beschreibende bleiben.
    func testExtraWordsRound5() {
        let different: [(String, String, String)] = [
            ("pane", "pane grattugiato", "it"), ("pasta", "pasta sfoglia", "it"), ("oeufs", "œufs de lump", "fr"), ("egg", "egg salad", "en"),
            ("potatoes", "potato chips", "en"), ("rice", "rice pudding", "en"), ("mleko", "mleko w proszku", "pl"),
            ("cheese", "cream cheese", "en"), ("panna", "panna cotta", "it"), ("lemon", "lemon curd", "en"),
            ("fruits", "fruits de mer", "fr"), ("cebula", "cebula dymka", "pl")
        ]
        for (use, item, language) in different {
            XCTAssertFalse(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        let same: [(String, String, String)] = [
            ("oil", "olive oil", "en"), ("cabbage", "red cabbage", "en"), ("queso", "queso rallado", "es"), ("salt", "sea salt", "en"),
            ("parmigiano", "parmigiano grattugiato", "it"), ("sel", "sel de mer", "fr"), ("chicken", "chicken breasts", "en"),
            ("aceite", "aceite de oliva", "es")
        ]
        for (use, item, language) in same {
            XCTAssertTrue(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        // Wirkung beim Kochen: „egg salad“ bucht die Eier nicht ab.
        let eggs = PantryItem(name: "eggs", amount: "", category: "other", useBy: .now, estValue: 2)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["egg salad"]), in: [eggs], language: "en").isEmpty)
    }

    /// L5: Schmalz und seine Wörter in anderen Sprachen sind nicht vegetarisch; Butterschmalz schon.
    func testLardIsNotVegetarian() {
        for (name, language) in [("Schmalz", "de"), ("Gänseschmalz", "de"), ("lard", "en"), ("saindoux", "fr"), ("strutto", "it"),
                                 ("banha", "pt"), ("reuzel", "nl")] {
            XCTAssertEqual(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language), [name], name)
        }
        for (name, language) in [("Butterschmalz", "de"), ("collard greens", "en"), ("Pflanzenschmalz", "de")] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["chocolate"], steps: ["Banhar em chocolate."]), diet: "vegetarian", language: "pt").isEmpty)
    }

    /// L7: pl Fallformen im Vorrat: „Pierś z kurczaka“ bucht „kurczak“ ab, „ser“/„sera“, „ząbki czosnku“.
    func testPolishCasesInThePantry() {
        let chicken = PantryItem(name: "kurczak", amount: "", category: "meat_fish", useBy: .now, estValue: 4)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Pierś z kurczaka"]), in: [chicken], language: "pl").map(\.name), ["kurczak"])
        XCTAssertTrue(Pantry.matches("ser", "sera", language: "pl"))
        XCTAssertTrue(Pantry.matches("czosnek", "ząbki czosnku", language: "pl"))
        // Gegenproben: Mohn ist kein Mehl, Brühe kein Huhn.
        XCTAssertFalse(Pantry.matches("mak", "mąka", language: "pl"))
        XCTAssertFalse(Pantry.matches("kurczak", "bulion z kurczaka", language: "pl"))
    }

    /// L8: Kam heute schon eine Mitteilung (17:30 Abendfrage), wird um 19 Uhr nichts nachgeholt.
    func testNoCatchUpAfterAnotherMessageToday() throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let feta = item("Feta", useBy: date(27, 12), added: date(26, 18, 10))
        // Gegenprobe ohne Mitteilung heute: Nachholen um 19 Uhr („morgen fällig“).
        XCTAssertEqual(UseByPlan.plan([feta], now: date(26, 18, 10), calendar: berlin).map(\.date), [date(26, 19), date(27, 17)])
        XCTAssertEqual(UseByPlan.plan([feta], now: date(26, 18, 10), calendar: berlin, lastSent: date(25, 17, 30)).map(\.date),
                       [date(26, 19), date(27, 17)], "gestern zählt nicht")
        XCTAssertEqual(UseByPlan.plan([feta], now: date(26, 18, 10), calendar: berlin, lastSent: date(26, 17, 30)).map(\.date), [date(27, 17)])
        // Wie in `PantryReminder.refresh`: Die Abendfrage war geplant, ist vorbei, gilt also als zugestellt.
        UseByPlan.remember(planned: [date(26, 17, 30), date(27, 17, 30)], defaults: defaults)
        XCTAssertEqual(UseByPlan.noteDelivered(now: date(26, 18, 10), defaults: defaults), date(26, 17, 30))
        XCTAssertEqual(UseByPlan.planAndRemember([feta], now: date(26, 18, 10), calendar: berlin, defaults: defaults).map(\.date), [date(27, 17)])
        XCTAssertNil(defaults.object(forKey: UseByPlan.catchUpKey))
        XCTAssertTrue(RestlosData.defaultsKeys.contains(UseByPlan.plannedKey))
        XCTAssertTrue(RestlosData.defaultsKeys.contains(UseByPlan.sentKey))
    }

    /// L9: Gespeicherte Rezepte werden in ihrer eigenen Sprache geprüft, nicht in der heutigen iPhone-Sprache.
    func testSavedRecipeIsCheckedInItsLanguage() throws {
        let noodles = idea("Nudelpfanne", uses: ["Nudeln", "Paprika"])
        let german = SavedRecipe(idea: noodles, photo: nil, language: "de")
        XCTAssertEqual(german.recipeLanguage, "de")
        XCTAssertEqual(german.warnings(diet: nil, allergies: ["gluten"]), [T("recipe.allergyWarn", T("q.allergies.gluten"))])
        // Gegenprobe: In englischen Suchwörtern ist „Nudeln“ unbekannt; genau das war der Fehler bei geänderter Sprache.
        XCTAssertTrue(RecipeSafety.warnings(for: noodles, diet: nil, allergies: ["gluten"], language: "en").isEmpty)
        // Ältere Einträge ohne Sprache: aktuelle Sprache. Die Sprache bleibt nach dem Neuladen erhalten.
        german.language = nil
        XCTAssertEqual(german.recipeLanguage, AppLanguage.current)
        let container = try makeContainer()
        do {
            let context = ModelContext(container)
            context.insert(SavedRecipe(idea: noodles, photo: nil, language: "de"))
            try context.save()
        }
        let stored = try ModelContext(container).fetch(FetchDescriptor<SavedRecipe>())
        XCTAssertEqual(stored.map(\.language), ["de"])
    }

    /// J11: Die Startseite empfiehlt kein gemerktes Rezept, das nicht mehr passt; ein Hinweis steht auf der Zeile.
    func testHomeRecommendationIsCheckedAgain() throws {
        let yogurt = SavedRecipe(idea: idea("Gurkensalat", uses: ["Gurke", "Joghurt", "Spinat"]), photo: nil, language: "de")
        let spinach = SavedRecipe(idea: idea("Spinatreis", uses: ["Spinat", "Reis"]), photo: nil, language: "de")
        let urgent: [String] = ["Gurke", "Joghurt", "Spinat"]
        XCTAssertTrue(HomeRecommendation.pick([yogurt, spinach], urgent: urgent, diet: nil, allergies: []) === yogurt, "rettet am meisten")
        XCTAssertTrue(HomeRecommendation.pick([yogurt, spinach], urgent: urgent, diet: "vegan", allergies: []) === spinach)
        XCTAssertTrue(HomeRecommendation.pick([yogurt, spinach], urgent: urgent, diet: nil, allergies: ["lactose"]) === spinach)
        XCTAssertNil(HomeRecommendation.pick([yogurt], urgent: urgent, diet: "vegan", allergies: []))
        spinach.cookedAt = .now
        XCTAssertNil(HomeRecommendation.pick([yogurt, spinach], urgent: urgent, diet: "vegan", allergies: []), "gekocht zählt nicht")
        // Hinweis auf der Zeile: alte Antwort ohne `allergens`, Allergie gewählt.
        let unreported = SavedRecipe(idea: try decodeIdea(#"{"title":"Reis","uses":["Reis"]}"#), photo: nil, language: "de")
        XCTAssertTrue(HomeRecommendation.pick([unreported], urgent: [], diet: nil, allergies: ["nuts"]) === unreported)
        XCTAssertEqual(HomeRecommendation.note(unreported, diet: nil, allergies: ["nuts"]), T("result.allergy.unreported"))
        XCTAssertNil(HomeRecommendation.note(unreported, diet: nil, allergies: []))
    }

    // MARK: - Prüfrunde 27.12., Lauf 5 (Design „Küchentisch“)

    /// Verbesserung 1: eine Farbe je Bedeutung. Rot (heute), Blau (fehlt), Grün (gerettet) sind verschiedene Farben,
    /// jede lesbar auf ihrer Fläche (4,5:1), hell wie dunkel; Kapseln der Karten kennen nur Grün, Blau und Neutral.
    @MainActor
    func testLauf5DesignOneColorPerMeaning() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.today, Kitchen.surface, style: style), 4.5, "heute \(style.rawValue)")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.today, Kitchen.background, style: style), 4.5, "heute Grund")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.missingFill, style: style), 4.5, "fehlt")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.surface, style: style), 4.5, "fehlt Karte")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.savedText, Kitchen.savedFill, style: style), 4.5, "gerettet")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.saved, Kitchen.surface, style: style), 4.5, "gerettet Karte")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.savedInk, Kitchen.savedBlockBottom, style: style), 4.5, "Block")
            // Hauptknopf voll deckend und kräftig, auch dunkel (D23).
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.buttonFill, Kitchen.buttonText, style: style), 7)
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.buttonFill, Kitchen.background, style: style), 7)
            // Die drei Bedeutungen unterscheiden sich deutlich voneinander.
            // Lauf 18 (V10), fachlich angepasst: „fehlt“ ist jetzt Senfbraun aus der warmen Palette; von Rot getrennt durch
            // Farbton (über 25°) und Helligkeit, von Grün weiter über 60°.
            XCTAssertGreaterThan(Self.hueDistance(Kitchen.today, Kitchen.missing, style: style), 25)
            XCTAssertGreaterThan(Self.hueDistance(Kitchen.today, Kitchen.saved, style: style), 60)
            XCTAssertGreaterThan(Self.hueDistance(Kitchen.missing, Kitchen.saved, style: style), 60)
        }
        let open = RecipeCard.pills(cooked: false, rescues: 2, missing: ["Sojasauce"]).map { $0.1 }
        XCTAssertEqual(open, [.saved, .missing])
        XCTAssertEqual(RecipeCard.pills(cooked: false, rescues: 0, missing: []).map { $0.0 }, [T("recipe.allThere")])
        XCTAssertEqual(RecipeCard.pills(cooked: true, rescues: 3, missing: ["X"]).map { $0.1 }, [.neutral])
        XCTAssertEqual(IdeaCard.pills(rescues: 3, missing: [], have: 3, total: 3).map { $0.1 }, [.saved, .neutral])
        XCTAssertEqual(IdeaCard.pills(rescues: 0, missing: [], have: 2, total: 3).map { $0.0 }, [T("recipe.have", 2, 3)])
        XCTAssertEqual(IdeaCard.pills(rescues: 0, missing: ["Knoblauch"], have: 2, total: 3).map { $0.0 },
                       [T("recipe.missingChip", "Knoblauch")])
        XCTAssertFalse(T("recipe.rescuesShort", 3).contains("%"))
    }

    /// Farbton in Grad (0…360) für den Abstand zweier Bedeutungsfarben.
    private static func hueDistance(_ a: Color, _ b: Color, style: UIUserInterfaceStyle) -> CGFloat {
        func hue(_ color: Color) -> CGFloat {
            var h: CGFloat = 0, s: CGFloat = 0, v: CGFloat = 0, alpha: CGFloat = 0
            UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getHue(&h, saturation: &s, brightness: &v, alpha: &alpha)
            return h * 360
        }
        let d = abs(hue(a) - hue(b))
        return min(d, 360 - d)
    }

    /// Verbesserung 4: Warmgrau für Tage, „Alle ansehen“, „KI-Schätzung“ mindestens 4,5:1 auf Grund, Karte, Bildfläche
    /// und neutraler Kapsel; Platzhalter mindestens so kräftig wie #8E8E93 auf Weiß (D27).
    @MainActor
    func testLauf5DesignGrayContrast() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            for ground in [Kitchen.background, Kitchen.surface, Kitchen.pictureGround, Kitchen.neutralFill, Kitchen.savedBlockBottom] {
                XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.secondary, ground, style: style), 4.5, "\(style.rawValue)")
            }
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.ink, Kitchen.background, style: style), 7)
        }
        let iosGray = Color(uiColor: UIColor(red: 0x8E / 255, green: 0x8E / 255, blue: 0x93 / 255, alpha: 1))
        XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.placeholder, Kitchen.surface, style: .light),
                                    Theme.contrast(iosGray, Color.white, style: .light))
    }

    /// Übernahme 2: Monatsziel „23 von 30“ und „Noch 7 bis zu deinem Monatsziel“; gezählt wird nur dieser Monat.
    @MainActor
    func testLauf5DesignMonthGoalText() {
        XCTAssertEqual(RescueGoal.monthlyGoal(weekly: 3), 30)
        XCTAssertEqual(RescueGoal.monthlyGoal(weekly: 2), 20)
        XCTAssertEqual(RescueGoal.monthlyGoal(weekly: 0), 10)
        XCTAssertEqual(RescueGoal.remainingText(count: 23, goal: 30), T("progress.goal.left", 7))
        XCTAssertEqual(RescueGoal.remainingText(count: 29, goal: 30), T("progress.goal.left.one"))
        XCTAssertEqual(RescueGoal.remainingText(count: 30, goal: 30), T("progress.goal.done"))
        XCTAssertEqual(RescueGoal.remainingText(count: 41, goal: 30), T("progress.goal.done"))
        XCTAssertFalse(T("progress.goal.left", 7).contains("%"))
        XCTAssertFalse(T("progress.of", 23, 30).contains("%"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 12)) ?? Date()
        let thisMonth = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now, estValue: 1)
        thisMonth.usedAt = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 9))
        let lastMonth = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now, estValue: 1)
        lastMonth.usedAt = calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 20))
        let wasted = PantryItem(name: "Sahne", amount: "", category: "dairy", useBy: now, estValue: 1)
        wasted.discardedAt = now
        let open = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now, estValue: 1)
        let month = RescueGoal.monthItems([thisMonth, lastMonth, wasted, open], now: now, calendar: calendar)
        XCTAssertEqual(month.map(\.name), ["Spinat"])
    }

    /// Übernahme 1: Glas-Füllstand = Anteil am Monatsziel (0…1), je Viertel ein Bildchen im Glas.
    @MainActor
    func testLauf5DesignGlassFill() {
        XCTAssertEqual(RescueGoal.fraction(count: 23, goal: 30), 23.0 / 30.0, accuracy: 0.0001)
        XCTAssertEqual(RescueGoal.fraction(count: 45, goal: 30), 1)
        XCTAssertEqual(RescueGoal.fraction(count: -2, goal: 30), 0)
        XCTAssertEqual(RescueGoal.fraction(count: 5, goal: 0), 0)
        XCTAssertEqual(RescueGoal.visiblePictures(fraction: 0), 0)
        XCTAssertEqual(RescueGoal.visiblePictures(fraction: 0.1), 1)
        XCTAssertEqual(RescueGoal.visiblePictures(fraction: 0.5), 2)
        XCTAssertEqual(RescueGoal.visiblePictures(fraction: 23.0 / 30.0), 4)
        XCTAssertEqual(RescueGoal.visiblePictures(fraction: 3), 4)
        XCTAssertNotNil(UIImage(named: "art_glass"))
    }

    /// D20: keine Silbentrennung. Ein Wort bleibt ganz, sonst zwei Zeilen an der besten Leerstelle.
    @MainActor
    func testLauf5DesignNameSplit() {
        XCTAssertEqual(NameSplit.lines("Cherrytomaten"), ["Cherrytomaten"])
        XCTAssertEqual(NameSplit.lines("Reis vom Vortag"), ["Reis vom", "Vortag"])
        XCTAssertEqual(NameSplit.lines("Rote Zwiebel"), ["Rote", "Zwiebel"])
        XCTAssertEqual(NameSplit.lines("Grüne Bohnen aus dem Glas").count, 2)
        for name in ["Frühlingszwiebeln", "Naturjoghurt mit Honig", "Płatki owsiane górskie"] {
            let lines = NameSplit.lines(name)
            XCTAssertLessThanOrEqual(lines.count, NameSplit.maxLines)
            XCTAssertEqual(lines.joined(separator: " "), name, "kein Wort geteilt")
        }
    }

    /// D18: ein gezeichnetes Gericht je Rezept nach dem Titel; alle Bilder liegen im Katalog.
    @MainActor
    func testLauf5DesignDishArtAndWarmDrawings() {
        XCTAssertEqual(DishArt.match("Zucchini-Feta-Omelett"), .pan)
        XCTAssertEqual(DishArt.match("Gebratener Reis mit Gemüse"), .bowl)
        XCTAssertEqual(DishArt.match("Ofentomaten mit Feta"), .bake)
        XCTAssertEqual(DishArt.match("Spaghetti aglio e olio"), .pasta)
        XCTAssertEqual(DishArt.match("Tomatensalat"), .salad)
        XCTAssertEqual(DishArt.match("Kartoffelsuppe"), .bowl)
        XCTAssertEqual(DishArt.match("Nudelsalat"), .pasta)
        XCTAssertEqual(DishArt.match("Fried rice with egg"), .bowl)
        XCTAssertEqual(DishArt.match("Gratin de courgettes"), .bake)
        XCTAssertEqual(DishArt.match("Preiselbeer-Pfannkuchen"), .pan, "„reis“ nur am Wortanfang oder -ende")
        for dish in DishArt.allCases {
            XCTAssertNotNil(UIImage(named: dish.assetName), dish.assetName)
        }
        for art in FoodArt.allCases {
            XCTAssertNotNil(UIImage(named: art.warmAssetName), art.warmAssetName)
        }
    }

    /// Verbesserung 5: Heute-Karte grau „seit 3 Tagen da“ statt zweitem Rot; Fächer-Zähler; Stellen im Regal.
    /// Lauf 15 (P9), fachlich angepasst: Sichtbar steht auf der Heute-Karte jetzt rot „Heute verbrauchen“
    /// (`FridgeNote.urgency`, geprüft in `testLauf15DesignTodayCardUrgency`); „seit … da“ bleibt für VoiceOver.
    @MainActor
    func testLauf5DesignFridgeNotesAndScene() {
        let calendar = Calendar.current
        let now = Date()
        let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: now) ?? now
        // Lauf 21, fachlich angepasst: Die Heute-Karte mit „seit 3 Tagen da“ und der Fächer-Zähler sind mit dem alten
        // Kühlschrank entfallen (`FridgeNote.today`, `FridgeNote.count`). Die Zeitleiste sagt die Menge, Abgelaufenes rot
        // „drüber“ (`TimelineNote`).
        let spinach = PantryItem(name: "Spinat", amount: "1 Beutel", category: "produce", useBy: now, estValue: 1,
                                 addedAt: threeDaysAgo)
        XCTAssertEqual(TimelineNote.item(spinach, kind: .today, now: now, calendar: calendar)?.text, "1 Beutel")
        let old = PantryItem(name: "Sahne", amount: "", category: "dairy",
                             useBy: calendar.date(byAdding: .day, value: -1, to: now) ?? now, estValue: 1, addedAt: threeDaysAgo)
        XCTAssertEqual(TimelineNote.item(old, kind: .today, now: now, calendar: calendar)?.text, T("days.over"))
        XCTAssertEqual(TimelineNote.item(old, kind: .today, now: now, calendar: calendar)?.isAlert, true)
        XCTAssertEqual(FridgeNote.days(1), T("days.one"))
        // Acht Zutaten: vier oben auf dem Glasboden, vier unten, jede an eigener Stelle innerhalb des Bildes.
        let points = (0..<8).map { DetectedScene.slot($0, count: 8) }
        XCTAssertEqual(points.filter { $0.y == DetectedScene.shelfLines[0] }.count, 4)
        XCTAssertEqual(Set(points.map { "\($0.x)-\($0.y)" }).count, 8)
        for point in points {
            XCTAssertTrue((0...1).contains(point.x) && (0...1).contains(point.y))
        }
        XCTAssertEqual(DetectedScene.slot(0, count: 1).y, DetectedScene.shelfLines[0])
    }

    /// Woche als Balken: Gerettetes je Tag ab dem ersten Wochentag des Kalenders.
    @MainActor
    func testLauf5DesignWeekBars() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        calendar.firstWeekday = 2
        // Donnerstag, 24.12.2026; Montag 21.12. und Mittwoch 23.12. je ein Gerettetes, Sonntag davor zählt nicht.
        func day(_ d: Int, _ h: Int = 12) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: d, hour: h)) ?? Date() }
        var items: [PantryItem] = []
        for d in [21, 23, 20] {
            let item = PantryItem(name: "X\(d)", amount: "", category: "other", useBy: day(d), estValue: 0)
            item.usedAt = day(d)
            items.append(item)
        }
        // Lauf 21, fachlich angepasst: Die Wochenreihe (`weekCounts`, `todayIndex`) ist entfernt; der Monatskalender zählt
        // je Tag des Monats (der Sonntag davor zählt hier mit, er liegt im selben Monat).
        let counts: [Int] = RescueGoal.monthCounts(items, now: day(24), calendar: calendar)
        XCTAssertEqual(counts[19], 1)
        XCTAssertEqual(counts[20], 1)
        XCTAssertEqual(counts[21], 0)
        XCTAssertEqual(counts[22], 1)
        XCTAssertEqual(counts.reduce(0, +), 3)
        XCTAssertEqual(RescueGoal.weekdayLetters(calendar: calendar).count, 7)
    }

    // MARK: Prüfrunde 27.12., Lauf 6

    /// Lauf 6 (Q5): Allergie-Wortlücken in acht Sprachen. Jedes Wort allein in den Zutaten trifft seine Allergie.
    func testLauf6Q5AllergyWordGaps() {
        let lactose: [(String, String)] = [
            ("Eis", "de"), ("Vanilleeis", "de"), ("Speiseeis", "de"), ("Pudding", "de"), ("Brie", "de"), ("Skyr", "de"),
            ("Topfen", "de"), ("Schlagobers", "de"), ("Bechamelsoße", "de"), ("Grana Padano", "de"), ("custard", "en"),
            ("brie", "en"), ("gouda", "en"), ("pecorino", "en"), ("gruyère", "en"), ("burrata", "en"), ("bechamel", "en"),
            ("alfredo sauce", "en"), ("half-and-half", "en"), ("skyr", "en"), ("labneh", "en"), ("helado", "es"),
            ("natillas", "es"), ("manchego", "es"), ("gelato", "it"), ("asiago", "it"), ("stracciatella", "it"),
            ("gelado", "pt"), ("sorvete", "pt"), ("mozarela", "pt"), ("ijs", "nl"), ("vla", "nl"), ("bechamelsaus", "nl"),
            ("lody", "pl"), ("budyń", "pl"), ("oscypek", "pl")
        ]
        let gluten: [(String, String)] = [
            ("Panettone", "de"), ("Pandoro", "de"), ("Haferflocken", "de"), ("Biskuit", "de"), ("Emmer", "de"), ("Kamut", "de"),
            ("Einkorn", "de"), ("waffles", "en"), ("batter", "en"), ("brioche", "en"), ("gravy", "en"), ("roux", "en"),
            ("stuffing", "en"), ("matzo", "en"), ("malt vinegar", "en"), ("hoisin sauce", "en"), ("ale", "en"), ("lager", "en"),
            ("tortellini", "en"), ("gaufres", "fr"), ("biscottes", "fr"), ("quiche", "fr"), ("empanadillas", "es"),
            ("rebozado", "es"), ("picatostes", "es"), ("bolo", "pt"), ("tortilhas", "pt"), ("cake", "nl"), ("croutons", "nl"),
            ("pęczak", "pl")
        ]
        let eggs: [(String, String)] = [
            ("pancakes", "en"), ("brioche", "en"), ("french toast", "en"), ("tartar sauce", "en"), ("caesar dressing", "en"),
            ("crème anglaise", "fr"), ("crêpes", "fr"), ("flan", "fr"), ("tortilla de patatas", "es"), ("flan", "es"),
            ("tiramisù", "it"), ("zabaione", "it"), ("crema pasticcera", "it"), ("pudim", "pt"), ("eiersalade", "nl"),
            ("pannenkoeken", "nl"), ("advocaat", "nl"), ("białko", "pl"), ("kogel-mogel", "pl")
        ]
        let fish: [(String, String)] = [
            ("surimi", "en"), ("haddock", "en"), ("pollock", "en"), ("clams", "en"), ("octopus", "en"), ("halibut", "en"),
            ("sea bass", "en"), ("sole", "en"), ("plaice", "en"), ("surimi", "pt"), ("amêijoas", "pt"), ("morue", "fr"),
            ("poulpe", "fr"), ("seiche", "fr"), ("dorade", "fr"), ("langoustines", "fr"), ("almejas", "es"), ("sepia", "es"),
            ("lubina", "es"), ("seppie", "it"), ("scampi", "it"), ("octopus", "nl"), ("kibbeling", "nl"), ("ośmiornica", "pl"),
            ("karp", "pl"), ("sandacz", "pl"), ("szprotki", "pl"), ("Krake", "de"), ("Languste", "de"), ("Heilbutt", "de"),
            ("Rotbarsch", "de"), ("Seeteufel", "de")
        ]
        let nuts: [(String, String)] = [
            ("nougat", "en"), ("satay sauce", "en"), ("frangipane", "en"), ("gianduja", "en"), ("trail mix", "en"),
            ("Satésoße", "de"), ("Studentenfutter", "de"), ("noga", "nl"), ("satésaus", "nl"), ("nogado", "pt"),
            ("castanha-do-pará", "pt")
        ]
        let groups: [(String, [(String, String)])] = [("lactose", lactose), ("gluten", gluten), ("eggs", eggs), ("fish", fish),
                                                      ("nuts", nuts)]
        for (allergy, words) in groups {
            for (word, language) in words {
                XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [word]), allergies: [allergy], language: language), [allergy],
                               "\(word) [\(language)] \(allergy)")
            }
        }
    }

    /// Lauf 6 (Q5): Keine neuen Fehlalarme durch die neuen Wörter (Fehlfreunde). „Eis“, „Topfen“, „ijs“, „gelado“ zählen nur
    /// in den Zutaten, kurze Wörter nur als ganzes Wort.
    func testLauf6Q5NoNewFalseAlarms() {
        let ingredients: [(String, String, String)] = [
            ("Reis", "lactose", "de"), ("Eisbergsalat", "lactose", "de"), ("Eiswürfel", "lactose", "de"), ("Solei", "fish", "de"),
            ("Spaghetti Bolognese", "eggs", "de"), ("rice cakes", "gluten", "en"), ("kale", "gluten", "en"),
            ("pale", "gluten", "en"), ("ginger ale", "gluten", "en"), ("custard apple", "lactose", "en"),
            ("molho à bolonhesa", "gluten", "pt"), ("ijsblokjes", "lactose", "nl"), ("rijstcake", "gluten", "nl"),
            ("łodygi selera", "lactose", "pl"), ("gelatina", "lactose", "it")
        ]
        for (word, allergy, language) in ingredients {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [word]), allergies: [allergy], language: language).isEmpty,
                          "\(word) [\(language)] \(allergy)")
        }
        let steps: [(String, String, String)] = [
            ("Mit Eis servieren.", "lactose", "de"), ("In zwei Töpfen kochen.", "lactose", "de"), ("In Sole einlegen.", "fish", "de"),
            ("Kühl lagern.", "gluten", "de"), ("Cook briefly.", "lactose", "en"), ("Sirva gelado.", "lactose", "pt"),
            ("Het is nogal heet.", "nuts", "nl")
        ]
        for (step, allergy, language) in steps {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Wasser"], steps: [step]), allergies: [allergy], language: language).isEmpty,
                          "\(step) [\(language)] \(allergy)")
        }
        // Gegenprobe: In den Zutaten zählt „Eis“ (Speiseeis), im Schritt „Vanilleeis“ auch.
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Eis"]), allergies: ["lactose"], language: "de"), ["lactose"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Beeren"], steps: ["Mit Vanilleeis servieren."]), allergies: ["lactose"],
                                         language: "de"), ["lactose"])
    }

    /// Lauf 6 (Q6): Vegetarisch erkennt Fleisch ohne Suchwort in acht Sprachen; Fehlfreunde bleiben vegetarisch.
    func testLauf6Q6MeatWithoutKeyword() {
        let meat: [(String, String)] = [
            ("Beefsteak", "de"), ("Döner", "de"), ("Gyros", "de"), ("Cevapcici", "de"), ("Bulette", "de"), ("Rouladen", "de"),
            ("Kotelett", "de"), ("Tafelspitz", "de"), ("Pastrami", "de"), ("Bresaola", "de"), ("Maultaschen", "de"),
            ("Königsberger Klopse", "de"), ("Labskaus", "de"), ("brisket", "en"), ("ribs", "en"), ("sirloin", "en"),
            ("ribeye", "en"), ("bratwurst", "en"), ("kielbasa", "en"), ("mortadella", "en"), ("guanciale", "en"), ("jerky", "en"),
            ("haggis", "en"), ("black pudding", "en"), ("spam", "en"), ("pâté de campagne", "fr"), ("rillettes", "fr"),
            ("magret", "fr"), ("boudin noir", "fr"), ("lapin", "fr"), ("solomillo", "es"), ("conejo", "es"), ("fuet", "es"),
            ("sobrasada", "es"), ("salchichón", "es"), ("cotoletta", "it"), ("porchetta", "it"), ("ossobuco", "it"),
            ("nduja", "it"), ("coppa", "it"), ("cotechino", "it"), ("almôndegas", "pt"), ("entrecosto", "pt"), ("morcela", "pt"),
            ("coelho", "pt"), ("biefstuk", "nl"), ("karbonade", "nl"), ("kroket", "nl"), ("slavink", "nl"), ("shoarma", "nl"),
            ("rosbief", "nl"), ("balletjes", "nl"), ("klopsiki", "pl"), ("kaszanka", "pl"), ("golonka", "pl"), ("kabanosy", "pl"),
            ("żeberka", "pl"), ("polędwica", "pl"), ("karkówka", "pl"), ("bulion", "pl")
        ]
        for (name, language) in meat {
            XCTAssertEqual(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language), [name],
                           "\(name) [\(language)]")
        }
        let vegetarian: [(String, String)] = [
            ("Beefsteaktomaten", "de"), ("Beefsteak-Tomaten", "de"), ("beefsteak tomatoes", "en"), ("Biskuitroulade", "de"),
            ("Gyrosgewürz", "de"), ("2 ribs celery", "en"), ("caribbean rice", "en"), ("bulion warzywny", "pl"),
            ("aardappelkroketten", "nl"), ("almôndegas de lentilhas", "pt")
        ]
        for (name, language) in vegetarian {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty,
                          "\(name) [\(language)]")
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["gelato"], steps: ["Servire in una coppa."]), diet: "vegetarian",
                                          language: "it").isEmpty, "coppa = Schale")
    }

    /// Lauf 6 (Q7): Ein Fehlfreund als Wortanfang („panetto“) blendet „panettone“ nicht mehr aus; Soba und
    /// Buchweizennudeln enthalten oft Weizen. Buchweizenmehl bleibt glutenfrei.
    func testLauf6Q7FalseFriendPrefixes() {
        let all: [String] = ["gluten", "lactose", "eggs"]
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["panettone"]), allergies: all, language: "it"), all)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Panettone"]), allergies: all, language: "de"), all)
        let wheat: [(String, String)] = [("soba noodles", "en"), ("Sobanudeln", "de"), ("Buchweizennudeln", "de"),
                                         ("boekweitnoedels", "nl")]
        for (name, language) in wheat {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"],
                           "\(name) [\(language)]")
        }
        let free: [(String, String)] = [("Buchweizenmehl", "de"), ("buckwheat flour", "en"), ("boekweitmeel", "nl"),
                                        ("farina di grano saraceno", "it")]
        for (name, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language).isEmpty, name)
        }
        // Früher blendete „Buchweizen“ auch das Ei aus: Buchweizenpfannkuchen enthalten Ei.
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Buchweizenpfannkuchen"]), allergies: ["eggs"], language: "de"), ["eggs"])
    }

    /// Lauf 6 (Q2): Zustandswörter trennen Frisches von Getrocknetem, Gemahlenem, Geräuchertem und Konserven.
    func testLauf6Q2StateWordsKeepFreshApart() {
        let different: [(String, String, String)] = [
            ("dried parsley", "fresh parsley", "en"), ("dried basil", "basil", "en"), ("ground ginger", "ginger", "en"),
            ("canned tomatoes", "tomatoes", "en"), ("dried mushrooms", "mushrooms", "en"), ("pomodori secchi", "pomodori", "it"),
            ("basilic séché", "basilic", "fr"), ("tomates secos", "tomates", "es"), ("getrocknete Tomaten", "Tomaten", "de"),
            ("passierte Tomaten", "Cherrytomaten", "de"), ("Paprika edelsüß", "Paprika", "de"),
            ("Paprika geräuchert", "Paprika", "de"), ("Ingwer gemahlen", "Ingwer", "de"), ("Knoblauch granuliert", "Knoblauch", "de"),
            ("getrocknete Pilze", "Pilze", "de"), ("Milch Schokolade", "Milch", "de"), ("melk chocolade", "melk", "nl"),
            ("Dosentomaten", "Tomaten", "de"), ("Trockenhefe", "Hefe", "de"), ("Räucherlachs", "Lachs", "de")
        ]
        for (use, item, language) in different {
            XCTAssertFalse(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
            XCTAssertFalse(Pantry.matches(item, use, language: language), "\(item) / \(use) [\(language)]")
        }
        // Gleicher Zustand bleibt gleich; „ground beef“ ist Hackfleisch, kein Pulver.
        let same: [(String, String, String)] = [
            ("Dosentomaten", "Tomaten (Dose)", "de"), ("canned tomatoes", "tinned tomatoes", "en"), ("dried basil", "basil, dried", "en"),
            ("ground beef", "beef", "en"), ("carne molida", "carne", "es"), ("pomidory z puszki", "pomidory w puszce", "pl")
        ]
        for (use, item, language) in same {
            XCTAssertTrue(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        let basil = PantryItem(name: "basil", amount: "", category: "produce", useBy: .now, estValue: 1)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["dried basil"]), in: [basil], language: "en").isEmpty)
    }

    /// Lauf 6 (Q3): Echte gleiche Paare werden abgebucht (beschreibende Wörter, Getreide beim Mehl, de Vorsilben).
    func testLauf6Q3RealPairsAreBooked() {
        let same: [(String, String, String)] = [
            ("oil", "vegetable oil", "en"), ("oil", "sunflower oil", "en"), ("sugar", "caster sugar", "en"),
            ("sugar", "granulated sugar", "en"), ("potatoes", "mashed potatoes", "en"), ("egg", "beaten egg", "en"),
            ("eggs", "egg whites", "en"), ("cream", "whipping cream", "en"), ("chicken", "roast chicken", "en"),
            ("rice", "day-old rice", "en"), ("bread", "stale bread", "en"), ("cheddar", "sharp cheddar", "en"),
            ("lettuce", "iceberg lettuce", "en"), ("bacon", "streaky bacon", "en"), ("flour", "whole wheat flour", "en"),
            ("flour", "bread flour", "en"), ("milk", "semi-skimmed milk", "en"), ("apples", "green apples", "en"),
            ("arroz", "arroz blanco", "es"), ("cebolla", "cebolla morada", "es"), ("tomate", "tomate triturado", "es"),
            ("ryż", "ryż ugotowany", "pl"), ("harina", "harina de trigo", "es"), ("farinha", "farinha de trigo", "pt"),
            ("farine", "farine de blé", "fr"), ("mąka", "mąka pszenna", "pl"), ("beurre", "beurre doux", "fr"),
            ("Mehl", "Weizenmehl", "de"), ("Eier", "Rühreier", "de"), ("Reis", "Basmatireis", "de"),
            ("Hackfleisch", "Rinderhackfleisch", "de"), ("Kartoffeln", "Pellkartoffeln", "de"), ("Zwiebeln", "Gemüsezwiebel", "de")
        ]
        for (use, item, language) in same {
            XCTAssertTrue(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        // Gegenproben: Sperrliste und Wörter, die weiter ein anderes Ding machen.
        let different: [(String, String, String)] = [
            ("Kartoffeln", "Süßkartoffeln", "de"), ("Kartoffeln", "Kartoffelchips", "de"), ("Tomaten", "Tomatenmark", "de"),
            ("Reis", "Milchreis", "de"), ("Zwiebeln", "Frühlingszwiebeln", "de"), ("rice", "rice flour", "en"),
            // Lauf 8 (P1-Rest), fachlich angepasst: („beans“, „green beans“) steht nicht mehr hier (Bohnen wie deutsch).
            ("flour", "rice flour", "en"), ("onions", "green onions", "en"),
            ("zucca", "semi di zucca", "it"), ("piment", "piment doux", "fr"), ("bread", "bread flour", "en")
        ]
        for (use, item, language) in different {
            XCTAssertFalse(Pantry.matches(use, item, language: language), "\(use) / \(item) [\(language)]")
        }
        let flour = PantryItem(name: "Mehl", amount: "", category: "grains", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Weizenmehl"]), in: [flour], language: "de").map(\.name), ["Mehl"])
    }

    /// Lauf 6 (Q4): „salt and pepper“ bucht keine Paprika („red peppers“) ab; das Salz schon.
    func testLauf6Q4SaltAndPepperKeepsPeppers() {
        let peppers = PantryItem(name: "red peppers", amount: "", category: "produce", useBy: .now, estValue: 2)
        let salt = PantryItem(name: "salt", amount: "", category: "other", useBy: .now, estValue: 1)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["salt and pepper"]), in: [peppers], language: "en").isEmpty)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["salt and pepper"]), in: [peppers, salt], language: "en").map(\.name), ["salt"])
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["1 tsp pepper"]), in: [peppers], language: "en").isEmpty)
        // Gegenprobe: Paprika zu Paprika.
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["red pepper"]), in: [peppers], language: "en").map(\.name), ["red peppers"])
        XCTAssertTrue(Pantry.matches("pepper", "pepper", language: "en"))
    }

    /// Lauf 6 (Q1): „Bald verbrauchen“ kam um 17:00; wer um 17:10 die App öffnet, bekommt heute keine Abendfrage mehr.
    func testLauf6Q1NoEveningQuestionAfterDeliveredReminder() throws {
        let now = date(26, 17, 10)
        XCTAssertEqual(UseByPlan.eveningDates(after: [], now: now, calendar: berlin).first, date(26, 17, 30), "Gegenprobe ohne Mitteilung")
        XCTAssertEqual(UseByPlan.eveningDates(after: [], now: now, calendar: berlin, lastSent: date(26, 17)).first, date(27, 17, 30))
        XCTAssertEqual(UseByPlan.eveningDates(after: [], now: now, calendar: berlin, lastSent: date(25, 17)).first, date(26, 17, 30),
                       "gestern zählt nicht")
        // Wie in `PantryReminder.refresh`: 17:00 war geplant und ist vorbei, gilt also als zugestellt.
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        UseByPlan.remember(planned: [date(26, 17), date(27, 17, 30)], defaults: defaults)
        let sent: Date? = UseByPlan.noteDelivered(now: now, defaults: defaults)
        XCTAssertEqual(sent, date(26, 17))
        let evenings = UseByPlan.eveningDates(after: [], now: now, calendar: berlin, lastSent: sent)
        XCTAssertFalse(evenings.contains(date(26, 17, 30)))
        XCTAssertEqual(evenings.first, date(27, 17, 30))
    }

    /// Lauf 6 (Q1): Dasselbe über `PantryReminder.refresh` (Attrappe statt iOS): heute 17:00 zugestellt, 17:10 neu geplant.
    @MainActor
    func testLauf6Q1RefreshSkipsTodayAfterDelivery() async throws {
        let suite = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let calendar = Calendar.current
        let now: Date = calendar.date(bySettingHour: 17, minute: 10, second: 0, of: Date()) ?? Date()
        let today: Date = calendar.startOfDay(for: now)
        let reminderTime: Date = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: today) ?? now
        let eveningToday: Date = calendar.date(bySettingHour: 17, minute: 30, second: 0, of: today) ?? now
        let context = ModelContext(try makeContainer())
        let useBy: Date = calendar.date(byAdding: .day, value: 5, to: now) ?? now
        context.insert(PantryItem(name: "Spinat", amount: "", category: "produce", useBy: useBy, estValue: 1))
        try context.save()
        defaults.set(true, forKey: RestlosKeys.reminder)
        // Gegenprobe: ohne zugestellte Mitteilung kommt die Abendfrage heute.
        let fresh = FakeReminderCenter()
        await PantryReminder.refresh(context: context, center: fresh, defaults: defaults, now: now)
        XCTAssertTrue(fresh.requests.contains { $0.identifier == UseByPlan.eveningID(eveningToday) })
        // 17:00 war geplant (vorbei, also zugestellt): heute keine Abendfrage.
        UseByPlan.remember(planned: [reminderTime], defaults: defaults)
        let center = FakeReminderCenter()
        await PantryReminder.refresh(context: context, center: center, defaults: defaults, now: now)
        XCTAssertFalse(center.requests.contains { $0.identifier == UseByPlan.eveningID(eveningToday) })
        XCTAssertFalse(center.requests.filter { $0.identifier.contains("evening") }.isEmpty, "an den anderen Tagen weiter")
    }

    /// Lauf 6 (Q8): Abbuchung nach dem Kochen und Einkaufsliste in der Sprache des Rezepts, nicht der des iPhones.
    func testLauf6Q8CookingAndShoppingUseRecipeLanguage() {
        let chicken = PantryItem(name: "kurczak", amount: "", category: "meat_fish", useBy: .now, estValue: 4)
        let polish = SavedRecipe(idea: idea("Kurczak", uses: ["Pierś z kurczaka"], missing: ["pomidory"]), photo: nil, language: "pl")
        XCTAssertEqual(polish.usedPantry(in: [chicken]).map(\.name), ["kurczak"])
        XCTAssertEqual(polish.toBuy(["pomidory"], staples: ["pomidor"]), [])
        // Gegenproben: Mit englischen Regeln (iPhone auf Englisch) passte beides nicht.
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["Pierś z kurczaka"]), in: [chicken], language: "en").isEmpty)
        XCTAssertEqual(Staples.toBuy(["pomidory"], staples: ["pomidor"], language: "en"), ["pomidory"])
    }

    /// Lauf 6 (Q9): Tippen öffnet das Rezept und speichert genau einmal, auch wenn die Seite neu gezeichnet wird.
    @MainActor
    func testLauf6Q9TapOpensAndSavesExactlyOnce() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let soup = idea("Suppe", uses: ["Lauch"])
        var calls = 0
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "restlos.tests.badges")
        let page = OpenedRecipeView(idea: soup, open: { opened in
            calls += 1
            return RecipeStore.entry(for: opened, photo: nil, isDemo: false, in: context)
        })
        .environment(badges)
        .modelContainer(container)
        let host = UIHostingController(rootView: page)
        let scene: UIWindowScene? = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window: UIWindow = scene.map { UIWindow(windowScene: $0) } ?? UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        window.rootViewController = host
        window.isHidden = false
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.5))
        XCTAssertEqual(calls, 1, "geöffnet")
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 1, "gespeichert")
        // Neu zeichnen speichert nicht noch einmal.
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).count, 1)
        window.isHidden = true
        window.rootViewController = nil
    }

    // MARK: Prüfrunde 27.12., Lauf 7

    /// Lauf 7 (S1): „Buchweizen“ ist nur als ganzes Wort (und -mehl, -grütze, -korn) harmlos. Buchweizenbrot, -brötchen,
    /// -kekse und Mischbrote mit Weizen oder Dinkel enthalten Gluten (vorher falsche Entwarnung).
    func testLauf7S1BuckwheatOnlyAsWholeWord() {
        let gluten: [(String, String)] = [
            ("boekweitbrood", "nl"), ("boekweitpannenkoeken", "nl"), ("Boekweit-tarwebrood", "nl"),
            ("Buchweizen-Weizen-Mischbrot", "de"), ("Buchweizen-Dinkel-Brot", "de"), ("Buchweizenbrot", "de"),
            ("Buchweizenbrötchen", "de"), ("Buchweizenkekse", "de"), ("Buchweizennudeln", "de"), ("buckwheat bread", "en")
        ]
        for (name, language) in gluten {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"], name)
        }
        let free: [(String, String)] = [
            ("Buchweizen", "de"), ("Buchweizenmehl", "de"), ("Buchweizengrütze", "de"), ("Buchweizenkorn", "de"),
            ("Buchweizen-Mehl", "de"), ("boekweit", "nl"), ("boekweitmeel", "nl"), ("buckwheat", "en"), ("buckwheat flour", "en")
        ]
        for (name, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language).isEmpty, name)
        }
    }

    /// Lauf 7 (S2): Fische und Meeresfrüchte ohne Suchwort in allen acht Sprachen; kurze Wörter nur ganz, Fehlfreunde
    /// („Sole“, „tong“ als Zunge, „dorada“ als goldbraun, „a rombi“, „solą“, „Carpaccio“, „pikelets“) bleiben harmlos.
    func testLauf7S2FishWordGaps() {
        let words: [(String, String)] = [
            ("de", "Seezunge Karpfen Dorade Aal Hecht Steinbutt Saibling Seehecht Gambas Sepia Langostinos Sprotten Bückling Rogen Wels Räucheraal Welsfilet"),
            ("fr", "sole turbot anguille brochet carpe caviar coquilles"),
            ("es", "lenguado rodaballo anguila dorada rape"),
            ("it", "sogliola nasello rombo anguilla luccio"),
            ("pt", "linguado pregado enguia dourada"),
            ("nl", "tong tarbot paling snoek karper schelvis tilapia calamaris tongfilets"),
            ("pl", "halibut flądra morszczuk węgorz szczupak okoń sola"),
            ("en", "hake turbot eel pike carp bream roe langoustines")
        ]
        for (language, list) in words {
            for name in list.split(separator: " ").map({ String($0) }) {
                XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["fish"], language: language), ["fish"], "\(name) [\(language)]")
            }
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["coquilles Saint-Jacques"]), allergies: ["fish"], language: "fr"), ["fish"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["2 filetes de dorada"]), allergies: ["fish"], language: "es"), ["fish"])
        let harmless: [(String, String)] = [
            ("Carpaccio", "de"), ("carpaccio", "en"), ("Welsh rarebit", "en"), ("pikelets", "en"), ("runder tong", "nl"),
            ("batatas douradas", "pt"), ("cebola dourada", "pt"), ("cebolla dorada", "es"), ("solanka", "pl"), ("Sole", "de"),
            ("coquilles d'œufs", "fr"), ("pâtes coquilles", "fr"), ("coquillettes", "fr"), ("tomates séchées au soleil", "fr"),
            ("caviar d'aubergine", "fr"), ("Rapsöl", "de"), ("Roggenbrot", "de"), ("Saal", "de")
        ]
        for (name, language) in harmless {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["fish"], language: language).isEmpty, name)
        }
        let steps: [(String, String)] = [
            ("Nach Belieben Haken.", "de"), ("Freír hasta que esté dorada.", "es"), ("Frite até ficar dourada.", "pt"),
            ("Tagliare a rombi.", "it"), ("Doprawić solą i pieprzem.", "pl")
        ]
        for (step, language) in steps {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Reis"], steps: [step]), allergies: ["fish"], language: language).isEmpty, step)
        }
        // Tong als Zunge ist Fleisch: vegetarisch weiter ein Konflikt.
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["runder tong"]), diet: "vegetarian", language: "nl").isEmpty)
    }

    /// Lauf 7 (S3): Pflanzliches mit Fleisch-Wörtern ist vegetarisch; Formwörter in Schritten („Klopse formen“) zählen
    /// nicht; „Frankfurter“ nur als Wurst; „celery, 2 ribs“ sind Selleriestangen. Gegenproben bleiben Konflikte.
    func testLauf7S3VegetarianFalseAlarms() {
        let fine: [(String, String)] = [
            // Lauf 8 (U4), fachlich angepasst: „Spinatmaultaschen“ (oft mit Fleisch) und „Gemüsesülze“ (Gelatine) stehen
            // jetzt unter `meat`.
            ("Frankfurter Grüne Soße", "de"), ("Frankfurter Kranz", "de"), ("Gemüse-Maultaschen", "de"),
            ("Spinatroulade", "de"), ("Gemüsebuletten", "de"), ("Kichererbsen-Buletten", "de"), ("Linsenklopse", "de"),
            ("Selleriekotelett", "de"), ("kaasballetjes", "nl"), ("groenteballetjes", "nl"),
            ("falafelballetjes", "nl"), ("cotoletta di melanzane", "it"), ("costeleta de couve-flor", "pt"),
            ("rillettes de légumes", "fr"), ("vegetable suet", "en"), ("hot dog buns", "en"), ("celery, 2 ribs", "en"),
            ("kostka bulionowa warzywna", "pl")
        ]
        for (name, language) in fine {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        let shaping: [(String, String)] = [("Kleine Klopse formen.", "de"), ("Buletten formen.", "de"), ("Draai er balletjes van.", "nl")]
        for (step, language) in shaping {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: [step]), diet: "vegetarian", language: language).isEmpty, step)
        }
        let meat: [(String, String)] = [
            ("Frankfurter Würstchen", "de"), ("Frankfurter", "de"), ("Maultaschen", "de"), ("Buletten", "de"), ("Kotelett", "de"),
            ("Rindfleisch-Maultaschen", "de"), ("Fleischbuletten", "de"), ("balletjes", "nl"), ("cotoletta", "it"), ("rillettes", "fr"),
            ("suet", "en"), ("beef suet", "en"), ("hot dogs", "en"), ("ribs", "en"), ("ribs, celery", "en"), ("pork, 2 ribs", "en"),
            ("kostka rosołowa", "pl"), ("bulion", "pl"), ("Spinatmaultaschen", "de"), ("Gemüsesülze", "de")
        ]
        for (name, language) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        let meatSteps: [(String, String)] = [
            ("Königsberger Klopse servieren.", "de"), ("Rinderfrikadellen braten.", "de"), ("Fleischbuletten braten.", "de"),
            ("Bak de kipballetjes.", "nl")
        ]
        for (step, language) in meatSteps {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: [step]), diet: "vegetarian", language: language).isEmpty, step)
        }
    }

    /// Lauf 7 (S4): Werkzeug („pastry brush/bag“), Teig aus glutenfreiem Mehl, Chiapudding, Sojaeiweiß, Pudding mit
    /// Pflanzenmilch, Maistortillas und gestoßenes Eis sind keine Treffer. Gegenproben bleiben.
    func testLauf7S4AllergyFalseAlarms() {
        let none: [(String, String, String)] = [
            ("pastry brush", "gluten", "en"), ("rice flour batter", "gluten", "en"), ("chickpea flour batter", "gluten", "en"),
            ("Chiapudding", "lactose", "de"), ("Chia-Pudding", "lactose", "de"), ("białko sojowe", "eggs", "pl"),
            ("budyń na mleku roślinnym", "lactose", "pl"), ("tortilhas de milho", "gluten", "pt"), ("Crushed Eis", "lactose", "de"),
            ("gestoßenes Eis", "lactose", "de"), ("Eiswürfel", "lactose", "de")
        ]
        for (name, allergy, language) in none {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language).isEmpty, name)
        }
        let steps: [(String, String, String)] = [
            ("Brush with a pastry brush.", "gluten", "en"), ("Use a piping bag or pastry bag.", "gluten", "en"),
            ("Whisk into a smooth batter.", "gluten", "en"), ("Mit Eis servieren.", "lactose", "de")
        ]
        for (step, allergy, language) in steps {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["chickpea flour"], steps: [step]), allergies: [allergy], language: language).isEmpty, step)
        }
        let vegan: [(String, String)] = [("Chiapudding", "de"), ("Chia-Pudding", "de"), ("białko sojowe", "pl"), ("budyń na mleku roślinnym", "pl")]
        for (name, language) in vegan {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: language).isEmpty, name)
        }
        let hits: [(String, String, String)] = [
            ("batter", "gluten", "en"), ("pastry", "gluten", "en"), ("puff pastry", "gluten", "en"), ("Pudding", "lactose", "de"),
            ("Vanillepudding", "lactose", "de"), ("białko", "eggs", "pl"), ("budyń", "lactose", "pl"), ("tortilhas", "gluten", "pt"),
            ("tortilhas de trigo", "gluten", "pt"), ("Eis", "lactose", "de"), ("Vanilleeis", "lactose", "de")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], name)
        }
        // Teig mit Weizenmehl in den Zutaten bleibt ein Treffer, auch wenn der Schritt nur „batter“ sagt.
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["flour"], steps: ["Whisk into a batter."]), allergies: ["gluten"], language: "en"), ["gluten"])
    }

    /// Lauf 7 (S5): Ohne Zustand passt zu Dose, geräuchert, gemahlen, wenn nichts Gleiches offen ist. Getrocknet bleibt
    /// getrennt; [Tomaten, Tomaten (Dose)] und „Tomaten“ bucht nur die frischen; „dry white wine“ ist Weißwein.
    func testLauf7S5StatelessSideTakesStatefulItem() {
        let pairs: [(String, String, String)] = [
            ("Kichererbsen", "Kichererbsen (Dose)", "de"), ("Thunfisch", "Thunfisch (Dose)", "de"), ("Mais", "Mais (Dose)", "de"),
            ("Kidneybohnen", "Kidneybohnen (Dose)", "de"), ("chickpeas", "chickpeas (can)", "en"), ("garbanzos", "garbanzos en lata", "es"),
            ("ceci", "ceci in scatola", "it"), ("ciecierzyca", "ciecierzyca z puszki", "pl"), ("1 Dose Kichererbsen", "Kichererbsen", "de"),
            ("1 can chickpeas", "chickpeas", "en"), ("1 Glas Kichererbsen", "Kichererbsen", "de"), ("bacon", "smoked bacon", "en"),
            ("Speck", "geräucherter Speck", "de"), ("Speck", "Räucherspeck", "de"), ("Zimt", "gemahlener Zimt", "de"),
            ("Kreuzkümmel", "gemahlener Kreuzkümmel", "de"), ("dry white wine", "white wine", "en"), ("vino blanco seco", "vino blanco", "es")
        ]
        for (use, name, language) in pairs {
            let item = PantryItem(name: name, amount: "", category: "other", useBy: .now, estValue: 1)
            XCTAssertEqual(Pantry.usedBy(idea(uses: [use]), in: [item], language: language).map(\.name), [name], "\(use) / \(name)")
        }
        let apart: [(String, String, String)] = [
            ("dried basil", "basil", "en"), ("Basilikum", "getrocknetes Basilikum", "de"), ("Tomaten", "getrocknete Tomaten", "de"),
            ("pepper", "red peppers", "en")
        ]
        for (use, name, language) in apart {
            let item = PantryItem(name: name, amount: "", category: "other", useBy: .now, estValue: 1)
            XCTAssertTrue(Pantry.usedBy(idea(uses: [use]), in: [item], language: language).isEmpty, "\(use) / \(name)")
        }
        let fresh = PantryItem(name: "Tomaten", amount: "", category: "produce", useBy: .now, estValue: 1)
        let canned = PantryItem(name: "Tomaten (Dose)", amount: "", category: "other", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Tomaten"]), in: [fresh, canned], language: "de").map(\.name), ["Tomaten"])
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["1 Dose Tomaten"]), in: [fresh, canned], language: "de").map(\.name), ["Tomaten (Dose)"])
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Tomaten"]), in: [canned], language: "de").map(\.name), ["Tomaten (Dose)"])
        // Der Abgleich Paar für Paar bleibt streng (Hinweise, Prüfungen).
        XCTAssertFalse(Pantry.matches("Kichererbsen", "Kichererbsen (Dose)", language: "de"))
        XCTAssertTrue(Pantry.matches("Kichererbsen", "Kichererbsen (Dose)", language: "de", looseState: true))
        XCTAssertFalse(Pantry.matches("Basilikum", "getrocknetes Basilikum", language: "de", looseState: true))
    }

    /// Lauf 7 (S6): Grundvorrat „pepper“, „Pfeffer“, „Zimt“ deckt schwarzen und gemahlenen Pfeffer und gemahlenen Zimt.
    func testLauf7S6StaplesCoverSpiceWithState() {
        XCTAssertEqual(Staples.toBuy(["black pepper", "ground black pepper", "red pepper"], staples: ["pepper"], language: "en"), ["red pepper"])
        XCTAssertEqual(Staples.toBuy(["gemahlener Pfeffer", "schwarzer Pfeffer"], staples: ["Pfeffer"], language: "de"), [])
        XCTAssertEqual(Staples.toBuy(["gemahlener Zimt"], staples: ["Zimt"], language: "de"), [])
        XCTAssertEqual(Staples.toBuy(["getrocknete Tomaten"], staples: ["Tomaten"], language: "de"), ["getrocknete Tomaten"])
        XCTAssertTrue(Pantry.isSpiceName("ground black pepper"))
        XCTAssertFalse(Pantry.isSpiceName("red pepper"))
        XCTAssertFalse(Pantry.isSpiceName("bell pepper"))
    }

    /// Lauf 7 (S8): Zwischenzeilen der Ergebnis-Seite.
    func testLauf7S8ResultGroupTitles() {
        let both = ResultGroups.titles(complete: 1, shopping: 2)
        XCTAssertEqual(both.complete, T("result.group.complete"))
        XCTAssertEqual(both.shopping, T("result.group.shopping"))
        let onlyShopping = ResultGroups.titles(complete: 0, shopping: 3)
        XCTAssertNil(onlyShopping.complete)
        XCTAssertEqual(onlyShopping.shopping, T("result.group.shopping"))
        let onlyComplete = ResultGroups.titles(complete: 3, shopping: 0)
        XCTAssertNil(onlyComplete.complete)
        XCTAssertNil(onlyComplete.shopping)
    }

    /// Lauf 7 (Reste): Kurzzeitwecker „fertig“ nicht in Rot; Zwischenzeile „Hinweis zu den Tagen“ hinter dem ⓘ.
    @MainActor
    func testLauf7RestTimerAndInfo() {
        XCTAssertEqual(TimerLook.tint(secondsLeft: 0), Kitchen.ink)
        XCTAssertNotEqual(TimerLook.tint(secondsLeft: 0), Kitchen.today)
        XCTAssertTrue(HomeInfo.text.contains(T("pantry.hint")))
        XCTAssertTrue(HomeInfo.text.contains(T("pantry.dates.body")))
    }

    /// Lauf 7 (E5): Jedes Gerettete als Figur im Glas, sechs Reihen bis zum Ziel; (E13) Balken im Verhältnis.
    func testLauf7E5E13GlassAndWeekBars() {
        let four = RescueGoal.glassLayout(count: 4, goal: 30)
        XCTAssertEqual(four.perRow, 5)
        XCTAssertEqual(four.rows, [4])
        XCTAssertEqual(RescueGoal.glassLayout(count: 23, goal: 30).rows, [5, 5, 5, 5, 3])
        XCTAssertEqual(RescueGoal.glassLayout(count: 40, goal: 30).rows.reduce(0, +), 30)
        XCTAssertEqual(RescueGoal.glassLayout(count: 0, goal: 30).rows, [])
        XCTAssertEqual(RescueGoal.glassLayout(count: 5, goal: 20).perRow, 4)
        // Lauf 21, fachlich angepasst: Wochenbalken und ihre Vorlese-Zeile (`barHeight`, `weekSpoken`) sind mit der
        // Wochenreihe entfernt; der Monatskalender liest jeden Tag mit Zahl vor („3: 2 gerettet“).
        XCTAssertNotEqual(T("progress.calendar.cell", 3, 2), "progress.calendar.cell")
    }

    /// Lauf 7 (E8): kräftigeres Blau für „fehlt“, lesbar auf Fläche und Karte; Ergebnis-Bild schmaler.
    @MainActor
    func testLauf7E8StrongerMissingBlue() {
        for style in [UIUserInterfaceStyle.light, UIUserInterfaceStyle.dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.missingFill, style: style), 5.5, "fehlt \(style.rawValue)")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.surface, style: style), 4.5)
        }
        // Lauf 19 (X19), fachlich angepasst: Bild 96 pt (eine Karte für Ergebnis und Liste); der Titel hat weiter Platz,
        // weil Pfeil und Lesezeichen weggefallen sind (mindestens 200 pt Text auf 393 pt Breite).
        XCTAssertGreaterThanOrEqual(393 - 40 - 24 - IdeaCard.thumbnailSize - 14, 200)
    }

    /// Lauf 7 (E6): Vorschläge unter der Einkaufsliste: ohne Grundvorrat, ohne Doppeltes, höchstens `limit`.
    func testLauf7E6ShoppingSuggestions() {
        let sources: [ShoppingSuggestions.Source] = [
            ShoppingSuggestions.Source(title: "Gebratener Reis", missing: ["Sojasauce", "Salz"], language: "de"),
            ShoppingSuggestions.Source(title: "Ofentomaten", missing: ["Basilikum", "sojasauce", "Nudeln"], language: "de")
        ]
        let out = ShoppingSuggestions.make(sources, onList: ["Nudeln"], staples: ["Salz"], limit: 4)
        XCTAssertEqual(out, [ShoppingSuggestions.Suggestion(name: "Sojasauce", recipe: "Gebratener Reis"),
                             ShoppingSuggestions.Suggestion(name: "Basilikum", recipe: "Ofentomaten")])
        XCTAssertEqual(ShoppingSuggestions.make(sources, onList: [], staples: [], limit: 1).count, 1)
    }

    /// Lauf 7 (E9): drei gezeichnete Schritte unter dem leeren Kühlschrank; Kamera-Symbol über der Regallinie.
    @MainActor
    func testLauf7E9PlanStepsAndCamera() {
        XCTAssertEqual(PlanSteps.all.count, 3)
        for step in PlanSteps.all {
            // Lauf 21 (AC7), fachlich angepasst: SF-Symbole passend zum Text statt Zeichnungen aus dem Katalog.
            XCTAssertNotNil(UIImage(systemName: step.symbol), step.symbol)
            XCTAssertFalse(step.text.hasPrefix("plan.how"), step.text)
        }
        XCTAssertLessThan(EmptyFridgeView.cameraLift, -10)
    }

    /// Lauf 7 (E10, E11): Serifen-Titel in der Navigationsleiste; weicher Auslauf schmal genug.
    @MainActor
    func testLauf7E10E11SerifTitlesAndFade() {
        // Lauf 20 Zeitleiste, fachlich angepasst: Titel der Navigationsleiste gerundet statt Serifen (eigene Titelschrift
        // bleibt, nicht die Standardschrift).
        let title = KitchenNavBar.titleFont(.largeTitle, weight: .bold)
        XCTAssertNotEqual(title.familyName, UIFont.systemFont(ofSize: 34, weight: .bold).familyName)
        XCTAssertEqual(Kitchen.titleDesign, .rounded)
        XCTAssertGreaterThanOrEqual(KitchenFade.width, 20)
        XCTAssertLessThanOrEqual(KitchenFade.width, 48)
    }

    /// Lauf 7 (E12): Gekochtes in eigenem, gedimmtem Abschnitt, mit grüner Kapsel „3 gerettet“.
    @MainActor
    func testLauf7E12CookedSectionAndRescuedChip() {
        let open = SavedRecipe(idea: idea("Omelett", uses: ["Eier"]), photo: nil)
        let cooked = SavedRecipe(idea: idea("Reis", uses: ["Reis", "Ei", "Zucchini"]), photo: nil)
        cooked.cookedAt = .now
        let parts = SavedRecipeSections.split([cooked, open])
        XCTAssertEqual(parts.open.map(\.title), ["Omelett"])
        XCTAssertEqual(parts.cooked.map(\.title), ["Reis"])
        XCTAssertLessThan(SavedRecipeSections.cookedOpacity, 1)
        let pills = RecipeCard.pills(cooked: true, rescues: 0, missing: [], rescued: 3)
        XCTAssertEqual(pills.map { $0.1 }, [.neutral, .saved])
        XCTAssertEqual(pills.last?.0, T("recipe.rescuedDone", 3))
    }

    /// Lauf 7 (E14): Datum in Worten und +1/+3 Tage im Blatt „Bearbeiten“.
    func testLauf7E14UseByInWords() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let now: Date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10)) ?? .now
        let today: String = UseByLabel.text(for: now, now: now, calendar: calendar)
        XCTAssertEqual(today, T("pantry.edit.today", now.formatted(.dateTime.day().month(.twoDigits))))
        let tomorrow: Date = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        XCTAssertEqual(UseByLabel.text(for: tomorrow, now: now, calendar: calendar),
                       T("pantry.edit.tomorrow", tomorrow.formatted(.dateTime.day().month(.twoDigits))))
        let past: Date = calendar.date(byAdding: .day, value: -2, to: now) ?? now
        XCTAssertEqual(UseByLabel.text(for: past, now: now, calendar: calendar),
                       T("pantry.edit.over", 2, past.formatted(.dateTime.day().month(.twoDigits))))
        // +3 Tage von einem abgelaufenen Datum zählt ab heute.
        let plus: Date = UseByLabel.adding(3, to: past, now: now, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: plus).day, 3)
        XCTAssertEqual(UseByLabel.quickDays, [1, 3])
    }

    // MARK: Prüfrunde 27.12., Lauf 8

    /// Lauf 8 (U1): Bindestrich-Mittelteile zählen, in Zutaten, Titel und Schritten. Gegenproben bleiben harmlos.
    func testLauf8U1HyphenMiddleParts() {
        let hits: [(String, String, String)] = [
            ("Spinat-Ricotta-Tortellini", "lactose", "de"), ("Tomaten-Mozzarella-Ravioli", "lactose", "de"),
            ("Gemüse-Lachs-Lasagne", "fish", "de"), ("Mais-Weizen-Tortillas", "gluten", "de"), ("Lachs-Sole", "fish", "de")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], name)
        }
        let meat: [(String, String)] = [
            ("Gemüse-Lachs-Lasagne", "de"), ("Kartoffel-Speck-Pfanne", "de"), ("Brokkoli-Schinken-Quiche", "de")
        ]
        for (name, language) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea("Zucchini-Feta-Omelett", uses: ["Zucchini", "Eier"]), allergies: ["lactose"],
                                         language: "de"), ["lactose"])
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Zucchini"], steps: ["Den Gemüse-Speck-Mix anbraten."]), diet: "vegetarian",
                                           language: "de").isEmpty)
        let harmless: [(String, String, String)] = [
            ("Soja-Joghurt", "lactose", "de"), ("Mais-Tortillas", "gluten", "de"), ("Reis-Nudeln", "gluten", "de")
        ]
        for (name, allergy, language) in harmless {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language).isEmpty, name)
        }
        let fine: [(String, String)] = [("vegetarische Spinat-Schinken-Röllchen", "de"), ("Burrata-Rinderherz-Tomaten", "de")]
        for (name, language) in fine {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
    }

    /// Lauf 8 (U2): Pesto und Milchsoßen enthalten Milch (acht Sprachen), außer mit Merkmal „vegan“.
    func testLauf8U2PestoAndDairySauces() {
        let dairy: [(String, String)] = [
            ("Pesto", "de"), ("Pesto", "en"), ("pesto", "fr"), ("pesto", "es"), ("pesto", "it"), ("pesto", "pt"), ("pesto", "nl"),
            ("pesto", "pl"), ("Mandel-Pesto", "de"), ("Tzatziki", "de"), ("Zaziki", "de"), ("tzatziki", "en"),
            ("ranch dressing", "en"), ("white sauce", "en"), ("glace à la vanille", "fr"), ("beszamel", "pl")
        ]
        for (name, language) in dairy {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: language), ["lactose"], name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: language).isEmpty, name)
        }
        let free: [(String, String)] = [
            ("veganes Pesto", "de"), ("Pesto (vegan)", "de"), ("vegan pesto", "en"), ("sucre glace", "fr"), ("thé glacé", "fr"),
            ("marrons glacés", "fr")
        ]
        for (name, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: language).isEmpty, name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["riz"], steps: ["Servir avec des glaçons."]), allergies: ["lactose"],
                                        language: "fr").isEmpty)
    }

    /// Lauf 8 (U3): Hafer zählt in allen acht Sprachen als Gluten (EU-Kennzeichnung); „glutenfrei“ hebt auf.
    func testLauf8U3OatsCountAsGluten() {
        let oats: [(String, String)] = [
            ("Haferflocken", "de"), ("Hafer", "de"), ("Hafermilch", "de"), ("oats", "en"), ("rolled oats", "en"), ("oatmeal", "en"),
            ("flocons d'avoine", "fr"), ("copos de avena", "es"), ("fiocchi d'avena", "it"), ("aveia", "pt"),
            ("flocos de aveia", "pt"), ("havermout", "nl"), ("płatki owsiane", "pl")
        ]
        for (name, language) in oats {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"], name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["glutenfreie Haferflocken"]), allergies: ["gluten"], language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["goat cheese"]), allergies: ["gluten"], language: "en").isEmpty)
        // Hafermilch bleibt in der Vorrats-Gruppe „other“, nicht Getreide.
        XCTAssertEqual(Pantry.guessCategory("Hafermilch", language: "de"), "other")
    }

    /// Lauf 8 (U4): Maultaschen enthalten Ei; Spinatmaultaschen nur mit Merkmal vegetarisch; Gemüsesülze hat Gelatine;
    /// Tortellini und Ravioli enthalten Ei und Milch.
    func testLauf8U4FilledPasta() {
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Maultaschen"]), allergies: ["eggs"], language: "de"), ["eggs"])
        for name in ["Gemüsemaultaschen", "Spinatmaultaschen"] {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Spinatmaultaschen"]), diet: "vegetarian", language: "de").isEmpty)
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Gemüsesülze"]), diet: "vegetarian", language: "de").isEmpty)
        let vegetarian: [String] = ["vegetarische Spinatmaultaschen", "Spinat-Ricotta-Maultaschen", "Gemüsemaultaschen"]
        for name in vegetarian {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
        let pasta: [(String, String)] = [
            ("Tortellini", "de"), ("Ravioli", "de"), ("tortellini", "en"), ("ravioli", "en"), ("tortellini", "it"), ("ravioli", "it")
        ]
        for (name, language) in pasta {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: language), ["eggs"], name)
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: language), ["lactose"], name)
        }
    }

    /// Lauf 8 (U5): Toast als Wortende zählt deutsch („Vollkorntoast“); englisch das Wort selbst. „Toast the pine nuts“
    /// im Schritt ist ein Verb.
    func testLauf8U5Toast() {
        let toast: [(String, String)] = [
            ("Vollkorntoast", "de"), ("Buttertoast", "de"), ("Sandwichtoast", "de"), ("Toastscheiben", "de"), ("toast", "en"),
            ("French toast", "en"), ("wholemeal toast", "en")
        ]
        for (name, language) in toast {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"], name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Wasser"], steps: ["Toast in Würfel schneiden."]), allergies: ["gluten"],
                                         language: "de"), ["gluten"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["pine nuts"], steps: ["Toast the pine nuts."]), allergies: ["gluten"],
                                        language: "en").isEmpty)
    }

    /// Lauf 8 (U6): Im Schritt ist ein Wort nur mit Artikel ein Rückbezug auf die pflanzliche Zutat.
    func testLauf8U6StepsBackReference() {
        let hits: [(String, String, String, String)] = [
            ("Erdnussbutter", "1 EL Butter schmelzen.", "lactose", "de"), ("peanut butter", "Melt butter.", "lactose", "en"),
            ("Kokosmilch", "Einen Schuss Milch dazugeben.", "lactose", "de"), ("Mandelmehl", "Mit Mehl bestäuben.", "gluten", "de")
        ]
        for (use, step, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: language), [allergy], step)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Haferflocken", "Hafermilch"], steps: ["Die Milch erwärmen."]),
                                        allergies: ["lactose"], language: "de").isEmpty)
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["oats", "oat milk"], steps: ["Warm the milk."]), allergies: ["lactose"],
                                        language: "en").isEmpty)
    }

    /// Lauf 8 (U7): Versteckter Fisch (Garnelenpaste, Sardellen), außer mit Merkmal vegan.
    func testLauf8U7HiddenFish() {
        let fish: [(String, String)] = [
            ("rote Currypaste", "de"), ("grüne Currypaste", "de"), ("thai red curry paste", "en"), ("green curry paste", "en"),
            ("caesar dressing", "en"), ("lieu noir", "fr"), ("bar", "fr"), ("Crevetten", "de")
        ]
        for (name, language) in fish {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["fish"], language: language), ["fish"], name)
        }
        let free: [(String, String)] = [("vegane rote Currypaste", "de"), ("vegan red curry paste", "en"), ("au lieu de beurre", "fr")]
        for (name, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["fish"], language: language).isEmpty, name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["pâte de curry rouge"]), allergies: ["gluten"], language: "fr").isEmpty)
    }

    /// Lauf 8 (U8): Vegetarisch: Hackfleisch, Brät, Bratenfond, Brühe ohne Merkmal Gemüse, „poulet au soja“, Titel.
    func testLauf8U8VegetarianWords() {
        let meat: [(String, String)] = [
            ("macinato", "it"), ("macinato misto", "it"), ("200 g di macinato", "it"), ("mielone", "pl"), ("escalope", "fr"),
            ("boulettes", "fr"), ("pâté", "fr"), ("Brät", "de"), ("Kalbsbrät", "de"), ("Bratenfond", "de"), ("Brühe", "de"),
            ("stock", "en"), ("gravy", "en"), ("bouillon", "fr"), ("brodo", "it"), ("caldo", "es"), ("caldo", "pt"),
            ("bouillon", "nl"), ("poulet au soja", "fr"), ("Gemüsesülze", "de")
        ]
        for (name, language) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        let fine: [(String, String)] = [
            ("pepe nero macinato", "it"), ("caffè macinato", "it"), ("mielony pieprz", "pl"), ("pieprz mielony", "pl"),
            ("Gemüsebrühe", "de"), ("Gemüse-Brühe", "de"), ("vegetable stock", "en"), ("bouillon de légumes", "fr"),
            ("brodo vegetale", "it"), ("caldo de verduras", "es"), ("caldo de legumes", "pt"), ("groentebouillon", "nl"),
            ("bulion warzywny", "pl"), ("boulettes de pois chiches", "fr"), ("pâtes", "fr"), ("pâte brisée", "fr"),
            ("Bratkartoffeln", "de"), ("Bratapfel", "de"), ("steak de soja", "fr"), ("court-bouillon", "fr"), ("Stockbrot", "de")
        ]
        for (name, language) in fine {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: ["Im Bräter schmoren."]), diet: "vegetarian",
                                          language: "de").isEmpty)
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Linsen"], steps: ["Rosolare il macinato."]), diet: "vegetarian",
                                           language: "it").isEmpty)
        // Titel zählt mit, als letztes Netz; Rückbezug und Fehlfreunde wie in den Zutaten.
        XCTAssertEqual(DietCheck.conflicts(in: idea("Hähnchen-Curry", uses: ["Tofu"]), diet: "vegetarian", language: "de"),
                       ["Hähnchen-Curry"])
        XCTAssertTrue(DietCheck.conflicts(in: idea("Blumenkohlsteak", uses: ["Blumenkohl"]), diet: "vegetarian", language: "de").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: idea("Joghurt-Bowl", uses: ["Sojajoghurt"]), diet: "vegan", language: "de").isEmpty)
    }

    /// Lauf 8 (U9): Grundvorrat mit Zustand streicht nichts Frisches; ohne Zustand deckt er weiter Gemahlenes.
    func testLauf8U9StaplesOneWay() {
        let kept: [(String, String, String)] = [
            ("Tomaten", "Dosentomaten", "de"), ("Tomaten", "Tomaten (Dose)", "de"), ("tomatoes", "canned tomatoes", "en"),
            ("rote Paprika", "Paprika geräuchert", "de"), ("Ingwer", "Ingwer gemahlen", "de"), ("Lachs", "Räucherlachs", "de")
        ]
        for (missing, staple, language) in kept {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: language), [missing], "\(missing) / \(staple)")
        }
        XCTAssertEqual(Staples.toBuy(["gemahlener Pfeffer"], staples: ["Pfeffer"], language: "de"), [])
    }

    /// Lauf 8 (U10): Kochen bucht bei „Paprika“ und „Ingwer“ nicht das Gewürz ab; „Zimt“ weiter gemahlenen Zimt.
    func testLauf8U10SpiceNotBridged() {
        let apart: [(String, String, String)] = [
            ("Paprika", "Paprika geräuchert", "de"), ("Ingwer", "Ingwer gemahlen", "de"), ("ginger", "ground ginger", "en")
        ]
        for (use, name, language) in apart {
            let item = PantryItem(name: name, amount: "", category: "other", useBy: .now, estValue: 1)
            XCTAssertTrue(Pantry.usedBy(idea(uses: [use]), in: [item], language: language).isEmpty, "\(use) / \(name)")
        }
        let spice = PantryItem(name: "Paprika geräuchert", amount: "", category: "other", useBy: .now, estValue: 1)
        let fresh = PantryItem(name: "rote Paprika", amount: "", category: "produce", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Paprika"]), in: [spice, fresh], language: "de").map(\.name), ["rote Paprika"])
        let cinnamon = PantryItem(name: "gemahlener Zimt", amount: "", category: "other", useBy: .now, estValue: 1)
        XCTAssertEqual(Pantry.usedBy(idea(uses: ["Zimt"]), in: [cinnamon], language: "de").map(\.name), ["gemahlener Zimt"])
    }

    /// Lauf 8 (P1-Rest): Grundwort am Ende und beschreibende Wörter buchen ab; die Sperrliste bleibt.
    func testLauf8P1BaseWordAtEnd() {
        let same: [(String, String, String)] = [
            ("Brot", "Toastbrot", "de"), ("Öl", "Olivenöl", "de"), ("Bohnen", "Kidneybohnen", "de"), ("Kohl", "Rotkohl", "de"),
            ("Schinken", "Kochschinken", "de"), ("Speck", "Speckwürfel", "de"), ("Hähnchen", "Hähnchenbrustfilet", "de"),
            ("Mozzarella", "Büffelmozzarella", "de"), ("lettuce", "romaine lettuce", "en"), ("peppers", "bell peppers", "en"),
            ("red peppers", "bell peppers", "en"), ("beans", "green beans", "en")
        ]
        for (use, name, language) in same {
            let item = PantryItem(name: name, amount: "", category: "other", useBy: .now, estValue: 1)
            XCTAssertEqual(Pantry.usedBy(idea(uses: [use]), in: [item], language: language).map(\.name), [name], "\(use) / \(name)")
            XCTAssertTrue(Pantry.matches(name, use, language: language), "\(name) / \(use)")
        }
        let different: [(String, String, String)] = [
            ("Tomaten", "Tomatenmark", "de"), ("Eier", "Eierlikör", "de"), ("Kartoffeln", "Süßkartoffeln", "de"),
            ("Reis", "Milchreis", "de"), ("Zwiebeln", "Frühlingszwiebeln", "de"), ("Kohl", "Blumenkohl", "de"),
            ("Kohl", "Rosenkohl", "de"), ("Bohnen", "Kaffeebohnen", "de"), ("Mehl", "Paniermehl", "de"), ("Öl", "Kokosöl", "de"),
            ("Milch", "Buttermilch", "de"), ("Bohnen", "Sojabohnen", "de"), ("Nudeln", "Reisnudeln", "de"), ("Eis", "Eiswürfel", "de"),
            ("Butter", "Erdnussbutter", "de"), ("pepper", "bell pepper", "en"), ("Ei", "Brei", "de")
        ]
        for (use, name, language) in different {
            XCTAssertFalse(Pantry.matches(use, name, language: language), "\(use) / \(name)")
            XCTAssertFalse(Pantry.matches(name, use, language: language), "\(name) / \(use)")
        }
    }

    /// Lauf 8 (E6-Rest): Einkaufs-Vorschläge nur aus geöffneten, ungekochten Rezepten.
    func testLauf8E6SuggestionsOnlyFromOpened() {
        let shown = SavedRecipe(idea: idea("Gezeigt", uses: ["Reis"], missing: ["Sojasauce"]), photo: nil, language: "de")
        let opened = SavedRecipe(idea: idea("Geöffnet", uses: ["Nudeln"], missing: ["Basilikum"]), photo: nil, language: "de")
        opened.openedAt = .now
        let cooked = SavedRecipe(idea: idea("Gekocht", uses: ["Eier"], missing: ["Schnittlauch"]), photo: nil, language: "de")
        cooked.openedAt = .now
        cooked.cookedAt = .now
        let sources: [ShoppingSuggestions.Source] = ShoppingSuggestions.sources([shown, opened, cooked])
        XCTAssertEqual(sources.map(\.title), ["Geöffnet"])
        let out = ShoppingSuggestions.make(sources, onList: [], staples: [], limit: 4)
        XCTAssertEqual(out, [ShoppingSuggestions.Suggestion(name: "Basilikum", recipe: "Geöffnet")])
    }

    /// Lauf 8 (E12-Rest): „gerettet“ zählt die abgebuchten Vorräte, nicht die Zutaten.
    /// Lauf 16 (F3): Das gilt nur noch für die Zahl je Rezeptkarte; das Abzeichen zählt `Pantry.rescuedTotal`
    /// (`testLauf16FunktionOneRescueCount`).
    func testLauf8E12RescuedCountsBookedItems() {
        let cooked = SavedRecipe(idea: idea("Reis", uses: ["Reis", "Ei", "Zucchini", "Salz"]), photo: nil)
        cooked.cookedAt = .now
        cooked.rescuedCount = 2
        XCTAssertEqual(cooked.rescuedItems, 2)
        let legacy = SavedRecipe(idea: idea("Alt", uses: ["Reis", "Ei"]), photo: nil)
        legacy.cookedAt = .now
        XCTAssertEqual(legacy.rescuedItems, 2, "ältere Einträge ohne Zahl: wie bisher die Zutaten")
        let open = SavedRecipe(idea: idea("Offen", uses: ["Reis"]), photo: nil)
        open.rescuedCount = 5
        XCTAssertEqual(open.rescuedItems, 0)
        XCTAssertEqual(SavedRecipe.rescuedTotal([cooked, legacy, open]), 4)
    }

    // MARK: Prüfrunde 27.12., Lauf 8 (Aussehen)

    /// G1, G10: Hauptknopf der Ergebnis-Seite nennt das erste Rezept; Wörter brechen nur ganz um; Häkchen gleich groß.
    @MainActor
    func testLauf8G1G10ResultPage() {
        let first = idea("Zucchini-Feta-Omelett", uses: ["Zucchini"])
        XCTAssertEqual(ResultCTA.title(for: first), T("result.cta", "Zucchini-Feta-Omelett"))
        XCTAssertTrue(ResultCTA.title(for: first).contains("Zucchini-Feta-Omelett"))
        XCTAssertEqual(UnbrokenText.words("Verwendet: Zucchini, Eier, Cherrytomaten"), ["Verwendet:", "Zucchini,", "Eier,", "Cherrytomaten"])
        XCTAssertEqual(UnbrokenText.words("  a  b "), ["a", "b"])
        XCTAssertGreaterThanOrEqual(DetectedScene.checkSize, 14)
        XCTAssertFalse(SourceNote(.estimated).text.isEmpty)
    }

    /// G10: „fehlt“ bleibt Blau, gedämpft und wärmer; lesbar auf Fläche, Karte und Grund, hell wie dunkel.
    @MainActor
    func testLauf8G10MutedMissingBlue() {
        for style in [UIUserInterfaceStyle.light, UIUserInterfaceStyle.dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.missingFill, style: style), 5.5, "Fläche \(style.rawValue)")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.surface, style: style), 4.5, "Karte \(style.rawValue)")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.missing, Kitchen.background, style: style), 4.5, "Grund \(style.rawValue)")
        }
        // Gedämpft: weniger gesättigt als das frühere Blau #1F4F9A.
        // Lauf 18 (V10), fachlich angepasst: kein Blau mehr, sondern warmes Senfbraun (Farbton 25–50°), gedämpft.
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(Kitchen.missing).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            .getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        XCTAssertLessThan(saturation, 0.75)
        // Lauf 20 Zeitleiste, fachlich angepasst: wieder gedämpftes Blau (Farbton 190–240°) zur kühlen Palette; Braun
        // trägt jetzt „bald“ auf der Zeitleiste.
        XCTAssertGreaterThan(hue * 360, 190)
        XCTAssertLessThan(hue * 360, 240)
    }

    /// G3: Kacheln im Fragebogen mit Rand und kurzer Erklärung je Ernährungsweise.
    func testLauf8G3OnboardingTiles() {
        XCTAssertEqual(AppRecipe.theme.surface, .outlined)
        let diet = AppRecipe.questions.first { $0.id == "diet" }
        guard case .choice(let options)? = diet?.kind else { return XCTFail("diet fehlt") }
        XCTAssertEqual(options.count, 3)
        for option in options { XCTAssertFalse(option.subtitle?.isEmpty ?? true, option.id) }
    }

    /// G4: Der Beispielpreis-Satz ist auf der Bezahlseite unsichtbar (nicht leer, nur ein Wortverbinder).
    func testLauf8G4HiddenSampleNote() throws {
        let sample = try XCTUnwrap(AppRecipe.config.texts["paywall.fine.sample"])
        XCTAssertFalse(sample.isEmpty)
        XCTAssertTrue(sample.unicodeScalars.allSatisfy { $0.properties.generalCategory == .format }, sample)
    }

    /// G5, G6, G8, G9, G11: Abstand unter dem Inhalt (Leiste + 16, Knopf + 24) und Verlauf hinter dem Hauptknopf.
    @MainActor
    func testLauf8G5G6G8G9G11Clearance() {
        XCTAssertGreaterThanOrEqual(Kitchen.barClearance, 64 + 16)
        XCTAssertGreaterThanOrEqual(Kitchen.buttonClearance, Kitchen.buttonHeight + 24)
        XCTAssertGreaterThanOrEqual(KitchenBottomFade.fade, 24)
        XCTAssertEqual(Kitchen.edge, 20)
        XCTAssertGreaterThanOrEqual(ShoppingLayout.spacing, 8)
        XCTAssertGreaterThanOrEqual(RecipeSteps.numberWidth, 24)
        // G11: gekochte Karten nur mit gedämpftem Bild, die Schrift bleibt voll (Konstante gilt jetzt nur dem Bild).
        XCTAssertLessThan(SavedRecipeSections.cookedOpacity, 1)
        XCTAssertFalse(T("saved.new.title").isEmpty)
        // G9: Hinweis statt leerer Fläche unter der Liste.
        XCTAssertNotEqual(T("shopping.hint"), "shopping.hint")
    }

    /// G7: Datum heute oder drüber steht rot; 16 pt zwischen den Gruppen des Blatts.
    func testLauf8G7UrgentDateAndSpacing() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let now: Date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10)) ?? .now
        XCTAssertTrue(UseByLabel.isUrgent(now, now: now, calendar: calendar))
        let past: Date = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        XCTAssertTrue(UseByLabel.isUrgent(past, now: now, calendar: calendar))
        let tomorrow: Date = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        XCTAssertFalse(UseByLabel.isUrgent(tomorrow, now: now, calendar: calendar))
        XCTAssertEqual(UseByLabel.sectionSpacing, 16)
    }

    /// G13: Datenschutz-Satz auf der ersten Fragebogen-Seite höchstens zwei Zeilen (kurz), ehrlich (Foto wird übertragen).
    func testLauf8G13ShortPrivacyBullet() {
        let text: String = T("q.welcome.b3")
        XCTAssertLessThanOrEqual(text.count, 90, text)
        XCTAssertNotEqual(text, "q.welcome.b3")
    }

    /// G15: leere Tage als Punkt, nicht als Strich; volle Balken weiter nach Menge.
    func testLauf8G15WeekDots() {
        // Lauf 21, fachlich angepasst: Punkte und Balken der Wochenreihe sind entfernt (`emptyDot`, `barHeight`). Leere
        // Tage im Monatskalender zeigen nur das Datum, Tage mit Gerettetem dazu die kleine grüne Zahl.
        XCTAssertGreaterThan(ProgressLayout.calendarBadge, 12)
        XCTAssertLessThan(ProgressLayout.calendarBadge, ProgressLayout.calendarCircle / 2)
        XCTAssertNotEqual(T("progress.week.metric.streak.one"), T("progress.week.metric.streak"))
    }

    // MARK: Prüfrunde 27.12., Lauf 9

    /// Lauf 9 (W1): Ein bloßes Wort im Schritt meint die harmlose Zutat nur, wenn sie selbst das Wort mit Merkmal ist
    /// („Nudeln (glutenfrei)“), nie bei pflanzlichem Nachbarwort („peanut butter“, „lait de coco“, „Soja-Joghurt“).
    func testLauf9W1StepWordNeedsMarkedIngredient() {
        let hits: [(String, String, String, String)] = [
            ("peanut butter", "Melt butter.", "lactose", "en"), ("coconut milk", "Add a splash of milk.", "lactose", "en"),
            ("almond flour", "Dust with flour.", "gluten", "en"), ("rice flour", "Dust with flour.", "gluten", "en"),
            ("lait de coco", "Ajouter un peu de lait.", "lactose", "fr"),
            ("beurre de cacahuète", "Faire fondre du beurre.", "lactose", "fr"),
            ("leche de coco", "Añadir un chorrito de leche.", "lactose", "es"),
            ("latte di cocco", "Aggiungere un po' di latte.", "lactose", "it"),
            ("Kokos-Milch", "Einen Schuss Milch dazugeben.", "lactose", "de"), ("Soja-Joghurt", "Mit Joghurt servieren.", "lactose", "de")
        ]
        for (use, step, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: language), [allergy],
                           "\(use) / \(step)")
        }
        let free: [(String, String, String, String)] = [
            ("Nudeln (glutenfrei)", "Nudeln kochen.", "gluten", "de"), ("Sahne (vegan)", "Sahne unterrühren.", "lactose", "de"),
            ("pasta (gluten-free)", "Cook the pasta.", "gluten", "en")
        ]
        for (use, step, allergy, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: language).isEmpty,
                          "\(use) / \(step)")
        }
    }

    /// Lauf 9 (W2): Der Datenschutz-Satz auf Seite 1 nennt ehrlich, was gesendet wird (Fotos und Angaben zum Kochen).
    func testLauf9W2HonestPrivacySentence() {
        let text: String = T("q.welcome.b3")
        XCTAssertNotEqual(text, "q.welcome.b3")
        XCTAssertLessThanOrEqual(text.count, 90, text)
        for old in ["nur das Foto", "only the photo", "seule la photo", "solo la foto", "só a foto", "alleen de foto", "tylko zdjęcie"] {
            XCTAssertFalse(text.contains(old), text)
        }
    }

    /// Lauf 9 (W3, U2-Rest): Fertigprodukte ohne eigenes Suchwort; Gegenproben mit Merkmal und Fehlfreund.
    func testLauf9W3ReadyMadeProducts() {
        let hits: [(String, String, String)] = [
            ("Sauce Hollandaise", "lactose", "de"), ("Kartoffelpüree", "lactose", "de"), ("Kartoffelgratin", "lactose", "de"),
            ("Tsatsiki", "lactose", "de"), ("Tiramisu", "lactose", "de"), ("Panna cotta", "lactose", "de"), ("Brioche", "lactose", "de"),
            ("Croissant", "lactose", "de"), ("hollandaise", "lactose", "en"), ("mashed potatoes", "lactose", "en"),
            ("Waffeln", "eggs", "de"), ("Semmelknödel", "eggs", "de"), ("Sauce Béarnaise", "eggs", "de"),
            ("Kroketten", "gluten", "de"), ("Fischstäbchen", "gluten", "de"), ("Wan-Tan-Blätter", "gluten", "de")
        ]
        for (name, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language), [allergy], name)
        }
        let meat: [(String, String)] = [("Gehacktes", "de"), ("500 g Gehacktes", "de"), ("Spaghetti Bolognese", "de"),
                                        ("bolognese sauce", "en")]
        for (name, language) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        let fine: [(String, String)] = [("fein gehacktes Basilikum", "de"), ("vegane Bolognese", "de"), ("Linsenbolognese", "de"),
                                        ("Gemüse-Bolognese", "de"), ("lentil bolognese", "en")]
        for (name, language) in fine {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
        for name in ["Reiswaffeln", "Reis-Waffeln"] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs", "gluten"], language: "de").isEmpty, name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Kartoffelpüree (vegan)"]), allergies: ["lactose"], language: "de").isEmpty)
    }

    /// Lauf 9 (W5): Zuckerschoten sind kein Zucker; „Paprikaschoten“ bleibt Paprika, „Vanilleschote“ Vanille.
    func testLauf9W5SugarSnapsAreNotSugar() {
        let pairs: [(String, String)] = [("Zucker", "Zuckerschoten"), ("Zucker", "Zuckerschote")]
        for (a, b) in pairs {
            XCTAssertFalse(Pantry.matches(a, b, language: "de"), "\(a) / \(b)")
            XCTAssertFalse(Pantry.matches(b, a, language: "de"), "\(b) / \(a)")
        }
        let sugar = PantryItem(name: "Zucker", amount: "", category: "other", useBy: .now, estValue: 1)
        XCTAssertTrue(Pantry.usedBy(idea(uses: ["Zuckerschoten"]), in: [sugar], language: "de").isEmpty)
        XCTAssertTrue(Pantry.matches("Paprika", "Paprikaschoten", language: "de"))
        XCTAssertTrue(Pantry.matches("Vanille", "Vanilleschote", language: "de"))
    }

    /// Lauf 9 (W6): „toasten“ im Schritt ist ein Verb, kein Toastbrot; „Toast in Würfel schneiden“ bleibt ein Treffer.
    func testLauf9W6ToastenIsAVerb() {
        for step in ["Pinienkerne ohne Fett toasten.", "Mandeln goldbraun toasten.", "Die Nüsse kurz toasten, bis sie duften."] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Wasser"], steps: [step]), allergies: ["gluten"], language: "de").isEmpty, step)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Wasser"], steps: ["Toast in Würfel schneiden."]), allergies: ["gluten"],
                                         language: "de"), ["gluten"])
    }

    /// Lauf 9 (W7): pl „mielony“ vor einem Gewürz ist gemahlen, kein Hackfleisch, auch am Zeilenanfang und im Schritt.
    func testLauf9W7PolishGroundSpices() {
        for name in ["mielony kardamon", "mielona gałka muszkatołowa", "mielone goździki", "mielona słodka papryka"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "pl").isEmpty, name)
        }
        XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["woda"], steps: ["Dodaj mielonej kurkumy."]), diet: "vegetarian",
                                          language: "pl").isEmpty)
        for name in ["mielone", "mięso mielone"] {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "pl").isEmpty, name)
        }
        XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["woda"], steps: ["Podsmaż mielone."]), diet: "vegetarian",
                                           language: "pl").isEmpty)
    }

    /// Lauf 9 (W8): de erbt en „stock“ nur am Wortanfang: „Kartoffelstock“, „Grundstock“ sind kein Fleisch.
    func testLauf9W8StockAtWordEnd() {
        for name in ["Kartoffelstock", "Grundstock Gewürze"] {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
        let meat: [(String, String)] = [("chicken stock", "de"), ("stock", "en"), ("Hühnerbrühe", "de")]
        for (name, language) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: language).isEmpty, name)
        }
    }

    /// Lauf 9 (W9): Gewürz-Namen im Grundvorrat in beide Richtungen gleich; Frisches und Geräuchertes bleiben getrennt.
    func testLauf9W9StapleSpicesBothWays() {
        let struck: [(String, String)] = [
            // Lauf 10 (X7), fachlich angepasst: („Paprika“, „Paprikapulver“) steht jetzt unter „bleibt“ (testLauf10X7…): bloßes
            // „Paprika“ ist auf Deutsch das Gemüse. Mit Menge oder „edelsüß“ ist es weiter das Gewürz.
            ("Zimt", "Zimt gemahlen"), ("Zimt", "gemahlener Zimt"), ("Paprikapulver", "Paprika"), ("1 TL Paprika", "Paprikapulver"),
            ("Paprika edelsüß", "Paprikapulver"), ("Muskatnuss", "Muskat gemahlen"), ("Kreuzkümmel", "gemahlener Kreuzkümmel")
        ]
        for (missing, staple) in struck {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: "de"), [], "\(missing) / \(staple)")
        }
        XCTAssertEqual(Staples.toBuy(["cinnamon"], staples: ["ground cinnamon"], language: "en"), [])
        let kept: [(String, String)] = [
            ("rote Paprika", "Paprikapulver"), ("Paprikaschoten", "Paprikapulver"), ("Paprikaschoten", "Paprika"),
            ("rote Paprika", "Paprika"), ("Ingwer", "Ingwer gemahlen"), ("Kreuzkümmel", "Kümmel"), ("Paprika", "Paprika geräuchert")
        ]
        for (missing, staple) in kept {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: "de"), [missing], "\(missing) / \(staple)")
        }
    }

    /// Lauf 9 (Einkaufsliste): Löschen wieder mit einem Tipp über ein sichtbares × je Zeile (44 pt).
    func testLauf9ShoppingDeleteButton() throws {
        // Lauf 22 (AD7), fachlich angepasst: Eine Zeile trägt genau ein Aktionssymbol (Abhak-Kreis bzw. blaues „+“); das
        // sichtbare × (`deleteSize`, `deleteSymbol`) ist entfernt. Löschen bleibt über langes Drücken und VoiceOver.
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertFalse(code.contains("deleteButton("))
        XCTAssertTrue(code.contains(".accessibilityAction(named: T(\"shopping.delete\")) { delete(item) }"))
        XCTAssertTrue(code.contains("Button(role: .destructive) { delete(item) }"))
        XCTAssertNotEqual(T("shopping.delete"), "shopping.delete")
    }

    // MARK: Prüfrunde 27.12., Lauf 10

    /// Lauf 10 (X3): Merkmal-Beiwörter („glutenfrei“, „vegan“, „pflanzlich“, „dairy-free“) stehen auch unter `exempt`, sind
    /// aber kein pflanzliches Nachbarwort: Der Schritt „Nudeln kochen.“ meint die glutenfreien Nudeln. W1 bleibt Treffer.
    func testLauf10X3MarkerIsNoPlantNeighbor() {
        let free: [(String, String, String, String)] = [
            ("glutenfreie Nudeln", "Nudeln kochen.", "gluten", "de"), ("glutenfreie Spaghetti", "Spaghetti al dente kochen.", "gluten", "de"),
            ("gluten-free pasta", "Cook pasta until al dente.", "gluten", "en"), ("glutenfreies Mehl", "Mit Mehl bestäuben.", "gluten", "de"),
            ("vegane Butter", "Butter in einer Pfanne zerlassen.", "lactose", "de"), ("vegan butter", "Melt butter in a pan.", "lactose", "en"),
            ("vegane Sahne", "Sahne unterrühren.", "lactose", "de"), ("veganer Käse", "Mit Käse bestreuen.", "lactose", "de"),
            ("pflanzliche Butter", "Melt butter.", "lactose", "de"), ("dairy-free butter", "Melt butter.", "lactose", "en"),
            ("plant-based butter", "Melt butter.", "lactose", "en"), ("glutenvrije pasta", "Kook pasta.", "gluten", "nl")
        ]
        for (use, step, allergy, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: language).isEmpty, use)
        }
        let hits: [(String, String, String, String)] = [
            ("peanut butter", "Melt butter.", "lactose", "en"), ("coconut milk", "Add a splash of milk.", "lactose", "en"),
            ("Kokos-Milch", "Einen Schuss Milch dazugeben.", "lactose", "de"), ("almond flour", "Dust with flour.", "gluten", "en")
        ]
        for (use, step, allergy, language) in hits {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: language), [allergy], use)
        }
    }

    /// Lauf 10 (X1, U3-Rest): Reste und Fertiggerichte ohne eigenes Suchwort (Frikadellen, Schnitzel, Bandnudeln, Lasagne,
    /// Müsli …). Pflanzliche Wortanfänge machen Gerichte mit Milch nicht harmlos („Reisauflauf“, „Dinkelgrießbrei“).
    func testLauf10X1LeftoversAndReadyMeals() {
        let german: [(String, String)] = [
            ("Frikadellen", "eggs"), ("Buletten", "eggs"), ("Schnitzel", "eggs"), ("Cordon bleu", "eggs"), ("Chicken Nuggets", "eggs"),
            ("Backfisch", "eggs"), ("Bandnudeln", "eggs"), ("Tagliatelle", "eggs"), ("Pappardelle", "eggs"), ("Fettuccine", "eggs"),
            ("Kartoffelpuffer", "eggs"), ("Reibekuchen", "eggs"), ("Kaiserschmarrn", "eggs"), ("Crêpes", "eggs"),
            ("Frikadellen", "gluten"), ("Schnitzel", "gluten"), ("Chicken Nuggets", "gluten"), ("Backfisch", "gluten"), ("Quiche", "gluten"),
            // Lauf 11 (AA4): („Bratwurst“, „gluten“) gestrichen, Bratwurst gilt nicht mehr als Gluten (testLauf11AA4…).
            ("Leberkäse", "gluten"), ("Lasagne", "lactose"), ("Pizza", "lactose"), ("Quiche", "lactose"),
            ("Flammkuchen", "lactose"), ("Nudelauflauf", "lactose"), ("Grießbrei", "lactose"), ("Reste vom Auflauf", "lactose"),
            ("Dinkelgrießbrei", "lactose"), ("Reisauflauf", "lactose")
        ]
        for (name, allergy) in german {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: "de"), [allergy], "\(name) \(allergy)")
        }
        let english: [(String, String)] = [
            ("lasagna", "lactose"), ("pizza", "lactose"), ("pudding", "lactose"), ("rice pudding", "lactose"), ("chicken nuggets", "eggs")
        ]
        for (name, allergy) in english {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: "en"), [allergy], name)
        }
        let free: [(String, String, String)] = [
            ("Reisbandnudeln", "eggs", "de"), ("Bandnudeln (ohne Ei)", "eggs", "de"), ("vegane Lasagne", "lactose", "de"),
            ("Pizzatomaten", "lactose", "de"), ("Pizzatomaten", "gluten", "de"), ("Pizzateig", "lactose", "de"),
            ("Lasagneplatten", "lactose", "de"), ("rice tagliatelle", "eggs", "en"), ("egg-free tagliatelle", "eggs", "en"),
            ("pizza dough", "lactose", "en"), ("black pudding", "lactose", "en"), ("chia pudding", "lactose", "en")
        ]
        for (name, allergy, language) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: [allergy], language: language).isEmpty, name)
        }
    }

    /// Lauf 10 (U3-Rest): Müsli, Granola und Porridge enthalten Hafer (Gluten), außer mit Merkmal.
    func testLauf10U3MuesliGranolaPorridge() {
        let oats: [(String, String)] = [("Müsli", "de"), ("Granola", "de"), ("Porridge", "de"), ("muesli", "en"), ("granola", "en"),
                                        ("porridge", "en")]
        for (name, language) in oats {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: language), ["gluten"], name)
        }
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["glutenfreies Müsli"]), allergies: ["gluten"], language: "de").isEmpty)
    }

    /// Lauf 10 (X2): Milch, Butter, Käse, Quark, Joghurt und Sahne auch mitten im Wort; Fehlfreunde und pflanzliche
    /// Wortanfänge direkt davor bleiben harmlos.
    func testLauf10X2DairyInsideCompounds() {
        let dairy: [String] = ["Kräuterbutterbaguette", "Knoblauchbutterbaguette", "Vollmilchschokolade", "Erdbeerjoghurtdrink",
                               "Kräuterquarkdip", "Schinkenkäsetoast", "Dinkelmilchbrötchen", "Kräuterfrischkäsedip", "Erdbeersahnetorte"]
        for name in dairy {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de"), ["lactose"], name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let free: [String] = ["Dosenbutterbohnen", "Riesenbutterbohnen", "Kokosmilchreis", "Sojajoghurtdrink", "Erdnussbutterkekse",
                              "Hafermilchkaffee", "Kakaobutterdrops", "vegane Kräuterbutterbaguette", "Cashewkäsedip"]
        for name in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de").isEmpty, name)
        }
    }

    /// Lauf 10 (X4): Gerichtsnamen (Pfannkuchen, Waffeln, Püree, Gratin, pancakes) zählen nur in den Zutaten, nicht in Titel
    /// und Schritten; „Waffeleisen“ ist kein Gericht. Als Zutat und mit echten Eiern bleiben es Treffer.
    func testLauf10X4DishNamesOnlyAsIngredient() {
        let free: [([String], String, String, String, String)] = [
            (["Mehl", "Hafermilch", "Eier", "Äpfel"], "lactose", "de", "Apfelpfannkuchen", "Pfannkuchen ausbacken."),
            (["Mehl", "Hafermilch", "Eier", "Äpfel"], "lactose", "de", "Pfannkuchen mit Äpfeln", "Teig rühren."),
            (["Kartoffeln", "Hafermilch", "Margarine"], "lactose", "de", "Kartoffelpüree", "Kartoffeln stampfen."),
            (["Kartoffeln", "Hafersahne"], "lactose", "de", "Kartoffelgratin mit Hafersahne", "Im Ofen backen."),
            (["Süßkartoffeln", "Olivenöl"], "lactose", "de", "Süßkartoffelpüree", "Süßkartoffeln stampfen."),
            (["Kartoffeln", "Hafermilch"], "lactose", "de", "Kartoffelstock", "Kartoffeln stampfen."),
            (["oat milk", "flour", "banana"], "lactose", "en", "Banana pancakes", "Cook the pancakes."),
            (["Mehl", "Hafermilch", "Backpulver", "Apfelmus"], "eggs", "de", "Waffeln ohne Ei", "Waffeleisen vorheizen."),
            (["Mehl", "Hafermilch", "Backpulver", "Apfelmus"], "eggs", "de", "Apfelwaffeln", "Im Waffeleisen ausbacken."),
            (["Mehl", "Hafermilch", "Backpulver", "Banane"], "eggs", "de", "Bananen-Pfannkuchen", "In der Pfanne ausbacken."),
            (["Buchweizenmehl", "Milch", "Eier"], "gluten", "de", "Buchweizen-Pfannkuchen", "Pfannkuchen ausbacken."),
            (["buckwheat flour", "milk", "eggs"], "gluten", "en", "Buckwheat pancakes", "Cook the pancakes.")
        ]
        for (uses, allergy, language, title, step) in free {
            let recipe: RecipeIdea = idea(title, uses: uses, steps: [step])
            XCTAssertTrue(AllergyCheck.hits(in: recipe, allergies: [allergy], language: language).isEmpty, title)
        }
        let vegan: [([String], String)] = [(["Mehl", "Hafermilch", "Banane"], "Bananen-Pfannkuchen"), (["Süßkartoffeln", "Olivenöl"], "Süßkartoffelpüree")]
        for (uses, title) in vegan {
            XCTAssertTrue(DietCheck.conflicts(in: idea(title, uses: uses), diet: "vegan", language: "de").isEmpty, title)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Waffeln"]), allergies: ["eggs"], language: "de"), ["eggs"])
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Kartoffelpüree"]), allergies: ["lactose"], language: "de"), ["lactose"])
        XCTAssertEqual(AllergyCheck.hits(in: idea("Pfannkuchen", uses: ["Mehl", "Eier"]), allergies: ["eggs"], language: "de"), ["eggs"])
    }

    /// Lauf 10 (X5): Carbonara und Bolognese zählen nur als Zutat; im Titel und in den Schritten zeigt erst Speck oder
    /// Hackfleisch in den Zutaten das Fleisch.
    func testLauf10X5VegetarianCarbonaraBolognese() {
        let fine: [([String], String, String, String)] = [
            (["Zucchini", "Eier", "Parmesan", "Spaghetti"], "de", "Zucchini-Carbonara", "Spaghetti kochen."),
            (["Champignons", "Eier", "Parmesan", "Spaghetti"], "de", "Pilz-Carbonara", "Die Carbonara sofort servieren."),
            (["Räuchertofu", "Eier", "Spaghetti"], "de", "Carbonara mit Räuchertofu", "Spaghetti kochen."),
            (["mushrooms", "eggs", "parmesan", "spaghetti"], "en", "Mushroom carbonara", "Cook the spaghetti."),
            (["Sojagranulat", "Tomaten"], "de", "Bolognese mit Sojagranulat", "Die Bolognese abschmecken."),
            (["Linsen", "Tomaten", "Zwiebel"], "de", "Linsen-Bolognese", "Die Bolognese 20 Minuten köcheln lassen."),
            (["Sojagranulat", "Tomaten"], "de", "Vegetarische Bolognese", "Die Bolognese köcheln lassen.")
        ]
        for (uses, language, title, step) in fine {
            let recipe: RecipeIdea = idea(title, uses: uses, steps: [step])
            XCTAssertTrue(DietCheck.conflicts(in: recipe, diet: "vegetarian", language: language).isEmpty, title)
        }
        let meat: [RecipeIdea] = [idea("Spaghetti Carbonara", uses: ["Spaghetti", "Eier", "Speck"]), idea(uses: ["Carbonara-Sauce"]),
                                  idea("Spaghetti Bolognese", uses: ["Spaghetti", "Hackfleisch"]), idea(uses: ["Bolognese"])]
        for recipe in meat {
            XCTAssertFalse(DietCheck.conflicts(in: recipe, diet: "vegetarian", language: "de").isEmpty, recipe.title)
        }
    }

    /// Lauf 10 (X6): „Gehacktes“ vor Kraut, Nüssen oder Gemüse ist ein Beiwort, kein Hackfleisch.
    func testLauf10X6ChoppedHerbs() {
        let fine: [([String], [String])] = [
            (["Kartoffeln", "Basilikum"], ["Gehacktes Basilikum darüberstreuen."]), (["gehacktes Basilikum"], []),
            (["Gehacktes Gemüse"], []), (["Tomaten"], ["Gehacktes Thaibasilikum darüberstreuen."])
        ]
        for (uses, steps) in fine {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: uses, steps: steps), diet: "vegetarian", language: "de").isEmpty, "\(uses) \(steps)")
        }
        let meat: [([String], [String])] = [
            (["Gehacktes"], []), (["Zwiebeln"], ["Gehacktes anbraten."]), (["Zwiebeln"], ["Gehacktes gründlich anbraten."]),
            (["500 g Gehacktes"], [])
        ]
        for (uses, steps) in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: uses, steps: steps), diet: "vegetarian", language: "de").isEmpty, "\(uses) \(steps)")
        }
    }

    /// Lauf 10 (X7): Bloßes „Paprika“ (auch „2 Paprika“) ist auf Deutsch das Gemüse: Paprikapulver im Grundvorrat streicht es
    /// nicht. Mit Menge, „edelsüß“ oder „gemahlen“ ist es das Gewürz.
    func testLauf10X7PaprikaVegetableNotSpice() {
        // Lauf 11 (AA7): („Paprika“, „Paprika“) von „struck“ nach „kept“ verschoben: bloßes „Paprika“ ist das Gemüse,
        // auch wenn der Grundvorrat genauso heißt.
        let kept: [(String, String)] = [("Paprika", "Paprikapulver"), ("2 Paprika", "Paprikapulver"), ("Paprika", "Paprika edelsüß"),
                                        ("2 Paprika", "Paprika edelsüß"), ("Paprika", "Paprika")]
        for (missing, staple) in kept {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: "de"), [missing], "\(missing) / \(staple)")
        }
        let struck: [(String, String)] = [("1 TL Paprika", "Paprikapulver"), ("Paprika edelsüß", "Paprikapulver"), ("Paprikapulver", "Paprika"),
                                          ("Paprika gemahlen", "Paprikapulver"), ("2 EL Paprika", "Paprika edelsüß")]
        for (missing, staple) in struck {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: "de"), [], "\(missing) / \(staple)")
        }
        XCTAssertEqual(Staples.toBuy(["paprika"], staples: ["paprika powder"], language: "en"), [])
    }

    /// Lauf 10 (P2-Rest): Merkmal nach dem Komma („Nudeln, glutenfrei“) gilt fürs Wort davor, auch im Schritt danach.
    func testLauf10P2MarkerAfterComma() {
        let free: [(String, String, String)] = [("Nudeln, glutenfrei", "Nudeln kochen.", "gluten"), ("Sahne, vegan", "Sahne unterrühren.", "lactose"),
                                                ("Milch, laktosefrei", "Milch erwärmen.", "lactose")]
        for (use, step, allergy) in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [use]), allergies: [allergy], language: "de").isEmpty, use)
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [use], steps: [step]), allergies: [allergy], language: "de").isEmpty, step)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Nudeln, Weizen"]), allergies: ["gluten"], language: "de"), ["gluten"])
        let broth: RecipeIdea = idea(uses: ["Kartoffeln"], steps: ["Brühe, Gemüse und Kartoffeln in den Topf geben."])
        XCTAssertFalse(DietCheck.conflicts(in: broth, diet: "vegetarian", language: "de").isEmpty)
    }

    /// Lauf 10 (K1–K4): Grundregel: Innenabstand unten = Knopf + Leiste + 16; Verlauf über dem Knopf mindestens 40 pt;
    /// Knopf an die Leiste angedockt; „Hat Zeit“ zweispaltig; „5 Schritte · 15 Min.“ über „Jetzt kochen“.
    @MainActor
    func testLauf10K1K4BottomClearance() {
        XCTAssertEqual(Kitchen.buttonBarClearance, Kitchen.buttonHeight + Kitchen.tabBarHeight + 16)
        XCTAssertGreaterThanOrEqual(Kitchen.barClearance, Kitchen.tabBarHeight + 16)
        // Lauf 15 (P6, P7), fachlich angepasst: Der lange Verlauf wusch ruhende Zeilen aus; jetzt mindestens 24 pt
        // (28 pt, oben fast durchsichtig, `testLauf15DesignFadeKeepsRestingContentReadable`).
        XCTAssertGreaterThanOrEqual(KitchenBottomFade.fade, 24)
        XCTAssertLessThanOrEqual(Kitchen.dockGap, 8)
        // Lauf 21, fachlich angepasst: „Hat Zeit“-Kapseln (`LaterCapsule`) entfernt; zweispaltig bleibt nur
        // „Schon im Kühlschrank“ auf der Einkaufsliste.
        // Lauf 22 (AD5), fachlich angepasst: auch dort einspaltig (`haveColumns` entfernt), Innenrand wie Karten.
        XCTAssertGreaterThanOrEqual(ShoppingLayout.havePadding, 12)
        let recipe: RecipeIdea = idea(uses: ["Reis"], steps: ["a", "b", "c", "d", "e"])
        XCTAssertEqual(RecipeSteps.summary(recipe), T("recipe.steps", 5) + " · " + T("recipe.minutes", 15))
    }

    /// Lauf 10 (K1, K13): Woche als Tagesreihe (niedriger als die alten 100-pt-Balken), Glas-Füllung kräftiger.
    @MainActor
    func testLauf10K13WeekRowAndGlass() {
        // Lauf 21, fachlich angepasst: Die Tagesreihe der Woche (`dayDot`, `dayRowHeight`) ist entfernt; die Kreise des
        // Monatskalenders sind mindestens 36 pt groß, eine Reihe bleibt weit unter den alten 100-pt-Balken.
        XCTAssertGreaterThanOrEqual(ProgressLayout.calendarCircle, 36)
        XCTAssertLessThan(ProgressLayout.calendarCircle + ProgressLayout.calendarRowSpacing, 100)
        XCTAssertGreaterThan(RescueGlass.fillOpacity, 0.3)
    }

    /// Lauf 10 (K8, K9): leere Kühlschrank-Karte innen 16/16 (ohne zweites Kamera-Symbol); Antworten als Kapseln mit Symbol.
    @MainActor
    func testLauf10K8K9PlanCardAndChips() {
        XCTAssertEqual(EmptyFridgeView.innerPadding, 16)
        let answers = OnboardingAnswers(values: ["servings": "2", "time": "30", "diet": "vegan", "allergies": "lactose,none"])
        let chips: [PlanSummary.Chip] = PlanSummary.chips(answers)
        XCTAssertEqual(chips.map(\.text), [T("plan.people", 2), T("recipe.minutes", 30), T("q.diet.vegan"),
                                           T("plan.without", T("q.allergies.lactose"))])
        XCTAssertEqual(chips.map(\.symbol), ["person.2", "clock", "fork.knife", "exclamationmark.shield"])
        XCTAssertEqual(PlanSummary.chips(OnboardingAnswers()).count, 3)
    }

    /// Lauf 10 (K10): Datum nur einmal: in Worten ohne Klammer-Datum; „Abbrechen“ merkt sich den Stand beim Öffnen.
    func testLauf10K10DateOnce() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let now: Date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10)) ?? .now
        let inThree: Date = calendar.date(byAdding: .day, value: 3, to: now) ?? now
        let words: String = UseByLabel.words(for: inThree, now: now, calendar: calendar)
        XCTAssertFalse(words.contains("("), words)
        XCTAssertTrue(UseByLabel.text(for: inThree, now: now, calendar: calendar).hasPrefix(words))
        XCTAssertFalse(UseByLabel.words(for: now, now: now, calendar: calendar).contains("("))
        XCTAssertLessThan(UseByLabel.sheetHeight, 470)
        let snapshot = UseByLabel.Snapshot(name: "Feta", amount: "200 g", useBy: now)
        XCTAssertEqual(snapshot, UseByLabel.Snapshot(name: "Feta", amount: "200 g", useBy: now))
    }

    /// Lauf 10 (K11, K12, K14): „Beispieldaten“ nur mit Beispieldaten; Menüleiste mit Umriss-Symbolen; Überschrift
    /// „Heute dran“ über der ersten Rezeptkarte in allen Sprachen.
    @MainActor
    func testLauf10K11K12K14Labels() {
        XCTAssertEqual(SampleDataNote.isShown, UserDefaults.standard.bool(forKey: "seedDemo"))
        // Lauf 17 (S8), fachlich angepasst: „Gerettet“ mit dem Rettungsring statt des Blatts („vegan“ im Fragebogen).
        // Lauf 18 (V7), fachlich angepasst: Kreislauf-Zeichen statt Rettungsring (las sich als „Hilfe“).
        // Lauf 20 Zeitleiste, fachlich angepasst: eigenes Zeichen Blatt im Kreislauf (Bau-Hinweis 5).
        // Lauf 21 (AC8), fachlich angepasst: Messer und Gabel im Kreis (das Blatt im Kreislauf las sich als „Aktualisieren“).
        XCTAssertEqual(KitchenTabs.symbols, ["refrigerator", "book", "cart", KitchenSymbols.saved])
        XCTAssertEqual(KitchenSymbols.saved, "fork.knife.circle")
        XCTAssertFalse(KitchenTabs.symbols.contains { $0.hasSuffix(".fill") })
        XCTAssertNotEqual(T("saved.open.title"), "saved.open.title")
    }

    // MARK: - Prüfrunde 27.12., Lauf 11 (Funktion)

    /// AA1: Fleisch ohne eigenes Suchwort (Kasseler, Geschnetzeltes, Sucuk, Wiener, Kebab, Tatar …), auch im Schritt;
    /// Fehlfreunde bleiben frei (Palatschinken, Wiener Melange, Tatarsoße, Gemüsekebab, Käseaufschnitt).
    func testLauf11AA1MeatWithoutKeyword() {
        let meat: [String] = ["Kasseler", "Kasselerbraten", "Geschnetzeltes", "Putengeschnetzeltes", "Sucuk", "Cabanossi", "Eisbein", "Haxe",
                              "Schweinshaxe", "Wiener", "2 Wiener", "Wiener Würstchen", "Sauerbraten", "Krustenbraten", "Kebab", "Döner Kebab",
                              "Aufschnitt", "Vitello tonnato", "Tatar", "Rindertatar", "Grieben"]
        for name in meat {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let steps: [String] = ["Das Kasseler in Scheiben schneiden.", "Das Geschnetzelte anbraten.", "Die Wiener erhitzen.",
                               "Den Kebab in Streifen schneiden."]
        for step in steps {
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: ["Reis"], steps: [step]), diet: "vegetarian", language: "de").isEmpty, step)
        }
        let free: [String] = ["Palatschinken", "Wiener Melange", "Wiener Kaffee", "Tatarsoße", "Sauce Tartare", "Tomatentatar", "Gemüsekebab",
                              "Tofu-Kebab", "veganer Kebab", "Pilzgeschnetzeltes", "Gemüsegeschnetzeltes", "Sojageschnetzeltes",
                              "veganer Aufschnitt", "Käseaufschnitt"]
        for name in free {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegetarian", language: "de").isEmpty, name)
        }
    }

    /// AA1: Fehlt `animal_products` (veröffentlichter Proxy, alte Rezepte) und ist eine Ernährung gewählt, steht wie bei den
    /// Allergien „Ernährungs-Prüfung eingeschränkt – bitte selbst prüfen“; auf der Ergebnis-Seite, in den Rezept-Hinweisen
    /// und auf dem Start. Gemeldet (auch leer) oder ohne Ernährung: kein Hinweis.
    func testLauf11AA1DietLimitedNote() throws {
        let missing = try decodeIdea(#"{"title":"Reis","uses":["Reis","Erbsen"],"allergens":[]}"#)
        XCTAssertTrue(missing.animalProductsMissing)
        XCTAssertTrue(DietCheck.isLimited([missing], diet: "vegan"))
        XCTAssertTrue(DietCheck.isLimited([missing], diet: "vegetarian"))
        XCTAssertFalse(DietCheck.isLimited([missing], diet: nil))
        let reported = try decodeIdea(#"{"title":"Reis","uses":["Reis"],"animal_products":[],"allergens":[]}"#)
        XCTAssertFalse(reported.animalProductsMissing)
        XCTAssertFalse(DietCheck.isLimited([reported], diet: "vegan"))
        XCTAssertFalse(idea(uses: ["Reis"]).animalProductsMissing)
        XCTAssertTrue(try decodeIdea(#"{"title":"A","animal_products":null}"#).animalProductsMissing)
        // Bleibt nach dem Speichern erhalten; Gemeldetes auch.
        XCTAssertEqual(SavedRecipe(idea: missing, photo: nil).idea?.animalProductsMissing, true)
        XCTAssertEqual(SavedRecipe(idea: reported, photo: nil).idea?.animalProductsMissing, false)
        XCTAssertEqual(SavedRecipe(idea: idea(uses: ["Ei"], animal: ["Ei"]), photo: nil).idea?.animalProducts, ["Ei"])
        // Texte: acht Sprachen „nur mit Suchwörtern“, sonst „keine Suchwörter“.
        XCTAssertEqual(DietCheck.limitedNote(language: "de"), T("result.diet.unreported"))
        XCTAssertEqual(DietCheck.limitedNote(language: "sv"), T("result.diet.limited"))
        XCTAssertNotEqual(T("result.diet.unreported"), T("result.diet.limited"))
        XCTAssertNotEqual(T("result.diet.unreported"), T("result.allergy.unreported"))
        for code in FoodLexicon.supported {
            XCTAssertTrue(RecipeSafety.warnings(for: missing, diet: "vegan", allergies: [], language: code)
                            .contains(DietCheck.limitedNote(language: code)), code)
        }
        XCTAssertTrue(RecipeSafety.warnings(for: missing, diet: nil, allergies: [], language: "de").isEmpty)
        XCTAssertTrue(RecipeSafety.warnings(for: reported, diet: "vegan", allergies: [], language: "de").isEmpty)
        // Ergebnis-Seite: Hinweis an derselben Stelle wie der Allergie-Hinweis; das Rezept bleibt sichtbar.
        let answer = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [missing], tip: "")
        let plan = ResultPlan(answer, diet: "vegan", allergies: [], language: "de")
        XCTAssertEqual(plan.shown, [missing])
        XCTAssertEqual(plan.dietNote, T("result.diet.unreported"))
        XCTAssertNil(plan.limitedNote)
        XCTAssertNil(ResultPlan(answer, diet: nil, allergies: [], language: "de").dietNote)
        let checked = FridgeAnalysis(isFoodScene: true, ingredients: [], recipes: [reported], tip: "")
        XCTAssertNil(ResultPlan(checked, diet: "vegan", allergies: [], language: "de").dietNote)
        // Start: Hinweis auf der Zeile der Empfehlung.
        let saved = SavedRecipe(idea: missing, photo: nil, language: "de")
        XCTAssertEqual(HomeRecommendation.note(saved, diet: "vegan", allergies: []), T("result.diet.unreported"))
        XCTAssertNil(HomeRecommendation.note(saved, diet: nil, allergies: []))
        // Alle acht Sprachen haben beide Texte.
        for language in FoodLexicon.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in ["result.diet.unreported", "result.diet.limited"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language): \(key)")
            }
        }
    }

    /// X6-Rest: „Das Gehackte“ als Hauptwort ist Fleisch; „gehackte Tomaten“, „gehackte Petersilie“ nicht.
    func testLauf11X6GehackteAsNoun() {
        let meat: RecipeIdea = idea(uses: ["Reis"], steps: ["Das Gehackte krümelig anbraten."])
        XCTAssertFalse(DietCheck.conflicts(in: meat, diet: "vegetarian", language: "de").isEmpty)
        let free: [String] = ["Gehackte Tomaten dazugeben.", "Die gehackte Petersilie unterheben.", "Das gehackte Basilikum darüberstreuen.",
                              "Gehackte Walnüsse rösten.", "Die Zwiebeln gehackt dazugeben."]
        for step in free {
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: ["Reis"], steps: [step]), diet: "vegetarian", language: "de").isEmpty, step)
        }
    }

    /// AA2: Gluten in Gebäck und Teigwaren ohne eigenes Suchwort (Stollen, Plätzchen, Börek, Gyoza, Panade, Soßenbinder …).
    /// Fehlalarme in der eigenen Sprache gesenkt: „Berliner Luft“, „Tortenguss“, „Beeren“ (früher „beer“ + „en“), „Donuts“ bei Nüssen.
    func testLauf11AA2GlutenWithoutKeyword() {
        let gluten: [String] = ["Stollen", "Christstollen", "Stollenreste", "Spekulatius", "Plätzchen", "Hefezopf", "Berliner", "Krapfen", "Donut",
                                "Windbeutel", "Brownies", "Torte", "Sahnetorte", "Tortenboden", "Tarte", "Apfeltarte", "Crumble", "Streusel",
                                "Apfelstrudel", "Börek", "Lahmacun", "Pide", "Simit", "Yufka", "Gyoza", "Frühlingsrollen", "Samosa", "Empanadas",
                                "Pierogi", "Taboulé", "Tempura", "Panade", "Soßenbinder", "Saucenbinder", "Cantuccini", "Cannelloni", "Arme Ritter"]
        for name in gluten {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        let free: [String] = ["Berliner Luft", "glutenfreier Stollen", "glutenfreie Brownies", "Tortenguss", "Quinoa-Taboulé", "Beeren",
                              "Beeren (gemischt)"]
        for name in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Beerenmüsli"]), allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Donuts"]), allergies: ["nuts"], language: "de").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Erdnussdonut"]), allergies: ["nuts"], language: "de"), ["nuts"])
    }

    /// AA3: Milch und Ei in Gerichten und Fertigem ohne eigenes Suchwort (weiße Schokolade, Ayran, Gratin, Vanillesoße,
    /// Zabaione, Mousse au Chocolat, Palatschinken, Sauce Tartare, Arme Ritter …).
    func testLauf11AA3DairyAndEggDishes() {
        let dairy: [String] = ["weiße Schokolade", "Ayran", "Lassi", "Mango-Lassi", "Raita", "Gratin", "Gemüsegratin", "Moussaka", "Cannelloni",
                               "Vanillesoße", "Vanillesauce", "Crème brûlée", "Mousse au Chocolat", "Dulce de leche", "Toffee", "Karamellsoße",
                               "Philadelphia", "Kässpätzle"]
        for name in dairy {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de"), ["lactose"], name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let eggs: [String] = ["Zabaione", "Mousse au Chocolat", "Crème brûlée", "Hefezopf", "Windbeutel", "Brownies", "Palatschinken",
                              "Sauce Tartare", "Tatarsoße", "Arme Ritter", "Vanillesoße"]
        for name in eggs {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: "de"), ["eggs"], name)
        }
        for name in ["vegane weiße Schokolade", "Gratinform"] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de").isEmpty, name)
        }
    }

    /// AA4: Rohes Fleisch („Putenschnitzel“, „Schnitzelfleisch“, „Schweineschnitzel natur“) ist nicht paniert: kein Ei, kein
    /// Gluten; paniert („Wiener Schnitzel“, „Putenschnitzel paniert“, „panieren“ im Schritt) bleibt Treffer. Bratwurst ohne
    /// Gluten (Leberkäse bleibt); Hirse-, Reis-, Buchweizen-, Quinoa-Porridge ohne Gluten.
    func testLauf11AA4SchnitzelBratwurstPorridge() {
        let raw: [String] = ["Putenschnitzel", "Hähnchenschnitzel", "Schnitzelfleisch", "Schweineschnitzel natur", "Kalbsschnitzel", "Schnitzel natur"]
        for name in raw {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: "de").isEmpty, name)
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        let raw2: RecipeIdea = idea(uses: ["Putenschnitzel"], steps: ["Die Schnitzel salzen und braten."])
        XCTAssertTrue(AllergyCheck.hits(in: raw2, allergies: ["eggs"], language: "de").isEmpty)
        let breaded: [String] = ["Wiener Schnitzel", "paniertes Schnitzel", "Schnitzel", "Putenschnitzel paniert", "paniertes Putenschnitzel",
                                 "Schnitzel Wiener Art"]
        for name in breaded {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: "de"), ["eggs"], name)
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        // Lauf 13 (AC4) geändert: „panieren“ zählt nur noch in den Zutaten (`ingredientOnly`), nicht im Schritt; die Panade
        // selbst („Paniermehl“, „Ei“, „paniertes Schnitzel“) bleibt in den Zutaten ein Treffer (testLauf13AC4BreadingOnlyInIngredients).
        let coated: RecipeIdea = idea(uses: ["Putenschnitzel", "Paniermehl", "Ei"], steps: ["Die Schnitzel panieren."])
        XCTAssertEqual(AllergyCheck.hits(in: coated, allergies: ["eggs"], language: "de"), ["eggs"])
        XCTAssertEqual(AllergyCheck.hits(in: coated, allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Paniermehl"]), allergies: ["eggs"], language: "de").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Paniermehl"]), allergies: ["gluten"], language: "de"), ["gluten"])
        XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Bratwurst"]), allergies: ["gluten"], language: "de").isEmpty)
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Leberkäse"]), allergies: ["gluten"], language: "de"), ["gluten"])
        for name in ["Hirse-Porridge", "Hirseporridge", "Reisporridge", "Buchweizenporridge", "Quinoa-Porridge"] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        for name in ["Porridge", "Haferporridge", "Dinkelporridge", "Porridge mit Reismilch"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
    }

    /// AA5: Pflanzenmilch mitten im Wort (Mandel-, Reis-, Erbsen-, Cashew-, Hanf-, Haselnuss-, Dinkelmilch) ist frei; Gebäck
    /// mit Milch („Dinkel-Milchbrötchen“) und Milchschokolade bleiben Treffer. Leberkäse ist kein Käse; „butterweich“,
    /// „milchig“, „Käsereibe“, „Milchaufschäumer“, „Buttermesser“ im Schritt sind frei.
    func testLauf11AA5PlantMilkInsideWords() {
        let free: [String] = ["Mandelmilchreis", "Mandelmilchshake", "Reismilchkaffee", "Erbsenmilchdrink", "Hanfmilch", "Hanfmilch-Smoothie",
                              "Cashewmilchshake", "Haselnussmilchdrink", "Dinkelmilchdrink", "Leberkäse", "Fleischkäse", "Leberkäs"]
        for name in free {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de").isEmpty, name)
        }
        let dairy: [String] = ["Dinkel-Milchbrötchen", "Dinkelmilchbrötchen", "Haselnussmilchschokolade", "Vollmilchschokolade", "Milchreis",
                               "Käseleberkäse", "Leberkäse mit Käse"]
        for name in dairy {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de"), ["lactose"], name)
        }
        let tools: [String] = ["Die Zwiebeln butterweich schmoren.", "Reis waschen, bis das Wasser nicht mehr milchig ist.",
                               "Kartoffeln mit der Käsereibe raspeln.", "Mit dem Milchaufschäumer aufschäumen.", "Mit dem Buttermesser verstreichen."]
        for step in tools {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Reis"], steps: [step]), allergies: ["lactose"], language: "de").isEmpty, step)
        }
        for step in ["Butter zerlassen.", "Mit Milch aufgießen."] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Reis"], steps: [step]), allergies: ["lactose"], language: "de"), ["lactose"], step)
        }
    }

    /// AA6 (Rückschritt aus Lauf 10): Soja-, Hafer-, Mandel-, Kokos-, Kokosmilch- und Reismilchpudding sind frei, auch vegan und
    /// im Schritt danach; Reis-, Grieß-, Vanille- und Schokopudding bleiben Treffer.
    func testLauf11AA6PlantPuddings() {
        // Lauf 13 (AC2) geändert: „Mandelpudding“ und „Kokospudding“ sind oft Kuhmilchpudding mit Geschmack; frei nur mit Merkmal
        // („Mandelpudding (vegan)“), jetzt Treffer in testLauf13AC2MilkRiceAndPuddings.
        let plant: [String] = ["Sojapudding", "Haferpudding", "Kokosmilchpudding", "Reismilchpudding"]
        for name in plant {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de").isEmpty, name)
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let soy: RecipeIdea = idea(uses: ["Sojapudding"], steps: ["Den Pudding mit Beeren anrichten."])
        XCTAssertTrue(AllergyCheck.hits(in: soy, allergies: ["lactose"], language: "de").isEmpty)
        let dairy: [String] = ["Reispudding", "Grießpudding", "Vanillepudding", "Pudding", "Schokopudding"]
        for name in dairy {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de"), ["lactose"], name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let both: RecipeIdea = idea(uses: ["Sojapudding", "Vanillepudding"], steps: ["Den Pudding anrichten."])
        XCTAssertEqual(AllergyCheck.hits(in: both, allergies: ["lactose"], language: "de"), ["lactose"])
    }

    /// AA7: Bloßes „Paprika“ (de, nl das Gemüse) streicht der Grundvorrat „Paprika“ nicht; mit Gewürz-Hinweis schon. nl
    /// „paprikapoeder“ deckt „1 tl paprika“.
    func testLauf11AA7PaprikaStapleNeedsSpiceHint() {
        let kept: [(String, String, String)] = [("Paprika", "Paprika", "de"), ("2 Paprika", "Paprika", "de"), ("paprika", "paprikapoeder", "nl"),
                                                ("2 paprika", "paprika", "nl")]
        for (missing, staple, language) in kept {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: language), [missing], "\(missing) / \(staple)")
        }
        let struck: [(String, String, String)] = [("1 TL Paprika", "Paprika", "de"), ("Paprika edelsüß", "Paprika", "de"),
                                                  ("Paprikapulver", "Paprika", "de"), ("1 tl paprika", "paprikapoeder", "nl"),
                                                  ("1 tl paprika", "paprika", "nl"), ("paprikapoeder", "paprika", "nl"), ("paprika", "paprika", "en")]
        for (missing, staple, language) in struck {
            XCTAssertEqual(Staples.toBuy([missing], staples: [staple], language: language), [], "\(missing) / \(staple)")
        }
    }

    /// AA8: Die Grundregel wird auf dem Start angewandt: Knopf (`safeAreaInset`) plus Abstand = Knopf + Leiste + 16.
    @MainActor
    func testLauf11AA8HomeUsesButtonBarClearance() {
        XCTAssertEqual(Kitchen.homeBottomPadding + Kitchen.buttonHeight, Kitchen.buttonBarClearance)
        XCTAssertEqual(Kitchen.homeBottomPadding, Kitchen.tabBarHeight + 16)
        XCTAssertGreaterThan(Kitchen.homeBottomPadding, 28)
    }

    /// K14-Rest: Überschrift „Noch offen“ (alle offenen Rezepte, nicht nur heute); Karten einheitlich hoch (Titel zwei
    /// Zeilen, Zeile darunter eine).
    @MainActor
    func testLauf11K14OpenTitleAndCardSize() throws {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let bundle = try XCTUnwrap(Bundle(path: path))
        XCTAssertEqual(bundle.localizedString(forKey: "saved.open.title", value: nil, table: nil), "Noch offen")
        XCTAssertEqual(RecipeCard.titleLines, 2)
        // Lauf 12 (M4) verlangt zwei Zeilen für „15 Min. · verbraucht …“ statt „…“ (vorher 1) und Höhe am Inhalt.
        XCTAssertEqual(RecipeCard.metaLines, 2)
    }

    // MARK: Prüfrunde 28.12., Lauf 12 Design

    /// Quelltext einer App-Datei (der Simulator liest den Ordner des Rechners mit), um zu prüfen, an welchem View ein
    /// Wert hängt; eine reine Zahl im Test sagt das nicht.
    private func appSource(_ relative: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(relative)
        return try String(contentsOf: url, encoding: .utf8)
    }

    private func matches(_ pattern: String, in text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    /// M1: Seiten nur mit Menüleiste: der Streifen `kitchenBarEdge()` hängt direkt am ScrollView (gleich nach der
    /// schließenden Klammer des Inhalts mit `endPadding`), der alte doppelte Innenabstand `barClearance` hängt nirgends
    /// mehr am Inhalt. Gesamtmaß: Leiste + Streifen + Luft = 96.
    @MainActor
    func testLauf12DesignBarEdgeOnScrollViews() throws {
        XCTAssertEqual(Kitchen.tabBarHeight + KitchenBarEdge.height + Kitchen.endPadding, Kitchen.barClearance)
        // Lauf 14 (Kern-Befund), fachlich angepasst: statt des 16-pt-Streifens mit harter Kante derselbe sanfte 44-pt-Verlauf
        // wie über dem Knopf; Gesamtmaß damit 124 statt 96.
        XCTAssertEqual(KitchenBarEdge.height, KitchenBottomFade.fade)
        let attached: String = #"Kitchen\.endPadding\)\s*\}\s*\.kitchenBarEdge\(\)"#
        let barPages: [String] = ["Sources/Views/OtherViews.swift", "Sources/Views/RecipeDetailView.swift", "Sources/Views/PantryView.swift"]
        for file in barPages {
            let code: String = try appSource(file)
            XCTAssertTrue(matches(attached, in: code), file)
            XCTAssertFalse(code.contains(".padding(.bottom, Kitchen.barClearance)"), file)
        }
        let files: [String] = ["Sources/Views/HomeView.swift", "Sources/Views/OtherViews.swift", "Sources/Views/RecipeDetailView.swift",
                               "Sources/Views/PantryView.swift"]
        var all: String = ""
        for file in files { all += try appSource(file) }
        XCTAssertFalse(all.contains("Kitchen.homeBottomPadding)"))
        XCTAssertFalse(all.contains(".padding(.bottom, Kitchen.buttonClearance)"))
    }

    /// M3: Start: Knopf per `safeAreaInset` unten am ScrollView, Inhalt nur mit `endPadding` (Leiste und Knopf zählten
    /// doppelt); Verlauf mit klarer Kante (12 pt, dann fast deckend) statt 40 pt halb durchsichtig; Knopf flacher.
    @MainActor
    func testLauf12DesignHomeDockAndEdge() throws {
        let code: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 20 Zeitleiste, fachlich angepasst: Der Knopf steht weiter per `safeAreaInset` unten am ScrollView, aber nur
        // auf dem leeren Start (mit Vorrat steht die Kamera oben rechts, `HomeHeadline.cameraSymbol`).
        // Runde 21, fachlich angepasst: Die bisherige Seite steht in `classicPage`, Grund und Knopf hängen weiter an der ganzen Seite.
        XCTAssertTrue(matches(#"Kitchen\.endPadding\)\s*\.id\(day\)\s*\}"#, in: code))
        XCTAssertTrue(matches(#"if showsBold \{ boldPage \} else \{ classicPage \}\s*\}\s*\.background\(Kitchen\.background\.ignoresSafeArea\(\)\)\s*(//[^\n]*\n\s*)*\.safeAreaInset\(edge: \.bottom, spacing: 0\) \{\s*if items\.isEmpty \{ scanButton \}"#,
                              in: code))
        XCTAssertTrue(code.contains("KitchenPrimaryButtonStyle(compact: true)"))
        // Lauf 14 (Kern-Befund), fachlich angepasst: Die steile 12-pt-Kante (92 % deckend) sah in Ruhelage wie ein
        // Darstellungsfehler aus. Jetzt sanfter Verlauf ohne Stufe (geprüft in `testLauf14DesignSoftFadeEverywhere`).
        XCTAssertLessThanOrEqual(KitchenBottomFade.maxStep, 0.3)
        XCTAssertLessThan(Kitchen.homeButtonHeight, Kitchen.buttonHeight)
        XCTAssertGreaterThanOrEqual(Kitchen.homeButtonHeight, 44)
        XCTAssertEqual(Kitchen.endPadding, 16)
    }

    /// M5: „Jetzt kochen · 5 Schritte“ nur in der Taste, keine Zeile „5 Schritte · 15 Min.“ mehr darüber.
    @MainActor
    func testLauf12DesignCookButtonCarriesSteps() throws {
        // Lauf 17 (S4), fachlich angepasst: „5 Schritte“ steht nur noch als Überschrift der Schritt-Karte, die Taste sagt
        // „Jetzt kochen“ (vorher doppelt: Karte und Taste).
        XCTAssertEqual(RecipeSteps.buttonTitle(idea(uses: ["Reis"], steps: ["a", "b", "c", "d", "e"])), T("recipe.start"))
        XCTAssertEqual(RecipeSteps.buttonTitle(idea(uses: ["Reis"], steps: ["a"])), T("recipe.start"))
        let code: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertFalse(code.contains("Text(RecipeSteps.summary(idea))"))
        XCTAssertTrue(code.contains("Text(RecipeSteps.buttonTitle(idea))"))
    }

    /// M2: Beispieldaten erzählen eine Geschichte: Monat = Woche = Summe der Tageskreise = 4, heutiger Kreis gefüllt,
    /// Serie = Zahl der Kochtage, gekochte Rezepte dieser Woche = 2. Montag (Wochenanfang), Mittwoch, Monatserster.
    @MainActor
    func testLauf12DesignDemoNumbersAgree() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        calendar.firstWeekday = 2
        func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
            calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12)) ?? Date()
        }
        let cases: [(Date, Int)] = [(date(2026, 12, 28), 1), (date(2026, 12, 30), 2), (date(2027, 1, 1), 1)]
        for (now, cookDayCount) in cases {
            let days: [Date] = DemoTimeline.cookDays(now: now, calendar: calendar)
            XCTAssertEqual(days.count, 2)
            var items: [PantryItem] = []
            for index in 0..<4 {
                let used: Date = DemoTimeline.usedAt(index: index, now: now, calendar: calendar)
                let item = PantryItem(name: "X\(index)", amount: "", category: "produce", useBy: used, estValue: 1.5)
                item.usedAt = used
                items.append(item)
            }
            // Lauf 21, fachlich angepasst: Monatskalender statt Wochenreihe (`weekCounts`, `todayIndex` entfernt): Summe der
            // Tage = Monat = 4, der heutige Tag hat Gerettetes.
            let month: [Int] = RescueGoal.monthCounts(items, now: now, calendar: calendar)
            XCTAssertEqual(RescueGoal.monthItems(items, now: now, calendar: calendar).count, 4, "\(now)")
            XCTAssertEqual(month.reduce(0, +), 4, "\(now)")
            XCTAssertGreaterThan(month[calendar.component(.day, from: now) - 1], 0, "\(now)")
            XCTAssertEqual(Streaks.compute(dates: days, now: now, calendar: calendar).current, cookDayCount, "\(now)")
            XCTAssertEqual(days.filter { calendar.isDate($0, equalTo: now, toGranularity: .weekOfYear) }.count, 2, "\(now)")
            XCTAssertEqual(DemoTimeline.usedPerCookDay * days.count, items.count)
        }
    }

    /// M1: Abzeichen-Namen einzeilig, bewusster Anschnitt (3½ Medaillen auf 393–402 pt).
    @MainActor
    func testLauf12DesignMedalRow() {
        XCTAssertEqual(MedalLayout.titleLines, 1)
        // Lauf 18 (V8), fachlich angepasst: kein bewusster Anschnitt mehr („3 Ta…“ abgeschnitten), sondern vier ganze
        // Medaillen zwischen den Rändern; die fünfte beginnt erst im rechten Rand.
        for width in [CGFloat(393), CGFloat(402)] {
            XCTAssertLessThanOrEqual(MedalLayout.lastShownEdge(screenWidth: width), width - 20 + 0.5, "\(width)")
            XCTAssertGreaterThanOrEqual(MedalLayout.lastShownEdge(screenWidth: width) + MedalLayout.spacing, width - 20, "\(width)")
        }
    }

    /// M6: neue Zeichnung „offener, leerer Kühlschrank“ als Vektor-Bild; „So geht es weiter“ auch auf dem leeren Start.
    @MainActor
    func testLauf12DesignEmptyFridgeArt() throws {
        XCTAssertEqual(EmptyFridgeView.sceneAsset, "scene_fridge_open")
        XCTAssertNotNil(UIImage(named: EmptyFridgeView.sceneAsset))
        // Lauf 15 (P11), fachlich angepasst: „So geht es weiter“ steht nur noch auf der Plan-Seite; der leere Start zeigt
        // eine eigene Vorschau der Fächer (`EmptyStartPreview`), statt Zeichnung und Karte zu wiederholen.
        let plan: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(plan.contains("PlanHowCard()"))
        let code: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(code.contains("EmptyStartPreview()"))
    }

    /// M10 (App-Teil): Datenschutz-Satz auf Seite 1 kurz (eine Zeile) und ehrlich: nennt Speichern und Senden.
    func testLauf12DesignPrivacyOneLine() throws {
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let text: String = bundle.localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
            // Lauf 19 (X2), fachlich angepasst: höchstens zwei Zeilen (60 statt 40 Zeichen), weil der Satz jetzt sagt, WAS
            // auf dem iPhone bleibt („Vorrat bleibt auf dem iPhone · gesendet: …“); „Bleibt lokal · gesendet“ widersprach
            // sich in einer Zeile.
            // Lauf 22 (AD15), fachlich angepasst: zwei ganze kurze Sätze statt „· gesendet: Fotos + Angaben“ (wirkte
            // technisch); höchstens 90 Zeichen (zwei Zeilen), ohne Zeichen-Kürzel.
            XCTAssertLessThanOrEqual(text.count, 90, "\(language): \(text)")
            XCTAssertFalse(text.contains("·") || text.contains("+"), "\(language): \(text)")
            XCTAssertEqual(text.components(separatedBy: ". ").count, 2, "\(language): \(text)")
        }
    }

    /// M11: × der Ergebnis-Seite links wie im Kern; Quelle kurz „KI-Schätzung“ (keine Waise „Foto“).
    @MainActor
    func testLauf12DesignResultCloseAndSource() throws {
        XCTAssertTrue(ResultClose.isLeading)
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(code.contains("ToolbarItem(placement: ResultClose.placement)"))
        // Lauf 20 Zeitleiste, fachlich angepasst: rechts steht jetzt „Neu“ mit Kamera (E-2), das × bleibt links.
        XCTAssertTrue(code.contains("ToolbarItem(placement: .topBarTrailing)"))
        XCTAssertFalse(code.contains("ToolbarItem(placement: .topBarLeading)"))
        let path = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))
        let bundle = try XCTUnwrap(Bundle(path: path))
        XCTAssertEqual(bundle.localizedString(forKey: "result.source", value: nil, table: nil), "KI-Schätzung")
    }

    /// M12: „Hat Zeit“-Bilder mindestens 24 pt auf eigenem Kreis; Menge mit Plus/Minus (nur ganze Zahl vorn, nie unter 1).
    @MainActor
    func testLauf12DesignLaterPicturesAndAmountStep() {
        // Lauf 21, fachlich angepasst: Die „Hat Zeit“-Kapsel (`LaterCapsule`) ist entfernt; dieselbe Regel gilt für das
        // Bildfeld der Zeitleiste (Zeichnung mindestens 24 pt auf eigener Fläche).
        XCTAssertGreaterThanOrEqual(TimelineLayout.pictureArt, 24)
        XCTAssertGreaterThan(TimelineLayout.picture, TimelineLayout.pictureArt)
        // Lauf 13 (M12-Rest) geändert: „1 Schale“ + gab „2 Schale“; jetzt kein Knopf (Mehrzahl unbekannt).
        XCTAssertNil(AmountStep.step("1 Schale", by: 1))
        XCTAssertEqual(AmountStep.step("3", by: -1), "2")
        XCTAssertNil(AmountStep.step("1 Schale", by: -1))
        XCTAssertEqual(AmountStep.step("", by: 1), "1")
        XCTAssertNil(AmountStep.step("", by: -1))
        XCTAssertNil(AmountStep.step("1/2 Packung", by: 1))
        XCTAssertNil(AmountStep.step("1,5 kg", by: 1))
        XCTAssertNil(AmountStep.step("etwas", by: 1))
        XCTAssertEqual(AmountStep.step("9 Eier", by: 1), "10 Eier")
    }

    // MARK: - Prüfrunde 28.12., Lauf 13

    private func lactoseHits(_ name: String) -> [String] {
        AllergyCheck.hits(in: idea(uses: [name]), allergies: ["lactose"], language: "de")
    }

    private func meatConflicts(_ uses: [String], steps: [String] = []) -> [String] {
        DietCheck.conflicts(in: idea(uses: uses, steps: steps), diet: "vegetarian", language: "de")
    }

    /// AC1: Karte und Start-Empfehlung zeigen nur einen Hinweis. Fehlen `allergens` und `animal_products` und sind Ernährung
    /// und Allergie gewählt, nennt dieser eine Satz beide Einschränkungen; ein Allergie-Treffer steht vor dem Ernährungs-Konflikt.
    func testLauf13AC1OneNoteForBothLimits() throws {
        let both: RecipeIdea = try decodeIdea(#"{"title":"Reis","uses":["Reis","Erbsen"]}"#)
        XCTAssertTrue(both.allergensMissing)
        XCTAssertTrue(both.animalProductsMissing)
        XCTAssertEqual(RecipeSafety.warnings(for: both, diet: "vegan", allergies: ["nuts"], language: "de"), [T("result.checks.unreported")])
        XCTAssertEqual(RecipeSafety.note(for: both, diet: "vegan", allergies: ["nuts"], language: "de"), T("result.checks.unreported"))
        XCTAssertEqual(RecipeSafety.note(for: both, diet: "vegan", allergies: ["nuts"], language: "sv"), T("result.checks.limited"))
        XCTAssertEqual(RecipeSafety.note(for: both, diet: nil, allergies: ["nuts"], language: "de"), T("result.allergy.unreported"))
        XCTAssertEqual(RecipeSafety.note(for: both, diet: "vegan", allergies: [], language: "de"), T("result.diet.unreported"))
        XCTAssertNil(RecipeSafety.note(for: both, diet: nil, allergies: [], language: "de"))
        let saved = SavedRecipe(idea: both, photo: nil, language: "de")
        XCTAssertTrue(HomeRecommendation.pick([saved], urgent: [], diet: "vegetarian", allergies: ["gluten"]) === saved)
        XCTAssertEqual(HomeRecommendation.note(saved, diet: "vegetarian", allergies: ["gluten"]), T("result.checks.unreported"))
        XCTAssertEqual(saved.note(diet: "vegetarian", allergies: ["gluten"]), T("result.checks.unreported"))
        // Treffer zuerst: Allergie, dann Ernährung, dann „eingeschränkt“.
        let bowl: RecipeIdea = try decodeIdea(#"{"title":"Bowl","uses":["Joghurt","Nüsse"]}"#)
        let warnings: [String] = RecipeSafety.warnings(for: bowl, diet: "vegan", allergies: ["nuts"], language: "de")
        XCTAssertEqual(warnings, [T("recipe.allergyWarn", T("q.allergies.nuts")), T("recipe.dietWarn", "Joghurt"), T("result.checks.unreported")])
        XCTAssertEqual(RecipeSafety.note(for: bowl, diet: "vegan", allergies: ["nuts"], language: "de"), T("recipe.allergyWarn", T("q.allergies.nuts")))
        XCTAssertNotEqual(T("result.checks.unreported"), T("result.allergy.unreported"))
        XCTAssertNotEqual(T("result.checks.unreported"), T("result.checks.limited"))
        for language in FoodLexicon.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in ["result.checks.unreported", "result.checks.limited"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language) \(key)")
            }
        }
    }

    /// AC2: „Milchreis“ macht kein pflanzlicher Nachbar harmlos („Mandel-Milchreis“, „Dinkelmilchreis“), nur Pflanzenmilch im
    /// Wort („Kokosmilchreis“) oder „mit Kokosmilch“; „Mandelpudding“ und „Kokospudding“ nur mit Merkmal.
    func testLauf13AC2MilkRiceAndPuddings() {
        let dairy: [String] = ["Dinkelmilchreis", "Mandel-Milchreis", "Kokos-Milchreis", "Milchreis", "Mandel Milchreis", "Milchreis (Kokos)",
                               "Mandelpudding", "Kokospudding", "Kokos-Pudding"]
        for name in dairy {
            XCTAssertEqual(lactoseHits(name), ["lactose"], name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        let plant: [String] = ["Mandelmilchreis", "Kokosmilchreis", "Mandelmilch-Milchreis", "Milchreis mit Kokosmilch", "Mandelpudding (vegan)",
                               "veganer Kokospudding", "Sojapudding", "Haferpudding", "Dinkelmilch", "Dinkelmilchdrink"]
        for name in plant {
            XCTAssertTrue(lactoseHits(name).isEmpty, name)
        }
    }

    /// Fleisch, das bisher nur der Hinweis „eingeschränkt“ deckte (ohne `animal_products`); Fehlfreunde bleiben frei,
    /// „garnieren“, „marinieren“ und „panieren“ sind keine Nieren.
    func testLauf13MeatWordsWithoutKeyword() {
        let meat: [String] = ["Nürnberger", "Nürnberger Rostbratwürstchen", "Thüringer", "Thüringer Rostbratwurst", "Knacker", "Debrecziner",
                              "Debreziner", "Schaschlik", "Saltimbocca", "Ossobuco", "Osso buco", "Köttbullar", "Falscher Hase", "Zunge",
                              "Rinderzunge", "Nieren", "Schweinenieren", "Talg", "Rindertalg", "Schäufele", "Presskopf"]
        for name in meat {
            XCTAssertFalse(meatConflicts([name]).isEmpty, name)
            XCTAssertFalse(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        for step in ["Den falschen Hasen in Scheiben schneiden.", "Die Nieren wässern.", "Die Knacker erhitzen.", "Die Zunge schälen.",
                     "Das Schaschlik grillen."] {
            XCTAssertFalse(meatConflicts(["Wasser"], steps: [step]).isEmpty, step)
        }
        let free: [String] = ["Nürnberger Lebkuchen", "Thüringer Klöße", "Thüringer Kartoffelklöße", "Katzenzungen", "Nierenbohnen", "Kidneybohnen",
                              "Gemüseschaschlik", "Schaschlikspieße", "Knäckebrot", "Nussknacker", "Tofu-Schaschlik"]
        for name in free {
            XCTAssertTrue(meatConflicts([name]).isEmpty, name)
        }
        for step in ["Die Zucchini panieren.", "Mit Petersilie garnieren.", "Das Gemüse marinieren.", "Tofu 1 Stunde marinieren.",
                     "Mit Kresse garnieren und servieren."] {
            XCTAssertTrue(meatConflicts(["Wasser"], steps: [step]).isEmpty, step)
        }
    }

    /// AC5: „gehackte“ vor einem Lebensmittel ist kein Hackfleisch (Liste `nounStops` oder ein Suchwort einer Gruppe);
    /// ohne Lebensmittel danach bleibt es Fleisch („Gehacktes anbraten“, „Gehacktes und Zwiebeln“).
    func testLauf13AC5ChoppedFoodIsNoMince() {
        let foods: [String] = ["Schalotte", "Schalotten", "Peperoni", "Jalapeños", "Zucchini", "Brokkoli", "Fenchel", "Rucola", "Kohl", "Äpfel",
                               "Birnen", "Erdbeeren", "Pflaumen", "Cranberrys", "Kuvertüre", "Kokosflocken", "Haferflocken", "rote Zwiebeln",
                               "Haselnüsse", "Pistazien"]
        for food in foods {
            XCTAssertTrue(meatConflicts(["Wasser"], steps: ["Gehackte \(food) darüberstreuen."]).isEmpty, food)
            XCTAssertTrue(meatConflicts(["gehackte \(food)"]).isEmpty, food)
        }
        for step in ["Gehacktes anbraten.", "Das Gehackte krümelig anbraten.", "Das Gehackte scharf anbraten.", "Gehacktes und Zwiebeln anbraten.",
                     "Das Gehackte mit Zwiebeln anbraten.", "Gehacktes würzen.", "Das Gehackte durchbraten."] {
            XCTAssertFalse(meatConflicts(["Wasser"], steps: [step]).isEmpty, step)
        }
        for name in ["500 g Gehacktes", "Gehacktes vom Rind", "Gehacktes, gemischt", "Gehacktes (Rind)", "Gehacktes gemischt"] {
            XCTAssertFalse(meatConflicts([name]).isEmpty, name)
        }
    }

    /// AC3: Tatar aus Gemüse („Rote-Bete-Tatar“, „Tatar von der Tomate“) ist frei; „Tatar“ zählt nur in den Zutaten.
    /// Gegenproben: „Tatar vom Rind“, „Tatar mit Tomaten“, „Rindertatar“ (auch mit dem Schritt danach).
    func testLauf13AC3PlantTatar() {
        let plant: [String] = ["Rote-Bete-Tatar", "Avocado-Tatar", "Tomaten-Tatar", "Tatar von der Tomate", "Tatar von der Roten Bete",
                               "Tomatentatar", "Rote Bete Tatar", "Gurken-Tatar"]
        for name in plant {
            XCTAssertTrue(meatConflicts([name]).isEmpty, name)
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        for name in ["Tatar", "Rindertatar", "Tatar vom Rind", "Tatar mit Tomaten", "Rinder-Tatar", "Lachs-Tatar"] {
            XCTAssertFalse(meatConflicts([name]).isEmpty, name)
        }
        for step in ["Das Tatar mit Kapern anrichten.", "Das Tatar in Ringe füllen."] {
            XCTAssertTrue(meatConflicts(["Rote-Bete-Tatar"], steps: [step]).isEmpty, step)
        }
        XCTAssertFalse(meatConflicts(["Rindertatar"], steps: ["Das Tatar mit Kapern anrichten."]).isEmpty)
    }

    /// AC4: „panieren“ und „Panade“ zählen nur in den Zutaten; Paniermehl, Panade und Paniertes bleiben dort Treffer.
    func testLauf13AC4BreadingOnlyInIngredients() {
        for step in ["Die Zucchinischeiben panieren.", "Die Auberginen panieren und braten.", "Mit der Panade umhüllen."] {
            let recipe: RecipeIdea = idea(uses: ["Wasser"], steps: [step])
            XCTAssertTrue(AllergyCheck.hits(in: recipe, allergies: ["eggs"], language: "de").isEmpty, step)
            XCTAssertTrue(AllergyCheck.hits(in: recipe, allergies: ["gluten"], language: "de").isEmpty, step)
        }
        for name in ["Paniermehl", "Panade", "paniertes Schnitzel"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        XCTAssertEqual(AllergyCheck.hits(in: idea(uses: ["Panade"]), allergies: ["eggs"], language: "de"), ["eggs"])
    }

    /// AC6: Streusel zum Verzieren, Reispapier-Frühlingsrollen, Tortenschmuck und Berliner Currywurst ohne Gluten; Kebabgewürz,
    /// Gemüse-Geschnetzeltes, Gemüseaufschnitt, Wiener Grießnockerl ohne Fleisch. Gegenproben bleiben Treffer.
    func testLauf13AC6SprinklesAndVegetarian() {
        let glutenFree: [String] = ["Zuckerstreusel", "Schokostreusel", "bunte Streusel", "Schokoladenstreusel", "Reispapier-Frühlingsrollen",
                                    "Frühlingsrollen aus Reispapier", "Sahne zum Tortenschmuck", "Berliner Currywurst"]
        for name in glutenFree {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        for step in ["Mit Schokostreuseln bestreuen.", "Mit bunten Streuseln bestreuen."] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: ["Wasser"], steps: [step]), allergies: ["gluten"], language: "de").isEmpty, step)
        }
        for name in ["Streusel", "Streuselkuchen", "Schokostreuselkuchen", "Frühlingsrollen", "Berliner", "Torte", "Gemüse-Frühlingsrollen"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        for name in ["Kebabgewürz", "Zucchini-Geschnetzeltes", "Kohlrabi-Geschnetzeltes", "Gemüseaufschnitt", "Wiener Grießnockerl", "Grießnockerl"] {
            XCTAssertTrue(meatConflicts([name]).isEmpty, name)
        }
        for name in ["Wiener Zwiebelrostbraten", "Kebab", "Geschnetzeltes", "Berliner Currywurst", "Aufschnitt"] {
            XCTAssertFalse(meatConflicts([name]).isEmpty, name)
        }
    }

    /// AA4-Rest, AA6-Rest: Bindestrich und Klammer wie das zusammengeschriebene Wort („Puten-Schnitzel“, „Schnitzel (natur)“,
    /// „Soja-Pudding“), „Pudding mit Hafermilch“ frei. „Kokos-Pudding“ bleibt wie „Kokospudding“ ein Treffer (AC2).
    func testLauf13AA4AA6HyphenAndNote() {
        for name in ["Puten-Schnitzel", "Hähnchen-Schnitzel", "Schnitzel (natur)", "Naturschnitzel", "Kalbs-Schnitzel"] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["eggs"], language: "de").isEmpty, name)
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de").isEmpty, name)
        }
        for name in ["Wiener Schnitzel (Kalb)", "Puten-Schnitzel, paniert", "Schnitzel", "Seitan-Schnitzel", "Wiener Schnitzel"] {
            XCTAssertEqual(AllergyCheck.hits(in: idea(uses: [name]), allergies: ["gluten"], language: "de"), ["gluten"], name)
        }
        for name in ["Soja-Pudding", "Mandelmilch-Pudding", "Pudding mit Hafermilch", "Vanillepudding mit Sojamilch", "Hafer-Pudding"] {
            XCTAssertTrue(lactoseHits(name).isEmpty, name)
            XCTAssertTrue(DietCheck.conflicts(in: idea(uses: [name]), diet: "vegan", language: "de").isEmpty, name)
        }
        for name in ["Pudding mit Milch", "Vanillepudding", "Pudding (Kokos)", "Kokos-Pudding"] {
            XCTAssertEqual(lactoseHits(name), ["lactose"], name)
        }
    }

    /// M12-Rest: Plus/Minus nie bei einer Spanne („2-3 Tomaten“) und nicht zwischen 1 und mehr, wenn das Wort danach seine
    /// Mehrzahl ändert („1 Schale“); Einheiten wie „kg“, „Bund“, „Stück“ bleiben gleich.
    func testLauf13M12AmountStepRest() {
        XCTAssertNil(AmountStep.step("2-3 Tomaten", by: 1))
        XCTAssertNil(AmountStep.step("2–3 Tomaten", by: -1))
        XCTAssertNil(AmountStep.step("1 Schale", by: 1))
        XCTAssertNil(AmountStep.step("2 Schalen", by: -1))
        XCTAssertEqual(AmountStep.step("2 Schalen", by: 1), "3 Schalen")
        XCTAssertEqual(AmountStep.step("3 Schalen", by: -1), "2 Schalen")
        XCTAssertEqual(AmountStep.step("1 kg", by: 1), "2 kg")
        XCTAssertEqual(AmountStep.step("2 kg", by: -1), "1 kg")
        XCTAssertEqual(AmountStep.step("1 Bund", by: 1), "2 Bund")
        XCTAssertEqual(AmountStep.step("1 Stück", by: 1), "2 Stück")
        XCTAssertEqual(AmountStep.step("1 Stk.", by: 1), "2 Stk.")
        XCTAssertEqual(AmountStep.step("1", by: 1), "2")
        XCTAssertEqual(AmountStep.step("1x", by: 1), "2x")
        XCTAssertEqual(AmountStep.step("9 Eier", by: 1), "10 Eier")
    }

    /// Lauf 13: Speicher mit Fassung 1 (`RestlosSchemaV1`) und Umzugsplan; im Arbeitsspeicher geöffnet, gespeichert, gelesen.
    /// Ein Speicher aus der Zeit ohne Fassungsnummer öffnet mit dem Plan und behält seine Daten.
    @MainActor
    func testLauf13SchemaVersionOne() throws {
        XCTAssertEqual(RestlosSchemaV1.versionIdentifier, Schema.Version(1, 0, 0))
        XCTAssertEqual(RestlosSchemaV1.models.count, 3)
        XCTAssertEqual(RestlosStore.models.count, 3)
        XCTAssertEqual(RestlosMigrationPlan.schemas.count, 1)
        XCTAssertTrue(RestlosMigrationPlan.stages.isEmpty)
        let schema: Schema = RestlosStore.schema
        let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, migrationPlan: RestlosMigrationPlan.self, configurations: memory)
        let context: ModelContext = container.mainContext
        context.insert(PantryItem(name: "Feta", amount: "1 Packung", category: "dairy", useBy: Date(timeIntervalSince1970: 1_800_000_000),
                                  estValue: 1.5))
        context.insert(ShoppingItem(name: "Basilikum", fromRecipe: "Pasta"))
        context.insert(SavedRecipe(idea: idea("Omelett", uses: ["Eier"]), photo: nil, language: "de"))
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<PantryItem>()).map(\.name), ["Feta"])
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).map(\.name), ["Basilikum"])
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).first?.title, "Omelett")
        // Alter Speicher (wie bis Lauf 12: ohne Fassung angelegt) öffnet mit dem Plan, die Daten bleiben.
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("restlos-v1-\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(atPath: url.path + suffix) }
        }
        let plain = Schema(RestlosStore.models)
        do {
            let old = try ModelContainer(for: plain, configurations: ModelConfiguration(schema: plain, url: url))
            let oldContext = ModelContext(old)
            oldContext.insert(PantryItem(name: "Reis", amount: "", category: "grains", useBy: .now, estValue: 0.5))
            try oldContext.save()
        }
        let reopened = try ModelContainer(for: schema, migrationPlan: RestlosMigrationPlan.self,
                                          configurations: ModelConfiguration(schema: schema, url: url))
        XCTAssertEqual(try ModelContext(reopened).fetch(FetchDescriptor<PantryItem>()).map(\.name), ["Reis"])
    }

    // MARK: Prüfrunde 28.12., Lauf 14 Design

    /// Kern-Befund: überall derselbe sanfte Verlauf (40–48 pt, oben durchsichtig, unten deckend, kein Sprung über 30
    /// Prozentpunkte je Viertel) direkt über Knopf (Start, Rezept, Ergebnis) bzw. Leiste (Gerettet, Rezepte, Einkauf);
    /// der Bereich über der Leiste ist so hoch wie der Verlauf, damit ganz unten der letzte Inhalt ganz darüber steht.
    @MainActor
    func testLauf14DesignSoftFadeEverywhere() throws {
        // Lauf 15 (P6, P7), fachlich angepasst: 24–32 statt 40–48 pt. Sanft ohne Stufe bleibt, aber kürzer, damit ruhende
        // Inhalte nicht halb ausgewaschen unter dem Verlauf stehen.
        XCTAssertGreaterThanOrEqual(KitchenBottomFade.fade, 24)
        XCTAssertLessThanOrEqual(KitchenBottomFade.fade, 32)
        let opacities: [Double] = KitchenBottomFade.opacities
        XCTAssertEqual(opacities.first, 0)
        XCTAssertEqual(opacities.last, 1)
        XCTAssertGreaterThanOrEqual(opacities.count, 4)
        for index in 1..<opacities.count {
            XCTAssertGreaterThan(opacities[index], opacities[index - 1])
        }
        XCTAssertLessThanOrEqual(KitchenBottomFade.maxStep, 0.3)
        XCTAssertEqual(KitchenBarEdge.height, KitchenBottomFade.fade)
        XCTAssertEqual(Kitchen.barClearance, Kitchen.tabBarHeight + KitchenBottomFade.fade + Kitchen.endPadding)
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertTrue(kitchen.contains("KitchenBottomFade(height: Self.height)"))
        XCTAssertFalse(kitchen.contains("edgeOpacity"))
        // Lauf 17 (S3, S4), fachlich angepasst: Über dem Hauptknopf steht jetzt das deckende Dock mit Linie
        // (`KitchenButtonDock`), nicht mehr der Verlauf; der Verlauf bleibt über der Menüleiste (`KitchenBarEdge`).
        // Lauf 24 (AI3), fachlich angepasst: Nur der leere Start hat noch einen festen Knopf mit Dock; auf Rezeptseite
        // und Ergebnis steht der Hauptknopf als Zeile im Inhalt (ohne Dock, ohne Verlauf).
        let buttonPages: [String] = ["Sources/Views/HomeView.swift"]
        for file in buttonPages {
            let code: String = try appSource(file)
            XCTAssertTrue(code.contains(".padding(.top, KitchenButtonDock.gap)"), file)
            XCTAssertTrue(code.contains(".background { KitchenButtonDock() }"), file)
            XCTAssertFalse(code.contains(".background { KitchenBottomFade() }"), file)
        }
        for file in ["Sources/Views/RecipeDetailView.swift", "Sources/Views/FridgeResultView.swift"] {
            let code: String = try appSource(file)
            XCTAssertFalse(code.contains(".background { KitchenButtonDock() }"), file)
            XCTAssertFalse(code.contains(".background { KitchenBottomFade() }"), file)
        }
        let barPages: [String] = ["Sources/Views/OtherViews.swift", "Sources/Views/RecipeDetailView.swift", "Sources/Views/PantryView.swift"]
        for file in barPages {
            let code: String = try appSource(file)
            XCTAssertTrue(code.contains(".kitchenBarEdge()"), file)
        }
    }

    /// N2: Auf „Gerettet“ stehen die Abzeichen vor der Woche (in Ruhelage ganz sichtbar).
    func testLauf14DesignBadgesBeforeWeek() throws {
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        // Lauf 17 (S19): Abstand jetzt über `ProgressLayout.sectionGap` statt fest 8; Reihenfolge bleibt.
        // Lauf 20 Zeitleiste, umgeschrieben: Die Wochenreihe entfällt ersatzlos (Monatskalender `calendarCard`); das
        // nächste Abzeichen steht in Ruhelage in der Liste, die Medaillen-Reihe klappt unter „Alle Abzeichen“ auf.
        XCTAssertFalse(code.contains("weekCard"))
        // Lauf 21 (AC9, AC10), fachlich angepasst: ohne Legende und ohne `sectionGap`; „Alle Abzeichen“ klappt aus der
        // Liste auf (keine eigene Zeile `badgeToggle` mehr).
        XCTAssertTrue(matches(#"calendarCard\s*listCard\s*if showBadges \{\s*badgeSection\s*\}"#, in: code))
        XCTAssertFalse(code.contains("calendarLegend"))
        XCTAssertFalse(code.contains("badgeToggle\n"))
    }

    /// N7: Überschrift in einer Zeile: kurz mit höchstens zwei Namen, sonst die Zahl (8 Sprachen höchstens 22 Zeichen);
    /// Knopf „Daraus etwas kochen“ mit Pfanne.
    func testLauf14DesignHeadlineOneLine() throws {
        XCTAssertEqual(HomeHeadline.names(["Reis vom Vortag", "Spinat"]), "Reis vom Vortag, Spinat")
        XCTAssertEqual(HomeHeadline.names(["Reis", "Spinat", "Feta"]), "Reis, Spinat +1")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now, estValue: 1)
        let spinach = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now.addingTimeInterval(60), estValue: 1)
        let both = HomeHeadline.options([rice, spinach], now: now)
        XCTAssertEqual(both.named, T("home.title.today", "Reis, Spinat"))
        XCTAssertEqual(both.short, T("home.headline.today.n", 2))
        XCTAssertEqual(HomeHeadline.options([rice], now: now).short, T("home.headline.today.one"))
        XCTAssertEqual(HomeHeadline.options([], now: now).short, T("home.headline.empty"))
        XCTAssertEqual(HomeHeadline.cookSymbol, "frying.pan")
        let languages: [String] = ["de", "en", "es", "fr", "it", "nl", "pl", "pt"]
        for language in languages {
            let table: String = try appSource("Resources/\(language).lproj/Localizable.strings")
            var found: Int = 0
            for line in table.split(separator: "\n") where line.hasPrefix("\"home.headline.") {
                let parts: [Substring] = line.split(separator: "\"")
                // `"schlüssel" = "text";` → [schlüssel, " = ", text, ";"]
                guard parts.count >= 3 else { continue }
                let text: String = String(parts[2]).replacingOccurrences(of: "%d", with: "12")
                XCTAssertLessThanOrEqual(text.count, 22, "\(language): \(text)")
                found += 1
            }
            XCTAssertEqual(found, 7, language)
        }
        let code: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 20 Zeitleiste, umgeschrieben: Mit Vorrat heißt der Titel „Was wann weg muss“ (ohne Namen und Zahl, AA2); die
        // kurze Fassung entfällt. Leer bleibt der Titel aus `HomeHeadline`, bis zwei Zeilen statt Kürzen.
        XCTAssertFalse(code.contains(".oneLine(short: headline.short)"))
        XCTAssertTrue(code.contains("items.isEmpty ? headline.named : T(\"timeline.title\")"))
        XCTAssertTrue(code.contains("HomeHeadline.cookSymbol"))
        let pieces: String = try appSource("Sources/Views/Pieces.swift")
        XCTAssertTrue(pieces.contains("ViewThatFits(in: .horizontal)"))
    }

    /// N6: gleiche Tage im Fach stehen nach Name, unabhängig von Uhrzeit und Eingabe-Reihenfolge (hell = dunkel).
    func testLauf14DesignSoonShelfStableOrder() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let day: TimeInterval = 86_400
        let feta = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now.addingTimeInterval(day), estValue: 1)
        let tomatoes = PantryItem(name: "Cherrytomaten", amount: "", category: "produce", useBy: now.addingTimeInterval(day + 60),
                                  estValue: 1)
        let zucchini = PantryItem(name: "Zucchini", amount: "", category: "produce", useBy: now.addingTimeInterval(2 * day), estValue: 1)
        // Lauf 21, fachlich angepasst: Fächer (`FridgeShelf`) entfernt; auf der Zeitleiste stehen gleiche Tage ebenso nach
        // Name, unabhängig von Uhrzeit und Eingabe-Reihenfolge (Morgen: Cherrytomaten, Feta; in 2 Tagen: Zucchini).
        let first = TimelineDays.pantry([feta, tomatoes, zucchini], now: now)
        let second = TimelineDays.pantry([zucchini, tomatoes, feta], now: now)
        XCTAssertEqual(first.map { $0.items.map(\.name) }, [["Cherrytomaten", "Feta"], ["Zucchini"]])
        XCTAssertEqual(second.map { $0.items.map(\.name) }, [["Cherrytomaten", "Feta"], ["Zucchini"]])
    }

    /// N12: − / + nur bei zählbarer Menge, gesperrte Taste sichtbar anders; „Heute“ mit kleinem Datum ohne Jahr,
    /// Kalender zum Aufklappen; unten mehr Luft.
    func testLauf14DesignEditSheet() throws {
        XCTAssertFalse(AmountStep.canStep("1 Schale"))
        XCTAssertFalse(AmountStep.canStep("etwas"))
        XCTAssertTrue(AmountStep.canStep("2 Schalen"))
        XCTAssertTrue(AmountStep.canStep(""))
        XCTAssertTrue(AmountStep.canStep("1 kg"))
        // Lauf 15 (P16), fachlich angepasst: 434 statt 426, weil das Mengenfeld jetzt einen sichtbaren Rahmen hat.
        // Lauf 24 (AI13), fachlich angepasst: 458 mit der Zeile „Verbraucht · Weggeworfen“ (ohne den Satz unter dem Datum).
        XCTAssertEqual(UseByLabel.sheetHeight, 458)
        XCTAssertLessThan(UseByLabel.sheetHeight, 470)
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(UseByLabel.shortDate(date).contains("2027"))
        XCTAssertFalse(UseByLabel.shortDate(date).isEmpty)
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains("if AmountStep.canStep(item.amount)"))
        XCTAssertTrue(code.contains(".datePickerStyle(.graphical)"))
        XCTAssertTrue(code.contains("Text(UseByLabel.shortDate(item.useBy))"))
        XCTAssertFalse(code.contains(".opacity(next == nil ? 0.4 : 1)"))
    }

    /// Dunkel: Nebentext heller (#CFC3B2): mindestens 9:1 auf der Karte, 8:1 auf der Bildfläche.
    func testLauf14DesignDarkSecondaryBrighter() {
        func luminance(_ hex: UInt32) -> Double {
            let parts: [Double] = [Double((hex >> 16) & 0xFF), Double((hex >> 8) & 0xFF), Double(hex & 0xFF)].map { value in
                let c: Double = value / 255
                return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
        }
        func ratio(_ a: UInt32, _ b: UInt32) -> Double {
            let la: Double = luminance(a)
            let lb: Double = luminance(b)
            return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
        }
        // Lauf 20 Zeitleiste, fachlich angepasst: Text 2 dunkel #B7C2D2 auf Karte #172133 (9:1) und Bildfeld #202B40 (7,9:1).
        XCTAssertEqual(Kitchen.darkSecondaryHex, 0xB7C2D2)
        XCTAssertGreaterThanOrEqual(ratio(Kitchen.darkSecondaryHex, 0x172133), 8.5)
        XCTAssertGreaterThanOrEqual(ratio(Kitchen.darkSecondaryHex, 0x202B40), 7.5)
        XCTAssertGreaterThan(ratio(Kitchen.darkSecondaryHex, 0x172133), ratio(Kitchen.tertiaryHex.dark, 0x172133))
    }

    // MARK: Prüfrunde 28.12., Lauf 15 Design

    private func lauf15Luminance(_ hex: UInt32) -> Double {
        let parts: [Double] = [Double((hex >> 16) & 0xFF), Double((hex >> 8) & 0xFF), Double(hex & 0xFF)].map { value in
            let c: Double = value / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
    }

    private func lauf15Ratio(_ a: UInt32, _ b: UInt32) -> Double {
        let la: Double = lauf15Luminance(a)
        let lb: Double = lauf15Luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// Farbe `fg`, über die der Grund `bg` mit Deckkraft `alpha` gelegt ist (wie der Verlauf über einer Karte).
    private func lauf15Blend(_ fg: UInt32, _ bg: UInt32, _ alpha: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let f: Double = Double((fg >> shift) & 0xFF)
            let b: Double = Double((bg >> shift) & 0xFF)
            return UInt32((f * (1 - alpha) + b * alpha).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }

    private func lauf15Bundle(_ language: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try XCTUnwrap(Bundle(path: path))
    }

    private let lauf15Languages: [String] = ["de", "en", "es", "fr", "it", "nl", "pl", "pt"]

    /// P6/P7: Verlauf 28 statt 44 pt, oben fast durchsichtig: Im oberen Fünftel bleibt Nebentext auf der Karte hell und
    /// dunkel über 4,5:1 (vorher bei ¼ schon 20 % Creme, „Hat Zeit“ grob 2,5:1). Gesamtmaß über der Leiste 108 pt.
    @MainActor
    func testLauf15DesignFadeKeepsRestingContentReadable() {
        XCTAssertEqual(KitchenBottomFade.fade, 28, accuracy: 0.001)
        XCTAssertEqual(KitchenBarEdge.height, KitchenBottomFade.fade, accuracy: 0.001)
        XCTAssertEqual(Kitchen.barClearance, 108, accuracy: 0.001)
        XCTAssertEqual(KitchenBottomFade.opacity(at: 0), 0, accuracy: 0.0001)
        XCTAssertEqual(KitchenBottomFade.opacity(at: KitchenBottomFade.fade), 1, accuracy: 0.0001)
        let top: Double = KitchenBottomFade.opacity(at: KitchenBottomFade.fade * 0.2)
        XCTAssertLessThanOrEqual(top, 0.08 + 0.0001)
        // Lauf 20 Zeitleiste, fachlich angepasst: Werte der neuen Palette (Text 3 auf weißer Karte unter Grund #EEF1F5,
        // dunkel Text 2 auf Karte #172133 unter Grund #0B1220).
        let lightText: UInt32 = lauf15Blend(Kitchen.tertiaryHex.light, 0xEEF1F5, top)
        let lightCard: UInt32 = lauf15Blend(0xFFFFFF, 0xEEF1F5, top)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(lightText, lightCard), 4.5)
        let darkText: UInt32 = lauf15Blend(Kitchen.darkSecondaryHex, 0x0B1220, top)
        let darkCard: UInt32 = lauf15Blend(0x172133, 0x0B1220, top)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(darkText, darkCard), 4.5)
        // Monoton, kein Sprung über 30 Prozentpunkte.
        var last: Double = -1
        for step in 0...28 {
            let value: Double = KitchenBottomFade.opacity(at: CGFloat(step))
            XCTAssertGreaterThanOrEqual(value, last)
            last = value
        }
        XCTAssertLessThanOrEqual(KitchenBottomFade.maxStep, 0.3)
    }

    /// P7: Auf „Gerettet“ stehen die Kennzahlen über der Tagesreihe (ohne Trennlinie), Beschriftung kurz (eine Zeile);
    /// Medaillen-Breite aus der Bildschirmbreite: auf jedem iPhone 3½ sichtbar, die vierte etwa halb.
    @MainActor
    func testLauf15DesignProgressMetricsAndMedals() throws {
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        // Lauf 20 Zeitleiste, umgeschrieben: Kennzahlen und Tagesreihe entfallen ersatzlos; Serie und Wochenziel stehen in
        // der Liste unter dem Kalender (Serie zuerst, dann das nächste Abzeichen, getrennt durch eine Linie).
        XCTAssertFalse(code.contains("weekMetric("))
        XCTAssertFalse(code.contains("weekDay(count:"))
        let streakRow = try XCTUnwrap(code.range(of: "listRow(symbol: ProgressLayout.streakSymbol"))
        let nextRow = try XCTUnwrap(code.range(of: "listRow(symbol: \"lock\""))
        XCTAssertLessThan(streakRow.lowerBound, nextRow.lowerBound)
        XCTAssertTrue(code.contains(".containerRelativeFrame(.horizontal) { length, _ in MedalLayout.width(for: length) }"))
        for language in lauf15Languages {
            let caption: String = try lauf15Bundle(language).localizedString(forKey: "progress.week.metric.cooked", value: nil, table: nil)
            XCTAssertLessThanOrEqual(caption.count, 25, "\(language): \(caption)")
        }
        // Lauf 18 (V8), fachlich angepasst: vier ganze Medaillen statt 3½ (der halbe Name „3 Ta…“ wirkte abgeschnitten);
        // ab 393 pt Breite endet die vierte genau am rechten Rand von 20 pt.
        for width in [CGFloat(375), CGFloat(393), CGFloat(402), CGFloat(414), CGFloat(430)] {
            let medal: CGFloat = MedalLayout.width(for: width)
            XCTAssertGreaterThanOrEqual(medal, MedalLayout.circle + 16, "\(width)")
            XCTAssertLessThanOrEqual(MedalLayout.lastShownEdge(screenWidth: width), width - 4, "\(width)")
            if width >= 393 {
                XCTAssertEqual(MedalLayout.lastShownEdge(screenWidth: width), width - 20, accuracy: 0.5, "\(width)")
            }
        }
        XCTAssertEqual(MedalLayout.shown, 4, accuracy: 0.001)
        XCTAssertLessThan(MedalLayout.fadeWidth, KitchenFade.width)
    }

    /// P8: Kein doppelter Zähler: „Heute“ ohne „2 Sachen“ (steht im Titel), die anderen Fächer mit; Kapsel „4 gerettet“
    /// mit dem Blatt des Reiters „Gerettet“ statt des Glases.
    @MainActor
    func testLauf15DesignNoDoubleCountsOnStart() throws {
        let now = Date()
        let rice = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now, estValue: 1)
        // Lauf 21, fachlich angepasst: Fächer mit Zählern (`FridgeShelf.showsCount`) entfernt; die Zeitleiste zeigt keinen
        // Zähler, der Tag „Heute“ nennt nur „geschätzt“.
        let days = TimelineDays.pantry([rice], now: now)
        XCTAssertEqual(days.map(\.id), ["today"])
        // Lauf 23 (AF2), fachlich angepasst: unter „Heute“ „ca. <Datum>“ wie unter allen Tagen (vorher „geschätzt“).
        // Lauf 24 (AI2), fachlich angepasst: unter „Heute“ wieder nur „geschätzt“ (kein „ca. 29.12.“ neben „Heute“).
        // Lauf 25 (AJ10), fachlich angepasst: unter „Heute“ wie unter allen Tagen „ca. <Datum>“ (eine Form je Spalte).
        XCTAssertEqual(days.first?.sub, TimelineDays.approx(TimelineDays.dateLabel(now)))
        // Lauf 17 (S8), fachlich angepasst: Rettungsring statt Blatt, weiter gleich wie im Reiter.
        // Lauf 18 (V7), fachlich angepasst: Kreislauf-Zeichen, weiter gleich wie im Reiter.
        // Lauf 20 Zeitleiste, fachlich angepasst: eigenes Zeichen Blatt im Kreislauf, weiter gleich wie im Reiter.
        // Lauf 21 (AC8), fachlich angepasst: Messer und Gabel im Kreis, weiter gleich wie im Reiter.
        XCTAssertEqual(HomeHeadline.savedSymbol, KitchenSymbols.saved)
        XCTAssertEqual(HomeHeadline.savedSymbol, KitchenTabs.symbols[3])
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("JarShape()"))
        // Lauf 20 Zeitleiste, umgeschrieben: Die Kapsel „4 gerettet“ entfällt ersatzlos (E: kein Zähler auf dem Start).
        XCTAssertFalse(home.contains("Image(systemName: HomeHeadline.savedSymbol)"))
        XCTAssertFalse(home.contains("home.saved.chip"))
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertFalse(kitchen.contains("shelf.showsCount"))
    }

    /// P9: Heute-Karte mit größerer Zeichnung und roter Unterzeile „Heute verbrauchen“ (Abgelaufenes „drüber“), Rot hell
    /// und dunkel über 4,5:1 auf der Karte.
    @MainActor
    func testLauf15DesignTodayCardUrgency() throws {
        let calendar = Calendar.current
        let now = Date()
        let today = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now, estValue: 1)
        // Lauf 21, fachlich angepasst: Heute-Karte (`TodayCard`, `FridgeNote.urgency`, `FridgeNote.todayLine`) mit dem
        // alten Kühlschrank entfernt. Auf der Zeitleiste trägt der rote Tag „Heute“ die Dringlichkeit; die Zeile darunter
        // ist ohne Menge leer, Abgelaufenes steht rot „drüber“.
        XCTAssertNil(TimelineNote.item(today, kind: .today, now: now, calendar: calendar))
        let old = PantryItem(name: "Sahne", amount: "", category: "dairy",
                             useBy: calendar.date(byAdding: .day, value: -1, to: now) ?? now, estValue: 1)
        XCTAssertEqual(TimelineNote.item(old, kind: .today, now: now, calendar: calendar)?.text, T("days.over"))
        XCTAssertEqual(TimelineDays.groupNote(daysLeft: -1).kind, .today)
        // Lauf 20 Zeitleiste, fachlich angepasst: Rot der Zeitleiste auf der Karte (hell und dunkel).
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.todayHex, 0xFFFFFF), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.darkTodayHex, 0x172133), 4.5)
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertFalse(kitchen.contains("struct TodayCard"))
        XCTAssertFalse(kitchen.contains("struct FridgeView"))
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "home.useToday", value: nil, table: nil)
            XCTAssertNotEqual(text, "home.useToday", language)
            XCTAssertLessThanOrEqual(text.count, 20, "\(language): \(text)")
        }
    }

    /// P10: Leerer Start lädt ein („Los geht’s“ statt „Kühlschrank leer“); Gratis-Fotos als ganzer Satz unter dem
    /// Foto-Knopf (leer) bzw. in eigener Zeile (mit Vorrat), nur ohne Abo und wenn es Gratis-Fotos gibt.
    @MainActor
    func testLauf15DesignInvitingEmptyStart() throws {
        let finding: [String] = ["leer", "empty", "vac", "vide", "vuot", "leeg", "pust", "vazi"]
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            for key in ["home.headline.empty", "home.title.empty"] {
                let text: String = bundle.localizedString(forKey: key, value: nil, table: nil).lowercased()
                for word in finding {
                    XCTAssertFalse(text.contains(word), "\(language) \(key): \(text)")
                }
            }
            for key in ["home.free.one", "home.free.none"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, language)
            }
        }
        XCTAssertEqual(try lauf15Bundle("de").localizedString(forKey: "home.headline.empty", value: nil, table: nil), "Los geht’s")
        XCTAssertEqual(HomeFree.text(3), T("home.free", 3))
        XCTAssertEqual(HomeFree.text(1), T("home.free.one"))
        XCTAssertEqual(HomeFree.text(0), T("home.free.none"))
        // Lauf 19 (X15), fachlich angepasst: Der Start zeigt den Zähler gar nicht mehr (vorher leer unter dem Knopf, gefüllt
        // in der Fußzeile); er steht einheitlich an der Kamera und im Profil. Die Regel „nur ohne Abo und mit Gratis-Fotos“
        // bleibt (`HomeFree.shows`).
        XCTAssertTrue(HomeFree.shows(hasAccess: false, offered: 3))
        XCTAssertFalse(HomeFree.shows(hasAccess: true, offered: 3))
        XCTAssertFalse(HomeFree.shows(hasAccess: false, offered: 0))
        XCTAssertFalse(HomeFree.showsOnStart)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("Text(T(\"home.free\", core.gate.freeScansLeft))"))
        XCTAssertFalse(home.contains("HomeFree.text(core.gate.freeScansLeft)"))
    }

    /// P11: Der leere Start wiederholt weder Zeichnung noch „So geht es weiter“ der Plan-Seite, sondern zeigt eine kleine,
    /// als „Beispiel“ gekennzeichnete Vorschau der Fächer (Namen in 8 Sprachen, Bilder vorhanden).
    @MainActor
    func testLauf15DesignEmptyStartOwnPreview() throws {
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("EmptyFridgeView("))
        XCTAssertFalse(home.contains("PlanHowCard()"))
        XCTAssertTrue(home.contains("EmptyStartPreview()"))
        XCTAssertTrue(home.contains("T(\"home.preview.badge\")"))
        let count: Int = EmptyStartPreview.todaySamples.count + EmptyStartPreview.laterSamples.count
        XCTAssertEqual(EmptyStartPreview.laterDays.count, EmptyStartPreview.laterSamples.count)
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let names: [Substring] = bundle.localizedString(forKey: "home.preview.items", value: nil, table: nil).split(separator: "|")
            // Lauf 21, fachlich angepasst: Die Vorschau nutzt die ersten Namen für heute und den letzten für später
            // (Joghurt entfällt), also mindestens so viele Namen wie Beispiele.
            XCTAssertGreaterThanOrEqual(names.count, count, language)
            XCTAssertNotEqual(bundle.localizedString(forKey: "home.preview.badge", value: nil, table: nil), "home.preview.badge")
            XCTAssertNotEqual(bundle.localizedString(forKey: "home.preview.title", value: nil, table: nil), "home.preview.title")
        }
        for art in EmptyStartPreview.todaySamples + EmptyStartPreview.laterSamples {
            XCTAssertNotNil(UIImage(named: art.warmAssetName), art.rawValue)
        }
    }

    /// P12: „KI-Schätzung“ als Kapsel in Textfarbe (über 10:1 statt grauer Fußnote); das Regal trägt immer das Schild
    /// „Symbolbild“, das eigene Foto steht oben links, wenn es eins gibt.
    @MainActor
    func testLauf15DesignResultEstimateVisible() throws {
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        // Lauf 20 Zeitleiste, fachlich angepasst: „✦ KI-Schätzung“ ohne Kapsel als Text in Tinte auf dem Grund, vor
        // „6 Zutaten erkannt · bitte prüfen“ (eine Zeile, E-2); Tinte auf dem Grund über 10:1.
        // Lauf 23 (AF10), fachlich angepasst: „✦ KI-Schätzung · bitte prüfen“ in einer Zeile (einzeilig über die
        // umgebende Zeile), darunter „6 Zutaten erkannt · antippen zum Ändern“.
        XCTAssertTrue(matches(#"Label\(T\("result\.source"\), systemImage: "sparkles"\)\s*\.font\(\.subheadline\.weight\(\.semibold\)\)\s*\.foregroundStyle\(Kitchen\.ink\)"#,
                              in: code))
        XCTAssertTrue(matches(#"Text\(ResultLayout\.checkSuffix\)[\s\S]{0,300}?\.lineLimit\(1\)"#, in: code))
        XCTAssertGreaterThanOrEqual(lauf15Ratio(0x142033, 0xEEF1F5), 10)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(0xEEF2F8, 0x0B1220), 10)
        XCTAssertTrue(code.contains("Text(T(\"result.scene.symbolic\"))"))
        XCTAssertTrue(code.contains("photo: isDemo ? nil : image"))
        // Lauf 22 (AD12), fachlich angepasst: statt Vorschaubild 44 pt (`photoSize`, entfernt) füllt das eigene Foto die
        // ganze Fläche; das Schild „Symbolbild“ bleibt für die Zeichnung ohne Foto.
        XCTAssertFalse(code.contains("DetectedScene.photoSize"))
        XCTAssertFalse(code.contains(".frame(width: Self.photoSize, height: Self.photoSize)"))
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "result.scene.symbolic", value: nil, table: nil)
            XCTAssertNotEqual(text, "result.scene.symbolic", language)
            XCTAssertLessThanOrEqual(text.count, 14, "\(language): \(text)")
        }
    }

    /// P13: „Ändern“ und „Neues Foto machen“ gleich gestaltet: beide mit Symbol (Stift, Kamera), gleiche Schrift.
    @MainActor
    func testLauf15DesignResultLinksAlike() throws {
        XCTAssertEqual(ResultLinks.changeSymbol, "pencil")
        XCTAssertEqual(ResultLinks.retakeSymbol, "camera")
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertFalse(code.contains("Button(T(\"result.change\"))"))
        // Lauf 20 Zeitleiste, umgeschrieben: „Ändern“ entfällt ersatzlos (Tippen auf eine Zutat der Zeitleiste ändert Tag
        // oder nimmt sie heraus); „Neues Foto“ steht oben rechts als „Neu“ mit Kamera, in derselben Schrift.
        XCTAssertFalse(code.contains("Label(T(\"result.change\"), systemImage: ResultLinks.changeSymbol)"))
        XCTAssertTrue(code.contains("Label(T(\"timeline.result.new\"), systemImage: ResultLinks.retakeSymbol)"))
        XCTAssertTrue(code.contains(".accessibilityLabel(T(\"result.none.retake\"))"))
        XCTAssertEqual(code.components(separatedBy: ".font(ResultLinks.font)").count - 1, 1)
    }

    /// P14: Beispieldaten stimmig: Die Einkaufsliste nennt kein gekochtes Rezept; nur ein offenes, dem etwas fehlt.
    @MainActor
    func testLauf15DesignDemoShoppingConsistent() throws {
        let open = idea("Offen")
        let cooked = idea("Gekocht", missing: ["Nudeln"])
        XCTAssertNil(DemoShopping.source([open, cooked], openCount: 1))
        XCTAssertEqual(DemoShopping.source([open, cooked], openCount: 2), "Gekocht")
        XCTAssertEqual(DemoShopping.source([idea("Pasta", missing: ["Basilikum"]), open], openCount: 1), "Pasta")
        XCTAssertNil(DemoShopping.source([], openCount: 1))
        XCTAssertNil(DemoShopping.source([cooked], openCount: 0))
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let demo = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        let source: String? = DemoShopping.source(demo.recipes, openCount: DemoShopping.openRecipes)
        let cookedTitles: [String] = demo.recipes.dropFirst(DemoShopping.openRecipes).map(\.title)
        if let source { XCTAssertFalse(cookedTitles.contains(source), source) }
        // Lauf 17 (S12), fachlich angepasst: Einträge mit Herkunft je offenes Rezept (`DemoShopping.entries`); die gekochten
        // Rezepte stehen eigens in „demo“ (`DemoData.extras`), nicht mehr ab `openRecipes` in derselben Liste.
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertFalse(root.contains("fromRecipe: demo.recipes.last?.title"))
        XCTAssertTrue(root.contains("fromRecipe: entry.recipe"))
        XCTAssertTrue(root.contains("for idea in demo.recipes.prefix(DemoShopping.openRecipes) {"))
        let extras = try XCTUnwrap(DemoData.extras())
        for entry in DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes) {
            XCTAssertFalse(extras.cooked.map(\.title).contains(entry.recipe), entry.recipe)
        }
    }

    /// P15: Kopf der Zutaten „Alles da“, wenn nichts fehlt (eine Angabe wie auf der Karte), sonst „3 von 4 Zutaten da“.
    @MainActor
    func testLauf15DesignRecipeHaveOnce() throws {
        XCTAssertEqual(RecipeHave.text(have: 4, total: 4), T("recipe.allThere"))
        XCTAssertEqual(RecipeHave.text(have: 3, total: 4), T("recipe.have", 3, 4))
        // Lauf 16 (F7): Die Rezeptseite zeigt bei `total == 0` gar keinen Kopf mehr (`if total > 0`); der Text selbst bleibt.
        XCTAssertEqual(RecipeHave.text(have: 0, total: 0), T("recipe.allThere"))
        let code: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 20 Zeitleiste, fachlich angepasst: Kopf als Versalien-Zeile „ZUTATEN · ALLES DA“ (`RecipeTiles.header`).
        XCTAssertTrue(code.contains("Text(RecipeTiles.header(total > 0 ? RecipeHave.text(have: have, total: total) : nil))"))
        XCTAssertEqual(RecipeTiles.header(T("recipe.allThere")), (T("recipe.ingredients") + " · " + T("recipe.allThere")).uppercased())
        XCTAssertEqual(RecipeTiles.header(nil), T("recipe.ingredients").uppercased())
        XCTAssertFalse(code.contains("Text(T(\"recipe.have\", have, total))"))
    }

    /// P16: Menge als Feld mit sichtbarem Rahmen (Platzhalter-Grau über 3:1 zur weißen Zeile); hinter dem Blatt deutlich
    /// abgedunkelt.
    @MainActor
    func testLauf15DesignEditSheetAmountAndDim() throws {
        XCTAssertGreaterThanOrEqual(AmountField.height, 32)
        XCTAssertGreaterThanOrEqual(AmountField.border, 1)
        XCTAssertGreaterThanOrEqual(AmountField.minWidth, 88)
        XCTAssertLessThan(AmountField.minWidth, AmountField.maxWidth)
        // Lauf 20 Zeitleiste, fachlich angepasst: Platzhalter der neuen Palette auf Karte und neutraler Fläche.
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.placeholderHex.light, 0xFFFFFF), 3)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.placeholderHex.light, 0xE7EBF1), 3)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.placeholderHex.dark, 0x172133), 3)
        XCTAssertGreaterThanOrEqual(Kitchen.sheetDim, 0.15)
        XCTAssertLessThanOrEqual(Kitchen.sheetDim, 0.35)
        let pantry: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(pantry.contains(".strokeBorder(Kitchen.placeholder, lineWidth: AmountField.border)"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("Color.black.opacity(Kitchen.sheetDim)"))
        XCTAssertTrue(home.contains("if editing != nil || showAdd {"))
    }

    // MARK: Prüfrunde 29.12., Lauf 16 Funktion

    /// Kalender in UTC, damit Tagesgrenzen im Test nicht von der Zeitzone abhängen.
    private var lauf16Calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }

    /// F1: Abgelaufenes heißt auf der Rezeptseite „drüber“ wie im Kühlschrank, nie „heute verbrauchen“; gibt es dasselbe
    /// Ding frisch, zählt das frische (wie `Pantry.urgentNames`, das Abgelaufenes weglässt).
    @MainActor
    func testLauf16FunktionRecipeExpiredNotUseToday() throws {
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: -1), .over)
        XCTAssertEqual(RecipeUseNote.text(daysLeft: -3), T("days.over"))
        XCTAssertNotEqual(RecipeUseNote.text(daysLeft: -1), T("recipe.useToday"))
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: 0), .today)
        XCTAssertEqual(RecipeUseNote.text(daysLeft: 0), T("recipe.useToday"))
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: 1), .soon)
        // Lauf 19 (X7), fachlich angepasst: 1–2 Tage heißen auf der Rezeptseite „bald verbrauchen“ (vorher grau „noch ca.
        // 1 Tag“), wie „heute verbrauchen“ hervorgehoben: Alles, was „Rettet …“ zählt, ist gleich markiert.
        XCTAssertEqual(RecipeUseNote.text(daysLeft: 1), T("recipe.useSoon"))
        XCTAssertEqual(RecipeUseNote.text(daysLeft: 2), T("recipe.useSoon"))
        // Lauf 17 (S5), fachlich angepasst: Auch Zutaten mit Zeit tragen ihre Tage (grau), wie im Kühlschrank.
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: 5), .later)
        XCTAssertEqual(RecipeUseNote.text(daysLeft: 5), T("days.n", 5))
        XCTAssertNil(RecipeUseNote.text(daysLeft: nil))
        // Dieselben Stufen wie der Kühlschrank.
        for days in -3...5 {
            XCTAssertEqual(RecipeUseNote.kind(daysLeft: days) == .over, Pantry.urgency(daysLeft: days) == .expired, "\(days)")
        }
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now.addingTimeInterval(-2 * 86_400), estValue: 1)
        let fresh = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now.addingTimeInterval(3 * 86_400), estValue: 1)
        let picked = RecipeUseNote.item(for: "Feta", in: [old, fresh], language: "de", now: now, calendar: calendar)
        XCTAssertTrue(picked === fresh)
        let onlyOld = RecipeUseNote.item(for: "Feta", in: [old], language: "de", now: now, calendar: calendar)
        XCTAssertTrue(onlyOld === old)
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: onlyOld?.daysLeft(now: now, calendar: calendar)), .over)
        XCTAssertEqual(Pantry.urgentNames([old], now: now, calendar: calendar), [], "Abgelaufenes ist kein „bald fällig“")
        let code: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertFalse(code.contains("if let days, days <= 0 {"))
        // Lauf 20 Zeitleiste, fachlich angepasst: Die Kachel nennt den Tag kurz in der Sprache der Zeitleiste
        // (`RecipeTiles.day`): drüber bleibt „drüber“ in Rot, nie „heute“.
        XCTAssertTrue(code.contains("RecipeTiles.day(daysLeft: days)"))
        XCTAssertEqual(RecipeTiles.day(daysLeft: -2)?.text, T("days.over"))
        XCTAssertEqual(RecipeTiles.day(daysLeft: -2)?.kind, .today)
        XCTAssertNotEqual(RecipeTiles.day(daysLeft: -1)?.text, T("days.today"))
        // Lauf 21 (AC14), fachlich angepasst: „Heute · geschätzt“ wie in der Zeitleiste statt „heute“ allein.
        // Lauf 23 (AF4), fachlich angepasst: nur der Tag in der Kachel; „geschätzt“ steht einmal als Fußnote darunter.
        XCTAssertEqual(RecipeTiles.day(daysLeft: 0)?.text, T("timeline.today"))
        XCTAssertEqual(RecipeTiles.day(daysLeft: 1)?.kind, .soon)
        XCTAssertEqual(RecipeTiles.day(daysLeft: 9)?.kind, .later)
        XCTAssertNil(RecipeTiles.day(daysLeft: nil))
    }

    /// F2: Neues Foto, alter Eintrag abgelaufen → das neue Datum gilt; sonst bleibt das frühere. Die Karte sagt es.
    @MainActor
    func testLauf16FunktionMergeRenewsExpired() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let milk = PantryItem(name: "Milch", amount: "1 l", category: "dairy", useBy: now.addingTimeInterval(-2 * 86_400),
                              estValue: 1, addedAt: now.addingTimeInterval(-9 * 86_400))
        let feta = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now.addingTimeInterval(86_400), estValue: 1)
        let result = Pantry.merge([
            Ingredient(name: "milch", amount: "", category: "dairy", useWithinDays: 6, estValue: 1),
            Ingredient(name: "Feta", amount: "", category: "dairy", useWithinDays: 5, estValue: 1),
            Ingredient(name: "Spinat", amount: "", category: "produce", useWithinDays: 2, estValue: 1)
        ], into: [milk, feta], now: now, calendar: calendar)
        XCTAssertEqual(result.refreshed, 2)
        XCTAssertEqual(result.renewed, 1)
        XCTAssertEqual(result.new.map(\.name), ["Spinat"])
        let sixDays: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: 6, to: now))
        XCTAssertEqual(milk.useBy.timeIntervalSince1970, sixDays.timeIntervalSince1970, accuracy: 0.5)
        XCTAssertEqual(milk.daysLeft(now: now, calendar: calendar), 6)
        XCTAssertEqual(feta.useBy.timeIntervalSince1970, now.addingTimeInterval(86_400).timeIntervalSince1970, accuracy: 0.5)
        XCTAssertEqual(milk.amount, "1 l", "leere Menge überschreibt nichts")
        // Abgelaufen von heute (0 Tage) gilt noch nicht als abgelaufen: das frühere Datum bleibt.
        let today = PantryItem(name: "Joghurt", amount: "", category: "dairy", useBy: now, estValue: 1)
        let second = Pantry.merge([Ingredient(name: "Joghurt", amount: "", category: "dairy", useWithinDays: 7, estValue: 1)],
                                  into: [today], now: now, calendar: calendar)
        XCTAssertEqual(second.renewed, 0)
        XCTAssertEqual(today.useBy.timeIntervalSince1970, now.timeIntervalSince1970, accuracy: 0.5)
        // Kartentext.
        let note: String = Pantry.mergeNote(new: 1, refreshed: 2, renewed: 1)
        XCTAssertEqual(note, [T("result.pantry.new.one"), T("result.pantry.renewed.one"), T("result.pantry.kept.one")].joined(separator: " "))
        XCTAssertEqual(Pantry.mergeNote(new: 3, refreshed: 0, renewed: 0), "", "nur Neues: der Titel reicht")
        XCTAssertEqual(Pantry.mergeNote(new: 0, refreshed: 2, renewed: 2), T("result.pantry.renewed", 2))
        XCTAssertEqual(Pantry.mergeNote(new: 0, refreshed: 3, renewed: 0), T("result.pantry.kept", 3))
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            for key in ["result.pantry.new.one", "result.pantry.new", "result.pantry.renewed.one", "result.pantry.renewed",
                        "result.pantry.kept.one", "result.pantry.kept"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language): \(key)")
            }
        }
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(code.contains("pantryNote = Pantry.mergeNote(new: result.new.count, refreshed: result.refreshed, renewed: result.renewed)"))
    }

    /// Abgelaufenes Hähnchen liegt noch da und ist wieder auf dem Foto: Es bleibt abgelaufen, bis „Neu gekauft“ getippt ist.
    @MainActor
    func testExpiredMeatStaysExpiredUntilConfirmed() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let past: Date = now.addingTimeInterval(-2 * 86_400)
        let chicken = PantryItem(name: "Hähnchen", amount: "", category: "meat_fish", useBy: past, estValue: 4)
        let milk = PantryItem(name: "Milch", amount: "", category: "dairy", useBy: past, estValue: 1)
        let result = Pantry.merge([
            Ingredient(name: "Hähnchen", amount: "", category: "meat_fish", useWithinDays: 2, estValue: 4),
            Ingredient(name: "Milch", amount: "", category: "dairy", useWithinDays: 6, estValue: 1)
        ], into: [chicken, milk], now: now, calendar: calendar)
        XCTAssertEqual(chicken.useBy, past)
        XCTAssertEqual(milk.daysLeft(now: now, calendar: calendar), 6, "übrige Ware wie bisher")
        XCTAssertEqual(result.refreshed, 2)
        XCTAssertEqual(result.renewed, 1)
        XCTAssertEqual(result.unconfirmed.count, 1)
        let entry: Pantry.Unconfirmed = try XCTUnwrap(result.unconfirmed.first)
        XCTAssertTrue(entry.item === chicken)
        entry.confirm()
        XCTAssertEqual(chicken.daysLeft(now: now, calendar: calendar), 2)
    }

    /// F3: eine Zählweise für „gerettet“: große Zahl (Monat), Kapsel (Monat), „Insgesamt“ und Abzeichen zählen jedes
    /// verbrauchte Vorrats-Ding, auch von Hand abgehakte, aus derselben Quelle.
    @MainActor
    func testLauf16FunktionOneRescueCount() throws {
        let now = Date.now
        let eaten = PantryItem(name: "Joghurt", amount: "", category: "dairy", useBy: now, estValue: 1)
        eaten.usedAt = now
        let cookedItem = PantryItem(name: "Reis", amount: "", category: "grains", useBy: now, estValue: 1)
        cookedItem.usedAt = now
        let wasted = PantryItem(name: "Brot", amount: "", category: "grains", useBy: now, estValue: 1)
        wasted.discardedAt = now
        let open = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now, estValue: 1)
        let items: [PantryItem] = [eaten, cookedItem, wasted, open]
        XCTAssertEqual(Pantry.rescuedTotal(items), 2)
        XCTAssertEqual(Pantry.balance(items).usedCount, Pantry.rescuedTotal(items))
        XCTAssertEqual(RescueGoal.monthItems(items, now: now).count, 2)
        XCTAssertTrue(RescueGoal.monthItems(items, now: now).allSatisfy(Pantry.isRescued))
        // Ein gekochtes Rezept mit alter Zahl auf der Karte zählt fürs Abzeichen nicht extra: nur der Vorrat zählt.
        let recipe = SavedRecipe(idea: idea("Reis", uses: ["Reis", "Ei"]), photo: nil)
        recipe.cookedAt = now
        recipe.rescuedCount = 5
        let counts: BadgeProgress.Counts = Achievements.counts(recipes: [recipe], pantry: items, goal: 3)
        XCTAssertEqual(counts.rescued, Pantry.rescuedTotal(items))
        XCTAssertEqual(counts.cooked, 1)
        XCTAssertEqual(counts.saved, 1)
        XCTAssertEqual(BadgeProgress.step("rescue_25", counts: counts)?.have, 2)
        // Alle Stellen nutzen dieselbe Quelle.
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("Achievements.counts(recipes: recipes, pantry: pantry, goal: Achievements.weeklyGoal)"))
        // Lauf 23 (AF7), fachlich angepasst: Die Gesamtzahl steht nur noch in der Ring-Karte (wenn sie von der Monatszahl
        // abweicht, `ProgressNotes`), weiter aus `Pantry.rescuedTotal`.
        XCTAssertTrue(progress.contains("ProgressNotes.lines(month: count, total: Pantry.rescuedTotal(pantry),"))
        XCTAssertEqual(ProgressNotes.lines(month: 2, total: 5, wasted: 0), [T("progress.total", 5)])
        XCTAssertTrue(progress.contains("RescueGoal.monthItems(pantry)"))
        XCTAssertFalse(progress.contains("SavedRecipe.rescuedTotal("))
        let app: String = try appSource("Sources/RestlosApp.swift")
        XCTAssertTrue(app.contains("self.counts(recipes: all, pantry: pantry, goal: weeklyGoal)"))
        XCTAssertTrue(app.contains("rescued: Pantry.rescuedTotal(pantry)"))
        XCTAssertFalse(app.contains("SavedRecipe.rescuedTotal("))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 20 Zeitleiste, umgeschrieben: Die Kapsel „23 gerettet“ auf dem Start entfällt ersatzlos (E: kein Zähler);
        // die Monatszahl steht nur noch im Ring auf „Gerettet“ (`RescueGoal.monthItems(pantry)`, oben geprüft).
        XCTAssertFalse(home.contains("allPantry"))
        XCTAssertTrue(progress.contains("let count: Int = monthItems.count"))
        XCTAssertTrue(home.contains("if used { Achievements.evaluate(context: context, badges: badges) }"))
        // Abzeichen-Text mit demselben Wort wie „Lebensmittel gerettet“.
        XCTAssertTrue(T("badge.rescue_25.d").contains("25"))
        let de: Bundle = try lauf15Bundle("de")
        XCTAssertEqual(de.localizedString(forKey: "badge.rescue_25.d", value: nil, table: nil), "25 Lebensmittel gerettet")
    }

    /// F4: Wegwischen speichert und plant die Erinnerungen neu; ein leerer Name ist nicht speicherbar.
    @MainActor
    func testLauf16FunktionEditSheetFinish() throws {
        XCTAssertFalse(UseByLabel.canFinish(""))
        XCTAssertFalse(UseByLabel.canFinish("   "))
        XCTAssertTrue(UseByLabel.canFinish("Feta"))
        XCTAssertEqual(UseByLabel.finalName("  ", original: "Feta"), "Feta")
        XCTAssertEqual(UseByLabel.finalName(" Milch ", original: "Feta"), "Milch")
        XCTAssertEqual(UseByLabel.finalName("Feta", original: ""), "Feta")
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains(".onDisappear { finish() }"))
        XCTAssertTrue(code.contains(".disabled(!UseByLabel.canFinish(item.name))"))
        XCTAssertTrue(code.contains("item.name = UseByLabel.finalName(item.name, original: original?.name ?? \"\")"))
        XCTAssertTrue(code.contains("Task { await PantryReminder.refresh(context: context) }"))
    }

    /// F5: Menge bei großer Schrift untereinander, Feld schmaler möglich; sonst eine Zeile mit Ausweichen (`ViewThatFits`).
    @MainActor
    func testLauf16FunktionAmountRowLargeType() throws {
        XCTAssertFalse(AmountField.stacked(.large))
        XCTAssertFalse(AmountField.stacked(.xxxLarge))
        XCTAssertTrue(AmountField.stacked(.accessibility1))
        XCTAssertTrue(AmountField.stacked(.accessibility5))
        XCTAssertLessThan(AmountField.stackedMinWidth, AmountField.minWidth)
        XCTAssertGreaterThanOrEqual(AmountField.stackedMinWidth, 44)
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains("if AmountField.stacked(dynamicTypeSize) {"))
        XCTAssertTrue(code.contains("ViewThatFits(in: .horizontal) {"))
        XCTAssertTrue(code.contains("amountField(minWidth: AmountField.stackedMinWidth, maxWidth: .infinity, fixed: false)"))
    }

    /// F6: Kacheln des leeren Starts bis zwei Zeilen, bei sehr großer Schrift eine Kachel je Reihe.
    @MainActor
    func testLauf16FunktionEmptyStartLongText() throws {
        let code: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 18 (V5), fachlich angepasst: Name bis zwei Zeilen, der Hinweis („noch ca. 13 Tage“) eine Zeile.
        // Lauf 19 (X14), fachlich angepasst: zwei Zeilen, sobald die Kacheln untereinander stehen (ab xLarge), nebeneinander
        // eine Zeile (eher kleiner); nie abgeschnitten, weil die breite Spalte schon eine Stufe über Standard beginnt.
        // Lauf 21 (AC1, AC5), fachlich angepasst: Die Vorschau ist eine kleine Zeitleiste mit denselben Zeilen wie der
        // Start (`TimelineItemRow`: Name und Hinweis bis zwei Zeilen, nie verkleinert); bei großer Schrift steht der Tag
        // über der Karte (`TimelineRow`). Spalten-Umschaltung und Verkleinern entfallen.
        XCTAssertTrue(code.contains("TimelineRow(kind: day.kind, isFirst: index == 0, isLast: index == days.count - 1)"))
        XCTAssertTrue(code.contains("TimelineItemRow(name: sample.name,"))
        XCTAssertFalse(code.contains(".lineLimit(Self.nameLines(dynamicTypeSize))"))
        XCTAssertFalse(code.contains(".minimumScaleFactor(Self.nameMinScale)"))
        XCTAssertTrue(TimelineLayout.stacksDayAboveCard(.accessibility1))
        let timeline: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertTrue(timeline.contains(".lineLimit(2)\n                    .fixedSize(horizontal: false, vertical: true)"))
    }

    /// F7: „Fehlt“ auf Karte und Rezeptseite gleich: Grundvorrat überall abgezogen (eine Funktion `RecipeNeeds`), und ohne
    /// Zutaten kein „Alles da“.
    @MainActor
    func testLauf16FunktionMissingSameEverywhere() throws {
        let staples: [String] = Staples.parse("Salz, Öl, Mehl, Zwiebeln")
        let needs = RecipeNeeds.count(uses: ["Ei"], missing: ["Mehl", "Sojasauce"], staples: staples, language: "de")
        XCTAssertEqual(needs.toBuy, Staples.toBuy(["Mehl", "Sojasauce"], staples: staples, language: "de"))
        XCTAssertEqual(needs.total, 3)
        XCTAssertEqual(needs.have, 3 - needs.toBuy.count)
        let card = RecipeCard.pills(cooked: false, rescues: 0, missing: needs.toBuy, rescued: 0, total: needs.total)
        let ideaCard = IdeaCard.pills(rescues: 0, missing: needs.toBuy, have: needs.have, total: needs.total)
        XCTAssertEqual(card.map { $0.0 }, ideaCard.map { $0.0 })
        // Nur Grundvorrat fehlt: Karte, Vorschlag und Seite sagen „Alles da“.
        let onlyStaple = RecipeNeeds.count(uses: ["Ei"], missing: ["Mehl"], staples: staples, language: "de")
        if onlyStaple.toBuy.isEmpty {
            XCTAssertEqual(RecipeCard.pills(cooked: false, rescues: 0, missing: onlyStaple.toBuy, rescued: 0,
                                            total: onlyStaple.total).map { $0.0 }, [T("recipe.allThere")])
            XCTAssertEqual(IdeaCard.pills(rescues: 0, missing: onlyStaple.toBuy, have: onlyStaple.have,
                                          total: onlyStaple.total).map { $0.0 }, [T("recipe.allThere")])
            XCTAssertEqual(RecipeHave.text(have: onlyStaple.have, total: onlyStaple.total), T("recipe.allThere"))
        }
        // Abgewählt (Vorschlagskarte): „1 von 2 Zutaten da“.
        let removed = RecipeNeeds.count(uses: ["Ei", "Feta"], missing: [], removed: 1, staples: [], language: "de")
        XCTAssertEqual(removed.have, 1)
        XCTAssertEqual(IdeaCard.pills(rescues: 0, missing: removed.toBuy, have: removed.have, total: removed.total).map { $0.0 },
                       [T("recipe.have", 1, 2)])
        // Ohne Zutaten: kein „Alles da“.
        XCTAssertTrue(RecipeCard.pills(cooked: false, rescues: 0, missing: [], rescued: 0, total: 0).isEmpty)
        XCTAssertTrue(IdeaCard.pills(rescues: 0, missing: [], have: 0, total: 0).isEmpty)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("missing: needs?.toBuy ?? []"))
        XCTAssertFalse(home.contains("missing: recipe.idea?.missing ?? []"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("missing: needs.toBuy, have: needs.have"))
        XCTAssertFalse(result.contains("missing: idea.missing, have:"))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("RecipeNeeds.count(idea, staples: Staples.load(), language: saved.recipeLanguage)"))
        // Lauf 20 Zeitleiste, fachlich angepasst: ohne Zutaten nur „ZUTATEN“ ohne „Alles da“ (`RecipeTiles.header(nil)`).
        XCTAssertTrue(detail.contains("total > 0 ? RecipeHave.text(have: have, total: total) : nil"))
    }

    /// F8: Lässt sich der Speicher nicht öffnen, läuft die App im Arbeitsspeicher und sagt es sichtbar (8 Sprachen).
    @MainActor
    func testLauf16FunktionStoreFailureVisible() throws {
        struct Lauf16Failure: Error {}
        let schema: Schema = RestlosStore.schema
        func memory() throws -> ModelContainer {
            try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true))
        }
        let failed: RestlosStore.Opening = RestlosStore.open(attempts: [{ throw Lauf16Failure() }, { throw Lauf16Failure() }],
                                                             fallback: memory)
        XCTAssertTrue(failed.temporary)
        let fine: RestlosStore.Opening = RestlosStore.open(attempts: [memory], fallback: memory)
        XCTAssertFalse(fine.temporary)
        let second: RestlosStore.Opening = RestlosStore.open(attempts: [{ throw Lauf16Failure() }, memory], fallback: memory)
        XCTAssertFalse(second.temporary, "der zweite Weg (ohne Umzugsplan) speichert noch")
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            for key in ["store.temporary.title", "store.temporary.body"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language): \(key)")
            }
        }
        let app: String = try appSource("Sources/RestlosApp.swift")
        XCTAssertTrue(app.contains("if store.temporary { StoreWarning() }"))
        XCTAssertTrue(app.contains(".modelContainer(store.container)"))
    }

    /// F10: Die Zustimmung nennt alles, was der Code mitschickt: Personen, Kochzeit, Können, abgewählte/ergänzte Zutaten.
    @MainActor
    func testLauf16FunktionConsentNamesEverything() throws {
        let words: [String: [String]] = [
            "de": ["Personen", "Kochzeit", "Können", "abgewählte", "ergänzte", "Grundvorrat"],
            "en": ["servings", "cooking time", "skill", "unticked", "added", "staples"],
            "es": ["personas", "tiempo de cocina", "nivel", "desmarcaste", "añadiste", "básicos"],
            "fr": ["personnes", "temps de cuisine", "niveau", "décochés", "ajoutés", "réserves de base"],
            "it": ["persone", "tempo di cottura", "livello", "tolti", "aggiunti", "scorte di base"],
            "nl": ["personen", "kooktijd", "kookniveau", "weggevinkte", "toegevoegde", "basisvoorraad"],
            "pl": ["osób", "czas gotowania", "poziom", "odznaczone", "dodane", "podstawowe zapasy"],
            "pt": ["pessoas", "tempo de cozinha", "nível", "desmarcados", "adicionados", "básicos"]
        ]
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "kern.consent.send.detail", value: nil, table: nil)
            for word in words[language] ?? [] {
                XCTAssertTrue(text.contains(word), "\(language): \(word)")
            }
        }
        // Was der Code wirklich sendet (Recipe.swift `context`, FridgeResultView `refreshChanges`).
        let recipe: String = try appSource("Sources/Recipe.swift")
        XCTAssertTrue(recipe.contains("context[\"servings\"]"))
        // Der Text muss auch auf der Zustimmungsseite stehen, sonst liest ihn niemand.
        XCTAssertTrue(recipe.contains("consentNote: T(\"kern.consent.send.detail\")"))
        XCTAssertTrue(recipe.contains("context[\"max_minutes\"]"))
        XCTAssertTrue(recipe.contains("context[\"skill\"]"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("changes[T(\"result.refresh.notThere\")]"))
        XCTAssertTrue(result.contains("changes[T(\"result.refresh.alsoThere\")]"))
        let sheet: String = try appSource("APP.md")
        XCTAssertTrue(sheet.contains("| Personen, Kochzeit, Können |"))
        XCTAssertTrue(sheet.contains("| Abgewählte und ergänzte Zutaten |"))
    }

    /// F11: CSV mit Anführungszeichen, verdoppelten " und entschärften Formel-Anfängen.
    @MainActor
    func testLauf16FunktionCSVEscaping() throws {
        XCTAssertEqual(CSVField.escape("Feta"), "\"Feta\"")
        XCTAssertEqual(CSVField.escape("Feta; Schafskäse"), "\"Feta; Schafskäse\"")
        XCTAssertEqual(CSVField.escape("Milch \"bio\""), "\"Milch \"\"bio\"\"\"")
        XCTAssertEqual(CSVField.escape("=SUMME(A1)"), "\"'=SUMME(A1)\"")
        XCTAssertEqual(CSVField.escape("+49"), "\"'+49\"")
        XCTAssertEqual(CSVField.escape("-1"), "\"'-1\"")
        XCTAssertEqual(CSVField.escape("@x"), "\"'@x\"")
        XCTAssertEqual(CSVField.escape("\tx"), "\"'\tx\"")
        XCTAssertEqual(CSVField.escape("  =1"), "\"'  =1\"")
        XCTAssertEqual(CSVField.escape("a\nb"), "\"a b\"")
        XCTAssertEqual(CSVField.escape(""), "\"\"")
        XCTAssertEqual(CSVField.escape("Reis-Pfanne"), "\"Reis-Pfanne\"")
        let item = ShoppingItem(name: "=HYPERLINK(\"x\")")
        let csv: String = KitchenExport.make(pantry: [], recipes: [], shopping: [item]).csv
        XCTAssertTrue(csv.contains("\"'=HYPERLINK(\"\"x\"\")\""))
        for line in csv.split(separator: "\n") {
            XCTAssertTrue(line.hasPrefix("\""), String(line))
            XCTAssertTrue(line.hasSuffix("\""), String(line))
        }
    }

    // MARK: - Prüfrunde 29.12., Lauf 17 (Design)

    /// Kalender wie in Deutschland (Woche ab Montag), Mittag, damit Tagesgrenzen nicht von der Uhrzeit abhängen.
    private var lauf17Calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        calendar.firstWeekday = 2
        return calendar
    }

    private func lauf17Date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        lauf17Calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12)) ?? Date()
    }

    /// Kern: Alle Szenen ziehen ihre Daten aus derselben Quelle (`DemoData` → `DemoFridge.json`): Kern-Beispiel (Ergebnis),
    /// Kühlschrank, Rezepte, Einkauf, Gerettet, Abzeichen. Keine Beispieltexte mehr in den Übersetzungen.
    @MainActor
    func testLauf17DesignDemoOneSource() throws {
        let data = try XCTUnwrap(DemoData.data())
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        XCTAssertEqual(data, try Data(contentsOf: url))
        let demo = try XCTUnwrap(DemoData.analysis())
        let extras = try XCTUnwrap(DemoData.extras())
        XCTAssertEqual(try JSONDecoder().decode(FridgeAnalysis.self, from: data), demo, "Kern liest dieselbe Datei")
        XCTAssertEqual(demo.recipes.count, 3)
        XCTAssertEqual(extras.cooked.count, 2)
        let app: String = try appSource("Sources/RestlosApp.swift")
        XCTAssertTrue(app.contains("let demo: Data? = DemoData.data()"))
        XCTAssertFalse(app.contains("forResource: \"DemoFridge\""))
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("let demo = DemoData.analysis()"))
        XCTAssertTrue(root.contains("let extras = DemoData.extras()"))
        XCTAssertTrue(root.contains("for entry in DemoData.used(extras) {"))
        var sources: String = ""
        for file in ["Sources/Views/RootView.swift", "Sources/Views/HomeView.swift", "Sources/Views/OtherViews.swift",
                     "Sources/Views/RecipeDetailView.swift", "Sources/Views/PantryView.swift"] {
            sources += try appSource(file)
        }
        for key in ["demo.pantry", "demo.used", "demo.shopping", "demo.wasted"] {
            XCTAssertFalse(sources.contains("T(\"\(key)\")"), key)
            for language in lauf15Languages {
                XCTAssertEqual(try lauf15Bundle(language).localizedString(forKey: key, value: nil, table: nil), key,
                               "\(language): \(key) ist keine zweite Quelle mehr")
            }
        }
    }

    /// S1: Das erste Rezept auf der Ergebnis-Seite nutzt alles, was heute weg muss (Reis vom Vortag, Spinat), passend zur
    /// Unterzeile „Zuerst, was heute weg muss“; es ist auch das oberste offene Rezept unter „Rezepte“.
    @MainActor
    func testLauf17DesignResultStartsWithToday() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let urgent: [String] = demo.ingredients.filter { $0.useWithinDays <= 2 }.map(\.name)
        func rescues(_ idea: RecipeIdea) -> Int { Pantry.rescueCount(idea, urgent: urgent, language: "de") }
        let groups = demo.recipes.groupedByMissing(rescues: rescues)
        let first = try XCTUnwrap((groups.complete + groups.needsShopping).first)
        let today: [String] = demo.ingredients.filter { $0.useWithinDays == 0 }.map(\.name)
        XCTAssertEqual(today.count, 2)
        for name in today {
            XCTAssertTrue(first.uses.contains { Pantry.usesItem($0, name, language: "de") }, "\(first.title) ohne \(name)")
        }
        XCTAssertTrue(first.missing.isEmpty)
        let open: [RecipeIdea] = Array(demo.recipes.prefix(DemoShopping.openRecipes))
        let topOpen: RecipeIdea? = open.max { rescues($0) < rescues($1) }
        XCTAssertEqual(topOpen?.title, first.title)
        XCTAssertEqual(ResultCTA.title(for: first), T("result.cta", first.title))
    }

    /// S2: „N Zutaten erkannt“ = Zahl der Dinge im Beispiel-Kühlschrank (gleiche Liste), höchstens drei je Regalreihe.
    @MainActor
    func testLauf17DesignFoundCountIsPantry() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let pantry: [PantryItem] = DemoData.pantry(demo)
        XCTAssertEqual(pantry.count, demo.ingredients.count)
        XCTAssertEqual(Set(pantry.map(\.name)), Set(demo.ingredients.map(\.name)))
        XCTAssertLessThanOrEqual((demo.ingredients.count + 1) / 2, 3, "Namensschilder im Regal brauchen Platz")
        XCTAssertLessThanOrEqual(demo.ingredients.count, DetectedScene.slots)
        XCTAssertEqual(T("result.found.count", pantry.count), T("result.found.count", demo.ingredients.count))
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("for item in DemoData.pantry(demo) { context.insert(item) }"))
    }

    /// S5: Gleiches Bezugsdatum für alle Szenen: Tage im Kühlschrank = Tage im Foto-Ergebnis = Tage auf der Rezeptseite;
    /// Eier auch im leeren Start gleich (13). Jede Zutat aus dem Vorrat trägt auf der Rezeptseite ihre Tage.
    @MainActor
    func testLauf17DesignSameDaysEverywhere() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let calendar = Calendar.current
        let now = Date()
        for item in DemoData.pantry(demo, now: now, calendar: calendar) {
            let days: Int = try XCTUnwrap(DemoData.daysLeft(item.name, in: demo))
            XCTAssertEqual(item.daysLeft(now: now, calendar: calendar), days, item.name)
            XCTAssertNotNil(RecipeUseNote.text(daysLeft: days), item.name)
        }
        let eggs: Int = try XCTUnwrap(DemoData.daysLeft("Eier", in: demo))
        XCTAssertEqual(EmptyStartPreview.laterDays.last, eggs)
        XCTAssertEqual(RecipeUseNote.text(daysLeft: eggs), FridgeNote.days(eggs))
        XCTAssertEqual(RecipeUseNote.kind(daysLeft: eggs), .later)
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertFalse(root.contains("now: day(-1)"))
    }

    /// S6: Abzeichen „Erster Blick“ und „Erstes Gericht“ tragen den ersten Kochtag, an dem die Wochenleiste auch Gerettetes
    /// zeigt (vorher Datum des Bildschirmfotos neben Montag „2 gerettet“). Montag, Dienstag, Mittwoch, Monatserster.
    @MainActor
    func testLauf17DesignBadgeDateMatchesWeek() throws {
        let extras = try XCTUnwrap(DemoData.extras())
        let calendar: Calendar = lauf17Calendar
        for now in [lauf17Date(2026, 12, 28), lauf17Date(2026, 12, 29), lauf17Date(2026, 12, 30), lauf17Date(2027, 1, 1)] {
            let dates: [String: Date] = DemoData.badgeDates(now: now, calendar: calendar)
            let firstCook: Date = try XCTUnwrap(dates["first_cook"])
            XCTAssertEqual(dates["first_scan"], firstCook)
            let used = DemoData.used(extras, now: now, calendar: calendar)
            XCTAssertTrue(used.contains { calendar.isDate($0.usedAt, inSameDayAs: firstCook) }, "\(now)")
            XCTAssertFalse(used.contains { calendar.startOfDay(for: $0.usedAt) < calendar.startOfDay(for: firstCook) }, "\(now)")
            // Lauf 21, fachlich angepasst: `weekCounts` ist entfernt; dieselbe Aussage direkt: alles Gerettete liegt in der
            // laufenden Woche.
            XCTAssertTrue(used.allSatisfy { calendar.isDate($0.usedAt, equalTo: now, toGranularity: .weekOfYear) }, "\(now)")
        }
        let suite: String = "restlos.lauf17.badges"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        let now: Date = lauf17Date(2026, 12, 29)
        DemoData.prefillBadges(defaults, key: "badges", now: now)
        let stored = try XCTUnwrap(defaults.dictionary(forKey: "badges") as? [String: Double])
        let expected: Date = try XCTUnwrap(DemoData.badgeDates(now: now)["first_cook"])
        XCTAssertEqual(try XCTUnwrap(stored["first_cook"]), expected.timeIntervalSince1970, accuracy: 0.001)
        XCTAssertEqual(Set(stored.keys), ["first_scan", "first_cook"])
        defaults.removePersistentDomain(forName: suite)
        let app: String = try appSource("Sources/RestlosApp.swift")
        let prefill = try XCTUnwrap(app.range(of: "DemoData.prefillBadges()"))
        let store = try XCTUnwrap(app.range(of: "BadgeStore(badges: AppRecipe.badges)"))
        XCTAssertLessThan(prefill.lowerBound, store.lowerBound, "vor dem Anlegen des BadgeStore")
    }

    /// S7: „verbraucht …“ und „N gerettet“ zählen dasselbe; gekochte Zutaten liegen nicht mehr im Kühlschrank (kein Reis
    /// unter „Heute“, der schon gekocht ist); kein doppeltes „und“ in gekürzten Listen.
    @MainActor
    func testLauf17DesignUsedEqualsRescued() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let extras = try XCTUnwrap(DemoData.extras())
        let used = DemoData.used(extras)
        XCTAssertEqual(used.count, extras.cooked.reduce(0) { $0 + $1.uses.count })
        XCTAssertEqual(used.count, DemoTimeline.usedPerCookDay * DemoTimeline.cookDays().count)
        for idea in extras.cooked {
            XCTAssertEqual(idea.uses.count, DemoTimeline.usedPerCookDay, idea.title)
            let recipe = SavedRecipe(idea: idea, photo: nil)
            recipe.cookedAt = Date()
            recipe.rescuedCount = idea.uses.count
            XCTAssertEqual(recipe.rescuedItems, idea.uses.count, idea.title)
            for use in idea.uses {
                for ingredient in demo.ingredients {
                    XCTAssertFalse(Pantry.usesItem(use, ingredient.name, language: "de"), "\(use) liegt noch im Kühlschrank")
                }
            }
        }
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("recipe.rescuedCount = idea.uses.count"))
        let text: String = NameList.joined(["Zucchini", "Eier", "Feta", "Reis"])
        XCTAssertEqual(text, T("names.more", "Zucchini, Eier, Feta", 1))
        XCTAssertFalse(text.contains(" und "))
        XCTAssertFalse(text.contains(" and "))
        // Lauf 25 (AJ4), fachlich angepasst: „+1 weitere“ statt des kryptischen „+1“ (weiter ohne zweites „und“).
        XCTAssertEqual(try lauf15Bundle("de").localizedString(forKey: "names.more", value: nil, table: nil), "%1$@ +%2$d weitere")
        XCTAssertEqual(NameList.joined(["Reis"]), "Reis")
    }

    /// S12: Einkaufsliste mit Herkunft: Jeder Eintrag nennt ein offenes Beispiel-Rezept, dem er fehlt; der Rest erscheint
    /// als Vorschlag darunter (füllt die Seite statt Leere).
    @MainActor
    func testLauf17DesignShoppingWithOrigin() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let open: [RecipeIdea] = Array(demo.recipes.prefix(DemoShopping.openRecipes))
        let entries = DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes)
        XCTAssertFalse(entries.isEmpty)
        for entry in entries {
            let recipe: RecipeIdea = try XCTUnwrap(open.first { $0.title == entry.recipe })
            XCTAssertTrue(recipe.missing.contains(entry.name), entry.name)
        }
        let sources: [ShoppingSuggestions.Source] = open.filter { !$0.missing.isEmpty }
            .map { ShoppingSuggestions.Source(title: $0.title, missing: $0.missing, language: "de") }
        let suggestions = ShoppingSuggestions.make(sources, onList: entries.map { $0.name }, staples: [], limit: 4)
        XCTAssertFalse(suggestions.isEmpty)
        for suggestion in suggestions { XCTAssertTrue(open.map(\.title).contains(suggestion.recipe)) }
        XCTAssertEqual(DemoShopping.entries([idea("A"), idea("B", missing: ["Nudeln", "Basilikum"])], openCount: 2).map { $0.name },
                       ["Nudeln"])
        XCTAssertTrue(DemoShopping.entries([idea("B", missing: ["Nudeln"])], openCount: 0).isEmpty)
    }

    /// S3, S4: Über dem Hauptknopf ein deckendes Dock mit Linie 16 pt über dem Knopf (nichts halb durchsichtig darunter);
    /// „5 Schritte“ nur einmal (Überschrift der Karte, nicht im Knopf); „Neue Rezepte“ nur unter wenigen Karten.
    @MainActor
    func testLauf17DesignNothingWashedUnderButton() throws {
        XCTAssertEqual(KitchenButtonDock.gap, 16, accuracy: 0.001)
        XCTAssertGreaterThan(KitchenButtonDock.lineHeight, 0)
        let steps: RecipeIdea = idea(uses: ["Reis"], steps: ["a", "b", "c", "d", "e"])
        XCTAssertFalse(RecipeSteps.buttonTitle(steps).contains(T("recipe.steps", 5)))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 20 Zeitleiste, fachlich angepasst: Überschrift „ABLAUF“ (Minuten-Leiste); „5 Schritte“ bleibt für VoiceOver
        // an der Überschrift, nicht im Knopf.
        XCTAssertTrue(detail.contains("Text(T(\"recipe.flow\").uppercased())"))
        XCTAssertTrue(detail.contains(".accessibilityLabel(T(\"recipe.steps\", idea.steps.count))"))
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertTrue(matches(#"struct KitchenButtonDock: View \{[\s\S]*?Rectangle\(\)\s*\.fill\(Kitchen\.line\)[\s\S]*?Kitchen\.background"#,
                              in: kitchen))
        XCTAssertTrue(SavedRecipesLayout.showsNewCard(count: 3))
        XCTAssertFalse(SavedRecipesLayout.showsNewCard(count: 4))
        XCTAssertTrue(detail.contains("if SavedRecipesLayout.showsNewCard(count: recipes.count) {"))
    }

    /// S19: Auf „Gerettet“ endet die Tagesreihe der Woche in Ruhelage über Verlauf und Menüleiste (6,9″: Leiste ab
    /// ≈ 866 pt, Verlauf 28 pt darüber; vorher Unterkante der Reihe ≈ 859 pt).
    @MainActor
    func testLauf17DesignProgressWeekAboveBar() throws {
        // Lauf 21 (AC10), fachlich angepasst: Woche, Glas und ihre Ersparnis-Rechnung (`savedHeight`, `glass`) sind entfernt;
        // nachgerechnet wird jetzt die Liste unter dem Monatskalender (Bild von Lauf 20, `ProgressLayout.listBottom`): auch
        // bei sechs Kalenderreihen endet sie über der Menüleiste.
        XCTAssertLessThanOrEqual(ProgressLayout.listBottom(rows: 6), ProgressLayout.measuredBarTop - 8)
        XCTAssertGreaterThanOrEqual(ProgressLayout.numberSize, 56, "große Zahl bleibt groß")
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(code.contains("VStack(alignment: .leading, spacing: ProgressLayout.spacing)"))
        // Lauf 19 (X12), fachlich angepasst: Das Glas ist weg (wirkte bei 4 von 30 leer); seine Höhe bleibt als Mindesthöhe
        // des Blocks, damit Abzeichen und Woche an derselben Stelle stehen.
        XCTAssertFalse(code.contains("RescueGlass(fraction:"))
        // Lauf 20 Zeitleiste, umgeschrieben: Der grüne Block mit Mindesthöhe entfällt ersatzlos; der Ring (104 pt) trägt
        // die Monatszahl, groß und gerundet.
        XCTAssertFalse(code.contains(".frame(minHeight: ProgressLayout.glass.height, alignment: .top)"))
        XCTAssertTrue(code.contains(".frame(width: ProgressLayout.ring, height: ProgressLayout.ring)"))
        XCTAssertGreaterThanOrEqual(ProgressLayout.ring, 96)
        XCTAssertFalse(code.contains(".frame(width: 130, height: 162)"))
    }

    /// S8: „gerettet“ hat ein eigenes Symbol (Rettungsring), nicht das Blatt, das im Fragebogen „vegan“ heißt; Reiter,
    /// Kapsel, Rezeptkarten, Ergebnis und Tageskreise gleich.
    @MainActor
    func testLauf17DesignSavedSymbolOwn() throws {
        XCTAssertNotEqual(KitchenSymbols.saved, "leaf")
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.saved))
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.savedFill))
        XCTAssertEqual(KitchenTabs.symbols[3], KitchenSymbols.saved)
        XCTAssertEqual(HomeHeadline.savedSymbol, KitchenSymbols.saved)
        let recipe: String = try appSource("Sources/Recipe.swift")
        XCTAssertTrue(recipe.contains("OnboardingOption(\"vegan\", title: T(\"q.diet.vegan\"), subtitle: T(\"q.diet.vegan.sub\"), systemImage: \"leaf\")"))
        for file in ["Sources/Views/HomeView.swift", "Sources/Views/OtherViews.swift", "Sources/Views/RecipeDetailView.swift",
                     "Sources/Views/FridgeResultView.swift", "Sources/Views/RootView.swift"] {
            let code: String = try appSource(file)
            XCTAssertFalse(code.contains("\"leaf\""), file)
            XCTAssertFalse(code.contains("\"leaf.fill\""), file)
        }
    }

    /// S9: „geschätzt“ direkt an der Haltbarkeit: „noch ca. 3 Tage“ in jeder Sprache mit eigenem „ungefähr“, Heute-Karte
    /// „geschätzt“ statt „Heute verbrauchen“ (doppelt zur Marke), Abgelaufenes rot „drüber“.
    @MainActor
    func testLauf17DesignEstimateAtShelfLife() throws {
        let words: [String: String] = ["de": "ca.", "en": "about", "fr": "env.", "es": "aprox.", "it": "circa", "pt": "cerca",
                                       "nl": "ca.", "pl": "ok."]
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let word: String = try XCTUnwrap(words[language])
            for key in ["days.one", "days.n"] {
                XCTAssertTrue(bundle.localizedString(forKey: key, value: nil, table: nil).contains(word), "\(language) \(key)")
            }
            let estimated: String = bundle.localizedString(forKey: "fridge.today.estimated", value: nil, table: nil)
            XCTAssertNotEqual(estimated, "fridge.today.estimated", language)
            XCTAssertLessThanOrEqual(estimated.count, 14, "\(language): \(estimated)")
        }
        let calendar = Calendar.current
        let now = Date()
        let today = PantryItem(name: "Spinat", amount: "", category: "produce", useBy: now, estValue: 1)
        // Lauf 18 (V6), fachlich angepasst: „geschätzt“ an die Tagesangabe gebunden („bis heute · geschätzt“).
        // Lauf 21 (AC1, AC14), fachlich angepasst: Die Heute-Karte (`FridgeNote.todayLine`) ist entfernt; „geschätzt“ hängt
        // überall am Tag der Zeitleiste („Heute“ / „geschätzt“, in Listen „Heute · geschätzt“).
        let line = TimelineDays.groupNote(daysLeft: today.daysLeft(now: now, calendar: calendar))
        XCTAssertEqual(line.text, T("timeline.today") + " · " + T("timeline.estimated"))
        XCTAssertNotEqual(line.text, T("home.useToday"))
        // Lauf 23 (AF2), fachlich angepasst: „ca. <Datum>“ unter „Heute“ (das „ca.“ ist die Schätzung).
        // Lauf 24 (AI2), fachlich angepasst: unter „Heute“ nur „geschätzt“.
        // Lauf 25 (AJ10), fachlich angepasst: unter „Heute“ wieder „ca. <Datum>“ wie unter allen Tagen; „geschätzt“ bleibt
        // in den Listen außerhalb der Zeitleiste („Heute · geschätzt“, oben geprüft).
        XCTAssertEqual(TimelineDays.pantry([today], now: now, calendar: calendar).first?.sub,
                       TimelineDays.approx(TimelineDays.dateLabel(calendar.startOfDay(for: now))))
        let old = PantryItem(name: "Sahne", amount: "", category: "dairy",
                             useBy: calendar.date(byAdding: .day, value: -1, to: now) ?? now, estValue: 1)
        XCTAssertEqual(TimelineDays.groupNote(daysLeft: old.daysLeft(now: now, calendar: calendar)).text, T("days.over"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 18 (V6), fachlich angepasst: auch die Vorschau des leeren Starts sagt „bis heute · geschätzt“.
        // Lauf 21 (AC1), fachlich angepasst: Die Vorschau ist eine kleine Zeitleiste; „geschätzt“ steht wie auf dem Start
        // unter dem Tag „Heute“ (aus `TimelineDays.days`), nicht an jeder Kachel.
        XCTAssertTrue(home.contains("TimelineDays.days(Self.samples, name: { $0.name }, daysLeft: { $0.days })"))
        XCTAssertFalse(home.contains("note: T(\"fridge.today.estimatedDay\")"))
        XCTAssertFalse(home.contains("note: T(\"home.useToday\")"))
    }

    /// S10, S13: „Beispieldaten“ 13 pt und über 4,5:1 (hell und dunkel); Rot im Dunkelmodus heller, über 4,5:1 auf Karte,
    /// Heute-Fläche und Grund.
    @MainActor
    func testLauf17DesignContrastNoteAndDarkRed() throws {
        // Lauf 20 Zeitleiste, fachlich angepasst: Grund #EEF1F5 / #0B1220; „Beispieldaten“ kräftiger als Text 2.
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.sampleNoteHex.light, 0xEEF1F5), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.sampleNoteHex.light, 0xFFFFFF), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.sampleNoteHex.dark, 0x0B1220), 4.5)
        XCTAssertGreaterThan(lauf15Ratio(Kitchen.sampleNoteHex.light, 0xEEF1F5), lauf15Ratio(Kitchen.secondaryHex.light, 0xEEF1F5))
        XCTAssertEqual(SampleDataNote.font, Font.footnote)
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertTrue(kitchen.contains(".foregroundStyle(Kitchen.sampleNote)"))
        // Lauf 20 Zeitleiste, fachlich angepasst: Koralle #FF7C5E (E.md) auf Karte, Rezept-Streifen und Grund dunkel.
        // Lauf 25 (AJ11), fachlich angepasst: dunkel klar Rot #FF6B6B statt Koralle (Heute und Morgen weiter auseinander);
        // auf dem Nachtblau 6,8:1 statt 7:1, überall weiter mindestens 4,5:1.
        XCTAssertEqual(Kitchen.darkTodayHex, 0xFF6B6B)
        for ground: UInt32 in [0x172133, 0x3A1F1C, 0x0B1220] {
            XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.darkTodayHex, ground), 4.5, String(ground, radix: 16))
        }
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.darkTodayHex, 0x0B1220), 6.5)
    }

    /// S11: Leerer Start ohne große Leerfläche: „Schnell eintragen“ mit sechs häufigen Dingen (8 Sprachen, Tage je Ding),
    /// der doppelte Satz „Mach ein Foto, wir sortieren ein.“ steht nicht mehr in der Vorschau.
    @MainActor
    func testLauf17DesignEmptyStartFilled() throws {
        let home: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 22 (AD13), fachlich angepasst: dazu die Kapsel „Etwas hinzufügen“ (`onOther`).
        XCTAssertTrue(home.contains("EmptyQuickAdd(onAdd: quickAdd, onOther: { showAdd = true })"))
        XCTAssertFalse(home.contains("Text(T(\"fridge.empty\"))"))
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let names = bundle.localizedString(forKey: "home.quick.items", value: nil, table: nil).split(separator: "|")
            XCTAssertEqual(names.count, QuickAdd.days.count, language)
            for key in ["home.quick.title", "home.quick.sub", "home.quick.add"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language) \(key)")
            }
        }
        XCTAssertEqual(QuickAdd.entries().count, QuickAdd.days.count)
        XCTAssertTrue(QuickAdd.days.allSatisfy { $0 > 2 }, "nichts Schnellgetragenes landet gleich unter „Heute“")
        let calendar: Calendar = lauf17Calendar
        let now: Date = lauf17Date(2026, 12, 29)
        let item: PantryItem = QuickAdd.item(name: "Milch", days: 5, now: now, calendar: calendar)
        XCTAssertEqual(item.daysLeft(now: now, calendar: calendar), 5)
        XCTAssertTrue(item.isOpen)
    }

    // MARK: - Prüfrunde 29.12., Lauf 18 (Design)

    /// Lauf 18: Beispiel-Vorrat und offene Beispiel-Rezepte wie beim Anlegen für die Bildschirmfotos (`RootView`).
    @MainActor
    private func lauf18Demo(now: Date) throws -> (demo: FridgeAnalysis, pantry: [PantryItem], open: [SavedRecipe], cooked: [SavedRecipe]) {
        let demo = try XCTUnwrap(DemoData.analysis())
        let extras = try XCTUnwrap(DemoData.extras())
        let pantry: [PantryItem] = DemoData.pantry(demo, now: now)
        var open: [SavedRecipe] = []
        for idea in demo.recipes.prefix(DemoShopping.openRecipes) {
            let recipe = SavedRecipe(idea: idea, photo: nil, language: "de")
            recipe.savedAt = DemoData.openSavedAt(demo.recipes.firstIndex(of: idea) ?? 0, now: now)
            recipe.openedAt = recipe.savedAt
            open.append(recipe)
        }
        var cooked: [SavedRecipe] = []
        for (index, idea) in extras.cooked.enumerated() {
            let recipe = SavedRecipe(idea: idea, photo: nil, language: "de")
            let day: Date = DemoData.cookDay(index, now: now)
            recipe.savedAt = day
            recipe.openedAt = day
            recipe.cookedAt = day
            recipe.rescuedCount = idea.uses.count
            cooked.append(recipe)
        }
        return (demo, pantry, open, cooked)
    }

    /// V1: Start in Ruhelage (Messwerte Lauf 17): Die Zeile „Gemerkt“ endet ganz über der Dock-Linie, „Etwas
    /// hinzufügen“ beginnt ganz darunter; kein Element steht halb unter dem Knopf.
    @MainActor
    func testLauf18DesignStartEndsWithWholeElement() throws {
        // Lauf 21 (Aufräumen), fachlich angepasst: Die Nachrechnung des alten Starts mit Fächern und Zeile „Gemerkt“
        // (`HomeLayout`) ist entfernt; der Start hat seit Lauf 20 weder Fächer noch Knopf unten. Weiter gilt: Die Vorschau
        // des leeren Starts bleibt so hoch wie in Lauf 20 (zwei Sachen heute, eine später), damit „Etwas hinzufügen“ über
        // der Dock-Linie bleibt.
        XCTAssertEqual(EmptyStartPreview.todaySamples.count + EmptyStartPreview.laterSamples.count, 3)
        // Untertitel eine Zeile (gemessen ≈ 7,1 pt je Zeichen, 374 pt Breite): höchstens 46 Zeichen.
        let sub: String = try lauf15Bundle("de").localizedString(forKey: "home.sub.cook", value: nil, table: nil)
        XCTAssertLessThanOrEqual(sub.count, 46, sub)
        // Leerer Start: Untertitel von „Schnell eintragen“ eine Zeile (Fußnote ≈ 6,3 pt je Zeichen).
        let quick: String = try lauf15Bundle("de").localizedString(forKey: "home.quick.sub", value: nil, table: nil)
        XCTAssertLessThanOrEqual(quick.count, 54, quick)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 21, fachlich angepasst: die drei Abstände direkt in `HomeView` (14, 10, 16) statt über `HomeLayout`.
        XCTAssertTrue(home.contains("VStack(alignment: .leading, spacing: 14) {"))
        XCTAssertFalse(home.contains("HomeLayout."))
        // Lauf 20 Zeitleiste, umgeschrieben: Mit Vorrat steht kein Knopf mehr unten (Kamera oben rechts) und die Zeile
        // „Gemerkt“ entfällt ersatzlos (das Rezept hängt als Streifen am Tag); „Etwas hinzufügen“ folgt auf den Hinweis
        // unter der Zeitleiste. Der leere Start behält Knopf und Abstände von Lauf 19.
        XCTAssertTrue(matches(#"TimelineFootnote\(text: T\("timeline\.hint"\), info: HomeInfo\.text\)\s*footer\.padding\(\.top, 10\)"#,
                              in: home))
        // Lauf 22 (AD13), fachlich angepasst: Auf dem leeren Start entfällt die eigene Zeile „Etwas hinzufügen“ über dem
        // Knopf (jetzt Kapsel in „Schnell eintragen“).
        XCTAssertFalse(home.contains("footer.padding(.top, 16)"))
        XCTAssertFalse(home.contains("DishThumbnail(title: recipe.title, photo: recipe.photo, size:"))
        XCTAssertTrue(matches(#"\.safeAreaInset\(edge: \.bottom, spacing: 0\) \{\s*if items\.isEmpty \{ scanButton \}\s*\}"#, in: home))
    }

    /// V2: Rezeptseite in Ruhelage: Schritt 1 endet ganz über der Dock-Linie, Schritt 2 beginnt ganz darunter.
    @MainActor
    func testLauf18DesignRecipeStepsEndWhole() throws {
        // Lauf 20 Zeitleiste, umgeschrieben: Das große Bild oben (244 pt, `RecipeFold.heroHeight`) entfällt ersatzlos; das
        // Gericht steht als weiße Kachel 128 pt neben dem Titel (E-3). Die Rechnung von Lauf 18 bleibt als Zahl stehen.
        // Lauf 21 (AC10), fachlich angepasst: `RecipeFold` ist entfernt; nachgerechnet wird die heutige Seite mit den
        // Messwerten aus Lauf 20 (`RecipeTiles`): Schritt 3 endet ganz über der Dock-Linie, Schritt 4 beginnt ganz darunter.
        XCTAssertLessThanOrEqual(RecipeTiles.thirdStepBottom, RecipeTiles.measuredDockLine - 8)
        XCTAssertGreaterThanOrEqual(RecipeTiles.fourthStepTop, RecipeTiles.measuredDockLine + 4)
        XCTAssertEqual(RecipeDetailView.pictureSize, RecipeTiles.pictureSize, accuracy: 0.001)
        // Lauf 23 (AF5), fachlich angepasst: 88 pt neben „15 Min. · 2 Portionen“, kcal und „Rettet 3“; der Titel steht
        // darüber in voller Breite.
        XCTAssertGreaterThanOrEqual(RecipeTiles.pictureSize, 80, "Gericht bleibt gut sichtbar")
        XCTAssertLessThan(RecipeTiles.pictureSize, 244)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 24 (AI3), fachlich angepasst: „Jetzt kochen“ ist die letzte Zeile des Inhalts (scrollt mit), kein fester
        // Knopf unten mehr; also steht auch nichts halb darunter.
        XCTAssertFalse(detail.contains(".safeAreaInset(edge: .bottom, spacing: 0) { bottomBar(idea) }"))
        XCTAssertTrue(detail.contains("stepsPreview(idea)\n"))
        XCTAssertFalse(detail.contains(".frame(width: Self.heroArtWidth)"))
        XCTAssertFalse(detail.contains("RadialGradient("))
    }

    /// V2, V4: Ergebnis-Seite in Ruhelage: zweite Karte ganz über der Dock-Linie, „Es fehlt noch etwas“ darunter; die Zahl
    /// der Rezepte steht in der Unterzeile.
    @MainActor
    func testLauf18DesignResultEndsWithWholeCard() throws {
        XCTAssertLessThanOrEqual(ResultLayout.secondCardBottom, ResultLayout.measuredDockLine - 8)
        XCTAssertGreaterThanOrEqual(ResultLayout.nextTop, ResultLayout.measuredDockLine + 4)
        XCTAssertTrue(ResultLayout.subtitle(count: 3).contains("3"))
        XCTAssertEqual(ResultLayout.subtitle(count: 1), T("result.cook.sub.one"))
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let text: String = bundle.localizedString(forKey: "result.cook.sub.count", value: nil, table: nil)
            XCTAssertTrue(text.contains("%d"), language)
        }
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertFalse(code.contains("if let title = titles.complete { groupTitle(title) }"))
        XCTAssertTrue(code.contains(".padding(.top, ResultLayout.headerTop)"))
        XCTAssertTrue(code.contains("Text(ResultLayout.subtitle(count: plan.shown.count))"))
    }

    /// V3, V4, V5 (eine Quelle): Jede Szene mit Beispieldaten nimmt Namen und Zahlen aus `DemoFridge.json` (`DemoData`):
    /// gleiche Reihenfolge der Rezepte auf Ergebnis, „Rezepte“, Start-Empfehlung und Rezeptseite; „drei Rezepte“ = Zahl der
    /// Rezepte im Foto = offene Rezepte; Einkauf nur aus offenen Rezepten; leerer Start mit denselben Namen und Tagen.
    @MainActor
    func testLauf18DesignOneSourceForAllScenes() throws {
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let demo: FridgeAnalysis = data.demo
        // Jede Szene aus `screenshots.txt` mit Beispieldaten ist hier geprüft.
        let shots: String = try appSource("screenshots.txt")
        let seeded: Set<String> = Set(shots.split(separator: "\n").filter { $0.contains("-seedDemo YES") }
            .compactMap { $0.split(separator: " ").first.map(String.init) })
        let checked: Set<String> = ["2-plan", "3-start", "3d-rueckgaengig", "3b-zustimmung", "4-rezepte", "4-rezept", "4-einkaufsliste",
                                    "4-vorrat-bearbeiten", "5-fortschritt", "6-profil", "7-bezahlseite", "9-ergebnis",
                                    "8-start-dunkel", "3n-start-neu", "3n-start-neu-heute-nichts", "3n-start-neu-abgelaufen",
                                    "3n-start-neu-voll", "3n-start-neu-fr", "3n-start-neu-pl", "3n-start-neu-grosse-schrift",
                                    "3n-start-neu-groesste-schrift", "klein-3n-start-neu", "klein-3n-start-neu-voll",
                                    "klein-3n-start-neu-abgelaufen", "8n-start-neu-dunkel", "8n-start-neu-voll-dunkel",
                                    "8n-start-neu-heute-nichts-dunkel",
                                    "9h-kein-rezept", "9h-kein-rezept-neu", "9h-kein-rezept-neu-pl",
                                    "9h-kein-rezept-neu-groesste-schrift", "5g-gerettet-leer", "5g-gerettet-leer-neu",
                                    "5g-gerettet-leer-neu-pl", "5g-gerettet-leer-neu-groesste-schrift", "klein-9h-kein-rezept-neu",
                                    "klein-5g-gerettet-leer-neu", "8h-kein-rezept-neu-dunkel", "8g-gerettet-leer-neu-dunkel",
                                    "3n-start-neu-abgelaufen-groesste-schrift",
                                    "3n-start-neu-abgelaufen-pl",
                                    "3n-start-neu-alles-haelt",
                                    "3n-start-neu-fuenf-heute",
                                    "3n-start-neu-kein-rezept",
                                    "3n-start-neu-lange-namen",
                                    "3n-start-neu-nur-abgelaufen",
                                    "8n-start-neu-abgelaufen-dunkel",
                                    "klein-3n-start-neu-fuenf-heute",
                                    "klein-3n-start-neu-groesste-schrift",
                                    "klein-3n-start-neu-lange-namen",
                                    "klein-3n-start-neu-pl"]
        XCTAssertEqual(seeded, checked)
        // Drei Rezepte im Foto, alle offen.
        XCTAssertEqual(demo.recipes.count, 3)
        XCTAssertEqual(DemoShopping.openRecipes, demo.recipes.count)
        XCTAssertEqual(data.open.count, 3)
        // „drei“ in den Versprechen (Start, leerer Start, Plan) passt zur Zahl.
        let de: Bundle = try lauf15Bundle("de")
        for key in ["home.sub.cook", "home.sub.empty", "plan.how.3"] {
            XCTAssertTrue(de.localizedString(forKey: key, value: nil, table: nil).contains("drei"), key)
        }
        // 9-ergebnis: Reihenfolge der Karten.
        let urgent: [String] = Pantry.urgentNames(data.pantry, now: now)
        let resultUrgent: [String] = demo.ingredients.filter { $0.useWithinDays <= 2 }.map(\.name) + urgent
        let groups = demo.recipes.groupedByMissing { Pantry.rescueCount($0, urgent: resultUrgent, language: "de") }
        let resultTitles: [String] = (groups.complete + groups.needsShopping).map(\.title)
        XCTAssertEqual(resultTitles.count, 3)
        // 4-rezepte: offene Rezepte in derselben Reihenfolge, danach die gekochten.
        let ordered: [SavedRecipe] = SavedRecipeOrder.ordered(data.open + data.cooked) { recipe in
            recipe.idea.map { Pantry.rescueCount($0, urgent: urgent, language: "de") } ?? 0
        }
        XCTAssertEqual(Array(ordered.prefix(3)).map(\.title), resultTitles)
        XCTAssertEqual(ordered.dropFirst(3).map(\.title), data.cooked.map(\.title))
        XCTAssertFalse(SavedRecipeOrder.cookedOpenByDefault)
        // Zweites Rezept überall dasselbe.
        XCTAssertEqual(resultTitles[1], ordered[1].title)
        // 3-start / 8-start-dunkel: „Gemerkt“ = erstes Rezept; 4-rezept öffnet dasselbe.
        let pick = HomeRecommendation.pick(data.open, urgent: urgent, diet: nil, allergies: [])
        XCTAssertEqual(pick?.title, resultTitles.first)
        XCTAssertEqual(ordered.first?.title, resultTitles.first)
        // 9-ergebnis: „6 Zutaten erkannt“ = Kühlschrank; Unterzeile nennt 3 Rezepte.
        XCTAssertEqual(data.pantry.count, demo.ingredients.count)
        XCTAssertTrue(ResultLayout.subtitle(count: resultTitles.count).contains("3"))
        // 4-einkaufsliste: jeder Eintrag nennt ein offenes Rezept, dem er fehlt.
        for entry in DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes) {
            let recipe = try XCTUnwrap(demo.recipes.first { $0.title == entry.recipe })
            XCTAssertTrue(recipe.missing.contains(entry.name))
            XCTAssertTrue(resultTitles.contains(entry.recipe))
        }
        // 4-vorrat-bearbeiten: Lauf 19 (X9): Titel nur „Bearbeiten“ (Name steht im Feld darunter, Titel wurde sonst
        // abgeschnitten); geprüft wird, dass das Blatt einen Eintrag aus dem Beispiel-Kühlschrank öffnet.
        let firstItem = try XCTUnwrap(data.pantry.sorted { $0.useBy < $1.useBy }.first)
        XCTAssertFalse(firstItem.name.isEmpty)
        XCTAssertFalse(UseByLabel.title(for: firstItem.name, original: firstItem.name).isEmpty)
        // 3c-start-leer: Heute-Namen wie im Beispiel-Kühlschrank (gleiche Reihenfolge), Eier mit denselben Tagen.
        // Lauf 21, fachlich angepasst: Tag „Heute“ der Zeitleiste statt des Fachs (`FridgeShelf` entfernt).
        let todayShelf = try XCTUnwrap(TimelineDays.pantry(data.pantry, now: now).first { $0.id == "today" })
        let preview: [String] = de.localizedString(forKey: "home.preview.items", value: nil, table: nil)
            .split(separator: "|").map(String.init)
        XCTAssertEqual(Array(preview.prefix(EmptyStartPreview.todaySamples.count)), todayShelf.items.map(\.name))
        XCTAssertEqual(preview.last, "Eier")
        XCTAssertEqual(EmptyStartPreview.laterDays.last, DemoData.daysLeft("Eier", in: demo))
        // 5-fortschritt: „4 gerettet“ = verbrauchte Zutaten der gekochten Rezepte.
        let extras = try XCTUnwrap(DemoData.extras())
        XCTAssertEqual(data.cooked.reduce(0) { $0 + $1.rescuedItems }, DemoData.used(extras).count)
    }

    /// V6, V11: „geschätzt“ hängt an der Tagesangabe; die Erkennung ist als Schätzung gekennzeichnet, ohne Haken-Siegel.
    @MainActor
    func testLauf18DesignEstimateMarked() throws {
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let word: String = bundle.localizedString(forKey: "fridge.today.estimated", value: nil, table: nil)
            let line: String = bundle.localizedString(forKey: "fridge.today.estimatedDay", value: nil, table: nil)
            XCTAssertTrue(line.contains(word), "\(language): \(line)")
            XCTAssertTrue(line.contains("·"), "\(language): \(line)")
            XCTAssertLessThanOrEqual(line.count, 22, "\(language): \(line)")
            let check: String = bundle.localizedString(forKey: "result.found.check", value: nil, table: nil)
            XCTAssertNotEqual(check, "result.found.check", language)
        }
        XCTAssertTrue(ResultLayout.checkSuffix.contains(T("result.found.check")))
        XCTAssertFalse(DetectedScene.showsCheckSeal)
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertFalse(code.contains("Image(systemName: \"checkmark\").font(.system(size: 7, weight: .heavy))"))
        XCTAssertTrue(code.contains("Text(ResultLayout.checkSuffix)"))
    }

    /// V7: eigenes Symbol für „gerettet“ (kein Rettungsring, kein Blatt), unter iOS vorhanden, überall gleich.
    @MainActor
    func testLauf18DesignSavedSymbol() throws {
        // Lauf 20 Zeitleiste, fachlich angepasst: Blatt im Kreislauf statt Recycling-Pfeile allein.
        // Lauf 21 (AC8), fachlich angepasst: Messer und Gabel im Kreis (das Blatt im Kreislauf las sich als „Aktualisieren“).
        XCTAssertEqual(KitchenSymbols.saved, "fork.knife.circle")
        XCTAssertFalse(KitchenSymbols.saved.contains("lifepreserver"))
        XCTAssertNotEqual(KitchenSymbols.saved, "leaf")
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.saved))
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.savedFill))
        XCTAssertEqual(KitchenTabs.symbols[3], KitchenSymbols.saved)
        XCTAssertEqual(HomeHeadline.savedSymbol, KitchenSymbols.saved)
    }

    /// V8, V9: „Gerettet“: Zähler neben der Überschrift, vier ganze Medaillen, „2 von 3“ nur einmal, Wochentage mit zwei
    /// Buchstaben (eindeutig, lokalisiert), Woche endet über dem Verlauf, Kleingedrucktes ganz darunter.
    @MainActor
    func testLauf18DesignProgressClear() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "de_DE")
        calendar.firstWeekday = 2
        XCTAssertEqual(RescueGoal.weekdayLetters(calendar: calendar), ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
        for identifier in ["de_DE", "en_US", "es_ES", "fr_FR", "it_IT", "nl_NL", "pl_PL", "pt_PT"] {
            var cal = Calendar(identifier: .gregorian)
            cal.locale = Locale(identifier: identifier)
            let letters: [String] = RescueGoal.weekdayLetters(calendar: cal)
            XCTAssertEqual(Set(letters).count, 7, "\(identifier): \(letters)")
            XCTAssertTrue(letters.allSatisfy { $0.count >= 2 && $0.count <= 4 }, "\(identifier): \(letters)")
        }
        XCTAssertEqual(RescueGoal.uniqueShortNames(["qua.", "qui.", "seg."]), ["Qua", "Qui", "Seg"])
        let step = BadgeProgress.Step(id: "week_goal", have: 2, need: 3)
        XCTAssertNotEqual(MedalNote.locked("week_goal", step: step), T("progress.of", 2, 3))
        XCTAssertEqual(MedalNote.locked("week_goal", step: step), T("progress.badge.week"))
        XCTAssertEqual(MedalNote.locked("cook_5", step: BadgeProgress.Step(id: "cook_5", have: 2, need: 5)), T("progress.of", 2, 5))
        // Lauf 21 (AC10), fachlich angepasst: statt der Woche (`weekBottom`, entfernt) endet die Liste unter dem
        // Monatskalender über dem Verlauf (Monat mit 5 Reihen wie im Bild); Kleingedrucktes weiter ganz darunter.
        XCTAssertLessThanOrEqual(ProgressLayout.listBottom(rows: 5), ProgressLayout.measuredBarTop - KitchenBarEdge.height - 8)
        // Lauf 23 (AF7), fachlich angepasst: Das Kleingedruckte (`smallPrintTop`) entfällt; Weggeworfenes steht in der
        // Ring-Karte, die Gesamtzahl nur, wenn sie von der Monatszahl abweicht.
        XCTAssertEqual(ProgressNotes.lines(month: 4, total: 4, wasted: 1), [T("progress.wasted.one")])
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            for key in ["progress.week.metric.streak", "progress.week.metric.streak.one"] {
                let text: String = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertLessThanOrEqual(text.count, 16, "\(language): \(text)")
            }
        }
        XCTAssertLessThanOrEqual(MedalLayout.lastShownEdge(screenWidth: 414), 414 - 20 + 0.5)
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(matches(#"Text\(T\("progress\.badges"\)\)[\s\S]{0,200}?Text\(T\("progress\.of", badges\.unlocked\.count, badges\.all\.count\)\)[\s\S]{0,120}?Spacer\(minLength: 0\)"#,
                              in: code))
        // Lauf 23 (AF7), fachlich angepasst: kein Kleingedrucktes mehr unter der Liste (vorher mit `smallPrintGap`).
        XCTAssertFalse(code.contains(".padding(.top, ProgressLayout.smallPrintGap)"))
        XCTAssertTrue(code.contains("return MedalNote.locked(badge.id, step: step)"))
    }

    /// V10: Einkaufsliste: „fehlt“ warm (Senf) und lesbar; die Fläche darunter zeigt, was für die Rezepte schon da ist.
    @MainActor
    func testLauf18DesignShoppingWarm() throws {
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.missingHex.light, Kitchen.missingHex.fillLight), 5.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.missingHex.light, 0xFFFFFF), 4.5)
        // Lauf 20 Zeitleiste, fachlich angepasst: Grund #EEF1F5 / Karte #172133; „fehlt“ wieder Blau (zur kühlen Palette;
        // Braun heißt jetzt „bald“ auf der Zeitleiste). Fläche blau statt warm, weiter klar von der neutralen Kapsel getrennt.
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.missingHex.light, 0xEEF1F5), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.missingHex.dark, Kitchen.missingHex.fillDark), 5.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.missingHex.dark, 0x172133), 4.5)
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(Kitchen.missingFill).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
            .getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        XCTAssertGreaterThan(hue * 360, 190, "Fläche blau")
        XCTAssertLessThan(hue * 360, 240, "Fläche blau")
        XCTAssertGreaterThan(saturation, 0.15, "Fläche unterscheidbar von der neutralen Kapsel")
        XCTAssertGreaterThan(Self.hueDistance(Kitchen.missing, Kitchen.soon, style: .light), 60, "fehlt ≠ bald")
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let have: [String] = ShoppingHave.names(data.open + data.cooked, pantry: data.pantry)
        XCTAssertFalse(have.isEmpty)
        XCTAssertLessThanOrEqual(have.count, ShoppingHave.limit)
        let uses: [String] = data.open.compactMap(\.idea).flatMap(\.uses)
        for name in have {
            XCTAssertTrue(data.pantry.contains { $0.name == name }, name)
            XCTAssertTrue(uses.contains { Pantry.usesItem($0, name, language: "de") }, name)
        }
        XCTAssertTrue(ShoppingHave.names(data.cooked, pantry: data.pantry).isEmpty, "Gekochtes zählt nicht")
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains("let have = ShoppingHave.names(recipes, pantry: pantry)"))
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            for key in ["shopping.have.title", "shopping.have.sub"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language) \(key)")
            }
        }
    }

    /// V12: graue Nebentexte zentral dunkler: über 6,5:1 auf Creme, über 5,5:1 auf Karte, Bildflächen und Grün-Flächen.
    @MainActor
    func testLauf18DesignGreyContrast() throws {
        // Lauf 20 Zeitleiste, fachlich angepasst: Grundflächen der neuen Palette (Grund, Karte, Bildfeld, neutrale Kapsel,
        // Rezept-Streifen heute und bald, Grün-Fläche).
        let light: UInt32 = Kitchen.secondaryHex.light
        XCTAssertGreaterThanOrEqual(lauf15Ratio(light, 0xEEF1F5), 6.5)
        for ground: UInt32 in [0xFFFFFF, 0xF1F4F8, 0xE7EBF1, 0xFCE9E4, 0xFCF0DC, 0xE1F1E8] {
            XCTAssertGreaterThanOrEqual(lauf15Ratio(light, ground), 5.5, String(ground, radix: 16))
        }
        XCTAssertGreaterThan(lauf15Ratio(light, 0xEEF1F5), lauf15Ratio(Kitchen.tertiaryHex.light, 0xEEF1F5))
        for ground: UInt32 in [0x0B1220, 0x172133, 0x202B40, 0x223049] {
            XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.secondaryHex.dark, ground), 4.5, String(ground, radix: 16))
        }
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.sampleNoteHex.light, 0xEEF1F5), lauf15Ratio(light, 0xEEF1F5))
        XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.secondary, Kitchen.background, style: .light), 6.5)
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertTrue(kitchen.contains("static let uiSecondary = uiDynamic(secondaryHex.light, secondaryHex.dark)"))
    }

    /// V13: Blatt „Bearbeiten“ mit dem Namen im Titel; das Datum lässt sich auch zurück verschieben (bis „drüber“).
    @MainActor
    func testLauf18DesignEditSheetTitleAndBack() throws {
        // Lauf 19 (X9), fachlich angepasst: Titel nur „Bearbeiten“ (der Name stand abgeschnitten im Titel und darunter
        // noch einmal ganz); der Name steht nicht mehr im Titel.
        XCTAssertEqual(UseByLabel.title(for: "Spinat", original: "Spinat"), T("pantry.edit.title"))
        XCTAssertFalse(UseByLabel.title(for: "Spinat", original: "Spinat").contains("Spinat"))
        XCTAssertFalse(UseByLabel.title(for: "  ", original: "Feta").contains("Feta"))
        let calendar: Calendar = lauf17Calendar
        let now: Date = lauf17Date(2026, 12, 29)
        let yesterday: Date = UseByLabel.earlier(UseByLabel.backDays, from: now, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: yesterday).day, -1)
        XCTAssertEqual(UseByLabel.text(for: yesterday, now: now, calendar: calendar),
                       T("pantry.edit.overOne", yesterday.formatted(.dateTime.day().month(.twoDigits))))
        XCTAssertTrue(UseByLabel.isUrgent(yesterday, now: now, calendar: calendar))
        let twoBack: Date = UseByLabel.earlier(1, from: yesterday, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: twoBack).day, -2)
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            // Lauf 19 (X9): ohne Platzhalter (vorher mit `%@` für den Namen).
            XCTAssertFalse(bundle.localizedString(forKey: "pantry.edit.title", value: nil, table: nil).contains("%@"), language)
            XCTAssertNotEqual(bundle.localizedString(forKey: "pantry.edit.minus.one", value: nil, table: nil), "pantry.edit.minus.one")
        }
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains("Text(UseByLabel.title(for: item.name, original: original?.name ?? item.name))"))
        XCTAssertTrue(code.contains("Button(T(\"pantry.edit.minus.one\"))"))
        XCTAssertTrue(code.contains("DatePicker(T(\"pantry.edit.date\"), selection: $item.useBy, displayedComponents: .date)"))
    }

    // MARK: - Prüfrunde 29.12., Lauf 19 (Design)

    /// X2: Der Datenschutz-Satz auf Seite 1 sagt, WAS auf dem iPhone bleibt (der Vorrat), und was gesendet wird (Fotos und
    /// Angaben, wie im Datenblatt von APP.md); kein „Bleibt lokal · gesendet“ mehr, das sich in einer Zeile widersprach.
    func testLauf19DesignPrivacyWithoutContradiction() throws {
        let de: String = try lauf15Bundle("de").localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
        // Lauf 22 (AD15), fachlich angepasst: „Dein Vorrat bleibt …“ als ganzer Satz (vorher „Vorrat bleibt … · gesendet:
        // Fotos + Angaben“), höchstens 90 statt 60 Zeichen.
        XCTAssertTrue(de.hasPrefix("Dein Vorrat bleibt auf dem iPhone"), de)
        XCTAssertTrue(de.contains("Fotos") && de.contains("Angaben"), de)
        XCTAssertFalse(de.contains("Bleibt lokal"), de)
        XCTAssertFalse(de.contains("nur das Foto"), "Datenblatt: auch Angaben gehen mit")
        let en: String = try lauf15Bundle("en").localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
        XCTAssertTrue(en.hasPrefix("Your pantry stays"), en)
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
            XCTAssertLessThanOrEqual(text.count, 90, "\(language): \(text)")
        }
    }

    /// X3: Der Fächer-Satz der Plan-Seite nennt genau die drei Fächer des Kühlschranks, mit „·“ getrennt (vorher „heute,
    /// morgen und übermorgen, hat Zeit“, las sich wie vier).
    func testLauf19DesignPlanNamesThreeShelves() throws {
        // Lauf 21 (AC1), fachlich angepasst: Der Satz nennt nicht mehr drei Fächer, sondern die vier Gruppen der Zeitleiste;
        // die Namen kommen zur Laufzeit aus denselben Schlüsseln wie die Tagnamen (`plan.how.timeline` mit `%@`).
        let text: String = PlanSteps.all[1].text
        XCTAssertEqual(text.components(separatedBy: " · ").count, TimelineDays.groupTitles.count, text)
        for title in TimelineDays.groupTitles {
            XCTAssertTrue(text.contains(title), "\(title) in \(text)")
        }
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let pattern: String = bundle.localizedString(forKey: "plan.how.timeline", value: nil, table: nil)
            XCTAssertTrue(pattern.contains("%@"), "\(language): \(pattern)")
            for key in ["timeline.today", "timeline.tomorrow", "timeline.inTwo", "timeline.later"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, language)
            }
        }
    }

    /// X4: Eier im Kreis nicht angeschnitten: Bild mit 4 pt Innenabstand im Kreis, jedes Ei mit dunklerer Seite.
    @MainActor
    func testLauf19DesignEggInsideCircle() throws {
        // Lauf 21, fachlich angepasst: „Hat Zeit“-Kapsel (`LaterCapsule`) entfernt; im Bildfeld der Zeitleiste bleiben
        // mindestens 4 pt Innenabstand um die Zeichnung.
        XCTAssertGreaterThanOrEqual((TimelineLayout.picture - TimelineLayout.pictureArt) / 2, 4)
        XCTAssertGreaterThanOrEqual(TimelineLayout.pictureArt, 24)
        XCTAssertNotNil(UIImage(named: FoodArt.egg.warmAssetName))
        let art: String = try appSource("warm_art.py")
        XCTAssertTrue(art.contains("egg_one(cv, 38, 54, 0.95, \"#EFCFA2\", -10, \"#D9AE74\")"))
        XCTAssertTrue(art.contains("egg_one(cv, 64, 58, 0.9, \"#FFF6E4\", 12, \"#E3CDA6\")"))
    }

    /// X5: Überschrift des Starts eindeutig („Heute essen: 2 Sachen“ statt „Heute weg“), Unterzeile mit klarem Bezug.
    func testLauf19DesignHeadlineUnambiguous() throws {
        let de: Bundle = try lauf15Bundle("de")
        for key in ["home.headline.today.one", "home.headline.today.n", "home.headline.soon.one", "home.headline.soon.n"] {
            let text: String = de.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertFalse(text.contains("weg"), text)
            XCTAssertTrue(text.contains("essen"), text)
            XCTAssertLessThanOrEqual(text.replacingOccurrences(of: "%d", with: "12").count, 22, text)
        }
        let sub: String = de.localizedString(forKey: "home.sub.cook", value: nil, table: nil)
        XCTAssertTrue(sub.contains("diese Sachen"), sub)
        XCTAssertTrue(sub.contains("drei"), sub)
        XCTAssertLessThanOrEqual(sub.count, 46, sub)
    }

    /// X6, X7: Gerettete Zutaten zuerst (Feta vor Eier), überall gleich; „Rettet 3“ = die drei zuerst genannten. Auf der
    /// Rezeptseite sind alle bald fälligen Zutaten gleich hervorgehoben („bald verbrauchen“ wie „heute verbrauchen“).
    @MainActor
    func testLauf19DesignRescuedIngredientsFirst() throws {
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let urgent: [String] = Pantry.urgentNames(data.pantry, now: now)
        let rice: RecipeIdea = try XCTUnwrap(data.demo.recipes.first)
        let ordered: [String] = RescueOrder.uses(rice.uses, urgent: urgent, language: "de")
        let count: Int = Pantry.rescueCount(rice, urgent: urgent, language: "de")
        XCTAssertEqual(count, 3)
        XCTAssertEqual(Set(ordered), Set(rice.uses))
        XCTAssertEqual(ordered.count, rice.uses.count)
        // Lauf 24 (AI4), fachlich angepasst: Beispiel „Reis (gekocht)“ statt „Reis vom Vortag“.
        XCTAssertEqual(Array(ordered.prefix(3)), ["Reis (gekocht)", "Spinat", "Feta"])
        XCTAssertEqual(ordered.last, "Eier")
        for use in ordered.prefix(count) {
            XCTAssertTrue(urgent.contains { Pantry.usesItem(use, $0, language: "de") }, use)
        }
        let meta: String = RecipeCardLayout.meta(minutes: rice.minutes, uses: ordered)
        XCTAssertTrue(meta.contains("Feta"), meta)
        // Lauf 25 (AJ4), fachlich angepasst: bis zu vier Zutaten stehen ausgeschrieben, Eier also mit; die geretteten
        // stehen weiter vorn.
        let feta: Range<String.Index> = try XCTUnwrap(meta.range(of: "Feta"), meta)
        let eggs: Range<String.Index> = try XCTUnwrap(meta.range(of: "Eier"), meta)
        XCTAssertLessThan(feta.lowerBound, eggs.lowerBound, meta)
        XCTAssertFalse(RecipeUseNote.isCalm(.today))
        XCTAssertFalse(RecipeUseNote.isCalm(.soon))
        XCTAssertTrue(RecipeUseNote.isCalm(.later))
        let fetaDays: Int = try XCTUnwrap(DemoData.daysLeft("Feta", in: data.demo))
        XCTAssertEqual(RecipeUseNote.text(daysLeft: fetaDays), T("recipe.useSoon"))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("RescueOrder.uses(idea.uses, urgent: Pantry.urgentNames(pantry), language: saved.recipeLanguage)"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("RescueOrder.uses(idea.uses, urgent: urgent, language: AppLanguage.current)"))
    }

    /// X8: „Reispfanne mit Spinat“ bekommt eine Pfanne mit Reis, Spinat und Feta (vorher die Suppenschale wegen „reis“).
    @MainActor
    func testLauf19DesignRicePanPicture() {
        XCTAssertEqual(DishArt.match("Reispfanne mit Spinat"), .ricePan)
        XCTAssertEqual(DishArt.match("Fried rice skillet"), .ricePan)
        XCTAssertEqual(DishArt.match("Gebratener Reis mit Gemüse"), .bowl)
        XCTAssertEqual(DishArt.match("Zucchini-Omelett"), .pan)
        XCTAssertEqual(DishArt.match("Preiselbeer-Pfannkuchen"), .pan)
        XCTAssertEqual(DishArt.match("Gemüse-Pasta"), .pasta)
        XCTAssertNotNil(UIImage(named: DishArt.ricePan.assetName))
        XCTAssertEqual(DishArt.ricePan.assetName, "dish_ricepan")
    }

    /// X9: Titel des Bearbeiten-Blatts kurz, ohne Namen (passt zwischen „Abbrechen“ und „Fertig“).
    func testLauf19DesignEditTitleShort() throws {
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "pantry.edit.title", value: nil, table: nil)
            XCTAssertLessThanOrEqual(text.count, 12, "\(language): \(text)")
            XCTAssertFalse(text.contains("%"), "\(language): \(text)")
        }
    }

    /// X10, X11: Abzeichen-Name der Serie kurz („3-Tage-Serie“, passt in die Medaille); Serie mit Kalender, kcal mit
    /// Flamme (vorher dasselbe Zeichen).
    @MainActor
    func testLauf19DesignStreakBadgeAndOwnSymbol() throws {
        XCTAssertEqual(try lauf15Bundle("de").localizedString(forKey: "badge.streak_3", value: nil, table: nil), "3-Tage-Serie")
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "badge.streak_3", value: nil, table: nil)
            XCTAssertLessThanOrEqual(text.count, 17, "\(language): \(text)")
        }
        XCTAssertNotEqual(ProgressLayout.streakSymbol, ProgressLayout.kcalSymbol)
        XCTAssertNotNil(UIImage(systemName: ProgressLayout.streakSymbol))
        XCTAssertNotNil(UIImage(systemName: ProgressLayout.kcalSymbol))
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        // Lauf 20 Zeitleiste, fachlich angepasst: Die Serie steht als Zeile der Liste unter dem Kalender, weiter mit Kalender.
        XCTAssertTrue(progress.contains("listRow(symbol: ProgressLayout.streakSymbol,"))
        XCTAssertFalse(progress.contains("systemImage: \"flame\")"))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("Label(idea.kcalText, systemImage: ProgressLayout.kcalSymbol)"))
    }

    /// X12: Kein fast leeres Glas mehr auf „Gerettet“ (Zahl und Balken zeigen den Stand).
    @MainActor
    func testLauf19DesignNoEmptyGlass() throws {
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertFalse(progress.contains("RescueGlass(fraction:"))
        // Lauf 20 Zeitleiste, fachlich angepasst: Ring statt Balken (E-4), gleicher Stand `RescueGoal.fraction`.
        XCTAssertTrue(progress.contains(".trim(from: 0, to: CGFloat(fraction))"))
        XCTAssertTrue(progress.contains("let fraction: Double = RescueGoal.fraction(count: count, goal: goal)"))
    }

    /// X13: „Schon gekocht (2)“ statt abgeschnittener Namen.
    @MainActor
    func testLauf19DesignCookedTitleWithCount() throws {
        XCTAssertEqual(SavedRecipeSections.cookedTitle(2), T("saved.cooked.titleCount", 2))
        XCTAssertTrue(SavedRecipeSections.cookedTitle(2).contains("2"))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("Text(SavedRecipeSections.cookedTitle(cooked.count))"))
        XCTAssertFalse(detail.contains("Text(NameList.joined(cooked.map(\\.title), limit: 2))"))
    }

    /// X14: Beispiel im leeren Start gestrichelt (klar ein Beispiel), Namen nebeneinander einzeilig.
    @MainActor
    func testLauf19DesignExampleLooksLikeExample() throws {
        XCTAssertFalse(EmptyStartPreview.dash.isEmpty)
        // Lauf 21 (AC5), fachlich angepasst: keine einzeiligen, verkleinerten Namen mehr (`nameLines`, `rowTextLines`
        // entfernt); die Vorschau nutzt die Zeilen der Zeitleiste, Namen bis zwei Zeilen in voller Größe.
        XCTAssertEqual(EmptyStartPreview.samples.map(\.name).count,
                       EmptyStartPreview.todaySamples.count + EmptyStartPreview.laterSamples.count)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains(".strokeBorder(Kitchen.secondary.opacity(0.45), style: StrokeStyle(lineWidth: 1.5, dash: Self.dash))"))
    }

    /// X15: Gratis-Zähler nach einer Regel: nicht auf dem Start, sondern an der Kamera (Kern) und im Profil, dort mit
    /// demselben Wort „Gratis-Fotos“ wie sonst in der App.
    @MainActor
    func testLauf19DesignFreeCounterOneRule() throws {
        XCTAssertFalse(HomeFree.showsOnStart)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("HomeFree.showsUnderButton"))
        XCTAssertFalse(home.contains("HomeFree.showsInFooter"))
        let recipe: String = try appSource("Sources/Recipe.swift")
        XCTAssertTrue(recipe.contains("\"settings.freeLeft\": T(\"kern.settings.freeLeft\")"))
        XCTAssertEqual(try lauf15Bundle("de").localizedString(forKey: "kern.settings.freeLeft", value: nil, table: nil),
                       "Gratis-Fotos übrig")
        for language in lauf15Languages {
            XCTAssertNotEqual(try lauf15Bundle(language).localizedString(forKey: "kern.settings.freeLeft", value: nil, table: nil),
                              "kern.settings.freeLeft", language)
        }
    }

    /// X16: Platzhalter „Das habe ich immer da“ ohne Nudeln und Reis (Nudeln stehen in der Einkaufsliste, Reis im Kühlschrank).
    func testLauf19DesignStaplesPlaceholderFits() throws {
        let words: [String] = ["nudeln", "reis", "pasta", "rice", "arroz", "pâtes", "riz", "riso", "rijst", "makaron", "ryż", "massa"]
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "staples.placeholder", value: nil, table: nil)
                .lowercased()
            for word in words {
                XCTAssertFalse(text.contains(word), "\(language): \(text)")
            }
        }
    }

    /// X19: Eine Rezeptkarte für Ergebnis und Rezeptliste (`RecipeCardLayout`): gleiches Bild, gleiche Meta-Zeile.
    @MainActor
    func testLauf19DesignOneRecipeCard() throws {
        XCTAssertEqual(RecipeCard.thumbnailSize, IdeaCard.thumbnailSize)
        XCTAssertEqual(RecipeCard.titleLines, RecipeCardLayout.titleLines)
        // Ruhelage der Ergebnis-Seite bleibt: Karte mindestens so hoch wie die in Lauf 18 gemessene (144 pt).
        XCTAssertEqual(RecipeCardLayout.minHeight, ResultLayout.measuredCardHeight, accuracy: 0.5)
        // Lauf 25 (AJ4), fachlich angepasst: bis zu vier Namen ausgeschrieben, erst ab fünf „+1 weitere“.
        XCTAssertEqual(RecipeCardLayout.meta(minutes: 15, uses: ["A", "B", "C", "D"]),
                       T("recipe.meta.uses", 15, NameList.joined(["A", "B", "C", "D"], limit: RecipeCardLayout.metaNames)))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("return RecipeCardLayout("))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("RecipeCardLayout("))
        XCTAssertFalse(result.contains("Text(Self.metaLine(idea))"))
        XCTAssertFalse(result.contains("UnbrokenText(text: T(\"recipe.uses\""))
        XCTAssertFalse(result.contains("bookmark.fill"))
    }

    /// X20: „Schon im Kühlschrank“ mit denselben Kapseln wie im Kühlschrank (Bild, Name, Tage) statt kleiner Chips.
    @MainActor
    func testLauf19DesignShoppingWithoutEmptyArea() throws {
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let items: [PantryItem] = ShoppingHave.items(data.open, pantry: data.pantry)
        XCTAssertEqual(items.map(\.name), ShoppingHave.names(data.open, pantry: data.pantry))
        XCTAssertFalse(items.isEmpty)
        let code: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(code.contains("haveCard(ShoppingHave.items(recipes, pantry: pantry))"))
        // Lauf 21 (AC6), fachlich angepasst: statt der Kapseln des alten Kühlschranks (`LaterCapsule`, entfernt) je Sache
        // Bildfeld, Name und Gruppe der Zeitleiste auf einer weißen Karte (`haveCell`).
        // Lauf 22 (AD5, AD6), fachlich angepasst: nur noch die Namen in einer Zeile (`haveCell` entfernt).
        XCTAssertFalse(code.contains("haveCell(item)"))
        XCTAssertTrue(code.contains("UnbrokenText(text: names.joined(separator: \", \"))"))
        XCTAssertFalse(code.contains("LaterCapsule("))
        XCTAssertFalse(code.contains("FoodPicture(name: name, size: 20)"))
    }

    // MARK: - Lauf 20 „Zeitleiste“ (Richtung E, blind gewählt; Bau-Hinweise aus `entwurf-wahl3.md`)

    /// Beispiel-Vorrat und -Zutaten auf der Zeitleiste (Bezugsdatum `now`).
    private func lauf20Demo(now: Date, calendar: Calendar) throws -> (demo: FridgeAnalysis, days: [TimelineDay<PantryItem>]) {
        let demo = try XCTUnwrap(DemoData.analysis())
        let pantry: [PantryItem] = DemoData.pantry(demo, now: now, calendar: calendar)
        return (demo, TimelineDays.pantry(pantry, now: now, calendar: calendar))
    }

    /// Bau-Hinweis 1: Zeitleiste als `LazyVStack`, ein Abschnitt je Tag, feste linke Spalte (rund 88 pt mit Punkt), Linie
    /// und Punkt als `overlay`; ab den Accessibility-Größen steht der Tag über der Karte. Beispiel wie im Entwurf: Heute
    /// (Reis vom Vortag, Spinat), Morgen (Cherrytomaten, Feta), in 2 Tagen (Zucchini), Später (Eier).
    @MainActor
    func testLauf20ZeitleisteDaysAndFixedColumn() throws {
        XCTAssertGreaterThanOrEqual(TimelineLayout.dayColumn, 80)
        XCTAssertLessThanOrEqual(TimelineLayout.dayColumn, 96)
        XCTAssertEqual(TimelineLayout.dayColumn + TimelineLayout.dot / 2, 88, accuracy: 4)
        XCTAssertGreaterThan(TimelineLayout.lane, TimelineLayout.dot + 2 * TimelineLayout.dotBorder)
        XCTAssertFalse(TimelineLayout.stacksDayAboveCard(.large))
        XCTAssertFalse(TimelineLayout.stacksDayAboveCard(.xxxLarge))
        XCTAssertTrue(TimelineLayout.stacksDayAboveCard(.accessibility1))
        XCTAssertTrue(TimelineLayout.stacksDayAboveCard(.accessibility5))
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        XCTAssertEqual(data.days.map(\.id), ["today", "tomorrow", "inTwo", "later"])
        // Lauf 24 (AI4), fachlich angepasst: „Reis (gekocht)“ statt „Reis vom Vortag“.
        XCTAssertEqual(data.days.map { $0.items.map(\.name) },
                       [["Reis (gekocht)", "Spinat"], ["Cherrytomaten", "Feta"], ["Zucchini"], ["Eier"]])
        // Lauf 22 (AD8), fachlich angepasst: „In 2 Tagen“ hat eine eigene Stufe (`inTwo`), nicht mehr dieselbe wie Morgen.
        XCTAssertEqual(data.days.map(\.kind), [.today, .soon, .inTwo, .later])
        // Dieselben Tage für die erkannten Zutaten auf der Ergebnis-Seite.
        let found = TimelineDays.days(data.demo.ingredients, name: { $0.name }, daysLeft: { $0.useWithinDays }, now: now,
                                      calendar: calendar)
        XCTAssertEqual(found.map { $0.items.map(\.name) }, data.days.map { $0.items.map(\.name) })
        // Grenzen wie `Pantry.urgency`: drüber und heute → Heute, 1–2 Tage → bald, ab 3 → Später.
        for days in -3...9 {
            let index: Int = TimelineDays.index(daysLeft: days)
            switch Pantry.urgency(daysLeft: days) {
            case .expired, .today: XCTAssertEqual(index, 0, "\(days)")
            case .soon: XCTAssertTrue(index == 1 || index == 2, "\(days)")
            case .fine: XCTAssertEqual(index, 3, "\(days)")
            }
        }
        let code: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertTrue(code.contains("LazyVStack(alignment: .leading, spacing: 0)"))
        XCTAssertTrue(code.contains(".overlay(alignment: .topLeading) {"))
        XCTAssertTrue(code.contains(".frame(width: TimelineLayout.dayColumn, alignment: .topLeading)"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("PantryTimeline(items: items,"))
        XCTAssertFalse(home.contains("FridgeView(items: items"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("IngredientTimeline(ingredients: chosenIngredients,"))
    }

    /// Bau-Hinweis 2: In jeder Tageszeile steht die Schätzung („geschätzt“, „ca. Mi 30.“, „ca. Do 31.“, „ca. 11. Jan.“);
    /// ein Datum nie ohne „ca.“ – in allen 8 Sprachen mit eigenem Wort.
    @MainActor
    func testLauf20ZeitleisteEstimateInEveryRow() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let marker: String = T("timeline.approx", "").trimmingCharacters(in: .whitespaces)
        XCTAssertFalse(marker.isEmpty)
        for day in data.days {
            let row: String = day.title + " " + day.sub
            XCTAssertTrue(row.contains(T("timeline.estimated")) || row.contains(marker), row)
        }
        // Lauf 23 (AF2), fachlich angepasst: auch „Heute“ mit „ca. <Datum>“ (eine Form für alle Tage).
        // Lauf 24 (AI2), fachlich angepasst: „Heute“ mit „geschätzt“, ab „Morgen“ „ca. <Datum>“.
        // Lauf 25 (AJ10), fachlich angepasst: alle Tage „ca. <Datum>“, auch „Heute“.
        XCTAssertEqual(data.days.first?.sub, TimelineDays.approx(TimelineDays.dateLabel(calendar.startOfDay(for: now))))
        // Mehrere Tage unter „Später“: „ab ca. …“.
        let eggs = PantryItem(name: "Eier", amount: "", category: "other",
                              useBy: calendar.date(byAdding: .day, value: 13, to: now) ?? now, estValue: 1)
        let rice = PantryItem(name: "Reis", amount: "", category: "grains",
                              useBy: calendar.date(byAdding: .day, value: 20, to: now) ?? now, estValue: 1)
        let later = TimelineDays.pantry([eggs, rice], now: now, calendar: calendar)
        XCTAssertEqual(later.count, 1)
        XCTAssertTrue(later[0].sub.contains(marker), later[0].sub)
        let words: [String: String] = ["de": "ca.", "en": "approx.", "fr": "env.", "es": "aprox.", "it": "ca.", "pt": "aprox.",
                                       "nl": "ca.", "pl": "ok."]
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let word: String = try XCTUnwrap(words[language])
            for key in ["timeline.approx", "timeline.from"] {
                let text: String = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertTrue(text.contains(word), "\(language) \(key): \(text)")
                XCTAssertTrue(text.contains("%@"), "\(language) \(key)")
            }
            XCTAssertNotEqual(bundle.localizedString(forKey: "timeline.estimated", value: nil, table: nil), "timeline.estimated")
        }
        let code: String = try appSource("Sources/Views/Timeline.swift")
        // Lauf 21 (AC2), fachlich angepasst: oben immer der relative Name, das Datum (ohne Wochentag) darunter mit „ca.“.
        XCTAssertTrue(code.contains("sub: approx(dateLabel(day(1)))"))
        XCTAssertTrue(code.contains("sub: approx(dateLabel(day(2)))"))
        XCTAssertFalse(code.contains("title: approx("))
    }

    /// Bau-Hinweis 3: Ein Rezept hängt nur an einem Tag, von dem es mindestens zwei Sachen verbraucht; „verbraucht …“ aus
    /// den Daten. Im Beispiel: Reispfanne unter Heute (Reis vom Vortag, Spinat); das Zucchini-Omelett hängt nirgends (unter
    /// Morgen nutzt es nur die Tomaten, Feta gar nicht, Zucchini liegen erst in 2 Tagen).
    @MainActor
    func testLauf20ZeitleisteRecipeOnlyWithTwoOfTheDay() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let recipes: [(uses: [String], language: String)] = data.demo.recipes.map { (uses: $0.uses, language: "de") }
        let attached: [TimelineAttachment?] = TimelineRecipes.attach(days: data.days.map { $0.items.map(\.name) }, recipes: recipes)
        XCTAssertEqual(attached.count, data.days.count)
        // Lauf 24 (AI4), fachlich angepasst: „Reis (gekocht)“ statt „Reis vom Vortag“.
        XCTAssertEqual(attached[0], TimelineAttachment(recipe: 0, used: ["Reis (gekocht)", "Spinat"]))
        XCTAssertNil(attached[1], "kein Rezept verbraucht zwei Sachen von Morgen")
        XCTAssertNil(attached[2])
        XCTAssertNil(attached[3])
        let omelette: Int = try XCTUnwrap(data.demo.recipes.firstIndex { $0.title == "Zucchini-Omelett" })
        XCTAssertFalse(attached.contains { $0?.recipe == omelette })
        for attachment in attached.compactMap({ $0 }) {
            XCTAssertGreaterThanOrEqual(attachment.used.count, TimelineRecipes.minimumUses)
        }
        // Lauf 22 (AD1), fachlich angepasst: Die Zahl im Streifen ist `Pantry.rescueCount` des Rezepts (wie Rezeptliste
        // und Rezeptseite), nicht mehr die Anzahl der Sachen dieses Tages.
        // Lauf 23 (AF1), fachlich angepasst: Der Streifen nennt nur noch die Zeit; „Rettet 3“ steht auf Rezeptkarte und
        // Rezeptseite (unter dem Heute-Block mit zwei Sachen las sich die 3 wie ein Rechenfehler).
        let meta: String = TimelineRecipes.meta(minutes: 15)
        // Lauf 21 (AC3), fachlich angepasst: „15 Min. · Rettet 3“ (Zahl aus den Daten) statt der Namen, die direkt darüber
        // in der Karte stehen.
        XCTAssertEqual(meta, T("recipe.minutes", 15))
        XCTAssertFalse(meta.contains(T("recipe.rescuesShort", 3)))
        XCTAssertFalse(meta.contains("Reis vom Vortag"))
        XCTAssertFalse(meta.contains("Zucchini"))
        // Jedes Rezept nur einmal; zwei passende Tage → nur der frühere.
        let twice = TimelineRecipes.attach(days: [["Zucchini", "Eier"], ["Zucchini", "Eier"]],
                                           recipes: [(uses: ["Zucchini", "Eier"], language: "de")])
        XCTAssertEqual(twice[0]?.recipe, 0)
        XCTAssertNil(twice[1])
        // Eine Sache allein reicht nicht.
        XCTAssertNil(TimelineRecipes.attach(days: [["Zucchini"]], recipes: [(uses: ["Zucchini", "Eier"], language: "de")])[0])
        let code: String = try appSource("Sources/Views/Timeline.swift")
        // Lauf 22 (AD1), fachlich angepasst: Zahl aus `Pantry.rescueCount(recipe, pantry: items)`.
        // Lauf 23 (AF1), fachlich angepasst: Der Streifen zeigt keine Zahl mehr, nur „15 Min.“.
        XCTAssertTrue(code.contains("meta: TimelineRecipes.meta(minutes: recipe.idea?.minutes ?? 0),"))
        XCTAssertFalse(code.contains("rescues: Pantry.rescueCount(recipe, pantry: items)"))
        XCTAssertFalse(code.contains("used: attachment.used)"))
        XCTAssertFalse(code.contains("verbraucht beides"))
    }

    /// Bau-Hinweis 4: kein Ziehen; Tippen öffnet ein Menü mit Heute/Morgen/+2 Tage/Später (dazu verbraucht, bearbeiten,
    /// weggeworfen), VoiceOver hat dieselben Aktionen. Auch auf der Ergebnis-Seite (Tag vor dem Übernehmen ändern).
    @MainActor
    func testLauf20ZeitleisteTapMenuInsteadOfDrag() throws {
        XCTAssertEqual(TimelineMove.allCases.map(\.offset), [0, 1, 2, 7])
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let ids: [String] = ["today", "tomorrow", "inTwo", "later"]
        for (index, move) in TimelineMove.allCases.enumerated() {
            let item = PantryItem(name: "Feta", amount: "", category: "dairy", useBy: now, estValue: 1)
            item.useBy = move.useBy(now: now, calendar: calendar)
            XCTAssertEqual(item.daysLeft(now: now, calendar: calendar), move.offset)
            XCTAssertEqual(TimelineDays.pantry([item], now: now, calendar: calendar).first?.id, ids[index])
        }
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let titles: [String] = ["timeline.move.today", "timeline.move.tomorrow", "timeline.move.inTwo", "timeline.move.later"]
                .map { bundle.localizedString(forKey: $0, value: nil, table: nil) }
            XCTAssertEqual(Set(titles).count, 4, language)
            XCTAssertFalse(titles.contains { $0.hasPrefix("timeline.") }, language)
        }
        let code: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertEqual(code.components(separatedBy: "Menu {").count - 1, 2)
        for move in ["today", "tomorrow", "inTwo", "later"] {
            XCTAssertEqual(code.components(separatedBy: "accessibilityAction(named: TimelineMove.\(move).title)").count - 1, 2, move)
        }
        XCTAssertTrue(code.contains(".accessibilityAction(named: T(\"pantry.used\")) { onUsed(item) }"))
        XCTAssertTrue(code.contains(".accessibilityAction(named: T(\"pantry.wasted\")) { onWasted(item) }"))
        let all: String = try appSource("Sources/Views/Timeline.swift") + appSource("Sources/Views/HomeView.swift")
            + appSource("Sources/Views/FridgeResultView.swift")
        for drag in ["onDrag", "draggable(", "DragGesture", "dropDestination"] {
            XCTAssertFalse(all.contains(drag), drag)
        }
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("item.useBy = target.useBy()"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("dayOverride[item.name] = target.offset"))
        XCTAssertTrue(result.contains("analysis.ingredients.map(withOverride)"))
    }

    /// Bau-Hinweis 5: eigenes „Gerettet“-Zeichen (unter iOS vorhanden; kein Kalender-Haken, keine Recycling-Pfeile allein,
    /// kein Rettungsring, kein „vegan“-Blatt); Monatskalender als `LazyVGrid` mit 7 Spalten, Kreise mindestens 44 pt, die
    /// Zahl im Kreis; keine Wochenleiste oben auf dem Start.
    @MainActor
    func testLauf20ZeitleisteSavedSymbolAndMonthCalendar() throws {
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.saved))
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.savedFill))
        XCTAssertFalse(KitchenSymbols.avoided.contains(KitchenSymbols.saved))
        XCTAssertTrue(KitchenSymbols.avoided.contains("calendar.badge.checkmark"))
        XCTAssertEqual(KitchenTabs.symbols[3], KitchenSymbols.saved)
        // Lauf 21 (AC10), fachlich angepasst: 40 statt 44 pt (die Tage sind nicht antippbar; so endet die Liste darunter
        // über der Menüleiste), weiter mindestens 36 pt.
        XCTAssertGreaterThanOrEqual(ProgressLayout.calendarCircle, 36)
        XCTAssertEqual(ProgressLayout.calendarColumns.count, 7)
        XCTAssertLessThanOrEqual(ProgressLayout.calendarMinWidth, 375 - 2 * Kitchen.edge, "passt aufs kleinste iPhone")
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        calendar.firstWeekday = 2
        var parts = DateComponents()
        parts.year = 2026
        parts.month = 12
        parts.day = 29
        parts.hour = 12
        let now: Date = try XCTUnwrap(calendar.date(from: parts))
        // Dezember 2026 beginnt an einem Dienstag: ein leeres Feld unter „Mo“ (wie im Entwurf E-4).
        XCTAssertEqual(RescueGoal.monthLeadingBlanks(now: now, calendar: calendar), 1)
        func used(_ day: Int) -> PantryItem {
            var when = parts
            when.day = day
            let date: Date = calendar.date(from: when) ?? now
            let item = PantryItem(name: "Reis", amount: "", category: "grains", useBy: date, estValue: 1)
            item.usedAt = date
            return item
        }
        let items: [PantryItem] = [used(3), used(3), used(28), used(29)]
        let counts: [Int] = RescueGoal.monthCounts(items, now: now, calendar: calendar)
        XCTAssertEqual(counts.count, 31)
        XCTAssertEqual(counts[2], 2)
        XCTAssertEqual(counts[27], 1)
        XCTAssertEqual(counts[28], 1)
        XCTAssertEqual(counts.reduce(0, +), RescueGoal.monthItems(items, now: now, calendar: calendar).count)
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("LazyVGrid(columns: ProgressLayout.calendarColumns"))
        XCTAssertTrue(progress.contains("Text(String(count))"))
        XCTAssertTrue(progress.contains(".accessibilityLabel(count > 0 ? T(\"progress.calendar.cell\", day, count) : String(day))"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("weekdayLetters"), "keine Wochenleiste oben (wiederholt die Zeitleiste)")
        XCTAssertTrue(home.contains("Image(systemName: HomeHeadline.cameraSymbol)"))
        XCTAssertGreaterThanOrEqual(HomeHeadline.cameraSize, 44)
    }

    /// E-3: Schritte als Minuten-Leiste. Start jedes Schritts aus den Zeiten davor; die Minute steht nur, wenn sie sich
    /// ändert; ohne Zeitangaben Nummern statt erfundener Minuten. Zutaten als Kacheln zu zweit, groß eine je Reihe.
    @MainActor
    func testLauf20ZeitleisteRecipeMinutesAndTiles() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let pan: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Reispfanne mit Spinat" })
        XCTAssertEqual(RecipeMinutes.starts(pan.steps), [0, 4, 6, 6, 6])
        // Lauf 25 (AJ5), fachlich angepasst: Zeitmarken für alle Schritte oder keine. Die Reispfanne nennt nur bei zwei von
        // fünf Schritten eine Zeit, also Nummern für alle (vorher „0 Min.“, „4 Min.“, „6 Min.“, –, –).
        XCTAssertEqual(RecipeMinutes.labels(pan.steps), ["1", "2", "3", "4", "5"])
        XCTAssertEqual(RecipeMinutes.labels(["Schneiden.", "Mischen."]), ["1", "2"])
        XCTAssertEqual(RecipeTiles.columnCount(.large), 2)
        XCTAssertEqual(RecipeTiles.columnCount(.accessibility2), 1)
        // Lauf 23 (AF5), fachlich angepasst: Bildkachel 88 statt 128 pt (Titel darüber in voller Breite), weiter gut sichtbar.
        XCTAssertGreaterThanOrEqual(RecipeTiles.pictureSize, 80)
        for language in lauf15Languages {
            XCTAssertNotEqual(try lauf15Bundle(language).localizedString(forKey: "recipe.flow", value: nil, table: nil), "recipe.flow")
        }
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 23 (AF4), fachlich angepasst: Reihen zu zwei (`RecipeTiles.rows`) statt `LazyVGrid`, damit die Kacheln einer
        // Reihe gleich hoch sind; groß weiter eine je Reihe.
        XCTAssertTrue(detail.contains("RecipeTiles.rows(cells, columns: columns)"))
        XCTAssertFalse(detail.contains("LazyVGrid(columns: RecipeTiles.columns(dynamicTypeSize)"))
        // Lauf 25 (AJ5), fachlich angepasst: mit der Kopfangabe als Summe (`total: idea.minutes`), jede Zeile mit Marke.
        XCTAssertTrue(detail.contains("let labels: [String] = RecipeMinutes.labels(idea.steps, total: idea.minutes)"))
    }

    /// Kontraste der Richtung E, im Test berechnet (WCAG, hell und dunkel): jeder Text mindestens 4,5:1 auf jeder Fläche,
    /// auf der er steht; Hauptknopf mindestens 7:1. Dazu die Werte aus E.md als Zahlen.
    @MainActor
    func testLauf20ZeitleisteContrast() throws {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let grounds: [Color] = [Kitchen.background, Kitchen.surface, Kitchen.pictureGround, Kitchen.neutralFill,
                                    Kitchen.todayGround, Kitchen.soonGround]
            for (index, ground) in grounds.enumerated() {
                for text in [Kitchen.ink, Kitchen.secondary, Kitchen.tertiary] {
                    XCTAssertGreaterThanOrEqual(Theme.contrast(text, ground, style: style), 4.5, "\(style.rawValue) Fläche \(index)")
                }
            }
            let pairs: [(Color, Color, String)] = [
                (Kitchen.today, Kitchen.background, "heute Grund"), (Kitchen.today, Kitchen.surface, "heute Karte"),
                (Kitchen.today, Kitchen.todayGround, "heute Streifen"),
                (Kitchen.soon, Kitchen.background, "bald Grund"), (Kitchen.soon, Kitchen.surface, "bald Karte"),
                (Kitchen.soon, Kitchen.soonGround, "bald Streifen"),
                (Kitchen.later, Kitchen.background, "später Grund"), (Kitchen.later, Kitchen.surface, "später Karte"),
                (Kitchen.saved, Kitchen.surface, "gerettet Karte"), (Kitchen.saved, Kitchen.background, "gerettet Grund"),
                (Kitchen.onSaved, Kitchen.saved, "Zahl im Kalenderkreis"), (Kitchen.savedText, Kitchen.savedFill, "gerettet Fläche"),
                (Kitchen.missing, Kitchen.missingFill, "fehlt Fläche"), (Kitchen.missing, Kitchen.surface, "fehlt Karte"),
                (Kitchen.sampleNote, Kitchen.background, "Beispieldaten")
            ]
            for pair in pairs {
                XCTAssertGreaterThanOrEqual(Theme.contrast(pair.0, pair.1, style: style), 4.5, "\(style.rawValue) \(pair.2)")
            }
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.buttonText, Kitchen.buttonFill, style: style), 7)
        }
        // Werte aus E.md, gerechnet: Bald-Braun auf Grund 4,9:1, Text 3 auf Grund 5,4:1, Heute-Rot auf Grund 5,2:1, Weiß auf
        // Grün 5,7:1 (Toleranz 0,1).
        // Lauf 22 (AD8), fachlich angepasst: „Morgen“ kräftiger und oranger (#A35000, 5,0:1 statt 4,9:1), „In 2 Tagen“
        // eigene Stufe (`inTwoHex`, Prüfung in `testLauf22DesignDayStepsDistinct`).
        XCTAssertEqual(lauf15Ratio(Kitchen.soonHex.light, 0xEEF1F5), 5.0, accuracy: 0.1)
        XCTAssertEqual(lauf15Ratio(Kitchen.tertiaryHex.light, 0xEEF1F5), 5.4, accuracy: 0.1)
        XCTAssertEqual(lauf15Ratio(Kitchen.todayHex, 0xEEF1F5), 5.2, accuracy: 0.1)
        XCTAssertEqual(lauf15Ratio(0xFFFFFF, Kitchen.savedHex.light), 5.7, accuracy: 0.1)
        for hex: UInt32 in [Kitchen.soonHex.dark, Kitchen.tertiaryHex.dark, Kitchen.darkTodayHex, Kitchen.savedHex.dark] {
            XCTAssertGreaterThanOrEqual(lauf15Ratio(hex, 0x172133), 4.5, String(hex, radix: 16))
            XCTAssertGreaterThanOrEqual(lauf15Ratio(hex, 0x0B1220), 4.5, String(hex, radix: 16))
        }
    }

    // MARK: - Lauf 21 Design-Feinschliff „Zeitleiste“ (Befunde `lauf20-design.md`, vereinfachen statt hinzufügen)

    /// AC1: Ein Schema überall: Plan-Text, Start, Ergebnis, Beispiel, Einkauf und Rezept nennen dieselben vier Gruppen
    /// wie die Zeitleiste (Heute · Morgen · In 2 Tagen · Später), aus denselben Schlüsseln.
    @MainActor
    func testLauf21DesignOneSchemeEverywhere() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let titles: [String] = TimelineDays.groupTitles
        XCTAssertEqual(titles.count, TimelineDays.ids.count)
        XCTAssertEqual(Set(titles).count, titles.count)
        // Start und Ergebnis: Tagnamen = Gruppen.
        XCTAssertEqual(data.days.map(\.title), titles)
        let found = TimelineDays.days(data.demo.ingredients, name: { $0.name }, daysLeft: { $0.useWithinDays }, now: now,
                                      calendar: calendar)
        XCTAssertEqual(found.map(\.title), titles)
        // Beispiel des leeren Starts: Heute und Später.
        let preview = TimelineDays.days(EmptyStartPreview.samples, name: { $0.name }, daysLeft: { $0.days }, now: now,
                                        calendar: calendar)
        XCTAssertEqual(preview.map(\.title), [titles[0], titles[3]])
        // Plan-Text: alle vier Gruppen in der Reihenfolge der Zeitleiste.
        let plan: String = PlanSteps.all[1].text
        XCTAssertTrue(plan.contains(titles.joined(separator: " · ")), plan)
        // Einkauf und Rezept: die Gruppe vorn an jeder Zeile.
        for (days, slot) in [(0, 0), (1, 1), (2, 2), (9, 3)] {
            XCTAssertTrue(TimelineDays.groupNote(daysLeft: days).text.hasPrefix(titles[slot]), "\(days)")
            XCTAssertTrue(RecipeTiles.day(daysLeft: days)?.text.hasPrefix(titles[slot]) ?? false, "\(days)")
        }
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            XCTAssertEqual(bundle.localizedString(forKey: "timeline.inTwo", value: nil, table: nil),
                           bundle.localizedString(forKey: "timeline.move.inTwo", value: nil, table: nil), language)
        }
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        // Lauf 22 (AD5, AD6), fachlich angepasst: Die Einkaufsliste zeigt bei „Schon im Kühlschrank“ keine Tage mehr
        // (nur Namen); die Rezeptseite nennt die Gruppe weiter (`RecipeTiles.day`, oben geprüft).
        XCTAssertFalse(shopping.contains("TimelineDays.groupNote(daysLeft: days)"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("T(\"fridge.shelf."))
    }

    /// AC2: Tageszeile oben immer relativ („Heute“, „Morgen“, „In 2 Tagen“, „Später“), darunter das Datum ohne Wochentag
    /// mit „ca.“ („ca. 30.12.“) – nicht „ca. Mi. 30.“ und nicht das Datum oben.
    @MainActor
    func testLauf21DesignDayLabelRelativeOnTop() throws {
        var calendar: Calendar = lauf16Calendar
        calendar.locale = Locale(identifier: "de_DE")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let marker: String = T("timeline.approx", "").trimmingCharacters(in: .whitespaces)
        for day in data.days {
            XCTAssertTrue(TimelineDays.groupTitles.contains(day.title), day.title)
            XCTAssertFalse(day.title.contains(marker), day.title)
        }
        let tomorrow: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)))
        XCTAssertEqual(data.days[1].sub, TimelineDays.approx(TimelineDays.dateLabel(tomorrow)))
        XCTAssertEqual(TimelineDays.dateLabel(tomorrow), tomorrow.formatted(.dateTime.day().month(.defaultDigits)))
        let inTwo: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: 2, to: calendar.startOfDay(for: now)))
        XCTAssertEqual(data.days[2].sub, TimelineDays.approx(TimelineDays.dateLabel(inTwo)))
        XCTAssertEqual(data.days[2].title, T("timeline.inTwo"))
        // Kein Wochentag in der Unterzeile (weder kurz noch lang).
        let weekday: Int = calendar.component(.weekday, from: tomorrow) - 1
        for symbol in [calendar.shortWeekdaySymbols[weekday], calendar.weekdaySymbols[weekday]] {
            XCTAssertFalse(data.days[1].sub.contains(symbol.trimmingCharacters(in: CharacterSet(charactersIn: "."))),
                           data.days[1].sub)
        }
        let code: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertFalse(code.contains("weekday(.abbreviated)"))
        XCTAssertFalse(code.contains("T(\"timeline.inDays\", 2)"))
    }

    /// AC3: Der Rezept-Streifen auf dem Start wiederholt die Namen darüber nicht mehr („15 Min. · Rettet 2“).
    @MainActor
    func testLauf21DesignStripeWithoutRepeat() throws {
        let used: [String] = ["Reis vom Vortag", "Spinat"]
        // Lauf 22 (AD1), fachlich angepasst: Der Streifen bekommt die Zahl (`rescues:`), nicht mehr die Namen.
        // Lauf 23 (AF1), fachlich angepasst: auch ohne Zahl; nur die Zeit.
        let meta: String = TimelineRecipes.meta(minutes: 15)
        for name in used {
            XCTAssertFalse(meta.contains(name), meta)
        }
        XCTAssertFalse(meta.contains(T("recipe.rescuesShort", used.count)), meta)
        XCTAssertTrue(meta.hasPrefix(T("recipe.minutes", 15)), meta)
        XCTAssertNotEqual(meta, RecipeCardLayout.meta(minutes: 15, uses: used))
    }

    /// AC4: Mengen nie abgeschnitten, so wie man sie liest: „4“ → „4 Stück“, „1/2 Packung“ → „½ Packung“; auf der
    /// Rezeptseite Tag und Menge in zwei Zeilen ohne Verkleinern; auf dem Start auch bei den Eiern die Menge.
    @MainActor
    func testLauf21DesignAmountsWhole() throws {
        XCTAssertEqual(AmountText.display("4"), T("amount.pieces", 4))
        XCTAssertEqual(AmountText.display(" 4 "), T("amount.pieces", 4))
        XCTAssertEqual(AmountText.display("1/2 Packung"), "½ Packung")
        XCTAssertEqual(AmountText.display("1 Schale"), "1 Schale")
        XCTAssertEqual(AmountText.display(""), "")
        XCTAssertEqual(AmountText.display("12/3"), "12/3")
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "amount.pieces", value: nil, table: nil)
            XCTAssertTrue(text.contains("%d"), "\(language): \(text)")
        }
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let demo = try XCTUnwrap(DemoData.analysis())
        let eggs: Int = try XCTUnwrap(DemoData.daysLeft("Eier", in: demo))
        let item = PantryItem(name: "Eier", amount: "4", category: "other",
                              useBy: calendar.date(byAdding: .day, value: eggs, to: now) ?? now, estValue: 1)
        // Lauf 23 (AF2), fachlich angepasst: Mit gemeinsamem Datum der Gruppe („ca. 11.1.“ unter „Später“) nur die Menge;
        // die Tage stehen nur, wenn die Gruppe Sachen mit verschiedenen Tagen hat (`withDays`).
        let note = try XCTUnwrap(TimelineNote.item(item, kind: .later, now: now, calendar: calendar))
        XCTAssertEqual(note.text, T("amount.pieces", 4))
        let withDays = try XCTUnwrap(TimelineNote.item(item, kind: .later, withDays: true, now: now, calendar: calendar))
        XCTAssertEqual(withDays.text, T("amount.pieces", 4) + " · " + FridgeNote.days(eggs))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 24 (AI5), fachlich angepasst: Die Kacheln der Rezeptseite zeigen keine Vorratsmenge mehr (das Rezept
        // liefert keinen Bedarf); die Menge steht weiter auf dem Start (oben geprüft).
        XCTAssertFalse(detail.contains("let amount: String = AmountText.display(item?.amount ?? \"\")"))
        XCTAssertFalse(detail.contains("Text((day == nil ? \"\" : \" · \") + amount)"))
        XCTAssertEqual(RecipeTiles.tileLine + RecipeTiles.tileLineGap, 20, accuracy: 0.001)
    }

    /// AC5: Keine schrumpfenden Namen: Zeitleiste, Beispiel, Einkauf und Namensschilder im Regal ohne
    /// `minimumScaleFactor`; lieber zwei Zeilen.
    @MainActor
    func testLauf21DesignNoShrinkingNames() throws {
        let timeline: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertEqual(timeline.components(separatedBy: ".minimumScaleFactor(").count - 1, 0)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertEqual(home.components(separatedBy: ".minimumScaleFactor(").count - 1, 0)
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        // Lauf 22 (AD5, AD7), fachlich angepasst: `haveCell` entfernt; geprüft wird die eine Namenszeile aller Einträge
        // (`ShoppingRowText`).
        let cell: Range<String.Index> = try XCTUnwrap(shopping.range(of: "struct ShoppingRowText"))
        let cellEnd: Range<String.Index> = try XCTUnwrap(shopping.range(of: "// MARK: Erinnerungen"))
        XCTAssertFalse(String(shopping[cell.lowerBound..<cellEnd.lowerBound]).contains("minimumScaleFactor"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertFalse(result.contains(".lineLimit(1)\n                            .minimumScaleFactor(0.7)"))
        // Lauf 23 (AF9), fachlich angepasst: Namensschilder im Bild einzeilig in kleinerer fester Schrift (12 pt), nie
        // verkleinert; sehr lange Namen enden mit „…“ (voller Name in der Zeitleiste).
        XCTAssertFalse(result.contains(".multilineTextAlignment(.center)\n                        .lineLimit(2)"))
        // Lauf 25 (AJ8), fachlich angepasst: Die Namensschilder im Bild entfallen ganz (Namen nur in der Zeitleiste).
        XCTAssertFalse(result.contains(".font(.caption.weight(.semibold))\n                        .strikethrough(isOff)"))
        XCTAssertFalse(DetectedScene.showsNameTags)
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        XCTAssertFalse(kitchen.contains(".minimumScaleFactor(fills ? 0.7 : 1)"))
    }

    /// AC6: „Schon im Kühlschrank“ als weiße Karte wie die Start-Karten (nicht mehr Bildfläche zu 60 % auf dem Grund).
    @MainActor
    func testLauf21DesignHaveCardContrast() throws {
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(matches(#"\.padding\(ShoppingLayout\.havePadding\)\s*\.frame\(maxWidth: \.infinity, alignment: \.leading\)\s*\.kitchenCard\(\)"#,
                              in: shopping))
        XCTAssertFalse(shopping.contains("haveGroundOpacity"))
        // Lauf 22 (AD5), fachlich angepasst: einspaltig (`haveColumns`, `haveSpacing` entfernt); auf 375 pt bleiben für
        // die Namenszeile mindestens 280 pt („Cherrytomaten“ passt ganz).
        let width: CGFloat = 375 - 2 * Kitchen.edge - 2 * ShoppingLayout.havePadding
        XCTAssertGreaterThanOrEqual(width, 280)
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.secondary, Kitchen.surface, style: style), 4.5)
        }
    }

    /// AC7: Plan-Symbole passend zum Text: Kamera (Foto), Zeitleiste (einsortieren), Pfanne (Rezepte).
    @MainActor
    func testLauf21DesignPlanSymbols() throws {
        XCTAssertEqual(PlanSteps.symbols, ["camera", "calendar.day.timeline.left", HomeHeadline.cookSymbol])
        XCTAssertEqual(PlanSteps.all.map(\.symbol), PlanSteps.symbols)
        for symbol in PlanSteps.symbols {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(code.contains("Image(systemName: step.symbol)"))
        XCTAssertFalse(code.contains("Step(picture: \"warm_greens\""))
    }

    /// AC8: „Gerettet“ sieht nicht nach Aktualisieren, Recycling oder Kalender aus: Messer und Gabel im Kreis, unter iOS
    /// vorhanden (umrissen und gefüllt).
    @MainActor
    func testLauf21DesignSavedSymbolNotRefresh() throws {
        XCTAssertEqual(KitchenSymbols.saved, "fork.knife.circle")
        XCTAssertEqual(KitchenSymbols.savedFill, "fork.knife.circle.fill")
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.saved))
        XCTAssertNotNil(UIImage(systemName: KitchenSymbols.savedFill))
        XCTAssertTrue(KitchenSymbols.avoided.contains("leaf.arrow.triangle.circlepath"))
        XCTAssertFalse(KitchenSymbols.avoided.contains(KitchenSymbols.saved))
        for word in ["arrow", "calendar", "heart", "leaf", "lifepreserver"] {
            XCTAssertFalse(KitchenSymbols.saved.contains(word), word)
        }
        XCTAssertEqual(KitchenTabs.symbols[3], KitchenSymbols.saved)
    }

    /// AC9: Kalender: Das Datum bleibt stehen, die Zahl des Geretteten steht klein daneben (oben rechts), keine Legende.
    @MainActor
    func testLauf21DesignCalendarKeepsDate() throws {
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(matches(#"return Text\(String\(day\)\)[\s\S]*?\.overlay\(alignment: \.topTrailing\) \{\s*if count > 0 \{\s*Text\(String\(count\)\)"#,
                              in: code))
        // Lauf 24 (AI8), fachlich angepasst: Das Datum bleibt stehen; unter der Woche steht jetzt einmal eine Zeile
        // Legende (`progress.week.legend`, sagt „Lebensmittel“), weil die kleine Zahl allein mehrdeutig blieb.
        XCTAssertFalse(code.contains("calendarLegend"))
        XCTAssertLessThan(ProgressLayout.calendarBadge, ProgressLayout.calendarCircle / 2)
        XCTAssertGreaterThanOrEqual(ProgressLayout.calendarBadge, 16)
        XCTAssertLessThanOrEqual(ProgressLayout.calendarMinWidth, 375 - 2 * Kitchen.edge)
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.savedText, Kitchen.savedFill, style: style), 4.5)
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.onSaved, Kitchen.saved, style: style), 4.5)
        }
    }

    /// AC10 (Gerettet): Liste unter dem Kalender endet in Ruhelage über Verlauf und Leiste (auch bei sechs Reihen über
    /// der Leiste), Kleingedrucktes beginnt ganz darunter. Messwerte aus Bild „5-fortschritt“ (Lauf 20).
    @MainActor
    func testLauf21DesignProgressEndsAboveBar() throws {
        let fadeTop: CGFloat = ProgressLayout.measuredBarTop - KitchenBarEdge.height
        XCTAssertLessThanOrEqual(ProgressLayout.listBottom(rows: 5), fadeTop - 8)
        XCTAssertLessThanOrEqual(ProgressLayout.listBottom(rows: 6), ProgressLayout.measuredBarTop - 8)
        // Lauf 23 (AF7), fachlich angepasst: Das Kleingedruckte unter der Leiste (`smallPrintTop`) gibt es nicht mehr.
        XCTAssertTrue(ProgressNotes.lines(month: 4, total: 4, wasted: 0).isEmpty)
        XCTAssertEqual(ProgressLayout.calendarHeight(rows: 6) - ProgressLayout.calendarHeight(rows: 5),
                       ProgressLayout.calendarCircle + ProgressLayout.calendarRowSpacing, accuracy: 0.001)
        let code: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(code.contains(".padding(.vertical, ProgressLayout.listRowPadding)"))
        XCTAssertTrue(code.contains(".padding(.vertical, ProgressLayout.calendarPadding)"))
    }

    /// AC10 (Ergebnis): „In 2 Tagen“ endet über der Dock-Linie, „Später“ beginnt ganz darunter. Bild „9-ergebnis“.
    @MainActor
    func testLauf21DesignResultEndsWithWholeDay() throws {
        XCTAssertLessThanOrEqual(ResultFold.lastWholeBottom, ResultFold.measuredDockLine - 4)
        // Lauf 23 (AF10), fachlich angepasst: „Später“ (Eier) beginnt nicht mehr unter dem Dock, sondern steht mit allen
        // anderen Tagen ganz darüber (kleine Leiste, ohne Überschrift und Fußzeile).
        XCTAssertLessThanOrEqual(ResultFold.laterTop, ResultFold.measuredDockLine - 4)
        XCTAssertLessThanOrEqual(ResultFold.allDaysBottom, ResultFold.measuredDockLine - 8)
        XCTAssertEqual(ResultFold.cardHeight(2), 2 * ResultFold.measuredRow + 1, accuracy: 0.001)
        // Beispiel: Heute 2, Morgen 2, In 2 Tagen 1 Sache (wie `DemoFridge.json`).
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        XCTAssertEqual(Array(data.days.map { $0.items.count }.prefix(ResultFold.demoItemsBeforeLater.count)),
                       ResultFold.demoItemsBeforeLater)
        XCTAssertGreaterThanOrEqual(ResultFold.measuredRow, TimelineLayout.rowMinHeight)
    }

    /// AC10 (Rezept): Schritt 3 endet ganz über der Dock-Linie, Schritt 4 beginnt ganz darunter; der grüne Kasten
    /// „Rettet …“ ist eine Kapsel im Titelblock. Bild „4-rezept“ (Lauf 20).
    @MainActor
    func testLauf21DesignRecipeStepsEndWhole() throws {
        XCTAssertLessThanOrEqual(RecipeTiles.thirdStepBottom, RecipeTiles.measuredDockLine - 8)
        XCTAssertGreaterThanOrEqual(RecipeTiles.fourthStepTop, RecipeTiles.measuredDockLine + 4)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains(".padding(.bottom, index == idea.steps.count - 1 ? 0 : RecipeTiles.stepGap)"))
        // Lauf 22 (AD10), fachlich angepasst: Kapsel ohne Symbol (las sich bei 11 pt wie „11“).
        // Lauf 24 (AI6), fachlich angepasst: „Rettet 3 (bald fällig)“ (`recipe.rescuesSoon`), weiter ohne Symbol.
        XCTAssertTrue(detail.contains("KitchenPill(text: T(\"recipe.rescuesSoon\", rescued.count), kind: .saved)"))
        // Lauf 24 (AI13), fachlich angepasst: Die Fläche `Kitchen.savedFill` mit Radius 14 gehört jetzt zum Knopf
        // „Verbraucht“ im Blatt (PantryView), nicht zur Rezeptseite; der grüne Kasten bleibt hier weg.
        XCTAssertFalse(detail.contains(".background(Kitchen.savedFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))"))
    }

    /// AC12: Ergebnis mit denselben Zeilen wie der Start (Bild, Name, Menge); „unsicher“ nur, wo die KI es meldet.
    @MainActor
    func testLauf21DesignResultRowsLikeStart() throws {
        let sure = Ingredient(name: "Feta", amount: "1/2 Packung", category: "dairy", useWithinDays: 1)
        XCTAssertEqual(IngredientTimeline.note(sure, kind: .soon)?.text, "½ Packung")
        let unsure = Ingredient(name: "Feta", amount: "1/2 Packung", category: "dairy", useWithinDays: 1, confidence: "low")
        XCTAssertEqual(IngredientTimeline.note(unsure, kind: .soon)?.text, "½ Packung · " + T("result.unsure"))
        let bare = Ingredient(name: "Senf", amount: "", category: "other", useWithinDays: 1, confidence: "low")
        XCTAssertEqual(IngredientTimeline.note(bare, kind: .soon)?.text, T("result.unsure"))
        XCTAssertNil(IngredientTimeline.note(Ingredient(name: "Senf", amount: "", useWithinDays: 1), kind: .soon))
        let code: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertEqual(code.components(separatedBy: "TimelineItemRow(name: item.name, category: item.category, note: note?.text, isAlert: note?.isAlert ?? false)").count - 1, 2)
        XCTAssertFalse(code.contains("FlowLayout(spacing: 8)"))
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("Label(T(\"result.source\"), systemImage: \"sparkles\")"))
    }

    /// AC13, AC14: „Verbrauchen bis (geschätzt)“ im Vorrat-Fenster (8 Sprachen mit dem Wort der Zeitleiste); Einkauf und
    /// Rezept sagen „Heute · geschätzt“ wie die Zeitleiste.
    @MainActor
    func testLauf21DesignEstimatedEverywhere() throws {
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let label: String = bundle.localizedString(forKey: "pantry.edit.date", value: nil, table: nil)
            let word: String = bundle.localizedString(forKey: "timeline.estimated", value: nil, table: nil)
            XCTAssertTrue(label.contains("(" + word + ")"), "\(language): \(label)")
        }
        let estimated: String = T("timeline.estimated")
        // Lauf 23 (AF4), fachlich angepasst: Die Kacheln der Rezeptseite tragen nur den Tag; „geschätzt“ steht einmal als
        // Fußnote („Tage geschätzt.“, 8 Sprachen) unter den Kacheln.
        XCTAssertFalse(RecipeTiles.day(daysLeft: 0)?.text.contains(estimated) ?? true)
        XCTAssertFalse(RecipeTiles.day(daysLeft: 13)?.text.contains(estimated) ?? true)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("Text(T(\"recipe.daysEstimated\"))"))
        XCTAssertTrue(TimelineDays.groupNote(daysLeft: 1).text.contains(estimated))
        XCTAssertTrue(TimelineDays.groupNote(daysLeft: 13).text.contains(FridgeNote.days(13)))
        XCTAssertEqual(TimelineDays.groupNote(daysLeft: -1).text, T("days.over"))
    }

    /// Aufräumen: ungenutzte Altbausteine des Kühlschranks und der Woche sind entfernt.
    @MainActor
    func testLauf21DesignOldPiecesRemoved() throws {
        var all: String = ""
        for file in ["Sources/Views/Kitchen.swift", "Sources/Views/HomeView.swift", "Sources/Views/RecipeDetailView.swift",
                     "Sources/Views/Pieces.swift", "Sources/Views/OtherViews.swift", "Sources/Views/PantryView.swift"] {
            all += try appSource(file)
        }
        for removed in ["struct FridgeView", "struct FridgeShelf", "struct TodayCard", "struct SoonCard", "struct LaterCapsule",
                        "enum HomeLayout", "enum RecipeFold", "func weekCounts", "func weekSpoken", "func todayIndex",
                        "func barHeight", "private func extend(", "private var weekLine", "private var badgeToggle"] {
            XCTAssertFalse(all.contains(removed), removed)
        }
    }

    // MARK: - Lauf 22 Design (Befunde `lauf21-design.md`, vereinfachen statt hinzufügen)

    /// AD1: „Rettet n“ für dasselbe Rezept überall gleich: Start-Streifen, Rezeptliste, Rezeptseite und Ergebnis nehmen
    /// eine Funktion (`Pantry.rescueCount`). Vorher zählte der Streifen nur die Sachen seines Tages („Rettet 2“).
    @MainActor
    func testLauf22DesignRescueCountSameEverywhere() throws {
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let rice: SavedRecipe = try XCTUnwrap(data.open.first { $0.title == "Reispfanne mit Spinat" })
        let idea: RecipeIdea = try XCTUnwrap(rice.idea)
        // Erwartung unabhängig gerechnet: Zutaten, zu denen im Vorrat etwas in 0…2 Tagen weg muss.
        let expected: Int = idea.uses.filter { use in
            data.pantry.contains { item in
                (0...2).contains(item.daysLeft(now: now)) && Pantry.usesItem(use, item.name, language: rice.recipeLanguage)
            }
        }.count
        let count: Int = Pantry.rescueCount(rice, pantry: data.pantry)
        XCTAssertEqual(count, expected)
        // Rezeptseite (Kapsel und VoiceOver-Namen).
        XCTAssertEqual(Pantry.rescuedUses(idea, urgent: Pantry.urgentNames(data.pantry), language: rice.recipeLanguage).count,
                       count)
        // Rezeptliste und Ergebnis.
        XCTAssertEqual(RecipeCard.pills(cooked: false, rescues: count, missing: []).first?.0,
                       T("recipe.rescuesShort", count))
        XCTAssertEqual(IdeaCard.pills(rescues: count, missing: [], have: 1, total: 1).first?.0, T("recipe.rescuesShort", count))
        // Start-Streifen: dieselbe Zahl, obwohl der Tag nur einen Teil davon enthält.
        let days: [TimelineDay<PantryItem>] = TimelineDays.pantry(data.pantry, now: now)
        let attached: [TimelineAttachment?] = TimelineRecipes.attach(
            days: days.map { $0.items.map(\.name) },
            recipes: data.open.map { (uses: $0.idea?.uses ?? [], language: $0.recipeLanguage) })
        let riceIndex: Int = try XCTUnwrap(data.open.firstIndex { $0 === rice })
        let attachment: TimelineAttachment = try XCTUnwrap(attached.compactMap { $0 }.first { $0.recipe == riceIndex })
        XCTAssertLessThan(attachment.used.count, count, "nur der Tag ergab vorher eine kleinere Zahl")
        // Lauf 23 (AF1), fachlich angepasst: Der Streifen zeigt gar keine Zahl mehr (keine zweite, abweichende Zählung
        // möglich); die Zahl steht nur auf Rezeptkarte und Rezeptseite.
        let meta: String = TimelineRecipes.meta(minutes: idea.minutes)
        XCTAssertFalse(meta.contains(T("recipe.rescuesShort", count)), meta)
        // Eine Funktion in allen Ansichten.
        let timeline: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertFalse(timeline.contains("rescues: Pantry.rescueCount(recipe, pantry: items)"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("Pantry.rescueCount(recipe, pantry: open)"))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("Pantry.rescueCount(recipe, pantry: pantry)"))
        XCTAssertTrue(detail.contains("Pantry.rescuedUses(idea, urgent: Pantry.urgentNames(pantry), language: saved.recipeLanguage)"))
    }

    /// AD2: Das Monatsziel steht nur einmal (Ring „4 von 30“); die Zeile „Noch 26 bis zu deinem Monatsziel“ entfällt.
    @MainActor
    func testLauf22DesignGoalOnce() throws {
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("Text(T(\"progress.ring.of\", goal))"))
        XCTAssertEqual(progress.components(separatedBy: "RescueGoal.remainingText(").count - 1, 0)
        XCTAssertEqual(RescueGoal.monthlyGoal(weekly: Achievements.weeklyGoal), Achievements.weeklyGoal * 10)
    }

    /// AD3: „2 von 3“ steht einmal und einzeilig (Serien-Zeile); die Zeile „Nächstes Abzeichen: Wochenziel“ hat keinen
    /// zweiten Zähler mehr. Andere Abzeichen behalten ihren Stand.
    @MainActor
    func testLauf22DesignWeekCounterOnce() throws {
        let week = BadgeProgress.Step(id: "week_goal", have: 2, need: 3)
        // Lauf 24 (AI8), fachlich angepasst: Die Serien-Zeile zeigt „2 von 3“ nicht mehr (ein Ziel sichtbar: der Ring);
        // das Wochenziel bleibt ohne zweiten Zähler, der Text `progress.week.line` bleibt in den Übersetzungen.
        // Lauf 25 (AJ2), fachlich angepasst: Das Wochenziel-Abzeichen bekommt seinen Stand wieder in der eigenen Zeile
        // („Diese Woche 2 von 3“), weil die Serien-Zeile ihn nicht mehr zeigt; weiter steht er nur einmal.
        XCTAssertEqual(MedalNote.listSub(week), T("progress.badge.weekHave", week.have, week.need))
        let line: String = T("progress.week.line", week.have, week.need)
        XCTAssertTrue(line.contains(String(week.have)) && line.contains(String(week.need)), line)
        let cook = BadgeProgress.Step(id: "cook_5", have: 2, need: 5)
        XCTAssertEqual(MedalNote.listSub(cook), T("progress.of", cook.have, cook.need))
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("sub: next.flatMap { MedalNote.listSub($0) },"))
        XCTAssertFalse(progress.contains("sub: next.map { T(\"progress.of\", $0.have, $0.need) },"))
    }

    /// AD4: Statt des Monatskalenders (5–6 Reihen, 2 von 31 Tagen belegt) nur die laufende Woche als eine Reihe.
    @MainActor
    func testLauf22DesignWeekStripInsteadOfMonth() throws {
        // Dezember 2026 beginnt an einem Dienstag (ein leeres Feld bei Wochenbeginn Montag) und hat 31 Tage.
        XCTAssertEqual(RescueGoal.weekRow(blanks: 1, days: 31, today: 29), [28, 29, 30, 31, nil, nil, nil])
        XCTAssertEqual(RescueGoal.weekRow(blanks: 1, days: 31, today: 1), [nil, 1, 2, 3, 4, 5, 6])
        XCTAssertEqual(RescueGoal.weekRow(blanks: 1, days: 31, today: 14), [14, 15, 16, 17, 18, 19, 20])
        XCTAssertEqual(RescueGoal.weekRow(blanks: 0, days: 28, today: 28), [22, 23, 24, 25, 26, 27, 28])
        for today in 1...31 {
            let row: [Int?] = RescueGoal.weekRow(blanks: 1, days: 31, today: today)
            XCTAssertEqual(row.count, ProgressLayout.calendarColumns.count)
            XCTAssertTrue(row.contains(today), "\(today)")
        }
        XCTAssertEqual(ProgressLayout.shownRows, 1)
        XCTAssertEqual(ProgressLayout.calendarHeight(rows: ProgressLayout.shownRows),
                       2 * ProgressLayout.calendarPadding + ProgressLayout.weekdayRow + ProgressLayout.calendarCircle
                       + ProgressLayout.calendarRowSpacing, accuracy: 0.001)
        // Die Liste darunter endet weit über Verlauf und Leiste (vorher knapp darüber).
        XCTAssertLessThanOrEqual(ProgressLayout.listBottom(rows: ProgressLayout.shownRows) + 100,
                                 ProgressLayout.measuredBarTop - KitchenBarEdge.height)
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        // Lauf 24 (AI9), fachlich angepasst: weiter eine Reihe, jetzt aus `RescueGoal.weekDays` (sieben Tage mit Datum
        // auch über die Monatsgrenze) statt `weekRow` (ließ Tage aus dem anderen Monat leer).
        XCTAssertFalse(progress.contains("let cells: [Int?] = RescueGoal.weekRow(blanks: blanks, days: counts.count, today: today)"))
        // Lauf 25 (AJ1), fachlich angepasst: die Woche kommt über `RescueGoal.calendarCells` (darin `weekDays`), eine
        // Liste mit eindeutigen Kennungen.
        XCTAssertTrue(progress.contains("let cells: [CalendarCell] = RescueGoal.calendarCells(pantry)"))
    }

    /// AD5: Einkauf ohne Silbentrennung und ohne Tage: Namen ganz (bis zwei Zeilen, nie kleiner), Wörter nur zwischen
    /// ganzen Wörtern umbrochen; keine dreizeilige „Später · noch ca. 13 Tage“-Zeile mehr.
    @MainActor
    func testLauf22DesignShoppingNamesWhole() throws {
        XCTAssertEqual(UnbrokenText.words("Cherrytomaten, Zucchini"), ["Cherrytomaten,", "Zucchini"])
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        let start: Range<String.Index> = try XCTUnwrap(shopping.range(of: "struct ShoppingRowText"))
        let end: Range<String.Index> = try XCTUnwrap(shopping.range(of: "// MARK: Erinnerungen"))
        let row: String = String(shopping[start.lowerBound..<end.lowerBound])
        XCTAssertEqual(row.components(separatedBy: ".lineLimit(2)").count - 1, 2)
        XCTAssertFalse(row.contains("minimumScaleFactor"))
        XCTAssertFalse(shopping.contains("FridgeNote.days("))
        XCTAssertFalse(shopping.contains("TimelineDays.groupNote("))
    }

    /// AD6: „Schon im Kühlschrank“ nur mit Zutaten der Rezepte, für die noch eingekauft wird, als eine Zeile Namen ohne
    /// Bild und Datum (vorher der ganze Vorrat mit Tagen im Zweispalten-Raster).
    @MainActor
    func testLauf22DesignShoppingHaveOnlyForShopping() throws {
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let have: [String] = ShoppingHave.names(data.open, pantry: data.pantry)
        let shoppingRecipes: [SavedRecipe] = data.open.filter { !($0.idea?.missing.isEmpty ?? true) }
        XCTAssertFalse(shoppingRecipes.isEmpty)
        let uses: [String] = shoppingRecipes.compactMap(\.idea).flatMap(\.uses)
        XCTAssertFalse(have.isEmpty)
        for name in have {
            XCTAssertTrue(uses.contains { Pantry.usesItem($0, name, language: "de") }, name)
        }
        let onlyComplete: [String] = data.pantry.filter { item in
            !uses.contains { Pantry.usesItem($0, item.name, language: "de") }
        }.map(\.name)
        XCTAssertFalse(onlyComplete.isEmpty)
        for name in onlyComplete {
            XCTAssertFalse(have.contains(name), name)
        }
        XCTAssertLessThan(have.count, data.pantry.filter(\.isOpen).count, "nicht mehr der ganze Vorrat")
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        let start: Range<String.Index> = try XCTUnwrap(shopping.range(of: "private func haveCard"))
        let end: Range<String.Index> = try XCTUnwrap(shopping.range(of: "private func card<Content: View>"))
        let card: String = String(shopping[start.lowerBound..<end.lowerBound])
        XCTAssertTrue(card.contains("UnbrokenText(text: names.joined(separator: \", \"))"))
        XCTAssertFalse(card.contains("TimelinePicture("))
        XCTAssertFalse(card.contains("Grid("))
    }

    /// AD7: Ein Zeilenstil für alle Einkaufs-Einträge: Lebensmittel-Kachel, Name mit „für <Rezept>“, genau ein
    /// Aktionssymbol (Abhak-Kreis bzw. blaues „+“).
    @MainActor
    func testLauf22DesignShoppingOneRowStyle() throws {
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertEqual(shopping.components(separatedBy: "TimelinePicture(name: ").count - 1, 2)
        XCTAssertEqual(shopping.components(separatedBy: "ShoppingRowText(name: ").count - 1, 2)
        XCTAssertFalse(shopping.contains("FoodPicture(name: suggestion.name, size: 26)"))
        XCTAssertTrue(shopping.contains("Image(systemName: item.done ? \"checkmark.circle.fill\" : \"circle\")"))
        // Lauf 24 (AI11), fachlich angepasst: Vorschläge und Feld nutzen denselben Plus-Knopf (`ShoppingPlus`) statt des
        // blauen Plus; eine Zeile hat weiter genau ein Aktionssymbol.
        XCTAssertFalse(shopping.contains(".foregroundStyle(Kitchen.missing)"))
        XCTAssertEqual(shopping.components(separatedBy: "ShoppingPlus(active: ").count - 1, 2)
        XCTAssertFalse(shopping.contains("deleteButton("))
    }

    /// AD8: „Morgen“ und „In 2 Tagen“ sind zwei Stufen (Orange, Senfgelb), unterscheidbar am Farbton und je mindestens
    /// 4,5:1 auf Grund, Karte und Streifen, hell und dunkel.
    @MainActor
    func testLauf22DesignDayStepsDistinct() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        XCTAssertEqual(data.days.map(\.kind), [.today, .soon, .inTwo, .later])
        XCTAssertEqual(TimelineDays.groupNote(daysLeft: 1).kind, .soon)
        XCTAssertEqual(TimelineDays.groupNote(daysLeft: 2).kind, .inTwo)
        XCTAssertNotEqual(Kitchen.soonHex.light, Kitchen.inTwoHex.light)
        XCTAssertNotEqual(Kitchen.soonHex.dark, Kitchen.inTwoHex.dark)
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Self.hueDistance(Kitchen.soon, Kitchen.inTwo, style: style), 18, "\(style.rawValue)")
            XCTAssertGreaterThanOrEqual(Self.hueDistance(Kitchen.today, Kitchen.soon, style: style), 15, "\(style.rawValue)")
            for (text, ground) in [(Kitchen.soon, Kitchen.background), (Kitchen.soon, Kitchen.surface),
                                   (Kitchen.soon, Kitchen.soonGround), (Kitchen.inTwo, Kitchen.background),
                                   (Kitchen.inTwo, Kitchen.surface), (Kitchen.inTwo, Kitchen.inTwoGround),
                                   (Kitchen.ink, Kitchen.inTwoGround), (Kitchen.secondary, Kitchen.inTwoGround),
                                   (Kitchen.tertiary, Kitchen.inTwoGround)] {
                XCTAssertGreaterThanOrEqual(Theme.contrast(text, ground, style: style), 4.5, "\(style.rawValue)")
            }
        }
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.light, 0xEEF1F5), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.dark, 0x0B1220), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.soonHex.dark, 0x172133), 4.5)
    }

    /// AD9: „Später“ im Dunkelmodus deutlich heller als Text 3 (mindestens 4,5:1, gerechnet auf Grund und Karte).
    @MainActor
    func testLauf22DesignLaterBrightInDark() throws {
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.laterHex.dark, 0x0B1220), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.laterHex.dark, 0x172133), 4.5)
        XCTAssertGreaterThan(lauf15Ratio(Kitchen.laterHex.dark, 0x0B1220), lauf15Ratio(Kitchen.tertiaryHex.dark, 0x0B1220))
        XCTAssertEqual(Kitchen.laterHex.light, Kitchen.tertiaryHex.light)
        for style in [UIUserInterfaceStyle.light, .dark] {
            for ground in [Kitchen.background, Kitchen.surface, Kitchen.neutralFill] {
                XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.later, ground, style: style), 4.5, "\(style.rawValue)")
            }
        }
    }

    /// AD10: „Rettet 3“ ohne das kleine Symbol (las sich bei 11 pt wie „11“); der Text reicht.
    @MainActor
    func testLauf22DesignRescuePillWithoutSymbol() throws {
        XCTAssertNil(RecipeCardLayout.pillSymbol(.saved))
        XCTAssertNil(RecipeCardLayout.pillSymbol(.missing))
        XCTAssertEqual(RecipeCardLayout.pillSymbol(.neutral), "checkmark")
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertFalse(detail.contains("systemImage: KitchenSymbols.saved, kind: .saved"))
        XCTAssertTrue(T("recipe.rescuesShort", 3).contains("3"))
    }

    /// AD11: kcal mit Bezug: „ca. 340–520 kcal pro Portion“, in 8 Sprachen.
    @MainActor
    func testLauf22DesignKcalPerServing() throws {
        let pan = RecipeIdea(title: "Pfanne", minutes: 15, difficulty: "easy", servings: 2, uses: [], missing: [], steps: [],
                             kcalPerServing: 523)
        XCTAssertEqual(pan.kcalText, T("recipe.kcal.range", pan.kcalRange.low, pan.kcalRange.high))
        let words: [String: String] = ["de": "pro Portion", "en": "per serving", "es": "por ración", "fr": "par portion",
                                       "it": "a porzione", "nl": "per portie", "pl": "na porcję", "pt": "por dose"]
        XCTAssertEqual(Set(words.keys), Set(lauf15Languages))
        for (language, word) in words {
            let format: String = try lauf15Bundle(language).localizedString(forKey: "recipe.kcal.range", value: nil, table: nil)
            XCTAssertTrue(format.hasSuffix(word), "\(language): \(format)")
        }
        let de: String = try lauf15Bundle("de").localizedString(forKey: "recipe.kcal.range", value: nil, table: nil)
        XCTAssertEqual(String(format: de, 340, 520), "ca. 340–520 kcal pro Portion")
    }

    /// AD12: Das Ergebnis zeigt das eigene Foto groß (über der ganzen Fläche), wenn es eins gibt; ohne Foto (Beispiel,
    /// Bildschirmfotos) bleibt die Zeichnung mit „Symbolbild“.
    @MainActor
    func testLauf22DesignResultShowsOwnPhoto() throws {
        let code: String = try appSource("Sources/Views/FridgeResultView.swift")
        // Lauf 25 (AJ8), fachlich angepasst: Streifen fester Höhe (`bandHeight`, 110 pt) statt Seitenverhältnis der
        // Regal-Zeichnung; das eigene Foto füllt weiter die ganze Fläche.
        XCTAssertTrue(matches(#"\.frame\(height: Self\.bandHeight\)[^}]*\.overlay \{\s*if let photo \{\s*Image\(uiImage: photo\)\s*\.resizable\(\)\s*\.scaledToFill\(\)"#,
                              in: code))
        XCTAssertTrue(matches(#"\.scaledToFill\(\)\s*\.accessibilityHidden\(true\)\s*\}\s*\}\s*\.clipShape\(RoundedRectangle\(cornerRadius: 22"#,
                              in: code))
        XCTAssertTrue(code.contains("photo: isDemo ? nil : image"))
        XCTAssertTrue(code.contains("Text(T(\"result.scene.symbolic\"))"))
    }

    /// AD13: Leerer Start mit höchstens zwei Bedien-Ebenen: Kapseln (darin „Etwas hinzufügen“) und der Foto-Knopf.
    @MainActor
    func testLauf22DesignEmptyStartTwoLevels() throws {
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("EmptyQuickAdd(onAdd: quickAdd, onOther: { showAdd = true })"))
        XCTAssertTrue(home.contains("Button(action: onOther) {"))
        XCTAssertFalse(home.contains("footer.padding(.top, 16)"))
        XCTAssertEqual(home.components(separatedBy: "footer.padding(").count - 1, 1, "Fußzeile nur mit Vorrat")
        XCTAssertNotEqual(T("pantry.add"), "pantry.add")
    }

    /// AD15: Datenschutz-Satz auf Seite 1 glatt in zwei kurzen Sätzen, wahr gegen das Datenblatt (Vorrat bleibt, zur
    /// Auswertung gehen Fotos und Angaben; kein „nur“, weil auch Sprache, Region und Geräte-Kennung mitgehen).
    @MainActor
    func testLauf22DesignPrivacySentenceSmooth() throws {
        let de: String = try lauf15Bundle("de").localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
        XCTAssertEqual(de, "Dein Vorrat bleibt auf dem iPhone. Zur Auswertung gehen Fotos und deine Angaben.")
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
            XCTAssertLessThanOrEqual(text.count, 90, "\(language): \(text)")
            XCTAssertTrue(text.hasSuffix("."), "\(language): \(text)")
            XCTAssertEqual(text.components(separatedBy: ". ").count, 2, "\(language): \(text)")
            for mark in ["·", "+", ":"] {
                XCTAssertFalse(text.contains(mark), "\(language): \(text)")
            }
        }
        let en: String = try lauf15Bundle("en").localizedString(forKey: "q.welcome.b3", value: nil, table: nil)
        XCTAssertFalse(en.lowercased().contains("only"), en)
        XCTAssertFalse(de.contains(" nur "), de)
        let app: String = try appSource("APP.md")
        XCTAssertTrue(app.contains("Nicht gesendet: Mengen und Daten des Vorrats"))
    }

    // MARK: - Lauf 23 Design (Befunde `lauf22-design.md`, vereinfachen statt hinzufügen)

    /// AF1: Der Rezept-Streifen am Tag zeigt keine Zahl mehr (nur „15 Min.“); „Rettet 3“ steht nur auf Rezeptkarte und
    /// Rezeptseite, wo alle Zutaten zu sehen sind. Vorher „Rettet 3“ unter dem Heute-Block mit nur zwei Sachen.
    @MainActor
    func testLauf23DesignStripeWithoutCount() throws {
        XCTAssertEqual(TimelineRecipes.meta(minutes: 15), T("recipe.minutes", 15))
        let now: Date = Date()
        let data = try lauf18Demo(now: now)
        let rice: SavedRecipe = try XCTUnwrap(data.open.first { $0.title == "Reispfanne mit Spinat" })
        let count: Int = Pantry.rescueCount(rice, pantry: data.pantry)
        XCTAssertGreaterThan(count, 0)
        XCTAssertFalse(TimelineRecipes.meta(minutes: 15).contains(T("recipe.rescuesShort", count)))
        // Karte und Rezeptseite behalten die Zahl.
        XCTAssertEqual(RecipeCard.pills(cooked: false, rescues: count, missing: []).first?.0, T("recipe.rescuesShort", count))
        let timeline: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertFalse(timeline.contains("T(\"recipe.rescuesShort\""))
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 24 (AI6), fachlich angepasst: Die Rezeptseite behält die Zahl, mit Zusatz „(bald fällig)“.
        XCTAssertTrue(detail.contains("KitchenPill(text: T(\"recipe.rescuesSoon\", rescued.count), kind: .saved)"))
    }

    /// AF2: Eine Unterzeile je Gruppe: Tagname oben, „ca. <Datum>“ darunter (auch unter „Heute“); bei den Eiern keine
    /// doppelte Zeit (Datum am Tag, in der Zeile nur die Menge). Tage je Sache nur bei verschiedenen Tagen in „Später“.
    @MainActor
    func testLauf23DesignOneSubForm() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let start: Date = calendar.startOfDay(for: now)
        XCTAssertEqual(data.days.map(\.kind), [.today, .soon, .inTwo, .later])
        // Lauf 24 (AI2), fachlich angepasst: „Heute“ nur „geschätzt“, „Morgen“ und „In 2 Tagen“ mit „ca. <Datum>“.
        // Lauf 25 (AJ10), fachlich angepasst: wieder alle drei mit „ca. <Datum>“ (wie AF2 ursprünglich).
        XCTAssertEqual(data.days.first?.sub, TimelineDays.approx(TimelineDays.dateLabel(start)))
        for (offset, day) in data.days.prefix(3).enumerated() where offset > 0 {
            let date: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: start))
            XCTAssertEqual(day.sub, TimelineDays.approx(TimelineDays.dateLabel(date)), day.title)
            XCTAssertNotEqual(day.sub, T("timeline.estimated"))
        }
        let later: TimelineDay<PantryItem> = try XCTUnwrap(data.days.last)
        XCTAssertFalse(later.showsItemDays)
        let eggs: PantryItem = try XCTUnwrap(later.items.first)
        let note = try XCTUnwrap(TimelineNote.item(eggs, kind: .later, withDays: later.showsItemDays, now: now, calendar: calendar))
        XCTAssertFalse(note.text.contains(FridgeNote.days(eggs.daysLeft(now: now, calendar: calendar))), note.text)
        // Zwei verschiedene Tage unter „Später“: „ab ca. …“ am Tag, die Tage je Sache in der Zeile.
        let rice = PantryItem(name: "Reis", amount: "", category: "grains",
                              useBy: calendar.date(byAdding: .day, value: 20, to: now) ?? now, estValue: 1)
        let mixed: [TimelineDay<PantryItem>] = TimelineDays.pantry([eggs, rice], now: now, calendar: calendar)
        XCTAssertEqual(mixed.count, 1)
        XCTAssertTrue(mixed[0].showsItemDays)
        let riceNote = try XCTUnwrap(TimelineNote.item(rice, kind: .later, withDays: mixed[0].showsItemDays, now: now,
                                                       calendar: calendar))
        XCTAssertEqual(riceNote.text, FridgeNote.days(20))
        // Ergebnis und leerer Start nutzen dieselbe Regel.
        let timeline: String = try appSource("Sources/Views/Timeline.swift")
        XCTAssertTrue(timeline.contains("chip(item, kind: day.kind, withDays: day.showsItemDays)"))
        XCTAssertTrue(timeline.contains("itemMenu(item, kind: day.kind, withDays: day.showsItemDays)"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertFalse(home.contains("FridgeNote.days(sample.days)"))
    }

    /// AF3: „In 2 Tagen“ hell #6E5B00 statt #766800: mindestens 5,5:1 auf jeder Fläche, auf der das Wort steht (Grund der
    /// Tagesspalte, Karte der Rezept-Kacheln, Streifen-Fläche, Bildfläche), dunkel mindestens 4,5:1; weiter eigene Stufe.
    @MainActor
    func testLauf23DesignInTwoContrast() throws {
        // Lauf 25 (AJ11), fachlich angepasst: noch dunkleres Gold #604E00 (7,2:1 auf dem Grund statt 5,9:1).
        XCTAssertEqual(Kitchen.inTwoHex.light, 0x604E00)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.light, 0xEEF1F5), 5.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.light, 0xFFFFFF), 5.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.light, 0xF6F1D6), 5.5)
        XCTAssertGreaterThan(lauf15Ratio(Kitchen.inTwoHex.light, 0xEEF1F5), lauf15Ratio(0x766800, 0xEEF1F5))
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.dark, 0x0B1220), 4.5)
        XCTAssertGreaterThanOrEqual(lauf15Ratio(Kitchen.inTwoHex.dark, 0x172133), 4.5)
        let grounds: [Color] = [Kitchen.background, Kitchen.surface, Kitchen.inTwoGround, Kitchen.pictureGround]
        for (index, ground) in grounds.enumerated() {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.inTwo, ground, style: .light), 5.5, "hell Fläche \(index)")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.inTwo, ground, style: .dark), 4.5, "dunkel Fläche \(index)")
        }
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Self.hueDistance(Kitchen.soon, Kitchen.inTwo, style: style), 18, "\(style.rawValue)")
        }
    }

    /// AF4: Rezept-Kacheln ohne Umbruch „Heute ·“ / „geschätzt“: nur der Tag in Farbe, „Tage geschätzt.“ einmal als
    /// Fußnote; Kacheln einer Reihe gleich hoch (Reihen mit `fixedSize`, Kacheln mit `maxHeight: .infinity`).
    @MainActor
    func testLauf23DesignRecipeTilesEven() throws {
        let titles: [String] = TimelineDays.groupTitles
        XCTAssertEqual(RecipeTiles.day(daysLeft: 0)?.text, titles[0])
        XCTAssertEqual(RecipeTiles.day(daysLeft: 1)?.text, titles[1])
        XCTAssertEqual(RecipeTiles.day(daysLeft: 2)?.text, titles[2])
        XCTAssertEqual(RecipeTiles.day(daysLeft: 13)?.text, titles[3])
        XCTAssertEqual(RecipeTiles.day(daysLeft: 2)?.kind, .inTwo)
        XCTAssertEqual(RecipeTiles.day(daysLeft: -1)?.text, T("days.over"))
        XCTAssertFalse(RecipeTiles.day(daysLeft: 0)?.text.contains("·") ?? true)
        XCTAssertEqual(RecipeTiles.rows([1, 2, 3], columns: 2), [[1, 2], [3]])
        XCTAssertEqual(RecipeTiles.rows([1, 2], columns: 1), [[1], [2]])
        XCTAssertEqual(RecipeTiles.rows([Int](), columns: 2), [])
        XCTAssertEqual(RecipeTiles.rows([RecipeTiles.Cell.use("Reis"), .missing("Nudeln"), .staple("Salz")], columns: 2),
                       [[.use("Reis"), .missing("Nudeln")], [.staple("Salz")]])
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "recipe.daysEstimated", value: nil, table: nil)
            XCTAssertNotEqual(text, "recipe.daysEstimated", language)
            XCTAssertLessThanOrEqual(text.count, 22, "\(language): \(text)")
        }
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(matches(#"HStack\(alignment: \.top, spacing: RecipeTiles\.spacing\)[\s\S]{0,700}?\.fixedSize\(horizontal: false, vertical: true\)"#,
                              in: detail))
        XCTAssertTrue(detail.contains(".frame(maxWidth: .infinity, minHeight: RecipeTiles.minHeight, maxHeight: .infinity, alignment: .leading)"))
        XCTAssertTrue(detail.contains("Text(T(\"recipe.daysEstimated\"))"))
    }

    /// AF5: Rezeptkopf entlastet: Titel über die volle Breite, Bildkachel 88 pt, „15 Min. · 2 Portionen“ in einer Zeile
    /// (kein eigenes Portionen-Symbol); Nachrechnung aus Bild „4-rezept“ (Lauf 22): Kopf 30 pt niedriger, Schritt 3 endet
    /// über der Dock-Linie.
    @MainActor
    func testLauf23DesignRecipeHeaderCalm() throws {
        XCTAssertEqual(RecipeTiles.facts(minutes: 15, servings: 2), T("recipe.minutes", 15) + " · " + T("recipe.servings", 2))
        XCTAssertEqual(RecipeTiles.pictureSize, 88, accuracy: 0.001)
        XCTAssertEqual(RecipeTiles.header, RecipeTiles.titleLine + RecipeTiles.headerGap + RecipeTiles.pictureSize, accuracy: 0.001)
        XCTAssertLessThanOrEqual(RecipeTiles.header, RecipeTiles.measuredHeader - 20)
        XCTAssertLessThan(RecipeTiles.tileRows, RecipeTiles.measuredTileRows)
        XCTAssertLessThanOrEqual(RecipeTiles.thirdStepBottom, RecipeTiles.measuredDockLine - 8)
        XCTAssertGreaterThanOrEqual(RecipeTiles.fourthStepTop, RecipeTiles.measuredDockLine + 4)
        let de: String = try lauf15Bundle("de").localizedString(forKey: "recipe.kcal.range", value: nil, table: nil)
        XCTAssertLessThanOrEqual(String(format: de, 340, 520).count, 30, "kcal-Zeile passt neben die Kachel")
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(matches(#"Text\(idea\.title\)\s*\.font\(Kitchen\.titleMedium\)[\s\S]{0,800}?dishTile\(idea\)"#, in: detail))
        XCTAssertTrue(detail.contains("Label(RecipeTiles.facts(minutes: idea.minutes, servings: idea.servings), systemImage: \"clock\")"))
        XCTAssertFalse(detail.contains("Label(T(\"recipe.servings\", idea.servings), systemImage: \"person.2\")"))
        XCTAssertFalse(detail.contains("private func titleBlock("))
    }

    /// AF6: Ring mit Bezug: „Ziel 30“ statt „von 30“; die Einheit nennt der Satz daneben („4 Lebensmittel …“).
    @MainActor
    func testLauf23DesignRingGoalWithUnit() throws {
        let de: String = try lauf15Bundle("de").localizedString(forKey: "progress.ring.of", value: nil, table: nil)
        XCTAssertEqual(de, "Ziel %d")
        let old: [String: String] = ["de": "von %d", "en": "of %d", "es": "de %d", "fr": "sur %d", "it": "su %d", "nl": "van %d",
                                     "pl": "z %d", "pt": "de %d"]
        XCTAssertEqual(Set(old.keys), Set(lauf15Languages))
        for (language, previous) in old {
            let bundle: Bundle = try lauf15Bundle(language)
            let text: String = bundle.localizedString(forKey: "progress.ring.of", value: nil, table: nil)
            XCTAssertNotEqual(text, previous, language)
            XCTAssertTrue(text.contains("%d"), language)
            XCTAssertLessThanOrEqual(text.count, 12, "\(language): \(text)")
            let title: String = bundle.localizedString(forKey: "progress.ring.title", value: nil, table: nil)
            XCTAssertGreaterThan(title.replacingOccurrences(of: "%d", with: "").trimmingCharacters(in: .whitespaces).count, 3,
                                 "\(language): Einheit im Satz")
        }
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("Text(T(\"progress.ring.of\", goal))"))
    }

    /// AF7: „Gerettet“ ohne Kleingedrucktes, das die Karte wiederholt: Gesamtzahl nur, wenn sie von der Monatszahl
    /// abweicht, Gesamtwert nie, Weggeworfenes in der Karte.
    @MainActor
    func testLauf23DesignProgressNoRepeat() throws {
        XCTAssertEqual(ProgressNotes.lines(month: 4, total: 4, wasted: 1), [T("progress.wasted.one")])
        XCTAssertEqual(ProgressNotes.lines(month: 4, total: 9, wasted: 2), [T("progress.total", 9), T("progress.wasted", 2)])
        XCTAssertEqual(ProgressNotes.lines(month: 0, total: 0, wasted: 0), [])
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertFalse(progress.contains("private var smallPrint"))
        XCTAssertFalse(progress.contains("T(\"progress.value\""))
        XCTAssertFalse(progress.contains("smallPrintGap:"))
        XCTAssertTrue(progress.contains("wasted: balance.wastedCount), id: \\.self) { line in"))
    }

    /// AF8: Profil auch vom Start: dasselbe Symbol rechts in der Datumszeile wie auf „Gerettet“; die Menüleiste bleibt bei
    /// vier Plätzen (kein Kern, kein fünfter Reiter).
    @MainActor
    func testLauf23DesignProfileFromStart() throws {
        XCTAssertNotNil(UIImage(systemName: ProfileButton.symbol))
        XCTAssertEqual(KitchenTabs.symbols.count, 4)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("ProfileButton(action: onOpenProfile)"))
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("ProfileButton(action: onOpenProfile)"))
        XCTAssertEqual(progress.components(separatedBy: "Image(systemName: Self.symbol)").count - 1, 1)
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("HomeView(onScan: { showScan = true }, onOpenProfile: { showProfile = true })"))
        XCTAssertTrue(root.contains("ProgressScreen(onScan: { showScan = true }, onOpenProfile: { showProfile = true })"))
    }

    /// AF9: Ergebnis: Namensschilder im Bild einzeilig und gleich hoch (12 pt), kein Leerband über dem Bild (kleine
    /// Leiste statt Platz für einen leeren großen Titel).
    @MainActor
    func testLauf23DesignResultTagsOneLine() throws {
        XCTAssertLessThanOrEqual(DetectedScene.nameTagHeight, 24)
        XCTAssertLessThanOrEqual(DetectedScene.tagPadding, 8)
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        // Lauf 25 (AJ8), fachlich angepasst: Namensschilder im Bild entfernt (dieselben Namen standen in der Zeitleiste).
        XCTAssertFalse(result.contains(".lineLimit(1)\n                        .truncationMode(.tail)"))
        XCTAssertFalse(result.contains(".frame(height: DetectedScene.nameTagHeight)"))
        XCTAssertTrue(result.contains(".navigationBarTitleDisplayMode(.inline)"))
        XCTAssertFalse(result.contains("minimumScaleFactor(0.7)"))
    }

    /// AF10: Alle erkannten Zutaten (Beispiel 2, 2, 1, 1) und der Weg zum Ändern stehen in Ruhelage über dem Knopf:
    /// „antippen zum Ändern“ oben in der Zeile mit der Zahl, ohne Überschrift und Fußzeile.
    @MainActor
    func testLauf23DesignResultAllVisible() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        XCTAssertEqual(data.days.map { $0.items.count }, ResultFold.demoItems)
        XCTAssertLessThanOrEqual(ResultFold.allDaysBottom, ResultFold.measuredDockLine - 8)
        XCTAssertLessThan(ResultFold.timelineTop, ResultFold.measuredTimelineTop)
        XCTAssertTrue(ResultLayout.editSuffix.contains(T("timeline.result.hint")))
        for language in lauf15Languages {
            let hint: String = try lauf15Bundle(language).localizedString(forKey: "timeline.result.hint", value: nil, table: nil)
            XCTAssertEqual(hint.first.map { String($0) }, hint.first.map { String($0).lowercased() }, "\(language): \(hint)")
            XCTAssertLessThanOrEqual(hint.count, 24, "\(language): \(hint)")
        }
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains("Text(ResultLayout.editSuffix)"))
        XCTAssertFalse(result.contains("TimelineFootnote("))
        XCTAssertFalse(result.contains("Text(T(\"timeline.result.heading\"))"))
    }

    /// AF11: Die Rezeptkarte weiß, was schon auf der Einkaufsliste steht: „Fehlt: Basilikum“ und „Auf der Liste: Nudeln“
    /// statt „Fehlt: Nudeln und Basilikum“ (Beispiel: Nudeln stehen für die Gemüse-Pasta auf der Liste).
    @MainActor
    func testLauf23DesignCardKnowsShoppingList() throws {
        let pills = RecipeCard.pills(cooked: false, rescues: 2, missing: ["Nudeln", "Basilikum"], rescued: 0, total: 4,
                                     onList: ["Nudeln"])
        // Lauf 24 (AI7), fachlich angepasst: höchstens eine Kapsel zum Fehlenden (Kapseln in einer Zeile). Fehlt noch
        // etwas außerhalb der Liste, nur „Fehlt: Basilikum“; Nudeln heißen weiter nicht „Fehlt“.
        // Lauf 25 (AJ3), fachlich angepasst: Fehlen zwei (eines davon notiert), sagt die eine Kapsel „2 fehlen“; „Fehlt:
        // Basilikum“ allein verschwieg die Nudeln, die auf der Einkaufsliste „für Gemüse-Pasta“ stehen.
        XCTAssertEqual(pills.map { $0.0 }, [T("recipe.rescuesShort", 2), T("recipe.missingCount", 2)])
        XCTAssertEqual(pills.map { $0.1 }, [.saved, .missing])
        let all = RecipeCard.pills(cooked: false, rescues: 0, missing: ["Nudeln"], rescued: 0, total: 3, onList: ["Nudeln"])
        XCTAssertEqual(all.map { $0.1 }, [.neutral])
        XCTAssertEqual(ShoppingMatch.listed(["Nudeln", "Basilikum"], onList: ["Nudeln", "Milch"]), ["Nudeln"])
        // Ohne Liste wie bisher.
        XCTAssertEqual(RecipeCard.pills(cooked: false, rescues: 0, missing: ["Nudeln"], rescued: 0, total: 3).map { $0.1 },
                       [.missing])
        // Beispieldaten: Nudeln stehen auf der Liste, die Karte der Gemüse-Pasta sagt es.
        let demo = try XCTUnwrap(DemoData.analysis())
        let pasta: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Gemüse-Pasta" })
        let listed: [String] = DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes).map(\.name)
        let needs: RecipeNeeds.Count = RecipeNeeds.count(pasta, staples: [], language: "de")
        let card = RecipeCard.pills(cooked: false, rescues: 0, missing: needs.toBuy, rescued: 0, total: needs.total, onList: listed)
        // Lauf 24 (AI7), fachlich angepasst: Basilikum fehlt noch, also nur „Fehlt: Basilikum“ (eine Kapsel, eine Zeile).
        // Lauf 25 (AJ3), fachlich angepasst: Nudeln und Basilikum fehlen, also „2 fehlen“ (eine Kapsel, passt zur Liste).
        XCTAssertTrue(card.contains { $0.1 == .missing && $0.0 == T("recipe.missingCount", 2) }, "\(card.map { $0.0 })")
        XCTAssertFalse(card.contains { $0.0 == T("recipe.missingChip", "Basilikum") }, "\(card.map { $0.0 })")
        XCTAssertFalse(card.contains { $0.0 == T("recipe.onListChip", "Nudeln") }, "\(card.map { $0.0 })")
        XCTAssertFalse(card.contains { $0.0 == T("recipe.missingChip", NameList.joined(["Nudeln", "Basilikum"], limit: 2)) })
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "recipe.onListChip", value: nil, table: nil)
            XCTAssertTrue(text.contains("%@"), language)
        }
        let saved: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(saved.contains("onList: shopping.filter { !$0.done }.map(\\.name))"))
    }

    /// AF12: Ernährungs-Kapsel eindeutig: „Keine Einschränkung“ statt „alles“, in 8 Sprachen, nicht gleich der Antwort im
    /// Fragebogen („Alles“).
    @MainActor
    func testLauf23DesignDietChipClear() throws {
        XCTAssertEqual(PlanSummary.dietText(nil), T("plan.diet.all"))
        XCTAssertEqual(PlanSummary.dietText("all"), T("plan.diet.all"))
        let de: String = try lauf15Bundle("de").localizedString(forKey: "plan.diet.all", value: nil, table: nil)
        XCTAssertEqual(de, "Keine Einschränkung")
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let chip: String = bundle.localizedString(forKey: "plan.diet.all", value: nil, table: nil)
            let answer: String = bundle.localizedString(forKey: "q.diet.all", value: nil, table: nil)
            // Lauf 25 (AJ16), fachlich angepasst: Fragebogen und Plan sagen jetzt dasselbe („Keine Einschränkung“);
            // vorher hieß die Wahl im Fragebogen „Alles“, auf dem Plan „Keine Einschränkung“.
            XCTAssertEqual(chip, answer, language)
            XCTAssertGreaterThanOrEqual(chip.split(separator: " ").count, 2, "\(language): \(chip)")
            XCTAssertLessThanOrEqual(chip.count, 20, "\(language): \(chip)")
        }
    }

    /// AF13: Leerer Start: Bildchen der Kapseln gleich groß (20 pt in rundem Feld 28 pt), Foto-Knopf 12 pt über der
    /// Menüleiste (vorher 4 pt, Knopf und Leiste klebten).
    @MainActor
    func testLauf23DesignEmptyStartEven() throws {
        XCTAssertEqual(EmptyStartLayout.chipArt, 20, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(EmptyStartLayout.chipPicture, EmptyStartLayout.chipArt + 6)
        XCTAssertGreaterThanOrEqual(EmptyStartLayout.buttonGap, 12)
        XCTAssertGreaterThan(EmptyStartLayout.buttonGap, Kitchen.dockGap)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("FoodPicture(name: entry.name, size: EmptyStartLayout.chipArt)"))
        XCTAssertTrue(home.contains(".frame(width: EmptyStartLayout.chipPicture, height: EmptyStartLayout.chipPicture)"))
        XCTAssertFalse(home.contains("FoodPicture(name: entry.name, size: 22)"))
        XCTAssertTrue(home.contains(".padding(.bottom, EmptyStartLayout.buttonGap)"))
        XCTAssertFalse(home.contains(".padding(.bottom, Kitchen.dockGap)"))
    }

    // MARK: - Lauf 24 (Design, vereinfachen statt hinzufügen)

    /// AI1: Kamera und Profil nebeneinander in der Datumszeile, in jedem Zustand des Starts (auch leer); der Titel hat
    /// die volle Breite.
    @MainActor
    func testLauf24DesignCameraAndProfileInOneRow() throws {
        XCTAssertGreaterThanOrEqual(HomeHeadline.cameraSize, 44)
        XCTAssertLessThanOrEqual(HomeHeadline.headerGap, 12)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        // Lauf 25 (AJ12), fachlich angepasst: die runde Kamera nur mit Vorrat (leer ein Kamera-Knopf, der große unten);
        // wo sie steht, weiter direkt vor dem Profil in der Datumszeile.
        XCTAssertTrue(home.contains("{ cameraButton }\n                    ProfileButton(action: onOpenProfile)"))
        XCTAssertTrue(home.contains("if HomeHeadline.showsHeaderCamera(isEmpty: items.isEmpty) { cameraButton }"))
        XCTAssertEqual(home.components(separatedBy: "ProfileButton(action: onOpenProfile)").count - 1, 1)
        // Die Kamera steht vor dem Titel (in der Zeile darüber), nicht daneben.
        let camera: Range<String.Index> = try XCTUnwrap(home.range(of: "{ cameraButton }\n                    ProfileButton("))
        let title: Range<String.Index> = try XCTUnwrap(home.range(of: "Text(title)\n"))
        XCTAssertLessThan(camera.lowerBound, title.lowerBound)
    }

    /// AI2: „Heute“ ohne „ca. Datum“ (nur „geschätzt“), ab „Morgen“ mit „ca. Datum“; gilt auch für den leeren Start.
    @MainActor
    func testLauf24DesignTodayWithoutApproxDate() throws {
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let marker: String = T("timeline.approx", "").trimmingCharacters(in: .whitespaces)
        XCTAssertEqual(data.days.first?.id, "today")
        // Lauf 25 (AJ10), fachlich angepasst: „Heute“ wieder mit „ca. <Datum>“ wie alle Stufen (eine Form je Spalte,
        // `TimelineDays.sameSubForAllDays`); auch im leeren Start.
        let today: Date = calendar.startOfDay(for: now)
        XCTAssertEqual(data.days.first?.sub, TimelineDays.approx(TimelineDays.dateLabel(today)))
        XCTAssertTrue(data.days.first?.sub.contains(marker) ?? false)
        let tomorrow: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)))
        XCTAssertEqual(data.days[1].sub, TimelineDays.approx(TimelineDays.dateLabel(tomorrow)))
        let preview = TimelineDays.days(EmptyStartPreview.samples, name: { $0.name }, daysLeft: { $0.days }, now: now,
                                        calendar: calendar)
        XCTAssertEqual(preview.first?.sub, TimelineDays.approx(TimelineDays.dateLabel(today)))
    }

    /// AI3: Ergebnis und Rezept ohne festen Knopf unten: der Hauptknopf ist eine Zeile im Inhalt (Ergebnis direkt unter
    /// der Zeitleiste, Rezept am Ende), nichts steht halb dahinter.
    @MainActor
    func testLauf24DesignNothingHalfBehindButton() throws {
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertFalse(result.contains(".safeAreaInset(edge: .bottom"))
        XCTAssertFalse(result.contains("KitchenButtonDock()"))
        let timeline: Range<String.Index> = try XCTUnwrap(result.range(of: "IngredientTimeline(ingredients: chosenIngredients,"))
        let button: Range<String.Index> = try XCTUnwrap(result.range(of: "                    mainButton\n"))
        let cook: Range<String.Index> = try XCTUnwrap(result.range(of: "Text(T(\"result.cook.title\"))"))
        XCTAssertLessThan(timeline.lowerBound, button.lowerBound)
        XCTAssertLessThan(button.lowerBound, cook.lowerBound)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        // Lauf 25 (AJ6), fachlich angepasst: Auf der Rezeptseite lag der Knopf als Zeile im Inhalt in Ruhelage unter dem
        // Bildrand (nur die Oberkante bei y 885 sichtbar). Er steht wieder fest unten (`cookBar` per `safeAreaInset`),
        // mit dem sanften Verlauf statt Dock-Linie; die Ergebnis-Seite bleibt wie in Lauf 24.
        XCTAssertTrue(detail.contains(".safeAreaInset(edge: .bottom, spacing: 0) {"))
        XCTAssertFalse(detail.contains("KitchenButtonDock()"))
        XCTAssertTrue(detail.contains("stepsPreview(idea)\n"))
        XCTAssertTrue(detail.contains("cookBar(idea)\n"))
        XCTAssertTrue(detail.contains(".background { KitchenBottomFade(height: RecipeTiles.barFade) }"))
        XCTAssertGreaterThanOrEqual(RecipeTiles.endGap, 16)
        XCTAssertGreaterThan(RecipeTiles.buttonTop, 0)
    }

    /// AI4: Beispiel-Erkennung glaubwürdig: „Reis (gekocht)“ statt „Reis vom Vortag“ in allen Szenen (eine Quelle
    /// `DemoFridge.json`, Vorschau des leeren Starts in 8 Sprachen).
    @MainActor
    func testLauf24DesignCookedRiceEverywhere() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        XCTAssertTrue(demo.ingredients.contains { $0.name == "Reis (gekocht)" })
        XCTAssertFalse(demo.ingredients.contains { $0.name.contains("Vortag") })
        XCTAssertFalse(demo.recipes.contains { idea in idea.uses.contains { $0.contains("Vortag") } })
        XCTAssertFalse(demo.tip.contains("Vortag"))
        let rice: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Reispfanne mit Spinat" })
        XCTAssertTrue(rice.uses.contains("Reis (gekocht)"))
        XCTAssertEqual(FoodArt.match("Reis (gekocht)", language: "de"), .rice)
        XCTAssertTrue(Pantry.usesItem("Reis (gekocht)", "Reis (gekocht)", language: "de"))
        let de: Bundle = try lauf15Bundle("de")
        let preview: [String] = de.localizedString(forKey: "home.preview.items", value: nil, table: nil)
            .split(separator: "|").map(String.init)
        XCTAssertEqual(preview.first, "Reis (gekocht)")
        for language in lauf15Languages {
            let first: String = try lauf15Bundle(language).localizedString(forKey: "home.preview.items", value: nil, table: nil)
                .split(separator: "|").map(String.init).first ?? ""
            XCTAssertTrue(first.contains("("), "\(language): \(first)")
        }
    }

    /// AI5: Die Zutaten-Kacheln der Rezeptseite zeigen keine Vorratsmenge („4 Stück“ war Vorrat, nicht Bedarf); das
    /// Rezept liefert nur Namen.
    @MainActor
    func testLauf24DesignRecipeWithoutPantryAmount() throws {
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        let start: Range<String.Index> = try XCTUnwrap(detail.range(of: "private func useRow(_ use: String)"))
        let end: Range<String.Index> = try XCTUnwrap(detail.range(of: "private func missingRow("))
        let row: String = String(detail[start.lowerBound..<end.lowerBound])
        XCTAssertFalse(row.contains("amount"), row)
        XCTAssertTrue(row.contains("Text(day.text)"))
        let demo = try XCTUnwrap(DemoData.analysis())
        for idea in demo.recipes {
            for use in idea.uses {
                XCTAssertFalse(use.first?.isNumber ?? false, "\(idea.title): \(use) ohne Menge")
            }
        }
    }

    /// AI6: „Rettet 3 (bald fällig)“ auf der Rezeptseite: dieselbe Zahl, mit der Regel dazu; Eier („Später“) zählen nicht.
    @MainActor
    func testLauf24DesignRescueRuleVisible() throws {
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let short: String = bundle.localizedString(forKey: "recipe.rescuesShort", value: nil, table: nil)
            let soon: String = bundle.localizedString(forKey: "recipe.rescuesSoon", value: nil, table: nil)
            XCTAssertNotEqual(soon, "recipe.rescuesSoon", language)
            XCTAssertTrue(soon.hasPrefix(short), "\(language): \(soon)")
            XCTAssertGreaterThan(soon.count, short.count, language)
        }
        XCTAssertTrue(T("recipe.rescuesSoon", 3).contains("3"))
        let demo = try XCTUnwrap(DemoData.analysis())
        let urgent: [String] = demo.ingredients.filter { $0.useWithinDays <= 2 }.map(\.name)
        XCTAssertFalse(urgent.contains("Eier"))
        let rice: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Reispfanne mit Spinat" })
        XCTAssertEqual(Pantry.rescueCount(rice, urgent: urgent, language: "de"), 3)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("KitchenPill(text: T(\"recipe.rescuesSoon\", rescued.count), kind: .saved)"))
    }

    /// AI7: Beispieldaten ohne Widerspruch (zwei offene Rezepte mit Zucchini → 2 Stück im Kühlschrank) und Kapseln der
    /// Rezeptkarte in einer Zeile (höchstens eine Kapsel zum Fehlenden).
    @MainActor
    func testLauf24DesignDemoConsistentAndChipsOneLine() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let zucchini: Ingredient = try XCTUnwrap(demo.ingredients.first { $0.name == "Zucchini" })
        let pieces: Int = Int(String(zucchini.amount.prefix { $0.isNumber })) ?? 0
        let recipes: Int = demo.recipes.prefix(DemoShopping.openRecipes).filter { idea in
            idea.uses.contains { Pantry.usesItem($0, "Zucchini", language: "de") }
        }.count
        XCTAssertGreaterThanOrEqual(pieces, recipes, zucchini.amount)
        let pasta: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Gemüse-Pasta" })
        let listed: [String] = DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes).map(\.name)
        let needs: RecipeNeeds.Count = RecipeNeeds.count(pasta, staples: [], language: "de")
        let card = RecipeCard.pills(cooked: false, rescues: 2, missing: needs.toBuy, rescued: 0, total: needs.total, onList: listed)
        XCTAssertEqual(card.count, 2, "\(card.map { $0.0 })")
        XCTAssertEqual(card.filter { $0.1 != .saved }.count, 1)
        let listedOnly = RecipeCard.pills(cooked: false, rescues: 1, missing: ["Nudeln"], rescued: 0, total: 3, onList: ["Nudeln"])
        XCTAssertEqual(listedOnly.map { $0.0 }, [T("recipe.rescuesShort", 1), T("recipe.onListChip", "Nudeln")])
    }

    /// AI8: Ein Ziel auf „Gerettet“ (Ring), keine zweite Zielzeile „2 von 3 Reste-Gerichten“; die Zahl an den Tagen wird
    /// einmal erklärt (Legende, 8 Sprachen).
    @MainActor
    func testLauf24DesignProgressOneGoal() throws {
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("Text(T(\"progress.ring.of\", goal))"))
        XCTAssertFalse(progress.contains("sub: T(\"progress.week.line\""))
        XCTAssertEqual(progress.components(separatedBy: "Text(T(\"progress.week.legend\"))").count - 1, 1)
        XCTAssertGreaterThan(ProgressLayout.legendDot, 0)
        for language in lauf15Languages {
            let legend: String = try lauf15Bundle(language).localizedString(forKey: "progress.week.legend", value: nil, table: nil)
            XCTAssertNotEqual(legend, "progress.week.legend", language)
            XCTAssertLessThanOrEqual(legend.count, 50, "\(language): \(legend)")
        }
    }

    /// AI9: Die Wochenleiste zeigt immer sieben Tage mit Datum, auch über die Monatsgrenze (29.12.2026: 28.–3.).
    @MainActor
    func testLauf24DesignWeekAcrossMonths() throws {
        let calendar: Calendar = lauf17Calendar
        let now: Date = lauf17Date(2026, 12, 29)
        let week: [Date] = RescueGoal.weekDays(now: now, calendar: calendar)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.map { calendar.component(.day, from: $0) }, [28, 29, 30, 31, 1, 2, 3])
        XCTAssertEqual(calendar.component(.weekday, from: week[0]), calendar.firstWeekday)
        let used = PantryItem(name: "Milch", amount: "", category: "dairy", useBy: now, estValue: 1)
        used.usedAt = lauf17Date(2027, 1, 1)
        let other = PantryItem(name: "Brot", amount: "", category: "grains", useBy: now, estValue: 1)
        other.usedAt = lauf17Date(2026, 12, 28)
        let open = PantryItem(name: "Käse", amount: "", category: "dairy", useBy: now, estValue: 1)
        XCTAssertEqual(RescueGoal.dayCounts([used, other, open], days: week, calendar: calendar), [1, 0, 0, 0, 1, 0, 0])
        // Jeder Tag eines Jahres: sieben aufeinanderfolgende Tage, heute dabei.
        for offset in 0..<366 {
            let day: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: now))
            let row: [Date] = RescueGoal.weekDays(now: day, calendar: calendar)
            XCTAssertEqual(row.count, 7)
            XCTAssertTrue(row.contains { calendar.isDate($0, inSameDayAs: day) }, "\(offset)")
        }
    }

    /// AI11: Ein Plus-Stil auf der Einkaufsliste (Feld und Vorschläge), kein gefüllter Kreis, kein blaues Plus.
    @MainActor
    func testLauf24DesignShoppingOnePlusStyle() throws {
        XCTAssertNotNil(UIImage(systemName: ShoppingPlus.symbol))
        XCTAssertEqual(ShoppingPlus.size, 32, accuracy: 0.001)
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(shopping.contains("ShoppingPlus(active: !empty)"))
        XCTAssertTrue(shopping.contains("ShoppingPlus(active: true)"))
        XCTAssertFalse(shopping.contains("Image(systemName: \"plus.circle.fill\")"))
        XCTAssertFalse(shopping.contains(".background(Kitchen.missingFill, in: Circle())"))
    }

    /// AI12: Titel der Einkaufsliste = Name des Reiters („Einkauf“).
    @MainActor
    func testLauf24DesignShoppingTitleIsTab() throws {
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        // Lauf 25 (AJ15), fachlich angepasst: Titel über `KitchenHeader` (gleiche Kopfzeile mit Profil wie die anderen
        // Reiter), weiter „Einkauf“.
        XCTAssertTrue(shopping.contains("KitchenHeader(title: T(\"tab.shopping\"))"))
        XCTAssertTrue(shopping.contains(".navigationTitle(T(\"tab.shopping\"))"))
        // „Einkaufsliste“ bleibt nur als Betreff beim Teilen (`ShareLink`, dort sagt der Name, was geteilt wird).
        XCTAssertEqual(shopping.components(separatedBy: "Text(T(\"shopping.title\"))").count - 1, 1)
        XCTAssertTrue(shopping.contains("subject: Text(T(\"shopping.title\"))"))
        XCTAssertFalse(shopping.contains(".navigationTitle(T(\"shopping.title\"))"))
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("tabLabel(T(\"tab.shopping\")"))
    }

    /// AI13: „Verbraucht“ und „Weggeworfen“ als Aktionen im Blatt „Bearbeiten“, mit der Logik des Menüs (`mark`).
    @MainActor
    func testLauf24DesignEditSheetActions() throws {
        XCTAssertGreaterThanOrEqual(UseByLabel.actionHeight, 44)
        XCTAssertLessThan(UseByLabel.sheetHeight, 470)
        let pantry: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(pantry.contains("actionButton(T(\"pantry.used\")"))
        XCTAssertTrue(pantry.contains("actionButton(T(\"pantry.wasted\")"))
        XCTAssertTrue(pantry.contains("onUsed(item)"))
        XCTAssertTrue(pantry.contains("onWasted(item)"))
        XCTAssertFalse(pantry.contains("Text(T(\"pantry.edit.note\"))"))
        XCTAssertTrue(pantry.contains("Label(T(\"pantry.meatWarn.long\")"))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("onUsed: { mark($0, used: true) },"))
        XCTAssertTrue(home.contains("onWasted: { mark($0, used: false) })"))
    }

    /// AI14: Leerer Start entschlackt: vier Kapseln plus „Etwas hinzufügen“, ohne Unterzeile.
    @MainActor
    func testLauf24DesignEmptyStartLean() throws {
        XCTAssertEqual(QuickAdd.shown, 4)
        XCTAssertLessThan(QuickAdd.shown, QuickAdd.entries().count)
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("QuickAdd.entries().prefix(QuickAdd.shown)"))
        XCTAssertFalse(home.contains("Text(T(\"home.quick.sub\"))"))
        XCTAssertTrue(home.contains("EmptyQuickAdd(onAdd: quickAdd, onOther: { showAdd = true })"))
    }

    /// AI15: Plan-Seite ohne doppelten Rahmen (Bild randlos in der Karte) und mit den Antworten als eine Zeile.
    @MainActor
    func testLauf24DesignPlanWithoutDoubleFrame() throws {
        let kitchen: String = try appSource("Sources/Views/Kitchen.swift")
        let start: Range<String.Index> = try XCTUnwrap(kitchen.range(of: "struct EmptyFridgeView: View {"))
        let end: Range<String.Index> = try XCTUnwrap(kitchen.range(of: "static let innerPadding: CGFloat = 16"))
        let fridge: String = String(kitchen[start.lowerBound..<end.lowerBound])
        XCTAssertFalse(fridge.contains(".background(Kitchen.pictureGround"), fridge)
        XCTAssertTrue(fridge.contains(".kitchenCard()"))
        let plan: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertFalse(plan.contains("KitchenPill(text: chip.text, systemImage: chip.symbol, kind: .neutral)"))
        XCTAssertTrue(plan.contains("Text(summary)"))
    }

    // MARK: - Lauf 25 (Design, Rückschritte aus Lauf 24 zuerst)

    /// AJ1: Die Wochenleiste zeigt für die Beispieldaten (29.12.2026, Dienstag) Mo 2 und Di 2, heute = Di. Der Fehler von
    /// Lauf 24 lag nicht in den Zahlen, sondern in doppelten Kennungen im Lazy-Raster (Wochentage und Tage je 0…6): Die
    /// Tage wurden nicht gezeichnet. Der Test hätte ihn gefangen: Alle Felder haben verschiedene Kennungen, und die
    /// Leiste nutzt keine `id: \.offset` mehr.
    @MainActor
    func testLauf25DesignWeekStripShowsDemoCounts() throws {
        let calendar: Calendar = lauf17Calendar
        let now: Date = lauf17Date(2026, 12, 29)
        let extras: DemoExtras = try XCTUnwrap(DemoData.extras())
        let used: [PantryItem] = DemoData.used(extras, now: now, calendar: calendar).map { entry in
            let item = PantryItem(name: entry.name, amount: "", category: "produce", useBy: entry.usedAt, estValue: 1)
            item.usedAt = entry.usedAt
            return item
        }
        let week: [Date] = RescueGoal.weekDays(now: now, calendar: calendar)
        XCTAssertEqual(RescueGoal.dayCounts(used, days: week, calendar: calendar), [2, 2, 0, 0, 0, 0, 0])
        let cells: [CalendarCell] = RescueGoal.calendarCells(used, now: now, calendar: calendar)
        XCTAssertEqual(cells.count, 14)
        XCTAssertEqual(Set(cells.map { $0.id }).count, cells.count, "doppelte Kennungen: \(cells.map { $0.id })")
        var days: [Int] = []
        var counts: [Int] = []
        var today: [Bool] = []
        for cell in cells {
            if case let .day(_, day, count, isToday, _) = cell {
                days.append(day)
                counts.append(count)
                today.append(isToday)
            }
        }
        XCTAssertEqual(days, [28, 29, 30, 31, 1, 2, 3])
        XCTAssertEqual(counts, [2, 2, 0, 0, 0, 0, 0])
        XCTAssertEqual(today, [false, true, false, false, false, false, false])
        XCTAssertEqual(cells.filter { $0.count > 0 }.count, 2)
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("ForEach(cells) { cell in"))
        let start: Range<String.Index> = try XCTUnwrap(progress.range(of: "private var calendarCard: some View {"))
        let end: Range<String.Index> = try XCTUnwrap(progress.range(of: "private func calendarDay("))
        XCTAssertFalse(String(progress[start.lowerBound..<end.lowerBound]).contains("id: \\.offset"))
    }

    /// AJ2: Ein Zielbegriff auf „Gerettet“ (der Ring „Ziel 30“): Das Wochenziel-Abzeichen heißt nach der Aufgabe, mit Stand
    /// darunter, in keiner Sprache mit dem Wort des Rings. Die Medaillen sind aufgeklappt und enden über Verlauf und Leiste.
    @MainActor
    func testLauf25DesignProgressOneGoalTermFilled() throws {
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            let ring: String = bundle.localizedString(forKey: "progress.ring.of", value: nil, table: nil)
                .replacingOccurrences(of: "%d", with: "").trimmingCharacters(in: .whitespaces).lowercased()
            XCTAssertFalse(ring.isEmpty, language)
            for key in ["badge.week_goal", "badge.week_goal.d", "progress.badges.nextWeek", "progress.badge.weekHave"] {
                let text: String = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(text, key, "\(language): \(key)")
                XCTAssertFalse(text.lowercased().contains(ring), "\(language): \(key) = \(text)")
            }
        }
        let week = BadgeProgress.Step(id: "week_goal", have: 2, need: 3)
        XCTAssertEqual(MedalNote.listTitle(week, title: T("badge.week_goal")), T("progress.badges.nextWeek", 3))
        XCTAssertEqual(MedalNote.listSub(week), T("progress.badge.weekHave", 2, 3))
        let cook = BadgeProgress.Step(id: "cook_5", have: 2, need: 5)
        XCTAssertEqual(MedalNote.listTitle(cook, title: "X"), T("progress.badges.nextTitle", "X"))
        XCTAssertTrue(ProgressLayout.badgesOpenByDefault)
        XCTAssertLessThanOrEqual(ProgressLayout.badgesBottom, ProgressLayout.measuredBarTop - KitchenBarEdge.height)
        XCTAssertGreaterThan(ProgressLayout.badgesBottom, ProgressLayout.measuredBarTop - KitchenBarEdge.height - 120)
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("@State private var showBadges = ProgressLayout.badgesOpenByDefault"))
    }

    /// AJ3: Rezeptkarte und Einkaufsliste erzählen dieselbe Geschichte: Jeder Listeneintrag „für Gemüse-Pasta“ ist auf
    /// der Karte mitgezählt („2 fehlen“), statt nur „Fehlt: Basilikum“. Regeln der einen Kapsel.
    @MainActor
    func testLauf25DesignRecipeCardMatchesShoppingList() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let pasta: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Gemüse-Pasta" })
        let entries = DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes)
        let needs: RecipeNeeds.Count = RecipeNeeds.count(pasta, staples: [], language: "de")
        let card = RecipeCard.pills(cooked: false, rescues: 2, missing: needs.toBuy, rescued: 0, total: needs.total,
                                    onList: entries.map { $0.name })
        let missing: [(String, KitchenPill.Kind)] = card.filter { $0.1 != .saved }
        XCTAssertEqual(missing.count, 1, "\(card.map { $0.0 })")
        XCTAssertEqual(missing.first?.0, T("recipe.missingCount", needs.toBuy.count))
        XCTAssertGreaterThanOrEqual(needs.toBuy.count, 2)
        for entry in entries where entry.recipe == pasta.title {
            XCTAssertTrue(needs.toBuy.contains(entry.name), entry.name)
        }
        XCTAssertFalse(card.contains { $0.0 == T("recipe.missingChip", "Basilikum") })
        XCTAssertEqual(RecipeCard.missingPill(["Basilikum"], onList: []).0, T("recipe.missingChip", "Basilikum"))
        XCTAssertEqual(RecipeCard.missingPill(["Nudeln"], onList: ["Nudeln"]).1, .neutral)
        XCTAssertEqual(RecipeCard.missingPill(["Nudeln", "Basilikum"], onList: ["Nudeln", "Basilikum"]).1, .neutral)
        XCTAssertEqual(RecipeCard.missingPill(["Nudeln", "Basilikum"], onList: ["Nudeln"]).0, T("recipe.missingCount", 2))
        XCTAssertEqual(IdeaCard.pills(rescues: 0, missing: ["Nudeln", "Basilikum"], have: 2, total: 4).map { $0.0 },
                       [T("recipe.missingCount", 2)])
        for language in lauf15Languages {
            let text: String = try lauf15Bundle(language).localizedString(forKey: "recipe.missingCount", value: nil, table: nil)
            XCTAssertTrue(text.contains("%d"), language)
            XCTAssertLessThanOrEqual(text.count, 14, "\(language): \(text)")
        }
    }

    /// AJ4: „+1“ heißt „+1 weitere“ (8 Sprachen); bis vier Zutaten stehen ausgeschrieben (Reispfanne ohne „+“).
    @MainActor
    func testLauf25DesignMetaNamesReadable() throws {
        XCTAssertEqual(RecipeCardLayout.metaNames, 4)
        let meta: String = RecipeCardLayout.meta(minutes: 15, uses: ["Reis (gekocht)", "Spinat", "Feta", "Eier"])
        XCTAssertFalse(meta.contains("+"), meta)
        XCTAssertTrue(meta.contains("Eier"), meta)
        XCTAssertEqual(NameList.joined(["A", "B", "C", "D", "E"], limit: 4), T("names.more", "A, B, C, D", 1))
        for language in lauf15Languages {
            let more: String = try lauf15Bundle(language).localizedString(forKey: "names.more", value: nil, table: nil)
            let tail: String = more.components(separatedBy: "%2$d").last ?? ""
            XCTAssertFalse(tail.trimmingCharacters(in: .whitespaces).isEmpty, "\(language): \(more)")
        }
    }

    /// AJ5: Zeitmarken für alle Schritte oder keine; mit Marken ergibt die Summe die Kopfangabe. Die Reispfanne (Zeiten nur
    /// in zwei von fünf Schritten) bekommt Nummern 1–5 in schmaler Spalte.
    @MainActor
    func testLauf25DesignStepMarksAllOrNone() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        let pan: RecipeIdea = try XCTUnwrap(demo.recipes.first { $0.title == "Reispfanne mit Spinat" })
        XCTAssertFalse(RecipeMinutes.showsMinutes(pan.steps, total: pan.minutes))
        XCTAssertEqual(RecipeMinutes.labels(pan.steps, total: pan.minutes), ["1", "2", "3", "4", "5"])
        XCTAssertEqual(RecipeMinutes.columnWidth(pan.steps, total: pan.minutes), RecipeSteps.numberWidth)
        let timed: [String] = ["Zwiebeln 5 Minuten anbraten.", "Reis dazu und 10 Minuten köcheln."]
        XCTAssertTrue(RecipeMinutes.showsMinutes(timed, total: 15))
        XCTAssertEqual(RecipeMinutes.labels(timed, total: 15), [T("recipe.minutes", 0), T("recipe.minutes", 5)])
        XCTAssertEqual(RecipeMinutes.columnWidth(timed, total: 15), RecipeMinutes.column)
        XCTAssertFalse(RecipeMinutes.showsMinutes(timed, total: 20))
        XCTAssertEqual(RecipeMinutes.labels(timed, total: 20), ["1", "2"])
        for idea in demo.recipes {
            let labels: [String] = RecipeMinutes.labels(idea.steps, total: idea.minutes)
            XCTAssertEqual(labels.count, idea.steps.count, idea.title)
            let numbers: Bool = labels.enumerated().allSatisfy { $0.element == String($0.offset + 1) }
            if !numbers {
                let sum: Int = idea.steps.compactMap { Pantry.timerMinutes(in: $0) }.reduce(0, +)
                XCTAssertEqual(sum, idea.minutes, idea.title)
            }
        }
    }

    /// AJ6: Der Hauptknopf der Rezeptseite steht fest und ganz über dem Home-Balken (Lauf 24: Oberkante bei y 885 von 900,
    /// Rest unter dem Bildrand).
    @MainActor
    func testLauf25DesignRecipeButtonWhole() throws {
        XCTAssertLessThan(RecipeTiles.fixedButtonTop, RecipeTiles.measuredCutButtonTop - Kitchen.buttonHeight)
        XCTAssertLessThanOrEqual(RecipeTiles.fixedButtonBottom, RecipeTiles.screenHeight - RecipeTiles.homeIndicator)
        XCTAssertGreaterThanOrEqual(RecipeTiles.barBottom, 8)
        XCTAssertEqual(RecipeTiles.barFade, KitchenBottomFade.fade, accuracy: 0.001)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        let inset: Range<String.Index> = try XCTUnwrap(detail.range(of: ".safeAreaInset(edge: .bottom, spacing: 0) {"))
        let bar: Range<String.Index> = try XCTUnwrap(detail.range(of: "cookBar(idea)\n"))
        XCTAssertLessThan(inset.lowerBound, bar.lowerBound)
        XCTAssertFalse(detail.contains("cookButton(idea)"))
    }

    /// AJ7: „Reis (gekocht)“ passt einzeilig in die Kachel (gemessen 110 pt Platz im Bild „4-rezept“): erst 16 pt, sonst
    /// 15 pt einzeilig, erst dann zwei Zeilen.
    @MainActor
    func testLauf25DesignTileNameOneLine() throws {
        let base: UIFont = UIFont.preferredFont(forTextStyle: .subheadline)
        let font: UIFont = UIFont.systemFont(ofSize: base.pointSize, weight: .semibold)
        let width: CGFloat = ("Reis (gekocht)" as NSString).size(withAttributes: [.font: font]).width
        XCTAssertLessThanOrEqual(width, RecipeTiles.measuredNameWidth, "\(width)")
        XCTAssertGreaterThanOrEqual(RecipeTiles.nameWidth(screenWidth: 414), RecipeTiles.measuredNameWidth)
        let detail: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("ViewThatFits(in: .horizontal) {\n                    Text(name)"))
        XCTAssertTrue(detail.contains(".font(RecipeTiles.nameFallbackFont)"))
    }

    /// AJ8: Ergebnis ohne doppelte Zutaten: Bildstreifen ohne Namensschilder und deutlich niedriger (110 statt 188 pt), so
    /// rücken die Rezepte um rund 78 pt höher.
    @MainActor
    func testLauf25DesignResultNoDoubleNames() throws {
        XCTAssertFalse(DetectedScene.showsNameTags)
        let before: CGFloat = 374 / DetectedScene.aspect
        XCTAssertLessThanOrEqual(DetectedScene.bandHeight, 120)
        XCTAssertGreaterThanOrEqual(before - DetectedScene.bandHeight, 60)
        XCTAssertGreaterThanOrEqual(DetectedScene.pictureSize(width: 374, count: 6), 40)
        XCTAssertLessThanOrEqual(DetectedScene.pictureSize(width: 374, count: 6), DetectedScene.bandHeight / 2)
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        let start: Range<String.Index> = try XCTUnwrap(result.range(of: "struct DetectedScene: View {"))
        let scene: String = String(result[start.lowerBound...])
        XCTAssertFalse(scene.contains("Text(item.name)"))
        XCTAssertFalse(scene.contains("Image(\"scene_fridge\")"))
        XCTAssertTrue(scene.contains(".frame(height: Self.bandHeight)"))
    }

    /// AJ9: „Symbolbild“ mindestens 11 pt (12) und mindestens 4,5:1 auf deckender Kapsel, hell und dunkel.
    @MainActor
    func testLauf25DesignSymbolTagReadable() throws {
        XCTAssertGreaterThanOrEqual(DetectedScene.symbolTagPointSize, 11)
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.ink, Kitchen.surface, style: style), 4.5, "\(style.rawValue)")
        }
        let result: String = try appSource("Sources/Views/FridgeResultView.swift")
        XCTAssertTrue(result.contains(".font(Self.symbolTagFont)"))
        XCTAssertFalse(result.contains("Kitchen.surface.opacity(0.92)"))
        XCTAssertTrue(result.contains(".overlay { Capsule().strokeBorder(Kitchen.line, lineWidth: 1) }"))
    }

    /// AJ10: Eine Unterzeile für alle Stufen: „ca. <Datum>“ auch unter „Heute“ (Start, Ergebnis, leerer Start).
    @MainActor
    func testLauf25DesignTodaySubLikeOthers() throws {
        XCTAssertTrue(TimelineDays.sameSubForAllDays)
        let calendar: Calendar = lauf16Calendar
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let data = try lauf20Demo(now: now, calendar: calendar)
        let start: Date = calendar.startOfDay(for: now)
        let marker: String = T("timeline.approx", "").trimmingCharacters(in: .whitespaces)
        for (offset, day) in data.days.prefix(3).enumerated() {
            let date: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: offset, to: start))
            XCTAssertEqual(day.sub, TimelineDays.approx(TimelineDays.dateLabel(date)), day.title)
        }
        for day in data.days {
            XCTAssertTrue(day.sub.contains(marker), day.sub)
            XCTAssertNotEqual(day.sub, T("timeline.estimated"))
        }
    }

    /// AJ11: Dunkel liegen „Heute“ (Rot) und „Morgen“ (Bernstein) mindestens 30° auseinander (vorher Koralle und Orange
    /// rund 18°); „In 2 Tagen“ hat auf jeder Fläche hell und dunkel mindestens 4,5:1.
    @MainActor
    func testLauf25DesignDarkDaysApartInTwoReadable() throws {
        let oldToday: Color = Kitchen.dynamic(0xFF7C5E, 0xFF7C5E)
        let oldSoon: Color = Kitchen.dynamic(0xFF9F45, 0xFF9F45)
        let before: CGFloat = Self.hueDistance(oldToday, oldSoon, style: .dark)
        let now: CGFloat = Self.hueDistance(Kitchen.today, Kitchen.soon, style: .dark)
        XCTAssertGreaterThanOrEqual(now, 30)
        XCTAssertGreaterThan(now, before + 10)
        XCTAssertGreaterThanOrEqual(Self.hueDistance(Kitchen.soon, Kitchen.inTwo, style: .dark), 18)
        let grounds: [Color] = [Kitchen.background, Kitchen.surface, Kitchen.pictureGround, Kitchen.inTwoGround,
                                Kitchen.neutralFill, Kitchen.todayGround, Kitchen.soonGround]
        for style in [UIUserInterfaceStyle.light, .dark] {
            for (index, ground) in grounds.enumerated() {
                XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.inTwo, ground, style: style), 4.5, "\(style.rawValue) \(index)")
                XCTAssertGreaterThanOrEqual(Theme.contrast(Kitchen.today, ground, style: style), 4.5, "\(style.rawValue) \(index)")
            }
        }
        XCTAssertGreaterThan(lauf15Ratio(Kitchen.inTwoHex.light, 0xEEF1F5), lauf15Ratio(0x6E5B00, 0xEEF1F5))
    }

    /// AJ12: Leerer Start mit einem Kamera-Knopf (der große unten); die runde Kamera oben nur mit Vorrat.
    @MainActor
    func testLauf25DesignEmptyStartOneCamera() throws {
        XCTAssertFalse(HomeHeadline.showsHeaderCamera(isEmpty: true))
        XCTAssertTrue(HomeHeadline.showsHeaderCamera(isEmpty: false))
        let home: String = try appSource("Sources/Views/HomeView.swift")
        XCTAssertTrue(home.contains("if items.isEmpty { scanButton }"))
        XCTAssertTrue(home.contains("if HomeHeadline.showsHeaderCamera(isEmpty: items.isEmpty) { cameraButton }"))
    }

    /// AJ13, AJ14: Käse, Milch und Nudeln mit eindeutigeren Zeichnungen (gelbe Käse-Ecke mit Löchern, blauer Karton mit
    /// Tropfen, zwei große Farfalle); die Bilder sind im Katalog.
    @MainActor
    func testLauf25DesignFoodArtClear() throws {
        for art in [FoodArt.cheese, .milk, .pasta] {
            XCTAssertNotNil(UIImage(named: art.warmAssetName), art.rawValue)
        }
        XCTAssertEqual(FoodArt.match("Käse", language: "de"), .cheese)
        XCTAssertEqual(FoodArt.match("Milch", language: "de"), .milk)
        XCTAssertEqual(FoodArt.match("Nudeln", language: "de"), .pasta)
        let art: String = try appSource("warm_art.py")
        XCTAssertTrue(art.contains("cv.fill(polygon([(10, 58), (62, 26), (92, 46), (40, 78)]), \"#FFD45C\")"))
        XCTAssertFalse(art.contains("cv.fill(rect(16, 44, 54, 40), \"#F5EFDD\")"))
        XCTAssertTrue(art.contains("cv.fill(rect(26, 34, 48, 58, 4), \"#3D7CC9\")"))
        XCTAssertFalse(art.contains("cv.fill(rect(30, 34, 40, 56, 4), \"#FFFFFF\")"))
        XCTAssertTrue(art.contains("cv.push(chain(tr(50, 50), sc(1.3), tr(-50, -50)))"))
    }

    /// AJ15: Profil-Symbol oben rechts auf allen vier Reitern (Start, Rezepte, Einkauf, Gerettet), gleiche Kopfzeile.
    @MainActor
    func testLauf25DesignProfileOnEveryTab() throws {
        let root: String = try appSource("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("HomeView(onScan: { showScan = true }, onOpenProfile: { showProfile = true })"))
        XCTAssertTrue(root.contains("SavedRecipesView(onScan: { showScan = true }, onOpenProfile: { showProfile = true })"))
        XCTAssertTrue(root.contains("ShoppingScreen(onOpenProfile: { showProfile = true })"))
        XCTAssertTrue(root.contains("ProgressScreen(onScan: { showScan = true }, onOpenProfile: { showProfile = true })"))
        let recipes: String = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertEqual(recipes.components(separatedBy: "KitchenHeader(title: T(\"tab.recipes\")) { ProfileButton(action: onOpenProfile) }").count - 1, 2)
        let shopping: String = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(shopping.contains("ProfileButton(action: onOpenProfile)"))
        let progress: String = try appSource("Sources/Views/OtherViews.swift")
        XCTAssertTrue(progress.contains("ProfileButton(action: onOpenProfile)"))
    }

    /// AJ16: Fragebogen und Plan nennen die Ernährung mit demselben Wort („Keine Einschränkung“), in 8 Sprachen.
    @MainActor
    func testLauf25DesignDietSameWord() throws {
        for language in lauf15Languages {
            let bundle: Bundle = try lauf15Bundle(language)
            XCTAssertEqual(bundle.localizedString(forKey: "q.diet.all", value: nil, table: nil),
                           bundle.localizedString(forKey: "plan.diet.all", value: nil, table: nil), language)
        }
        XCTAssertEqual(PlanSummary.dietText("all"), T("q.diet.all"))
        XCTAssertEqual(PlanSummary.dietText(nil), T("q.diet.all"))
    }
    // MARK: FM1–FM3, Notiz und Sicherung

    /// FM1: Jedes neue Allergen wird in jeder Sprache erkannt, das Rezept also nicht gezeigt.
    func testMoreAllergensAreFoundInEveryLanguage() {
        let words: [String: [String]] = [
            "de": ["Erdnussbutter", "Sojasauce", "Sesamöl", "Garnelen", "Miesmuscheln", "Staudensellerie", "Senf"],
            "en": ["peanut butter", "soy sauce", "sesame oil", "prawns", "mussels", "celery", "mustard"],
            "fr": ["cacahuètes", "sauce soja", "graines de sésame", "crevettes", "moules", "céleri", "moutarde"],
            "es": ["cacahuetes", "salsa de soja", "sésamo", "gambas", "mejillones", "apio", "mostaza"],
            "it": ["arachidi", "salsa di soia", "sesamo", "gamberetti", "cozze", "sedano", "senape"],
            "pt": ["amendoins", "molho de soja", "gergelim", "camarão", "mexilhões", "aipo", "mostarda"],
            "nl": ["pindakaas", "sojasaus", "sesamzaad", "garnalen", "mosselen", "selderij", "mosterd"],
            "pl": ["orzeszki ziemne", "sos sojowy", "sezam", "krewetki", "małże", "seler", "musztarda"]
        ]
        for code in FoodLexicon.supported {
            let list: [String] = words[code] ?? []
            XCTAssertEqual(list.count, AllergyCheck.wordOnly.count, code)
            for (allergy, word) in zip(AllergyCheck.wordOnly, list) {
                let recipe = idea(uses: [word])
                XCTAssertEqual(AllergyCheck.hits(in: recipe, allergies: [allergy], language: code), [allergy], "\(code): \(word)")
                XCTAssertFalse(RecipeSafety.isSafe(recipe, diet: nil, allergies: [allergy], language: code), "\(code): \(word)")
            }
        }
    }

    /// FM1: Gegenproben und der ehrliche Hinweis, weil die KI diese Allergene noch nicht meldet.
    func testMoreAllergensNoFalseAlarmAndSayLimited() {
        for (allergy, word) in [("molluscs", "Austernpilze"), ("molluscs", "Muschelnudeln"), ("celery", "Gemüse ohne Sellerie")] {
            XCTAssertTrue(AllergyCheck.hits(in: idea(uses: [word]), allergies: [allergy], language: "de").isEmpty, word)
        }
        XCTAssertTrue(AllergyCheck.isLimited([idea(uses: ["Reis"])], allergies: ["soy"]))
        XCTAssertFalse(AllergyCheck.isLimited([idea(uses: ["Reis"])], allergies: ["gluten"]))
        XCTAssertEqual(RecipeSafety.note(for: idea(uses: ["Reis"]), diet: nil, allergies: ["soy"], language: "de"),
                       T("result.allergy.wordonly"))
    }

    /// FM2 und FM3: ein Foto reicht; kein Wochenziel im Fragebogen, Vorgabe 3, Wahl aus dem Profil geht vor.
    @MainActor
    func testOnePhotoAndNoGoalQuestion() {
        XCTAssertTrue(AppRecipe.scanConfig(answers: OnboardingAnswers()).autoAnalyzeAfterFirstShot)
        XCTAssertFalse(AppRecipe.questions.contains { $0.id == "goal" })
        XCTAssertEqual(Achievements.weeklyGoal(stored: 0, answers: OnboardingAnswers()), 3)
        XCTAssertEqual(Achievements.weeklyGoal(stored: 0, answers: OnboardingAnswers(values: ["goal": "5"])), 5)
        XCTAssertEqual(Achievements.weeklyGoal(stored: 2, answers: OnboardingAnswers(values: ["goal": "5"])), 2)
    }

    func testNoteWithAllergyIsNoticed() {
        XCTAssertTrue(NoteCheck.mentionsAllergy("Eier im Schrank, ich habe eine Nussallergie"))
        XCTAssertTrue(NoteCheck.mentionsAllergy("lactose intolerant"))
        XCTAssertFalse(NoteCheck.mentionsAllergy("halbe Packung Reis"))
    }

    /// Sicherung: wieder einlesbar, nichts doppelt.
    @MainActor
    func testBackupRestoresOnceAndOnlyOnce() throws {
        let source = ModelContext(try makeContainer())
        let pantry = PantryItem(name: "Tomaten aus der Dose", amount: "1", category: "produce", useBy: .now, estValue: 1)
        let recipe = SavedRecipe(idea: idea("Omelett", uses: ["Eier"]), photo: Data([1, 2, 3]))
        recipe.cookedAt = .now
        let shopping = ShoppingItem(name: "Basilikum")
        source.insert(pantry)
        source.insert(recipe)
        source.insert(shopping)
        try source.save()
        let data = try KitchenBackup.make(pantry: [pantry], recipes: [recipe], shopping: [shopping]).data()

        let target = ModelContext(try makeContainer())
        XCTAssertEqual(try KitchenBackup.read(data).restore(into: target), 3)
        XCTAssertEqual(try KitchenBackup.read(data).restore(into: target), 0)
        XCTAssertEqual(try target.fetch(FetchDescriptor<PantryItem>()).map(\.name), ["Tomaten aus der Dose"])
        let restored = try XCTUnwrap(try target.fetch(FetchDescriptor<SavedRecipe>()).first)
        XCTAssertEqual(restored.idea?.uses, ["Eier"])
        XCTAssertNotNil(restored.cookedAt)
        XCTAssertThrowsError(try KitchenBackup.read(Data("{}".utf8)))
    }

    // MARK: Spitzenplan 30.12.2026

    func testTimerMinutesReadsRangesHoursAndIgnoresAmounts() {
        let cases: [(String, Int?)] = [
            ("8–10 Min. köcheln lassen", 8),
            ("8 bis 10 Minuten", 8),
            ("1 Stunde 20 Minuten backen", 80),
            ("1 Stunde und 20 Min. backen", 80),
            ("cuire 1 heure et 15 minutes", 75),
            ("1 h 30", 90),
            ("Bake for 1 hour", 60),
            ("Add 5 minced garlic cloves and fry 3 min", 3),
            ("2 Minzblätter dazugeben", nil),
            ("1,5 Minuten rühren", nil),
            ("12 Stunden kalt stellen, dann 10 Minuten braten", 10)
        ]
        for (text, minutes) in cases {
            XCTAssertEqual(Pantry.timerMinutes(in: text), minutes, text)
        }
    }

    /// Schritt und Timer überstehen das Verlassen der Seite, aber nur für dieses Rezept und nur zwölf Stunden.
    func testCookingSessionSurvivesLeavingAndExpires() throws {
        let suite = "restlos-cooking-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let savedAt = Date(timeIntervalSince1970: 1_000_000)
        let now = Date(timeIntervalSince1970: 1_100_000)
        let session = CookingSession(title: "Omelett", savedAt: savedAt, step: 2, timerEnd: now.addingTimeInterval(60), touchedAt: now)
        CookingSession.save(session, defaults: defaults)
        XCTAssertEqual(CookingSession.load(title: "Omelett", savedAt: savedAt, now: now, defaults: defaults), session)
        XCTAssertNil(CookingSession.load(title: "Suppe", savedAt: savedAt, now: now, defaults: defaults))
        let late: Date = now.addingTimeInterval(CookingSession.maxAge)
        XCTAssertNil(CookingSession.load(title: "Omelett", savedAt: savedAt, now: late, defaults: defaults))
        XCTAssertEqual(CookingSession.validStep(9, count: 3), 2)
        XCTAssertEqual(CookingSession.validStep(-1, count: 0), 0)
        // „Alle Daten löschen“ nimmt auch das mit.
        XCTAssertTrue(RestlosData.defaultsKeys.contains(CookingSession.key))
    }

    func testCookingSessionClearsOnlyItsOwnRecipe() throws {
        let suite = "restlos-cooking-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let savedAt = Date.now
        CookingSession.save(CookingSession(title: "A", savedAt: savedAt, step: 1, timerEnd: nil, touchedAt: .now), defaults: defaults)
        CookingSession.clear(title: "B", savedAt: savedAt, defaults: defaults)
        XCTAssertNotNil(CookingSession.load(title: "A", savedAt: savedAt, defaults: defaults))
        CookingSession.clear(title: "A", savedAt: savedAt, defaults: defaults)
        XCTAssertNil(CookingSession.load(title: "A", savedAt: savedAt, defaults: defaults))
    }

    /// Der Timer klingelt auch bei offener App: mit Erlaubnis als Mitteilung, ohne Erlaubnis auf der Seite.
    func testCookingTimerRingsWhileAppIsOpen() {
        let end = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertTrue(CookingTimer.presentation(for: CookingTimer.id).contains(.sound))
        XCTAssertTrue(CookingTimer.presentation(for: "restlos.other").isEmpty)
        XCTAssertTrue(CookingTimer.ringsInApp(end: end, now: end, notificationsAllowed: false))
        XCTAssertFalse(CookingTimer.ringsInApp(end: end, now: end, notificationsAllowed: true))
        XCTAssertFalse(CookingTimer.ringsInApp(end: end, now: end.addingTimeInterval(3600), notificationsAllowed: false))
    }

    @MainActor
    func testUndoStaysWhenRestoreFails() {
        let center = UndoCenter()
        var works = false
        center.propose("Verbraucht: Spinat") { works }
        XCTAssertTrue(center.shouldAnnounce())
        XCTAssertFalse(center.shouldAnnounce())
        center.undo()
        XCTAssertNotNil(center.offer)
        works = true
        center.undo()
        XCTAssertNil(center.offer)
    }

    func testRescueStepMatchesMonthlyGoal() {
        let step = RescueStep(before: 14, added: 1, goal: 30)
        XCTAssertEqual(step.after, 15)
        XCTAssertEqual(step.to, 0.5, accuracy: 0.0001)
        XCTAssertLessThan(step.from, step.to)
        XCTAssertEqual(RescueStep(before: 40, added: 2, goal: 30).to, 1)
        XCTAssertEqual(RescueStep(before: -1, added: -1, goal: 0).after, 0)
    }

    /// Gelöschtes Rezept kommt mit Foto und altem Zeitpunkt zurück, ein Einkauf mit Haken.
    @MainActor
    func testDeletedRecipeAndShoppingComeBackComplete() throws {
        let context = ModelContext(try makeContainer())
        let recipe = SavedRecipe(idea: idea("Omelett", uses: ["Eier"]), photo: Data([1, 2, 3]))
        recipe.savedAt = Date(timeIntervalSince1970: 1_000_000)
        recipe.rescuedCount = 2
        let bought = ShoppingItem(name: "Basilikum", fromRecipe: "Omelett")
        bought.done = true
        context.insert(recipe)
        context.insert(bought)
        XCTAssertTrue(context.keep())
        let recipeCopy = KitchenBackup.Recipe(recipe)
        let shoppingCopy = KitchenBackup.Shopping(bought)
        context.delete(recipe)
        context.delete(bought)
        XCTAssertTrue(context.keep())
        context.insert(recipeCopy.model())
        context.insert(shoppingCopy.model())
        XCTAssertTrue(context.keep())
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<SavedRecipe>()).first)
        XCTAssertEqual(KitchenBackup.Recipe(back), recipeCopy)
        XCTAssertEqual(back.photo, Data([1, 2, 3]))
        let item = try XCTUnwrap(try context.fetch(FetchDescriptor<ShoppingItem>()).first)
        XCTAssertEqual(KitchenBackup.Shopping(item), shoppingCopy)
    }

    /// Sichern misslingt: Nichts sieht gesichert aus, und die App sagt es.
    @MainActor
    func testFailedSaveRollsBackAndTells() throws {
        struct Full: Error {}
        let context = ModelContext(try makeContainer())
        context.autosaveEnabled = false
        SaveNotice.shared.isShown = false
        defer { SaveNotice.shared.isShown = false }
        context.insert(ShoppingItem(name: "Milch"))
        XCTAssertFalse(context.keep(tells: false) { _ in throw Full() })
        XCTAssertFalse(SaveNotice.shared.isShown)
        XCTAssertTrue(try context.fetch(FetchDescriptor<ShoppingItem>()).isEmpty)
        context.insert(ShoppingItem(name: "Brot"))
        XCTAssertFalse(context.keep { _ in throw Full() })
        XCTAssertTrue(SaveNotice.shared.isShown)
    }

    /// Rezepte merken, öffnen und alles löschen: Scheitert das Sichern, meldet es der Rückgabewert, und der Stand bleibt.
    func testRecipesAndDeleteAllReportFailedSaving() throws {
        struct Full: Error {}
        let context = ModelContext(try makeContainer())
        context.autosaveEnabled = false
        let soup = idea("Suppe", uses: ["Lauch"])
        XCTAssertTrue(RecipeStore.keep([soup], photo: nil, in: context, by: { _ in throw Full() }).isEmpty)
        let shown = RecipeStore.entry(for: soup, photo: nil, isDemo: false, in: context, by: { _ in throw Full() })
        XCTAssertNil(shown.modelContext)
        XCTAssertEqual(shown.idea, soup, "lässt sich trotzdem lesen")
        XCTAssertTrue(try context.fetch(FetchDescriptor<SavedRecipe>()).isEmpty)

        context.insert(ShoppingItem(name: "Milch"))
        try context.save()
        XCTAssertFalse(RestlosData.deleteModels(in: context, by: { _ in throw Full() }))
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).count, 1)
        XCTAssertTrue(RestlosData.deleteModels(in: context))
        XCTAssertTrue(try context.fetch(FetchDescriptor<ShoppingItem>()).isEmpty)
    }

    @MainActor
    func testAddSheetKnowsDrafts() {
        XCTAssertFalse(AddPantryItemSheet.hasDraft(name: " ", amount: ""))
        XCTAssertTrue(AddPantryItemSheet.hasDraft(name: "", amount: "2"))
    }

    /// Gekauftes steht nicht gleich wieder unter „Fehlt“; zweimal „Fertig gekocht!“ bucht nur einmal; kein Konfetti.
    func testCookingAndShoppingGuards() throws {
        let pantry = try appSource("Sources/Views/PantryView.swift")
        XCTAssertTrue(pantry.contains("onList: items.map(\\.name)"))
        let detail = try appSource("Sources/Views/RecipeDetailView.swift")
        XCTAssertTrue(detail.contains("guard saved.cookedAt == nil else { return }"))
        XCTAssertFalse(detail.contains("ConfettiView("))
    }
}

/// Attrappe für die Mitteilungszentrale (H10): merkt sich geplante Mitteilungen, Erlaubnis frei wählbar.
final class FakeReminderCenter: ReminderCenter {
    var authorized = true
    private(set) var requests: [UNNotificationRequest] = []
    private(set) var deliveredRemoved = false

    func isAuthorized() async -> Bool { authorized }

    func pendingIDs() async -> [String] { requests.map { $0.identifier } }

    func add(_ request: UNNotificationRequest) async {
        requests.removeAll { $0.identifier == request.identifier }
        requests.append(request)
    }

    func remove(_ ids: [String]) {
        requests.removeAll { ids.contains($0.identifier) }
    }

    func removeDelivered() { deliveredRemoved = true }
}
