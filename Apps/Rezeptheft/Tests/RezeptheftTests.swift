import UIKit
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

    /// Passt kein Motiv, erscheint der neutrale Teller statt einer erfundenen Speise.
    func testUnknownDishGetsPlainPlate() {
        XCTAssertEqual(DishArt.style(key: "x", title: "Tomatensuppe").motif, .soup)
        let motifs = Set((0..<40).map { DishArt.style(key: "id-\($0)", title: "Etwas Feines").motif })
        XCTAssertEqual(motifs, [.plain])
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

// MARK: Durchsicht 24.12.2026

private func freshDefaults() -> UserDefaults { UserDefaults(suiteName: "rezeptheft.tests.\(UUID().uuidString)")! }

final class IngredientDetailTests: XCTestCase {
    func testThousands() {
        XCTAssertEqual(IngredientParser.parse("1.500 g Kartoffeln").quantity, 1500)
        XCTAssertEqual(IngredientParser.parse("1 500 g de farine").quantity, 1500)
        XCTAssertEqual(IngredientParser.parse("1.500 kg Kartoffeln").quantity, 1.5)
        XCTAssertEqual(IngredientParser.parse("0.125 l Milch").quantity, 0.125)
    }

    func testCountTimesSize() {
        let a = IngredientParser.parse("2 x 400 g Tomaten")
        XCTAssertEqual(a.quantity, 800)
        XCTAssertEqual(a.unit, .g)
        XCTAssertEqual(a.name, "Tomaten")
        let b = IngredientParser.parse("2 Dosen à 400 g Tomaten")
        XCTAssertEqual(b.quantity, 800)
        XCTAssertEqual(b.unit, .g)
    }

    func testHalves() {
        XCTAssertEqual(IngredientParser.parse("eine halbe Zwiebel").quantity, 0.5)
        XCTAssertEqual(IngredientParser.parse("eine halbe Zwiebel").name, "Zwiebel")
        XCTAssertEqual(IngredientParser.parse("half an onion").quantity, 0.5)
        XCTAssertEqual(IngredientParser.parse("half an onion").name, "onion")
    }

    func testAFewIsNotOne() {
        XCTAssertNil(IngredientParser.parse("ein paar Zweige Thymian").quantity)
    }

    func testVagueOnlyAsWholeWord() {
        XCTAssertFalse(IngredientParser.isVague("Awesome sauce"))
        XCTAssertTrue(IngredientParser.isVague("some butter"))
    }

    func testDecagrams() {
        let l = IngredientParser.parse("20 dag Mehl")
        XCTAssertEqual(l.quantity ?? 0, 200, accuracy: 0.001)
        XCTAssertEqual(l.unit, .g)
    }

    func testGarlicAddsUpAcrossSpellings() {
        let items = ["3 Knoblauchzehen", "2 Zehen Knoblauch"].map { ShoppingMerger.Item(line: IngredientParser.parse($0), recipe: "A") }
        let lines = ShoppingMerger.merge(items)
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].quantity, 5)
        XCTAssertEqual(lines[0].unit, .clove)
    }

    func testShoppingNameWithoutPreparation() {
        XCTAssertEqual(ShoppingMerger.shoppingName("Zwiebel, fein gewürfelt"), "Zwiebel")
        XCTAssertEqual(ShoppingMerger.shoppingName("Tomaten, 400 g"), "Tomaten, 400 g")
    }

    func testSmallSachetNeedsNoSize() {
        XCTAssertNil(ReviewQuestion.make(for: IngredientParser.parse("1 Pck. Backpulver")))
        XCTAssertNotNil(ReviewQuestion.make(for: IngredientParser.parse("1 Pck. Tomaten")))
    }
}

final class ShoppingProgressTests: XCTestCase {
    private func lines(_ text: String) -> [ShoppingLine] {
        ShoppingMerger.merge([.init(line: IngredientParser.parse(text), recipe: "A")])
    }

    func testCheckedStaysChecked() {
        let line = lines("2 Zitronen")[0]
        let rows = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 2, unit: nil)])
        XCTAssertEqual(rows[0].state, .checked)
        XCTAssertNil(rows[0].had)
    }

    /// Kommt nach dem Abhaken ein Rezept dazu, ist nur der Rest offen.
    func testMoreNeededReopensOnlyTheRest() {
        let line = lines("5 Zitronen")[0]
        let rows = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 2, unit: nil)])
        XCTAssertEqual(rows[0].state, .open)
        XCTAssertEqual(rows[0].line.quantity, 3)
        XCTAssertEqual(rows[0].had, 2)
        XCTAssertEqual(rows[0].full.quantity, 5)
    }

    func testRestAcrossUnits() {
        let line = lines("1,2 kg Mehl")[0]
        let rows = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 700, unit: .g)])
        XCTAssertEqual(rows[0].line.quantity ?? 0, 0.5, accuracy: 0.0001)
    }

    func testClearedIsHidden() {
        let line = lines("2 Zitronen")[0]
        let rows = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 2, unit: nil, cleared: true)])
        XCTAssertEqual(rows[0].state, .cleared)
    }

    func testCheckRemembersWholeAmount() {
        let check = ShoppingCheck(line: lines("5 Zitronen")[0], weekStart: Date())
        XCTAssertEqual(check.record.quantity, 5)
        check.cleared = true
        check.note(lines("6 Zitronen")[0])
        XCTAssertEqual(check.record.quantity, 6)
        XCTAssertFalse(check.cleared)
    }
}

