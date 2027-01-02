import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355 Stufe 2 (Video des Inhabers 10.12.2026): Mahlzeiten (E13, E14), Suche (F15–F19), eingebaute Gerichte (F18,
/// Werte in `Z2Gp0355bDishValuesTests`), Lebensmittel-Blatt mit der Menge zuerst (G20–G24). Stufe 1, die alte Oberfläche
/// und der Schutzfall bleiben unverändert.
final class Z2Gp0355bMealsSearchTests: XCTestCase {
    private func fresh(_ name: String, stage2: Bool) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func block(_ text: String, from start: String, to end: String) throws -> String {
        let begin = try XCTUnwrap(text.range(of: start), start)
        let rest = text[begin.upperBound...]
        let stop = rest.range(of: end)?.lowerBound ?? rest.endIndex
        return String(rest[..<stop])
    }

    private static let newKeys = [
        "gp355b.dishes.note", "gp355b.dishes.own", "gp355b.dishes.builtIn", "gp355b.dishes.noMatch", "gp355b.dishes.ownRow",
        "gp355b.foods.hint", "gp355b.list.noMatch", "gp355b.more", "gp355b.meals.slotEmpty", "gp355b.meals.add",
        "gp355b.measure.count", "gp355b.measure.less", "gp355b.measure.more", "gp355b.measure.chip",
        "gp355b.amount.placeholder", "gp355b.amount.title", "gp355b.amount.first", "gp355b.amount.basicNote",
        "gp355b.sources.basic.title", "gp355b.sources.basic.body", "gp355b.sources.dishes.title", "gp355b.sources.dishes.body",
    ]

    // MARK: Archiv

    func testNewArchiveItemsAreOffByDefault() throws {
        let d = fresh("gp355b-archive", stage2: true)
        for item in [Z2Archive.Item.mealsFits, .todayIdeas, .searchDescribe, .searchSuggestions, .amountNudge, .amountTools] {
            XCTAssertTrue(item.key.hasPrefix("gp.archive."), item.key)
            XCTAssertFalse(Z2Archive.isOn(item, defaults: d), "ab Werk aus: \(item)")
            XCTAssertTrue(AppDataWipe.removes(item.key), item.key)
            XCTAssertNotEqual(T(item.titleKey), item.titleKey)
            XCTAssertNotEqual(T(item.noteKey), item.noteKey)
        }
        let app = try source("APP.md")
        let section = try block(app, from: "## Archiv (Video 10.12.)", to: "\n## ")
        for key in ["gp.archive.mealsFits", "gp.archive.todayIdeas", "gp.archive.searchDescribe", "gp.archive.searchSuggestions",
                    "gp.archive.amountNudge", "gp.archive.amountTools", "gp.preview.mealsRecent", "gp.preview.mealsVariant"] {
            XCTAssertTrue(section.contains(key), key)
        }
    }

    func testTextsExistInBothLanguages() {
        for key in Self.newKeys {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    // MARK: E13 „Passt noch in deinen Tag“ weg

    func testFitsSectionAndRoomLineOnlyWithArchiveSwitch() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("@AppStorage(Z2Archive.Item.mealsFits.key) private var archiveFits = false"))
        XCTAssertTrue(meals.contains("if archiveFits, let room {\n                    let fitting: [Meal] = Z2MealsTab.fitting(fittingSource, room: room)"))
        XCTAssertTrue(meals.contains("} else if archiveFits {\n                        Label(Z2Units.sentence(\"gp300.meals.room\""))
        // Auch die Abzüge für „Zuletzt gegessen“ und die Tageszeiten zählen die Vorschläge nur mit Schalter.
        XCTAssertEqual(meals.components(separatedBy: "room.map { archiveFits ? Z2MealsTab.fitting(fittingSource, room: $0) : [] } ?? []").count - 1, 2)
        XCTAssertFalse(meals.contains("room.map { Z2MealsTab.fitting("))
        // Heute: Ideen-Karte nur mit Schalter.
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("if archiveTodayIdeas {\n                    NewTodayIdeasCard("))
        XCTAssertTrue(today.contains("@AppStorage(Z2Archive.Item.todayIdeas.key) private var archiveTodayIdeas = false"))
        XCTAssertEqual(today.components(separatedBy: "NewTodayIdeasCard(").count - 1, 1)
    }

    // MARK: E14 Übersicht nach Tageszeit

    func testOverviewShowsAllFourTimesOfDayEvenWhenEmpty() {
        let groups = Z2MealGroups.rows(of: [])
        XCTAssertEqual(groups.map(\.kind), [.breakfast, .lunch, .dinner, .snack])
        XCTAssertTrue(groups.allSatisfy { $0.meals.isEmpty })
    }

    func testEveryTimeOfDayHasItsOwnLogButton() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("ForEach(overviewGroups(lastEaten)) { group in\n                        slotHeader(group.kind)"))
        let header = try block(meals, from: "private func slotHeader(_ kind: TodayTimeGroups.Kind) -> some View {", to: "/// F17:")
        XCTAssertTrue(header.contains("mealAdd = Z2MealGroups.addTarget(for: kind, day: Calendar.app.startOfDay(for: .now),"))
        XCTAssertTrue(header.contains("Text(T(\"gp355b.meals.add\"))"))
        XCTAssertTrue(header.contains(".frame(minHeight: 44)"))
        XCTAssertTrue(header.contains(".buttonStyle(.borderless)"), "eigene Form, damit nicht die ganze Zeile tippt")
        XCTAssertTrue(meals.contains("QuickAddView(day: target.day, slotID: target.slotID, offersDishList: isBold)"))
        // Platz 3 (Reiter nach Tageszeit) bleibt nur als Vorschau-Wahl im Archiv.
        XCTAssertTrue(meals.contains("} else if mealsRank3, !shownRecent.isEmpty {\n                    // GP-0300"))
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: fresh("gp355b-meals", stage2: true)), .standard)
        XCTAssertFalse(Z2PreviewFlags.mealsRecent(defaults: fresh("gp355b-recent", stage2: true)), "„Zuletzt gegessen“ ab Werk aus")
    }

    func testMealsSlotTargetsMatchTheTimeOfDay() {
        let slots = MealSlots.decode("")
        for kind in TodayTimeGroups.Kind.allCases {
            let target = Z2MealGroups.addTarget(for: kind, day: .now, slots: slots)
            XCTAssertEqual(target.slotID, Z2MealGroups.slotID(for: kind, in: slots))
        }
    }

    // MARK: F16 Reiter

    func testSearchTabsInVideoOrder() {
        XCTAssertEqual(Z2SearchTab.allCases, [.all, .foods, .dishes, .saved, .recent])
        XCTAssertEqual(Z2SearchTab.allCases.map { T($0.titleKey) }.count, 5)
        XCTAssertEqual(T(Z2SearchTab.saved.titleKey), T("s2.ns.search.tab.saved"), "„Gemerkt“")
        XCTAssertEqual(Z2SearchTab.recent.titleKey, "ns.search.recent", "„Zuletzt“")
        XCTAssertEqual(Z2SearchTab(.saved), .saved, "Plus-Blatt „Gemerkt“ öffnet „Gemerkt“")
        XCTAssertEqual(Z2SearchTab(.dishes), .dishes)
        // Stufe 1 und alte Oberfläche: weiter die vier bisherigen Reiter.
        XCTAssertEqual(NewSearchTab.allCases, [.all, .dishes, .foods, .saved])
        XCTAssertTrue(Z2SearchTab.isOn(defaults: fresh("gp355b-tabs2", stage2: true)))
        XCTAssertFalse(Z2SearchTab.isOn(defaults: fresh("gp355b-tabs1", stage2: false)))
    }

    func testSearchSheetUsesTabsOnlyInStageTwo() throws {
        let search = try source("Sources/Views/NewSearchSheet.swift")
        XCTAssertTrue(search.contains("if ten {\n                            tenTabs\n                            tenContent\n                        } else if NewSearchLogic.isTyping(query) {"))
        XCTAssertTrue(search.contains("private var ten: Bool { Z2SearchTab.isOn() }"))
        let content = try block(search, from: "private var tenContent: some View {", to: "private var allSavedFavorites")
        for tab in ["case .all:", "case .foods:", "case .dishes:", "case .saved:", "case .recent:"] {
            XCTAssertTrue(content.contains(tab), tab)
        }
    }

    // MARK: F15 „Mit Worten beschreiben“ und „Vorschläge“ weg

    func testDescribeAndSuggestionsOnlyWithArchiveSwitch() throws {
        let search = try source("Sources/Views/NewSearchSheet.swift")
        XCTAssertTrue(search.contains("private var offersDescribe: Bool { !ten || archiveDescribe }"), "Stufe 1 wie bisher")
        XCTAssertTrue(search.contains("if offersDescribe, NewSearchLogic.offersDescribeInResults(current) {\n            describeRow"))
        XCTAssertTrue(search.contains("Spacer()\n                    if offersDescribe {\n                    Button {\n                        searchFocused = false\n                        showDescribe = true"))
        let idle = try block(search, from: "private var tenAllIdle: some View {", to: "private var tenAllTyping: some View {")
        XCTAssertTrue(idle.contains("if archiveDescribe { describeRow }"))
        XCTAssertTrue(idle.contains("if archiveSuggestions { suggestionsCard }"))
        XCTAssertFalse(idle.contains("chipRow"), "Chips ersetzt durch die Reiter")
        // Kein Weg zu describeRow ohne Schalter: genau drei Stellen (alte Leerfläche, Treffer, Archiv).
        XCTAssertEqual(search.components(separatedBy: "describeRow\n").count + search.components(separatedBy: "describeRow }").count - 2, 3)
    }

    // MARK: F17, F19 kurze Listen, nichts doppelt

    func testShortListsShowFourThenMore() {
        let items: [Int] = Array(1...9)
        XCTAssertEqual(Z2ShortList.size, 4)
        XCTAssertEqual(Z2ShortList.shown(items, expanded: false), [1, 2, 3, 4])
        XCTAssertEqual(Z2ShortList.moreCount(total: items.count, expanded: false), 5)
        XCTAssertEqual(Z2ShortList.shown(items, expanded: true), items)
        XCTAssertEqual(Z2ShortList.moreCount(total: items.count, expanded: true), 0)
        XCTAssertEqual(Z2ShortList.moreCount(total: 3, expanded: false), 0, "kurze Liste ohne Knopf")
        XCTAssertEqual(Z2ShortList.shown([1, 2], expanded: false, limit: 0), [])
        XCTAssertEqual(Z2ShortList.shown([1, 2], expanded: false, limit: -1), [])
    }

    func testRecentDoesNotRepeatWhatIsSaved() {
        let recent = ["Porridge", "Rührei", "Pasta ", "Banane"]
        let saved = ["porridge", "Banane"]
        XCTAssertEqual(Z2ShortList.unique(recent, excluding: saved), [1, 2])
    }

    func testOwnFoodsOnlyUnderFoodsAndSavedMealsOnlyUnderSaved() throws {
        let search = try source("Sources/Views/NewSearchSheet.swift")
        let saved = try block(search, from: "private func tenSaved(typing: Bool) -> some View {", to: "private func tenRecent(")
        XCTAssertTrue(saved.contains("Z2SavedCardsView(meals: Z2ShortList.shown(meals, expanded: isOpen), foods: [],"))
        let foods = try block(search, from: "private var tenFoods: some View {", to: "private func tenDishes(")
        XCTAssertTrue(foods.contains("Z2SavedCardsView(meals: [], foods: Z2ShortList.shown(foods, expanded: isOpen),"))
        let idle = try block(search, from: "private var tenAllIdle: some View {", to: "private var tenAllTyping: some View {")
        XCTAssertTrue(idle.contains("Z2ShortList.unique(recentAll.map { $0.name }, excluding: saved.map { $0.name })"))
        XCTAssertTrue(idle.contains("openTab(.saved)"))
        XCTAssertTrue(idle.contains("openTab(.recent)"))
    }

    // MARK: F18 Gerichte in der Suche

    private func dishes() throws -> [BuiltInDish] {
        let data = try Data(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Resources/Dishes.json"))
        return Z2Dishes.decode(data)
    }

    func testDishSearchFindsTheOwnersExamples() throws {
        let all = try dishes()
        XCTAssertFalse(all.isEmpty)
        XCTAssertTrue(Z2Dishes.search("Spaghetti", in: all).contains { $0.id == "bolognese" })
        XCTAssertTrue(Z2Dishes.search("bolognese", in: all).contains { $0.id == "bolognese" })
        XCTAssertTrue(Z2Dishes.search("Pfannkuchen", in: all).contains { $0.id == "pancakes" })
        XCTAssertTrue(Z2Dishes.search("pancakes", in: all).contains { $0.id == "pancakes" }, "auch englisch")
        XCTAssertTrue(Z2Dishes.search("ruehrei brot", in: all).contains { $0.id == "eggtoast" }, "ae/oe/ue, mehrere Wörter")
        XCTAssertEqual(Z2Dishes.search("p", in: all), [], "ab zwei Zeichen")
        XCTAssertEqual(Z2Dishes.search("zzqx", in: all), [])
        // Name beginnt mit der Suche: zuerst.
        let nudeln = Z2Dishes.search("Nudeln", in: all)
        XCTAssertTrue(try XCTUnwrap(nudeln.first).de.hasPrefix("Nudeln"))
    }

    func testDishesAreNeverAWeightLossOffer() throws {
        for dish in try dishes() {
            for word in ["leicht", "abnehm", "diät", "kalorienarm"] {
                XCTAssertFalse(dish.de.lowercased().contains(word), "\(dish.id): \(word)")
            }
            for word in ["light", "lose", "diet", "slim", "lean"] {
                XCTAssertFalse(dish.en.lowercased().contains(word), "\(dish.id): \(word)")
                XCTAssertFalse((dish.keywords ?? "").contains(word), "\(dish.id): \(word)")
            }
        }
        let file = try source("Resources/Dishes.json")
        XCTAssertFalse(file.contains("\"lean\""), "keine Kennzeichnung im Datensatz")
        XCTAssertFalse(LoseRules.released, "Abnehmen bleibt gesperrt")
    }

    func testDishEntryIsLikeAnOwnDish() throws {
        let all = try dishes()
        let dish = try XCTUnwrap(all.first { $0.id == "bolognese" })
        let foods = BasicFoods.decode(try Data(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Resources/BasicFoods.json")))
        let meal = dish.meal(date: Date(timeIntervalSince1970: 0), foods: foods, language: "de")
        XCTAssertEqual(meal.name, dish.de)
        XCTAssertEqual(meal.kcal, dish.kcal.rounded())
        XCTAssertEqual(meal.protein, dish.protein.rounded())
        XCTAssertEqual(meal.carbs, dish.carbs, accuracy: 0.001)
        XCTAssertEqual(meal.items.count, dish.ingredients.count, "eine Portion = das ganze Rezept, Zutaten einzeln")
        XCTAssertEqual(meal.items.reduce(0) { $0 + $1.grams }, dish.grams, accuracy: 0.05)
        XCTAssertEqual(meal.items.reduce(0) { $0 + $1.kcal }, dish.kcal, accuracy: 0.06)
        XCTAssertEqual(meal.source, Meal.Origin.recipe.rawValue)
        XCTAssertEqual(dish.meal(foods: foods, language: "en").name, dish.en)
        XCTAssertFalse(dish.ingredientLine(foods: foods, language: "de").isEmpty)
    }

    func testOwnDishWithTheSameNameIsNotShownTwice() throws {
        let all = try dishes()
        let left = Z2Dishes.withoutOwn(all, ownNames: ["  nudeln bolognese "], language: "de")
        XCTAssertFalse(left.contains { $0.id == "bolognese" })
        XCTAssertEqual(left.count, all.count - 1)
    }

    func testDishNoteOnceUnderTheListNotInRows() throws {
        let search = try source("Sources/Views/NewSearchSheet.swift")
        let row = try block(search, from: "private func builtInRow(_ dish: BuiltInDish) -> some View {", to: "/// F17:")
        XCTAssertFalse(row.contains("noteKey"), "kein Hinweis in jeder Zeile")
        XCTAssertFalse(row.contains("USDA"))
        let tab = try block(search, from: "private func tenDishes(typing: Bool) -> some View {", to: "private func tenSaved(")
        XCTAssertEqual(tab.components(separatedBy: "note(T(Z2Dishes.noteKey))").count - 1, 1)
        // Ein Tipp öffnet dieselbe Portions-Bestätigung wie bei eigenen Gerichten (Menge änderbar).
        XCTAssertTrue(row.contains("portion = PortionDraft(meal: dish.meal(date: Z2EntryDay.draft(day: day, slotID: slotID).date))"))
        // Schutzfall und zahlenarm: keine Zahlen in der Zeile, stattdessen die Zutaten.
        XCTAssertTrue(row.contains("let detail: String = rowsShowNumbers"))
        XCTAssertTrue(row.contains(": dish.ingredientLine()"))
        XCTAssertTrue(search.contains("EntryNumbers.inRows(GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers))"))
        XCTAssertFalse(EntryNumbers.inRows(GateState(protection: true)))
    }

    func testSollNotesTheDishList() throws {
        let soll = try source("SOLL.md")
        XCTAssertTrue(soll.contains("Nachtrag 10.12.2026 (Video des Inhabers „Mein Film 10“, F18)"))
    }

    // MARK: G20–G24 Lebensmittel-Blatt

    func testAmountStartsEmptyAndAddNeedsAnAmount() {
        let rice = FoodProduct(id: "basic-riceraw", name: "Reis", brand: "", kcal100: 365, protein100: 7, carbs100: 80, fat100: 1,
                               servingGrams: nil)
        XCTAssertNil(Z2AmountFirst.startGrams(rice, amountFirst: true), "keine 100 g vorgegeben")
        XCTAssertEqual(Z2AmountFirst.startGrams(rice, amountFirst: false), 100, "Stufe 1 wie bisher")
        XCTAssertFalse(Z2AmountFirst.canAdd(nil))
        XCTAssertFalse(Z2AmountFirst.canAdd(0))
        XCTAssertFalse(Z2AmountFirst.canAdd(.nan))
        XCTAssertTrue(Z2AmountFirst.canAdd(150))
        XCTAssertTrue(Z2AmountFirst.isOn(scanned: false, defaults: fresh("gp355b-amount2", stage2: true)))
        XCTAssertFalse(Z2AmountFirst.isOn(scanned: true, defaults: fresh("gp355b-amount-scan", stage2: true)), "nach Scan wie bisher")
        XCTAssertFalse(Z2AmountFirst.isOn(scanned: false, defaults: fresh("gp355b-amount1", stage2: false)), "Stufe 1 wie bisher")
    }

    func testOnlyDocumentedHouseholdMeasures() {
        let portions: [USDATables.Portion] = [
            .init(id: "egg.large", measure: "1 large", grams: 50, fdcId: 171287),
            .init(id: "milk.tbsp", measure: "1 tbsp", grams: 15, fdcId: 171265),
            .init(id: "milk.cup", measure: "1 cup", grams: 244, fdcId: 171265),
            .init(id: "oil.tbsp", measure: "1 tbsp", grams: 13.5, fdcId: 171413),
        ]
        XCTAssertEqual(Z2Measures.documented(fdcId: 171287, portions: portions), [.init(unit: .piece, grams: 50)])
        XCTAssertEqual(Z2Measures.documented(fdcId: 171265, portions: portions),
                       [.init(unit: .tablespoon, grams: 15), .init(unit: .cup, grams: 244)], "EL, Tasse in der Reihenfolge des Videos")
        XCTAssertEqual(Z2Measures.documented(fdcId: 172187, portions: portions), [], "Rührei: kein belegtes Maß, keine feste Zahl")
        XCTAssertEqual(Z2Measures.documented(fdcId: nil, portions: portions), [])
        XCTAssertEqual(Z2Measures.unit(forPortionID: "water.cup"), .cup)
        XCTAssertNil(Z2Measures.unit(forPortionID: "water.floz"))
        // Strichcode-Produkt: nur die Portion laut Packung.
        let bar = FoodProduct(id: "4008400402222", name: "Riegel", brand: "X", kcal100: 450, protein100: 20, carbs100: 50,
                              fat100: 18, servingGrams: 40)
        XCTAssertEqual(Z2Measures.forProduct(bar, foods: [], portions: portions), [.init(unit: .serving, grams: 40)])
        let loose = FoodProduct(id: "123", name: "Lose", brand: "", kcal100: 100, protein100: 1, carbs100: 1, fat100: 1,
                                servingGrams: nil)
        XCTAssertEqual(Z2Measures.forProduct(loose, foods: [], portions: portions), [])
        // Anzahl in halben Schritten.
        let egg = Z2Measures.Measure(unit: .piece, grams: 50)
        XCTAssertEqual(Z2Measures.grams(count: 2, measure: egg), 100)
        XCTAssertEqual(Z2Measures.grams(count: 0, measure: egg), 25, "mindestens ½")
        XCTAssertEqual(Z2Measures.count(grams: 150, measure: egg), 3)
        XCTAssertNil(Z2Measures.count(grams: nil, measure: egg))
    }

    func testBasicFoodMeasuresComeFromTheRealFiles() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let foods = BasicFoods.decode(try Data(contentsOf: root.appendingPathComponent("Resources/BasicFoods.json")))
        let table = try XCTUnwrap(USDATables.decode(try Data(contentsOf: root.appendingPathComponent("Resources/Ingredients.json"))))
        // GP-0355 USDA: Ei mit den Stück-Maßen aus BasicFoods.json zuerst; das bisherige Maß „Stück 50 g“ aus
        // Ingredients.json steht nicht doppelt da (gleiches Gewicht wie „1 Stück, groß“).
        let egg = try XCTUnwrap(foods.first { $0.id == "egg" })
        let eggMeasures = Z2Measures.forProduct(egg.product(language: "de"), foods: foods, portions: table.portions,
                                                language: "de")
        XCTAssertEqual(eggMeasures.first, Z2Measures.Measure(unit: .piece, grams: 50, title: "1 Stück, groß"))
        XCTAssertEqual(eggMeasures.filter { $0.grams == 50 }.count, 1)
        // Rührei: jetzt mit den USDA-Maßen (EL, Stück, Tasse), Gramm genau aus der Liste.
        let scrambled = try XCTUnwrap(foods.first { $0.id == "eggscrambled" })
        XCTAssertEqual(Z2Measures.forProduct(scrambled.product(language: "de"), foods: foods, portions: table.portions,
                                             language: "de"),
                       [.init(unit: .tablespoon, grams: 13.7, title: "1 EL"),
                        .init(unit: .piece, grams: 61, title: "1 Stück, groß"),
                        .init(unit: .cup, grams: 220, title: "1 Tasse")])
        // Wasser hat in BasicFoods.json kein Maß: das bisher belegte aus Ingredients.json bleibt.
        let water = try XCTUnwrap(foods.first { $0.id == "water" })
        XCTAssertEqual(Z2Measures.forProduct(water.product(language: "de"), foods: foods, portions: table.portions,
                                             language: "de"), [.init(unit: .cup, grams: 237)])
    }

    func testSheetOrderAmountMeasuresThenNutrientsAndNoUsdaSource() throws {
        let sheet = try source("Sources/Views/FoodLookupSection.swift")
        XCTAssertTrue(sheet.contains("if amountFirst {\n                    amountFirstSections\n                } else {"))
        let first = try block(sheet, from: "private var amountFirstSections: some View {", to: "/// Vitamine und Mineralstoffe")
        let field = try XCTUnwrap(first.range(of: "TextField(T(\"gp355b.amount.placeholder\")")).lowerBound
        let measures = try XCTUnwrap(first.range(of: "Z2MeasurePicker(measures: measures")).lowerBound
        let nutrients = try XCTUnwrap(first.range(of: "Z2FoodDetailHeader(")).lowerBound
        XCTAssertLessThan(field, measures, "G22: Maße direkt unter der Gramm-Eingabe")
        XCTAssertLessThan(measures, nutrients, "G23: Nährwerte darunter")
        XCTAssertFalse(first.contains("food.books"))
        XCTAssertFalse(first.contains("p2.basic.source"))
        XCTAssertFalse(first.contains("chip(product.amountText(100), 100)"), "keine 100-g-Vorgabe")
        XCTAssertTrue(first.contains("if archiveNudge {\n                Z2NudgeRow("), "G21: nur über das Archiv")
        XCTAssertTrue(first.contains("if archiveTools {\n            P1AmountTools("))
        XCTAssertTrue(first.contains("if Z2AmountFirst.showsSourceOnSheet(product) {\n            P2ProductInfoSection(product: product)"))
        XCTAssertTrue(sheet.contains("if product.isBasicFood && amountFirst {\n                Text(T(\"gp355b.amount.basicNote\"))"))
        XCTAssertTrue(sheet.contains(".disabled((grams ?? 0) <= 0)"), "Eintragen erst mit Menge")
        let basic = FoodProduct(id: BasicFoods.idPrefix + "egg", name: "Ei", brand: "", kcal100: 143, protein100: 12.6,
                                carbs100: 0.7, fat100: 9.5, servingGrams: 50)
        XCTAssertFalse(Z2AmountFirst.showsSourceOnSheet(basic))
    }

    func testUsdaSourceMovedToProfileSources() throws {
        let about = try source("Sources/Views/AboutViews.swift")
        XCTAssertTrue(about.contains("if Z2Dishes.isOn() {\n                entry(T(\"gp355b.sources.basic.title\")"))
        XCTAssertTrue(about.contains("entry(T(\"gp355b.sources.dishes.title\")"))
        let profile = try source("Sources/Views/NewProfileView.swift")
        XCTAssertTrue(profile.contains("SettingsDestination(page: .sources, anchor: nil)"), "Profil → Rechtliches → Quellen")
        XCTAssertFalse(Z2Dishes.isOn(defaults: fresh("gp355b-src1", stage2: false)), "Stufe 1 unverändert")
    }

    // MARK: Schutz

    func testProtectionUnchanged() {
        XCTAssertFalse(LoseRules.released)
        XCTAssertFalse(EntryNumbers.inRows(GateState(protection: true)))
        XCTAssertFalse(ProtectionGate.showsNumbers(.nutrients, GateState(protection: true)))
    }
}
