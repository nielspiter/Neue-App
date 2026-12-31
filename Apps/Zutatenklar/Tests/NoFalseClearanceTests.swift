import SwiftData
import XCTest
@testable import Zutatenklar

/// Keine falsche Entwarnung: Vanilleextrakt (Alkohol) bei halal und Karmin bei vegan erscheinen nie als „nichts Fragliches“.
@MainActor
final class NoFalseClearanceTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)

    private let vanilla = ["Vanilleextrakt", "Bourbon-Vanille-Extrakt", "natürlicher Vanille Extrakt", "Vanilla extract", "natural vanilla extracts",
                           "extrait naturel de vanille", "extracto natural de vainilla", "estratto naturale di vaniglia",
                           "extrato natural de baunilha", "natuurlijk vanille-extract", "naturalny ekstrakt waniliowy",
                           "Vanilleextrakt (Wasser, Alkohol)"]
    private let carmine = ["Echtes Karmin", "Karmin", "Cochenille", "E120", "E 120", "carmine", "cochineal", "carmin", "carmín", "cochinilla",
                           "carminio", "cocciniglia", "carmim", "cochonilha", "karmijn", "koszenila"]

    private func item(_ printed: String, e: String = "", source: Source = .unknown, stated: Bool = false, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: e, source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient]) -> LabelReading {
        LabelReading(isIngredientList: true, readable: .full, product: ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                     rawText: "", ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func verdict(_ ingredient: ReadIngredient, _ diet: Diet, _ strictness: Strictness = .normal) -> Verdict {
        Rules.evaluate(ingredient, override: nil, diet: diet, strictness: strictness).verdict
    }

    private func results(_ printed: [String], _ profile: DietProfile) -> [IngredientResult] {
        Rules.results(for: reading(printed.map { item($0) }), overrides: [:], profile: profile)
    }

    // MARK: Vanilleextrakt

    func testVanillaExtractIsNeverClearedForHalal() {
        for name in vanilla {
            XCTAssertEqual(verdict(item(name), .halal), .unclear, name)
            XCTAssertEqual(verdict(item(name), .halal, .strict), .conflicts, name)
            // „Pflanzlich“ klärt die Herkunft, nicht den Alkohol.
            XCTAssertEqual(verdict(item(name, source: .plant, stated: true), .halal), .unclear, name)
            XCTAssertNotEqual(verdict(item(name, source: .plant, stated: true, alcohol: true), .halal), .fits, name)
            XCTAssertNotEqual(verdict(item(name, source: .unknown, alcohol: true), .halal), .fits, name)
        }
    }

    func testProductWithVanillaExtractIsUnclear() {
        let list = reading(["Joghurt", "Zucker", "Vanilleextrakt"].map { item($0) })
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: halal), .unclear)
        XCTAssertFalse(MakerQuestion.uniqueQuestions(results(["Vanilleextrakt"], halal)).isEmpty, "der Hersteller kann es klären")
    }

    func testAnswerFromTheMakerClearsVanillaOnlyWithoutAlcohol() {
        let extract = item("Vanilleextrakt")
        let free = Rules.evaluate(extract, override: Override(source: .plant, alcoholFree: true), diet: .halal, strictness: .normal)
        XCTAssertEqual(free.verdict, .fits)
        let open = Rules.evaluate(extract, override: Override(source: .plant, alcoholFree: false), diet: .halal, strictness: .normal)
        XCTAssertEqual(open.verdict, .unclear, "Alkohol nicht ausgeschlossen: bleibt fraglich")
    }

    func testStatedAlcoholIsNeverCleared() {
        for name in ["Aroma (mit Alkohol)", "Aroma (enthält Alkohol)"] {
            XCTAssertEqual(verdict(item(name), .halal), .unclear, name)
            XCTAssertEqual(verdict(item(name), .halal, .strict), .conflicts, name)
        }
        XCTAssertEqual(verdict(item("Zucker", source: .plant, stated: true, alcohol: true), .halal), .unclear)
    }

    // MARK: Karmin

    func testCarmineNeverFitsVegan() {
        for name in carmine {
            for strictness in Strictness.allCases {
                XCTAssertEqual(verdict(item(name), .vegan, strictness), .conflicts, name)
                XCTAssertEqual(verdict(item(name), .vegetarian, strictness), .conflicts, name)
                // Auch wenn die KI „pflanzlich“ liest.
                XCTAssertEqual(verdict(item(name, source: .plant, stated: true), .vegan, strictness), .conflicts, name)
            }
            XCTAssertNotEqual(verdict(item(name), .halal), .fits, name)
        }
        // Die E-Nummer reicht.
        XCTAssertEqual(verdict(item("Farbstoff", e: "E120", source: .plant, stated: true), .vegan), .conflicts)
        XCTAssertEqual(Rules.status(reading([item("Zucker"), item("Echtes Karmin")]), overrides: [:], profile: vegan), .conflicts)
    }

    func testNoOwnChoiceClearsCarmineForVegan() {
        let v = Rules.evaluate(item("Echtes Karmin"), override: nil, diet: .vegan, strictness: .normal, topics: [.insect: .acceptable])
        XCTAssertEqual(v.verdict, .conflicts)
    }

    // MARK: Wort in der Lücke und Fragen

    func testWordInTheStroke() {
        let list = results(["Gelatine", "Echtes Karmin", "Zucker", "Schweinefleisch"], halal)
        XCTAssertEqual(list.map(\.field), [T("mark.origin"), T("mark.disputed"), nil, nil])
        let own = Rules.results(for: reading([item("Gelatine")]), overrides: [Rules.key(item("Gelatine")): Override(source: .beef, alcoholFree: true)],
                                profile: halal)
        XCTAssertEqual(own[0].field, Source.beef.title, "die eigene Angabe steht dabei")
    }

    func testQuestionsToTheMaker() {
        let list = results(["Gelatine", "Echtes Karmin", "Gelatine"], halal)
        let items = MakerQuestion.items(list)
        XCTAssertEqual(items.count, 2, "eine Frage zur Gelatine, eine zum Zertifikat, keine zu Karmin")
        XCTAssertEqual(items.last?.text, T("ask.seal", Diet.halal.title))
        XCTAssertFalse(items.last?.text.contains(Diet.kosher.title) ?? true)
        XCTAssertTrue(MakerQuestion.items([]).isEmpty)
        XCTAssertEqual([1, 2, 3, 4].map(MakerQuestion.title), [T("ask.title.one"), T("ask.title.two"), T("ask.title.three"), T("ask.title.many")])
    }

    // MARK: Teile einer Zutat

    func testOnlyTheMeatInTheSalamiIsMarked() {
        let salami = results(["Salami (Schweinefleisch, Speck, Salz)"], halal)
        XCTAssertEqual(salami[0].worst, .conflicts)
        let words = MarkedWord.split(salami)
        XCTAssertEqual(words.filter(\.marked).map(\.text), ["Salami", "Schweinefleisch", "Speck"])
        XCTAssertEqual(words.last?.text, "Salz")
        XCTAssertEqual(words.last?.tail, ").")
        // Ohne Klammer immer die ganze Zutat.
        XCTAssertTrue(MarkedWord.split(results(["Mono- und Diglyceride von Speisefettsäuren"], halal)).allSatisfy(\.marked))
    }

    func testPrintedWordSplitsBracketsAndCommas() {
        let words = PrintedWord.split("Salami (Speck, Salz)")
        XCTAssertEqual(words.map(\.text), ["Salami", "Speck", "Salz"])
        XCTAssertEqual(words.map(\.lead), ["", "(", ""])
        XCTAssertEqual(words.map(\.trail), ["", ",", ")"])
        XCTAssertEqual(words.map(\.segment), [0, 1, 2])
        XCTAssertTrue(PrintedWord.split("").isEmpty)
    }

    // MARK: Leuchtstift

    func testShortFormShowsTheWorstFirstAndCountsTheRest() {
        let list = results(["Zucker", "Gelatine", "Salz", "Schweinefleisch"], halal)
        let pick = MarkedShort.pick(list, budget: 60)
        XCTAssertEqual(pick.items.prefix(2).map(\.ingredient.printed), ["Schweinefleisch", "Gelatine"])
        XCTAssertEqual(pick.items.count + pick.rest, list.count)
        XCTAssertEqual(MarkedShort.pick([]).items.count, 0)
    }

    func testStrokeIsOneShapePerLine() {
        let rows = StrokeRow.rows([
            (run: 1, verdict: .unclear, rect: CGRect(x: 0, y: 0, width: 40, height: 20)),
            (run: 1, verdict: .unclear, rect: CGRect(x: 50, y: 0, width: 40, height: 20)),
            (run: 1, verdict: .unclear, rect: CGRect(x: 0, y: 40, width: 30, height: 20)),
            (run: 2, verdict: .conflicts, rect: CGRect(x: 60, y: 40, width: 30, height: 20))
        ], em: 20)
        XCTAssertEqual(rows.map(\.run), [1, 1, 2])
        XCTAssertGreaterThan(rows[0].rect.width, 90)
    }

    func testSentenceKeepsPunctuationOutsideTheStroke() {
        let words = MarkedWord.sentence("Woher kommt „Gelatine“?", mark: "gelatine")
        XCTAssertEqual(words.map(\.text), ["Woher", "kommt", "Gelatine"])
        XCTAssertEqual(words.map(\.marked), [false, false, true])
        XCTAssertEqual(words.last?.lead, "„")
        XCTAssertEqual(words.last?.tail, "“?")
        XCTAssertFalse(MarkedWord.sentence("Ohne Strich", mark: nil).contains(where: \.marked))
    }

    // MARK: Start, Einstieg, Lexikon

    func testBigSpotOnTheHomeScreen() {
        let asked = Check(reading: reading([item("Mono- und Diglyceride", e: "E471"), item("Gelatine")]), photo: nil)
        asked.askedMakerAt = .now
        let other = Check(reading: reading([item("Zucker")]), photo: nil)
        guard case .question(let check, let big) = HomeSpot.pick([other, asked], profile: halal) else { return XCTFail("offene Frage zuerst") }
        XCTAssertTrue(check === asked)
        XCTAssertEqual(big.ingredient.printed, "Gelatine")
        asked.makerAnswered = true
        XCTAssertEqual(HomeSpot.pick([other, asked], profile: halal), .latest(other))
        XCTAssertEqual(HomeSpot.pick([], profile: halal), .example)
    }

    func testAskedWording() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 1)))
        func asked(_ hours: Double) -> String { HomeWording.asked(now.addingTimeInterval(-hours * 3600), now: now, calendar: calendar) }
        XCTAssertEqual(asked(0.5), T("home.asked.today"))
        XCTAssertEqual(asked(2), T("home.asked.yesterday"), "gestern zählt nach Kalendertag")
        XCTAssertEqual(asked(72), T("home.asked.days", 3))
    }

    func testIntroOnlyBeforeTheFirstQuestion() {
        XCTAssertTrue(IntroView.isDue(stage: 0, seen: false))
        XCTAssertFalse(IntroView.isDue(stage: 0, seen: true))
        XCTAssertFalse(IntroView.isDue(stage: 1, seen: false), "wer schon weiter ist, sieht sie nie")
    }

    func testIntroExampleComesFromTheRules() throws {
        let list = Rules.results(for: try XCTUnwrap(DemoData.reading()), overrides: [:], profile: IntroView.exampleProfile)
        let main = try XCTUnwrap(HomeSpot.bigItem(list))
        XCTAssertEqual(main.entry?.id, "e441")
        let others = IntroView.others(list, besides: main)
        XCTAssertEqual(others.count, 4)
        XCTAssertEqual(others.last?.entry?.id, "e120")
    }

    func testLexiconRowMark() throws {
        func mark(_ id: String, _ profile: DietProfile) throws -> (verdict: Verdict, field: String?) {
            LexiconRow.mark(try XCTUnwrap(Lexicon.shared.entries.first { $0.id == id }), profile: profile)
        }
        XCTAssertEqual(try mark("e441", halal).field, T("mark.origin"))
        XCTAssertEqual(try mark("e120", halal).field, T("mark.disputed"))
        XCTAssertEqual(try mark("vanillaextract", halal).verdict, .unclear)
        XCTAssertEqual(try mark("e120", vegan).verdict, .conflicts)
        XCTAssertNil(try mark("e120", vegan).field)
    }

    // MARK: Beispiele

    func testExamplesExistInAllLanguagesWithTheSameResult() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoIngredients", withExtension: "json"))
        let all = try JSONDecoder().decode([String: [String: [String]]].self, from: Data(contentsOf: url))
        let expected: [String: CheckStatus] = ["muesli": .fits, "kekse": .fits, "joghurt": .unclear, "pizza": .conflicts,
                                               "riegel": .unclear, "bruehe": .fits]
        for language in AppLanguageChoice.supported {
            let lists = try XCTUnwrap(all[language], language)
            XCTAssertEqual(Set(lists.keys), Set(expected.keys), language)
            for (key, status) in expected {
                let ingredients = try XCTUnwrap(lists[key]).map { DemoData.guess($0) }
                XCTAssertEqual(Rules.status(reading(ingredients), overrides: [:], profile: halal), status, "\(language) \(key)")
            }
        }
    }

    func testSeedReplacesWhatIsThere() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let demo = try XCTUnwrap(DemoData.reading())
        ScreenshotSupport.seed(context: context, demo: demo)
        ScreenshotSupport.seed(context: context, demo: demo)
        let checks = try context.fetch(FetchDescriptor<Check>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
        XCTAssertEqual(checks.count, ScreenshotSupport.samples.count)
        XCTAssertEqual(checks.first?.productName, DemoData.title("fruchtgummi"))
        guard case .question = HomeSpot.pick(checks, profile: halal) else { return XCTFail("Start zeigt die offene Frage") }
    }

    // MARK: Bezahlseite

    func testPaywallTermsNameDayAndPrice() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12)))
        let year = ListintaPaywall.Offer(id: "y", yearly: true, price: "19,99 €", perMonth: "1,67 €", trialDays: 7)
        XCTAssertTrue(year.terms(now: now).contains("27"))
        XCTAssertTrue(year.renewalLine.contains("19,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(year.renewalLine, T("paywall.renewsLine"))
        XCTAssertTrue(year.terms(now: now).contains("19,99 €"))
        let plain = ListintaPaywall.Offer(id: "m", yearly: false, price: "2,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(plain.terms(now: now), T("paywall.plain.month", "2,99 €"))
    }
}
