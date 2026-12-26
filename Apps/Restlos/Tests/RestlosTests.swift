import XCTest
@testable import Restlos

final class RestlosTests: XCTestCase {
    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let analysis = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isFoodScene)
        XCTAssertEqual(analysis.recipes.count, 3)
        XCTAssertFalse(analysis.recipes[0].steps.isEmpty)
        XCTAssertTrue(analysis.ingredients.contains { $0.useWithinDays <= 2 })
        for recipe in analysis.recipes { XCTAssertEqual(recipe.usesAmounts?.count, recipe.uses.count) }
    }

    func testOldAnswerWithoutShelfLifeStillDecodes() throws {
        let json = #"{"name":"Milch","amount":"1 l"}"#.data(using: .utf8)!
        let item = try JSONDecoder().decode(Ingredient.self, from: json)
        XCTAssertEqual(item.category, "other")
        XCTAssertEqual(item.useWithinDays, 5)
        XCTAssertEqual(item.estValue, 0)
    }

    func testUrgency() {
        XCTAssertEqual(Pantry.urgency(daysLeft: -1), .expired)
        XCTAssertEqual(Pantry.urgency(daysLeft: 0), .today)
        XCTAssertEqual(Pantry.urgency(daysLeft: 2), .soon)
        XCTAssertEqual(Pantry.urgency(daysLeft: 3), .fine)
    }

    func testMatching() {
        XCTAssertTrue(Pantry.matches("Eier", "eier"))
        XCTAssertTrue(Pantry.matches("Reis", "Reis vom Vortag"))
        XCTAssertTrue(Pantry.matches("Möhren", "mohren"))
        XCTAssertFalse(Pantry.matches("Feta", "Zucchini"))
        XCTAssertFalse(Pantry.matches("", "Zucchini"))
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

    func testAllergyCheck() {
        let idea = RecipeIdea(title: "Omelett", minutes: 10, difficulty: "easy", servings: 1, uses: ["Eier", "Feta"],
                              missing: [], steps: ["Eier verquirlen."], kcalPerServing: 300)
        XCTAssertEqual(Set(AllergyCheck.hits(in: idea, allergies: ["eggs", "lactose", "nuts"])), ["eggs", "lactose"])
        let soup = RecipeIdea(title: "Bohnen-Eintopf", minutes: 20, difficulty: "easy", servings: 2, uses: ["Bohnen"],
                              missing: [], steps: ["Kurz einweichen."], kcalPerServing: 300)
        XCTAssertTrue(AllergyCheck.hits(in: soup, allergies: ["eggs"]).isEmpty, "'einweichen' ist kein Ei")
    }

    private func idea(_ title: String, minutes: Int = 20, uses: [String] = [], amounts: [String]? = nil, missing: [String] = [], steps: [String] = []) -> RecipeIdea {
        RecipeIdea(title: title, minutes: minutes, difficulty: "easy", servings: 2, uses: uses, missing: missing, steps: steps, kcalPerServing: 0,
                   usesAmounts: amounts)
    }

    private func item(_ name: String, _ amount: String = "", category: String = "other", days: Int = 0, value: Double = 0) -> PantryItem {
        PantryItem(name: name, amount: amount, category: category,
                   useBy: Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now, estValue: value)
    }

    /// Ohne fällige Zutat gilt wie bisher: alles da zuerst, dann nach Zahl der fehlenden Zutaten.
    func testOrderCompleteRecipesFirst() {
        let list = [idea("A", missing: ["x", "y"]), idea("B"), idea("C", missing: ["x"])]
        XCTAssertEqual(RecipeOrder.sorted(list, []).map(\.title), ["B", "C", "A"])
    }

    func testOrderMostUrgentIngredientFirst() {
        let things = [Faellig(name: "Feta", days: 1), Faellig(name: "Reis vom Vortag", days: 0), Faellig(name: "Eier", days: 14)]
        let list = [idea("Omelett", uses: ["Eier", "Feta"]), idea("Rührei", uses: ["Eier"]), idea("Reispfanne", uses: ["Reis", "Eier"], missing: ["Lauch"])]
        XCTAssertEqual(RecipeOrder.sorted(list, things).map(\.title), ["Reispfanne", "Omelett", "Rührei"])
        XCTAssertEqual(RecipeOrder.rescued(list[0], things).map(\.name), ["Feta"])
    }

    func testRecipeLineNamesWhatIsSavedAndMissing() {
        let things = [Faellig(name: "Feta", days: 1)]
        let full = RecipeOrder.line(idea("A", minutes: 15, uses: ["Feta"], missing: ["Nudeln"]), things)
        XCTAssertTrue(full.contains("15") && full.contains("Feta") && full.contains("Nudeln"))
        XCTAssertEqual(RecipeOrder.line(idea("B", minutes: 15), things), T("recipe.minutes", 15) + ", " + T("recipe.allThere"))
    }

    /// „Ei“ steckt in „Reis“: Nach einem Eiergericht galt der Reis als gegessen.
    func testShortWordsMatchOnlyWholeWords() {
        XCTAssertFalse(Pantry.matches("Ei", "Reis vom Vortag"))
        XCTAssertTrue(Pantry.matches("Ei", "Eier"))
        XCTAssertTrue(Pantry.matches("Ei", "Eier, Größe M"))
        XCTAssertTrue(Pantry.matches("Egg", "Eggs"))
    }

    /// Früher galt der ganze Vorrat als verbraucht, auch wenn das Rezept nur einen Teil brauchte.
    func testLeftoverAfterCooking() {
        XCTAssertEqual(Leftover.after(have: "4", used: "2"), .rest("2"))
        XCTAssertEqual(Leftover.after(have: "3 Stück", used: "1"), .rest("2 Stück"))
        XCTAssertEqual(Leftover.after(have: "1 Schale", used: "1 Schale"), .gone)
        XCTAssertEqual(Leftover.after(have: "2", used: nil), .gone)
        XCTAssertEqual(Leftover.after(have: "1 l", used: "200 ml"), .some)
        XCTAssertEqual(Leftover.after(have: "1", used: "3"), .some)
        XCTAssertEqual(Leftover.after(have: "½ Packung", used: "½ Packung"), .gone)
    }

    func testAmountComesFromAnswerOrSteps() {
        XCTAssertEqual(idea("A", uses: ["Reis", "Eier"], amounts: ["1 Schale", "2"]).amount(ofUse: 1), "2")
        XCTAssertEqual(idea("A", uses: ["Reis", "Eier"], steps: ["2 Eier an den Rand schlagen, 3 Minuten warten."]).amount(ofUse: 1), "2")
        XCTAssertNil(idea("A", uses: ["Reis"], steps: ["Reis braten."]).amount(ofUse: 0))
        // Falsche Länge: lieber nichts als die Menge einer anderen Zutat.
        XCTAssertNil(idea("A", uses: ["Reis", "Eier"], amounts: ["2"]).amount(ofUse: 1))
    }

    func testRecipeDecodesWithAndWithoutAmounts() throws {
        let old = #"{"title":"A","minutes":5,"difficulty":"easy","servings":1,"uses":["Eier"],"missing":[],"steps":[],"kcal_per_serving":1}"#
        XCTAssertNil(try JSONDecoder().decode(RecipeIdea.self, from: Data(old.utf8)).usesAmounts)
        let new = old.replacingOccurrences(of: #""missing""#, with: #""uses_amounts":["2"],"missing""#)
        XCTAssertEqual(try JSONDecoder().decode(RecipeIdea.self, from: Data(new.utf8)).usesAmounts, ["2"])
    }

    func testBalanceCountsOnlyThisWeek() {
        let now = Date.now
        let a = item("A", value: 2); a.usedAt = now
        let b = item("B", value: 3); b.usedAt = now.addingTimeInterval(-8 * 86_400)
        let c = item("C", value: 1); c.discardedAt = now
        let week = Pantry.balanceThisWeek([a, b, c], now: now)
        XCTAssertEqual(week.usedCount, 1)
        XCTAssertEqual(week.usedValue, 2)
        XCTAssertEqual(week.wastedCount, 1)
        XCTAssertEqual(week.usedValue, Pantry.valueUsedThisWeek([a, b, c], now: now))
    }

    /// Nach „zu verbrauchen bis“ darf Fleisch weder der KI als „zuerst verwenden“ noch als Rezept vorgeschlagen werden.
    func testExpiredMeatIsNeverSuggested() {
        let meat = item("Hackfleisch", category: "meat_fish", days: -1)
        let fresh = item("Lachs", category: "meat_fish", days: 0)
        let yogurt = item("Joghurt", category: "dairy", days: -1)
        XCTAssertTrue(meat.isUnsafe())
        XCTAssertFalse(fresh.isUnsafe())
        XCTAssertFalse(yogurt.isUnsafe())
        XCTAssertEqual(Pantry.useFirst([meat, yogurt, fresh, item("Eier", days: 9)]), ["Joghurt", "Lachs"])
    }

    @MainActor
    func testNextRecipeSkipsExpiredMeat() {
        let meat = item("Hackfleisch", category: "meat_fish", days: -1), rice = item("Reis", days: 1)
        let patties = SavedRecipe(idea: idea("Frikadellen", uses: ["Hackfleisch"]), photo: nil)
        let pan = SavedRecipe(idea: idea("Reispfanne", uses: ["Reis"]), photo: nil)
        XCTAssertEqual(RecipeChoice.best([patties, pan], items: [meat, rice])?.title, "Reispfanne")
        XCTAssertNil(RecipeChoice.best([patties], items: [meat, rice]))
    }

    /// Von Hand Eingetragenes bekommt den Fleisch-Hinweis auch ohne Foto.
    func testMeatIsRecognisedByName() {
        XCTAssertEqual(Pantry.category(forName: "Rinderhackfleisch"), "meat_fish")
        XCTAssertEqual(Pantry.category(forName: "Lachs"), "meat_fish")
        XCTAssertEqual(Pantry.category(forName: "Veganes Hackfleisch"), "other")
        XCTAssertEqual(Pantry.category(forName: "Gurke"), "other")
    }

    func testMergeKeepsDateSetByUser() {
        let own = item("Milch", days: 6)
        own.isEstimate = false
        let date = own.useBy
        _ = Pantry.merge([Ingredient(name: "Milch", amount: "1 l", useWithinDays: 2)], into: [own])
        XCTAssertEqual(own.useBy, date)
        XCTAssertEqual(own.amount, "1 l")
    }

    func testEdgeOverhangAndDistance() {
        XCTAssertEqual(Kante.ueberstand(wortBreite: 300, hoechstens: 95), 95)
        XCTAssertEqual(Kante.ueberstand(wortBreite: 80, hoechstens: 95), 36)
        let near = Kante.einzeln(breiteBei92: 180, tage: 1, platz: 264), far = Kante.einzeln(breiteBei92: 100, tage: 5, platz: 264)
        XCTAssertEqual(near.groesse, 92)
        XCTAssertGreaterThan(far.abstand, near.abstand)
        // Lange Wörter bleiben immer ganz auf dem Brett.
        let long = Kante.einzeln(breiteBei92: 700, tage: 14, platz: 264)
        XCTAssertLessThanOrEqual(700 * long.groesse / 92 + long.abstand, 264.5)
    }

    func testGreyShowsShareThrownAway() {
        XCTAssertEqual(Kante.bilanzRot(gegessen: 6, weggeworfen: 0, breite: 393), 0)
        XCTAssertEqual(Kante.bilanzRot(gegessen: 6, weggeworfen: 1, breite: 392), 56, accuracy: 0.01)
        XCTAssertEqual(Kante.bilanzRot(gegessen: 0, weggeworfen: 3, breite: 390), 156, accuracy: 0.01)
        XCTAssertGreaterThan(Kante.bilanzGroesse(platz: 0), Kante.bilanzGroesse(platz: 1))
        XCTAssertGreaterThan(Kante.bilanzGroesse(platz: 1), Kante.bilanzGroesse(platz: 2))
        XCTAssertEqual(Kante.kochRot(offen: 5, alle: 5), 109)
        XCTAssertEqual(Kante.kochRot(offen: 0, alle: 5), 0)
        XCTAssertEqual(Kante.kochRot(offen: 1, alle: 0), 0)
        XCTAssertEqual(Kante.kochRot(offen: 2, alle: 5, breite: 390), 156, accuracy: 0.01)
    }

    func testOnlyDueShelfIsThick() {
        XCTAssertEqual([-1, 0, 1, 2, 3, 14].map { Kante.brettDicke(tage: $0) }, [8, 8, 1, 1, 1, 1])
    }

    func testRecipeIngredientsSortedByDays() {
        let dish = idea("Pfanne", uses: ["Salz", "Zucchini", "Cherrytomaten", "Reis"])
        let sorted = RecipeOrder.usesByDays(dish, [Faellig(name: "Reis vom Vortag", days: 0), Faellig(name: "Cherrytomaten", days: 2),
                                                   Faellig(name: "Zucchini", days: 3)])
        XCTAssertEqual(sorted.map(\.name), ["Reis", "Cherrytomaten", "Zucchini", "Salz"])
        // Der Platz in `uses` bleibt erhalten, damit die Menge zur Zutat passt.
        XCTAssertEqual(sorted.map(\.index), [3, 2, 1, 0])
        XCTAssertEqual(sorted.map(\.days), [0, 2, 3, nil])
    }

    func testNumberStaysWithItsWord() {
        XCTAssertEqual(Kante.gebunden("2 Eier in etwas Öl 4 Minuten braten"), "2\u{00A0}Eier in etwas Öl 4\u{00A0}Minuten braten")
        XCTAssertEqual(Kante.gebunden("Schritt 1, dann weiter"), "Schritt 1, dann weiter")
    }

    /// Ein Beispielbild erscheint nur, wenn es zur Gerichtsart passt, und jede Datei ist in der App.
    func testExamplePhotoOnlyWhenItFits() throws {
        XCTAssertEqual(Beispielbild.datei(idea("Gebratener Reis mit Ei", uses: ["Reis", "Eier"])), "beispiel-reis")
        XCTAssertEqual(Beispielbild.datei(idea("Fried eggs with garlic", uses: ["Eggs", "Garlic"])), "beispiel-eier")
        XCTAssertEqual(Beispielbild.datei(idea("Kichererbsen-Curry", uses: ["Kichererbsen", "Spinat"])), "beispiel-curry")
        XCTAssertEqual(Beispielbild.datei(idea("Gebratener Reis mit Gemüse", uses: ["Reis", "Zucchini", "Möhren", "Mais"])), "beispiel-reis-gemuese")
        XCTAssertEqual(Beispielbild.datei(idea("Vegetable fried rice", uses: ["Rice", "Corn", "Carrots"])), "beispiel-reis-gemuese")
        XCTAssertEqual(Beispielbild.datei(idea(T("demo.cooked2"), uses: T("demo.cooked2.uses").split(separator: "|").map(String.init))), "beispiel-omelett")
        XCTAssertNil(Beispielbild.datei(idea("Omelett mit Feta", uses: ["Eier", "Feta"])))
        XCTAssertNil(Beispielbild.datei(idea("Gebratener Reis", uses: ["Reis", "Lauch"])))
        XCTAssertNil(Beispielbild.datei(idea("Gebratener Reis mit Huhn", uses: ["Reis", "Eier", "Huhn"])))
        XCTAssertNil(Beispielbild.datei(idea("Hähnchen-Curry", uses: ["Hähnchen", "Kichererbsen"])))
        XCTAssertNil(Beispielbild.datei(idea("Spaghetti mit Linsen", uses: ["Spaghetti", "Linsen"])))
        XCTAssertNil(Beispielbild.datei(idea("Vegane Spaghetti Bolognese", uses: ["Spaghetti", "Veganes Hackfleisch"])))
        XCTAssertNil(Beispielbild.datei(idea("Gurkensalat", uses: ["Gurke"])))
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let demo = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        XCTAssertEqual(demo.recipes.compactMap { Beispielbild.datei($0) }, ["beispiel-reis", "beispiel-salat", "beispiel-nudeln"])
        for name in ["reis", "salat", "nudeln", "curry", "eier", "omelett", "reis-gemuese"] {
            XCTAssertNotNil(Bundle.main.url(forResource: "beispiel-" + name, withExtension: "jpg"), name)
        }
    }

    func testRescueSentenceFitsTheFood() {
        XCTAssertEqual(Rettung.satz("Reis vom Vortag"), T("result.saves.der"))
        XCTAssertEqual(Rettung.satz("Cherrytomaten"), T("result.saves.die"))
        XCTAssertEqual(Rettung.satz("Hackfleisch"), T("result.saves.das"))
        // Beugung oder unbekanntes Wort: Satz ohne „dein“.
        XCTAssertEqual(Rettung.satz("Gekochter Reis"), T("result.saves"))
        XCTAssertEqual(Rettung.satz("Tempeh"), T("result.saves"))
        XCTAssertEqual(Rettung.satz(""), T("result.saves"))
    }

    func testStaplesFillLines() {
        XCTAssertEqual(Kante.zeilen(["Salz", "Pfeffer", "Öl"], groesse: 20, platz: 1000), ["Salz, Pfeffer, Öl"])
        XCTAssertEqual(Kante.zeilen(["Salz", "Pfeffer"], groesse: 20, platz: 10), ["Salz", "Pfeffer"])
        XCTAssertTrue(Kante.zeilen([], groesse: 20, platz: 100).isEmpty)
    }

    func testPaywallTermsNamePriceAndDate() {
        let yearly = PlanLine(id: "y", isYearly: true, price: "26,99 €", perMonth: "2,25 €", trialDays: 7)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let charge = Calendar.current.date(byAdding: .day, value: 7, to: now)!
        XCTAssertTrue(yearly.terms(now: now).contains(charge.formatted(.dateTime.day().month(.wide).year())))
        XCTAssertTrue(yearly.terms(now: now).contains("26,99 €"))
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertTrue(monthly.terms(now: now).contains("5,99 €"))
        XCTAssertNotEqual(monthly.terms(now: now), yearly.terms(now: now))
    }

    func testKcalShownAsRange() {
        let idea = RecipeIdea(title: "Pfanne", minutes: 15, difficulty: "easy", servings: 2, uses: [], missing: [], steps: [], kcalPerServing: 523)
        XCTAssertEqual(idea.kcalRange.low, 410)
        XCTAssertEqual(idea.kcalRange.high, 630)
        let none = RecipeIdea(title: "?", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: [], steps: [], kcalPerServing: 0)
        XCTAssertEqual(none.kcalText, T("recipe.kcal.unknown"))
    }

    func testDietCheckCatchesAnimalProducts() {
        let salad = RecipeIdea(title: "Gurkensalat", minutes: 10, difficulty: "easy", servings: 2,
                               uses: ["Gurke", "Joghurt", "Dill"], missing: [], steps: [], kcalPerServing: 120)
        XCTAssertEqual(DietCheck.conflicts(in: salad, diet: "vegan"), ["Joghurt"])
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "vegetarian").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "all").isEmpty)
        let plant = RecipeIdea(title: "Bowl", minutes: 10, difficulty: "easy", servings: 1,
                               uses: ["Haferdrink", "Sojajoghurt", "Petersilie, gehackt", "Gemüsebrühe"], missing: [], steps: [], kcalPerServing: 300)
        XCTAssertTrue(DietCheck.conflicts(in: plant, diet: "vegan").isEmpty)
        let ham = RecipeIdea(title: "Nudeln", minutes: 10, difficulty: "easy", servings: 1,
                             uses: ["Nudeln", "Schinken"], missing: [], steps: [], kcalPerServing: 500)
        XCTAssertEqual(DietCheck.conflicts(in: ham, diet: "vegetarian"), ["Schinken"])
        // Tierprodukt nur in den Schritten wird auch gefunden.
        let soup = RecipeIdea(title: "Suppe", minutes: 20, difficulty: "easy", servings: 2,
                              uses: ["Kartoffeln", "Lauch"], missing: [],
                              steps: ["Gemüse kochen", "Mit einem Schuss Sahne verfeinern"], kcalPerServing: 250)
        XCTAssertFalse(DietCheck.conflicts(in: soup, diet: "vegan").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: soup, diet: "vegetarian").isEmpty)
    }

    func testStaplesParsing() {
        XCTAssertEqual(Staples.parse("Salz, Öl,, salz\nReis "), ["Salz", "Öl", "Reis"])
        XCTAssertTrue(Staples.parse("  ").isEmpty)
    }
}
