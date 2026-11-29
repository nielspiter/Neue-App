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
        XCTAssertTrue(read.contains("Branzino alla griglia"))
    }

    /// Sperrfehler aus dem Freigabesatz: Wurst trotz "vegetarisch" unter den Top 3. Das Gerät sortiert selbst aus.
    func testRestrictionsRemoveClashingDishesOnDevice() throws {
        var analysis = try demo()
        analysis.top[0].contains = ["gluten"]
        analysis.top[1].contains = ["meat", "pork"]
        analysis.top[2].contains = ["dairy"]
        let sausage = analysis.top[1].dish
        let filtered = analysis.respecting(DinerProfile(goal: .balanced, restrictions: [.vegetarian]))
        XCTAssertEqual(filtered.top.count, 2)
        XCTAssertEqual(filtered.top.map(\.rank), [1, 2])
        XCTAssertFalse(filtered.top.contains { $0.dish == sausage })
        XCTAssertEqual(filtered.avoid.first?.dish, sausage)
        XCTAssertEqual(filtered.avoid.first?.reason, T("avoid.restriction"))
        XCTAssertEqual(analysis.respecting(DinerProfile(goal: .balanced, restrictions: [])).top.count, 3)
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

    /// Messlatte Nr. 37, fester Testfall: Ein schwer einschätzbares Gericht erscheint in Verlauf und Bilanz
    /// nicht als sicher (kein Durchschnitt, keine "gute Wahl", eigener Hinweis), ein sicheres zählt normal.
    @MainActor
    func testUncertainPickStaysUncertainInRecord() throws {
        let analysis = try demo()
        XCTAssertEqual(analysis.top[2].certaintyLevel, .low)
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let unsure = Visit(analysis: analysis, goal: .balanced, photo: nil)
        container.mainContext.insert(unsure)
        unsure.choose(analysis.top[2])
        unsure.chosenFit = 95
        XCTAssertEqual(unsure.chosenCertainty, .low)
        XCTAssertNil(MenuInsights.averageFit([unsure]))
        XCTAssertEqual(MenuInsights.goodChoices([unsure]), 0)
        XCTAssertEqual(MenuInsights.uncertainChoices([unsure]), 1)

        let sure = Visit(analysis: analysis, goal: .balanced, photo: nil)
        container.mainContext.insert(sure)
        sure.choose(analysis.top[0])
        sure.chosenFit = 90
        XCTAssertEqual(sure.chosenCertainty, .high)
        XCTAssertEqual(MenuInsights.averageFit([unsure, sure]), 90)
        XCTAssertEqual(MenuInsights.goodChoices([unsure, sure]), 1)
        XCTAssertEqual(MenuInsights.ratedChoices([unsure, sure]).count, 1)

        // Ohne gespeicherte Auswertung gilt die Wahl als unsicher.
        sure.analysisData = nil
        XCTAssertEqual(sure.chosenCertainty, .low)
    }
}