final class DayKeyTests: XCTestCase {
    private func calendar(_ zone: String) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: zone)!
        c.firstWeekday = 2
        return c
    }

    /// Ein Eintrag bleibt auf seinem Tag, auch wenn das iPhone in eine andere Zeitzone reist.
    func testKeySurvivesTimeZoneChange() {
        let vienna = calendar("Europe/Vienna")
        let newYork = calendar("America/New_York")
        let day = vienna.date(from: DateComponents(year: 2026, month: 12, day: 24))!
        let key = DayKey.string(day, calendar: vienna)
        XCTAssertEqual(key, "2026-12-24")
        let there = DayKey.date(key, calendar: newYork)!
        XCTAssertEqual(DayKey.string(there, calendar: newYork), "2026-12-24")
    }

    func testWeekHasSevenDaysAcrossClockChange() {
        let vienna = calendar("Europe/Vienna")
        let monday = vienna.date(from: DateComponents(year: 2026, month: 10, day: 19))!
        let week = DayKey.week(from: monday, calendar: vienna)
        XCTAssertEqual(week.count, 7)
        XCTAssertTrue(week.contains("2026-10-25"))
    }

    func testMoveEntry() {
        let entry = PlanEntry(day: Date(), meal: .dinner, recipeID: UUID(), servings: 2)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        entry.move(to: tomorrow)
        XCTAssertTrue(entry.isOn(tomorrow))
        XCTAssertFalse(entry.isOn(Date()))
    }

    func testNavFollowsIntoNewWeek() {
        let now = Date()
        let nav = AppNav(now: now)
        let later = Calendar.current.date(byAdding: .day, value: 7, to: now)!
        nav.refreshDay(now: later)
        XCTAssertTrue(nav.isToday(later))
        XCTAssertEqual(nav.weekStart, Week.start(of: later))
    }
}

final class CookTimerItemTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private func item() -> CookTimers.Item {
        CookTimers.Item(label: "10 Min", recipeID: UUID(), recipeTitle: "Risotto", servings: 2, end: start.addingTimeInterval(600),
                        paused: 600, total: 600)
    }

    func testPauseAndResume() {
        var t = item()
        t.toggle(at: start.addingTimeInterval(100))
        XCTAssertNil(t.end)
        XCTAssertEqual(t.remaining(at: start.addingTimeInterval(9_999)), 500)
        t.toggle(at: start.addingTimeInterval(1_000))
        XCTAssertEqual(t.remaining(at: start.addingTimeInterval(1_000)), 500)
    }

    func testAddMinuteAfterEnd() {
        var t = item()
        let late = start.addingTimeInterval(700)
        XCTAssertTrue(t.isFinished(at: late))
        t.addMinute(at: late)
        XCTAssertEqual(t.remaining(at: late), 60)
        XCTAssertFalse(t.alerted)
    }

    /// Timer überstehen den Neustart; seit über einer Stunde abgelaufene verschwinden.
    func testStoredTimers() throws {
        let defaults = freshDefaults()
        defaults.set(try JSONEncoder().encode([item()]), forKey: CookTimers.storageKey)
        XCTAssertEqual(CookTimers.load(defaults: defaults, now: start).count, 1)
        XCTAssertEqual(CookTimers.load(defaults: defaults, now: start.addingTimeInterval(600 + 3_700)).count, 0)
    }
}

final class AppResetTests: XCTestCase {
    func testClearsSettingsButKeepsFreeCounter() {
        let defaults = freshDefaults()
        defaults.set(5, forKey: Prefs.householdKey)
        defaults.set(["mehl": "other"], forKey: Aisle.overridesKey)
        ImportAllowance.record(defaults: defaults)
        AppReset.clearDefaults(defaults)
        XCTAssertNil(defaults.object(forKey: Prefs.householdKey))
        XCTAssertNil(defaults.object(forKey: Aisle.overridesKey))
        XCTAssertEqual(ImportAllowance.used(defaults: defaults), 1)
    }
}

final class AisleOverrideTests: XCTestCase {
    func testOwnAisleWins() {
        let defaults = freshDefaults()
        XCTAssertEqual(Aisle.classify("Feta", defaults: defaults), .dairy)
        Aisle.assign("Feta", to: .other, defaults: defaults)
        XCTAssertEqual(Aisle.classify("Feta", defaults: defaults), .other)
    }
}

