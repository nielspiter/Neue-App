import XCTest
import SwiftData
import PhotoCore
@testable import Spurenfrei

/// Was die Seiten zeigen: Ergebnis, gelesene Liste, Produkte, Karte, Bezahlseite, Krümel.
final class PagesTests: XCTestCase {
    private func analysis(_ ingredients: [String], traces: String = "", kind: CheckKind = .label, readable: Readability = .full,
                          findings: [Finding] = [], dishes: [MenuDish] = [], name: String = "Test") -> AllergenAnalysis {
        AllergenAnalysis(isFood: true, kind: kind, product: ProductInfo(name: name, brand: ""), listReadable: readable, labelLanguage: "de",
                         ingredients: ingredients.map { Ingredient(text: $0, translation: "") }, findings: findings,
                         tracesOriginal: traces, tracesStatement: traces, dishes: dishes, note: "", tip: "")
    }

    private func page(_ analysis: AllergenAnalysis, _ profile: AllergyProfile) -> ReportPage {
        ReportPage(AllergenCheck.verdict(for: analysis, profile: profile), profile: profile)
    }

    // MARK: Welche Seite

    func testEmptyProfileNeverLooksLikeNothingFound() {
        XCTAssertEqual(page(analysis(["Zucker"]), AllergyProfile(allergens: [])), .noProfile)
        XCTAssertEqual(page(analysis(["Haselnüsse"]), AllergyProfile(allergens: [])), .noProfile)
    }

    func testWhitePageOnlyForFullyReadPack() {
        let profile = AllergyProfile(allergens: [.fish], custom: ["Kiwi"], severity: .severe)
        XCTAssertEqual(page(analysis(["Zucker"]), profile), .nothingFound)
        XCTAssertEqual(page(analysis(["Zucker"], readable: .partial), profile), .unclear)
        XCTAssertEqual(page(analysis([], kind: .dish, readable: .partial), profile), .unclear)
        XCTAssertEqual(page(analysis(["Zucker"], kind: .dish), profile), .unclear)
        let dish = MenuDish(name: "Salat", allergens: [], note: "")
        XCTAssertEqual(page(analysis([], kind: .menu, readable: .full, dishes: [dish]), profile), .unclear)
    }

    func testTracesDependOnSeverityAndReading() {
        let traces = "Kann Spuren von Erdnüssen enthalten."
        let severe = AllergyProfile(allergens: [.peanuts], severity: .severe)
        let mild = AllergyProfile(allergens: [.peanuts], severity: .allergy)
        XCTAssertEqual(page(analysis(["Zucker"], traces: traces), severe), .notForYou)
        XCTAssertEqual(page(analysis(["Zucker"], traces: traces), mild), .tracesOnly)
        XCTAssertEqual(page(analysis(["Zucker"], traces: traces, readable: .partial), mild), .unclear)
        XCTAssertEqual(page(analysis(["Zucker"], traces: traces, readable: .partial), severe), .notForYou)
    }

    func testSignNeverHidesAHit() {
        func sign(_ read: AllergenAnalysis, _ profile: AllergyProfile) -> ProductSign? {
            let verdict = AllergenCheck.verdict(for: read, profile: profile)
            return ProductSign(page: ReportPage(verdict, profile: profile), verdict: verdict)
        }
        let profile = AllergyProfile(allergens: [.nuts, .peanuts])
        let traces = "Kann Spuren von Erdnüssen enthalten."
        XCTAssertNil(sign(analysis(["Haselnüsse"]), AllergyProfile(allergens: [])))
        XCTAssertEqual(sign(analysis(["Haselnüsse"]), profile), .contains(traces: false))
        XCTAssertEqual(sign(analysis(["Haselnüsse"], traces: traces, readable: .partial), profile), .contains(traces: true))
        XCTAssertEqual(sign(analysis(["Zucker"], traces: traces, readable: .partial), profile), .traces)
        XCTAssertEqual(sign(analysis(["Zucker"]), profile), .searched)
        XCTAssertEqual(sign(analysis(["Zucker"], readable: .partial), profile), .unread)
        XCTAssertEqual(sign(analysis([], kind: .dish, readable: .partial), profile), .ask)
    }

