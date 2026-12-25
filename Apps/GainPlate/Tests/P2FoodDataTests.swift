import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P2 „Lebensmittel-Daten“: Grundlebensmittel ohne Netz (USDA), Symbole je Lebensmittel, Nutri-Score,
/// Produktseite bei Open Food Facts, eigenes Lebensmittel aus Fotos. Nur reine Daten und Rechnung, ohne Ansicht.
final class P2FoodDataTests: XCTestCase {

    /// Die Liste aus `Resources/BasicFoods.json` (über das App-Bündel, damit es auch ohne Gastgeber-App klappt).
    private func foods() throws -> [BasicFood] {
        BasicFoods.decode(try foodsData())
    }

    private func foodsData() throws -> Data {
        let url = Bundle(for: PlanStore.self).url(forResource: BasicFoods.resourceName, withExtension: "json")
            ?? Bundle.main.url(forResource: BasicFoods.resourceName, withExtension: "json")
        return try Data(contentsOf: try XCTUnwrap(url, "BasicFoods.json fehlt im App-Bündel"))
    }

    // MARK: Liste (Nr. 10)

    func testJSONLoadsWithManyFoodsAndUniqueIDs() throws {
        let list = try foods()
        XCTAssertGreaterThanOrEqual(list.count, 400)
        XCTAssertEqual(Set(list.map(\.id)).count, list.count, "Kennungen doppelt")
        // Jede Gruppe kommt vor, damit jedes Symbol in Listen gebraucht wird.
        XCTAssertEqual(Set(list.map(\.group)), Set(FoodGroup.allCases))
    }

    func testEveryEntryHasBothNames() throws {
        for food in try foods() {
            XCTAssertFalse(food.de.trimmingCharacters(in: .whitespaces).isEmpty, "\(food.id): deutscher Name fehlt")
            XCTAssertFalse(food.en.trimmingCharacters(in: .whitespaces).isEmpty, "\(food.id): englischer Name fehlt")
            XCTAssertEqual(food.name(language: "de"), food.de)
            XCTAssertEqual(food.name(language: "en"), food.en)
        }
    }

    /// Atwater-Probe wie in `tools/basic_foods.py`: kcal ≈ 4 × Eiweiß + 4 × Kohlenhydrate + 9 × Fett (+ 7 × Alkohol),
    /// allgemein oder mit 2 kcal je Gramm Ballaststoff, auf 15 % genau (bei sehr wenig kcal auf 8 kcal).
    /// USDA rechnet kcal mit eigenen Faktoren je Lebensmittel (z. B. weniger je Gramm Kohlenhydrate, wenn ein großer Teil
    /// Ballaststoff ist). Bekannte Ausnahme: Kakaopulver mit 37 g Ballaststoff, 228 kcal gegen Atwater 433 (Bericht
    /// `tools/usda-report.md`). Darum gilt die Probe nicht für Lebensmittel mit mehr als 20 g Ballaststoff je 100 g.
    func testAtwaterWithinFifteenPercent() throws {
        for f in try foods() {
            let alcohol = 7 * (f.alcohol ?? 0)
            let fiber = f.fiber ?? 0
            if fiber > 20 { continue }
            let plain = 4 * f.protein + 4 * f.carbs + 9 * f.fat + alcohol
            let withFiber = 4 * f.protein + 4 * max(f.carbs - fiber, 0) + 2 * fiber + 9 * f.fat + alcohol
            let off = min(abs(plain - f.kcal), abs(withFiber - f.kcal))
            XCTAssertLessThanOrEqual(off, max(0.15 * f.kcal, 8), "\(f.id): \(f.kcal) kcal, Atwater \(Int(plain))")
        }
    }

    func testValuesArePlausible() throws {
        for f in try foods() {
            // Reines Fett liegt bei USDA bis 902 kcal je 100 g (Schmalz).
            XCTAssertTrue((0...910).contains(f.kcal), f.id)
            XCTAssertLessThanOrEqual(f.protein + f.carbs + f.fat, 100.5, f.id)
            // Bei Milch und Sahne steht in der USDA-Quelldatei mehr Zucker als Kohlenhydrate (Kohlenhydrate „by
            // difference“, Zucker gemessen; 8 Warnungen im Bericht, höchstens 0,6 g bei Buttermilch). Dort reicht:
            // Zucker höchstens 1 g über den Kohlenhydraten. Sonst gilt die strenge Probe.
            if let sugar = f.sugar {
                XCTAssertLessThanOrEqual(sugar, f.carbs + (f.group == .dairy ? 1.0 : 0.05), f.id)
            }
            if let fiber = f.fiber { XCTAssertLessThanOrEqual(fiber, f.carbs + 0.05, f.id) }
            if let sat = f.satFat { XCTAssertLessThanOrEqual(sat, f.fat + 0.05, f.id) }
            if let serving = f.serving { XCTAssertGreaterThan(serving, 0, f.id) }
        }
    }