final class StepIngredientsTests: XCTestCase {
    private func found(_ step: String, _ lines: [String]) -> [String] {
        StepIngredients.find(lines.map { IngredientParser.parse($0) }, in: step).map(\.name)
    }

    func testShortWordsAndPlurals() {
        XCTAssertEqual(found("Vier Mulden formen, die Eier hineinschlagen.", ["4 Eier", "1 Zwiebel"]), ["Eier"])
        XCTAssertEqual(found("Mit einem Löffel umrühren.", ["1 Ei"]), [])
        XCTAssertEqual(found("Im Kreis rühren.", ["200 g Reis"]), [])
    }

    func testPackagingDoesNotCount() {
        XCTAssertEqual(found("Tomaten zugeben.", ["400 g Tomaten aus der Dose"]), ["Tomaten aus der Dose"])
        XCTAssertEqual(found("Die Dose öffnen.", ["400 g Tomaten aus der Dose"]), [])
    }

    func testCompoundIngredient() {
        XCTAssertEqual(found("Heiße Brühe angießen.", ["1 l Gemüsebrühe", "1 Zwiebel"]), ["Gemüsebrühe"])
        XCTAssertEqual(found("Butter schmelzen.", ["50 g Butter", "2 EL Erdnussbutter"]), ["Butter"])
    }

    /// Risotto, Shakshuka, Ofengemüse, Apfelkuchen: In jeder Sprache nennt jeder Schritt dieselben Zutaten (Stelle in der Liste).
    func testDemoStepsAgreeInEveryLanguage() throws {
        let expected: [String: [[Int]]] = [
            "risotto": [[0, 1, 6], [4], [3], [2], [5, 6]],
            "shakshuka": [[2, 3, 4], [5, 6], [1, 7, 8], [0], [9, 10]],
            "veg": [[], [4, 6, 7], [0], [5]],
            "apple": [[2, 3, 4], [1, 5, 6], [], [0, 7], []]
        ]
        for language in AppLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for (key, steps) in expected {
                func list(_ part: String) -> [String] {
                    bundle.localizedString(forKey: "demo.\(key).\(part)", value: nil, table: nil).components(separatedBy: "|")
                }
                let lines = list("ing").map { IngredientParser.parse($0) }
                let got = list("steps").map { step in
                    StepIngredients.find(lines, in: step).compactMap { hit in lines.firstIndex { $0.raw == hit.raw } }
                }
                XCTAssertEqual(got, steps, key + " " + language)
            }
        }
    }

    func testGerman() {
        XCTAssertEqual(found("Reis zugeben.", ["320 g Risottoreis", "1 Zwiebel"]), ["Risottoreis"])
        XCTAssertEqual(found("Knoblauch hacken, Eigelb und Eiweiß trennen.", ["2 Knoblauchzehen", "3 Eier"]), ["Knoblauchzehen", "Eier"])
        XCTAssertEqual(found("Mit Paprikapulver bestäuben.", ["1 rote Paprika", "1 TL Paprikapulver"]), ["Paprikapulver"])
        XCTAssertEqual(found("Paprika würfeln.", ["1 rote Paprika", "1 TL Paprikapulver"]), ["rote Paprika"])
        // Gegenproben
        XCTAssertEqual(found("Mit Buttermilch verrühren.", ["50 g Butter"]), [])
        XCTAssertEqual(found("Tomatenmark anrösten.", ["400 g Tomaten"]), [])
        XCTAssertEqual(found("Auf dem Blech im Ofen backen.", ["1 Pck. Backpulver"]), [])
        XCTAssertEqual(found("Feta zerbröseln.", ["200 g Fett", "200 g Feta"]), ["Feta"])
        XCTAssertEqual(found("Mit Wein ablöschen.", ["120 ml Weißwein", "2 EL Weißweinessig"]), ["Weißwein"])
    }

    func testEnglish() {
        XCTAssertEqual(found("Season with salt and pepper.", ["salt", "pepper", "1 red pepper"]), ["salt", "pepper"])
        XCTAssertEqual(found("Dice the pepper and onion.", ["salt", "pepper", "1 red pepper", "1 onion"]), ["red pepper", "onion"])
        XCTAssertEqual(found("Add olive oil and olives.", ["2 tbsp olive oil", "100 g black olives"]), ["olive oil", "black olives"])
        XCTAssertEqual(found("Add the peanut butter.", ["50 g butter", "2 tbsp peanut butter"]), ["peanut butter"])
        XCTAssertEqual(found("Cut the vegetables, line a baking tray.", ["500 ml vegetable stock", "1 tsp baking powder"]), [])
        XCTAssertEqual(found("Make the risotto creamy.", ["320 g risotto rice"]), [])
    }

    func testRomanceLanguages() {
        XCTAssertEqual(found("Hacher les olives. Saler.", ["100 g d’olives noires", "2 cs huile d’olive", "sel"]), ["olives noires", "sel"])
        XCTAssertEqual(found("Couper les légumes.", ["1 l de bouillon de légumes"]), [])
        XCTAssertEqual(found("Corta el pimiento.", ["1 pimiento rojo", "pimienta"]), ["pimiento rojo"])
        XCTAssertEqual(found("Pela las nueces y salpimienta.", ["1 nuez", "sal", "pimienta"]), ["nuez", "sal", "pimienta"])
        XCTAssertEqual(found("Cortar os limões.", ["1 limão", "1 lima"]), ["limão"])
        XCTAssertEqual(found("Rompi l’uovo, aggiungi sale agli angoli.", ["2 uova", "sale", "2 spicchi d’aglio"]), ["uova", "sale"])
        XCTAssertEqual(found("Taglia le pesche.", ["1 pesca", "200 g pesce"]), ["pesca"])
    }

    func testDutch() {
        XCTAssertEqual(found("Snijd de tomaat en de bonen.", ["2 tomaten", "1 boon", "200 g boter"]), ["tomaten", "boon"])
        XCTAssertEqual(found("Voeg de rijst toe.", ["200 g risottorijst", "1 kip"]), ["risottorijst"])
        XCTAssertEqual(found("Bak de kip.", ["1 zakje bakpoeder", "2 kippen"]), ["kippen"])
    }

    func testPolishCases() {
        XCTAssertEqual(found("Zeszklij cebulę na maśle, dodaj ryż.", ["320 g ryżu do risotto", "1 cebula", "40 g masła"]),
                       ["ryżu do risotto", "cebula", "masła"])
        XCTAssertEqual(found("Wlej białe wino, potem gorący bulion.", ["1 l bulionu warzywnego", "120 ml białego wina"]),
                       ["bulionu warzywnego", "białego wina"])
        XCTAssertEqual(found("Dodaj cukier, sól i czosnek.", ["150 g cukru", "1 szczypta soli", "2 ząbki czosnku"]), ["cukru", "soli", "czosnku"])
        XCTAssertEqual(found("Dodaj paprykę i cebulę.", ["1 czerwona papryka", "1 łyżeczka słodkiej papryki", "1 cebula"]),
                       ["czerwona papryka", "cebula"])
        // Gegenproben: Mohn ist kein Mehl, „piecz“ kein Backpulver, das fertige Risotto kein Reis.
        XCTAssertEqual(found("Wsyp mak.", ["200 g mąki", "50 g maku"]), ["maku"])
        XCTAssertEqual(found("Piecz, aż risotto będzie złote.", ["1 opakowanie proszku do pieczenia", "320 g ryżu do risotto"]), [])
    }

    func testAmountsInText() {
        XCTAssertTrue(StepAmounts.contains("In 10 g Butter anbraten."))
        XCTAssertFalse(StepAmounts.contains("18 Minuten bei 180 °C backen."))
    }
}