    // MARK: Große Wörter

    func testFoundWordsComeFromThePack() {
        let read = analysis(["Haselnüsse (8 %)", "Fruchtmischung (Erdbeere, Kiwi)", "Süßmolkenpulver"], traces: "Kann Spuren von Sesam enthalten.")
        let profile = AllergyProfile(allergens: [.nuts, .milk, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: read, profile: profile)
        let words = Dictionary(uniqueKeysWithValues: FoundWord.list(verdict.hits, in: read).map { ($0.id, $0) })
        XCTAssertEqual(words["nuts"]?.word, "Haselnüsse")
        XCTAssertEqual(words["milk"]?.word, "Süßmolkenpulver")
        XCTAssertEqual(words["milk"]?.belongsTo, Allergen.milk.short)
        XCTAssertEqual(words["custom:kiwi"]?.word, "Kiwi")
        XCTAssertNil(words["custom:kiwi"]?.belongsTo)
        XCTAssertEqual(words["sesame"]?.word, Allergen.sesame.short)
    }

    func testCompoundIngredientShowsTheAllergen() {
        let read = analysis(["Füllung (Zucker, Haselnüsse, Kakao)"])
        XCTAssertNil(FoundWord.printedWord(for: .nuts, in: read))
        let verdict = AllergenCheck.verdict(for: read, profile: AllergyProfile(allergens: [.nuts]))
        XCTAssertEqual(FoundWord.list(verdict.hits, in: read).map(\.word), [Allergen.nuts.short])
    }

    func testAmountsAreRemoved() {
        XCTAssertEqual(FoundWord.withoutAmount("Haselnüsse (8 %)"), "Haselnüsse")
        XCTAssertEqual(FoundWord.withoutAmount("12,5% Sesam"), "Sesam")
        XCTAssertEqual(FoundWord.withoutAmount("Vollmilchpulver"), "Vollmilchpulver")
    }

    func testChangesAreNotedAtTheWord() {
        let old = analysis(["Haselnüsse"], traces: "Kann Spuren von Sesam enthalten.")
        let new = analysis(["Haselnüsse", "Sesam", "Kiwi"])
        let profile = AllergyProfile(allergens: [.nuts, .sesame], custom: ["Kiwi"])
        let changes = ShelfInsights.changes(from: old, to: new, custom: profile.custom)
        let verdict = AllergenCheck.verdict(for: new, profile: profile)
        let words = FoundWord.list(verdict.hits, in: new, changes: changes, since: "27. August")
        XCTAssertNil(words.first { $0.id == "nuts" }?.change)
        XCTAssertEqual(words.first { $0.id == "custom:kiwi" }?.change, T("report.new", "27. August"))
        XCTAssertEqual(words.first { $0.id == "sesame" }?.change, T("report.before", FindingStatus.traces.title))
    }

    func testIngredientNotes() {
        let read = analysis(["Haselnüsse", "Emulgator: Lecithine", "Weizenmehl", "Kiwi", "Zucker"])
        let notes = IngredientNote.list(read, profile: AllergyProfile(allergens: [.nuts, .soy], custom: ["Kiwi"]))
        XCTAssertEqual(notes[0].own, [T("list.belongs", Allergen.nuts.short)])
        XCTAssertTrue(notes[1].own.isEmpty)
        XCTAssertEqual(notes[1].possible, [T("list.maybe", Allergen.soy.short)])
        XCTAssertEqual(notes[2].others, [Allergen.gluten.short])
        XCTAssertEqual(notes[3].own, [T("list.entry", "Kiwi")])
        XCTAssertTrue(notes[4].own.isEmpty && notes[4].possible.isEmpty && notes[4].others.isEmpty)
    }

    // MARK: Produkte

    @MainActor
    func testShelfGroupsShowEachProductOnce() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ analysis: AllergenAnalysis, daysAgo: Int) -> Check {
            let check = Check(analysis: analysis, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let profile = AllergyProfile(allergens: [.nuts, .sesame])
        let old = check(analysis(["Zucker"], name: "Müsli"), daysAgo: 120)
        let new = check(analysis(["Haselnüsse"], name: "Müsli"), daysAgo: 0)
        let cracker = check(analysis(["Sesam"], name: "Cracker"), daysAgo: 130)
        let pesto = check(analysis(["Basilikum"], traces: "Kann Spuren von Nüssen, Sesam enthalten.", name: "Pesto"), daysAgo: 3)
        let dish = check(analysis([], kind: .dish, readable: .partial, name: "Pad Thai"), daysAgo: 5)
        let cookies = check(analysis(["Zucker"], name: "Kekse"), daysAgo: 2)
        cookies.toggleFavorite(for: Person.meID)
        let all = [old, new, cracker, pesto, dish, cookies]

        let sections = ShelfSection.build(all, profile: profile, personID: Person.meID)
        XCTAssertEqual(sections.map(\.group), [.contains, .traces, .unclear, .nothing])
        XCTAssertEqual(sections[0].items.map(\.check.productName), ["Müsli", "Cracker"])
        XCTAssertTrue(sections[0].items[0].check === new)
        XCTAssertEqual(sections[0].items.map(\.isDue), [false, true])
        XCTAssertEqual(ShelfInsights.earlier(than: new, in: all).count, 1)
        XCTAssertTrue(ShelfInsights.earlier(than: old, in: all).isEmpty)

        let saved = ShelfSection.build(all, profile: profile, personID: Person.meID, savedOnly: true)
        XCTAssertEqual(saved.flatMap { $0.items.map(\.check.productName) }, ["Kekse"])
        let found = ShelfSection.build(all, profile: profile, personID: Person.meID, search: "pes")
        XCTAssertEqual(found.map(\.group), [.traces])
        let empty = ShelfSection.build(all, profile: AllergyProfile(allergens: []), personID: Person.meID)
        XCTAssertEqual(empty.map(\.group), [.unrated])
    }

    @MainActor
    func testRecheckKeepsTheStar() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let old = Check(analysis: analysis(["Zucker"]), photo: nil), new = Check(analysis: analysis(["Zucker"]), photo: nil)
        container.mainContext.insert(old)
        container.mainContext.insert(new)
        old.toggleFavorite(for: Person.meID)
        old.toggleFavorite(for: "mia")
        new.takeFavorites(from: old)
        XCTAssertTrue(new.isFavorite(for: Person.meID))
        XCTAssertTrue(new.isFavorite(for: "mia"))
    }