    /// Messlatte Nr. 38 (keine erfundenen Zahlen): Sobald ein Eintrag eine FDC-Nummer trägt, muss die ganze Datei aus
    /// `tools/basic_foods.py` stammen, also jeder Eintrag FDC-Nummer und Datentyp haben und der Kopf USDA nennen. Eine
    /// Mischung aus erzeugten und von Hand getippten Zeilen fällt so auf. Ohne erzeugte Datei darf der Schalter
    /// `BasicFoods.sourceVerified` nicht an sein.
    func testEveryRowComesFromTheGeneratedUSDAFile() throws {
        let data = try foodsData()
        let list = BasicFoods.decode(data)
        XCTAssertFalse(list.isEmpty)
        let generated = list.contains { $0.fdcId != nil }
        if BasicFoods.sourceVerified {
            XCTAssertTrue(generated, "Schalter an, aber BasicFoods.json ist nicht aus der USDA-Quelldatei erzeugt")
        }
        guard generated else { return }
        for food in list {
            XCTAssertNotNil(food.fdcId, "\(food.id): FDC-Nummer fehlt")
            XCTAssertNotNil(food.dataType, "\(food.id): Datentyp fehlt")
            if let type = food.dataType {
                XCTAssertTrue(["sr_legacy_food", "foundation_food"].contains(type), "\(food.id): \(type)")
            }
        }
        let source = try XCTUnwrap(BasicFoods.source(data), "Quelle im Kopf der Datei fehlt")
        XCTAssertTrue(source.hasPrefix("USDA FoodData Central"), source)
    }

    /// Die Quellenzeile in der Mengen-Auswahl nennt Datensatz und Datenstand aus dem Kopf der Datei.
    func testSourceLineNamesTheUSDADataset() throws {
        let source = try XCTUnwrap(BasicFoods.source(try foodsData()))
        XCTAssertEqual(source, "USDA FoodData Central, SR Legacy 2018-04")
        XCTAssertEqual(BasicFoods.sourceName, source)
        XCTAssertTrue(BasicFoods.sourceLine(source).contains("USDA FoodData Central, SR Legacy 2018-04"))
        XCTAssertTrue(BasicFoods.sourceLine().contains("SR Legacy 2018-04"))
        XCTAssertEqual(BasicFoods.sourceLine(nil), T("p2.basic.sourceTitle"))
    }

    // MARK: Suche ohne Netz

    func testSearchFindsAppleOfflineInBothLanguages() throws {
        let list = try foods()
        XCTAssertEqual(BasicFoods.search("Apfel", in: list, language: "de").first?.id, "apple")
        XCTAssertEqual(BasicFoods.search("apple", in: list, language: "en").first?.id, "apple")
        // Englisch gesucht in der deutschen App (und umgekehrt) findet es auch.
        XCTAssertTrue(BasicFoods.search("apple", in: list, language: "de").contains { $0.id == "apple" })
        XCTAssertTrue(BasicFoods.search("apfel", in: list, language: "en").contains { $0.id == "apple" })
        // Umlaute und Groß/klein egal; Suchwörter („Erdapfel“) zählen.
        XCTAssertTrue(BasicFoods.search("ÄPFEL", in: list, language: "de").contains { $0.id == "apple" })
        XCTAssertTrue(BasicFoods.search("Erdapfel", in: list, language: "de").contains { $0.id.hasPrefix("potato") })
        XCTAssertTrue(BasicFoods.search("Semmel", in: list, language: "de").contains { $0.id == "roll" })
    }

    func testSearchRanksAndLimits() throws {
        let list = try foods()
        // Mehrere Wörter: alle müssen passen.
        XCTAssertEqual(BasicFoods.search("Reis gekocht", in: list, language: "de").first?.id, "ricecooked")
        XCTAssertTrue(BasicFoods.search("Milch", in: list, language: "de", limit: 3).count <= 3)
        XCTAssertTrue(BasicFoods.search("Milch", in: list, language: "de").contains { $0.id == "milkwhole" })
        // Ein ganzes Wort vor einem Wortanfang: „Reis“ vor „Reisnudeln“.
        XCTAssertEqual(BasicFoods.search("Reis", in: list, language: "de").first?.id, "ricecooked")
        XCTAssertTrue(BasicFoods.search("a", in: list).isEmpty, "erst ab 2 Zeichen")
        XCTAssertTrue(BasicFoods.search("   ", in: list).isEmpty)
        XCTAssertTrue(BasicFoods.search("xyzqq", in: list).isEmpty)
    }