final class ImporterLinkTests: XCTestCase {
    func testHttpBecomesHttps() {
        XCTAssertEqual(Importer.secure(URL(string: "http://kochseite.de/a")!).absoluteString, "https://kochseite.de/a")
    }

    func testSamePage() {
        XCTAssertTrue(Importer.samePage("https://www.kochseite.de/risotto/?utm_source=x", "https://kochseite.de/risotto"))
        XCTAssertFalse(Importer.samePage("https://youtube.com/watch?v=1", "https://youtube.com/watch?v=2"))
        XCTAssertFalse(Importer.samePage("https://kochseite.de/a", "https://kochseite.de/b"))
    }
}

final class RecipeReaderDetailTests: XCTestCase {
    func testUnknownServingsAreFlagged() {
        XCTAssertFalse(RecipeReader.parseText("Pfannkuchen\n250 g Mehl\n3 Eier").servingsKnown)
        XCTAssertTrue(RecipeReader.parseText("Pfannkuchen\nFür 4 Personen\n250 g Mehl").servingsKnown)
    }

    func testWrappedLinesFromPhotoAreJoined() {
        let text = "Risotto\nZutaten\n300 g Reis\nZubereitung\nDen Reis mit der Brühe\naufgießen und rühren.\nServieren."
        let d = RecipeReader.parseText(text, wrapped: true)
        XCTAssertEqual(d.steps, ["Den Reis mit der Brühe aufgießen und rühren.", "Servieren."])
    }

    func testInlineIngredients() {
        XCTAssertEqual(RecipeReader.splitInline("200 g Mehl, 3 Eier, 1 Prise Salz"), ["200 g Mehl", "3 Eier", "1 Prise Salz"])
    }

    /// Der Beispieltext der Bildschirmfotos wird in jeder Sprache ganz gelesen und zeigt eine Rückfrage zum Glas.
    func testDemoText() {
        let d = RecipeReader.parseText(T("demo.review.text"))
        XCTAssertEqual(d.servings, 4)
        XCTAssertEqual(d.ingredients.count, 5)
        XCTAssertEqual(d.steps.count, 3)
        XCTAssertEqual(d.parsedIngredients.compactMap { ReviewQuestion.make(for: $0) }.count, 1)
    }
}

