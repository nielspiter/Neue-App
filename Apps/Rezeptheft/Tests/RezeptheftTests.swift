import XCTest
@testable import Rezeptheft

final class IngredientParserTests: XCTestCase {
    func testGramsWithSpace() {
        let l = IngredientParser.parse("400 g Tomaten aus der Dose")
        XCTAssertEqual(l.quantity, 400)
        XCTAssertEqual(l.unit, .g)
        XCTAssertEqual(l.name, "Tomaten aus der Dose")
        XCTAssertTrue(l.confident)
    }

    func testGramsWithoutSpace() {
        let l = IngredientParser.parse("200g Mehl")
        XCTAssertEqual(l.quantity, 200)
        XCTAssertEqual(l.unit, .g)
        XCTAssertEqual(l.name, "Mehl")
    }

    func testDecimalCommaAndSpoon() {
        let l = IngredientParser.parse("1,5 EL Olivenöl")
        XCTAssertEqual(l.quantity, 1.5)
        XCTAssertEqual(l.unit, .tbsp)
        XCTAssertEqual(l.name, "Olivenöl")
    }

    func testUnicodeAndMixedFractions() {
        XCTAssertEqual(IngredientParser.parse("½ TL Salz").quantity, 0.5)
        XCTAssertEqual(IngredientParser.parse("1 ½ cups flour").quantity, 1.5)
        XCTAssertEqual(IngredientParser.parse("1 1/2 cups flour").quantity, 1.5)
        XCTAssertEqual(IngredientParser.parse("3/4 cup sugar").quantity, 0.75)
    }

    func testCupOfFlour() {
        let l = IngredientParser.parse("1 cup of flour")
        XCTAssertEqual(l.unit, .cup)
        XCTAssertEqual(l.name, "flour")
    }

    func testMultiWordUnits() {
        let pt = IngredientParser.parse("2 c. sopa azeite")
        XCTAssertEqual(pt.unit, .tbsp)
        XCTAssertEqual(pt.name, "azeite")
        XCTAssertEqual(IngredientParser.parse("1 c. à c. cumin").unit, .tsp)
        XCTAssertEqual(IngredientParser.parse("1 colher de chá de sal").name, "sal")
    }

    func testRangeTakesUpperValue() {
        XCTAssertEqual(IngredientParser.parse("2-3 Knoblauchzehen").quantity, 3)
        XCTAssertEqual(IngredientParser.parse("1 bis 2 Zwiebeln").quantity, 2)
    }

    func testNumberWord() {
        let l = IngredientParser.parse("eine Zwiebel")
        XCTAssertEqual(l.quantity, 1)
        XCTAssertEqual(l.name, "Zwiebel")
    }

    func testBulletIsRemoved() {
        XCTAssertEqual(IngredientParser.parse("• 4 Eier").quantity, 4)
        XCTAssertEqual(IngredientParser.parse("- 4 Eier").name, "Eier")
    }

    func testVagueIsNotConfident() {
        let l = IngredientParser.parse("etwas Feta nach Geschmack")
        XCTAssertNil(l.quantity)
        XCTAssertFalse(l.confident)
        XCTAssertEqual(l.raw, "etwas Feta nach Geschmack")
    }

    func testShortPlainIsConfident() {
        XCTAssertTrue(IngredientParser.parse("Salz").confident)
        XCTAssertTrue(IngredientParser.parse("frische Petersilie").confident)
    }

    func testTrailingCommaIsNotDecimal() {
        let l = IngredientParser.parse("2, gehackt")
        XCTAssertEqual(l.quantity, 2)
    }

    func testKeySingular() {
        XCTAssertEqual(IngredientParser.key(for: "Zitronen"), IngredientParser.key(for: "Zitrone"))
        XCTAssertEqual(IngredientParser.key(for: "Zwiebeln"), IngredientParser.key(for: "Zwiebel"))
        XCTAssertEqual(IngredientParser.key(for: "Eier"), IngredientParser.key(for: "Ei"))
        XCTAssertEqual(IngredientParser.key(for: "onions"), IngredientParser.key(for: "onion"))
        XCTAssertEqual(IngredientParser.key(for: "Tomaten (reif)"), IngredientParser.key(for: "Tomate"))
    }
}

