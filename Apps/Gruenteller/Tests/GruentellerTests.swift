import XCTest
import PhotoCore
@testable import Gruenteller

final class GruentellerTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    /// Mittwoch, 25. November 2026, 12 Uhr
    private var wednesday: Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 12))!
    }

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: wednesday)!
    }

    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlate", withExtension: "json"))
        let analysis = try JSONDecoder().decode(PlateAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.veganStatus, "vegan")
        XCTAssertEqual(analysis.items.count, 5)
        XCTAssertEqual(analysis.swaps.count, 3)
        let sum = analysis.items.reduce(NutrientAmounts.zero) { $0 + $1.amounts }
        XCTAssertEqual(sum.iron, analysis.total.iron, accuracy: 0.1)
        XCTAssertEqual(sum.kcal, analysis.total.kcal, accuracy: 1)
        XCTAssertEqual(analysis.swaps[0].nutrientValue, .calcium)
    }

    func testTargetsForWomanWithB12() {
        let year = Calendar.current.component(.year, from: .now) - 30
        let targets = NutrientTargets.make(from: OnboardingAnswers(values: [
            "sex": "female", "birthYear": String(year), "weight": "60", "activity": "high",
            "supplements": "b12,algae", "b12Rhythm": "weekly"
        ]))
        XCTAssertEqual(targets.daily.protein, 72)
        XCTAssertEqual(targets.daily.iron, 16, "DGE und ÖGE seit 2024")
        XCTAssertEqual(targets.daily.calcium, 1000)
        XCTAssertEqual(targets.daily.b12, 4)
        XCTAssertEqual(targets.supplements, [.b12, .algae])
        XCTAssertTrue(targets.b12Weekly)
        XCTAssertFalse(targets.pregnancyCaution)
    }

    func testTargetsForTeenAndMan() {
        let year = Calendar.current.component(.year, from: .now) - 17
        let teen = NutrientTargets.make(from: OnboardingAnswers(values: ["sex": "male", "birthYear": String(year), "weight": "70"]))
        XCTAssertEqual(teen.daily.calcium, 1200)
        XCTAssertEqual(teen.daily.iron, 11)
        XCTAssertEqual(teen.daily.protein, 70)
        XCTAssertTrue(teen.supplements.isEmpty)
    }

    func testEmptyWeekHasNoLights() {
        let status = WeekStatus.compute(entries: [], supplements: [], targets: .fallback, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(status.loggedDays, 0)
        XCTAssertTrue(status.coverage.allSatisfy { $0.light == .empty })
        XCTAssertTrue(status.gaps.isEmpty)
    }

    func testWeekAveragesLoggedDaysAndIgnoresOtherWeeks() throws {
        var targets = NutrientTargets.fallback
        targets.daily.protein = 60
        let full = NutrientAmounts(protein: 60)
        let half = NutrientAmounts(protein: 30)
        let entries = [
            WeekStatus.Entry(date: day(-2), amounts: full),   // Montag
            WeekStatus.Entry(date: day(-1), amounts: half),   // Dienstag
            WeekStatus.Entry(date: day(-7), amounts: full)    // Vorwoche, zählt nicht
        ]
        let status = WeekStatus.compute(entries: entries, supplements: [], targets: targets, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(status.loggedDays, 2)
        let protein = try XCTUnwrap(status.coverage(for: .protein))
        XCTAssertEqual(protein.ratio, 0.75, accuracy: 0.001)
        XCTAssertEqual(protein.light, .yellow)
        XCTAssertEqual(status.coverage(for: .b12)?.light, .red)
        XCTAssertEqual(status.gaps.count, 6)
    }

    func testDayCapPreventsOneBigDayFromMaskingGaps() {
        var targets = NutrientTargets.fallback
        targets.daily.calcium = 1000
        let entries = [
            WeekStatus.Entry(date: day(-2), amounts: NutrientAmounts(calcium: 3000)),
            WeekStatus.Entry(date: day(-1), amounts: NutrientAmounts(calcium: 0))
        ]
        let status = WeekStatus.compute(entries: entries, supplements: [], targets: targets, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(status.coverage(for: .calcium)?.ratio ?? 0, 0.75, accuracy: 0.001)
    }

    func testSupplementsCoverTheirNutrient() {
        var targets = NutrientTargets.fallback
        targets.b12Weekly = false
        let entries = [
            WeekStatus.Entry(date: day(-1), amounts: NutrientAmounts(protein: 10)),
            WeekStatus.Entry(date: day(0), amounts: NutrientAmounts(protein: 10))
        ]
        let taken = [WeekStatus.SupplementTaken(date: day(0), supplement: .b12)]
        // Dieselbe Tablette als Wochendosis gilt vorwärts: gestern genommen, gestern und heute gedeckt.
        let dose = [WeekStatus.SupplementTaken(date: day(-1), supplement: .b12)]
        let daily = WeekStatus.compute(entries: entries, supplements: taken, targets: targets, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(daily.coverage(for: .b12)?.ratio ?? 0, 0.5, accuracy: 0.001)

        targets.b12Weekly = true
        let weekly = WeekStatus.compute(entries: entries, supplements: dose, targets: targets, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(weekly.coverage(for: .b12)?.light, .green)
        XCTAssertEqual(weekly.coverage(for: .iodine)?.light, .red)
    }

    func testShoppingSuggestionsFollowGapsAndSkipExisting() {
        var targets = NutrientTargets.fallback
        targets.daily = NutrientAmounts(protein: 10, iron: 10, calcium: 10, iodine: 100, b12: 1, omega3: 1)
        let entries = [WeekStatus.Entry(date: day(0), amounts: NutrientAmounts(protein: 10, iron: 10, calcium: 10, iodine: 10, b12: 1, omega3: 0.7))]
        let status = WeekStatus.compute(entries: entries, supplements: [], targets: targets, weekOf: wednesday, calendar: calendar)
        XCTAssertEqual(status.gaps.map(\.nutrient), [.iodine, .omega3])
        XCTAssertEqual(status.greenCount, 4)
        let foods = GapFoods.suggestions(for: status, perGap: 2, skipping: ["iodsalt"])
        XCTAssertEqual(foods.map(\.id), ["iodbread", "iodtablet", "linseedoil", "walnuts"])
    }

    func testEveryNutrientHasFoods() {
        for nutrient in Nutrient.allCases {
            XCTAssertGreaterThanOrEqual(GapFoods.foods(for: nutrient).count, 3, nutrient.rawValue)
        }
    }

    func testLightThresholds() {
        XCTAssertEqual(Light.from(ratio: 0.95), .green)
        XCTAssertEqual(Light.from(ratio: 0.9), .green)
        XCTAssertEqual(Light.from(ratio: 0.7), .yellow)
        XCTAssertEqual(Light.from(ratio: 0.2), .red)
    }

    func testExtrasAddUpLocally() {
        let total = PlateExtra.total([.iodisedSalt, .fortifiedDrink])
        XCTAssertEqual(total.iodine, 30)
        XCTAssertEqual(total.calcium, 240)
        XCTAssertEqual(total.b12, 0.8, accuracy: 0.001)
        XCTAssertEqual(PlateExtra.total([]), .zero)
    }

    func testRemovingAnItemRecalculates() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlate", withExtension: "json"))
        let analysis = try JSONDecoder().decode(PlateAnalysis.self, from: Data(contentsOf: url))
        XCTAssertEqual(PlateMath.total(analysis: analysis, removing: []), analysis.total)
        let lentils = analysis.items[0]
        let without = PlateMath.total(analysis: analysis, removing: [lentils.id])
        XCTAssertEqual(without.iron, analysis.total.iron - lentils.amounts.iron, accuracy: 0.1)
        XCTAssertEqual(without.protein, analysis.total.protein - lentils.amounts.protein, accuracy: 0.1)
    }

    /// Eine nicht erkannte Zutat aus der Tabelle: Die Stufen steigen sofort, unabhängig vom Mengen-Regler, und sie zählt als Pflanze.
    func testAddingAMissedIngredientRecalculates() throws {
        let lentils = try XCTUnwrap(QuickFoods.food("lentils"))
        let rice = PlateItem(name: "Reis", grams: 180, amounts: NutrientAmounts(kcal: 230, protein: 3, iron: 0.3))
        let analysis = PlateAnalysis(isFood: true, mealName: "Reis", veganStatus: "vegan", veganFlags: [], items: [rice], total: rice.amounts,
                                     confidence: "high", swaps: [], absorptionTip: "", note: "")
        func counted(_ added: [AddedFood], portion: Double = 1) -> NutrientAmounts {
            PlateMath.counted(analysis: analysis, removing: [], portion: portion, extras: [], b12Confirmed: false, added: added)
        }
        XCTAssertEqual(counted([]), rice.amounts)
        let one = counted([AddedFood(food: lentils)])
        XCTAssertEqual(one.iron, 0.3 + lentils.amounts.iron, accuracy: 0.001)
        XCTAssertEqual(one.protein, 3 + lentils.amounts.protein, accuracy: 0.001)
        XCTAssertEqual(counted([AddedFood(food: lentils, portions: 0.5)], portion: 2).iron, 0.6 + lentils.amounts.iron / 2, accuracy: 0.001)

        let added = [AddedFood(food: lentils)]
        let before = NutrientInsight.make(total: counted([]), items: [rice], portion: 1, extras: [], confidence: "high", targets: .fallback)
        let after = NutrientInsight.make(total: one, items: [rice], portion: 1, extras: [], confidence: "high", targets: .fallback, added: added)
        XCTAssertEqual(before.first { $0.nutrient == .iron }?.level, .little)
        XCTAssertEqual(after.first { $0.nutrient == .iron }?.level, .much)
        XCTAssertEqual(after.first { $0.nutrient == .iron }?.sources, [lentils.title])
        XCTAssertEqual(PlantVariety.count(names: [[rice.name] + AddedFood.plants(added)]), 2)
        // Das Feld zeigt die ergänzte Zutat, nicht das Foto, auf dem sie nicht erkannt wurde.
        XCTAssertEqual(PlateFill.plate(UUID(), insights: after, extras: AddedFood.total(added))[.iron]?.source, .own)
    }

    /// Jodsalz, angereicherter Drink und Leinöl gibt es schon als Haken: nie doppelt. Algen machen Jod unklar.
    func testAddedIngredientsNeverCountTwice() throws {
        XCTAssertEqual(PlateExtra.same(as: "iodsalt"), .iodisedSalt)
        XCTAssertEqual(PlateExtra.same(as: "calciumdrink"), .fortifiedDrink)
        XCTAssertEqual(PlateExtra.same(as: "linseedoil"), .linseedOil)
        let lentils = try XCTUnwrap(QuickFoods.food("lentils"))
        let ids = AddedFood.offers("", added: [AddedFood(food: lentils)], extras: [.iodisedSalt]).map(\.id)
        XCTAssertFalse(ids.contains("lentils"))
        XCTAssertFalse(ids.contains("iodsalt"))
        XCTAssertTrue(ids.contains("linseedoil"))
        XCTAssertEqual(AddedFood.offers("Linsen", added: [], extras: [], language: "de").map(\.id), ["lentils"])
        let analysis = PlateAnalysis(isFood: true, mealName: "Reis", veganStatus: "vegan", veganFlags: [], items: [], total: .zero,
                                     confidence: "high", swaps: [], absorptionTip: "", note: "")
        let seaweed = try XCTUnwrap(QuickFoods.food("seaweed"))
        XCTAssertFalse(PlateMath.hasSeaweed(analysis))
        XCTAssertTrue(PlateMath.hasSeaweed(analysis, added: [AddedFood(food: seaweed)]))
        XCTAssertTrue(AddedFood.plants([AddedFood(food: seaweed)]).isEmpty)
    }

    /// „Zahlen zeigen“ nennt dieselbe Menge, aus der die Stufe folgt, auch bei ergänzten Zutaten.
    func testNumbersIncludeAddedIngredients() throws {
        let yeast = AddedFood(food: try XCTUnwrap(QuickFoods.food("yeastflakes")))
        let yogurt = AddedFood(food: try XCTUnwrap(QuickFoods.food("soyyogurt")), portions: 2)
        let analysis = PlateAnalysis(isFood: true, mealName: "Reis", veganStatus: "vegan", veganFlags: [], items: [], total: .zero,
                                     confidence: "high", swaps: [], absorptionTip: "", note: "")
        func own(_ nutrient: Nutrient, extras: Set<PlateExtra>, added: [AddedFood], confirmed: Bool = false) throws -> (own: Double, counted: Double) {
            let total = PlateMath.counted(analysis: analysis, removing: [], portion: 1, extras: extras, b12Confirmed: confirmed, added: added)
            let insights = NutrientInsight.make(total: total, items: [], portion: 1, extras: extras, confidence: "high", targets: .fallback,
                                                b12Confirmed: confirmed, added: added)
            let insight = try XCTUnwrap(insights.first { $0.nutrient == nutrient })
            return (PlateMath.ownAmount(insight, extras: extras, b12Confirmed: confirmed, added: added), insight.amount)
        }
        let b12 = try own(.b12, extras: [], added: [yeast])
        XCTAssertEqual(b12.own, 1.5, accuracy: 0.001)
        XCTAssertEqual(b12.own, b12.counted, accuracy: 0.001)
        let calcium = try own(.calcium, extras: [.fortifiedDrink], added: [yogurt])
        XCTAssertEqual(calcium.own, 600, accuracy: 0.001)
        XCTAssertEqual(calcium.own, calcium.counted, accuracy: 0.001)
        let confirmed = try own(.b12, extras: [.fortifiedDrink], added: [yeast], confirmed: true)
        XCTAssertEqual(confirmed.own, confirmed.counted, accuracy: 0.001)
        XCTAssertEqual(try own(.omega3, extras: [], added: []).own, 0)
    }

    /// Update mitten im Fragebogen: keine Frage fällt aus.
    func testUpdateDoesNotSkipAQuestion() {
        let woman = ["sex", "birthYear", "weight", "pregnant", "supplements", "b12Rhythm", "habits"]
        let man = ["sex", "birthYear", "weight", "supplements", "habits"]
        func resumed(_ index: Int, _ ids: [String], _ mark: String? = nil) -> String { ids[PlateAnswers.resume(at: index, mark: mark, in: ids)] }
        // Alte Nummern, ohne Merkzeichen.
        XCTAssertEqual((0...8).map { resumed($0, woman) },
                       ["sex", "birthYear", "weight", "pregnant", "supplements", "supplements", "b12Rhythm", "habits", "habits"])
        XCTAssertEqual((0...6).map { resumed($0, man) }, ["sex", "birthYear", "weight", "supplements", "supplements", "habits", "habits"])
        // Neue Nummern mit Merkzeichen.
        for (index, id) in woman.enumerated() { XCTAssertEqual(resumed(index, woman, PlateAnswers.mark(index, id: id)), id) }
        // Merkzeichen von früher, Fragebogen beginnt neu.
        XCTAssertEqual(resumed(0, woman, "6|habits"), "sex")
        XCTAssertEqual(PlateAnswers.resume(at: 3, mark: nil, in: []), 0)
    }

    /// Jede Frage ändert das Ergebnis; die letzte trägt den Preishinweis und braucht deshalb eine Fußleiste (keine Einzelauswahl).
    func testQuestionnaireOnlyAsksWhatChangesTheResult() throws {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["sex", "birthYear", "weight", "pregnant", "supplements", "b12Rhythm", "habits"])
        for question in AppRecipe.questions {
            if case .info = question.kind { XCTFail("Seite ohne Frage: \(question.id)") }
        }
        let last = try XCTUnwrap(AppRecipe.questions.last)
        guard case .multiChoice = last.kind else { return XCTFail("Ohne Fußleiste fehlt der Preis") }
    }

    /// Ziele aus früheren Fassungen (mit der gestrichenen Angabe „seit wann vegan“) laden weiter.
    func testOldTargetsWithDroppedFieldStillLoad() throws {
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(NutrientTargets.fallback)) as? [String: Any])
        object["newToVegan"] = true
        let loaded = try JSONDecoder().decode(NutrientTargets.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(loaded.daily, NutrientTargets.fallback.daily)
        XCTAssertEqual(loaded.revision, NutrientTargets.currentRevision)
    }

    func testInsightsAreHonestAboutIodineAndMixedDishes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlate", withExtension: "json"))
        let analysis = try JSONDecoder().decode(PlateAnalysis.self, from: Data(contentsOf: url))
        let targets = NutrientTargets.fallback
        let plain = NutrientInsight.make(total: analysis.total, items: analysis.items, portion: 1, extras: [],
                                         confidence: "high", targets: targets)
        let iodine = try XCTUnwrap(plain.first { $0.nutrient == .iodine })
        XCTAssertEqual(iodine.certainty, .low, "Jod ist aus einem Foto nie sicher")
        let protein = try XCTUnwrap(plain.first { $0.nutrient == .protein })
        XCTAssertEqual(protein.certainty, .medium, "Fünf Zutaten: gemischtes Gericht, eine Stufe unsicherer")
        XCTAssertEqual(protein.sources.first, "Falafel")
        XCTAssertFalse(protein.rangeText.contains(","), "Spanne ohne Nachkommastellen")
        XCTAssertLessThan(protein.low, protein.amount)
        XCTAssertGreaterThan(protein.high, protein.amount)

        let salted = NutrientInsight.make(total: analysis.total + PlateExtra.total([.iodisedSalt]), items: analysis.items,
                                          portion: 1, extras: [.iodisedSalt], confidence: "high", targets: targets)
        let iodineSalted = try XCTUnwrap(salted.first { $0.nutrient == .iodine })
        XCTAssertEqual(iodineSalted.certainty, .medium)
        XCTAssertGreaterThanOrEqual(iodineSalted.low, 30)
        XCTAssertEqual(iodineSalted.sources.first, PlateExtra.iodisedSalt.title)
    }

    func testHabitsPreselectSaltAndSkipOwnedFoods() {
        let targets = NutrientTargets.make(from: OnboardingAnswers(values: ["habits": "iodsalt,drink"]))
        XCTAssertEqual(targets.defaultExtras, [.iodisedSalt])
        XCTAssertTrue(targets.ownedFoods.isSuperset(of: ["iodsalt", "calciumdrink", "b12drink"]))
        XCTAssertTrue(NutrientTargets.make(from: OnboardingAnswers(values: ["habits": "none"])).defaultExtras.isEmpty)
    }

    func testSentenceFindsFoodsFromTheTable() {
        let ids = QuickFoods.match("Haferbrei mit Hafermilch, Leinöl und Süßkartoffel").map(\.id)
        // "Hafermilch" ist ein Haferdrink ohne Zusätze und zählt nicht wie Sojadrink; die Haferflocken kommen aus "Haferbrei".
        // Leinöl nicht auch als Leinsamen, Süßkartoffel nicht auch als Kartoffel.
        XCTAssertEqual(ids, ["oats", "oatdrink", "linseedoil", "sweetpotato"])
        XCTAssertTrue(QuickFoods.match("Nur ein Glas Wasser").isEmpty)
        XCTAssertEqual(QuickFoods.match("lentil curry with rice").map(\.id), ["lentils", "rice"])
    }

    func testQuickTotalsScaleWithPortions() throws {
        let oats = try XCTUnwrap(QuickFoods.food("oats"))
        let total = QuickFoods.total([(oats, 2)])
        XCTAssertEqual(total.iron, oats.amounts.iron * 2, accuracy: 0.001)
        XCTAssertEqual(total.b12, 0)
        XCTAssertFalse(QuickFoods.search("lein").isEmpty)
    }

    func testMissingMealAndPlantVariety() {
        let day = calendar.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 8))!
        let lunch = calendar.date(byAdding: .hour, value: 5, to: day)!
        XCTAssertEqual(Meal.firstMissing(in: [day], calendar: calendar), .lunch)
        XCTAssertEqual(Meal.firstMissing(in: [day, lunch], calendar: calendar), .dinner)
        XCTAssertEqual(Meal.firstMissing(in: [], calendar: calendar), .breakfast)
        XCTAssertEqual(PlantVariety.count(names: [["Linsen", "Reis"], ["linsen ", "Spinat"], []]), 3)
    }

    /// Messlatte Nr. 37: Ein unsicherer Teller bleibt in Woche, Text-Export und CSV als unsicher erkennbar,
    /// und alle Ansichten zählen dieselbe Grundmenge.
    func testUncertainPlateStaysUncertainEverywhere() {
        let day = calendar.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 12))!
        let amounts = NutrientAmounts(kcal: 500, protein: 20, iron: 5, calcium: 200, iodine: 5, b12: 0, omega3: 0.3)
        let entries = [
            WeekStatus.Entry(date: day, amounts: amounts, uncertain: true),
            WeekStatus.Entry(date: day.addingTimeInterval(3600 * 6), amounts: amounts, uncertain: false)
        ]
        let week = WeekStatus.compute(entries: entries, supplements: [], targets: .fallback, weekOf: day, calendar: calendar)
        XCTAssertEqual(week.plateCount, 2)
        XCTAssertEqual(week.uncertainCount, 1)

        let row = HistoryExport.Row(date: day, name: "Eintopf", source: "photo", amounts: amounts,
                                    confidence: "low", veganStatus: "unsure", plants: [])
        XCTAssertTrue(HistoryExport.textLine(row).contains(Certainty.low.label))
        XCTAssertTrue(HistoryExport.textLine(row).contains(T("vegan.unsure")))
        let csv = HistoryExport.csv([row], targets: .fallback)
        XCTAssertEqual(csv.split(separator: "\n").count, 2)
        XCTAssertTrue(csv.contains(Certainty.low.label))
        XCTAssertFalse(csv.contains(T("vegan.ok")))
        // Keine Milligramm-Zahl für Jod, B12, Calcium oder Omega-3 im Export.
        XCTAssertFalse(csv.contains("200"))
    }

    /// Messlatte Nr. 38: Aus einem Foto geschätzte Mengen erscheinen nirgends als genaue Zahl, nur als Spanne mit
    /// „etwa“ und Herkunft. Aus der Tabelle gerechnete Mengen dürfen als Zahl stehen.
    func testNoFakePrecisionForPhotoEstimates() {
        let day = calendar.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 12))!
        let amounts = NutrientAmounts(kcal: 500, protein: 23, iron: 4.6, calcium: 200, iodine: 5, b12: 0, omega3: 0.3)
        let photo = HistoryExport.Row(date: day, name: "Curry", source: "photo", amounts: amounts,
                                      confidence: "high", veganStatus: "vegan", plants: [])
        let table = HistoryExport.Row(date: day, name: "Haferbrei", source: "table", amounts: amounts,
                                      confidence: "medium", veganStatus: "vegan", plants: [])

        // Anzeige: Foto als Spanne mit „etwa“, Tabelle als Zahl.
        let shownPhoto = Nutrient.protein.shown(23, source: "photo", confidence: "high")
        XCTAssertTrue(shownPhoto.contains("–"), shownPhoto)
        XCTAssertTrue(shownPhoto.contains(T("amount.span", "", "").trimmingCharacters(in: .whitespaces)), shownPhoto)
        XCTAssertFalse(shownPhoto.contains("23"), "kein genauer Foto-Wert: \(shownPhoto)")
        XCTAssertTrue(Nutrient.protein.shown(23, source: "table", confidence: "medium").contains("23"))
        // Unsicher ist breiter als sicher.
        XCTAssertEqual(Nutrient.protein.span(20, certainty: .high), T("amount.span", "16–24", "g"))
        XCTAssertEqual(Nutrient.protein.span(20, certainty: .low), T("amount.span", "10–30", "g"))

        // Text-Export nennt die Herkunft und keine genaue Foto-Zahl.
        let photoLine = HistoryExport.textLine(photo)
        XCTAssertTrue(photoLine.contains(T("export.source.photo")))
        XCTAssertFalse(photoLine.contains("23 g"))
        XCTAssertTrue(HistoryExport.textLine(table).contains(T("export.source.table")))

        // CSV: Foto-Teller mit Unter- und Obergrenze, Tabellen-Teller mit gleichem Wert in beiden Spalten.
        let lines = HistoryExport.csv([photo, table], targets: .fallback, locale: Locale(identifier: "en_US")).split(separator: "\n").map(String.init)
        XCTAssertTrue(lines[0].contains("protein_g_from,protein_g_to,iron_mg_from,iron_mg_to"))
        XCTAssertTrue(lines[1].contains(",18,28,3,6,"), lines[1])
        XCTAssertTrue(lines[2].contains(",23,23,4.6,4.6,"), lines[2])
    }

    /// Die Tabelle öffnet sich in Excel mit richtigen Umlauten, und kein Name wird dort zur Formel.
    func testTableIsSafeForExcel() {
        func table(_ name: String) -> String {
            HistoryExport.csv([HistoryExport.Row(date: wednesday, name: name, source: "table", amounts: .zero, confidence: "medium",
                                                 veganStatus: "own", plants: [])], targets: .fallback, locale: Locale(identifier: "en_US"))
        }
        XCTAssertTrue(table("Grünkohl").hasPrefix("\u{FEFF}date,"))
        XCTAssertTrue(table("Grünkohl").contains(",\"Grünkohl\","))
        for start in ["=", "+", "-", "@"] { XCTAssertTrue(table(start + "Bowl").contains(",\"'\(start)Bowl\","), start) }
    }

    /// Deutsches Excel trennt Spalten am Semikolon und liest 4,6 als Zahl; mit Komma stand alles in einer Spalte.
    func testTableOpensInColumnsInEveryRegion() {
        let row = HistoryExport.Row(date: wednesday, name: "Reis; \"scharf\", mild", source: "table", amounts: NutrientAmounts(protein: 23, iron: 4.6),
                                    confidence: "medium", veganStatus: "own", plants: [])
        let german = HistoryExport.csv([row], targets: .fallback, locale: Locale(identifier: "de_DE"))
        XCTAssertTrue(german.hasPrefix("\u{FEFF}date;meal;source;"), german)
        XCTAssertTrue(german.contains(";\"Reis; \"\"scharf\"\", mild\";table;"), german)
        XCTAssertTrue(german.contains(";23;23;4,6;4,6;"), german)
        let american = HistoryExport.csv([row], targets: .fallback, locale: Locale(identifier: "en_US"))
        XCTAssertTrue(american.hasPrefix("\u{FEFF}date,meal,source,"), american)
        XCTAssertTrue(american.contains(",\"Reis; \"\"scharf\"\", mild\",table,"), american)
        XCTAssertTrue(american.contains(",23,23,4.6,4.6,"), american)
    }

    // MARK: Der laufende Tag zählt ab zwei Mahlzeiten

    private func meal(_ offset: Int, hour: Int, protein: Double) -> WeekStatus.Entry {
        let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day(offset))!
        return WeekStatus.Entry(date: date, amounts: NutrientAmounts(protein: protein))
    }

    private func proteinWeek(_ entries: [WeekStatus.Entry], taken: [WeekStatus.SupplementTaken] = [], weekly: Bool = false) -> WeekStatus {
        var targets = NutrientTargets.fallback
        targets.daily.protein = 60
        targets.b12Weekly = weekly
        return WeekStatus.compute(entries: entries, supplements: taken, targets: targets, weekOf: wednesday, calendar: calendar, now: wednesday)
    }

    func testTodayCountsOnlyFromTheSecondMeal() {
        let before = [meal(-2, hour: 12, protein: 60), meal(-1, hour: 12, protein: 60)]
        let one = proteinWeek(before + [meal(0, hour: 8, protein: 10)])
        XCTAssertEqual(one.loggedDays, 2)
        XCTAssertTrue(one.todayPending)
        XCTAssertEqual(one.plateCount, 2, "der noch nicht gezählte Teller fehlt auch in der Grundmenge")
        XCTAssertEqual(one.coverage(for: .protein)?.ratio ?? 0, 1, accuracy: 0.001)

        let two = proteinWeek(before + [meal(0, hour: 8, protein: 10), meal(0, hour: 12, protein: 20)])
        XCTAssertEqual(two.loggedDays, 3)
        XCTAssertFalse(two.todayPending)
        XCTAssertEqual(two.coverage(for: .protein)?.ratio ?? 0, 2.5 / 3, accuracy: 0.001)
    }

    func testFirstMealOfAnEmptyWeekShowsAtOnce() {
        let week = proteinWeek([meal(0, hour: 8, protein: 30)])
        XCTAssertEqual(week.loggedDays, 1)
        XCTAssertFalse(week.todayPending)
        XCTAssertEqual(week.coverage(for: .protein)?.ratio ?? 0, 0.5, accuracy: 0.001)
    }

    func testPastDaysWithOneMealStillCount() {
        XCTAssertEqual(proteinWeek([meal(-2, hour: 12, protein: 60), meal(-1, hour: 12, protein: 0)]).loggedDays, 2)
    }

    func testWeeklyDoseFromAPendingDayStillCoversTheWeek() {
        // Montag genommen, Dienstag gegessen, heute erst eine Mahlzeit.
        let taken = [WeekStatus.SupplementTaken(date: day(-2), supplement: .b12)]
        let week = proteinWeek([meal(-1, hour: 12, protein: 60), meal(0, hour: 8, protein: 10)], taken: taken, weekly: true)
        XCTAssertEqual(week.loggedDays, 1)
        XCTAssertEqual(week.coverage(for: .b12)?.light, .green)
        // Eine Dosis von heute deckt gestern nicht rückwirkend.
        let late = proteinWeek([meal(-1, hour: 12, protein: 60)], taken: [WeekStatus.SupplementTaken(date: wednesday, supplement: .b12)], weekly: true)
        XCTAssertLessThan(late.coverage(for: .b12)?.ratio ?? 1, 0.9)
    }
}