final class CountTextTests: XCTestCase {
    /// Einzahl und Mehrzahl sind verschieden, der Schlüssel selbst erscheint nie.
    func testOneAndMany() {
        XCTAssertNotEqual(TN("books.count", 1), TN("books.count", 2))
        XCTAssertFalse(TN("books.count", 1).contains("books."))
        XCTAssertTrue(TN("books.count", 1).contains("1"))
        XCTAssertFalse(TN("books.count", 1).contains("%"))
        XCTAssertTrue(TN("common.servings", 3).contains("3"))
    }

    func testAmountFollowsUnits() {
        XCTAssertEqual(IngredientFormat.amount(200, .g, units: .metric), "200 " + MeasureUnit.g.label)
        XCTAssertTrue(IngredientFormat.amount(500, .g, units: .us).contains(MeasureUnit.lb.label))
        XCTAssertEqual(IngredientFormat.amount(nil, nil, units: .metric), "")
    }
}

final class MehrzahlTests: XCTestCase {
    private func name(_ name: String, _ quantity: Double?, _ language: String, unit: MeasureUnit? = nil) -> String {
        Mehrzahl.name(name, quantity: quantity, unit: unit, language: language)
    }

    func testNameFollowsTheNumber() {
        XCTAssertEqual(name("Zwiebel", 2, "de"), "Zwiebeln")
        XCTAssertEqual(name("Zwiebeln", 1, "de"), "Zwiebel")
        XCTAssertEqual(name("Zwiebel, fein gewürfelt", 2, "de"), "Zwiebeln, fein gewürfelt")
        XCTAssertEqual(name("rote Zwiebel", 2, "de"), "rote Zwiebeln")
        XCTAssertEqual(name("Ei", 3, "de"), "Eier")
        XCTAssertEqual(name("tomato", 2, "en"), "tomatoes")
        XCTAssertEqual(name("oignon", 2, "fr"), "oignons")
        XCTAssertEqual(name("ui", 2, "nl"), "uien")
        XCTAssertEqual(name("cebula", 2, "pl"), "cebule")
        XCTAssertEqual(name("cebula", 5, "pl"), "cebul")
        XCTAssertEqual(name("cebula", 12, "pl"), "cebul")
        XCTAssertEqual(name("cebula", 22, "pl"), "cebule")
    }

    /// Was nicht sicher ist, bleibt stehen.
    func testUnknownStays() {
        XCTAssertEqual(name("rote Paprika", 2, "de"), "rote Paprika")
        XCTAssertEqual(name("kleiner Apfel", 2, "de"), "kleiner Apfel")
        XCTAssertEqual(name("poivron rouge", 2, "fr"), "poivron rouge")
        XCTAssertEqual(name("Zwiebel", 200, "de", unit: .g), "Zwiebel")
        XCTAssertEqual(name("Zwiebel", nil, "de"), "Zwiebel")
        XCTAssertEqual(name("cebula", 1.5, "pl"), "cebula")
    }
}

/// Bildwelt „Aufgeschnitten“: Form, Stückzahl, Größe und Reihenfolge kommen aus den echten Zutaten.
final class AuslageTests: XCTestCase {
    private func make(_ title: String, _ ingredients: [String], _ steps: [String] = []) -> [RezeptZutat] {
        Zutaten.make(title: title, ingredients: ingredients.map(IngredientParser.parse), steps: steps)
    }