final class ShoppingMergerTests: XCTestCase {
    private func item(_ s: String, _ r: String = "A") -> ShoppingMerger.Item { .init(line: IngredientParser.parse(s), recipe: r) }

    func testLemonsAddUp() {
        let lines = ShoppingMerger.merge([item("1 Zitrone", "Risotto"), item("2 Zitronen", "Fisch")])
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity, 3)
        XCTAssertNil(lines[0].unit)
        XCTAssertEqual(lines[0].name, "Zitronen")
        XCTAssertEqual(lines[0].recipes, ["Risotto", "Fisch"])
    }

    func testGramsAndKilosAddUp() {
        let lines = ShoppingMerger.merge([item("200 g Mehl"), item("0,5 kg Mehl", "B")])
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity ?? 0, 700, accuracy: 0.001)
        XCTAssertEqual(lines[0].unit, .g)
    }

    func testSameUnitStaysUnit() {
        let lines = ShoppingMerger.merge([item("2 EL Öl"), item("1 EL Öl", "B")])
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity, 3)
        XCTAssertEqual(lines[0].unit, .tbsp)
    }

    func testOverThousandBecomesKilo() {
        let lines = ShoppingMerger.merge([item("800 g Kartoffeln"), item("400 g Kartoffeln", "B")])
        XCTAssertEqual(lines[0].unit, .kg)
        XCTAssertEqual(lines[0].quantity ?? 0, 1.2, accuracy: 0.0001)
    }

    func testDifferentKindsStaySeparateAndFlagged() {
        let lines = ShoppingMerger.merge([item("200 g Mehl"), item("2 EL Mehl", "B")])
        XCTAssertEqual(lines.count, 2)
        XCTAssertFalse(lines[0].unmerged.isEmpty)
        XCTAssertFalse(lines[1].unmerged.isEmpty)
    }

    func testVagueLineIsKeptForReview() {
        let lines = ShoppingMerger.merge([item("200 g Feta"), item("etwas Feta nach Geschmack", "B")])
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity, 200)
        XCTAssertEqual(lines[0].unmerged, ["etwas Feta nach Geschmack"])
    }

    func testNothingIsLost() {
        let input = ["4 Eier", "400 g Tomaten aus der Dose", "1 Zwiebel", "Salz", "Pfeffer", "1 TL Kreuzkümmel"]
        let lines = ShoppingMerger.merge(input.map { item($0) })
        XCTAssertEqual(lines.count, input.count)
    }
}

final class AisleTests: XCTestCase {
    func testClassify() {
        XCTAssertEqual(Aisle.classify("Zitronen"), .produce)
        XCTAssertEqual(Aisle.classify("Tomaten aus der Dose"), .pantry)
        XCTAssertEqual(Aisle.classify("Feta"), .dairy)
        XCTAssertEqual(Aisle.classify("Eier"), .dairy)
        XCTAssertEqual(Aisle.classify("Olivenöl"), .pantry)
        XCTAssertEqual(Aisle.classify("Paprikapulver"), .spices)
        XCTAssertEqual(Aisle.classify("rote Paprika"), .produce)
        XCTAssertEqual(Aisle.classify("Hähnchenbrust"), .meat)
        XCTAssertEqual(Aisle.classify("Spülmittel"), .other)
    }
}

final class QuantityFormatTests: XCTestCase {
    func testFractions() {
        let de = Locale(identifier: "de_DE")
        XCTAssertEqual(Quantity.format(0.5, locale: de), "½")
        XCTAssertEqual(Quantity.format(1.5, locale: de), "1 ½")
        XCTAssertEqual(Quantity.format(3, locale: de), "3")
        XCTAssertEqual(Quantity.format(700, locale: de), "700")
        XCTAssertEqual(Quantity.format(1.2, locale: de), "1,2")
    }

    func testUSConversion() {
        let l = UnitSystem.convert(IngredientParser.parse("500 g Mehl"), to: .us)
        XCTAssertEqual(l.unit, .lb)
        XCTAssertEqual(l.quantity ?? 0, 1.102, accuracy: 0.01)
        let back = UnitSystem.convert(IngredientParser.parse("2 cups milk"), to: .metric)
        XCTAssertEqual(back.unit, .ml)
        XCTAssertEqual(back.quantity, 475)
    }
}