/// Jede Frage zum Körper und zur Küche ist am Ergebnis zu sehen.
final class AnswersInResultTests: XCTestCase {
    private func targets(_ values: [String: String]) -> NutrientTargets {
        NutrientTargets.make(from: OnboardingAnswers(values: values))
    }

    func testGoalLineFollowsTheAnswers() {
        let base = ["sex": "female", "birthYear": "1990", "weight": "60", "pregnant": "no"]
        let line = targets(base).goalLine
        XCTAssertTrue(line.contains(Nutrient.protein.format(60)))
        for nutrient in Nutrient.allCases { XCTAssertTrue(line.contains(nutrient.title)) }
        var changed = base
        changed["weight"] = "80"
        XCTAssertNotEqual(targets(changed).goalLine, line)
        changed = base
        changed["sex"] = "male"
        XCTAssertNotEqual(targets(changed).goalLine, line)
        changed = base
        changed["birthYear"] = "1960"
        XCTAssertNotEqual(targets(changed).goalLine, line)
        changed = base
        changed["pregnant"] = "pregnant"
        XCTAssertTrue(targets(changed).goalLine.hasSuffix(T("result.goals.stage")))
        XCTAssertFalse(line.contains(T("result.goals.stage")))
    }

    func testKitchenHabitsAreMarkedAtTheResult() {
        let none = targets(["habits": "none"])
        XCTAssertFalse(PlateExtra.allCases.contains { none.uses($0) })
        let some = targets(["habits": "drink,linseed"])
        XCTAssertTrue(some.uses(.fortifiedDrink) && some.uses(.linseedOil))
        XCTAssertFalse(some.uses(.iodisedSalt))
        XCTAssertTrue(targets(["habits": "iodsalt"]).uses(.iodisedSalt))
    }
}