    private func demo(_ key: String, _ language: String) throws -> [RezeptZutat] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try XCTUnwrap(Bundle(path: path))
        func text(_ part: String) -> String { bundle.localizedString(forKey: "demo.\(key).\(part)", value: nil, table: nil) }
        func list(_ part: String) -> [String] { text(part).components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) } }
        return make(text("title"), list("ing"), list("steps"))
    }

    private let risotto = ["320 g Risottoreis", "1 Zwiebel, fein gewürfelt", "2 Zitronen, Saft und Schale", "1 l Gemüsebrühe, heiß",
                           "120 ml Weißwein", "60 g Parmesan, gerieben", "40 g Butter"]

    func testSameFormInEveryLanguage() {
        for name in ["Tomaten", "tomatoes", "tomates", "pomodori", "tomaten", "pomidory", "Kirschtomaten"] {
            XCTAssertEqual(Zutaten.form(for: name), .tomate, name)
        }
        for name in ["Knoblauchzehen", "garlic", "gousses d’ail", "dientes de ajo", "aglio", "alho", "knoflook", "czosnku"] {
            XCTAssertEqual(Zutaten.form(for: name), .knoblauch, name)
        }
    }

    func testSimilarWordsStayApart() {
        XCTAssertEqual(Zutaten.form(for: "Olivenöl"), .oel)
        XCTAssertEqual(Zutaten.form(for: "oliwy z oliwek"), .oel)
        XCTAssertEqual(Zutaten.form(for: "schwarze Oliven"), .olive)
        XCTAssertEqual(Zutaten.form(for: "Paprikapulver"), .paprikapulver)
        XCTAssertEqual(Zutaten.form(for: "rote Paprika"), .paprika)
        XCTAssertEqual(Zutaten.form(for: "rote Zwiebeln"), .zwiebelRot)
        // „1 tsp paprika“ ist das Pulver.
        XCTAssertEqual(Zutaten.form(for: "paprika", unit: .tsp), .paprikapulver)
        XCTAssertEqual(Zutaten.form(for: "paprika", unit: nil), .paprika)
    }

    func testDemoFormsAgreeInEveryLanguage() throws {
        for key in ["risotto", "shakshuka", "veg", "apple", "bolognese"] {
            let german = try demo(key, "de").map(\.form)
            for language in AppLanguage.codes {
                XCTAssertEqual(try demo(key, language).map(\.form), german, key + " " + language)
            }
        }
    }

    /// Jedes Beispielrezept hat sein eigenes Zeichen, auch das erste Bild unterscheidet sich.
    func testSignsAreDifferent() throws {
        for language in AppLanguage.codes {
            let signs = try ["risotto", "shakshuka", "veg", "apple"].map { Zutaten.zeichen(try demo($0, language)) }
            XCTAssertEqual(Set(signs.compactMap(\.first)).count, signs.count, language)
            XCTAssertTrue(signs.allSatisfy { $0.count == 3 }, language)
            XCTAssertEqual(signs.compactMap(\.first), [.zitrone, .tomate, .feta, .apfel], language)
        }
        XCTAssertEqual(Zutaten.zeichen(make("Zitronen-Risotto", risotto)).first, .zitrone)
        XCTAssertTrue(Zutaten.zeichen([]).isEmpty)
    }

    func testPiecesMatchTheRecipe() {
        let list = make("Zitronen-Risotto", risotto)
        let once = Zutaten.teile(list)
        XCTAssertEqual(once.count, 8)
        XCTAssertEqual(once.filter { $0.form == .zitrone }.map(\.big), [true, true])
        XCTAssertEqual(once.filter(\.big).count, 2)
        XCTAssertEqual(Zutaten.teile(list, factor: 2).filter { $0.form == .zitrone }.count, 4)
        XCTAssertEqual(Set(once.map(\.id)).count, once.count)
    }

    /// Schritt 3 des Risottos: Zwiebel, Butter, Reis, Wein und Brühe sind dabei, also 5 von 7. In jeder Sprache.
    func testRisottoCountInEveryLanguage() throws {
        for language in AppLanguage.codes {
            let list = try demo("risotto", language)
            XCTAssertEqual((0..<5).map { Zutaten.included(list, through: $0) }, [3, 4, 5, 6, 7], language)
        }
    }

    /// Schlussbild: höchstens zwölf Teile, keines überdeckt ein anderes oder ragt auf den Tellerrand.
    func testPlateArrangement() {
        for count in 1...12 {
            let places = Zutaten.tellerPlaetze(count)
            XCTAssertEqual(places.count, count)
            for (index, rect) in places.enumerated() {
                XCTAssertLessThan(hypot(rect.midX - 0.5, rect.midY - 0.5) + rect.width / 2, 0.44, "\(count)")
                for other in places.dropFirst(index + 1) {
                    XCTAssertGreaterThan(hypot(rect.midX - other.midX, rect.midY - other.midY), rect.width, "\(count)")
                }
            }
        }
        XCTAssertTrue(Zutaten.tellerPlaetze(0).isEmpty)
        let list = make("Zitronen-Risotto", risotto)
        XCTAssertEqual(Zutaten.angerichtet(list).count, 8)
        XCTAssertEqual(Zutaten.angerichtet(list).first?.form, .zitrone)
        XCTAssertEqual(Zutaten.angerichtet(list, factor: 6).count, 7)
        XCTAssertTrue(Zutaten.teile(list, even: true).allSatisfy { !$0.big })
    }

    /// Mit jedem Schritt kommen Zutaten dazu; am Ende sind alle dabei.
    func testIngredientsFollowTheSteps() {
        let list = make("", ["320 g Reis", "1 Zwiebel", "40 g Butter"], ["Zwiebel dünsten.", "Reis zugeben.", "Butter unterrühren."])
        XCTAssertEqual(list.map(\.firstStep), [1, 0, 2])
        XCTAssertEqual((0..<3).map { Zutaten.included(list, through: $0) }, [1, 2, 3])
    }

    func testLayoutFillsTheWidthWithoutOverlap() {
        let width: CGFloat = 353
        for bigs in 0...2 {
            for count in max(1, bigs)...20 {
                let placed = Zutaten.place((0..<count).map { $0 < bigs }, width: width, maxHeight: width * 0.66, minColumns: 5)
                XCTAssertEqual(placed.rects.count, count)
                XCTAssertLessThanOrEqual(placed.height, width * 0.66 + 0.5)
                for (index, rect) in placed.rects.enumerated() {
                    XCTAssertGreaterThan(rect.width, 0)
                    XCTAssertGreaterThanOrEqual(rect.minX, -0.5)
                    XCTAssertLessThanOrEqual(rect.maxX, width + 0.5, "\(bigs) von \(count)")
                    XCTAssertLessThanOrEqual(rect.maxY, placed.height + 0.5)
                    for other in placed.rects.dropFirst(index + 1) {
                        let cut = rect.insetBy(dx: 0.5, dy: 0.5).intersection(other.insetBy(dx: 0.5, dy: 0.5))
                        XCTAssertTrue(cut.isNull || cut.isEmpty, "\(bigs) von \(count)")
                    }
                }
            }
        }
    }

    /// Der Balken über der Einkaufsliste: leer, anteilig, voll, nie darüber hinaus.
    func testProgressShare() {
        XCTAssertEqual(FortschrittBalken.share(done: 0, total: 0), 0)
        XCTAssertEqual(FortschrittBalken.share(done: 0, total: 8), 0)
        XCTAssertEqual(FortschrittBalken.share(done: 6, total: 8), 0.75, accuracy: 0.001)
        XCTAssertEqual(FortschrittBalken.share(done: 9, total: 8), 1)
    }

    /// Großes Bild: Die Hauptzutat ist an genau einer Seite angeschnitten, alles andere steht ganz im Bild und ist deutlich kleiner.
    @MainActor
    func testCompositionStaysInTheFrame() throws {
        for key in ["risotto", "shakshuka", "veg", "apple", "bolognese"] {
            for language in AppLanguage.codes {
                let forms = Stillleben.forms(try demo(key, language))
                XCTAssertTrue((2...7).contains(forms.count), key + " " + language)
                let picture = Stillleben.place(forms, outline: { ZutatCache.outline($0) })
                XCTAssertEqual(picture.pieces.count, forms.count)
                func box(_ piece: Stillleben.Stueck) -> CGRect {
                    let outline = ZutatCache.outline(piece.form), scale = piece.field.width / 100
                    return CGRect(x: piece.field.minX + outline.minX * scale, y: piece.field.minY + outline.minY * scale,
                                  width: outline.width * scale, height: outline.height * scale)
                }
                let main = box(picture.pieces[0])
                let outside = (picture.isLeft ? -main.minX : main.maxX - 1) / main.width
                XCTAssertTrue((0.19...0.29).contains(outside), "\(key) \(language) \(outside)")
                XCTAssertGreaterThanOrEqual(main.minY, -0.001)
                for piece in picture.pieces.dropFirst() {
                    let area = box(piece)
                    XCTAssertGreaterThan(area.minX, 0.04, "\(piece.form)")
                    XCTAssertLessThan(area.maxX, 0.98, "\(piece.form)")
                    XCTAssertLessThanOrEqual(area.maxY, Stillleben.ratio)
                    XCTAssertLessThan(max(area.width, area.height), max(main.width, main.height) * 0.6)
                }
            }
        }
    }

    /// Fest je Rezept (kein Zufall je App-Start), klein dieselbe Anordnung wie groß, verschiedene Rezepte verschieden.
    @MainActor
    func testCompositionIsStable() throws {
        let forms = Stillleben.forms(make("Zitronen-Risotto", risotto))
        XCTAssertEqual(forms.prefix(3), [.zitrone, .zitroneGanz, .reis])
        let large = Stillleben.place(forms, outline: { ZutatCache.outline($0) })
        let small = Stillleben.place(forms, companions: 4, outline: { ZutatCache.outline($0) })
        XCTAssertEqual(small.isLeft, large.isLeft)
        XCTAssertEqual(small.pieces.count, 5)
        XCTAssertTrue(small.pieces.allSatisfy { large.pieces.contains($0) })
        XCTAssertGreaterThan(Set(try ["risotto", "shakshuka", "veg", "apple"].map { Stillleben.variant(Stillleben.forms(try demo($0, "de"))) }).count, 2)
        XCTAssertTrue(Stillleben.place([], outline: { _ in .zero }).pieces.isEmpty)
        XCTAssertEqual(Stillleben.forms(make("", ["300 g Reis"])), [.reis])
    }

    /// Kein Wort steht allein in der letzten Zeile.
    func testLastWordsStayTogether() {
        XCTAssertEqual("Jederzeit kündbar, spätestens 24 Stunden vor Ablauf.".ohneWaise,
                       "Jederzeit kündbar, spätestens 24 Stunden\u{00A0}vor\u{00A0}Ablauf.")
        XCTAssertEqual("Kurz".ohneWaise, "Kurz")
        XCTAssertEqual("".ohneWaise, "")
    }

    /// Das Beispielrezept mit Foto bringt sein Bild mit.
    func testDemoPhotoIsBundled() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "demo-bolognese", withExtension: "jpg"))
        XCTAssertNotNil(UIImage(data: try Data(contentsOf: url)))
    }

    /// Jede Zeichnung lässt sich lesen und bleibt in ihrem Feld.
    func testEveryDrawingIsReadable() {
        for form in ZutatForm.allCases {
            XCTAssertFalse(form.parts.isEmpty, form.rawValue)
            for part in form.parts {
                let box = ZutatPfad.path(part.path).boundingRect
                XCTAssertFalse(box.isNull || (box.width == 0 && box.height == 0), form.rawValue)
                XCTAssertTrue(CGRect(x: -6, y: -6, width: 112, height: 112).contains(box), "\(form.rawValue) \(box)")
            }
        }
    }
}