final class RecipeReaderTests: XCTestCase {
    func testJSONLDRecipe() {
        let html = """
        <html><head><title>Shakshuka | Kochseite</title>
        <script type="application/ld+json">{"@context":"https://schema.org","@graph":[{"@type":"WebPage","name":"x"},
        {"@type":"Recipe","name":"Shakshuka &amp; Feta","recipeYield":"2 Portionen","totalTime":"PT25M",
        "image":["https://example.com/a.jpg"],
        "recipeIngredient":["4 Eier","400 g Tomaten aus der Dose","1 Zwiebel"],
        "recipeInstructions":[{"@type":"HowToStep","text":"Zwiebel anbraten."},{"@type":"HowToSection","name":"Eier",
        "itemListElement":[{"@type":"HowToStep","text":"Eier hineingeben."}]}]}]}</script></head><body></body></html>
        """
        let d = RecipeReader.parseHTML(html, url: URL(string: "https://www.kochseite.de/shakshuka"))
        XCTAssertNotNil(d)
        XCTAssertEqual(d?.title, "Shakshuka & Feta")
        XCTAssertEqual(d?.servings, 2)
        XCTAssertEqual(d?.minutes, 25)
        XCTAssertEqual(d?.ingredients.count, 3)
        XCTAssertEqual(d?.steps, ["Zwiebel anbraten.", "Eier hineingeben."])
        XCTAssertEqual(d?.imageURL, "https://example.com/a.jpg")
        XCTAssertEqual(d?.sourceName, "kochseite.de")
        XCTAssertEqual(d?.origin, "web")
    }

    func testRecipeTypeAsList() {
        let html = #"<script type="application/ld+json">[{"@type":["Recipe","NewsArticle"],"name":"Risotto","recipeIngredient":["300 g Reis"],"recipeInstructions":"Kochen."}]</script>"#
        let d = RecipeReader.parseHTML(html, url: nil)
        XCTAssertEqual(d?.title, "Risotto")
        XCTAssertEqual(d?.steps, ["Kochen."])
    }

    func testCaptionFallback() {
        let html = #"<meta property="og:title" content="Omas Apfelkuchen"><meta property="og:description" content="Zutaten: &#10;"><meta name="x">"#
        XCTAssertNil(RecipeReader.parseHTML(html, url: URL(string: "https://instagram.com/p/1")))
    }

    func testDuration() {
        XCTAssertEqual(RecipeReader.minutes("PT1H15M"), 75)
        XCTAssertEqual(RecipeReader.minutes("PT45M"), 45)
        XCTAssertNil(RecipeReader.minutes("abc"))
    }

    func testEntities() {
        XCTAssertEqual(RecipeReader.decodeEntities("K&auml;se &#038; Brot &#x2019;"), "Käse & Brot ’")
    }

    func testPlainTextWithHeaders() {
        let text = """
        Zitronen-Risotto
        Für 4 Personen
        Zutaten:
        300 g Risottoreis
        1 Zitrone
        Salz
        Zubereitung:
        1. Reis anschwitzen und mit Brühe aufgießen.
        2. Zitrone dazugeben.
        """
        let d = RecipeReader.parseText(text)
        XCTAssertEqual(d.title, "Zitronen-Risotto")
        XCTAssertEqual(d.servings, 4)
        XCTAssertEqual(d.ingredients, ["300 g Risottoreis", "1 Zitrone", "Salz"])
        XCTAssertEqual(d.steps, ["Reis anschwitzen und mit Brühe aufgießen.", "Zitrone dazugeben."])
    }

    func testPlainTextWithoutHeaders() {
        let text = "Pfannkuchen\n250 g Mehl\n500 ml Milch\n3 Eier\nAlles verrühren und in der Pfanne ausbacken, bis sie goldbraun sind."
        let d = RecipeReader.parseText(text)
        XCTAssertEqual(d.title, "Pfannkuchen")
        XCTAssertEqual(d.ingredients.count, 3)
        XCTAssertEqual(d.steps.count, 1)
    }
}

