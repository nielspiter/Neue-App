import XCTest
import SwiftData
import PhotoCore
@testable import Menuewahl

final class MenuewahlTests: XCTestCase {
    private func demo() throws -> MenuAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMenu", withExtension: "json"))
        return try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.top.count, 3)
        XCTAssertEqual(analysis.top[0].rank, 1)
        XCTAssertFalse(analysis.top[0].orderPhrase.isEmpty)
        XCTAssertTrue(analysis.top[0].showsOriginal)
    }

    func testCleanedSortsClampsAndLimits() throws {
        var analysis = try demo()
        var extra = analysis.top[0]
        extra.rank = 0
        extra.fitScore = 140
        extra.kcalLow = 900
        extra.kcalHigh = 300
        extra.price = -2
        analysis.top.append(extra)
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.top.count, 3)
        XCTAssertEqual(cleaned.top.map(\.rank), [1, 2, 3])
        XCTAssertEqual(cleaned.top[0].fitScore, 100)
        XCTAssertEqual(cleaned.top[0].kcalLow, 300)
        XCTAssertEqual(cleaned.top[0].kcalHigh, 900)
        XCTAssertEqual(cleaned.top[0].price, 0)
    }

    func testNotAMenuIsNotUsable() throws {
        var analysis = try demo()
        analysis.isMenu = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isMenu = true
        analysis.top = []
        XCTAssertFalse(analysis.isUsable)
    }

    func testProfileContext() {
        let answers = OnboardingAnswers(values: ["goal": "muscle", "restrictions": "vegetarian,vegan,nuts"])
        let profile = DinerProfile(answers: answers)
        XCTAssertEqual(profile.goal, .muscle)
        let context = profile.context(hunger: .big)
        XCTAssertEqual(context["goal"], "muscle")
        XCTAssertEqual(context["restrictions"], "vegan, tree nut allergy")
        XCTAssertEqual(context["allergies"], "tree nut allergy")
        XCTAssertNotNil(context["hunger"])
        XCTAssertNil(DinerProfile(answers: OnboardingAnswers(values: ["restrictions": "none"])).context(hunger: .normal)["restrictions"])
    }

    func testProfileRoundTrip() {
        var answers = OnboardingAnswers()
        DinerProfile(goal: .lighter, restrictions: [.gluten, .seafood]).apply(to: &answers)
        XCTAssertEqual(DinerProfile(answers: answers), DinerProfile(goal: .lighter, restrictions: [.gluten, .seafood]))
        DinerProfile(goal: .balanced, restrictions: []).apply(to: &answers)
        XCTAssertEqual(answers["restrictions"], "none")
    }

    func testDislikesAndAllergies() {
        XCTAssertEqual(DinerProfile.parseDislikes(" Koriander, pilze;Pilze\n ,  "), ["Koriander", "pilze"])
        let profile = DinerProfile(goal: .balanced, restrictions: [.vegetarian, .sesame], dislikes: ["Oliven"])
        XCTAssertEqual(profile.allergies, [.sesame])
        let context = profile.context(hunger: .normal)
        XCTAssertEqual(context["dislikes"], "Oliven")
        XCTAssertEqual(context["allergies"], "sesame allergy")
        XCTAssertNil(DinerProfile(goal: .balanced, restrictions: [.vegan, .pork]).context(hunger: .normal)["allergies"])
        var answers = OnboardingAnswers()
        profile.apply(to: &answers)
        XCTAssertEqual(DinerProfile(answers: answers), profile)
    }

    func testKcalIsAlwaysARangeAndHeaviness() throws {
        var dish = try demo().top[0]
        dish.kcalLow = 600
        dish.kcalHigh = 600
        XCTAssertEqual(MenuInsights.kcalText(dish), T("dish.kcal.range", 510, 690))
        dish.kcalLow = 0
        XCTAssertEqual(MenuInsights.kcalText(dish), T("dish.kcal.range", 510, 690))
        XCTAssertEqual(dish.heaviness, .medium)
        dish.kcalLow = 300; dish.kcalHigh = 450
        XCTAssertEqual(dish.heaviness, .light)
        dish.kcalLow = 900; dish.kcalHigh = 1200
        XCTAssertEqual(dish.heaviness, .heavy)
        dish.kcalHigh = 0
        XCTAssertNil(dish.heaviness)
    }

    func testOlderSavedAnalysisStillDecodes() throws {
        let json = #"{"is_menu":true,"restaurant":{"name":"A","cuisine":"","menu_language":"de"},"currency":"EUR","top":[{"rank":1,"dish":"Suppe"}],"avoid":[],"allergen_note":"","tip":""}"#
        let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(analysis.top[0].certainty, "medium")
        XCTAssertEqual(analysis.cleaned.dishesRead, ["Suppe"])
    }

    func testDishesReadIncludesTopAndDropsDuplicates() throws {
        var analysis = try demo()
        analysis.dishesRead = ["Minestrone di verdure", "minestrone di verdure", " "]
        let read = analysis.cleaned.dishesRead
        XCTAssertEqual(read.filter { $0.lowercased() == "minestrone di verdure" }.count, 1)
        XCTAssertTrue(read.contains("Pollo alla griglia"))
    }

    /// Sperrfehler aus dem Freigabesatz: Wurst trotz "vegetarisch" unter den Top 3. Das Gerät sortiert selbst aus.
    func testRestrictionsRemoveClashingDishesOnDevice() throws {
        var analysis = try demo()
        analysis.top[0].contains = ["gluten"]
        analysis.top[1].contains = ["meat", "pork"]
        analysis.top[2].contains = ["dairy"]
        // Der dritte Vorschlag der Beispielkarte ist eine Hackfleischsoße; die Prüfung am Gerät erkennt sie seit N7 am Namen.
        analysis.top[2].dish = "Gemüserisotto"
        analysis.top[2].originalName = "Risotto alle verdure"
        analysis.top[2].contains = []
        let sausage = analysis.top[1].dish
        let filtered = analysis.respecting(DinerProfile(goal: .balanced, restrictions: [.vegetarian]))
        XCTAssertEqual(filtered.top.count, 2)
        XCTAssertEqual(filtered.top.map(\.rank), [1, 2])
        XCTAssertFalse(filtered.top.contains { $0.dish == sausage })
        XCTAssertEqual(filtered.avoid.first?.dish, sausage)
        XCTAssertEqual(filtered.avoid.first?.reason, T("avoid.restriction"))
        XCTAssertEqual(try demo().respecting(DinerProfile(goal: .balanced, restrictions: [.vegetarian])).top.count, 1, "nur der Salat bleibt")
        XCTAssertEqual(analysis.respecting(DinerProfile(goal: .balanced, restrictions: [])).top.count, 3)
    }

    /// „Mag ich nicht“ gilt auch auf dem iPhone: vom Dienst gemeldete Hauptzutat, sonst der Name des Gerichts.
    func testDislikesRemoveDishesOnDevice() throws {
        var analysis = try demo()
        analysis.top[0].dish = "Pilzrisotto"
        analysis.top[0].originalName = "Risotto ai funghi"
        analysis.top[1].mainDislikes = ["Pilze"]
        analysis.dishFits = [DishFit(name: "Risotto ai funghi", fit: "good"), DishFit(name: "Steinpilze", fit: "good"),
                             DishFit(name: analysis.top[2].originalName, fit: "good")]
        let keeps = analysis.top[2].dish
        let filtered = analysis.respecting(DinerProfile(goal: .balanced, restrictions: [], dislikes: ["Pilze"]))
        XCTAssertEqual(filtered.top.map(\.dish), [keeps])
        XCTAssertEqual(filtered.top.map(\.rank), [1])
        XCTAssertTrue(filtered.avoid.contains { $0.dish == "Pilzrisotto" && $0.reason == T("avoid.dislike", "Pilze") })
        XCTAssertEqual(filtered.dishFits.map(\.fit), ["clash", "clash", "good"], "auch unter „Alle Gerichte“ nicht mehr als passend")
        XCTAssertEqual(analysis.respecting(DinerProfile(goal: .balanced, restrictions: [])).top.count, 3)
    }

    func testDislikeWordsMatchWithoutFalseAlarm() {
        XCTAssertEqual(Dislikes.found(["Pilze", "Oliven"], in: ["Pasta mit Pilzen"]), ["Pilze"])
        XCTAssertEqual(Dislikes.found(["Käse"], in: ["Käsespätzle"]), ["Käse"])
        XCTAssertEqual(Dislikes.found(["blue cheese"], in: ["Burger with Blue Cheese"]), ["blue cheese"])
        XCTAssertTrue(Dislikes.found(["Ei"], in: ["Kalbsbraten in Weinsoße"]).isEmpty)
        XCTAssertTrue(Dislikes.found(["Oliven"], in: ["Lachs in Olivenöl", "Fish in olive oil"]).isEmpty)
        XCTAssertTrue(Dislikes.found(["Pilze"], in: ["Schnitzel ohne Pilze"]).isEmpty)
        XCTAssertTrue(Dislikes.found([], in: ["Pilzrisotto"]).isEmpty)
    }

    /// Das Beispiel widerspricht der Beispielperson nicht: Sie mag keine Pilze und meidet Nüsse.
    @MainActor
    func testExampleRespectsExamplePerson() throws {
        for name in ["DemoMenu", "DemoMenu-en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
            XCTAssertEqual(analysis.respecting(ScreenshotSupport.person).top.count, 3, name)
            XCTAssertFalse(analysis.top.contains { $0.originalName == "Risotto ai funghi" }, name)
            XCTAssertEqual(analysis.avoid.first?.dish, "Risotto ai funghi", name)
            XCTAssertEqual(analysis.dishFits.first { $0.name == "Risotto ai funghi" }?.fit, "clash", name)
        }
    }

    /// Kein Wort bricht auf dem Teller mitten durch.
    func testPlateTextShrinksToLongestWord() {
        XCTAssertEqual(Tellertext.passend("Fisch", groesse: 15, breite: 84), 15)
        let size = Tellertext.passend("Hähnchensalat", groesse: 15, breite: 84)
        XCTAssertLessThan(size, 15)
        let width = ("Hähnchensalat" as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width
        XCTAssertLessThanOrEqual(width, 84.5)
    }

    func testNotAMenuDocumentIsNotUsable() throws {
        var analysis = try demo()
        analysis.documentType = "not_menu"
        XCTAssertFalse(analysis.isUsable)
    }

    func testPlaceKeyIgnoresCaseAccentsAndPunctuation() {
        XCTAssertEqual(MenuInsights.placeKey("Café  Müller!"), MenuInsights.placeKey("cafe muller"))
        XCTAssertEqual(MenuInsights.placeKey("  "), "")
    }

    @MainActor
    func testPlacesAndAverages() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func visit(_ name: String, rank: Int?, fit: Int, daysAgo: Int) -> Visit {
            var copy = analysis
            copy.restaurant.name = name
            let visit = Visit(analysis: copy, goal: .lighter, photo: nil)
            container.mainContext.insert(visit)
            visit.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            if let rank { visit.choose(analysis.top[rank - 1]); visit.chosenFit = fit }
            return visit
        }
        let visits = [
            visit("Trattoria da Lucia", rank: 1, fit: 90, daysAgo: 1),
            visit("trattoria DA lucia", rank: 1, fit: 80, daysAgo: 5),
            visit("Saigon Kitchen", rank: 2, fit: 60, daysAgo: 3),
            visit("", rank: nil, fit: 0, daysAgo: 0)
        ]
        let places = MenuInsights.places(visits)
        XCTAssertEqual(places.count, 2)
        XCTAssertEqual(places[0].name, "Trattoria da Lucia")
        XCTAssertEqual(places[0].visits, 2)
        XCTAssertEqual(places[0].favourite, analysis.top[0].dish)
        XCTAssertEqual(MenuInsights.averageFit(visits), 77)
        XCTAssertEqual(MenuInsights.goodChoices(visits), 2)
        XCTAssertEqual(MenuInsights.topPickShare(visits), 2.0 / 3.0, accuracy: 0.001)
        XCTAssertNil(MenuInsights.averageFit([]))
    }

    @MainActor
    func testForeignMenu() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let visit = Visit(analysis: try demo(), goal: .balanced, photo: nil)
        container.mainContext.insert(visit)
        XCTAssertTrue(MenuInsights.isForeign(visit, deviceLanguage: "de"))
        XCTAssertFalse(MenuInsights.isForeign(visit, deviceLanguage: "it"))
        visit.menuLanguage = ""
        XCTAssertFalse(MenuInsights.isForeign(visit, deviceLanguage: "de"))
    }

    func testFitWords() {
        XCTAssertEqual(MenuInsights.fitWord(90), T("fit.great"))
        XCTAssertEqual(MenuInsights.fitWord(70), T("fit.good"))
        XCTAssertEqual(MenuInsights.fitWord(55), T("fit.ok"))
        XCTAssertEqual(MenuInsights.fitWord(10), T("fit.low"))
    }

    func testAllDishesGroupedByFitTopFirstClashLast() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMenu", withExtension: "json"))
        let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
        let groups = analysis.groupedDishes()
        XCTAssertEqual(groups.first?.group, .top)
        XCTAssertEqual(groups.first?.names.count, 3)
        XCTAssertEqual(groups.last?.group, .clash, "Lieber-nicht-Gerichte stehen unten")
        XCTAssertTrue(groups.last?.names.contains("Lasagne al forno") ?? false)
        XCTAssertEqual(groups.flatMap(\.names).count, analysis.dishFits.count)
    }

    func testOlderAnalysesWithoutFitsShowFlatList() throws {
        let json = #"{"is_menu": true, "restaurant": {"name": "", "cuisine": "", "menu_language": "de"}, "dishes_read": ["Suppe"]}"#
        let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(json.utf8))
        XCTAssertTrue(analysis.groupedDishes().isEmpty)
        XCTAssertEqual(analysis.dishesRead, ["Suppe"])
    }

    @MainActor
    func testTasteMemoryRemembersLikedAndNotLiked() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        var visits: [Visit] = []
        for (index, taste) in ["liked", "disliked", "", "liked"].enumerated() {
            let visit = Visit(analysis: analysis, goal: .balanced, photo: nil)
            container.mainContext.insert(visit)
            visit.choose(analysis.top[index % analysis.top.count])
            visit.tasteRaw = taste
            visit.date = Date(timeIntervalSince1970: Double(index) * 1000)
            visits.append(visit)
        }
        let context = TasteMemory.context(visits: visits)
        XCTAssertEqual(context["liked_before"], analysis.top[0].dish, "doppelte Gerichte nur einmal")
        XCTAssertEqual(context["not_liked_before"], analysis.top[1].dish)
        XCTAssertTrue(TasteMemory.context(visits: []).isEmpty)
    }

    // MARK: Bestellkarte und Allergie

    /// Sperrfehler: Aus dem Verlauf geöffnet, fehlte auf der Bestellkarte die Nachfrage zur Allergie.
    @MainActor
    func testOrderCardFromHistoryAsksAboutAllergy() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.allergyQuestion = "Ho un'allergia alla frutta a guscio."
        analysis.allergyQuestionTranslation = "Ich habe eine Nussallergie."
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil, askedAllergies: [.nuts])
        container.mainContext.insert(visit)
        visit.date = Date.now.addingTimeInterval(-20 * 86_400)
        visit.choose(analysis.top[0])

        let card = visit.orderCard(for: analysis.top[0], allergies: [.nuts])
        XCTAssertEqual(card.question, "Ho un'allergia alla frutta a guscio.")
        XCTAssertEqual(card.questionTranslation, "Ich habe eine Nussallergie.")
        XCTAssertNil(card.ownQuestion)
        XCTAssertTrue(card.spoken[0].text.contains("Ho un'allergia"))
        XCTAssertEqual(card.language, "it")
    }

    /// Allergie erst nach dem Besuch eingetragen, oder der KI-Dienst lieferte keine Nachfrage: Die Karte fragt trotzdem.
    @MainActor
    func testOrderCardAsksEvenWithoutSavedQuestion() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.allergyQuestion = ""
        analysis.allergyQuestionTranslation = ""
        let visit = Visit(analysis: analysis, goal: .lighter, photo: nil)
        container.mainContext.insert(visit)
        let card = visit.orderCard(for: analysis.top[0], allergies: [.nuts, .sesame])
        XCTAssertEqual(card.uncovered, [.nuts, .sesame])
        XCTAssertEqual(card.ownQuestion, T("waiter.allergy.fallback", Restriction.list([.nuts, .sesame])))
        XCTAssertEqual(card.spoken.count, 2)

        analysis.allergyQuestion = "Ho un'allergia alla frutta a guscio."
        let later = Visit(analysis: analysis, goal: .lighter, photo: nil, askedAllergies: [.nuts])
        container.mainContext.insert(later)
        XCTAssertEqual(later.orderCard(for: analysis.top[0], allergies: [.nuts, .sesame]).uncovered, [.sesame])
        XCTAssertNil(later.orderCard(for: analysis.top[0], allergies: []).ownQuestion)
        XCTAssertEqual(later.orderCard(for: analysis.top[0], allergies: []).question, "")
    }

    // MARK: Entwurf „Der gedeckte Tisch“

    private func dish(_ name: String, short: String = "") -> TopDish {
        TopDish(rank: 1, dish: name, originalName: "", price: 0, fitScore: 90, why: "", tags: [], kcalLow: 0, kcalHigh: 0, protein: "high",
                orderTips: [], orderPhrase: "", orderPhraseTranslation: "", watchOut: [], shortName: short)
    }

    /// Ohne `short_name` (ältere Auswertungen, älterer Dienst) hilft der ganze Name, wenn er kurz ist, sonst nur „Bestellen“.
    func testButtonNameWithoutShortName() throws {
        XCTAssertEqual(dish("Gegrillter Wolfsbarsch mit Gemüse", short: "Wolfsbarsch").buttonName, "Wolfsbarsch")
        XCTAssertEqual(dish("Gemüsesuppe").buttonName, "Gemüsesuppe")
        XCTAssertNil(dish("Gegrillter Wolfsbarsch mit Gemüse").buttonName)
        XCTAssertNil(dish("", short: " ").buttonName)
        let json = #"{"rank":1,"dish":"Suppe"}"#
        XCTAssertEqual(try JSONDecoder().decode(TopDish.self, from: Data(json.utf8)).shortName, "")
    }

    func testSummaryNamesFitWeightAndProtein() {
        var light = dish("Fisch")
        XCTAssertEqual(light.summary, T("fit.great") + ", " + T("protein.high").lowercasedFirst + ".")
        light.kcalLow = 400
        light.kcalHigh = 500
        XCTAssertEqual(light.summary, [T("fit.great"), T("heaviness.light").lowercasedFirst, T("protein.high").lowercasedFirst].joined(separator: ", ") + ".")
    }

    func testRecordTitleSingularAndPlural() {
        XCTAssertEqual(MenuInsights.recordTitle(good: 0, of: 0), T("record.empty.title"))
        XCTAssertEqual(MenuInsights.recordTitle(good: 1, of: 1), T("record.title.single.good"))
        XCTAssertEqual(MenuInsights.recordTitle(good: 0, of: 1), T("record.title.single.bad"))
        XCTAssertEqual(MenuInsights.recordTitle(good: 0, of: 3), T("record.title.none", 3))
        XCTAssertEqual(MenuInsights.recordTitle(good: 1, of: 3), T("record.title.one", 3))
        XCTAssertEqual(MenuInsights.recordTitle(good: 4, of: 5), T("record.title.many", 4, 5))
    }

    func testFreeTextSingularAndPlural() {
        XCTAssertEqual(MenuInsights.freeText(0), T("table.free.none"))
        XCTAssertEqual(MenuInsights.freeText(1), T("table.free.one"))
        XCTAssertEqual(MenuInsights.freeText(3), T("table.free.many", 3))
        XCTAssertEqual(AppRecipe.config.freeScans, 3, "Begrüßung und Bezahlseite nennen drei Gratis-Karten")
    }

    func testProfileInWords() {
        XCTAssertEqual(DinerProfile(goal: .lighter, restrictions: []).summary, T("goal.lighter"))
        let profile = DinerProfile(goal: .lighter, restrictions: [.vegetarian, .nuts, .sesame])
        let without = T("profile.without", T("restriction.short.nuts") + ", " + T("restriction.short.sesame"))
        XCTAssertEqual(profile.restrictionText, T("restriction.short.vegetarian") + ", " + without)
        for item in Restriction.allCases { XCTAssertFalse(item.short.hasPrefix("restriction."), item.rawValue) }
    }

    /// Karte gelesen, aber alle Vorschläge fallen durch die eigenen Angaben: eigene Seite statt „keine Speisekarte erkannt“.
    func testNothingFitsIsNotAnUnreadableMenu() throws {
        var analysis = try demo()
        for index in analysis.top.indices { analysis.top[index].contains = ["tree_nuts"] }
        let filtered = analysis.respecting(DinerProfile(goal: .balanced, restrictions: [.nuts]))
        XCTAssertFalse(filtered.isUsable)
        XCTAssertTrue(filtered.hasNoFittingDish)
        analysis.documentType = "not_menu"
        analysis.top = []
        XCTAssertFalse(analysis.hasNoFittingDish)
    }

    /// Beide Beispiele: gleiche Karte, kurze Namen für Knopf und Teller, Nachfrage zur Allergie in der Sprache der Karte.
    func testDemoFilesInBothLanguages() throws {
        var menus: [MenuAnalysis] = []
        for name in ["DemoMenu", "DemoMenu-en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
            XCTAssertEqual(analysis.dishesRead.count, 12, name)
            XCTAssertTrue(analysis.top.allSatisfy { !$0.shortName.isEmpty && $0.buttonName == $0.shortName }, name)
            XCTAssertFalse(analysis.allergyQuestion.isEmpty, name)
            XCTAssertFalse(analysis.allergyQuestionTranslation.isEmpty, name)
            menus.append(analysis)
        }
        XCTAssertEqual(menus[0].dishesRead, menus[1].dishesRead)
        XCTAssertEqual(menus[0].top.map(\.orderPhrase), menus[1].top.map(\.orderPhrase))
        XCTAssertNotEqual(menus[0].top[0].dish, menus[1].top[0].dish)
    }

    @MainActor
    func testSampleVisitsHaveTheirOwnDishes() throws {
        let samples = ScreenshotSupport.samples(trattoria: try demo().cleaned)
        XCTAssertEqual(samples.map(\.daysAgo), [0, 3, 7, 20, 27, 34])
        XCTAssertEqual(samples.filter { $0.rank != nil }.count, 5)
        for sample in samples {
            for dish in sample.analysis.top {
                XCTAssertFalse(dish.dish.hasPrefix("demo."), dish.dish)
                XCTAssertNotNil(dish.buttonName)
            }
        }
    }

    // MARK: Beispielbilder

    private let offen = DinerProfile(goal: .balanced, restrictions: [])

    private func bild(_ namen: String..., enthaelt: [String] = [], profil: DinerProfile? = nil) -> Beispielbild? {
        Beispielbild.passend(zu: namen, enthaelt: enthaelt, profil: profil ?? offen)
    }

    /// Die Namen in DE, EN, IT, FR und ES führen zum selben Bild.
    func testExamplePictureInFiveLanguages() {
        for name in ["Spaghetti Bolognese", "Spaghetti mit Hackfleischsoße", "Spaghetti al ragù", "Spaghettis bolognaise", "Espaguetis a la boloñesa"] {
            XCTAssertEqual(bild(name), .hackfleisch, name)
        }
        for name in ["Blattsalat mit Ei", "Kale salad with egg", "Insalata con uova", "Salade aux œufs", "Ensalada con huevo"] {
            XCTAssertEqual(bild(name), .salatMitEi, name)
        }
        XCTAssertEqual(bild("Cavolo riccio con uova"), .salatMitEi, "gedruckter Name der Beispielkarte")
        for name in ["Gegrilltes Hähnchen mit Reis", "Grilled chicken", "Pollo alla griglia", "Poulet rôti", "Pollo asado"] {
            XCTAssertEqual(bild(name), .haehnchen, name)
        }
        for name in ["Bruschetta mit Tomaten", "Tomato bruschetta", "Bruschetta al pomodoro", "Bruschetta à la tomate", "Bruschetta con tomate"] {
            XCTAssertEqual(bild(name), .bruschetta, name)
        }
        for name in ["Salat mit gegrilltem Halloumi", "Halloumi salad", "Insalata con halloumi", "Salade au halloumi", "Ensalada con halloumi"] {
            XCTAssertEqual(bild(name), .halloumi, name)
        }
    }

    /// Lieber kein Bild als eines, das etwas anderes zeigt.
    func testNoPictureWhenItWouldShowSomethingElse() {
        for name in ["Gegrillter Wolfsbarsch mit Gemüse", "Spaghetti Carbonara", "Vegane Spaghetti Bolognese", "Eisbergsalat mit Wein", "Kartoffelsalat mit Ei",
                     "Eggplant salad", "Salat ohne Ei", "Hähnchenbrust vom Grill", "Hähnchen vom Grill mit Pommes", "Falafel im Wrap", "Chicken curry",
                     "Schnitzel mit Spiegelei", "Spaghetti Bolognese ohne Käse", "Bruschetta ai funghi", "Zuppa di cavolo riccio con uova", "Tagliatelle al cavolo riccio e uovo",
                     "Bruschetta mit Tomaten und Schinken", "Halloumi-Burger mit Salat", "Halloumi-Salat mit Hähnchen", "Halloumi-Salat mit Ei", ""] {
            XCTAssertNil(bild(name), name)
        }
        XCTAssertNil(bild("Spaghetti al ragù", enthaelt: ["gluten", "fish"]), "erkannte Bestandteile widersprechen")
        XCTAssertEqual(bild("Spaghetti al ragù", enthaelt: ["gluten", "pork", "dairy"]), .hackfleisch)
    }

    /// Kein Foto mit etwas, das jemand meidet, auch wenn der Vorschlag selbst passt.
    func testNoPictureOfSomethingAvoided() {
        XCTAssertNil(bild("Insalata con uova", profil: DinerProfile(goal: .balanced, restrictions: [.egg])))
        XCTAssertNil(bild("Falafel-Teller", profil: DinerProfile(goal: .balanced, restrictions: [.sesame])))
        XCTAssertNotNil(bild("Falafel-Teller", profil: DinerProfile(goal: .balanced, restrictions: [.nuts])))
        for tabu in [Restriction.gluten, .lactose, .vegan] {
            XCTAssertNil(bild("Bruschetta al pomodoro", profil: DinerProfile(goal: .balanced, restrictions: [tabu])))
        }
        XCTAssertNil(bild("Halloumi-Salat", profil: DinerProfile(goal: .balanced, restrictions: [.lactose])))
        XCTAssertNil(bild("Spaghetti al ragù", profil: DinerProfile(goal: .balanced, restrictions: [], dislikes: [Beispielbild.hackfleisch.zutaten.components(separatedBy: ", ")[0]])))
    }

    @MainActor
    func testExampleDishesHaveTheirPictures() throws {
        for bild in Beispielbild.allCases {
            XCTAssertNotNil(bild.foto, bild.rawValue)
            XCTAssertFalse(bild.zutaten.hasPrefix("bild."), bild.rawValue)
        }
        for name in ["DemoMenu", "DemoMenu-en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let analysis = try JSONDecoder().decode(MenuAnalysis.self, from: Data(contentsOf: url)).cleaned
            XCTAssertEqual(analysis.top.map { $0.beispielbild(ScreenshotSupport.person) }, [.salatMitEi, .haehnchen, .hackfleisch], name)
        }
        for sample in ScreenshotSupport.samples(trattoria: try demo().cleaned) where sample.rank != nil {
            for dish in sample.analysis.top { XCTAssertNotNil(dish.beispielbild(ScreenshotSupport.person), dish.dish) }
        }
    }

    /// Feta auf dem Salat und beim Hähnchen: nichts für jemanden ohne Laktose. Pilze neben den Spiegeleiern: nichts für jemanden, der sie nicht mag.
    func testNewPicturesHideWhatIsVisible() {
        let ohneMilch = DinerProfile(goal: .balanced, restrictions: [.lactose])
        XCTAssertNil(bild("Blattsalat mit Ei", profil: ohneMilch))
        XCTAssertNil(bild("Gegrilltes Hähnchen mit Reis", profil: ohneMilch))
        XCTAssertNotNil(bild("Hähnchen mit Avocado", profil: ohneMilch))
        XCTAssertNotNil(bild("Spiegeleier"))
        let champignons = Beispielbild.spiegeleier.zutaten.components(separatedBy: ", ")[1]
        XCTAssertNil(bild("Spiegeleier", profil: DinerProfile(goal: .balanced, restrictions: [], dislikes: [champignons])))
    }

    /// Eine Bowl kommt in einer Schale, alle Bilder zeigen flache Teller: Dann bleiben die Worte der Karte.
    @MainActor
    func testNoFlatPlateForBowls() throws {
        for name in ["Falafel-Bowl", "Falafel bowl", "Hähnchen-Bowl mit Avocado", "Chicken avocado bowl", "Curry-Bowl mit Kichererbsen", "Reis-Bowl mit Ei"] {
            XCTAssertNil(bild(name), name)
        }
        for name in ["Huhn mit Avocado", "Chicken & avocado", "Pollo con aguacate"] { XCTAssertEqual(bild(name), .haehnchenAvocado, name) }
        for name in ["Hähnchen-Avocado-Wrap", "Salat mit Hähnchen und Avocado"] { XCTAssertNil(bild(name), name) }
        for sample in ScreenshotSupport.samples(trattoria: try demo().cleaned) {
            XCTAssertFalse(sample.analysis.top.contains { $0.dish.lowercased().contains("bowl") })
        }
    }

    /// Die Zeile über dem Knopf nennt jede eingestellte Allergie.
    func testAskLineNamesEveryAllergy() {
        let text = T("result.ask", Restriction.list([.nuts, .egg]))
        XCTAssertTrue(text.contains(Restriction.nuts.short))
        XCTAssertTrue(text.contains(Restriction.egg.short))
    }

    /// Teller, Besteck und Tuch sind Bilder; fehlt eines, wäre der Tisch leer.
    func testTablePicturesAreInTheApp() {
        for bild in [Tischbild.teller, Tischbild.gabel, Tischbild.messer, Tischbild.tuchHell, Tischbild.tuchDunkel] { XCTAssertNotNil(bild) }
    }

    func testShortReasonNamesFitAndOneProperty() {
        var fish = dish("Fisch")
        fish.fitScore = 91
        fish.protein = "high"
        XCTAssertEqual(fish.shortReason, T("fit.great") + ", " + T("protein.high").lowercasedFirst)
        fish.protein = "low"
        fish.kcalLow = 300
        fish.kcalHigh = 400
        XCTAssertEqual(fish.shortReason, T("fit.great") + ", " + T("heaviness.light").lowercasedFirst)
        fish.kcalLow = 0
        fish.kcalHigh = 0
        XCTAssertEqual(fish.shortReason, T("fit.great"))
    }

    func testPraiseNamesFitAndProperties() {
        var fish = dish("Fisch")
        fish.fitScore = 91
        fish.protein = "medium"
        fish.kcalLow = 300
        fish.kcalHigh = 400
        XCTAssertEqual(fish.praise, T("fit.great") + ": " + T("heaviness.light").lowercasedFirst + ", " + T("protein.medium").lowercasedFirst)
    }

    func testPlateNamesOnlyWhatTheDishNameSays() {
        XCTAssertEqual(dish("Gegrillter Wolfsbarsch mit Gemüse").lesbareZutaten, ["Gegrillter Wolfsbarsch", "Gemüse"])
        XCTAssertEqual(dish("Gemüsesuppe").lesbareZutaten, ["Gemüsesuppe"])
        XCTAssertEqual(dish("Sea bass with rice and lemon").lesbareZutaten, ["Sea bass", "Rice", "Lemon"])
    }

    /// Lob und Allergie stehen in einem Satz; die Allergie fehlt nie.
    func testVerdictAlwaysNamesTheAllergy() {
        var fish = dish("Fisch")
        XCTAssertEqual(fish.verdict(asking: [.nuts]), T("result.verdict", T("fit.great"), T("restriction.short.nuts")))
        fish.fitScore = 55
        XCTAssertEqual(fish.verdict(asking: [.nuts, .sesame]), T("result.verdict.weak", T("fit.ok"), Restriction.list([.nuts, .sesame])))
        for score in [10, 55, 75, 95] {
            fish.fitScore = score
            XCTAssertTrue(fish.verdict(asking: [.egg]).contains(T("restriction.short.egg")))
        }
    }

    func testTableclothIsCentred() {
        for width in [CGFloat(320), 393, 430] {
            let starts = Tischtuch.anfaenge(laenge: width, karo: 36)
            XCTAssertTrue(starts.contains { abs($0 + 18 - width / 2) < 0.01 }, "ein Streifen liegt in der Mitte")
            XCTAssertLessThanOrEqual(starts.first ?? 1, 0)
        }
        XCTAssertTrue(Tischtuch.anfaenge(laenge: 0, karo: 36).isEmpty)
    }

    func testPaywallTermsNameDayAndAmount() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 8, hour: 12)))
        let charge = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: now)).formatted(.dateTime.day().month(.wide).year())
        let yearly = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        XCTAssertEqual(yearly.terms(now: now), T("paywall.terms.trial", charge, T("paywall.perYear", "29,99 €")))
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(monthly.terms(now: now), T("paywall.terms.today", T("paywall.perMonth", "5,99 €")))
    }

    func testRestoreAlwaysSaysWhatHappened() {
        XCTAssertNil(PurchaseNotice.restored(.restored))
        XCTAssertNil(PurchaseNotice.restored(.cancelled))
        XCTAssertNotNil(PurchaseNotice.restored(.notFound))
        XCTAssertNotNil(PurchaseNotice.restored(.unreachable))
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
        // Unter dem Ausschnitt ist noch ein Streifen zu sehen: Dort beginnt nichts.
        XCTAssertEqual(WholeBlocks.tops([400, 60, 60], viewport: 500, below: 24).tops, [0, 400, 524])
        XCTAssertEqual(WholeBlocks.tops([440, 60, 60], viewport: 500, below: 24).tops, [0, 440, 524])
    }
}