final class MissingTests: XCTestCase {
    private func row(_ parts: [(String, Double)], had: Double?, state: ShoppingProgress.Row.State = .open) -> ShoppingProgress.Row {
        let line = ShoppingLine(id: UUID().uuidString, name: "Zwiebel", quantity: parts.map(\.1).reduce(0, +), unit: nil,
                                recipes: parts.map(\.0), unmerged: [], aisle: .produce,
                                parts: parts.map { ShoppingPart(recipe: $0.0, quantity: $0.1) })
        return ShoppingProgress.Row(line: line, full: line, state: state, had: had)
    }

    /// Eine von drei Zwiebeln ist da: Für das Risotto (1) reicht das, für die Shakshuka (2) morgen nicht.
    func testOnlyCountsWhatThisRecipeStillNeeds() {
        let rows = [row([("Risotto", 1), ("Shakshuka", 2)], had: 1), row([("Risotto", 1)], had: nil, state: .checked), row([("Shakshuka", 4)], had: nil)]
        XCTAssertEqual(ShoppingProgress.missing(rows, for: "Risotto"), 0)
        XCTAssertEqual(ShoppingProgress.missing(rows, for: "Shakshuka"), 2)
        // War die Zwiebel für ein früheres Gericht gedacht, fehlt sie heute.
        XCTAssertEqual(ShoppingProgress.missing([row([("Suppe", 1), ("Risotto", 1)], had: 1)], for: "Risotto", before: ["Suppe"]), 1)
        XCTAssertEqual(ShoppingProgress.missing([row([("Risotto", 2)], had: nil)], for: "Risotto"), 1)
    }
}