final class AllowanceTests: XCTestCase {
    func testWeeklyLimit() {
        let defaults = UserDefaults(suiteName: "rezeptheft.tests.\(UUID().uuidString)")!
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        cal.firstWeekday = 2
        let monday = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 12))!
        for i in 0..<3 { ImportAllowance.record(now: monday.addingTimeInterval(Double(i) * 3600), defaults: defaults) }
        XCTAssertEqual(ImportAllowance.remaining(now: monday.addingTimeInterval(4 * 3600), calendar: cal, defaults: defaults), 2)
        let nextWeek = cal.date(byAdding: .day, value: 7, to: monday)!
        XCTAssertEqual(ImportAllowance.remaining(now: nextWeek, calendar: cal, defaults: defaults), 5)
    }
}

final class StepTimesTests: XCTestCase {
    func testGermanMinutes() {
        let t = StepTimes.find(in: "Im Ofen 18 Minuten backen, bis die Kruste braun ist.")
        XCTAssertEqual(t, [StepTime(seconds: 1080, text: "18 Minuten")])
    }

    func testHourAbbreviation() {
        let t = StepTimes.find(in: "Den Teig 1 Std. ruhen lassen.")
        XCTAssertEqual(t.first?.seconds, 3600)
        XCTAssertEqual(t.first?.text, "1 Std.")
    }

    func testRangeTakesLowerValue() {
        let t = StepTimes.find(in: "Nudeln 10–12 Min garen.")
        XCTAssertEqual(t, [StepTime(seconds: 600, text: "10–12 Min")])
        XCTAssertEqual(StepTimes.find(in: "Hornear de 10 a 12 minutos.").first?.seconds, 600)
    }

    func testEightLanguages() {
        XCTAssertEqual(StepTimes.find(in: "Bake for 25 minutes.").first?.seconds, 1500)
        XCTAssertEqual(StepTimes.find(in: "Cuire 20 minutes à 180 °C.").first?.seconds, 1200)
        XCTAssertEqual(StepTimes.find(in: "Cocinar 15 minutos.").first?.seconds, 900)
        XCTAssertEqual(StepTimes.find(in: "Cuocere per 45 minuti.").first?.seconds, 2700)
        XCTAssertEqual(StepTimes.find(in: "Cozinhe por 1 hora.").first?.seconds, 3600)
        XCTAssertEqual(StepTimes.find(in: "Laat 1 uur rusten.").first?.seconds, 3600)
        XCTAssertEqual(StepTimes.find(in: "Piec 30 minut.").first?.seconds, 1800)
    }

    func testHoursAndMinutesAreCombined() {
        XCTAssertEqual(StepTimes.find(in: "Bake for 1 hour 30 minutes.").map(\.seconds), [5400])
        XCTAssertEqual(StepTimes.find(in: "1 Std. und 30 Min. schmoren.").map(\.seconds), [5400])
    }

    func testFractionsAndDecimals() {
        XCTAssertEqual(StepTimes.find(in: "1½ Stunden köcheln").first?.seconds, 5400)
        XCTAssertEqual(StepTimes.find(in: "1,5 Stunden köcheln").first?.seconds, 5400)
        XCTAssertEqual(StepTimes.find(in: "30 Sekunden rühren").first?.seconds, 30)
    }

    func testNoFalseHits() {
        XCTAssertTrue(StepTimes.find(in: "Bei 200 Grad backen.").isEmpty)
        XCTAssertTrue(StepTimes.find(in: "2 Eier und 3 hands of flour").isEmpty)
        XCTAssertTrue(StepTimes.find(in: "Alles gut verrühren.").isEmpty)
    }

    func testClock() {
        XCTAssertEqual(StepTimes.clock(65), "1:05")
        XCTAssertEqual(StepTimes.clock(3725), "1:02:05")
        XCTAssertEqual(StepTimes.clock(-3), "0:00")
    }
}

final class ShoppingPartsTests: XCTestCase {
    private func item(_ s: String, _ r: String) -> ShoppingMerger.Item { .init(line: IngredientParser.parse(s), recipe: r) }