    func testBasicFoodBecomesProductWithoutBarcode() throws {
        let apple = try XCTUnwrap(try foods().first { $0.id == "apple" })
        let product = apple.product(language: "de")
        XCTAssertEqual(product.id, "basic-apple")
        XCTAssertEqual(product.name, "Apfel")
        XCTAssertTrue(product.isBasicFood)
        XCTAssertFalse(product.isFromLabel)
        XCTAssertFalse(OpenFoodFacts.isValidBarcode(product.id))
        XCTAssertNil(product.openFoodFactsURL, "Grundlebensmittel haben keine Seite bei Open Food Facts")
        XCTAssertEqual(product.servingGrams, 180)
        XCTAssertEqual(product.unit, .grams)
        XCTAssertTrue(product.extras.contains { $0.spec.key == "fiber" })
        // Salz aus Natrium (× 2,5), Natrium in mg.
        // Erwartete Werte aus der Datei selbst (Messlatte Nr. 38), nicht von Hand getippt.
        let milkFood = try XCTUnwrap(try foods().first { $0.id == "milkwhole" })
        let sodium = try XCTUnwrap(milkFood.sodium, "Vollmilch ohne Natrium")
        let milk = milkFood.product(language: "en")
        XCTAssertEqual(milk.unit, .milliliters)
        XCTAssertEqual(milk.extras.first { $0.spec.key == "sodium" }?.per100 ?? -1, sodium, accuracy: 0.01)
        XCTAssertEqual(milk.extras.first { $0.spec.key == "salt" }?.per100 ?? -1, (sodium * 2.5 / 1000 * 100).rounded() / 100,
                       accuracy: 0.01)
        // Im Tagebuch: feste Liste, keine Packung.
        let meal = product.diaryMeal(amount: 180)
        XCTAssertEqual(meal.origin, .list)
        XCTAssertFalse(meal.isEstimate)
        XCTAssertEqual(meal.kcal, (apple.kcal * 1.8 / 5).rounded() * 5, accuracy: 0.1)  // 52 × 1,8 = 93,6 → auf 5 gerundet
    }

    // MARK: Symbole (Nr. 11)

    func testEveryGroupHasSymbolAndTitle() {
        for group in FoodGroup.allCases {
            XCTAssertFalse(group.symbol.isEmpty)
            XCTAssertFalse(group.title.isEmpty)
            XCTAssertNotEqual(group.title, "p2.group.\(group.rawValue)", "Text fehlt")
        }
    }

    func testGroupGuessFromProductName() {
        XCTAssertEqual(FoodGroup.guess(name: "Frische Vollmilch 3,5 %"), .dairy)
        XCTAssertEqual(FoodGroup.guess(name: "Gouda jung"), .cheese)
        XCTAssertEqual(FoodGroup.guess(name: "Rumpsteak"), .meat)
        XCTAssertEqual(FoodGroup.guess(name: "Schweinebraten"), .meat)
        XCTAssertEqual(FoodGroup.guess(name: "Erdbeeren"), .fruit)
        XCTAssertEqual(FoodGroup.guess(name: "Dark Chocolate"), .sweet)
        XCTAssertEqual(FoodGroup.guess(name: "Hähnchenbrustfilet"), .poultry)
        XCTAssertNil(FoodGroup.guess(name: "XYZ 123"))
        let unknown = FoodProduct(id: "4000000000001", name: "XYZ 123", brand: "", kcal100: 100, protein100: 1,
                                  carbs100: 1, fat100: 1, servingGrams: nil)
        XCTAssertEqual(FoodIcons.symbol(for: unknown), FoodIcons.packageSymbol)
    }

    // MARK: Nutri-Score (Nr. 12)