    // MARK: Karte

    func testCardSplitsNamesAndKeepsEnglishFallback() {
        let nuts = CardLanguage.spanish.parts(for: .nuts)
        XCTAssertEqual(nuts.name, "Frutos de cáscara")
        XCTAssertEqual(nuts.examples?.hasPrefix("almendras"), true)
        XCTAssertNil(CardLanguage.spanish.parts(for: .peanuts).examples)
        for language in CardLanguage.all {
            for allergen in Allergen.allCases { XCTAssertFalse(language.parts(for: allergen).name.contains("("), language.code) }
        }
        let severe = CardLanguage.englishFallback(for: AllergyProfile(allergens: [.milk], custom: ["Kiwi"], severity: .severe))
        XCTAssertTrue(severe.hasPrefix(CardLanguage.english.introSevere))
        XCTAssertTrue(severe.contains("lactose"))
        XCTAssertTrue(severe.contains("Kiwi"))
        XCTAssertTrue(severe.hasSuffix(CardLanguage.english.severe))
        let mild = CardLanguage.englishFallback(for: AllergyProfile(allergens: [.milk]))
        XCTAssertFalse(mild.contains(CardLanguage.english.severe))
    }

    /// Kartentext beginnt und endet auf jedem iPhone innerhalb der Sicherheitsränder, nie hinter der Kamera.
    func testCardTextStaysBetweenTheSafeEdges() {
        let phones: [(screen: CGFloat, top: CGFloat, bottom: CGFloat)] = [
            (667, 0, 0), (667, 20, 0), (812, 50, 34), (844, 47, 34), (852, 59, 34), (874, 62, 34), (912, 68, 34), (932, 59, 34), (956, 62, 34)
        ]
        for phone in phones {
            let room = CardRoom(screen: phone.screen, safeTop: phone.top, safeBottom: phone.bottom)
            // Echt größer: Berührt die Rollfläche den Rand, zeichnet das System sie darunter weiter.
            XCTAssertGreaterThan(room.top, phone.top, "\(phone)")
            XCTAssertLessThan(room.bottom, phone.screen - phone.bottom, "\(phone)")
            XCTAssertEqual(room.top + room.height, room.bottom, accuracy: 0.01, "\(phone)")
        }
        XCTAssertEqual(CardRoom(screen: 10, safeTop: 20, safeBottom: 20).height, 0)
    }