    func testPartsPerRecipe() {
        let lines = ShoppingMerger.merge([item("2 Zitronen", "Pasta"), item("1 Zitrone", "Ofenfeta")])
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity, 3)
        XCTAssertEqual(lines[0].parts, [ShoppingPart(recipe: "Pasta", quantity: 2), ShoppingPart(recipe: "Ofenfeta", quantity: 1)])
    }

    func testPartsInUnitOfSum() {
        let lines = ShoppingMerger.merge([item("500 g Mehl", "Brot"), item("1 kg Mehl", "Kuchen")])
        XCTAssertEqual(lines[0].unit, .kg)
        XCTAssertEqual(lines[0].parts.count, 2)
        XCTAssertEqual(lines[0].parts[0].quantity ?? 0, 0.5, accuracy: 0.0001)
        XCTAssertEqual(lines[0].parts[1].quantity ?? 0, 1, accuracy: 0.0001)
    }

    func testSameRecipeTwiceAddsUp() {
        let lines = ShoppingMerger.merge([item("1 Zitrone", "Risotto"), item("1 Zitrone", "Risotto")])
        XCTAssertEqual(lines[0].parts, [ShoppingPart(recipe: "Risotto", quantity: 2)])
    }

    func testVaguePartHasNoAmount() {
        let lines = ShoppingMerger.merge([item("200 g Feta", "Ofenfeta"), item("etwas Feta nach Geschmack", "Salat")])
        XCTAssertEqual(lines[0].parts, [ShoppingPart(recipe: "Ofenfeta", quantity: 200), ShoppingPart(recipe: "Salat", quantity: nil)])
    }
}

final class DishArtTests: XCTestCase {
    func testTitlesInEightLanguages() {
        XCTAssertEqual(DishArt.motif(title: "Zitronenrisotto"), .risotto)
        XCTAssertEqual(DishArt.motif(title: "Shakshuka"), .skillet)
        XCTAssertEqual(DishArt.motif(title: "Linsen-Dal mit Spinat"), .dal)
        XCTAssertEqual(DishArt.motif(title: "Ofengemüse mit Feta"), .traybake)
        XCTAssertEqual(DishArt.motif(title: "Apfelkuchen"), .cake)
        XCTAssertEqual(DishArt.motif(title: "Tomato soup"), .soup)
        XCTAssertEqual(DishArt.motif(title: "Soupe à l'oignon"), .soup)
        XCTAssertEqual(DishArt.motif(title: "Ensalada mixta"), .salad)
        XCTAssertEqual(DishArt.motif(title: "Spaghetti alla carbonara"), .pasta)
        XCTAssertEqual(DishArt.motif(title: "Bolo de cenoura"), .cake)
        XCTAssertEqual(DishArt.motif(title: "Erwtensoep"), .soup)
        XCTAssertEqual(DishArt.motif(title: "Sałatka grecka"), .salad)
        XCTAssertEqual(DishArt.motif(title: "Buddha Bowl"), .bowl)
        XCTAssertEqual(DishArt.motif(title: "Bananenbrot"), .bread)
    }

    func testLongestKeywordWins() {
        XCTAssertEqual(DishArt.motif(title: "Flammkuchen"), .bread)
        XCTAssertEqual(DishArt.motif(title: "Tortellini in brodo"), .pasta)
    }

    func testShortKeywordsNeedWholeWords() {
        XCTAssertNil(DishArt.motif(title: "Schweinemedaillons"))
        XCTAssertNil(DishArt.motif(title: "Crème brûlée"))
    }

    func testIngredientsAsFallback() {
        XCTAssertEqual(DishArt.motif(title: "Omas Liebling", ingredients: ["200 g Spaghetti", "2 Eier"]), .pasta)
        XCTAssertEqual(DishArt.motif(title: "Sonntag", ingredients: ["250 g Mehl", "1 Päckchen Backpulver", "3 Eier"]), .cake)
        XCTAssertNil(DishArt.motif(title: "Etwas Feines", ingredients: ["1 Gurke"]))
    }

    func testStyleIsStable() {
        let a = DishArt.style(key: "A1B2", title: "Etwas Feines")
        let b = DishArt.style(key: "A1B2", title: "Etwas Feines")
        XCTAssertEqual(a, b)
        XCTAssertTrue((0..<DishArt.variantCount).contains(a.variant))
        XCTAssertEqual(DishArt.stableHash("abc"), DishArt.stableHash("abc"))
        XCTAssertNotEqual(DishArt.stableHash("abc"), DishArt.stableHash("abd"))
    }