    func testNutriScoreParsing() throws {
        XCTAssertTrue(OpenFoodFacts.fields.contains("nutriscore_grade"))
        XCTAssertEqual(OpenFoodFacts.nutriScore("b"), "B")
        XCTAssertEqual(OpenFoodFacts.nutriScore(" E "), "E")
        XCTAssertNil(OpenFoodFacts.nutriScore("unknown"))
        XCTAssertNil(OpenFoodFacts.nutriScore("not-applicable"))
        XCTAssertNil(OpenFoodFacts.nutriScore("f"))
        XCTAssertNil(OpenFoodFacts.nutriScore(""))
        XCTAssertNil(OpenFoodFacts.nutriScore(nil))
        XCTAssertNil(OpenFoodFacts.nutriScore(3))

        let json = #"{"status":1,"code":"4000000000001","product":{"product_name":"Skyr","nutriscore_grade":"a","nutriments":{"energy-kcal_100g":63,"proteins_100g":11}}}"#
        let product = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(json.utf8)))
        XCTAssertEqual(product.nutriScore, "A")
        let without = #"{"status":1,"code":"4000000000001","product":{"product_name":"Skyr","nutriments":{"energy-kcal_100g":63}}}"#
        XCTAssertNil(try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(without.utf8))).nutriScore)
    }

    // MARK: Open Food Facts ergänzen (Nr. 13)

    func testProductPageOnlyForRealBarcodes() throws {
        let url = try XCTUnwrap(OpenFoodFacts.productPageURL(code: "4000000000006", language: "de"))
        XCTAssertEqual(url.absoluteString, "https://world-de.openfoodfacts.org/product/4000000000006")
        XCTAssertEqual(OpenFoodFacts.productPageURL(code: "4000000000006", language: "en")?.absoluteString, "https://world.openfoodfacts.org/product/4000000000006")
        XCTAssertNil(OpenFoodFacts.productPageURL(code: "4000000000001"), "falsche Prüfziffer")
        XCTAssertNil(OpenFoodFacts.productPageURL(code: "label-1"))
        let label = FoodProduct(id: "label-1", name: "Etikett", brand: "", kcal100: 100, protein100: 1, carbs100: 1,
                                fat100: 1, servingGrams: nil)
        XCTAssertNil(label.openFoodFactsURL)
    }

    // MARK: Eigenes Lebensmittel aus Fotos (Nr. 14)

    func testOwnFoodPhotoSendsOnlyItsKind() {
        XCTAssertEqual(OwnFoodPhoto.analysisContext(), ["scan_kind": "own_food"])
        let config = OwnFoodPhoto.scanConfig()
        XCTAssertTrue(config.sendsFineDetail)
        XCTAssertEqual(config.extraShots.count, 1, "Vorderseite, dann das Etikett")
        XCTAssertEqual(config.context(), ["scan_kind": "own_food"])
    }

    private func analysis(_ items: String, isFood: Bool = true) throws -> MealAnalysis {
        let json = #"{"is_food":\#(isFood),"meal_name":"Proteinriegel","items":[\#(items)],"total":{"kcal":0,"protein_g":0,"carbs_g":0,"fat_g":0},"confidence":"high","gain_tip":"","note":""}"#
        return try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
    }

    func testOwnFoodDraftPer100AndServing() throws {
        let per100 = try analysis(#"{"name":"Riegel Schoko","grams":100,"household_measure":"1 Riegel (45 g)","kcal":390,"protein_g":33,"carbs_g":35,"fat_g":14}"#)
        let draft = try XCTUnwrap(OwnFoodPhoto.draft(from: per100))
        XCTAssertEqual(draft.name, "Riegel Schoko")
        XCTAssertEqual(draft.per100.kcal, 390, accuracy: 0.01)
        XCTAssertEqual(draft.per100.protein, 33, accuracy: 0.01)
        XCTAssertEqual(draft.servingGrams, 45, accuracy: 0.01)
        XCTAssertEqual(draft.servingName, "1 Riegel")
        XCTAssertEqual(draft.source, OwnFoodPhoto.source)
        XCTAssertFalse(draft.isLiquid)

        // Ältere Antwort je Portion (z. B. Foto-Art „products“): auf 100 g umgerechnet.
        let portion = try analysis(#"{"name":"Saft","grams":250,"household_measure":"1 Glas (250 ml)","kcal":110,"protein_g":1,"carbs_g":26,"fat_g":0}"#)
        let juice = try XCTUnwrap(OwnFoodPhoto.draft(from: portion))
        XCTAssertEqual(juice.per100.kcal, 44, accuracy: 0.01)
        XCTAssertEqual(juice.per100.carbs, 10.4, accuracy: 0.01)
        XCTAssertTrue(juice.isLiquid)

        XCTAssertNil(OwnFoodPhoto.draft(from: try analysis("", isFood: false)))
        XCTAssertNil(OwnFoodPhoto.draft(from: try analysis(#"{"name":"Leer","grams":0,"kcal":0,"protein_g":0,"carbs_g":0,"fat_g":0}"#)))
    }

    /// D45: Ernährungsform ordnet nur, blendet nichts aus.
    func testDietFitsGroups() {
        XCTAssertTrue(BasicFoods.fits(.meat, diet: nil))
        XCTAssertTrue(BasicFoods.fits(.meat, diet: "classic"))
        XCTAssertFalse(BasicFoods.fits(.meat, diet: "pescetarian"))
        XCTAssertTrue(BasicFoods.fits(.fish, diet: "pescetarian"))
        XCTAssertFalse(BasicFoods.fits(.fish, diet: "vegetarian"))
        XCTAssertTrue(BasicFoods.fits(.cheese, diet: "vegetarian"))
        XCTAssertFalse(BasicFoods.fits(.egg, diet: "vegan"))
        XCTAssertTrue(BasicFoods.fits(.legume, diet: "vegan"))
    }
}