final class PhotoTests: XCTestCase {
    /// Eigene Fotos werden verkleinert abgelegt; ein kaputtes Bild wird abgelehnt.
    func testPhotoIsShrunk() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let large = UIGraphicsImageRenderer(size: CGSize(width: 2400, height: 1600), format: format).image { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2400, height: 1600))
        }
        let data = try XCTUnwrap(RezeptFoto.prepared(try XCTUnwrap(large.pngData())))
        let image = try XCTUnwrap(UIImage(data: data))
        XCTAssertEqual(max(image.size.width, image.size.height), 1200, accuracy: 1)
        XCTAssertNil(RezeptFoto.prepared(Data([1, 2, 3])))
        let recipe = SavedRecipe(draft: RecipeDraft())
        XCTAssertNil(recipe.photo)
        recipe.imageData = data
        XCTAssertNotNil(recipe.photo)
    }
}

final class RedesignTests: XCTestCase {
    /// „Von wem?“ geht beim Speichern und Bearbeiten nicht verloren.
    func testPersonSurvivesSavingAndEditing() {
        var draft = RecipeDraft()
        draft.title = "Apfelkuchen"
        draft.person = " Oma "
        let recipe = SavedRecipe(draft: draft)
        XCTAssertEqual(recipe.person, "Oma")
        XCTAssertEqual(recipe.draft.person, "Oma")
        XCTAssertTrue(recipe.originShort.contains("Oma"))
        draft.person = ""
        recipe.apply(draft)
        XCTAssertEqual(recipe.person, "")
    }

    /// Kurze Schritte groß, lange kleiner, nie unter 28 pt.
    @MainActor
    func testStepTextShrinksWithLength() {
        let sizes = [20, 80, 130, 200, 600].map { CookModeView.stepSize(String(repeating: "a", count: $0)) }
        XCTAssertEqual(sizes, sizes.sorted(by: >))
        XCTAssertGreaterThanOrEqual(sizes.last ?? 0, 28)
    }

    func testDemoDaysStayInTheWeek() {
        XCTAssertEqual(DemoData.slot(today: 0, offset: -1), 6)
        XCTAssertEqual(DemoData.slot(today: 5, offset: 3), 1)
        XCTAssertEqual(DemoData.slot(today: 3, offset: 0), 3)
    }

    @MainActor
    func testMonthlyShareAndChargeDay() {
        XCTAssertEqual(PlusPlan.monthlyShare(of: 36), 3)
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: start, to: PlusPlan.chargeDay(after: 7, from: start)).day, 7)
    }
}