    func testTitleBeatsIdButIdChoosesWithoutMatch() {
        XCTAssertEqual(DishArt.style(key: "x", title: "Tomatensuppe").motif, .soup)
        let motifs = Set((0..<40).map { DishArt.style(key: "id-\($0)", title: "Etwas Feines").motif })
        XCTAssertGreaterThan(motifs.count, 3)
    }

    /// Beim Prüfen festgelegtes Motiv bleibt, auch wenn sich der Titel danach ändert; Farbe und Ränder aus der Kennung.
    func testFixedMotifIgnoresLaterTitle() {
        let shown = DishArt.style(key: "draft-1", title: "Shakshuka")
        let fixed = shown.motif.rawValue
        let afterTyping = DishArt.style(key: "draft-1", fixed: fixed, title: "Apfelkuchen")
        XCTAssertEqual(afterTyping, shown)
        XCTAssertEqual(DishArt.style(key: "draft-1", fixed: "", title: "Apfelkuchen").motif, .cake)
        XCTAssertEqual(DishArt.style(key: "draft-1", fixed: "unbekannt", title: "Apfelkuchen").motif, .cake)
    }

    func testLongestWordForTitle() {
        XCTAssertEqual(FittedTitle.longestWord("Linsen-Dal mit Spinatblättern"), "Spinatblättern")
        XCTAssertEqual(FittedTitle.longestWord("Omas Weihnachtsplätzchen"), "Weihnachtsplätzchen")
        XCTAssertEqual(FittedTitle.longestWord("Pho"), "Pho")
    }

    func testNeighboursNeverLookTheSame() {
        let same = DishStyle(motif: .soup, variant: 1, seed: 7)
        let out = DishArt.avoidingRepeats([same, same, same, DishStyle(motif: .cake, variant: 1, seed: 8)])
        for i in 1..<out.count {
            XCTAssertFalse(out[i].motif == out[i - 1].motif && out[i].variant == out[i - 1].variant)
        }
    }
}

final class ReviewQuestionTests: XCTestCase {
    func testCanAsksForSize() {
        let q = ReviewQuestion.make(for: IngredientParser.parse("1 Dose Tomaten"))
        XCTAssertEqual(q?.kind, .size(.can))
        XCTAssertEqual(q?.options.map(\.label), ["400 g", "800 g"])
        XCTAssertEqual(q?.options.map(\.replacement), ["400 g Tomaten", "800 g Tomaten"])
    }

    func testTwoCansDoubleTheAmount() {
        let q = ReviewQuestion.make(for: IngredientParser.parse("2 Dosen Kichererbsen"))
        XCTAssertEqual(q?.options.first?.replacement, "800 g Kichererbsen")
        XCTAssertEqual(IngredientParser.parse(q?.options.first?.replacement ?? "").quantity, 800)
    }

    func testSizeAlreadyKnown() {
        XCTAssertNil(ReviewQuestion.make(for: IngredientParser.parse("1 Dose (400 g) Tomaten")))
        XCTAssertNil(ReviewQuestion.make(for: IngredientParser.parse("400 g Tomaten")))
        XCTAssertNil(ReviewQuestion.make(for: IngredientParser.parse("Salz")))
    }

    func testVagueAsksForAmount() {
        let q = ReviewQuestion.make(for: IngredientParser.parse("etwas Feta nach Geschmack"))
        XCTAssertEqual(q?.kind, .amount)
        XCTAssertEqual(q?.options.isEmpty, true)
    }
}

final class UnitPluralTests: XCTestCase {
    func testCountUnitsUsePluralAboveOne() {
        XCTAssertEqual(MeasureUnit.cup.label(for: 1), MeasureUnit.cup.label)
        XCTAssertNotEqual(MeasureUnit.cup.label(for: 2), MeasureUnit.cup.label)
        XCTAssertEqual(MeasureUnit.g.label(for: 500), MeasureUnit.g.label)
        XCTAssertEqual(MeasureUnit.clove.label(for: nil), MeasureUnit.clove.label)
    }
}