    @MainActor
    func testBarTextMovesOnlyToTheMargin() {
        XCTAssertEqual(BarMargin.shift(from: 16), 4)
        XCTAssertEqual(BarMargin.shift(from: 28), -8)
        XCTAssertEqual(BarMargin.shift(from: sideMargin), 0)
        XCTAssertEqual(BarMargin.shift(from: 200), 0)
    }

    func testRecheckNamesTheProduct() {
        XCTAssertEqual(ShelfInsights.recheckTitle([]), "")
        XCTAssertEqual(ShelfInsights.recheckTitle(["Cracker"]), T("home.recheck.one", "Cracker"))
        XCTAssertEqual(ShelfInsights.recheckTitle(["Cracker", "Pesto"]), T("home.recheck.two", "Cracker", "Pesto"))
        XCTAssertEqual(ShelfInsights.recheckTitle(["Cracker", "Pesto", "Kekse"]), T("home.recheck.more", "Cracker", 2))
    }

    // MARK: Bezahlseite

    func testPlanLineTerms() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12)))
        let charge = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: now)).formatted(date: .long, time: .omitted)
        let trial = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        XCTAssertTrue(trial.terms(now: now).contains(charge))
        XCTAssertTrue(trial.terms(now: now).contains("29,99 €"))
        XCTAssertTrue(trial.terms(now: now).hasSuffix(T("paywall.renew.year")))
        let plain = PlanLine(id: "m", isYearly: false, price: "4,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(plain.trialText, T("paywall.noTrial"))
        XCTAssertFalse(plain.terms(now: now).contains(charge))
        XCTAssertTrue(plain.terms(now: now).hasSuffix(T("paywall.renew.month")))
    }

    // MARK: Krümel

    func testCrumbsAreStableAndKeepTextFree() {
        let recipe = Crumbs.Recipe.long(170, seed: 11)
        let first = Crumbs.path(width: 353, recipe: recipe)
        XCTAssertEqual(first, Crumbs.path(width: 353, recipe: recipe))
        XCTAssertFalse(first.isEmpty)
        XCTAssertNotEqual(first, Crumbs.path(width: 353, recipe: .long(170, seed: 12)))
        // Oben fugenlos an der Fläche.
        for x in stride(from: CGFloat(5), to: 350, by: 15) { XCTAssertTrue(first.contains(CGPoint(x: x, y: 0.5)), "\(x)") }
        // Text bleibt frei.
        let text = CGRect(x: 20, y: 70, width: 200, height: 60)
        let around = Crumbs.path(width: 353, recipe: recipe, clear: [text])
        for x in stride(from: text.minX + 1, to: text.maxX, by: 3) {
            for y in stride(from: text.minY + 1, to: text.maxY, by: 3) { XCTAssertFalse(around.contains(CGPoint(x: x, y: y))) }
        }
        XCTAssertTrue(Crumbs.path(width: 0, recipe: recipe).isEmpty)
    }

    // MARK: Beispieldaten

    func testDemoFilesMatch() throws {
        func load(_ name: String) throws -> AllergenAnalysis {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            return try JSONDecoder().decode(AllergenAnalysis.self, from: Data(contentsOf: url)).cleaned
        }
        let german = try load("DemoCheck"), english = try load("DemoCheckEN")
        for allergen in Allergen.allCases {
            XCTAssertEqual(AllergenCheck.detect(allergen, in: german)?.status, AllergenCheck.detect(allergen, in: english)?.status, allergen.rawValue)
        }
        XCTAssertEqual(german.ingredients.count, english.ingredients.count)
        XCTAssertNotNil(DemoData.json())
    }
}
