import XCTest
import UIKit
import SwiftUI
import SwiftData
import PhotoCore
@testable import Spurenfrei

final class SpurenfreiTests: XCTestCase {
    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }

    /// Kleine Bezahlseite: Jahr zuerst, voller Preis; mit Gratis-Tagen steht der Tag der ersten Abbuchung dabei.
    @MainActor
    func testSmallPaywallNamesPriceAndFirstCharge() throws {
        let plans = SmallPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.isYearly), [true, false])
        let yearly = try XCTUnwrap(plans.first)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let day = try XCTUnwrap(TextLanguage.calendar.date(byAdding: .day, value: yearly.trialDays, to: now))
        XCTAssertTrue(yearly.priceText.contains(yearly.price))
        XCTAssertTrue(yearly.terms(now: now).contains(day.inTextLanguage()))
        XCTAssertTrue(yearly.terms(now: now).contains(yearly.price))
        XCTAssertTrue(yearly.renewalLine.contains(yearly.price), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(yearly.renewalLine, T("paywall.renewsLine"))
        let monthly = try XCTUnwrap(plans.last)
        XCTAssertTrue(monthly.terms(now: now).contains(monthly.price))
        XCTAssertFalse(monthly.terms(now: now).contains(day.inTextLanguage()))
    }

    private func demo() throws -> AllergenAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheck", withExtension: "json"))
        return try JSONDecoder().decode(AllergenAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.kind, .label)
        XCTAssertEqual(analysis.ingredients.count, 10)
        XCTAssertEqual(analysis.aiStatus(of: .nuts), .contains)
    }

    func testDetectionFromReadText() throws {
        let analysis = try demo()
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: analysis)?.fromText, true)
        XCTAssertEqual(AllergenCheck.detect(.gluten, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.milk, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: analysis)?.status, .traces)
        XCTAssertEqual(AllergenCheck.detect(.sesame, in: analysis)?.status, .traces)
        // Lecithin ohne Herkunft: nur "möglich".
        XCTAssertEqual(AllergenCheck.detect(.soy, in: analysis)?.status, .possible)
        XCTAssertNil(AllergenCheck.detect(.fish, in: analysis))
        XCTAssertNil(AllergenCheck.detect(.eggs, in: analysis))
    }

    func testHiddenNamesAndExclusions() {
        XCTAssertEqual(Detector.find(.milk, in: "Süßmolkenpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "whey powder")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Vollei, flüssig")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Ei")?.sure, true)
        XCTAssertEqual(Detector.find(.sesame, in: "Tahini")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Marzipan")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Hartweizengrieß")?.sure, true)
        XCTAssertEqual(Detector.find(.soy, in: "Emulgator E 322")?.sure, false)
        XCTAssertNil(Detector.find(.milk, in: "Kokosmilch"))
        XCTAssertNil(Detector.find(.milk, in: "Kakaobutter"))
        XCTAssertNil(Detector.find(.nuts, in: "Erdnüsse"))
        XCTAssertNil(Detector.find(.nuts, in: "Kokosraspeln"))
        XCTAssertNil(Detector.find(.nuts, in: "Muskatnuss"))
        XCTAssertNil(Detector.find(.gluten, in: "Buchweizenmehl"))
        XCTAssertNil(Detector.find(.gluten, in: "chocolate coating"))
        XCTAssertNil(Detector.find(.eggs, in: "Milcheiweiß"))
        XCTAssertNil(Detector.find(.soy, in: "Sonnenblumenlecithin"))
        XCTAssertNil(Detector.find(.fish, in: "Tintenfisch"))
        XCTAssertEqual(Detector.find(.molluscs, in: "Tintenfisch")?.sure, true)
        // Der Fig-Fehler: Erdnussbutter ohne Allergen-Kasten muss trotzdem Erdnuss sein.
        XCTAssertEqual(Detector.find(.peanuts, in: "Erdnussbutter")?.sure, true)
        XCTAssertNil(Detector.find(.milk, in: "Erdnussbutter"))
        XCTAssertTrue(Detector.findCustom("Kiwi", in: "Fruchtmischung (Erdbeere, Kiwi)"))
        XCTAssertFalse(Detector.findCustom("Kiwi", in: "Erdbeere"))
    }

    /// Prüfrunde 26.12., P2: Fehlalarme an Alltagszutaten, jeweils mit Gegenprobe (echte Allergene bleiben Treffer).
    func testEverydayFalseAlarms() {
        // Gluten: Grieß aus Mais, Reis, Hirse ist glutenfrei; Emmentaler ist Käse; Maltit ist ein Zuckeraustauschstoff.
        XCTAssertNil(Detector.find(.gluten, in: "Maisgrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Reisgrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Hirsegrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Maisgriess"))
        XCTAssertNil(Detector.find(.gluten, in: "Emmentaler (Milch)"))
        XCTAssertNil(Detector.find(.gluten, in: "Süßungsmittel: Maltit"))
        XCTAssertNil(Detector.find(.gluten, in: "sweetener: maltitol"))
        XCTAssertEqual(Detector.find(.gluten, in: "Hartweizengriess")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Maisgrieß, Weizengrieß")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Emmer-Vollkornmehl")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Gerstenmalzextrakt")?.sure, true)
        // Weichtiere: Austernpilze und Zimtschnecken sind keine Weichtiere; Austernsoße und Weinbergschnecken schon.
        XCTAssertNil(Detector.find(.molluscs, in: "Austernpilze (12 %)"))
        XCTAssertNil(Detector.find(.molluscs, in: "oyster mushrooms"))
        XCTAssertNil(Detector.find(.molluscs, in: "Zimtschnecke"))
        XCTAssertEqual(Detector.find(.molluscs, in: "Austernsoße")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "oyster sauce")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "Weinbergschnecken")?.sure, true)
        // Milch: pflanzliche Zutaten und Leberkäse; Gegenproben Butter, Buttermilch, Bergkäse, Magermilchpulver.
        XCTAssertNil(Detector.find(.milk, in: "Kokosnussmilch"))
        XCTAssertNil(Detector.find(.milk, in: "Butterbohnen"))
        XCTAssertNil(Detector.find(.milk, in: "butter beans"))
        XCTAssertNil(Detector.find(.milk, in: "Leberkäse"))
        XCTAssertNil(Detector.find(.milk, in: "Kokossahne"))
        XCTAssertNil(Detector.find(.milk, in: "Sojajoghurt"))
        XCTAssertEqual(Detector.find(.milk, in: "Butterbohnen, Butter")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Buttermilch")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Bergkäse")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Magermilchpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Kokosmilch, Vollmilch")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Milcheiweiss")?.sure, true)
        // Schalenfrüchte: Kokosnuss und Erdmandeln (Tigernüsse) sind keine; Mandeln schon.
        XCTAssertNil(Detector.find(.nuts, in: "Kokosnussmilch"))
        XCTAssertNil(Detector.find(.nuts, in: "Erdmandelflocken"))
        XCTAssertNil(Detector.find(.nuts, in: "tiger nuts"))
        XCTAssertEqual(Detector.find(.nuts, in: "Erdmandeln, Mandeln")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Nussschnecke")?.sure, true)
        // Eier: Schweizer Schreibung "Eiweiss" ist wie "Eiweiß" nur "möglich"; Milch- und Sojaeiweiss sind keine Eier.
        XCTAssertEqual(Detector.find(.eggs, in: "Eiweiss")?.sure, false)
        XCTAssertEqual(Detector.find(.eggs, in: "Eiweiß")?.sure, false)
        XCTAssertNil(Detector.find(.eggs, in: "Milcheiweiss"))
        XCTAssertNil(Detector.find(.eggs, in: "Sojaeiweiss"))
        XCTAssertEqual(Detector.find(.eggs, in: "Hühnereiweiss")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Volleipulver")?.sure, true)
        // Fisch: Lachsschinken ist Schweinefleisch; Räucherlachs ist Fisch.
        XCTAssertNil(Detector.find(.fish, in: "Lachsschinken"))
        XCTAssertEqual(Detector.find(.fish, in: "Räucherlachs")?.sure, true)
    }

    func testAIGuessIsOnlyPossibleOnLabels() throws {
        var analysis = try demo()
        analysis.findings.append(Finding(allergen: .celery, status: .contains, evidence: "Gewürze"))
        let label = AllergenCheck.detect(.celery, in: analysis)
        XCTAssertEqual(label?.status, .possible)
        XCTAssertEqual(label?.fromText, false)
        analysis.kind = .dish
        analysis.ingredients = []
        analysis.tracesOriginal = ""
        analysis.tracesStatement = ""
        XCTAssertEqual(AllergenCheck.detect(.celery, in: analysis)?.status, .possible)
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.celery]))
        XCTAssertEqual(verdict.level, .unclear)
    }

    /// Prüfrunde 26.12., P1: Berichtigen prüft neu, macht aus "teilweise gelesen" aber nur dann "ganz gelesen",
    /// wenn der Nutzer es bestätigt. Die Vermutungen der KI bleiben als "möglich" erhalten.
    func testCorrectionChecksAgainOffline() throws {
        var analysis = try demo()
        analysis.listReadable = .partial
        let corrected = analysis.corrected(text: "Zucker\n  Erdnüsse  \n\nKakao", traces: "", checkedWhole: false, appLanguage: "de")
        XCTAssertEqual(corrected.ingredients.map(\.text), ["Zucker", "Erdnüsse", "Kakao"])
        // Ohne Bestätigung bleibt die Liste teilweise gelesen: keine Entwarnung.
        XCTAssertEqual(corrected.listReadable, .partial)
        XCTAssertEqual(AllergenCheck.verdict(for: corrected, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: corrected)?.status, .contains)
        // Haselnüsse sind aus dem Text verschwunden, die KI hatte sie gesehen: bleibt "möglich", nicht "nicht gefunden".
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: corrected)?.status, .possible)
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: corrected)?.fromText, false)
        XCTAssertEqual(corrected.findings, analysis.findings)
        // Mit Bestätigung "ganze Liste geprüft" gilt sie als ganz gelesen; nur dann ist "nichts gefunden" möglich.
        let confirmed = analysis.corrected(text: "Zucker\nErdnüsse\nKakao", traces: "", checkedWhole: true, appLanguage: "de")
        XCTAssertEqual(confirmed.listReadable, .full)
        XCTAssertEqual(AllergenCheck.verdict(for: confirmed, profile: AllergyProfile(allergens: [.fish])).level, .nothingFound)
        XCTAssertEqual(AllergenCheck.verdict(for: confirmed, profile: AllergyProfile(allergens: [.nuts])).level, .unclear)
    }

    /// P1 Abnahme: italienisches, nur teilweise gelesenes Etikett; eine Zeile wird auf "latte scremato in polvere"
    /// berichtigt. Mit Milch-Profil darf das Urteil nie "nichts gefunden" sein, auch nicht mit Bestätigung.
    func testItalianCorrectionNeverClearsMilk() {
        let analysis = AllergenAnalysis(
            isFood: true, kind: .label, product: ProductInfo(name: "Biscotti", brand: ""), listReadable: .partial,
            labelLanguage: "it",
            ingredients: [Ingredient(text: "Farina di riso", translation: "Reismehl"),
                          Ingredient(text: "Zucchero", translation: "Zucker"),
                          Ingredient(text: "latte scr…", translation: "")],
            findings: [], tracesOriginal: "", tracesStatement: "", dishes: [], note: "", tip: "")
        let milk = AllergyProfile(allergens: [.milk])
        let text = "Farina di riso\nZucchero\nlatte scremato in polvere"
        let partial = analysis.corrected(text: text, traces: "", checkedWhole: false, appLanguage: "de")
        XCTAssertNotEqual(AllergenCheck.verdict(for: partial, profile: milk).level, .nothingFound)
        let whole = analysis.corrected(text: text, traces: "", checkedWhole: true, appLanguage: "de")
        XCTAssertEqual(whole.untranslated, ["latte scremato in polvere"])
        // Lauf 2: Die italienische Wortliste erkennt "latte" jetzt selbst, das Urteil ist "enthält" statt nur "unklar".
        // (Vorher stand hier .unclear; das war die schwächere Sicherung, nicht das fachlich richtige Ergebnis.)
        XCTAssertEqual(AllergenCheck.verdict(for: whole, profile: milk).level, .contains)
        // Ohne Treffer bleibt die unübersetzte Zeile sichtbar: "unklar" mit Hinweis auf die Zeile, nie "nichts gefunden".
        let verdict = AllergenCheck.verdict(for: whole, profile: AllergyProfile(allergens: [.fish]))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.untranslated, ["latte scremato in polvere"])
        XCTAssertTrue(AllergenCheck.nextStep(verdict, personName: nil).contains("latte scremato"))
        // Unveränderte Zeilen behalten ihre Übersetzung.
        XCTAssertEqual(whole.ingredients[0].translation, "Reismehl")
        // Ein deutsches Etikett hat keine fehlenden Übersetzungen.
        var german = analysis
        german.labelLanguage = "de"
        XCTAssertNil(german.corrected(text: "Reismehl\nZucker", traces: "", checkedWhole: true, appLanguage: "de").untranslated)
    }

    /// P1: Ohne gewählte Allergene gibt es nie "keine deiner Allergene gefunden".
    func testEmptyProfileNeverNothingFound() throws {
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: []))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertTrue(verdict.profileEmpty)
        XCTAssertEqual(AllergenCheck.nextStep(verdict, personName: nil), T("next.profile"))
    }

    func testVerdictContainsWithCustom() throws {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], custom: ["KIWI"], severity: .allergy)
        let verdict = AllergenCheck.verdict(for: try demo(), profile: profile)
        XCTAssertEqual(verdict.level, .contains)
        XCTAssertEqual(verdict.contains.count, 2)
        XCTAssertTrue(verdict.contains.contains { $0.title == "KIWI" })
        XCTAssertEqual(verdict.traces.map(\.allergen), [.sesame])
        XCTAssertTrue(verdict.avoid)
        XCTAssertFalse(AllergenCheck.nextStep(verdict, personName: "Mia").isEmpty)
    }

    func testTracesOnlyAndSeverity() throws {
        let analysis = try demo()
        let mild = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        XCTAssertEqual(mild.level, .traces)
        XCTAssertFalse(mild.avoid)
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(severe.level, .traces)
        XCTAssertTrue(severe.avoid)
    }

    func testNothingFoundOnlyWithFullReadableLabel() throws {
        var analysis = try demo()
        let profile = AllergyProfile(allergens: [.fish])
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .nothingFound)
        analysis.listReadable = .partial
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .unclear)
        analysis.listReadable = .full
        analysis.kind = .dish
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .unclear)
    }

    func testOthersAndIngredientMarking() throws {
        let analysis = try demo()
        let profile = AllergyProfile(allergens: [.nuts], custom: ["Kiwi"])
        let others = AllergenCheck.others(in: analysis, profile: profile).map(\.allergen)
        XCTAssertTrue(others.contains(.gluten))
        XCTAssertFalse(others.contains(.nuts))
        let marked = analysis.ingredients.filter { AllergenCheck.isPersonal($0, profile: profile) }.map(\.text)
        XCTAssertTrue(marked.contains("Haselnüsse (8 %)"))
        XCTAssertTrue(marked.contains("Fruchtmischung (Erdbeere, Kiwi, Himbeere)"))
        XCTAssertEqual(marked.count, 2)
        // Eigene Einträge zählen am Wortanfang ("Kiwis"), nicht mitten im Wort.
        XCTAssertTrue(AllergenCheck.isPersonal(Ingredient(text: "Kiwis", translation: ""), profile: profile))
        XCTAssertFalse(AllergenCheck.isPersonal(Ingredient(text: "Himbeere", translation: ""), profile: profile))
    }

    func testMenuDishHits() {
        let dish = MenuDish(name: "Pesto-Pasta", allergens: [.nuts, .milk, .gluten], note: "Mit Basilikum")
        let profile = AllergyProfile(allergens: [.nuts], custom: ["basilikum"])
        XCTAssertEqual(AllergenCheck.personalHits(dish, profile: profile), [Allergen.nuts.title, "basilikum"])
        XCTAssertTrue(AllergenCheck.personalHits(dish, profile: AllergyProfile(allergens: [.fish])).isEmpty)
        let menu = AllergenAnalysis(isFood: true, kind: .menu, product: ProductInfo(name: "Trattoria", brand: ""),
                                    listReadable: .partial, labelLanguage: "it", ingredients: [], findings: [],
                                    tracesOriginal: "", tracesStatement: "", dishes: [dish], note: "", tip: "")
        let verdict = AllergenCheck.verdict(for: menu, profile: AllergyProfile(allergens: [.nuts]))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.possible.map(\.allergen), [.nuts])
    }

    func testProfileRoundTripAndCleaning() {
        var answers = OnboardingAnswers()
        let profile = AllergyProfile(allergens: [.milk, .eggs], custom: [" Kiwi ", "kiwi", "", "Erdbeere, frisch"], severity: .severe)
        profile.apply(to: &answers)
        let loaded = AllergyProfile(answers: answers)
        XCTAssertEqual(loaded.allergens, [.eggs, .milk])
        // Spitzenplan 30.12.: Kommas trennen Einträge. Als eine Wortfolge fand „Erdbeere, frisch“ keine Erdbeeren.
        XCTAssertEqual(loaded.custom, ["Kiwi", "Erdbeere", "frisch"])
        XCTAssertEqual(loaded.severity, .severe)
        AllergyProfile(allergens: []).apply(to: &answers)
        XCTAssertEqual(answers["allergens"], "none")
        XCTAssertTrue(AllergyProfile(answers: answers).allergens.isEmpty)
    }

    func testRecipeChanges() throws {
        let old = try demo()
        var new = old
        XCTAssertTrue(ShelfInsights.changes(from: old, to: new, custom: ["Kiwi"]).isEmpty)
        new = old.corrected(text: "Haferflocken\nHaselnüsse\nSojalecithin\nZucker", traces: old.tracesStatement, checkedWhole: true)
        let changes = ShelfInsights.changes(from: old, to: new, custom: ["Kiwi"])
        XCTAssertTrue(changes[0].isWorse)
        XCTAssertEqual(changes[0].key, "soy")
        // Milch steht nicht mehr im Text; die KI hatte sie gesehen, also nur noch "möglich" (nie still verschwunden).
        XCTAssertTrue(changes.contains { $0.key == "milk" && $0.before == .contains && $0.after == .possible })
        XCTAssertTrue(changes.contains { $0.key.hasPrefix("custom:") && $0.before == .contains && $0.after == nil })
        XCTAssertFalse(changes.contains { $0.key == "nuts" })
    }

    @MainActor
    func testPreviousAndRecheck() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ name: String, daysAgo: Int, kind: CheckKind = .label) -> Check {
            var copy = analysis
            copy.product.name = name
            copy.kind = kind
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let old = check("Knusper-Müsli Beere", daysAgo: 120)
        let new = check("knusper müsli beere", daysAgo: 0)
        let crackers = check("Sesam-Cracker", daysAgo: 100)
        let dish = check("Pad Thai", daysAgo: 200, kind: .dish)
        let all = [old, new, crackers, dish]
        XCTAssertTrue(ShelfInsights.previous(of: new, in: all) === old)
        XCTAssertNil(ShelfInsights.previous(of: old, in: all))
        XCTAssertNil(ShelfInsights.previous(of: dish, in: all))
        XCTAssertEqual(ShelfInsights.dueForRecheck(all).map(\.productName), ["Sesam-Cracker"])
        XCTAssertEqual(ShelfInsights.recheckedProducts(all), 1)
    }

    @MainActor
    func testForeignLabel() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.labelLanguage = "es"
        let check = Check(analysis: analysis, photo: nil)
        container.mainContext.insert(check)
        XCTAssertTrue(ShelfInsights.isForeign(check, deviceLanguage: "de"))
        XCTAssertFalse(ShelfInsights.isForeign(check, deviceLanguage: "es"))
    }

    func testCardLanguagesAreComplete() {
        // Lauf 2 (P8): Polnisch dazu, also zehn Sprachen (vorher 9).
        XCTAssertEqual(CardLanguage.all.count, 10)
        XCTAssertEqual(Set(CardLanguage.all.map(\.code)).count, 10)
        XCTAssertEqual(CardLanguage.find("pl-PL")?.code, "pl")
        XCTAssertEqual(CardLanguage.polish.label(for: .milk), "Mleko i produkty mleczne (także laktoza)")
        for language in CardLanguage.all {
            XCTAssertEqual(language.names.count, Allergen.allCases.count, language.code)
            XCTAssertFalse(language.intro.isEmpty)
            XCTAssertFalse(language.severe.isEmpty)
            XCTAssertFalse(language.ask.isEmpty)
        }
        XCTAssertEqual(CardLanguage.find("es-ES")?.code, "es")
        XCTAssertNil(CardLanguage.find("ja"))
    }

    func testAllergenLettersAreUnique() {
        XCTAssertEqual(Set(Allergen.allCases.map(\.letter)).count, 14)
    }

    /// Lauf 5 (K7): `Household.combined` war toter Code (die KI bekommt kein Profil) und ist entfernt.
    func testHouseholdActive() {
        var answers = OnboardingAnswers()
        AllergyProfile(allergens: [.nuts], custom: ["Kiwi"], severity: .allergy).apply(to: &answers)
        let answersData = try! JSONEncoder().encode(answers)
        let extras = [ExtraPerson(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk], custom: ["kiwi", "Erdbeere"], severity: .severe))]
        let people = Household.people(answersData: answersData, extrasData: Household.encode(extras))
        XCTAssertEqual(people.map(\.id), [Person.meID, "mia"])
        XCTAssertEqual(people[1].profile.allergens, [.milk])
        XCTAssertEqual(people[1].profile.severity, .severe)
        XCTAssertEqual(Household.active(people, id: "mia").name, "Mia")
        XCTAssertEqual(Household.active(people, id: "gone").id, Person.meID)
        XCTAssertTrue(Household.extras(from: Data()).isEmpty)
    }

    func testIntoleranceGroups() {
        XCTAssertEqual(IntoleranceGroup.group(for: "fructose")?.id, "fructose")
        XCTAssertTrue(Detector.findCustom("Fruktose", in: "Agavendicksaft"))
        XCTAssertTrue(Detector.findCustom("Laktose", in: "Süßmolkenpulver"))
        XCTAssertFalse(Detector.findCustom("Laktose", in: "Kokosmilch"))
        XCTAssertFalse(Detector.findCustom("Laktose", in: "laktosefrei"))
        XCTAssertTrue(Detector.findCustom("Glutamat", in: "Geschmacksverstärker E 621"))
        XCTAssertNil(IntoleranceGroup.group(for: "Kiwi"))
        XCTAssertEqual(IntoleranceGroup.group(for: "Histamin (Hinweis)")?.id, "histamine")
        XCTAssertTrue(Detector.findCustom("Histamin (Hinweis)", in: "Hefeextrakt"))
        XCTAssertFalse(Detector.findCustom("Histamin (Hinweis)", in: "Kakaobutter"))
        XCTAssertEqual(AliasLookupView.pretty(["molke", "Molke", "whey"]), ["Molke", "Whey"])
    }

    func testWrongSideDoesNotCount() throws {
        var analysis = try demo()
        analysis.ingredients = []
        analysis.tracesOriginal = ""
        analysis.tracesStatement = ""
        analysis.listReadable = .none
        XCTAssertTrue(analysis.isWrongSide)
        XCTAssertFalse(analysis.isUsable)
        analysis.listReadable = .partial
        XCTAssertFalse(analysis.isWrongSide)
    }

    @MainActor
    func testFavoritesPerPerson() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let check = Check(analysis: try demo(), photo: nil)
        container.mainContext.insert(check)
        check.toggleFavorite(for: "mia")
        XCTAssertTrue(check.isFavorite(for: "mia"))
        XCTAssertFalse(check.isFavorite(for: Person.meID))
        check.toggleFavorite(for: Person.meID)
        check.toggleFavorite(for: "mia")
        XCTAssertTrue(check.isFavorite(for: Person.meID))
        XCTAssertFalse(check.isFavorite(for: "mia"))
    }

    @MainActor
    func testRecheckReminderPlans() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        func check(_ name: String, daysAgo: Int, kind: CheckKind = .label) -> Check {
            var copy = analysis
            copy.product.name = name
            copy.kind = kind
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        // Ein Produkt, noch nicht fällig: eine Mitteilung in 80 Tagen, um 10 Uhr.
        let fresh = check("Hafer-Kekse", daysAgo: 10)
        var plans = RecheckReminder.plans(for: [fresh], now: now)
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(Calendar.current.component(.hour, from: plans[0].date), RecheckReminder.hour)
        XCTAssertEqual(ShelfInsights.daysSince(now, now: plans[0].date), 79, accuracy: 1)
        XCTAssertTrue(plans[0].body.contains("Hafer-Kekse"))
        // Zwei überfällige Produkte: eine Sammel-Mitteilung morgen, dazu die künftige einzeln.
        let old1 = check("Sesam-Cracker", daysAgo: 100), old2 = check("Pesto", daysAgo: 200)
        let dish = check("Pad Thai", daysAgo: 300, kind: .dish)
        plans = RecheckReminder.plans(for: [fresh, old1, old2, dish], now: now)
        XCTAssertEqual(plans.map(\.id), [RecheckReminder.idPrefix + "overdue", RecheckReminder.idPrefix + fresh.productKey])
        XCTAssertTrue(plans[0].date > now)
        // Neuere Prüfung desselben Produkts ersetzt die alte.
        let again = check("Sesam-Cracker", daysAgo: 0)
        plans = RecheckReminder.plans(for: [old1, again], now: now)
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(ShelfInsights.daysSince(now, now: plans[0].date), 90, accuracy: 1)
        XCTAssertTrue(RecheckReminder.plans(for: [], now: now).isEmpty)
    }

    /// P6: Eine schon gemeldete Prüfung wird nicht erneut geplant; eine geplante behält ihren Zeitpunkt.
    @MainActor
    func testReminderAnnouncesOnlyOnce() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        var copy = analysis
        copy.product.name = "Sesam-Cracker"
        let old = Check(analysis: copy, photo: nil)
        container.mainContext.insert(old)
        old.date = now.addingTimeInterval(-100 * 86_400)
        let key = RecheckReminder.announceKey(for: old)
        // Erstes Öffnen: Mitteilung morgen, wird gemerkt.
        let first = RecheckReminder.plans(for: [old], now: now)
        XCTAssertEqual(first.count, 1)
        XCTAssertEqual(first[0].keys, [key])
        let stored = RecheckReminder.updatedAnnounced([:], plans: first, checks: [old])
        XCTAssertEqual(stored[key], first[0].date)
        // Noch am selben Tag erneut geöffnet: derselbe Zeitpunkt, nicht verschoben.
        let again = RecheckReminder.plans(for: [old], now: now.addingTimeInterval(3_600), announced: stored)
        XCTAssertEqual(again.map(\.date), first.map(\.date))
        // Nach der Mitteilung geöffnet: nichts mehr geplant (keine tägliche Wiederholung).
        let later = first[0].date.addingTimeInterval(3_600)
        XCTAssertTrue(RecheckReminder.plans(for: [old], now: later, announced: stored).isEmpty)
        // Neue Prüfung desselben Produkts: neue Kennung, wird wieder in 90 Tagen gemeldet.
        let fresh = Check(analysis: copy, photo: nil)
        container.mainContext.insert(fresh)
        fresh.date = later
        let next = RecheckReminder.plans(for: [old, fresh], now: later, announced: stored)
        XCTAssertEqual(next.count, 1)
        XCTAssertEqual(next[0].keys, [RecheckReminder.announceKey(for: fresh)])
        // Die alte Kennung fällt aus der Merkliste, sobald es eine neuere Prüfung gibt.
        XCTAssertNil(RecheckReminder.updatedAnnounced(stored, plans: next, checks: [old, fresh])[key])
    }

    /// P6: Der Schalter zeigt nie "an", wenn iOS Mitteilungen verbietet.
    func testReminderSwitchFollowsPermission() {
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .allowed).on, true)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .denied).on, false)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .denied).denied, true)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .notAsked).on, false)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: false, permission: .allowed).on, false)
    }

    /// P3: "Fehler melden" hat einen ausgefüllten Text (Produkt, Urteil, gelesener Text) und ohne Adresse keinen Mail-Link.
    func testMistakeReportText() throws {
        let analysis = try demo()
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts]))
        let body = MistakeReport.body(analysis: analysis, verdict: verdict, verdictTitle: "X",
                                      productName: "Knusper-Müsli Beere", brand: "Hofgold")
        XCTAssertTrue(body.contains("Knusper-Müsli Beere"))
        XCTAssertTrue(body.contains("Hofgold"))
        XCTAssertTrue(body.contains(Allergen.nuts.title))
        XCTAssertTrue(body.contains("Süßmolkenpulver"))
        XCTAssertTrue(body.contains("Kann Spuren von Erdnüssen und Sesam enthalten."))
        XCTAssertTrue(body.contains(AllergenTable.stand))
        XCTAssertNil(MistakeReport.mailURL(address: nil, subject: "s", body: body))
        XCTAssertNil(MistakeReport.mailURL(address: "[Support-E-Mail eintragen]", subject: "s", body: body))
        let url = try XCTUnwrap(MistakeReport.mailURL(address: "hilfe@example.org", subject: "Betreff", body: body))
        XCTAssertEqual(url.scheme, "mailto")
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(items.first { $0.name == "body" }?.value, body)
    }

    /// P4/P5: Die gewählte Art geht mit, ein Freitextfeld gibt es nicht mehr.
    func testScanModeIsSent() {
        XCTAssertEqual(AppRecipe.scanContext(mode: .dish)["mode"], "dish")
        XCTAssertEqual(AppRecipe.scanContext(mode: .menu)["mode"], "menu")
        XCTAssertEqual(AppRecipe.scanContext(mode: .label)["mode"], "label")
        XCTAssertEqual(AppRecipe.scanConfig(mode: .dish).context()["mode"], "dish")
        XCTAssertEqual(AppRecipe.scanConfig(mode: .menu).context(), ["mode": "menu"])
        XCTAssertNil(AppRecipe.scanConfig(mode: .label).descriptionPrompt)
        XCTAssertTrue(AppRecipe.scanConfig(mode: .label).sendsFineDetail)
        XCTAssertNotEqual(AppRecipe.scanConfig(mode: .dish).title, AppRecipe.scanConfig(mode: .label).title)
    }

    /// D4: "Meiden" folgt dem Urteil: Spuren nur bei schwerer Allergie.
    func testShelfAvoidFilterFollowsVerdict() throws {
        let analysis = try demo()
        let mild = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        let contains = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts]))
        let none = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.fish]))
        XCTAssertFalse(ShelfFilter.avoid.includes(mild))
        XCTAssertTrue(ShelfFilter.avoid.includes(severe))
        XCTAssertTrue(ShelfFilter.avoid.includes(contains))
        XCTAssertTrue(ShelfFilter.nothing.includes(none))
        XCTAssertFalse(ShelfFilter.nothing.includes(mild))
        XCTAssertEqual(ShelfFilter.allCases.count, 3)
    }

    /// D2: Das angestrichene Etikett markiert genau die Wörter der eigenen Treffer, Spuren gelb, Rest unmarkiert.
    func testLabelMarking() throws {
        let analysis = try demo()
        let profile = AllergyProfile(allergens: [.nuts, .peanuts, .soy], custom: ["Kiwi"])
        let marking = LabelMarking.make(analysis, profile: profile, translated: false)
        func word(_ term: String) -> MarkedWord? { marking.ingredients.first { $0.term == term } }
        XCTAssertEqual(word("Haselnüsse")?.status, FindingStatus.contains)
        XCTAssertEqual(word("Kiwi")?.status, FindingStatus.contains)
        XCTAssertNotNil(word("Erdbeere"))
        XCTAssertNil(word("Erdbeere")?.status)
        XCTAssertNotNil(word("Zucker"))
        XCTAssertNil(word("Zucker")?.status)
        XCTAssertEqual(word("Lecithine")?.status, FindingStatus.possible)
        XCTAssertEqual(marking.ingredients.filter { $0.status == .contains }.count, 2)
        XCTAssertEqual(marking.traces.first { $0.term == "Erdnüssen" }?.status, .traces)
        XCTAssertNil(marking.traces.first { $0.term == "Sesam" }?.status)
        // Fließtext: Komma nach jeder Zutat außer der letzten. Seit D12 (Design Lauf 2) steht es im Rest (tail),
        // nicht mehr im Wort; der Fließtext (full) ist derselbe wie vorher.
        XCTAssertEqual(marking.ingredients.first { $0.term == "Zucker" }?.tail, ", ")
        XCTAssertEqual(marking.ingredients.first { $0.term == "Zucker" }?.full, "Zucker, ")
        XCTAssertEqual(marking.ingredients.last?.text, "Speisesalz")
        XCTAssertEqual(marking.ingredients.last?.full, "Speisesalz ")
        // "milk" in "coconut milk" ist kein Treffer, auch nicht als einzelnes Wort.
        var coconut = analysis
        coconut.ingredients = [Ingredient(text: "coconut milk", translation: ""), Ingredient(text: "whole milk powder", translation: "")]
        let milk = LabelMarking.make(coconut, profile: AllergyProfile(allergens: [.milk]), translated: false)
        // Wörter: coconut · milk · whole · milk · powder – markiert wird das „milk“ im Vollmilchpulver.
        XCTAssertEqual(milk.ingredients.map(\.status), [nil, nil, nil, .contains, nil])
        // Treffer nur über die Übersetzung: die ganze Zutat wird markiert.
        // Lauf 2: "Latte" kennt jetzt die italienische Wortliste selbst, darum steht hier ein Wort, das sie nicht kennt.
        var italian = analysis
        italian.ingredients = [Ingredient(text: "Besciamella pronta", translation: "Fertige Béchamelsoße mit Milch")]
        italian.tracesOriginal = ""
        italian.tracesStatement = ""
        let it = LabelMarking.make(italian, profile: AllergyProfile(allergens: [.milk]), translated: false)
        XCTAssertEqual(it.ingredients.map(\.status), [.contains, .contains])
        XCTAssertTrue(it.traces.isEmpty)
        // Erkennt die Wortliste das Wort, wird genau dieses Wort markiert.
        italian.ingredients = [Ingredient(text: "Latte scremato", translation: "Magermilch")]
        let exact = LabelMarking.make(italian, profile: AllergyProfile(allergens: [.milk]), translated: false)
        XCTAssertEqual(exact.ingredients.map(\.status), [.contains, nil])
    }

    /// D1: Der Start-Satz nennt Person und Allergene.
    func testStartSentence() {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.peanuts, .sesame], custom: ["Kiwi"]))
        let sentence = ShieldView.sentence(for: me)
        XCTAssertTrue(sentence.contains(Allergen.peanuts.title))
        XCTAssertTrue(sentence.contains("Kiwi"))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertTrue(ShieldView.sentence(for: mia).contains("Mia"))
        let empty = Person(id: "x", name: "Leo", profile: AllergyProfile(allergens: []))
        XCTAssertEqual(ShieldView.sentence(for: empty), T("home.sentence.empty", "Leo"))
    }

    /// D5: Die Vollbild-Karte zeigt nur die Zielsprache, den Spuren-Satz nur bei schwerer Allergie.
    func testCardContentOnlyTargetLanguage() {
        let profile = AllergyProfile(allergens: [.peanuts, .milk], custom: ["Kiwi"], severity: .severe)
        let spanish = CardContent(profile: profile, language: .spanish)
        XCTAssertEqual(spanish.allergens, [CardLanguage.spanish.label(for: .peanuts), CardLanguage.spanish.label(for: .milk)])
        XCTAssertEqual(spanish.severe, CardLanguage.spanish.severe)
        XCTAssertEqual(spanish.customTitle, CardLanguage.spanish.custom)
        XCTAssertFalse(spanish.allergens.contains(CardLanguage.english.label(for: .peanuts)))
        let mild = CardContent(profile: AllergyProfile(allergens: [.peanuts], severity: .allergy), language: .french)
        XCTAssertNil(mild.severe)
        XCTAssertNil(mild.customTitle)
    }

    // MARK: - Prüfrunde 26.12., Lauf 2 (Funktion)

    /// Etikett mit nur den gegebenen Zeilen, ganz gelesen, ohne KI-Befunde.
    /// FM1 (Sicherheit): Ohne gelesenen Spurenhinweis sagt der Bericht bei „Kein Treffer“, dass keiner auf dem Foto war.
    @MainActor
    func testNoHitSaysWhenNoTracesNoteWasRead() {
        let fish = AllergyProfile(allergens: [.fish])
        let sugar = [Ingredient(text: "Zucker", translation: "")]
        let without = label("de", sugar)
        XCTAssertTrue(CheckReport.showsNoTracesHint(verdict: AllergenCheck.verdict(for: without, profile: fish), analysis: without))
        let with = label("de", sugar, traces: "Kann Spuren von Milch enthalten.")
        XCTAssertFalse(CheckReport.showsNoTracesHint(verdict: AllergenCheck.verdict(for: with, profile: fish), analysis: with))
    }

    private func label(_ language: String, _ ingredients: [Ingredient], traces: String = "", tracesEN: String? = nil) -> AllergenAnalysis {
        var analysis = AllergenAnalysis(
            isFood: true, kind: .label, product: ProductInfo(name: "Test", brand: ""), listReadable: .full,
            labelLanguage: language, ingredients: ingredients, findings: [], tracesOriginal: traces,
            tracesStatement: "", dishes: [], note: "", tip: "")
        analysis.tracesEN = tracesEN
        return analysis
    }

    /// F1: Etikett auf fr/es/it/pt/nl/pl, App in derselben Sprache (also keine Übersetzung), keine KI-Befunde und
    /// keine englische Fassung: Milch, Weizen und Eier werden über die Wortliste trotzdem als "enthält" erkannt.
    func testForeignLabelSameLanguageNeverClears() {
        let cases: [(String, String, String, String, String)] = [
            ("it", "zucchero", "latte scremato in polvere", "farina di frumento", "uova"),
            ("fr", "sucre", "lait écrémé en poudre", "farine de blé", "œufs"),
            ("es", "azúcar", "leche desnatada en polvo", "harina de trigo", "huevo"),
            ("pt", "açúcar", "leite em pó", "farinha de trigo", "ovos"),
            ("nl", "suiker", "magere melkpoeder", "tarwebloem", "eieren"),
            ("pl", "cukier", "mleko w proszku", "mąka pszenna", "jaja")
        ]
        for (code, sugar, milk, wheat, egg) in cases {
            let analysis = label(code, [Ingredient(text: sugar, translation: ""), Ingredient(text: milk, translation: ""),
                                        Ingredient(text: wheat, translation: ""), Ingredient(text: egg, translation: "")])
            XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.milk])).level, .contains, code)
            XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.gluten])).level, .contains, code)
            XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.eggs])).level, .contains, code)
            // Gegenprobe: Fisch steht nicht drin. Ohne englische Fassung trotzdem keine Entwarnung, nur "unklar".
            let fish = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.fish]))
            XCTAssertEqual(fish.level, .unclear, code)
            XCTAssertEqual(fish.unmatched.count, 4, code)
            XCTAssertEqual(AllergenCheck.nextStep(fish, personName: nil), T("next.unmatched"), code)
        }
    }

    /// F1: Die englische Fassung je Zutat wird immer mit abgeglichen; fehlt sie, gibt es kein "nichts gefunden".
    func testMatchTextIsAlwaysChecked() {
        let milk = AllergyProfile(allergens: [.milk])
        // Ein Wort, das keine Liste kennt ("besciamella" enthält Milch): ohne englische Fassung "unklar", nie "nichts gefunden".
        let bare = label("it", [Ingredient(text: "besciamella", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: bare, profile: milk).level, .unclear)
        // Leere englische Fassung zählt wie fehlend.
        let empty = label("it", [Ingredient(text: "besciamella", translation: "", matchEN: "  ")])
        XCTAssertEqual(AllergenCheck.verdict(for: empty, profile: milk).level, .unclear)
        // Mit englischer Fassung: "enthält".
        let matched = label("it", [Ingredient(text: "besciamella", translation: "", matchEN: "béchamel sauce (milk, butter)")])
        XCTAssertEqual(AllergenCheck.verdict(for: matched, profile: milk).level, .contains)
        // Gegenprobe: Alle Zeilen haben ihre englische Fassung und nichts passt: "nichts gefunden" bleibt möglich.
        let clean = label("it", [Ingredient(text: "zucchero", translation: "", matchEN: "sugar"),
                                 Ingredient(text: "farina di riso", translation: "", matchEN: "rice flour")])
        XCTAssertEqual(AllergenCheck.verdict(for: clean, profile: milk).level, .nothingFound)
        // Spuren-Satz: ohne englische Fassung keine Entwarnung, mit ihr wird er abgeglichen.
        var traces = clean
        traces.tracesOriginal = "Può contenere tracce di besciamella."
        XCTAssertEqual(AllergenCheck.verdict(for: traces, profile: milk).level, .unclear)
        traces.tracesEN = "May contain traces of milk."
        XCTAssertEqual(AllergenCheck.verdict(for: traces, profile: milk).level, .traces)
        // Deutsche und englische Etiketten brauchen keine englische Fassung (der Abgleich kennt sie selbst).
        let german = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Reismehl", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: german, profile: milk).level, .nothingFound)
        // Unbekannte Sprache ohne englische Fassung: keine Entwarnung.
        let unknown = label("", [Ingredient(text: "Zucker", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: unknown, profile: milk).level, .unclear)
    }

    /// F1/F7: Gerätesprache Japanisch (Übersetzung auf Japanisch), Etikett auf Türkisch: Nur die englische Fassung trägt.
    func testDeviceLanguageDiffersFromAppLanguage() {
        let milk = AllergyProfile(allergens: [.milk])
        let turkish = label("tr", [Ingredient(text: "yağsız süt tozu", translation: "脱脂粉乳", matchEN: "skimmed milk powder")])
        XCTAssertEqual(AllergenCheck.verdict(for: turkish, profile: milk).level, .contains)
        let withoutEnglish = label("tr", [Ingredient(text: "yağsız süt tozu", translation: "脱脂粉乳")])
        XCTAssertEqual(AllergenCheck.verdict(for: withoutEnglish, profile: milk).level, .unclear)
        let polish = label("pl", [Ingredient(text: "serwatka", translation: "ホエイ")])
        XCTAssertEqual(AllergenCheck.verdict(for: polish, profile: milk).level, .contains)
        // Die Sprache der Übersetzung ist die, die der Kern an den Dienst schickt (erste Sprache des Geräts).
        XCTAssertEqual(AllergenAnalysis.appLanguage, String(AppLanguage.current.prefix(2)).lowercased())
        // Berichtigen auf einem japanischen Gerät: geänderte Zeile eines italienischen Etiketts wird vermerkt.
        let italian = label("it", [Ingredient(text: "zucchero", translation: "砂糖", matchEN: "sugar")])
        let corrected = italian.corrected(text: "zucchero\nbesciamella", traces: "", checkedWhole: true, appLanguage: "ja")
        XCTAssertEqual(corrected.untranslated, ["besciamella"])
        XCTAssertEqual(corrected.ingredients[0].matchEN, "sugar")
        XCTAssertNil(corrected.ingredients[1].matchEN)
    }

    /// P1 (Rest): App auf Italienisch, Etikett auf Italienisch: Eine berichtigte Zeile wird trotzdem vermerkt, weil der
    /// Abgleich Italienisch nicht mit allen Decknamen kennt.
    func testCorrectionSameForeignLanguageIsMarked() {
        let analysis = label("it", [Ingredient(text: "zucchero", translation: "", matchEN: "sugar"),
                                    Ingredient(text: "latte scr…", translation: "", matchEN: "skimmed m…")])
        let whole = analysis.corrected(text: "zucchero\nlatte scremato in polvere", traces: "", checkedWhole: true, appLanguage: "it")
        XCTAssertTrue(analysis.correctionNeedsCare(appLanguage: "it"))
        XCTAssertEqual(whole.untranslated, ["latte scremato in polvere"])
        XCTAssertEqual(AllergenCheck.verdict(for: whole, profile: AllergyProfile(allergens: [.milk])).level, .contains)
        XCTAssertEqual(AllergenCheck.verdict(for: whole, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
        // Geänderter Spuren-Satz wird ebenfalls vermerkt und bleibt es bei der nächsten Berichtigung.
        let traces = whole.corrected(text: "zucchero", traces: "Può contenere tracce di pesce.", checkedWhole: true, appLanguage: "it")
        XCTAssertEqual(traces.untranslated, ["Può contenere tracce di pesce."])
        XCTAssertEqual(traces.corrected(text: "zucchero", traces: "Può contenere tracce di pesce.", checkedWhole: true,
                                        appLanguage: "it").untranslated, ["Può contenere tracce di pesce."])
        XCTAssertEqual(AllergenCheck.verdict(for: traces, profile: AllergyProfile(allergens: [.fish])).level, .traces)
        // Gegenprobe: Deutsches Etikett, App Deutsch: nichts vermerkt.
        let german = label("de", [Ingredient(text: "Zucker", translation: "")])
        XCTAssertFalse(german.correctionNeedsCare(appLanguage: "de"))
        XCTAssertNil(german.corrected(text: "Zucker\nReismehl", traces: "", checkedWhole: true, appLanguage: "de").untranslated)
    }

    /// F1: Ältere gespeicherte Prüfungen ohne die neuen Felder laden weiter; neue Felder werden gelesen und gespeichert.
    @MainActor
    func testStoredChecksWithoutMatchFieldStillLoad() throws {
        let old = #"{"is_food":true,"kind":"label","product":{"name":"Biscotti","brand":""},"list_readable":"full","label_language":"it","ingredients":[{"text":"latte","translation":"Milch"}],"findings":[],"traces_original":"","traces_statement":"","dishes":[],"note":"","tip":""}"#
        let decoded = try JSONDecoder().decode(AllergenAnalysis.self, from: Data(old.utf8))
        XCTAssertNil(decoded.ingredients[0].matchEN)
        XCTAssertNil(decoded.tracesEN)
        let fresh = #"{"is_food":true,"kind":"label","product":{"name":"Biscotti","brand":""},"list_readable":"full","label_language":"it","ingredients":[{"text":"besciamella","translation":"Béchamel","match_en":"bechamel (milk)"}],"findings":[],"traces_original":"tracce di pesce","traces_statement":"Spuren von Fisch","traces_en":"traces of fish","dishes":[],"claims":[],"note":"","tip":""}"#
        let analysis = try JSONDecoder().decode(AllergenAnalysis.self, from: Data(fresh.utf8))
        XCTAssertEqual(analysis.ingredients[0].matchEN, "bechamel (milk)")
        XCTAssertEqual(analysis.tracesEN, "traces of fish")
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let check = Check(analysis: analysis, photo: nil)
        container.mainContext.insert(check)
        XCTAssertEqual(check.analysis, analysis)
        // Gespeicherte ältere Prüfung (ohne Felder) über Check: lädt, Urteil ohne Entwarnung.
        let legacy = Check(analysis: decoded, photo: nil)
        legacy.analysisData = Data(old.utf8)
        container.mainContext.insert(legacy)
        let loaded = try XCTUnwrap(legacy.analysis)
        XCTAssertEqual(AllergenCheck.verdict(for: loaded, profile: AllergyProfile(allergens: [.milk])).level, .contains)
        XCTAssertEqual(AllergenCheck.verdict(for: loaded, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
    }

    /// F1: Die Wortliste der sechs Sprachen ohne Fehlalarme an Alltagszutaten, jeweils mit Gegenprobe.
    func testForeignWordListFalseAlarms() {
        let none: [(Allergen, String)] = [
            (.milk, "lattuga"), (.milk, "laitue"), (.milk, "lechuga"), (.milk, "deleite"), (.eggs, "bœuf"), (.eggs, "boeuf"),
            (.eggs, "nuova ricetta"), (.fish, "pesche"), (.milk, "leche de coco"), (.milk, "lait de coco"), (.milk, "latte di cocco"),
            (.milk, "kokosmelk"), (.milk, "mleko kokosowe"), (.milk, "beurre de cacao"), (.milk, "burro di cacao"),
            (.milk, "acide lactique"), (.milk, "acido lattico"), (.milk, "ácido láctico"), (.milk, "melkzuur"), (.milk, "kwas mlekowy"),
            (.milk, "mleczan sodu"), (.milk, "pindakaas"), (.nuts, "noix de coco"), (.nuts, "noix de muscade"), (.nuts, "nuez moscada"),
            (.nuts, "noce moscata"), (.nuts, "noz-moscada"), (.nuts, "kokosnoot"), (.nuts, "nootmuskaat"), (.nuts, "orzeszki ziemne"),
            (.nuts, "orzeszki piniowe"), (.nuts, "pine nuts"), (.nuts, "cajun spice"), (.gluten, "grano saraceno"),
            (.gluten, "trigo sarraceno"), (.gluten, "farine de sarrasin"), (.gluten, "blé noir"), (.gluten, "boekweit"),
            (.gluten, "semoule de maïs"), (.gluten, "sémola de maíz"), (.gluten, "granturco"), (.gluten, "mąka gryczana"),
            (.gluten, "bez glutenu"), (.molluscs, "papryka ostra"), (.molluscs, "leche en polvo"), (.molluscs, "oesterzwammen"),
            (.lupin, "lubina"), (.peanuts, "ziemniaki"), (.fish, "aus Sardinien"), (.soy, "lecitina di girasole"),
            (.soy, "lécithine de tournesol"), (.milk, "creamed coconut"), (.molluscs, "Malzextrakt")
        ]
        for (allergen, text) in none {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure ?? false, false, "\(text) → \(allergen)")
        }
        // Gegenproben: echte Allergene in denselben Wendungen bleiben Treffer.
        let sure: [(Allergen, String)] = [
            (.milk, "lait entier"), (.milk, "leche entera"), (.milk, "latte intero"), (.milk, "leite gordo"), (.milk, "volle melk"),
            (.milk, "mleko pełne"), (.peanuts, "pindakaas"), (.peanuts, "orzeszki ziemne"), (.nuts, "noix de cajou"),
            (.nuts, "nocciole"), (.nuts, "orzechy laskowe"), (.gluten, "farine de blé"), (.gluten, "żyto"), (.molluscs, "ostras"),
            (.lupin, "altramuces"), (.fish, "sardinas"), (.soy, "lecitina de soja"), (.milk, "coconut milk, whole milk"),
            (.eggs, "huevos"), (.eggs, "œufs"), (.molluscs, "małże"), (.molluscs, "malze"), (.gluten, "słód jęczmienny")
        ]
        for (allergen, text) in sure {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(text) → \(allergen)")
        }
        XCTAssertEqual(Detector.find(.soy, in: "lecitina")?.sure, false)
    }

    /// F3: weitere Decknamen (Deutsch, Englisch), auch im Spuren-Satz.
    func testHiddenNamesRound2() {
        let sure: [(Allergen, String)] = [
            (.milk, "Topfen"), (.milk, "Schlagobers"), (.milk, "Emmentaler"), (.milk, "Gouda"), (.milk, "Edamer"), (.milk, "Feta"),
            (.milk, "Pecorino"), (.milk, "Grana Padano"), (.milk, "Cheddar"), (.milk, "Crème fraîche"), (.milk, "Creme fraiche"),
            (.milk, "Skyr"), (.milk, "Halloumi"), (.milk, "Paneer"), (.milk, "Lactalbumin"), (.milk, "dairy"), (.milk, "Obers"),
            (.eggs, "Trockenei"), (.eggs, "Flüssigei"), (.eggs, "Frischei"), (.eggs, "Eischnee"), (.eggs, "Eiprodukte"),
            (.eggs, "Albumin"), (.eggs, "Baiser"), (.fish, "Seehecht"), (.fish, "Pangasius"), (.fish, "Zander"), (.fish, "Rotbarsch"),
            (.fish, "Scholle"), (.fish, "hake"), (.fish, "tilapia"), (.crustaceans, "Schalentiere"), (.crustaceans, "shellfish"),
            (.molluscs, "Weichtiere"), (.molluscs, "abalone"), (.molluscs, "whelks"), (.gluten, "Graupen"), (.gluten, "Freekeh"),
            (.sulphites, "potassium bisulphite")
        ]
        for (allergen, text) in sure {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(text) → \(allergen)")
        }
        // Gegenproben: Lactalbumin ist Milch, kein Ei; Emmentaler bleibt kein Gluten; Edamame ist Soja, kein Käse.
        XCTAssertNil(Detector.find(.eggs, in: "Lactalbumin"))
        XCTAssertNil(Detector.find(.gluten, in: "Emmentaler"))
        XCTAssertNil(Detector.find(.milk, in: "Edamame"))
        XCTAssertNil(Detector.find(.milk, in: "Hopfen, Tropfen"))
        // Spuren-Satz mit den neuen Namen.
        let traces = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Schalentieren und Weichtieren enthalten.")
        XCTAssertEqual(AllergenCheck.detect(.crustaceans, in: traces)?.status, .traces)
        XCTAssertEqual(AllergenCheck.detect(.molluscs, in: traces)?.status, .traces)
    }

    /// F4: Umschrift ohne Umlaute (ae, oe, ue).
    func testUmlautSpelling() {
        XCTAssertEqual(Detector.find(.milk, in: "Kaese")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Haselnuesse")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Erdnuesse")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Schalenfruechte")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Gruenkern")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Suessmolkenpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Ruehrei")?.sure, true)
        // Gegenproben: Erdnüsse und Kokosnüsse sind auch in Umschrift keine Schalenfrüchte; Grünkohl ist kein Gluten.
        XCTAssertNil(Detector.find(.nuts, in: "Erdnuesse"))
        XCTAssertNil(Detector.find(.nuts, in: "Kokosnuesse"))
        XCTAssertNil(Detector.find(.nuts, in: "Muskatnuesse"))
        XCTAssertNil(Detector.find(.gluten, in: "Gruenkohl"))
        for text in ["Moehren", "Kuemmel", "Aloe Vera", "Muesli-Mischung mit Rosinen"] {
            XCTAssertTrue(Allergen.allCases.allSatisfy { Detector.find($0, in: text) == nil }, text)
        }
        XCTAssertTrue(Detector.findCustom("Kümmel", in: "Kuemmel"))
    }

    /// F5: Mehr als 80 Zutaten: der Rest wird nicht abgeglichen, die Liste gilt dann nur als teilweise gelesen.
    func testMoreThan80IngredientsIsPartial() {
        let many = label("de", (1...81).map { Ingredient(text: "Zutat \($0)", translation: "") })
        let cleaned = many.cleaned
        XCTAssertEqual(cleaned.ingredients.count, 80)
        XCTAssertEqual(cleaned.listReadable, .partial)
        XCTAssertEqual(AllergenCheck.verdict(for: cleaned, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
        // Gegenprobe: genau 80 Zutaten bleiben ganz gelesen.
        let exact = label("de", (1...80).map { Ingredient(text: "Zutat \($0)", translation: "") }).cleaned
        XCTAssertEqual(exact.listReadable, .full)
        XCTAssertEqual(AllergenCheck.verdict(for: exact, profile: AllergyProfile(allergens: [.fish])).level, .nothingFound)
    }

    /// F6: Fehlalarme mit Bindestrich und zusammengeschrieben, mit Gegenproben.
    func testHyphenFalseAlarms() {
        for text in ["Kokos-Milch", "Soja-Joghurt", "Hafer-Sahne", "Kokosnuss-Sahne", "Cashewmilch", "Cashew-Joghurt", "Mangobutter",
                     "Butterpilze", "Butter-Pilze"] {
            XCTAssertNil(Detector.find(.milk, in: text), text)
        }
        XCTAssertNil(Detector.find(.molluscs, in: "Schneckennudeln"))
        XCTAssertNil(Detector.find(.molluscs, in: "Nudelschnecken"))
        XCTAssertNil(Detector.find(.molluscs, in: "Schnecken-Nudeln"))
        XCTAssertNil(Detector.find(.nuts, in: "Nussschinken"))
        XCTAssertNil(Detector.find(.nuts, in: "Nuss-Schinken"))
        XCTAssertNil(Detector.find(.nuts, in: "Kokosnuss-Sahne"))
        XCTAssertNil(Detector.find(.fish, in: "Codex"))
        // Gegenproben: echte Allergene bleiben, auch neben einer Ausnahme und über den Bindestrich hinweg.
        XCTAssertEqual(Detector.find(.gluten, in: "Hafer-Sahne")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Cashew-Joghurt")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Haselnuss-Milchschokolade")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Kokos-Milchpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Fruchtzubereitung (Kokos, Milch)")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Kokos-Milch, Vollmilch")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Butter-Croissant")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "Weinbergschnecken")?.sure, true)
        XCTAssertEqual(Detector.find(.fish, in: "cod")?.sure, true)
        XCTAssertEqual(Detector.find(.fish, in: "cod liver oil")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Nuss-Nougat-Creme")?.sure, true)
    }

    /// F2: Gruppen werden mit Kennung gespeichert; alte Einträge mit Titel in jeder der acht Sprachen werden umgestellt.
    func testGroupsStoredByIDInAllLanguages() throws {
        let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
        for group in IntoleranceGroup.all {
            for code in codes {
                let title = group.localizedTitle(language: code)
                XCTAssertEqual(IntoleranceGroup.group(for: title)?.id, group.id, "\(code): \(title)")
                XCTAssertEqual(AllergyProfile.cleanedCustom([title]), [group.storageKey], "\(code): \(title)")
            }
            XCTAssertEqual(IntoleranceGroup.group(for: group.storageKey)?.id, group.id)
        }
        // Die Titel kommen wirklich aus der jeweiligen Sprache.
        XCTAssertEqual(IntoleranceGroup.all[0].localizedTitle(language: "it"), "Lattosio")
        XCTAssertEqual(IntoleranceGroup.all[0].localizedTitle(language: "pl"), "Laktoza")
        // Umstellen beim Laden (Ich) und beim Lesen weiterer Personen.
        var answers = OnboardingAnswers()
        answers["custom"] = #"["Lattosio","Kiwi","Glutaminian"]"#
        XCTAssertEqual(AllergyProfile(answers: answers).custom, ["group:lactose", "Kiwi", "group:glutamate"])
        let stored = #"{"allergens":["milk"],"custom":["Lactosa","lactose","Kiwi"],"severity":"severe"}"#
        let person = try JSONDecoder().decode(AllergyProfile.self, from: Data(stored.utf8))
        XCTAssertEqual(person.custom, ["group:lactose", "Kiwi"])
        XCTAssertEqual(person.severity, .severe)
        // Die ganze Gruppe wird abgeglichen, nicht nur das Wort (vorher fehlten Molke und Magermilchpulver).
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "Magermilchpulver"))
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "Süßmolkenpulver"))
        XCTAssertTrue(Detector.findCustom("Lattosio", in: "Molke"))
        XCTAssertTrue(Detector.findCustom("group:glutamate", in: "Geschmacksverstärker E 621"))
        XCTAssertFalse(Detector.findCustom("group:lactose", in: "Kokosmilch"))
        XCTAssertFalse(Detector.findCustom("group:lactose", in: "Kokos-Milch"))
        // Gezeigt wird der Titel, nie die Kennung.
        let profile = AllergyProfile(allergens: [], custom: ["group:lactose"])
        let verdict = AllergenCheck.verdict(for: try demo(), profile: profile)
        XCTAssertEqual(verdict.contains.first?.title, IntoleranceGroup.all[0].title)
        XCTAssertFalse(ShieldView.sentence(for: Person(id: Person.meID, name: "Ich", profile: profile)).contains("group:"))
        XCTAssertEqual(CardContent(profile: profile, language: .polish).custom, ["Laktoza"])
        // Lauf 4 (N11): Türkisch hat jetzt eigene Gruppentitel (vorher stand hier der Titel in der Sprache der App;
        // das war genau der Fehler, dass die Karte auf Türkisch einen deutschen Titel zeigte).
        XCTAssertEqual(CardContent(profile: profile, language: .turkish).custom, ["Laktoz"])
        // Unbekannte Kennung bleibt ein eigener Eintrag.
        XCTAssertNil(IntoleranceGroup.group(for: "group:kiwi"))
    }

    /// P6 (Rest): Nach einem Verbot bleibt der Wunsch gemerkt; nach späterer Erlaubnis ist der Schalter von selbst wieder an.
    func testReminderComesBackAfterPermission() {
        let denied = RecheckReminder.synced(enabled: true, paused: false, permission: .denied)
        XCTAssertFalse(denied.enabled)
        XCTAssertTrue(denied.paused)
        XCTAssertTrue(denied.denied)
        let allowed = RecheckReminder.synced(enabled: denied.enabled, paused: denied.paused, permission: .allowed)
        XCTAssertTrue(allowed.enabled)
        XCTAssertFalse(allowed.paused)
        XCTAssertFalse(allowed.denied)
        // Gegenprobe: selbst ausgeschaltet (kein Wunsch) bleibt aus, auch mit Erlaubnis.
        XCTAssertFalse(RecheckReminder.synced(enabled: false, paused: false, permission: .allowed).enabled)
        XCTAssertFalse(RecheckReminder.synced(enabled: false, paused: false, permission: .denied).paused)
    }

    /// P7: Die Rückfrage bei "Alle Daten löschen" nennt, was in Spurenfrei gelöscht wird (eigener Text über `AppConfig(texts:)`).
    func testDeleteMessageIsOwnText() {
        let text = AppRecipe.config.texts["settings.delete.message"]
        XCTAssertEqual(text, T("delete.message"))
        XCTAssertNotEqual(text, "delete.message")
        XCTAssertFalse(text?.isEmpty ?? true)
    }

    // MARK: Prüfrunde 26.12., Lauf 2 (Design)

    /// D6: Bei schwerer Allergie sind Spuren und "möglich" rot (gestrichelt), nie gelb. Gelb nur ohne schwere Allergie.
    func testMarkColorFollowsSeverity() throws {
        XCTAssertEqual(FindingStatus.contains.tone(tracesMatter: true), .red)
        XCTAssertEqual(FindingStatus.traces.tone(tracesMatter: true), .redDashed)
        XCTAssertEqual(FindingStatus.possible.tone(tracesMatter: true), .redDashed)
        XCTAssertEqual(FindingStatus.contains.tone(tracesMatter: false), .red)
        XCTAssertEqual(FindingStatus.traces.tone(tracesMatter: false), .yellow)
        XCTAssertEqual(FindingStatus.possible.tone(tracesMatter: false), .paleYellow)
        XCTAssertTrue(MarkTone.redDashed.dashed)
        XCTAssertFalse(MarkTone.red.dashed)
        // Lauf 6 (D30): Spur ohne schwere Allergie ist jetzt ein gestrichelter Bernstein-Unterstrich (vorher gelbe Fläche).
        XCTAssertTrue(MarkTone.yellow.dashed)

        // Bild 3-ergebnis (Ich, schwer): Erdnüsse und Sesam stehen markiert, aber keine Markierung ist gelb.
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let marking = LabelMarking.make(analysis, profile: severe, translated: false)
        let severeTones = (marking.ingredients + marking.traces).compactMap { $0.status?.tone(tracesMatter: severe.severity.tracesMatter) }
        XCTAssertTrue(severeTones.contains(.redDashed))
        XCTAssertFalse(severeTones.contains(.yellow))
        XCTAssertFalse(severeTones.contains(.paleYellow))

        // Bild 3-ergebnis-mia (nicht schwer, Erdnüsse): Spuren gelb.
        let mild = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let mildMarking = LabelMarking.make(analysis, profile: mild, translated: false)
        let mildTones = (mildMarking.ingredients + mildMarking.traces).compactMap { $0.status?.tone(tracesMatter: mild.severity.tracesMatter) }
        XCTAssertTrue(mildTones.contains(.yellow))
        XCTAssertFalse(mildTones.contains(.redDashed))

        // Pad Thai (Gericht, die KI vermutet Erdnüsse): bei schwerer Allergie ein möglicher Treffer, der rot gezeigt wird.
        var dish = analysis
        dish.kind = .dish
        dish.ingredients = []
        dish.listReadable = .partial
        dish.findings = [Finding(allergen: .peanuts, status: .contains, evidence: "Erdnüsse auf dem Teller sichtbar")]
        let verdict = AllergenCheck.verdict(for: dish, profile: severe)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertTrue(verdict.tracesMatter)
        XCTAssertFalse(verdict.possible.isEmpty)
        XCTAssertTrue(verdict.possible.allSatisfy { $0.status.tone(tracesMatter: verdict.tracesMatter) == .redDashed })
    }

    /// D7: Begrüßung mit dem angestrichenen Etikett, zwei Zeilen und einer Fußzeile; das Bild liegt in der App.
    func testWelcomeShowsMarkedLabel() throws {
        let welcome = try XCTUnwrap(AppRecipe.questions.first { $0.id == "welcome" })
        guard case .showcase(let imageName, let lines, let footnote) = welcome.kind else { return XCTFail("keine Showcase-Seite") }
        XCTAssertEqual(imageName, "welcome_label")
        XCTAssertEqual(lines.count, 2)
        XCTAssertNotNil(footnote)
        XCTAssertNotNil(UIImage(named: "welcome_label"))
        XCTAssertFalse(T("q.welcome.sub").isEmpty)
    }

    /// D8: Kurzer Name "Nüsse" im Start-Satz, keine Silbentrennung, Einzahl beim erneuten Prüfen.
    func testStartSentenceShortNamesAndSingular() {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.peanuts, .nuts]))
        let sentence = ShieldView.sentence(for: me)
        XCTAssertTrue(sentence.contains(Allergen.nuts.shortTitle))
        if Allergen.nuts.shortTitle != Allergen.nuts.title {
            XCTAssertFalse(sentence.contains(Allergen.nuts.title))
        }
        XCTAssertEqual(Allergen.milk.shortTitle, Allergen.milk.title)

        let joined = ShieldView.unhyphenated("ohne Schalenfrüchte")
        XCTAssertEqual(joined.replacingOccurrences(of: "\u{2060}", with: ""), "ohne Schalenfrüchte")
        XCTAssertEqual(joined.components(separatedBy: " ").count, 2)
        XCTAssertTrue(joined.contains("\u{2060}"))

        XCTAssertEqual(ShieldView.recheckDetail(count: 1), T("home.recheck.sub.one"))
        XCTAssertEqual(ShieldView.recheckDetail(count: 3), T("home.recheck.sub"))
        XCTAssertNotEqual(ShieldView.recheckDetail(count: 1), ShieldView.recheckDetail(count: 2))
    }

    /// D9: ruhige Bezahlseite mit eigenem Satz "was gratis bleibt".
    func testPaywallIsCalm() {
        guard case .calm = AppRecipe.theme.layout.paywall else { return XCTFail("Bezahlseite nicht .calm") }
        XCTAssertEqual(AppRecipe.paywall.freeNote, T("paywall.free", AppRecipe.config.freeScans))
    }

    /// D10: Allergen-Symbole eindeutig, vorhanden und nicht doppelt mit der Stärke; Stärke-Auswahl ohne Symbole.
    func testSymbolsUniqueAndSeverityWithoutSymbols() throws {
        let symbols = Allergen.allCases.map(\.symbol)
        XCTAssertEqual(Set(symbols).count, symbols.count)
        XCTAssertTrue(Set(symbols).isDisjoint(with: Severity.allCases.map(\.symbol)))
        for symbol in symbols { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
        let severity = try XCTUnwrap(AppRecipe.questions.first { $0.id == "severity" })
        guard case .choice(let options) = severity.kind else { return XCTFail("keine Auswahl") }
        XCTAssertEqual(options.count, Severity.allCases.count)
        // Lauf 7 (D48, Design-Entscheid): Stufen-Symbole statt gar keiner (vorher `systemImage == nil`); die alten
        // mehrdeutigen Bildchen (`Severity.symbol`) bleiben aus dem Fragebogen draußen.
        XCTAssertEqual(options.map(\.systemImage), Severity.allCases.map { Optional($0.levelSymbol) })
        XCTAssertTrue(Set(options.compactMap(\.systemImage)).isDisjoint(with: Severity.allCases.map(\.symbol)))
        XCTAssertEqual(ShieldPlanView.steps.count, 3)
    }

    /// D11: Produkte nach Marke und Name gruppiert, neueste Prüfung vorn; Gerichte bleiben einzeln.
    @MainActor
    func testShelfGroupsByBrandAndName() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ name: String, brand: String, daysAgo: Int, kind: CheckKind = .label) -> Check {
            var copy = analysis
            copy.product = ProductInfo(name: name, brand: brand)
            copy.kind = kind
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let oldest = check("Knusper-Müsli Beere", brand: "Hofgold", daysAgo: 120)
        let newest = check("knusper müsli beere", brand: "Hofgold", daysAgo: 0)
        let middle = check("Knusper-Müsli Beere", brand: "Hofgold", daysAgo: 30)
        let otherBrand = check("Knusper-Müsli Beere", brand: "Kornkraft", daysAgo: 5)
        let dish1 = check("", brand: "", daysAgo: 1, kind: .dish)
        let dish2 = check("", brand: "", daysAgo: 2, kind: .dish)
        let groups = ShelfGroup.make([oldest, newest, middle, otherBrand, dish1, dish2])
        XCTAssertEqual(groups.count, 4)
        XCTAssertTrue(groups[0].latest === newest)
        XCTAssertEqual(groups[0].count, 3)
        XCTAssertTrue(groups[0].checks.last === oldest)
        XCTAssertEqual(groups.filter { $0.count == 1 }.count, 3)
        XCTAssertTrue(groups.contains { $0.latest === otherBrand && $0.count == 1 })
        XCTAssertTrue(CheckRow.countLine(3, latest: .now).contains("3"))
    }

    // MARK: - Prüfrunde 26.12., Lauf 3 (Funktion)

    /// G1: Eigene Einträge werden auch in Zusammensetzungen und in der Mehrzahl gefunden (vorher falsche Entwarnung).
    func testCustomEntriesInCompoundsAndPlural() {
        let pairs: [(String, String)] = [
            ("Zwiebel", "Röstzwiebeln"), ("Zwiebeln", "Zwiebelpulver"), ("Zwiebeln", "Zwiebel"), ("Erdbeeren", "Erdbeerpüree"),
            ("Erdbeere", "Walderdbeeren"), ("Kiwi", "Goldkiwi"), ("Tomate", "Cocktailtomaten"), ("Tomaten", "Tomate"),
            ("Banane", "Trockenbananen"), ("Apfel", "Bratapfelstücke"), ("Mais", "Zuckermais"), ("Paprika", "Gemüsepaprika"),
            ("Kiwis", "Kiwi"), ("Hefe", "Bierhefe"), ("Äpfel", "Apfelstücke"), ("Apfel", "Aepfel"), ("Tomate", "cherry tomatoes"),
            ("Strawberry", "strawberries"), ("Peaches", "peach puree"), ("Reis", "Basmatireis"), ("Bohnen", "Sojabohnen"),
            ("Kiwi", "Fruchtmischung (Erdbeere, Kiwi)"), ("Rote Bete", "Rote Bete Saft")
        ]
        for (entry, text) in pairs { XCTAssertTrue(Detector.findCustom(entry, in: text), "\(entry) in \(text)") }
        // Gegenproben: Grundform steckt in einem anderen Alltagswort.
        let none: [(String, String)] = [
            ("Kiwi", "Himbeere"), ("Kiwi", "Erdbeere"), ("Ananas", "Bananen | bananas"), ("Apfel", "Granatapfelkerne"),
            ("Apple", "pineapple juice"), ("Reis", "Preiselbeeren"), ("Reis", "Wassereis"), ("Wein", "Wildschwein"),
            ("Erbsen", "dried herbs"), ("Lamm", "Flammkuchen"), ("Hirse", "Hirschgulasch"), ("Rind", "Zimtrinde"),
            ("Chicken", "chickpeas"), ("Peas", "chickpeas"), ("Mais", "Mainz"), ("Pute", "kaputt"), ("Birne", "Bier")
        ]
        for (entry, text) in none { XCTAssertFalse(Detector.findCustom(entry, in: text), "\(entry) in \(text)") }
        XCTAssertEqual(Detector.customStem("zwiebeln"), "zwiebel")
        XCTAssertEqual(Detector.customStem("erdbeeren"), "erdbeer")
        XCTAssertEqual(Detector.customStem("mais"), "mais")
        XCTAssertEqual(Detector.customStem("tomatoes"), "tomato")
        XCTAssertEqual(Detector.customStem("grapes"), "grape")
        XCTAssertEqual(Detector.customStem("chicken"), "chicken")
        // Abnahme: Profil "Zwiebeln", Etikett "Röstzwiebeln" → enthält.
        let profile = AllergyProfile(allergens: [], custom: ["Zwiebeln"])
        let fried = label("de", [Ingredient(text: "Kartoffeln", translation: ""), Ingredient(text: "Röstzwiebeln", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: fried, profile: profile).level, .contains)
        let plain = label("de", [Ingredient(text: "Kartoffeln", translation: ""), Ingredient(text: "Salz", translation: "")])
        // Lauf 9 (T3): App-Sprache ausdrücklich Deutsch. Sonst gilt das deutsche Etikett auf einem Gerät in einer anderen
        // Sprache als fremd, und Zeilen ohne Übersetzung bleiben für eigene Einträge ungeprüft ("unklar").
        XCTAssertEqual(AllergenCheck.verdict(for: plain, profile: profile, appLanguage: "de").level, .nothingFound)
        XCTAssertNotEqual(T("profile.custom.footer"), "profile.custom.footer")
    }

    /// G2: Eine Ausnahme mitten im Wort löscht die Milch nicht ("Kokosmilchschokolade" ist Milchschokolade).
    func testExclusionInsideWordKeepsMilk() {
        for text in ["Kokosmilchschokolade", "Mandelmilchschokolade", "Reismilchschokolade", "coconut milk chocolate",
                     "Hafermilchschokolade", "Füllung (Reismilchschokolade, Zucker)"] {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
        for text in ["Kokosmilch", "Kokos-Milch", "coconut milk", "Mandelmilch", "Füllung (Kokosmilch, Schokolade)",
                     "Kokosmilch, Zartbitterschokolade", "Zartbitterschokolade (Kakaomasse, Zucker, Kakaobutter)"] {
            XCTAssertNil(Detector.find(.milk, in: text), text)
        }
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "Reismilchschokolade"))
        XCTAssertFalse(Detector.findCustom("group:lactose", in: "Reismilch"))
        XCTAssertEqual(Detector.sections("Füllung (Kokosmilch, Schokolade)").count, 3)
    }

    /// G3: weitere Decknamen, die bisher fehlten.
    func testHiddenNamesRound3() {
        let sure: [(Allergen, String)] = [
            (.milk, "Camembert"), (.milk, "Brie"), (.milk, "Raclette"), (.milk, "vanilla custard"), (.eggs, "Eischaum"),
            (.eggs, "Mayo"), (.eggs, "Aioli"), (.eggs, "meringue"), (.gluten, "Brot"), (.gluten, "Zwieback"), (.gluten, "Croutons"),
            (.gluten, "Croûtons"), (.gluten, "Brötchen"), (.gluten, "Toastbrot"), (.gluten, "garlic bread"), (.fish, "Matjes"),
            (.fish, "Heilbutt"), (.fish, "Karpfen"), (.fish, "Wels"), (.fish, "Viktoriabarsch"), (.fish, "Dorade"), (.fish, "Sprotten"),
            (.fish, "Kaviar"), (.fish, "Bonito"), (.fish, "halibut"), (.fish, "sea bass"), (.fish, "dover sole"), (.fish, "sole fillets"),
            (.fish, "plaice"), (.fish, "carp"), (.fish, "catfish"), (.fish, "caviar"), (.crustaceans, "Kaisergranat"),
            (.molluscs, "mollusks"), (.sulphites, "Schweflige Säure"), (.milk, "crème"), (.milk, "emmental"), (.milk, "comté"),
            (.milk, "latticello"), (.molluscs, "calmar"), (.molluscs, "calmars"), (.peanuts, "amendoins"), (.gluten, "kasza manna"),
            (.gluten, "kaszy mannej")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        // Gegenproben zu den neuen Wörtern: Alltagszutaten ohne das Allergen.
        let none: [(Allergen, String)] = [
            (.gluten, "Brotaufstrich"), (.gluten, "Brotgewürz"), (.gluten, "bread spice"), (.gluten, "breadfruit"),
            (.gluten, "glutenfreies Brot"), (.gluten, "gluten free bread"), (.gluten, "Brombeeren"), (.gluten, "Brokkoli"),
            (.fish, "pomodori secchi al sole"), (.fish, "olio di semi di girasole"), (.fish, "huile de tournesol"),
            (.fish, "Carpaccio"), (.fish, "carpaccio di manzo"), (.fish, "Welsh cheddar"), (.fish, "Auberginenkaviar"),
            (.fish, "eggplant caviar"), (.fish, "Kaviarlinsen"), (.fish, "Belugalinsen"), (.milk, "custard powder"),
            (.milk, "custard apple"), (.milk, "crème de marrons"), (.milk, "crème de cassis"), (.milk, "crème de coco"),
            (.milk, "creme vegetal"), (.milk, "crème végétale"), (.milk, "Brioche"), (.eggs, "vegan mayo"), (.eggs, "Eisbergsalat"),
            (.crustaceans, "Granatapfel"), (.peanuts, "amêndoas"), (.gluten, "kasza gryczana"), (.gluten, "kasza jaglana")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
    }

    /// G4: Fehlalarme an Alltagszutaten; die Gegenproben bleiben Treffer.
    func testFalseAlarmsRound3() {
        let none: [(Allergen, String)] = [
            (.gluten, "Schmalz"), (.gluten, "Schweineschmalz"), (.gluten, "Gänseschmalz"), (.gluten, "Meersalz, feinkörnig"),
            (.gluten, "café en grano"), (.gluten, "maíz dulce en grano"), (.eggs, "Eierschwammerl"), (.eggs, "Eierschwämme"),
            (.soy, "Tamarinde"), (.soy, "tamarind paste"), (.milk, "Wasserkefir"), (.milk, "Butterfly pea flower"),
            (.sulphites, "ungeschwefelte Aprikosen"), (.sulphites, "Aprikosen, nicht geschwefelt"), (.crustaceans, "crab apple"),
            (.molluscs, "Schokoschnecke"), (.molluscs, "Quarkschnecke"), (.molluscs, "Pizzaschnecken")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
        let sure: [(Allergen, String)] = [
            (.milk, "Butterschmalz"), (.gluten, "Malzextrakt"), (.gluten, "Gerstenmalz"), (.gluten, "Einkornmehl"),
            (.gluten, "farina di grano tenero"), (.eggs, "Eiernudeln"), (.soy, "Tamari"), (.milk, "Kefir"), (.milk, "Butter"),
            (.sulphites, "geschwefelte Aprikosen"), (.crustaceans, "crab meat"), (.molluscs, "Weinbergschnecken"),
            (.molluscs, "Austernsoße")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
    }

    /// G5: Eine englische Fassung, die nur den fremden Text wiederholt, zählt wie keine: keine Entwarnung.
    func testCopiedMatchTextCountsAsMissing() {
        let milk = AllergyProfile(allergens: [.milk])
        let copied = label("it", [Ingredient(text: "besciamella", translation: "", matchEN: "besciamella")])
        let verdict = AllergenCheck.verdict(for: copied, profile: milk)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.unmatched, ["besciamella"])
        XCTAssertEqual(AllergenCheck.verdict(for: label("it", [Ingredient(text: "Besciamella", translation: "", matchEN: "besciamella ")]),
                                             profile: milk).level, .unclear)
        // Spuren-Satz nur wiederholt: ebenfalls keine Entwarnung.
        var traces = label("it", [Ingredient(text: "zucchero", translation: "", matchEN: "sugar")])
        traces.tracesOriginal = "Può contenere tracce di besciamella."
        traces.tracesEN = "Può contenere tracce di besciamella."
        XCTAssertEqual(AllergenCheck.verdict(for: traces, profile: milk).level, .unclear)
        // Gegenproben: echte englische Fassung; E-Nummern heißen überall gleich; deutsche Etiketten brauchen keine.
        let clean = label("it", [Ingredient(text: "zucchero", translation: "", matchEN: "sugar"),
                                 Ingredient(text: "E 330", translation: "", matchEN: "E 330")])
        XCTAssertEqual(AllergenCheck.verdict(for: clean, profile: milk).level, .nothingFound)
        let german = label("de", [Ingredient(text: "Zucker", translation: "", matchEN: "Zucker")])
        XCTAssertEqual(AllergenCheck.verdict(for: german, profile: milk).level, .nothingFound)
        XCTAssertTrue(AllergenAnalysis.isENumber("E 330"))
        XCTAssertTrue(AllergenAnalysis.isENumber("E471a"))
        XCTAssertFalse(AllergenAnalysis.isENumber("Erbse"))
        XCTAssertFalse(AllergenAnalysis.isENumber("besciamella"))
    }

    /// G6: Die Sammel-Erinnerung bleibt eine Mitteilung, wenn man nach Mitternacht und vor 10 Uhr öffnet.
    @MainActor
    func testCollectiveReminderNextMorning() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let calendar = Calendar.current
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 6, day: 10, hour: 15)))
        func check(_ name: String, daysAgo: Int) -> Check {
            var copy = analysis
            copy.product.name = name
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = evening.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let checks = [check("Sesam-Cracker", daysAgo: 100), check("Pesto", daysAgo: 120)]
        let first = RecheckReminder.plans(for: checks, now: evening, calendar: calendar)
        XCTAssertEqual(first.map(\.id), [RecheckReminder.idPrefix + "overdue"])
        XCTAssertEqual(first[0].keys.count, 2)
        let stored = RecheckReminder.updatedAnnounced([:], plans: first, checks: checks)
        // Am nächsten Morgen um 8 Uhr: weiterhin eine Sammel-Mitteilung um 10 Uhr, keine zwei einzelnen.
        let morning = try XCTUnwrap(calendar.date(byAdding: .hour, value: 17, to: evening))
        let next = RecheckReminder.plans(for: checks, now: morning, calendar: calendar, announced: stored)
        XCTAssertEqual(next.count, 1)
        XCTAssertEqual(next.first?.id, RecheckReminder.idPrefix + "overdue")
        XCTAssertEqual(next.first?.date, first[0].date)
        XCTAssertEqual(Set(next.first?.keys ?? []), Set(first[0].keys))
        // Gegenprobe: nur ein fälliges Produkt bleibt eine Einzelmitteilung.
        let single = RecheckReminder.plans(for: [checks[0]], now: evening, calendar: calendar)
        XCTAssertEqual(single.map(\.id), [RecheckReminder.idPrefix + checks[0].productKey])
    }

    /// G7: Ohne Erlaubnis für Mitteilungen wird keine Prüfung als gemeldet vermerkt.
    func testReminderNotMarkedWithoutPermission() {
        let now = Date.now
        let past = now.addingTimeInterval(-86_400), future = now.addingTimeInterval(86_400)
        let stored = ["old": past, "planned": future]
        let updated = ["old": past, "planned": future, "new": future]
        XCTAssertEqual(RecheckReminder.announcedToStore(stored: stored, updated: updated, enabled: true, allowed: false, now: now),
                       ["old": past])
        XCTAssertEqual(RecheckReminder.announcedToStore(stored: [:], updated: ["new": future], enabled: true, allowed: false, now: now),
                       [:])
        XCTAssertEqual(RecheckReminder.announcedToStore(stored: stored, updated: updated, enabled: true, allowed: true, now: now),
                       updated)
        XCTAssertNil(RecheckReminder.announcedToStore(stored: stored, updated: updated, enabled: false, allowed: true, now: now))
    }

    /// G8: Die Rückfrage beim Löschen nennt, wie viele Prüfungen gelöscht werden und was bleibt.
    @MainActor
    func testDeleteTextsNameTheCount() {
        XCTAssertEqual(ShelfGroup.deleteMessage(count: 3), T("shelf.delete.message", 3))
        XCTAssertTrue(ShelfGroup.deleteMessage(count: 3).contains("3"))
        XCTAssertEqual(ShelfGroup.deleteMessage(count: 1), T("shelf.delete.message.one"))
        XCTAssertEqual(ShelfGroup.deleteButton(count: 1), T("common.delete"))
        XCTAssertTrue(ShelfGroup.deleteButton(count: 4).contains("4"))
        XCTAssertTrue(CheckDetailView.deleteMessage(older: 2).contains("2"))
        XCTAssertEqual(CheckDetailView.deleteMessage(older: 0), T("detail.delete.message.one"))
        for key in ["shelf.delete.title", "shelf.delete.message.one", "detail.delete.only", "detail.delete.message.one"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    /// G9: Ältere gespeicherte Packungen ohne KI-Befund (so sahen vor Lauf 1 berichtigte Prüfungen aus) zeigen nie
    /// "nichts gefunden". Neue Prüfungen und Treffer bleiben unverändert.
    @MainActor
    func testLegacyCorrectedChecksNeverClear() throws {
        let json = #"{"is_food":true,"kind":"label","product":{"name":"Kekse","brand":""},"list_readable":"full","label_language":"de","ingredients":[{"text":"Zucker","translation":""},{"text":"Reismehl","translation":""}],"findings":[],"traces_original":"","traces_statement":"","dishes":[],"note":"","tip":""}"#
        let decoded = try JSONDecoder().decode(AllergenAnalysis.self, from: Data(json.utf8))
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let milk = AllergyProfile(allergens: [.milk])
        let fresh = Check(analysis: decoded, photo: nil)
        container.mainContext.insert(fresh)
        XCTAssertEqual(fresh.formatVersion, Check.currentFormat)
        let freshAnalysis = try XCTUnwrap(fresh.analysis)
        XCTAssertEqual(AllergenCheck.verdict(for: freshAnalysis, profile: milk).level, .nothingFound)
        let legacy = Check(analysis: decoded, photo: nil)
        legacy.formatVersion = nil
        container.mainContext.insert(legacy)
        let loaded = try XCTUnwrap(legacy.analysis)
        XCTAssertEqual(loaded.listReadable, .partial)
        XCTAssertEqual(AllergenCheck.verdict(for: loaded, profile: milk).level, .unclear)
        // Treffer bleiben Treffer.
        var withMilk = decoded
        withMilk.ingredients.append(Ingredient(text: "Vollmilchpulver", translation: ""))
        XCTAssertEqual(AllergenCheck.verdict(for: withMilk.migratedLegacy, profile: milk).level, .contains)
        // Gegenproben: mit KI-Befund oder nur teilweise gelesen bleibt alles, wie es war.
        var withFinding = decoded
        withFinding.findings = [Finding(allergen: .nuts, status: .possible, evidence: "Nüsse")]
        XCTAssertEqual(withFinding.migratedLegacy.listReadable, .full)
        var dish = decoded
        dish.kind = .dish
        XCTAssertEqual(dish.migratedLegacy, dish)
        // Nach einer Berichtigung gilt der neue Stand.
        legacy.update(loaded)
        XCTAssertEqual(legacy.formatVersion, Check.currentFormat)
    }

    /// G10, geändert in Lauf 6 (D32, Design-Entscheid): Der Hinweis "Erneut prüfen" ist grau mit Kreispfeil, nie rot
    /// oder bernstein, damit rote Zeilen in "Produkte" nur Produkte mit Treffer sind. (Vorher rot/bernstein je Schwere.)
    @MainActor
    func testRecheckToneFollowsSeverity() {
        XCTAssertEqual(ShieldView.recheckTint, Palette.secondaryInk)
        XCTAssertNotEqual(ShieldView.recheckTint, Palette.redInk)
        XCTAssertNotEqual(ShieldView.recheckTint, Palette.amberInk)
        XCTAssertEqual(ShieldView.recheckSymbol, "arrow.triangle.2.circlepath")
        XCTAssertEqual(ShieldView.recheckSymbolSize, 11)
    }

    // MARK: Prüfrunde 27.12., Lauf 3 (Design)

    /// D12: Der Balken umfasst nur das Wort. Komma, Klammer, Punkt und Leerzeichen stehen im unmarkierten Rest.
    @MainActor
    func testMarkedWordKeepsPunctuationOutsideTheBar() throws {
        let analysis = try demo()
        let marking = LabelMarking.make(analysis, profile: AllergyProfile(allergens: [.nuts, .peanuts], custom: ["Kiwi"]),
                                        translated: false)
        let punctuation = CharacterSet.punctuationCharacters.union(.whitespaces)
        for word in (marking.ingredients + marking.traces) where word.status != nil {
            XCTAssertFalse(word.text.unicodeScalars.contains { punctuation.contains($0) }, "Satzzeichen im Balken: \(word.text)")
            XCTAssertFalse(word.tail.isEmpty, "Ohne Abstand zum Folgewort: \(word.text)")
        }
        let kiwi = try XCTUnwrap(marking.ingredients.first { $0.term == "Kiwi" })
        XCTAssertEqual(kiwi.text, "Kiwi")
        XCTAssertEqual(kiwi.tail, ", ")
        let hazel = try XCTUnwrap(marking.ingredients.first { $0.term == "Haselnüsse" })
        XCTAssertEqual(hazel.text, "Haselnüsse")
        XCTAssertEqual(hazel.tail, " ")
        let peanuts = try XCTUnwrap(marking.traces.first { $0.term == "Erdnüssen" })
        XCTAssertEqual(peanuts.text, "Erdnüssen")
        // Klammer davor bleibt ebenfalls draußen.
        XCTAssertEqual(MarkedWord.split("(Erdbeere,").lead, "(")
        XCTAssertEqual(MarkedWord.split("(Erdbeere,").core, "Erdbeere")
        XCTAssertEqual(MarkedWord.split("(Erdbeere,").trail, ",")
        XCTAssertEqual(MarkedWord.split("%)").core, "%)")
        // Der Fließtext insgesamt bleibt Zeichen für Zeichen gleich.
        XCTAssertEqual(marking.traces.map(\.full).joined(), analysis.tracesOriginal + " ")
        XCTAssertEqual(MarkFill.cornerRadius, 3)
    }

    /// D14: Begründungen nennen die Zutat und das Allergen mit Anzeigenamen, ohne Wortstamm in Anführungszeichen
    /// und ohne Prozentklammer ("Haselnüsse zählt zu Schalenfrüchte (Nüsse)").
    func testReasonsUseDisplayNames() throws {
        let analysis = try demo()
        let nuts = try XCTUnwrap(AllergenCheck.detect(.nuts, in: analysis))
        XCTAssertEqual(nuts.reason, T("reason.contains", "Haselnüsse", Allergen.nuts.title))
        let peanuts = try XCTUnwrap(AllergenCheck.detect(.peanuts, in: analysis))
        XCTAssertEqual(peanuts.status, .traces)
        XCTAssertEqual(peanuts.reason, T("reason.traces", Allergen.peanuts.title))
        for reason in [nuts.reason, peanuts.reason] {
            for quote in ["„", "“", "”", "\"", "«", "‘", "’"] {
                XCTAssertFalse(reason.contains(quote), "Anführungszeichen in: \(reason)")
            }
            XCTAssertFalse(reason.contains("%"), "Prozentangabe in: \(reason)")
            XCTAssertFalse(reason.contains("haselnuss"), "Wortstamm in: \(reason)")
            XCTAssertFalse(reason.contains("erdnuss"), "Wortstamm in: \(reason)")
        }
        XCTAssertEqual(AllergenCheck.shownName("Haselnüsse (8 %)"), "Haselnüsse")
        XCTAssertEqual(AllergenCheck.shownName("Haferflocken 52%"), "Haferflocken")
        XCTAssertEqual(AllergenCheck.shownName("Fruchtmischung (Erdbeere, Kiwi)"), "Fruchtmischung (Erdbeere, Kiwi)")
    }

    /// D15: Das Symbol der Erneut-prüfen-Zeile auf dem Start ist Tinte, Farbe heißt nur Urteil.
    @MainActor
    func testRecheckSymbolIsInk() {
        XCTAssertEqual(ShieldView.recheckSymbolColor, Palette.ink)
        XCTAssertNotEqual(ShieldView.recheckSymbolColor, Palette.amberInk)
        XCTAssertNotEqual(ShieldView.recheckSymbolColor, Palette.redInk)
    }

    /// Zusätzlich: "Gleiche Allergene wie bei deiner Prüfung am …" nur bei einer früheren Prüfung an einem anderen Tag.
    @MainActor
    func testSameCardOnlyForEarlierDay() {
        let now = Date()
        XCTAssertFalse(CheckReport.showsSameCard(previousDate: nil, now: now))
        XCTAssertFalse(CheckReport.showsSameCard(previousDate: now.addingTimeInterval(-60), now: now))
        XCTAssertTrue(CheckReport.showsSameCard(previousDate: now.addingTimeInterval(-3 * 86_400), now: now))
    }

    // MARK: - Prüfrunde 27.12., Lauf 4 (Funktion)

    /// N2: Die Laktose-Gruppe schließt alle Milch-Decknamen ein. Vorher: "Frischkäse, Salz" mit Laktose → "nichts gefunden".
    func testLactoseGroupIncludesCheeseAndButter() {
        let texts: [String] = ["Frischkäse", "Käse", "Butter", "Mozzarella", "Mascarpone", "Ricotta", "Hüttenkäse", "cheese",
                               "butter", "Butterschmalz", "formaggio", "beurre", "queso"]
        for text in texts { XCTAssertTrue(Detector.findCustom("group:lactose", in: text), text) }
        let profile = AllergyProfile(allergens: [], custom: ["group:lactose"])
        let cheese = label("de", [Ingredient(text: "Frischkäse", translation: ""), Ingredient(text: "Salz", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: cheese, profile: profile).level, .contains)
        // Gegenproben: pflanzliche Zutaten, "laktosefrei" und Galaktose bleiben ohne Treffer.
        let none: [String] = ["Kokosmilch", "Kakaobutter", "Erdnussbutter", "laktosefrei", "Galactose", "Reismilch", "Sojajoghurt",
                              "Salz"]
        for text in none { XCTAssertFalse(Detector.findCustom("group:lactose", in: text), text) }
        let plain = label("de", [Ingredient(text: "Kartoffeln", translation: ""), Ingredient(text: "Salz", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: plain, profile: profile).level, .nothingFound)
    }

    /// N1: Grundformen mit vier (und drei) Buchstaben auch mitten in Zusammensetzungen, dann als "möglich";
    /// die offensichtlichen Fehlfreunde bleiben ohne Treffer.
    @MainActor
    func testCustomShortStemsInsideWords() throws {
        let pairs: [(String, String)] = [
            ("Hefe", "Bierhefeextrakt"), ("Wein", "Rotweinessig"), ("Malz", "Gerstenmalzextrakt"), ("Kiwi", "Goldkiwisaft"),
            ("Mais", "Zuckermaiskörner"), ("Zimt", "Ceylonzimtpulver"), ("Feige", "Trockenfeigenstücke"), ("Anis", "Sternanisöl"),
            ("Rübe", "Zuckerrübensirup"), ("Rüben", "Rübe"), ("Senfkörner", "Senfkorn"), ("Tee", "Grünteeextrakt")
        ]
        for (entry, text) in pairs { XCTAssertTrue(Detector.findCustom(entry, in: text), "\(entry) in \(text)") }
        XCTAssertEqual(Detector.customStatus("Hefe", in: "Bierhefeextrakt"), .possible)
        XCTAssertEqual(Detector.customStatus("Tee", in: "Grünteeextrakt"), .possible)
        XCTAssertEqual(Detector.customStatus("Rüben", in: "Rübe"), .contains)
        XCTAssertEqual(Detector.customStatus("Senfkörner", in: "Senfkorn"), .contains)
        XCTAssertEqual(Detector.customStatus("Hefe", in: "Bierhefe"), .contains)
        XCTAssertEqual(Detector.customStem("ruben"), "rube")
        XCTAssertEqual(Detector.customStem("senfkorner"), "senfkorn")
        XCTAssertEqual(Detector.customStem("hefe"), "hefe")
        let none: [(String, String)] = [
            ("Ente", "Pigmente"), ("Ente", "Spaghetti al dente"), ("Mango", "Mangold"), ("Honig", "Honigmelone"), ("Corn", "acorn"),
            ("Rice", "licorice"), ("Rice", "price"), ("Lime", "sublime"), ("Gin", "ginger"), ("Gin", "extra virgin olive oil"),
            ("Ham", "hamburger"), ("Malz", "Schmalz"), ("Reis", "Preiselbeeren"), ("Kohl", "Kohlensäure"), ("Oat", "chocolate coating"),
            ("Tee", "steel-cut oats"), ("Mel", "Kreuzkümmel"), ("Sól", "huile de tournesol"), ("Kiwi", "Himbeere")
        ]
        for (entry, text) in none { XCTAssertFalse(Detector.findCustom(entry, in: text), "\(entry) in \(text)") }
        // Wirkung im Urteil: "möglich" heißt "unklar" mit eigener Begründung, nie "nichts gefunden".
        let profile = AllergyProfile(allergens: [], custom: ["Hefe"])
        let analysis = label("de", [Ingredient(text: "Bierhefeextrakt", translation: ""), Ingredient(text: "Salz", translation: "")])
        let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.hits.first?.status, .possible)
        XCTAssertEqual(verdict.hits.first?.reason, T("reason.custom.possible", "Bierhefeextrakt"))
        XCTAssertNotEqual(T("reason.custom.possible", "x"), "reason.custom.possible")
        let marking = LabelMarking.make(analysis, profile: profile, translated: false)
        XCTAssertEqual(marking.ingredients.first?.status, .possible)
        // Gegenprobe: am Wortende bleibt es "enthält".
        let sure = label("de", [Ingredient(text: "Bierhefe", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: sure, profile: profile).level, .contains)
    }

    /// N3: Zutaten, die auf Englisch gleich heißen ("water", "chocolate", "dextrose"), gelten als übersetzt.
    /// Vorher blieb fast jedes niederländische Etikett dauerhaft "unklar".
    func testSameSpellingCountsAsTranslated() {
        let milk = AllergyProfile(allergens: [.milk])
        let dutch = label("nl", [Ingredient(text: "water", translation: "", matchEN: "water"),
                                 Ingredient(text: "suiker", translation: "", matchEN: "sugar"),
                                 Ingredient(text: "paprika (2 %)", translation: "", matchEN: "paprika (2 %)")])
        let verdict = AllergenCheck.verdict(for: dutch, profile: milk)
        XCTAssertEqual(verdict.level, .nothingFound)
        XCTAssertTrue(verdict.unmatched.isEmpty)
        let spanish = label("es", [Ingredient(text: "chocolate", translation: "", matchEN: "chocolate"),
                                   Ingredient(text: "azúcar", translation: "", matchEN: "sugar")])
        XCTAssertEqual(AllergenCheck.verdict(for: spanish, profile: milk).level, .nothingFound)
        let french = label("fr", [Ingredient(text: "Dextrose", translation: "", matchEN: "dextrose"),
                                  Ingredient(text: "glucose", translation: "", matchEN: "glucose")])
        XCTAssertEqual(AllergenCheck.verdict(for: french, profile: milk).level, .nothingFound)
        XCTAssertTrue(AllergenAnalysis.isSameInEnglish("water (50 %)"))
        // Gegenproben: unbekannte Wörter und Wörter, hinter denen ein Allergen stecken kann, bleiben "unklar".
        XCTAssertFalse(AllergenAnalysis.isSameInEnglish("pesto"))
        XCTAssertFalse(AllergenAnalysis.isSameInEnglish("besciamella"))
        XCTAssertFalse(AllergenAnalysis.isSameInEnglish("50 %"))
        let pasta = label("it", [Ingredient(text: "pasta", translation: "", matchEN: "pasta")])
        // Seit Lauf 7 (Q7) ist "pasta" selbst ein Gluten-Wort: strenger als "unklar", also "enthält".
        XCTAssertEqual(AllergenCheck.verdict(for: pasta, profile: AllergyProfile(allergens: [.gluten])).level, .contains)
        let copied = label("it", [Ingredient(text: "besciamella", translation: "", matchEN: "besciamella")])
        XCTAssertEqual(AllergenCheck.verdict(for: copied, profile: milk).level, .unclear)
    }

    /// N5: "…freier", "egg-free", "nut-free", "non-dairy", Arachidonsäure, Galaktose und Maltol sind keine Treffer.
    func testFreeWordsAndLookalikesAreNoHits() {
        let none: [(Allergen, String)] = [
            (.eggs, "glutenfreier Teig"), (.eggs, "zuckerfreier Sirup"), (.eggs, "laktosefreier Joghurt"),
            (.eggs, "Hähnchen aus freier Haltung"), (.peanuts, "Arachidonsäure"), (.peanuts, "arachidonic acid"),
            (.milk, "Galactose"), (.milk, "Galaktose"), (.gluten, "Maltol"), (.gluten, "Ethylmaltol"), (.eggs, "egg-free"),
            (.nuts, "nut-free"), (.peanuts, "peanut-free"), (.milk, "non-dairy"), (.fish, "Sardellenfreie Kapern"),
            (.crustaceans, "krebsfrei"), (.gluten, "glutenfreies Brot")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
        XCTAssertFalse(Detector.findCustom("group:lactose", in: "Galactose"))
        // Gegenproben: Nur das verneinte Wort fällt weg, der Rest der Zutat zählt weiter.
        let sure: [(Allergen, String)] = [
            (.milk, "laktosefreier Joghurt"), (.milk, "zuckerfreie Milchschokolade"), (.eggs, "Egg (free range)"),
            (.eggs, "free-range eggs"), (.eggs, "Eier aus freier Haltung"), (.eggs, "Freilandeier"), (.gluten, "eifreie Nudeln"),
            (.milk, "non-dairy creamer"), (.gluten, "Malzextrakt"), (.milk, "Lactose"), (.peanuts, "Erdnüsse"),
            (.gluten, "gluten-free oats")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        XCTAssertEqual(Detector.withoutNegations(" egg free range "), " egg free range ")
    }

    /// N4: Decknamen, die bisher nur die KI fand.
    func testHiddenNamesRound4() {
        let sure: [(Allergen, String)] = [
            (.milk, "Gorgonzola"), (.milk, "Roquefort"), (.milk, "Provolone"), (.milk, "Manchego"), (.milk, "Gruyère"),
            (.milk, "Appenzeller"), (.milk, "Tilsiter"), (.milk, "Harzer"), (.milk, "Eiscreme"), (.milk, "Béchamelsauce"),
            (.eggs, "Spiegelei"), (.eggs, "Eiprotein"), (.eggs, "ovoalbumina"), (.eggs, "maionese"), (.eggs, "mayonesa"),
            (.eggs, "majonez"), (.gluten, "Panko"), (.gluten, "Teigwaren"), (.gluten, "Nudeln"), (.gluten, "Spätzle"),
            (.gluten, "Gnocchi"), (.gluten, "Laugenbrezel"), (.gluten, "Lebkuchen"), (.gluten, "beer"),
            (.gluten, "farina di grano dell'Alta Murgia"), (.fish, "Hecht"), (.fish, "Aal"), (.fish, "Räucheraal"),
            (.fish, "Saibling"), (.fish, "Steinbutt"), (.fish, "Seeteufel"), (.fish, "Brasse"), (.fish, "Rogen"),
            (.fish, "Katsuobushi"), (.soy, "Natto"), (.soy, "Yuba"), (.nuts, "marzapane"), (.nuts, "mazapán"),
            (.nuts, "marsepein"), (.nuts, "marcepan"), (.nuts, "torrone"), (.nuts, "turrón"), (.peanuts, "aardnoten"),
            (.peanuts, "masło orzechowe"), (.gluten, "chapelure"), (.gluten, "pan rallado")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        // Gegenproben: Reis- und Glasnudeln, Beeren, Ingwerbier, Roggen (kein Rogen), spanisch "grano de café".
        let none: [(Allergen, String)] = [
            // Lauf 13 (Z4, gewollt): "Buchweizennudeln" hier entfernt, sie sind jetzt "möglich" (testLauf13Z4…).
            (.gluten, "Reisnudeln"), (.gluten, "Glasnudeln"), (.gluten, "Reis-Nudeln"),
            (.gluten, "glutenfreie Nudeln"), (.gluten, "Beeren"), (.gluten, "Beerenmischung"), (.gluten, "ginger beer"),
            (.fish, "Roggen"), (.fish, "Roggenmehl"), (.gluten, "grano de café"), (.gluten, "café en grano"),
            (.molluscs, "leche en polvo"), (.milk, "Eisbergsalat")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
    }

    /// N6: Milchschokolade bleibt Milch, auch mit Bindestrichen ("Reis-Milch-Schokolade").
    func testHyphenatedMilkChocolate() {
        for text in ["Reis-Milch-Schokolade", "Kokos-Milch-Schokolade", "Mandelmilch-Schokolade", "Reismilchschokolade",
                     "Hafer-Milchschokolade"] {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
        for text in ["Kokos-Milch", "Reis-Milch", "Kokos-Milch, Zartbitterschokolade", "Mandelmilch, Schokolade (Kakaomasse)"] {
            XCTAssertNil(Detector.find(.milk, in: text), text)
        }
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "Reis-Milch-Schokolade"))
        XCTAssertEqual(Detector.dehyphenated("Reis-Milch-Schokolade"), "ReisMilchSchokolade")
    }

    /// N7: Die Datenschutz-Angaben nennen die Geräte-Kennung (X-Device-Id), nicht zum Verfolgen.
    func testPrivacyManifestDeclaresDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let data = try Data(contentsOf: url)
        let object = try PropertyListSerialization.propertyList(from: data, format: nil)
        let plist = try XCTUnwrap(object as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(types.first { ($0["NSPrivacyCollectedDataType"] as? String) == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
    }

    /// N8: "Alle Daten löschen" löscht jede Prüfung samt Foto; danach gibt es keine Prüfung mehr.
    @MainActor
    func testDeleteAllRemovesEveryCheck() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        for index in 0..<3 {
            context.insert(Check(analysis: analysis, photo: Data(repeating: UInt8(index), count: 2_048)))
        }
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 3)
        XCTAssertEqual(try Check.deleteAll(in: context), 3)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 0)
        // Gegenprobe: Ein leerer Speicher bleibt leer.
        XCTAssertEqual(try Check.deleteAll(in: context), 0)
    }

    /// N9: Das Beispiel-Ergebnis (Fassung ohne Dienst-Adresse) zeigt zum eigenen Foto nie "nichts gefunden" und wird
    /// nicht gespeichert (außer für die Bildschirmfotos).
    @MainActor
    func testExampleResultNeverClears() throws {
        let fish = AllergyProfile(allergens: [.fish])
        var example = try demo()
        XCTAssertEqual(AllergenCheck.verdict(for: example, profile: fish).level, .nothingFound)
        example.isExample = true
        XCTAssertEqual(AllergenCheck.verdict(for: example, profile: fish).level, .unclear)
        // Treffer bleiben Treffer.
        XCTAssertEqual(AllergenCheck.verdict(for: example, profile: AllergyProfile(allergens: [.nuts])).level, .contains)
        XCTAssertFalse(CheckResultView.savesResult(isDemo: true, screenshots: false))
        XCTAssertTrue(CheckResultView.savesResult(isDemo: true, screenshots: true))
        XCTAssertTrue(CheckResultView.savesResult(isDemo: false, screenshots: false))
        // Der Vermerk wird nicht gespeichert.
        let stored = try JSONDecoder().decode(AllergenAnalysis.self, from: JSONEncoder().encode(example))
        XCTAssertNil(stored.isExample)
    }

    /// N10: Ältere Prüfungen mit 80 oder mehr Zutaten gelten als teilweise gelesen, auch mit KI-Befund.
    func testLegacyLongListsArePartial() {
        var long = label("de", (1...80).map { Ingredient(text: "Zutat \($0)", translation: "") })
        long.findings = [Finding(allergen: .nuts, status: .possible, evidence: "Nüsse")]
        XCTAssertEqual(long.migratedLegacy.listReadable, .partial)
        XCTAssertEqual(AllergenCheck.verdict(for: long.migratedLegacy, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
        // Gegenprobe: kürzere ältere Liste mit KI-Befund bleibt ganz gelesen.
        var short = label("de", (1...79).map { Ingredient(text: "Zutat \($0)", translation: "") })
        short.findings = long.findings
        XCTAssertEqual(short.migratedLegacy.listReadable, .full)
    }

    /// N11: Gruppentitel in allen Kartensprachen (auch Türkisch und Griechisch); bei Unverträglichkeit keine "Allergie".
    func testCardGroupTitlesAndIntoleranceIntro() {
        for language in CardLanguage.all {
            for group in IntoleranceGroup.all {
                XCTAssertFalse((language.groups[group.id] ?? "").isEmpty, "\(language.code) \(group.id)")
            }
            XCTAssertNotEqual(language.introIntolerance, language.intro, language.code)
        }
        let profile = AllergyProfile(allergens: [.milk], custom: ["group:lactose", "group:histamine", "Kiwi"], severity: .intolerance)
        XCTAssertEqual(CardContent(profile: profile, language: .turkish).custom, ["Laktoz", "Histamin", "Kiwi"])
        XCTAssertEqual(CardContent(profile: profile, language: .greek).custom, ["Λακτόζη", "Ισταμίνη", "Kiwi"])
        let german = CardContent(profile: profile, language: .german)
        XCTAssertEqual(german.intro, CardLanguage.german.introIntolerance)
        XCTAssertFalse(german.intro.contains("allergie"))
        // Gegenprobe: Bei Allergie bleibt die Allergie-Einleitung.
        let allergy = CardContent(profile: AllergyProfile(allergens: [.milk], severity: .allergy), language: .german)
        XCTAssertEqual(allergy.intro, CardLanguage.german.intro)
        // Niederländischer Titel der Histamin-Gruppe ist übersetzt und wird beim Laden erkannt.
        let histamine = IntoleranceGroup.all.first { $0.id == "histamine" }
        XCTAssertEqual(histamine?.localizedTitle(language: "nl"), "Histamine (aanwijzing)")
        XCTAssertEqual(IntoleranceGroup.group(for: "Histamine (aanwijzing)")?.id, "histamine")
    }

    /// N12: Gleiche Marke und gleicher Name mit anderer Zutatenliste (andere Sorte) wird eine eigene Zeile; eine geänderte
    /// Rezeptur mit überwiegend gleichen Zutaten bleibt in derselben Zeile.
    @MainActor
    func testShelfSplitsVariantsWithOtherIngredients() throws {
        let base = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            var copy = base
            copy.product = ProductInfo(name: "Knusper-Müsli", brand: "Hofgold")
            copy.ingredients = ingredients.map { Ingredient(text: $0, translation: "") }
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let berry = ["Haferflocken (52 %)", "Dinkelflakes", "Zucker", "Haselnüsse", "Erdbeeren", "Himbeeren"]
        let choco = ["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Salz"]
        let newBerry = check(berry, daysAgo: 0)
        let chocolate = check(choco, daysAgo: 3)
        // Rezeptur geändert (eine Zutat anders, andere Prozentangabe): bleibt dieselbe Sorte.
        let oldBerry = check(["Haferflocken (48 %)", "Dinkelflakes", "Zucker", "Haselnüsse", "Erdbeeren", "Johannisbeeren"],
                             daysAgo: 100)
        let groups = ShelfGroup.make([oldBerry, chocolate, newBerry])
        XCTAssertEqual(groups.count, 2)
        XCTAssertTrue(groups[0].latest === newBerry)
        XCTAssertEqual(groups[0].count, 2)
        XCTAssertTrue(groups[0].checks.last === oldBerry)
        XCTAssertTrue(groups[1].latest === chocolate)
        XCTAssertEqual(groups[1].count, 1)
        XCTAssertTrue(ShelfGroup.sameRecipe(["a", "b", "c"], ["a", "b", "d"]))
        XCTAssertFalse(ShelfGroup.sameRecipe(["a", "b", "c"], ["d", "e", "f"]))
        XCTAssertTrue(ShelfGroup.sameRecipe([], ["d"]))
    }

    /// Lauf 4, D18: gedrängter Prüfbericht (Zeilenabstand 2, Wortabstand oben/unten 1), deutlicherer Strich.
    /// Lauf 5 (Beleg, Wahl Punkt 3): Die Spur ist jetzt ein gestrichelter Unterstrich statt einer weißen Innenlinie im
    /// roten Balken. Er ist 2 pt stark wie der durchgezogene Unterstrich (vorher 1,25 pt, die Innenlinie musste in den
    /// Balken passen); das Strichmuster 4/3 bleibt. Den Einzug (2 pt) gibt es ohne Balken nicht mehr.
    @MainActor
    func testReportIsDenser() {
        XCTAssertEqual(CheckReport.lineSpacing, 2)
        XCTAssertEqual(CheckReport.wordVerticalPadding, 1)
        // Lauf 9 (Küchenbeleg, Verbesserung 3, gewollte Änderung): enthalten 2,5 pt durchgezogen, Spur nur 1,5 pt
        // gestrichelt – „enthalten“ deutlich stärker als „Spur“ (vorher beide 2 pt).
        XCTAssertEqual(MarkFill.dashLineWidth, 1.5)
        XCTAssertEqual(MarkFill.underlineWidth, 2.5)
        XCTAssertGreaterThan(MarkFill.underlineWidth, MarkFill.dashLineWidth)
        XCTAssertEqual(MarkFill.dashPattern, [4, 3])
    }

    /// Lauf 4, D19 / Lauf 5 (Wahl Punkt 6): Unter der Sucher-Karte eine Liste mit Zeilen ≥ 56 pt, die Notfall-Karte
    /// immer oben, danach Speisekarte und Gericht. Alle Zeilen teilen eine Symbolspalte. Sie ist 32 pt statt 56 pt,
    /// weil die letzte Prüfung jetzt als Bon-Abriss ohne Packungsfoto erscheint (die 56 pt richteten sich nach dem Foto).
    /// Die Arten-Zeile im Sucher (15 pt) ist entfallen: Die Arten sind eigene Zeilen.
    @MainActor
    func testStartLinesShareOneColumn() {
        // Lauf 12 (Aufräumen L11, gewollt): `ShieldView.symbolColumn` gibt es nicht mehr (nur noch dieser Test las es).
        XCTAssertGreaterThanOrEqual(ShieldView.rowMinHeight, 56)
        // Lauf 9 (Mangel F4, Entwurf D, gewollte Änderung): höchstens zwei Nebenaktionen; die Notfall-Karte steht im
        // Tab „Karte“ und nur bei schwerer Allergie zusätzlich vorn (vorher immer oben, Wahl Punkt 6).
        XCTAssertEqual(ShieldView.startRows, [.menu, .dish])
        XCTAssertEqual(ShieldView.visibleRows(severity: .allergy), [.menu, .dish])
        XCTAssertEqual(ShieldView.visibleRows(severity: .severe).first, .card)
        XCTAssertEqual(Set(ShieldView.visibleRows(severity: .severe).map(\.symbol)).count, 3)
        for row in ShieldView.visibleRows(severity: .severe) {
            XCTAssertFalse(row.title.isEmpty)
            XCTAssertNotEqual(row.title, "home.row.card")
        }
        // Lauf 6 (D31, Design-Entscheid): Speisekarte und Gericht ohne Unterzeile (vorher je eine), Unterzeilen einzeilig.
        XCTAssertNil(ShieldView.StartRow.menu.detail(severity: .allergy))
        XCTAssertNil(ShieldView.StartRow.dish.detail(severity: .severe))
        // Lauf 7 (D42): Unterzeilen durften zwei Zeilen haben. Lauf 12 (Aufräumen L11, gewollt): `detailLineLimit`
        // entfernt (ungenutzt, nur noch von Tests gelesen).
        // Bei schwerer Allergie steht unter der Notfall-Karte kurz "Notfall: Rettungsdienst 112" (vorher der lange Satz).
        XCTAssertEqual(ShieldView.StartRow.card.detail(severity: .severe), T("home.emergency.short"))
        XCTAssertTrue(T("home.emergency.short").contains("112"))
        XCTAssertEqual(ShieldView.StartRow.card.detail(severity: .allergy), T("home.row.card.sub"))
    }

    /// Lauf 4, D20: Die Vorschau der Karte ist ein weißes Kärtchen mit Rand, auch im dunklen Modus.
    @MainActor
    func testCardPreviewIsWhiteCard() {
        // Lauf 9 (Küchenbeleg, gewollte Änderung): Papier #FFFCF6 mit Zackenrand und Linie #E3D8C8 wie der Prüfbericht.
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.background, Color(hex: 0xFFFCF6))
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.border, Color(hex: 0xE3D8C8))
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.cornerRadius, 20)
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.padding, 20)
        // Lauf 7 (D50, Design-Entscheid): keine Neigung mehr (Punktlinien standen schräg), nur Schatten.
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.rotation, 0)
        let label = T("card.preview", "Deutsch")
        XCTAssertTrue(label.hasSuffix("· Deutsch"), label)
        XCTAssertFalse(label.contains(":"), label)
    }

    /// Lauf 4, D21: Filter als Menü in der Leiste; Symbol gefüllt, sobald ein Filter gilt.
    @MainActor
    func testShelfFilterMenuSymbol() {
        // Lauf 19 (T12, gewollt): auch ohne Filter das Filter-Symbol im Kreis (≡ wirkte wie ein Menü).
        XCTAssertEqual(ShelfView.filterSymbol(.all), "line.3.horizontal.decrease.circle")
        for filter in ShelfFilter.allCases where filter != .all {
            XCTAssertEqual(ShelfView.filterSymbol(filter), "line.3.horizontal.decrease.circle.fill")
        }
        XCTAssertEqual(ShelfView.chipSpacing, 8)
    }

    /// Lauf 4, D22 und gemeinsame Linkskante: keine Abzeichen im Profil, alle app-eigenen Seiten auf 20 pt.
    @MainActor
    func testProfileWithoutBadgesAndCommonEdge() {
        XCTAssertFalse(ProfileScreen.showsBadges)
        XCTAssertEqual(AppLayout.edge, 20)
    }

    // MARK: - Prüfrunde 27.12., Lauf 5 (Funktion)

    /// K1: Eine Verneinung gilt nur im eigenen Abschnitt, und "free-…" als Wortverbindung verneint nichts.
    func testNegationStaysInsideItsSection() {
        let sure: [(Allergen, String)] = [
            (.milk, "Seasoning (salt, whey, free-flowing agent)"), (.mustard, "Spices (mustard, free-flowing agent)"),
            (.eggs, "Eggs (free-roaming hens)"), (.milk, "Whole milk, free of additives"), (.crustaceans, "Crab, free-caught"),
            (.fish, "Salmon (free-swimming)"), (.peanuts, "Peanuts (free of aflatoxin)"), (.milk, "milk free of antibiotics"),
            (.milk, "whey free-flowing"), (.milk, "whey free flowing"), (.eggs, "eggs free roaming"), (.eggs, "eggs free-range"),
            (.gluten, "wheat flour, free-flowing"), (.milk, "Milch (zuckerfrei)"), (.milk, "lactose-free milk"),
            (.milk, "MILK FREE-FLOWING"), (.milk, "butter (free from palm oil)"),
            // Ganze Sätze.
            (.milk, "This product is gluten-free, but contains milk."),
            (.gluten, "Ingredients: wheat flour, salt. Free from preservatives.")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        // Gegenproben: echte Verneinungen bleiben ohne Treffer.
        let none: [(Allergen, String)] = [
            (.milk, "dairy-free"), (.milk, "milk free"), (.milk, "Milk-free"), (.milk, "lactose free"), (.soy, "soy-free"),
            (.gluten, "gluten free"), (.eggs, "egg-free"), (.nuts, "nut-free"), (.milk, "dairy free, nut free"),
            (.gluten, "This product is gluten-free, but contains milk.")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "milk free of antibiotics"))
        XCTAssertFalse(Detector.findCustom("group:lactose", in: "lactose-free"))
        XCTAssertEqual(Detector.withoutNegations(" whey free flowing agent "), " whey free flowing agent ")
        XCTAssertEqual(Detector.markingFreeCompounds("whey, free-flowing"), "whey, free0 flowing")
    }

    /// K2: Nur Spuren, aber die Liste ist nicht ganz gelesen: kein beruhigendes "Spuren möglich", sondern "unklar".
    func testTracesWithIncompleteListAreUnclear() {
        var partial = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Milch enthalten.")
        partial.listReadable = .partial
        let milk = AllergyProfile(allergens: [.milk], severity: .allergy)
        let verdict = AllergenCheck.verdict(for: partial, profile: milk)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.traces.map(\.allergen), [.milk])
        XCTAssertTrue(AllergenCheck.listIncomplete(partial, untranslated: [], unmatched: []))
        // Ganz gelesen: weiter "Spuren möglich".
        var full = partial
        full.listReadable = .full
        XCTAssertEqual(AllergenCheck.verdict(for: full, profile: milk).level, .traces)
        // Schwere Allergie: bleibt "meiden".
        let severe = AllergenCheck.verdict(for: partial, profile: AllergyProfile(allergens: [.milk], severity: .severe))
        XCTAssertEqual(severe.level, .traces)
        XCTAssertTrue(severe.avoid)
        // Zeile ohne Abgleich-Fassung zählt als ungeprüft, der Spuren-Satz selbst nicht.
        XCTAssertTrue(AllergenCheck.listIncomplete(full, untranslated: ["latte"], unmatched: []))
        XCTAssertFalse(AllergenCheck.listIncomplete(full, untranslated: [], unmatched: ["Kann Spuren von Milch enthalten."]))
    }

    /// K3: Für eine andere Person nennt jedes Urteil ihren Namen.
    @MainActor
    func testOtherPersonNamedInEveryVerdict() {
        let milk = AllergyProfile(allergens: [.milk])
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: milk)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(VerdictStyle.personHeadline(none, personName: "Mia"), T("verdict.none.for", "Mia"))
        XCTAssertNil(VerdictStyle.personHeadline(none, personName: nil))
        let traces = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")],
                                                      traces: "Kann Spuren von Milch enthalten."), profile: milk)
        var unreadable = clean
        unreadable.listReadable = .partial
        let unclear = AllergenCheck.verdict(for: unreadable, profile: milk)
        let noProfile = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: []))
        let contains = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Vollmilch", translation: "")]), profile: milk)
        for verdict in [none, traces, unclear, noProfile, contains] {
            let headline = VerdictStyle.personHeadline(verdict, personName: "Mia") ?? ""
            // Lauf 26 (AG6, gewollt): „meiden“ heißt überall „Nicht geeignet“; die Person nennt dann die Zeile darunter.
            if verdict.avoid {
                XCTAssertEqual(headline, VerdictStyle.unsuitableHeadline)
                let reason = CheckReport.reason(verdict, profile: milk, personName: "Mia", theme: AppRecipe.theme) ?? ""
                XCTAssertTrue(reason.contains("Mia"), "\(verdict.level) \(reason)")
            } else {
                XCTAssertTrue(headline.contains("Mia"), "\(verdict.level) \(headline)")
            }
        }
        XCTAssertEqual(VerdictStyle.personHeadline(noProfile, personName: "Mia"), T("verdict.noProfile.for", "Mia"))
        // Lauf 26 (AG6, gewollt): vorher „Nicht für dich“ (`verdict.notfor`).
        XCTAssertEqual(VerdictStyle.personHeadline(contains, personName: nil), VerdictStyle.unsuitableHeadline)
    }

    /// K4 und K5: weitere Decknamen; Butternuss-, Buttercup-Kürbis, Ei-Ersatz, Kichererbsen und Muskatnuss sind keine Treffer.
    func testHiddenNamesAndFalseFriendsRound5() {
        let sure: [(Allergen, String)] = [
            (.fish, "swordfish"), (.fish, "monkfish"), (.fish, "whitefish"), (.fish, "Worcestershire sauce"),
            (.crustaceans, "crawfish"), (.molluscs, "cockles"), (.nuts, "filberts"), (.peanuts, "monkey nuts"),
            (.gluten, "graham flour"), (.gluten, "farina"), (.gluten, "noodles"), (.gluten, "udon"), (.gluten, "matzo meal"),
            (.gluten, "Pumpernickel"), (.gluten, "egg noodles"), (.gluten, "pangrattato"), (.sesame, "hummus"),
            (.sesame, "halva"), (.milk, "Laktoglobulin"), (.milk, "lactoglobulin"), (.milk, "kwark"),
            (.molluscs, "polvo cozido"), (.molluscs, "Polvo")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        let none: [(Allergen, String)] = [
            (.nuts, "monkey nuts"), (.milk, "Butternusskürbis"), (.nuts, "Butternusskürbis"), (.milk, "Butternuss-Kürbis"),
            (.milk, "buttercup squash"), (.eggs, "Ei-Ersatz"), (.eggs, "egg replacer"), (.molluscs, "leche en polvo"),
            // Lauf 13 (Z4, gewollt): "buckwheat noodles" hier entfernt, jetzt "möglich" (testLauf13Z4…).
            (.molluscs, "polvo para hornear"), (.gluten, "rice noodles"), (.gluten, "glass noodles"),
            (.gluten, "farina di riso"), (.gluten, "farina di mais")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
        XCTAssertNil(Detector.customStatus("Erbse", in: "Kichererbsen"))
        XCTAssertEqual(Detector.customStatus("Erbse", in: "Erbsenprotein"), .contains)
        XCTAssertNil(Detector.customStatus("Nuss", in: "Muskatnuss"))
        XCTAssertEqual(Detector.customStatus("Nuss", in: "Haselnuss"), .contains)
        // Die Schalenfrucht-Allergie selbst ist davon nicht berührt.
        XCTAssertEqual(Detector.find(.nuts, in: "Haselnuss")?.sure, true)
    }

    /// K6: Sorten (gleiche Marke und gleicher Name, andere Zutaten) bleiben auch bei "Rezeptur geändert", den
    /// Erinnerungen und "Alle löschen" im Detail getrennt.
    @MainActor
    func testVariantsStaySeparateEverywhere() throws {
        let base = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            var copy = base
            copy.product = ProductInfo(name: "Knusper-Müsli", brand: "Hofgold")
            copy.ingredients = ingredients.map { Ingredient(text: $0, translation: "") }
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let berry = ["Haferflocken (52 %)", "Dinkelflakes", "Zucker", "Haselnüsse", "Erdbeeren", "Himbeeren"]
        let choco = ["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Salz"]
        let oldBerry = check(berry, daysAgo: 200)
        let chocolate = check(choco, daysAgo: 80)
        let all = [oldBerry, chocolate]
        // Lauf 12 (Y6, gewollt): Bei gleicher Marke und gleichem Namen zählt die frühere Prüfung immer als Vergleich
        // („Rezeptur geändert“), auch über die Sorte hinweg (vorher nil – eine stark geänderte Rezeptur sah wie eine
        // neue Sorte aus, falsch beruhigend). Die Zeilen der Liste und „Alle löschen“ bleiben getrennt.
        XCTAssertTrue(ShelfInsights.previous(of: chocolate, in: all) === oldBerry)
        XCTAssertTrue(ShelfGroup.others(of: chocolate, in: all).isEmpty)
        // Lauf 13 (Z7, gewollt): Jede Zeile erinnert wieder (Lauf 12/Y6 hatte 1 – zwei echte Sorten mit gleichem
        // gelesenem Namen verloren so eine Erinnerung). Die ältere Zeile trägt „Ältere Rezeptur“ (Z1).
        XCTAssertEqual(ShelfInsights.latestPerProduct(all).count, 2)
        // Lauf 14 (AB1, gewollt geändert): Die Frist der älteren Zeile zählt ab der Schoko-Prüfung (vor 80 Tagen); beide
        // Zeilen sind am selben Tag fällig und kommen in einer Sammel-Mitteilung (vorher zwei Mitteilungen an
        // verschiedenen Tagen). Jede Zeile bleibt mit eigener Kennung gemeldet.
        let plans = RecheckReminder.plans(for: all, now: now)
        XCTAssertEqual(Set(plans.flatMap(\.keys)),
                       Set([RecheckReminder.announceKey(for: oldBerry), RecheckReminder.announceKey(for: chocolate)]))
        // Dieselbe Sorte wird weiter verglichen, gruppiert und gezählt.
        let newBerry = check(berry, daysAgo: 0)
        let more = [oldBerry, chocolate, newBerry]
        // Lauf 12 (Y6, gewollt): verglichen wird mit der letzten früheren Prüfung derselben Ware (Schoko, vor 80 Tagen),
        // vorher mit der gleichen Sorte (Beere, vor 200 Tagen).
        XCTAssertTrue(ShelfInsights.previous(of: newBerry, in: more) === chocolate)
        XCTAssertEqual(ShelfGroup.others(of: newBerry, in: more).count, 1)
        XCTAssertTrue(ShelfGroup.others(of: newBerry, in: more).first === oldBerry)
        XCTAssertEqual(ShelfInsights.recheckedProducts(more), 1)
        // Lauf 13 (Z7, gewollt): 2 (Beere neu und Schoko), wie vor Lauf 12 – jede Zeile erinnert.
        XCTAssertEqual(ShelfInsights.latestPerProduct(more).count, 2)
    }

    // MARK: Prüfrunde 27.12., Lauf 5 (Design: Entwurf „Beleg“)

    private func rgb(_ color: UIColor, dark: Bool) -> UInt32 {
        let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        let red = UInt32((r * 255).rounded())
        let green = UInt32((g * 255).rounded())
        let blue = UInt32((b * 255).rounded())
        return (red << 16) | (green << 8) | blue
    }

    private func luminance(_ hex: UInt32) -> Double {
        func channel(_ value: UInt32) -> Double {
            let c = Double(value) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel((hex >> 16) & 0xFF) + 0.7152 * channel((hex >> 8) & 0xFF) + 0.0722 * channel(hex & 0xFF)
    }

    private func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let la = luminance(a), lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// Wahl Punkt 1 und 4: Akzent Petrol #0E5A6E statt Violett #5B2BB5 (gewollte Änderung, Nachprüfung Lauf 4:
    /// Violett wirkte wie ein KI-Standardton). Schrift darauf in beiden Modi mindestens 4,5:1. Grund kühlgrau.
    @MainActor
    func testAccentIsPetrolInBothModes() {
        // Lauf 9 (Küchenbeleg, Verbesserungen 2/7, gewollte Änderung): Petrol #1F5A66, dunkel Sand #E9CFA6 statt Hellcyan.
        XCTAssertEqual(rgb(AppRecipe.petrolUI, dark: false), 0x1F5A66)
        // Lauf 26 (AG12, gewollt): dunkel gedämpftes Petrol statt Sand (Markenfarbe wie hell).
        XCTAssertEqual(rgb(AppRecipe.petrolUI, dark: true), AppRecipe.darkPetrol)
        XCTAssertNotEqual(rgb(AppRecipe.petrolUI, dark: true), 0xE9CFA6)
        XCTAssertNotEqual(rgb(AppRecipe.petrolUI, dark: false), 0x5B2BB5)
        for dark in [false, true] {
            let ratio = contrast(rgb(AppRecipe.petrolUI, dark: dark), rgb(AppRecipe.onPetrolUI, dark: dark))
            XCTAssertGreaterThanOrEqual(ratio, 4.5, "Schrift auf Petrol, dunkel: \(dark)")
            // Verweise in Petrol auf dem Papier des Belegs.
            let onPaper = contrast(rgb(AppRecipe.petrolUI, dark: dark), rgb(PaletteValues.paper, dark: dark))
            XCTAssertGreaterThanOrEqual(onPaper, 4.5, "Petrol auf Papier, dunkel: \(dark)")
        }
        guard case .grouped = AppRecipe.theme.backdrop else { return XCTFail("Grund nicht kühlgrau (.grouped)") }
        guard case .solid = AppRecipe.theme.buttonFill else { return XCTFail("Knöpfe nicht einfarbig") }
        XCTAssertEqual(AppRecipe.theme.fontDesign, .default)
    }

    /// Sicherheitsfarben bleiben: Rot nur für Treffer (#C4161C, Fläche #FBD5D8), "Kein Treffer" Blaugrau #5B6B7D und nie
    /// Grün, Schrift lesbar in beiden Modi.
    @MainActor
    func testSafetyColorsBeleg() {
        // Lauf 9 (Küchenbeleg, gewollte Änderung): warme Werte des Siegers D mit Verbesserung 3; Regeln unverändert.
        XCTAssertEqual(rgb(PaletteValues.hitLine, dark: false), 0xB3141F)
        XCTAssertEqual(rgb(PaletteValues.hitFill, dark: false), 0xF7CFCF)
        // Lauf 15 (O7, gewollt): dunkle Treffer-Fläche #6A2A28 statt #4A2220 (war auf dem dunklen Bon unsichtbar).
        XCTAssertEqual(rgb(PaletteValues.hitFill, dark: true), 0x6A2A28)
        XCTAssertEqual(rgb(PaletteValues.hitLine, dark: true), 0xFF8A80)
        XCTAssertEqual(rgb(PaletteValues.blueGrey, dark: false), 0x4C5B6B)
        XCTAssertEqual(rgb(PaletteValues.ink, dark: false), 0x2B2420)
        for dark in [false, true] {
            let grey = rgb(PaletteValues.blueGrey, dark: dark)
            let red = (grey >> 16) & 0xFF, green = (grey >> 8) & 0xFF, blue = grey & 0xFF
            XCTAssertLessThanOrEqual(green, max(red, blue), "Kein Treffer darf nicht grün sein (dunkel: \(dark))")
            XCTAssertGreaterThanOrEqual(contrast(grey, rgb(PaletteValues.paper, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.redInk, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
            // Tinte auf der rosa Treffer-Fläche.
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.ink, dark: dark), rgb(PaletteValues.hitFill, dark: dark)), 7)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.mono, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
        }
        // Markierungen: enthalten = Fläche + durchgezogener roter Unterstrich; Spur bei schwerer Allergie = rot
        // gestrichelt ohne Fläche; sonst gelb wie bisher, ohne Rot.
        XCTAssertEqual(MarkTone.red.fill, Palette.hitFill)
        XCTAssertEqual(MarkTone.red.underline, Palette.hitLine)
        XCTAssertFalse(MarkTone.red.dashed)
        XCTAssertEqual(MarkTone.redDashed.fill, Color.clear)
        XCTAssertEqual(MarkTone.redDashed.underline, Palette.hitLine)
        XCTAssertTrue(MarkTone.redDashed.dashed)
        // Lauf 6 (D30, Design-Entscheid): Eine Spur darf nie lauter wirken als "enthält". Vorher volle gelbe Fläche
        // (#F2B705) ohne Unterstrich; jetzt keine Fläche, Bernstein-Unterstrich, halbfett.
        XCTAssertEqual(MarkTone.yellow.fill, Color.clear)
        XCTAssertEqual(MarkTone.paleYellow.fill, Color.clear)
        XCTAssertEqual(MarkTone.yellow.underline, Palette.traceLine)
        XCTAssertEqual(MarkTone.paleYellow.underline, Palette.traceLine)
        XCTAssertEqual(MarkTone.yellow.ink, Palette.amberInk)
    }

    /// Wahl Punkt 1: Urteil in Tinte mit rotem Zeichen davor; "Kein Treffer" Blaugrau ohne Zeichen (kein Häkchen).
    @MainActor
    func testVerdictHeadlineColors() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let avoid = AllergenCheck.verdict(for: analysis, profile: severe)
        XCTAssertEqual(avoid.level, .contains)
        // Lauf 9 (Küchenbeleg, gewollte Änderung): Urteil in der Farbe der Stärke (Rot), „Kein Treffer“ in Tinte –
        // vorher Tinte bzw. Blaugrau. Nie Grün.
        XCTAssertEqual(VerdictHeader.headlineColor(for: avoid), Palette.hitLine)
        XCTAssertEqual(VerdictHeader.symbol(for: avoid), "xmark.octagon.fill")
        XCTAssertEqual(VerdictStyle(avoid, theme: AppRecipe.theme).color, Palette.redInk)

        let none = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.fish], severity: .allergy))
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(VerdictHeader.headlineColor(for: none), Palette.ink)
        // Lauf 12 (L3, gewollt): „Kein Treffer“ trägt jetzt eine Lupe (vorher kein Zeichen); nie ein Häkchen.
        XCTAssertEqual(VerdictHeader.symbol(for: none), VerdictHeader.noHitSymbol)
        XCTAssertFalse((VerdictHeader.symbol(for: none) ?? "").contains("checkmark"))
        XCTAssertNotEqual(VerdictStyle(none, theme: AppRecipe.theme).color, Palette.redInk)
        XCTAssertFalse(VerdictStyle(none, theme: AppRecipe.theme).symbol.contains("checkmark"))
    }

    /// Abgleich-Zeilen des Belegs (Entwurf B) und D25: Begründung nur bei Deckname/Klammer-Zutat/KI, nie bei Spuren.
    @MainActor
    func testReceiptRowsAndReasons() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        let rows = CheckReport.rows(verdict: verdict, analysis: analysis, profile: severe)
        XCTAssertEqual(rows.first?.id, "read")
        XCTAssertEqual(rows.first?.value, T("bon.read.full", analysis.ingredients.count))
        let nuts = try XCTUnwrap(rows.first { $0.id == Allergen.nuts.rawValue })
        XCTAssertEqual(nuts.value, T("bon.contains"))
        XCTAssertEqual(nuts.color, Palette.redInk)
        XCTAssertNotNil(nuts.detail)
        let peanuts = try XCTUnwrap(rows.first { $0.id == Allergen.peanuts.rawValue })
        // Lauf 21 (W1, gewollt): „Spur“ wie im Abzeichen (vorher „Spur · schwer“); die Schwere zeigt das Rot.
        XCTAssertEqual(peanuts.value, T("bon.traces"))
        XCTAssertEqual(peanuts.color, Palette.redInk)
        XCTAssertNil(peanuts.detail)
        // Lauf 16 (Q1, gewollt): `rows` bleibt ohne Spur-Begründung; der Beleg zeigt aber `reasonRows` – dort hat
        // jeder Treffer (auch die Spur) eine eigene Zeile mit kurzer Begründung (siehe testLauf16Q1…).
        // D25-Abnahme: Bild 3-ergebnis höchstens zwei Begründungen.
        XCTAssertLessThanOrEqual(rows.compactMap(\.detail).count, 2)

        // Ohne schwere Allergie: Spur gelb (Bernstein), nicht rot.
        let mild = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let mildRows = CheckReport.rows(verdict: AllergenCheck.verdict(for: analysis, profile: mild), analysis: analysis, profile: mild)
        let mildPeanuts = try XCTUnwrap(mildRows.first { $0.id == Allergen.peanuts.rawValue })
        XCTAssertEqual(mildPeanuts.value, T("bon.traces"))
        XCTAssertEqual(mildPeanuts.color, Palette.amberInk)
        // D25-Abnahme: Bild 3-ergebnis-mia höchstens eine Begründung.
        XCTAssertLessThanOrEqual(mildRows.compactMap(\.detail).count, 1)

        // Kein Treffer: "Fisch ··· 0" in Blaugrau, keine rote Zeile.
        let fish = AllergyProfile(allergens: [.fish], severity: .allergy)
        let noneRows = CheckReport.rows(verdict: AllergenCheck.verdict(for: analysis, profile: fish), analysis: analysis, profile: fish)
        XCTAssertEqual(noneRows.last?.value, "0")
        XCTAssertEqual(noneRows.last?.color, Palette.blueGrey)
        XCTAssertFalse(noneRows.contains { $0.color == Palette.redInk })

        // KI-Vermutung wird immer als solche begründet.
        let guess = Hit(key: "soy", title: "Soja", status: .possible, reason: "Lecithin", allergen: .soy, fromText: false)
        XCTAssertEqual(CheckReport.detail(for: guess), "Lecithin · " + T("report.fromAI"))
    }

    /// Beleg-Kopf: Datum und für wen; "Kein Versprechen"-Kasten gerade, Ecke 12, innen 16 (Wahl Punkt 5).
    @MainActor
    func testReceiptHeadAndPromiseBox() {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertTrue(CheckReport.headLine(date: date, personName: nil).hasSuffix(T("bon.for.me")))
        XCTAssertTrue(CheckReport.headLine(date: date, personName: "Mia").hasSuffix(T("bon.for", "Mia")))
        XCTAssertEqual(CheckReport.promiseCorner, 12)
        XCTAssertEqual(CheckReport.promisePadding, 16)
        // Lauf 9 (Küchenbeleg, Verbesserung 8, gewollte Änderung): Zahn 8 × 5 pt oben und unten (vorher 6 × 4 nur
        // unten), Urteil 36 pt (vorher 40).
        XCTAssertEqual(ReceiptShape.toothWidth, 8)
        XCTAssertEqual(ReceiptShape.toothHeight, 5)
        XCTAssertEqual(ReceiptFont.verdictSize, 36)
        XCTAssertGreaterThanOrEqual(ReceiptFont.resultSize, 13)
        XCTAssertEqual(ReceiptFont.monoSize, 12)
        // Zackenkante: Unterkante liegt 4 pt tiefer als der Ansatz der Zacken.
        let rect = CGRect(x: 0, y: 0, width: 60, height: 100)
        let bounds = ReceiptShape().path(in: rect).boundingRect
        XCTAssertEqual(bounds.maxY, 100, accuracy: 0.01)
        XCTAssertEqual(bounds.minY, 0, accuracy: 0.01)
        // Lauf 15 (O8, gewollt): 64 statt 40 – die letzte Zeile lag sonst unter dem Fertig-Knopf.
        XCTAssertEqual(CheckResultView.bottomPadding, 64)
    }

    /// D27: großer Titel; zwei Sorten mit gleichem Namen bekommen eine unterscheidende Unterzeile.
    @MainActor
    func testVariantNoteSeparatesSameNames() throws {
        let base = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            var copy = base
            copy.product = ProductInfo(name: "Knusper-Müsli", brand: "Hofgold")
            copy.ingredients = ingredients.map { Ingredient(text: $0, translation: "") }
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let berry = check(["Haferflocken (52 %)", "Dinkelflakes", "Zucker", "Haselnüsse", "Erdbeeren", "Himbeeren"], daysAgo: 1)
        let choco = check(["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Salz"], daysAgo: 2)
        let groups = ShelfGroup.make([berry, choco])
        XCTAssertEqual(groups.count, 2)
        let notes = groups.map { ShelfGroup.variantNote($0, among: groups) }
        XCTAssertTrue(notes.allSatisfy { $0 != nil })
        XCTAssertNotEqual(notes[0], notes[1])
        XCTAssertTrue(notes[0]?.contains("Haferflocken") ?? false)
        // Nur eine Sorte: keine Unterzeile.
        let single = ShelfGroup.make([berry])
        XCTAssertNil(ShelfGroup.variantNote(single[0], among: single))
    }

    /// D28: ein Personen-Symbol für alle; Fußtexte im Profil in allen 8 Sprachen höchstens 60 Zeichen.
    /// D29: Hinweis unter der Stärke-Frage kurz (eine Zeile). Übernommen aus A: Untertitel der Karte.
    @MainActor
    func testShortFootersAndCardSubtitle() throws {
        // Lauf 12 (Aufräumen L11, gewollt): `ProfileScreen.personSymbol` entfernt; seit Lauf 11 zeigt das Profil Gesichter.
        XCTAssertTrue(ProfileScreen.usesFaces)
        for lang in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: lang),
                                     "keine Texte für \(lang)")
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ProfileScreen.footerKeys {
                let text = try XCTUnwrap(table[key], "\(lang): \(key) fehlt")
                XCTAssertLessThanOrEqual(text.count, ProfileScreen.footerMaxLength, "\(lang): \(key)")
            }
            let severity = try XCTUnwrap(table["q.severity.sub"])
            XCTAssertLessThanOrEqual(severity.count, 50, "\(lang): q.severity.sub")
        }
        XCTAssertTrue(AllergyCardScreen.subtitle.contains("\(CardLanguage.all.count)"))
        XCTAssertEqual(AllergyCardScreen.number(0), "01")
        XCTAssertEqual(AllergyCardScreen.number(9), "10")
        // Lauf 6 (D34): 24 pt über der Leiste (vorher 40).
        // Lauf 24 (AB16, gewollt): 48 – 24 pt Verlauf über der Menüleiste plus 24 pt frei.
        XCTAssertEqual(AllergyCardScreen.bottomPadding, 48)
    }

    // Lauf 12 (Aufräumen L11, gewollt): `testLastReceiptStubWords` entfernt – den Bon-Abriss „Letzter Beleg“ gibt es
    // seit Lauf 11 nicht mehr auf dem Start, `ShieldView.stubWords` ist mit ihm weggefallen.

    // MARK: Prüfrunde 27.12., Lauf 6 (Funktion)

    /// M1: Eigener Eintrag "Rind" verschluckte "Rinderbrühe" (Ausnahme "rinde"). Jetzt nur echte Rinden als Ausnahme;
    /// "Rindfleisch" trifft auch "Rinderhackfleisch".
    func testLauf6CustomBeefNotSwallowed() {
        XCTAssertEqual(Detector.customStatus("Rind", in: "Rinderbrühe"), .contains)
        XCTAssertEqual(Detector.customStatus("Rind", in: "Rinderhackfleisch"), .contains)
        XCTAssertEqual(Detector.customStatus("Rind", in: "Rinderfett"), .contains)
        XCTAssertNil(Detector.customStatus("Rind", in: "Zimtrinde"))
        XCTAssertNil(Detector.customStatus("Rind", in: "Tamarinde"))
        XCTAssertEqual(Detector.customStatus("Rindfleisch", in: "Rinderhackfleisch"), .contains)
        XCTAssertEqual(Detector.customStatus("Rindfleisch", in: "Rinderbrühe"), .contains)
        XCTAssertNil(Detector.customStatus("Rindfleisch", in: "Zimtrinde"))
        XCTAssertNil(Detector.customStatus("Hühnerfleisch", in: "Hühnereiweiß"))
        // Wirkung im Urteil: keine Entwarnung mehr für eine Brühe.
        let soup = label("de", [Ingredient(text: "Rinderbrühe", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: soup, profile: AllergyProfile(allergens: [], custom: ["Rind"])).level, .contains)
    }

    /// M2: Doppelte Verneinung ("Cannot guarantee nut free") ist keine Entwarnung.
    func testLauf6DoubtedNegationIsAHit() {
        XCTAssertEqual(Detector.find(.nuts, in: "Cannot guarantee nut free")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "May not be nut free")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Cannot guarantee peanut free")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Nicht glutenfrei")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "not milk free")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "We can't guarantee nut free")?.sure, true)
        XCTAssertNil(Detector.find(.nuts, in: "nut free"))
        XCTAssertNil(Detector.find(.gluten, in: "glutenfrei"))
        // Der Zweifel gilt nur im eigenen Satz.
        XCTAssertNil(Detector.find(.gluten, in: "Kein Zuckerzusatz. Glutenfrei."))
        XCTAssertNil(Detector.find(.milk, in: "Ohne Zuckerzusatz, laktosefrei"))
        // Wirkung: Spuren-Satz "Cannot guarantee nut free" ergibt Spuren von Nüssen.
        let bar = label("en", [Ingredient(text: "sugar", translation: "")], traces: "Cannot guarantee nut free")
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: bar)?.status, .traces)
        XCTAssertNotEqual(AllergenCheck.verdict(for: bar, profile: AllergyProfile(allergens: [.nuts])).level, .nothingFound)
    }

    /// M3: Bei "Kein Treffer" steht der Warnsatz im Beleg, und der Hinweis "Etikett selbst lesen" fehlt nicht.
    @MainActor
    func testLauf6NothingFoundShowsWarning() throws {
        let none = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.fish], severity: .allergy))
        XCTAssertEqual(none.level, .nothingFound)
        // Lauf 15 (O4, gewollt): „keine Garantie“ steht in der Überschrift, der Hinweis ist ein kurzer Satz zum Etikett
        // und zu Rezepturen (vorher „Das ist keine Garantie …“ + „Beim Kauf …“ im Kasten).
        XCTAssertEqual(CheckReport.promiseLines, [T("verdict.none.hint")])
        XCTAssertTrue(VerdictHeader.title(none, personName: nil, theme: AppRecipe.theme)
            .contains(T("verdict.none.headline.for", T("person.you"))))
        XCTAssertTrue(CheckReport.showsAskSource(none))
    }

    /// M4: Steht ein Allergen nur im Spuren-Satz, die KI hat es aber als Zutat gelesen, heißt es nicht "Spuren möglich".
    func testLauf6AIContainsOverridesTextTraces() throws {
        var analysis = try demo()
        analysis.findings = analysis.findings.map { finding -> Finding in
            finding.allergen == .sesame ? Finding(allergen: .sesame, status: .contains, evidence: "Sesamsaat") : finding
        }
        XCTAssertEqual(AllergenCheck.detect(.sesame, in: analysis)?.status, .traces)
        let mild = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.sesame], severity: .allergy))
        XCTAssertEqual(mild.level, .unclear)
        XCTAssertEqual(mild.hits.first?.status, .possible)
        XCTAssertEqual(mild.hits.first?.reason, T("reason.traces.ai", Allergen.sesame.title, "Sesamsaat"))
        // Bei schwerer Allergie bleibt es "meiden" (Spur zählt dort schon als meiden).
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.sesame], severity: .severe))
        XCTAssertTrue(severe.avoid)
        // Ohne KI-"enthält" bleibt die Spur eine Spur.
        let plain = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.sesame], severity: .allergy))
        XCTAssertEqual(plain.level, .traces)
    }

    /// M5: Bier, Pils, Kekse, Oblaten, Waffeln (Gluten), Breitlinge und Sprotten (Fisch).
    func testLauf6MissedNames() {
        for text in ["Bier", "Pils", "alkoholfreies Bier", "Butterkekse", "Oblaten", "Waffeln", "Eiswaffel", "wafer"] {
            XCTAssertEqual(Detector.find(.gluten, in: text)?.sure, true, text)
        }
        XCTAssertEqual(Detector.find(.fish, in: "whitebait")?.sure, true)
        XCTAssertEqual(Detector.find(.fish, in: "sprats")?.sure, true)
        for text in ["Reiswaffeln", "Maiswaffel", "Ingwerbier", "Bierschinken", "Beeren", "Pilze"] {
            XCTAssertNil(Detector.find(.gluten, in: text), text)
        }
        let beer = label("de", [Ingredient(text: "Bier", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: beer, profile: AllergyProfile(allergens: [.gluten])).level, .contains)
    }

    /// M6: Fehlalarme bei Lecithin mit Herkunft in Klammern, Lupineneiweiß, Butterscotch-Aroma, Mariendistel.
    func testLauf6FalseAlarms() {
        XCTAssertNil(Detector.find(.soy, in: "Emulgator: Lecithine (Sonnenblume)"))
        XCTAssertNil(Detector.find(.soy, in: "E 322 (Raps)"))
        XCTAssertNil(Detector.find(.soy, in: "emulsifier: lecithins (sunflower)"))
        XCTAssertNil(Detector.find(.eggs, in: "Lupineneiweiß"))
        XCTAssertEqual(Detector.find(.lupin, in: "Lupineneiweiß")?.sure, true)
        XCTAssertNil(Detector.find(.milk, in: "Butterscotch Aroma"))
        XCTAssertNil(Detector.find(.milk, in: "milk thistle"))
        // Gegenproben: ohne Herkunft offen, mit Soja in der Klammer oder im Wort sicher.
        XCTAssertEqual(Detector.find(.soy, in: "Emulgator: Lecithine")?.sure, false)
        XCTAssertEqual(Detector.find(.soy, in: "Lecithine (Soja, Sonnenblume)")?.sure, true)
        XCTAssertEqual(Detector.find(.soy, in: "Sojalecithin (Sonnenblume)")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Butterscotch")?.sure, true)
        let bar = label("de", [Ingredient(text: "Zucker", translation: ""),
                               Ingredient(text: "Emulgator: Lecithine (Sonnenblume)", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: bar, profile: AllergyProfile(allergens: [.soy])).level, .nothingFound)
    }

    /// M7: Berichtigen füllt das Spuren-Feld auch ohne Übersetzung und verliert das Original nicht.
    func testLauf6CorrectionKeepsTraces() {
        let german = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Erdnüssen enthalten.")
        XCTAssertEqual(german.tracesForEditing, "Kann Spuren von Erdnüssen enthalten.")
        let unchanged = german.corrected(text: german.ingredientText, traces: german.tracesForEditing, checkedWhole: true,
                                         appLanguage: "de")
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: unchanged)?.status, .traces)
        // Übersetzung geändert: Das (nicht gezeigte) Original bleibt und wird weiter abgeglichen.
        var french = label("fr", [Ingredient(text: "sucre", translation: "Zucker", matchEN: "sugar")],
                           traces: "Peut contenir des traces d'arachides.")
        french.tracesStatement = "Kann Spuren von Erdnüssen enthalten."
        let edited = french.corrected(text: french.ingredientText, traces: "Kann Spuren von Erdnüssen und Sesam enthalten.",
                                      checkedWhole: true, appLanguage: "de")
        XCTAssertEqual(edited.tracesOriginal, "Peut contenir des traces d'arachides.")
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: edited)?.status, .traces)
        XCTAssertEqual(AllergenCheck.detect(.sesame, in: edited)?.status, .traces)
        // Feld geleert: kein Spuren-Satz mehr.
        let cleared = german.corrected(text: german.ingredientText, traces: "", checkedWhole: true, appLanguage: "de")
        XCTAssertTrue(cleared.tracesOriginal.isEmpty && cleared.tracesStatement.isEmpty)
    }

    /// M8: Schwere Allergie, nur Spuren, Liste unvollständig: Urteil bleibt "meiden", dazu der Hinweis.
    @MainActor
    func testLauf6SevereTracesIncompleteHint() throws {
        var analysis = try demo()
        analysis.listReadable = .partial
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(severe.level, .traces)
        XCTAssertTrue(CheckReport.showsIncompleteHint(verdict: severe, analysis: analysis))
        let whole = try demo()
        let wholeVerdict = AllergenCheck.verdict(for: whole, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertFalse(CheckReport.showsIncompleteHint(verdict: wholeVerdict, analysis: whole))
        XCTAssertFalse(T("report.incomplete").isEmpty)
    }

    /// M9: Das gespeicherte Foto hat 1600 px lange Kante (vorher 640), damit "Stelle im Foto" lesbar bleibt.
    func testLauf6StoredPhotoResolution() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: 3200, height: 2400)
        let big = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        let data = try XCTUnwrap(CheckPhoto.storedJPEG(big))
        let stored = try XCTUnwrap(UIImage(data: data))
        XCTAssertEqual(max(stored.size.width, stored.size.height) * stored.scale, 1600, accuracy: 1)
    }

    /// K3-Rest: Export und Fehlermeldung nennen die Person ("Nicht für Mia").
    @MainActor
    func testLauf6ExportNamesPerson() throws {
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.nuts]))
        let line = ShelfView.exportVerdict(verdict, personName: "Mia", theme: AppRecipe.theme)
        // Lauf 26 (AG6, gewollt): „Für Mia · Nicht geeignet“ statt „Nicht für Mia“ – Person bleibt genannt.
        XCTAssertTrue(line.hasPrefix(T("cross.for", "Mia")))
        XCTAssertTrue(line.contains(VerdictStyle.unsuitableHeadline))
        XCTAssertTrue(line.contains(Allergen.nuts.title))
        XCTAssertTrue(ShelfView.exportVerdict(verdict, personName: nil, theme: AppRecipe.theme)
            .hasPrefix(T("cross.for.me")))
    }

    /// D25-Rest: keine Begründung, wenn die Zutat das Allergen selbst ist ("Sesam (12 %)"); "Haselnussmark" behält sie.
    @MainActor
    func testLauf6NoSelfEvidentReason() {
        let sesame = label("de", [Ingredient(text: "Sesam (12 %)", translation: "")])
        let profile = AllergyProfile(allergens: [.sesame, .nuts])
        let rows = CheckReport.rows(verdict: AllergenCheck.verdict(for: sesame, profile: profile), analysis: sesame, profile: profile)
        let sesameRow = rows.first { $0.id == Allergen.sesame.rawValue }
        XCTAssertNotNil(sesameRow)
        XCTAssertNil(sesameRow?.detail)
        let paste = label("de", [Ingredient(text: "Haselnussmark", translation: "")])
        let pasteRows = CheckReport.rows(verdict: AllergenCheck.verdict(for: paste, profile: profile), analysis: paste, profile: profile)
        XCTAssertNotNil(pasteRows.first { $0.id == Allergen.nuts.rawValue }?.detail)
    }

    // MARK: Prüfrunde 27.12., Lauf 6 (Design)

    /// D30: Nur "enthält" ist hinterlegt; im Bild 3-ergebnis-mia ist "Süßmolkenpulver" das einzige hinterlegte Wort.
    /// Kein Leerraum vor Komma oder Klammer hinter einem markierten Wort.
    @MainActor
    func testLauf6TraceNeverLouderThanContains() throws {
        for tone in [MarkTone.redDashed, .yellow, .paleYellow] {
            XCTAssertEqual(tone.fill, Color.clear)
            XCTAssertNotNil(tone.underline)
        }
        XCTAssertNotEqual(MarkTone.red.fill, Color.clear)
        XCTAssertEqual(MarkTone.red.weight, .bold)
        XCTAssertEqual(MarkTone.yellow.weight, .semibold)
        XCTAssertNil(MarkTone.red.dash)
        XCTAssertEqual(MarkTone.yellow.dash, MarkFill.dashPattern)
        // Lauf 7 (D43, Design-Entscheid): nur noch zwei Codes (Fläche = enthalten, gestrichelt = Spur oder möglich);
        // "möglich" ist darum gestrichelt statt gepunktet.
        XCTAssertEqual(MarkTone.paleYellow.dash, MarkFill.dashPattern)
        let mild = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let marking = LabelMarking.make(try demo(), profile: mild, translated: false)
        let filled = (marking.ingredients + marking.traces).filter { word in
            guard let status = word.status else { return false }
            return status.tone(tracesMatter: false).fill != Color.clear
        }
        XCTAssertEqual(filled.map(\.text), ["Süßmolkenpulver"])
        XCTAssertFalse(marking.traces.filter { $0.status != nil }.isEmpty)
        // Abstand: zu einem Satzzeichen 0 pt, zu einem Leerzeichen 3 pt.
        XCTAssertEqual(CheckReport.markPadding(lead: "", tail: ", ").trailing, 0)
        XCTAssertEqual(CheckReport.markPadding(lead: "(", tail: ")").leading, 0)
        XCTAssertEqual(CheckReport.markPadding(lead: "", tail: " ").trailing, 3)
        XCTAssertEqual(CheckReport.markPadding(lead: "", tail: " ").leading, 3)
    }

    /// D31: Sucher hell mit Ecken in Petrol; D33: Titelkante "Produkte" wie "Karte"; D34: Hinweis nur bei
    /// unübersetzten eigenen Einträgen in einer anderen Kartensprache.
    @MainActor
    func testLauf6StartShelfCardLayout() {
        func rgb(_ color: UIColor, dark: Bool) -> (CGFloat, CGFloat, CGFloat) {
            let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
            return (r, g, b)
        }
        let light = rgb(PaletteValues.viewfinder, dark: false)
        // Lauf 9 (Küchenbeleg, gewollte Änderung): Sucher in Leinen #F3ECE2 auf dem Papier (vorher kühles #E9EDF1).
        XCTAssertEqual(light.0, CGFloat(0xF3) / 255, accuracy: 0.01)
        XCTAssertEqual(light.2, CGFloat(0xE2) / 255, accuracy: 0.01)
        XCTAssertEqual(rgb(PaletteValues.petrol, dark: false).1, CGFloat(0x5A) / 255, accuracy: 0.01)
        XCTAssertEqual(ShieldView.viewfinderFill, Palette.viewfinder)
        XCTAssertEqual(ShieldView.cornerColor, Palette.petrol)
        XCTAssertEqual(ShelfView.titleEdge, AppLayout.edge)
        let custom = AllergyProfile(allergens: [.peanuts], custom: ["Kiwi"])
        XCTAssertTrue(AllergyCardScreen.showsCustomHint(profile: custom, languageCode: "en", appLanguage: "de"))
        XCTAssertFalse(AllergyCardScreen.showsCustomHint(profile: custom, languageCode: "de", appLanguage: "de"))
        let group = AllergyProfile(allergens: [.peanuts], custom: ["group:lactose"])
        XCTAssertFalse(AllergyCardScreen.showsCustomHint(profile: group, languageCode: "en", appLanguage: "de"))
        XCTAssertFalse(AllergyCardScreen.showsCustomHint(profile: AllergyProfile(allergens: [.peanuts]), languageCode: "en",
                                                         appLanguage: "de"))
    }

    // MARK: Prüfrunde 27.12., Lauf 7 (Funktion)

    /// M2-Rest: Zweifel hinter der Verneinung und "unable/impossible" sind keine Entwarnung.
    func testLauf7DoubtAfterNegationIsAHit() {
        let cases: [(Allergen, String)] = [
            (.nuts, "Nut free cannot be guaranteed"), (.nuts, "Nut-free status cannot be guaranteed"),
            (.peanuts, "Peanut free is not guaranteed"), (.gluten, "Glutenfrei kann nicht garantiert werden"),
            (.milk, "Unable to guarantee dairy free"), (.nuts, "Impossible to guarantee nut free")
        ]
        for (allergen, text) in cases {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        // Ohne Zweifel bleibt die Zusicherung eine Entwarnung.
        XCTAssertNil(Detector.find(.nuts, in: "Guaranteed nut free"))
        XCTAssertNil(Detector.find(.gluten, in: "Garantiert glutenfrei"))
        XCTAssertNil(Detector.find(.gluten, in: "Kein Zuckerzusatz. Glutenfrei."))
        let bar = label("en", [Ingredient(text: "sugar", translation: "")], traces: "Nut free cannot be guaranteed.")
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: bar)?.status, .traces)
    }

    /// Q1: eigene Einträge auf Italienisch, Spanisch, Portugiesisch, Niederländisch und Polnisch auch in anderer Form.
    func testLauf7CustomEntriesForeignForms() {
        let cases: [(String, String)] = [
            ("Pomodori", "passata di pomodoro"), ("Pomodoro", "pomodori pelati"), ("Pesche", "pesca"),
            ("Cipolla", "cipolle"), ("Funghi", "fungo"), ("Mele", "mela"), ("Piselli", "pisello"), ("Peperoni", "peperone"),
            ("Melocotones", "melocotón"), ("Champiñones", "champiñón"), ("Limões", "limão"), ("Pimentões", "pimentão"),
            ("Tomaten", "tomaat"), ("Tomaat", "tomatenpuree"), ("Bananen", "banaan"), ("Uien", "ui"),
            ("Truskawki", "truskawek"), ("Truskawki", "truskawkowy"), ("Truskawka", "truskawki"), ("Cebula", "cebuli"),
            ("Jabłka", "jabłek")
        ]
        for (entry, text) in cases {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .contains, "\(entry) / \(text)")
        }
        // Hilfsweise gleiche Grundform: nur "möglich".
        XCTAssertEqual(Detector.customStatus("Tomate", in: "tomaat"), .possible)
        // Gegenproben: keine Treffer bei Fehlfreunden.
        let none: [(String, String)] = [
            ("Mele", "melanzane"), ("Pesche", "pesce"), ("Pesche", "Zona de pesca FAO 27"), ("Chicken", "chickpeas"),
            ("Schwein", "Schweizer Käse"), ("Lime", "lima beans"), ("Chili", "Lachs aus Chile"), ("Zucchini", "zucchero"),
            ("Cocoa", "coconut milk"), ("Reis", "rei"), ("Wein", "Weizen")
        ]
        for (entry, text) in none {
            XCTAssertNil(Detector.customStatus(entry, in: text), "\(entry) / \(text)")
        }
        let soup = label("it", [Ingredient(text: "passata di pomodoro", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: soup, profile: AllergyProfile(allergens: [], custom: ["Pomodori"])).level,
                       .contains)
    }

    /// Q2: englische kurze Grundform ("Peas" → "pea protein").
    func testLauf7CustomShortEnglishStem() {
        XCTAssertEqual(Detector.customStatus("Peas", in: "pea protein"), .contains)
        XCTAssertEqual(Detector.customStatus("Peas", in: "pea starch"), .contains)
        XCTAssertEqual(Detector.customStatus("Peas", in: "pea fibre"), .contains)
        XCTAssertEqual(Detector.customStatus("Figs", in: "dried fig paste"), .contains)
        XCTAssertEqual(Detector.customStatus("Figs", in: "fig"), .contains)
        XCTAssertEqual(Detector.customStatus("Yams", in: "yam flour"), .contains)
        XCTAssertNil(Detector.customStatus("Peas", in: "chickpeas"))
        XCTAssertNil(Detector.customStatus("Figs", in: "figure"))
        XCTAssertNil(Detector.customStatus("Mais", in: "Mai"))
    }

    /// Q3: Meeresfrüchte sind Krebs- und Weichtiere "möglich"; Schalentiere zusätzlich Weichtiere "möglich".
    func testLauf7SeafoodIsPossible() {
        for text in ["Meeresfrüchte", "seafood", "fruits de mer", "mariscos", "frutti di mare", "frutos do mar", "zeevruchten",
                     "owoce morza"] {
            XCTAssertEqual(Detector.find(.crustaceans, in: text)?.sure, false, text)
            XCTAssertEqual(Detector.find(.molluscs, in: text)?.sure, false, text)
        }
        for text in ["Schalentiere", "shellfish"] {
            XCTAssertEqual(Detector.find(.crustaceans, in: text)?.sure, true, text)
            XCTAssertEqual(Detector.find(.molluscs, in: text)?.sure, false, text)
        }
        let paella = label("es", [Ingredient(text: "mariscos", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: paella, profile: AllergyProfile(allergens: [.molluscs])).level, .unclear)
        // Im Spuren-Satz: keine Entwarnung.
        let crisps = label("de", [Ingredient(text: "Kartoffeln", translation: "")],
                           traces: "Kann Spuren von Meeresfrüchten enthalten.")
        XCTAssertEqual(AllergenCheck.detect(.crustaceans, in: crisps)?.status, .traces)
        XCTAssertNotEqual(AllergenCheck.verdict(for: crisps, profile: AllergyProfile(allergens: [.crustaceans])).level,
                          .nothingFound)
    }

    /// Q4: Ergänzungsstrich ("Erd- und Haselnüsse").
    func testLauf7SuspendedHyphen() {
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd- und Haselnüssen")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Erd- und Haselnüssen")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd-, Hasel- und Walnüsse")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "Weich- und Krebstiere")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Milch- und Eibestandteile")?.sure, true)
        XCTAssertEqual(Detector.find(.crustaceans, in: "Schalen- und Krustentiere")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Kann Spuren von Erd- und Schalenfrüchten enthalten")?.sure, true)
        XCTAssertTrue(Detector.expandingSuspendedHyphens("Erd- und Haselnüssen").hasPrefix("Erdnüssen"))
        // Ohne Bindestrich-Ergänzung unverändert.
        XCTAssertEqual(Detector.expandingSuspendedHyphens("Zucker, Salz"), "Zucker, Salz")
        XCTAssertNil(Detector.find(.peanuts, in: "Hasel- und Walnüsse"))
    }

    /// Q5, Q6: Krustentiere, Langustinen; Eier einzeln (nicht "-ei" allgemein).
    func testLauf7CrustaceansAndEggWords() {
        for text in ["Krustentiere", "Krustentierextrakt", "Langustinen"] {
            XCTAssertEqual(Detector.find(.crustaceans, in: text)?.sure, true, text)
        }
        for text in ["Freilandei", "Bodenhaltungsei", "Wachtelei", "Gänseei", "Entenei", "Eibestandteile", "Eimasse"] {
            XCTAssertEqual(Detector.find(.eggs, in: text)?.sure, true, text)
        }
        for text in ["Brei", "Haferbrei", "Bäckerei", "Partei", "Sole", "Solei", "Konditorei"] {
            XCTAssertNil(Detector.find(.eggs, in: text), text)
        }
    }

    /// Q7: Teige, Gebäck und Nudeln (Gluten); "pasta" nicht als Paste.
    func testLauf7GlutenBaseWords() {
        let hits: [String] = ["Blätterteig", "Mürbeteig", "Hefeteig", "Pizzateig", "Strudelteig", "Biskuit", "Spekulatius",
                              "Baguette", "Croissant", "Semmel", "Sauerteig", "biscuits", "crackers", "cookies", "pastry",
                              "puff pastry", "pie crust", "dough", "pasta", "spaghetti", "pita", "bagel", "sponge cake",
                              "crispbread", "rusk", "pasta di semola di grano duro"]
        for text in hits {
            XCTAssertEqual(Detector.find(.gluten, in: text)?.sure, true, text)
        }
        let none: [String] = ["tomato paste", "pasta di cacao", "pasta de cacao", "pasta pomidorowa", "pasta sauce",
                              "rice pasta", "rice crackers", "gluten free pasta", "Pastinaken"]
        for text in none {
            XCTAssertNil(Detector.find(.gluten, in: text), text)
        }
    }

    /// Q8: weiße Schokolade in acht Sprachen, Stracciatella, Ayran, Lassi, Labneh (Milch).
    func testLauf7WhiteChocolateIsMilk() {
        let hits: [String] = ["weiße Schokolade", "Weisse Schokolade", "white chocolate", "cioccolato bianco", "chocolat blanc",
                              "chocolate blanco", "chocolate branco", "witte chocolade", "biała czekolada", "Stracciatella",
                              "Ayran", "Lassi", "Labneh"]
        for text in hits {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
        XCTAssertNil(Detector.find(.milk, in: "classic"))
    }

    /// Q9: weitere Fische; kurze Wörter nur ganz, "sole", "sola", "bar" nur in Verbindungen.
    func testLauf7MoreFish() {
        let hits: [String] = ["Seezunge", "Pollack", "Köhler", "Wittling", "Rotzunge", "Bückling", "eel", "pilchards",
                              "whiting", "coley", "snapper", "sea bream", "bream", "turbot", "perch", "pike", "shark", "skate",
                              "mullet", "roe", "dashi", "Caesar dressing", "taramasalata", "lieu", "boquerón", "nasello",
                              "baccalà", "bottarga", "dorada", "orata", "dourada", "lubina", "branzino", "robalo", "zeebaars",
                              "filete de sola", "linguado", "tong", "raie", "raya", "stoccafisso", "stokvis", "filet de bar"]
        for text in hits {
            XCTAssertEqual(Detector.find(.fish, in: text)?.sure, true, text)
        }
        let none: [String] = ["Barbecue", "Bar", "perchance", "Roemer", "milieu", "Solanum", "sola", "sole", "decorata",
                              "Kohlrabi", "Kohlenhydrate", "cebolla dorada", "au lieu de sucre", "Pike Place", "tongue"]
        for text in none {
            XCTAssertNil(Detector.find(.fish, in: text), text)
        }
    }

    /// Q10, Q11: Soja, Nüsse, Sesam, Weich- und Krebstiere in weiteren Namen.
    func testLauf7MoreHiddenNames() {
        let hits: [(Allergen, String)] = [
            (.soy, "bean curd"), (.soy, "textured vegetable protein"), (.soy, "TVP"), (.soy, "Okara"), (.soy, "Bohnenquark"),
            (.nuts, "Frangipane"), (.nuts, "Amaretti"), (.nuts, "Florentiner"), (.nuts, "pralinato"), (.nuts, "maçapão"),
            (.nuts, "torrão"), (.nuts, "paranoten"), (.sesame, "Za'atar"), (.sesame, "Dukkah"), (.sesame, "Furikake"),
            (.sesame, "ajonjolí"),
            (.molluscs, "palourdes"), (.molluscs, "bulots"), (.molluscs, "berberechos"), (.molluscs, "navajas"),
            (.molluscs, "chipirones"), (.molluscs, "totani"), (.molluscs, "moscardini"), (.molluscs, "seppiola"),
            (.molluscs, "kokkels"), (.molluscs, "zeekat"), (.molluscs, "mątwa"), (.molluscs, "molho de ostra"),
            (.crustaceans, "langusta"), (.crustaceans, "rak"), (.crustaceans, "raki"), (.crustaceans, "mazzancolle"),
            (.crustaceans, "canocchie"), (.crustaceans, "percebes"), (.crustaceans, "centolla"), (.crustaceans, "santola")
        ]
        for (allergen, text) in hits {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        XCTAssertNil(Detector.find(.milk, in: "bean curd"))
        XCTAssertNil(Detector.find(.nuts, in: "torrão de açúcar"))
        XCTAssertNil(Detector.find(.nuts, in: "eggs florentine"))
        for text in ["rakia", "Rakete"] {
            XCTAssertNil(Detector.find(.crustaceans, in: text), text)
        }
    }

    /// Q12: "ß" wird ausdrücklich zu "ss".
    func testLauf7SharpSIsDoubleS() {
        XCTAssertEqual(Matching.key("Haselnuß"), "haselnuss")
        XCTAssertEqual(Matching.key("Haselnuß"), Matching.key("Haselnuss"))
        XCTAssertEqual(Detector.find(.nuts, in: "Haselnuß")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Erdnußöl")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Süßmolkenpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Eiweiß")?.sure, false)
    }

    /// K1-Rest, P2-Rest: "free school caught" ist keine Verneinung; Austernseitlinge und Buttersalat sind kein Allergen.
    func testLauf7FreeSchoolAndLookalikes() {
        XCTAssertEqual(Detector.find(.fish, in: "Skipjack tuna free school caught")?.sure, true)
        XCTAssertNil(Detector.find(.molluscs, in: "Austernseitlinge"))
        XCTAssertNil(Detector.find(.milk, in: "butterhead lettuce"))
        XCTAssertNil(Detector.find(.milk, in: "Buttersalat"))
        XCTAssertEqual(Detector.find(.molluscs, in: "Austernsoße")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Butter")?.sure, true)
    }

    /// D31-Rest: Notruf 112 mit "in der EU" in allen acht Sprachen.
    func testLauf7EmergencyNumberSaysEU() throws {
        let marks: [String: String] = ["de": "EU", "en": "EU", "fr": "UE", "es": "UE", "it": "UE", "pt": "UE", "nl": "EU",
                                       "pl": "UE"]
        for (lang, mark) in marks {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil,
                                                      forLocalization: lang))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            let text = try XCTUnwrap(table["home.emergency.short"])
            XCTAssertTrue(text.contains("112") && text.contains(mark), "\(lang): \(text)")
        }
        XCTAssertTrue(T("home.emergency.short").contains("112"))
    }

    /// K3-Rest: Unterzeile nennt die Person; D33-Rest: Suche unter dem Titel; D34-Rest: Haftungshinweis in Kartensprache.
    @MainActor
    func testLauf7PersonSubtitleSearchAndCardDisclaimer() {
        let analysis = label("de", [Ingredient(text: "Emulgator: Lecithine", translation: "")])
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy]))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(VerdictStyle.subtitle(verdict, personName: nil, theme: AppRecipe.theme), T("verdict.unclear.sub"))
        XCTAssertEqual(VerdictStyle.subtitle(verdict, personName: "Mia", theme: AppRecipe.theme),
                       T("verdict.unclear.sub.for", "Mia"))
        XCTAssertTrue(T("verdict.unclear.sub.for", "Mia").contains("Mia"))
        XCTAssertTrue(ShelfView.searchInContent)
        for language in CardLanguage.all {
            XCTAssertNotNil(CardLanguage.disclaimers[language.code], language.code)
        }
        XCTAssertNotEqual(CardLanguage.english.disclaimer, CardLanguage.german.disclaimer)
        XCTAssertTrue(CardLanguage.french.disclaimer.contains("carte"))
    }

    // MARK: Prüfrunde 27.12., Lauf 7 (Design)

    /// D40: Der Beispielpreis-Satz ist im Bildschirmfoto unsichtbar (nicht leer, nur ein Wortverbinder); D55/D48:
    /// Kern-Texte sagen „Prüfungen“ statt „Analysen/Auswertungen“, mit denselben Platzhaltern wie im Kern.
    func testLauf7DesignCoreTexts() throws {
        let texts = AppRecipe.config.texts
        let sample = try XCTUnwrap(texts["paywall.fine.sample"])
        XCTAssertFalse(sample.isEmpty)
        XCTAssertTrue(sample.unicodeScalars.allSatisfy { $0.properties.generalCategory == .format }, sample)
        XCTAssertEqual(texts["settings.delete.message"], T("delete.message"))
        XCTAssertEqual(texts["settings.freeLeft"], T("core.freeLeft"))
        let trial = try XCTUnwrap(texts["onboarding.price.trial"])
        for placeholder in ["%1$d", "%2$@", "%3$@", "%4$d"] { XCTAssertTrue(trial.contains(placeholder), placeholder) }
        let plain = try XCTUnwrap(texts["onboarding.price"])
        for placeholder in ["%1$d", "%2$@", "%3$@"] { XCTAssertTrue(plain.contains(placeholder), placeholder) }
        XCTAssertTrue(try XCTUnwrap(texts["onboarding.price.free"]).contains("%d"))
        for key in ["settings.freeLeft", "onboarding.price", "onboarding.price.trial", "onboarding.price.free"] {
            let text = try XCTUnwrap(texts[key])
            XCTAssertFalse(text.contains("Analyse"), key)
            XCTAssertFalse(text.contains("Auswertung"), key)
            XCTAssertFalse(text.hasPrefix("core."), key)
        }
    }

    /// D43: zwei Codes (Fläche = enthalten, gestrichelt = Spur oder möglich), Farbe nur nach Stärke, eine Legende
    /// für alle Personen direkt unter der Zutatenliste. Sicherheitsgrundsatz: "Kein Treffer" nie grün, ohne Symbol.
    @MainActor
    func testLauf7DesignTwoMarkCodesOneLegend() throws {
        XCTAssertEqual(MarkTone.markCodes, 2)
        XCTAssertNotEqual(MarkTone.red.fill, Color.clear)
        XCTAssertNil(MarkTone.red.dash)
        for tone in [MarkTone.redDashed, .yellow, .paleYellow] {
            XCTAssertEqual(tone.fill, Color.clear)
            XCTAssertEqual(tone.dash, MarkTone.dashPattern)
        }
        // Farbe nur nach Stärke: enthalten immer rot; Spur und möglich rot bei schwerer Allergie, sonst gelb.
        for severe in [true, false] {
            XCTAssertEqual(FindingStatus.contains.ink(tracesMatter: severe), Palette.redInk)
            let expected = severe ? Palette.redInk : Palette.amberInk
            XCTAssertEqual(FindingStatus.traces.ink(tracesMatter: severe), expected)
            XCTAssertEqual(FindingStatus.possible.ink(tracesMatter: severe), expected)
            XCTAssertEqual(FindingStatus.traces.tone(tracesMatter: severe).dash,
                           FindingStatus.possible.tone(tracesMatter: severe).dash)
        }
        // Eine Legende, für jede Person dieselben Texte, in allen Sprachen übersetzt.
        // Lauf 9 (Mangel F1, gewollte Änderung): eine Zeile mit vier Einträgen (Form neutral, Farbe als Punkte).
        // Lauf 15 (O7, gewollt): nur noch zwei Zeichen (Fläche, gestrichelt), keine Farbpunkte.
        // Lauf 16 (Q5, gewollt): wieder eine feste Farb-Zeile „Farbe: ● meiden ● Vorsicht“ – vier Texte.
        // Lauf 24 (AB1, gewollt): drei getrennte Stufen statt „steht drin / Spur oder möglich“ – fünf Texte.
        // Lauf 26 (AG1, gewollt): eine Zeile ohne Farb-Zeile – drei Texte.
        XCTAssertEqual(ReceiptLegend.keys.count, 3)
        for key in ReceiptLegend.keys { XCTAssertNotEqual(T(key), key) }
        XCTAssertTrue(CheckReport.showsLegend(try demo()))
        XCTAssertFalse(CheckReport.showsLegend(label("de", [])))
        // Kein Treffer: Blaugrau, kein Symbol in der Zeile, Abzeichen neutral (Lupe), nie ein Häkchen.
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(none.level, .nothingFound)
        // Lauf 9 (Küchenbeleg, gewollte Änderung): Urteil „Kein Treffer“ in Tinte, Schiefer trägt die Tönung.
        XCTAssertEqual(VerdictHeader.headlineColor(for: none), Palette.ink)
        // Lauf 16 (Q2, gewollt): „Kein Treffer – keine Garantie“ trägt jetzt das Info-Zeichen (vorher kein Zeichen).
        XCTAssertEqual(CheckRow.lineSymbol(none), NoHitMark.symbol)
        let badge = CheckRow.badge(none, theme: AppRecipe.theme)
        XCTAssertEqual(badge.color, Palette.blueGrey)
        XCTAssertFalse(badge.symbol.contains("checkmark"))
    }

    /// D44: Begründung und Fuß in SF Pro 13–15 pt, Schrift mit mindestens 4,5:1 auf dem Papier (hell und dunkel).
    @MainActor
    func testLauf7DesignReasonReadable() {
        XCTAssertGreaterThanOrEqual(ReceiptFont.detailSize, 13)
        XCTAssertLessThanOrEqual(ReceiptFont.detailSize, 15)
        XCTAssertGreaterThanOrEqual(ReceiptFont.footSize, 13)
        XCTAssertLessThanOrEqual(ReceiptFont.footSize, 15)
        XCTAssertEqual(ReceiptFont.detailColor, Palette.secondaryInk)
        for dark in [false, true] {
            let ratio = contrast(rgb(PaletteValues.secondaryInk, dark: dark), rgb(PaletteValues.paper, dark: dark))
            XCTAssertGreaterThanOrEqual(ratio, 4.5, dark ? "dunkel" : "hell")
        }
    }

    /// D45: Schatten statt Druckschlitz, genau papierbreit, dunkel kräftiger; D46: 24-pt-Verlauf über dem Knopf.
    @MainActor
    func testLauf7DesignPrintSlotAndBars() {
        XCTAssertEqual(PrintSlotShade.overhang, 0)
        XCTAssertGreaterThan(PrintSlotShade.height, 0)
        func alpha(_ dark: Bool) -> CGFloat {
            let resolved = PaletteValues.slotShade.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
            var white: CGFloat = 0, value: CGFloat = 0
            resolved.getWhite(&white, alpha: &value)
            return value
        }
        XCTAssertGreaterThan(alpha(true), alpha(false))
        XCTAssertGreaterThan(alpha(false), 0)
        // Lauf 15 (O8, gewollt): Verlauf 32 statt 24 pt.
        // Lauf 19 (T8, gewollt): kein Verlauf mehr (Zeilen darin halb verblasst), dafür eine Linie über der Leiste.
        // Lauf 22 (Y4, gewollt): kurzer Verlauf (kürzer als eine Zeile) über der Linie, damit kein Zeilenrest hart
        // abgeschnitten wird; die Linie bleibt.
        // Lauf 23 (Z6, gewollt): Verlauf mindestens eine Zeile hoch – keine Zeile steht halb hart unter der Leiste.
        XCTAssertGreaterThanOrEqual(CheckResultView.fadeHeight, CheckResultView.bodyLineHeight)
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
    }

    /// D42: Titel "Für mich" + Allergen-Chips statt des langen Satzes; Sucher 130 pt; Unterzeilen zwei Zeilen.
    @MainActor
    func testLauf7DesignStartTitleAndChips() {
        let me = Person(id: Person.meID, name: "Ich",
                        profile: AllergyProfile(allergens: [.peanuts, .nuts, .sesame], custom: ["Kiwi"], severity: .severe))
        XCTAssertEqual(ShieldView.title(for: me), T("home.title.me"))
        XCTAssertFalse(ShieldView.title(for: me).contains(Allergen.peanuts.title))
        let chips = ShieldView.chips(for: me)
        XCTAssertEqual(chips.count, 4)
        XCTAssertTrue(chips.contains(Allergen.nuts.shortTitle))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertTrue(ShieldView.title(for: mia).contains("Mia"))
        XCTAssertEqual(ShieldView.titleLineLimit, 1)
        // Lauf 16 (Q7, gewollt): 104 pt, damit „Zuletzt geprüft“ nicht unter der Menüleiste angeschnitten wird.
        XCTAssertEqual(ShieldView.viewfinderHeight, 104)
        // Lauf 12 (Aufräumen L11, gewollt): `ShieldView.detailLineLimit` entfernt.
        // Vorlesen weiter als ganzer Satz.
        XCTAssertTrue(ShieldView.sentence(for: me).contains(Allergen.nuts.shortTitle))
    }

    /// D47: Allergen-Symbole einheitlich als Umriss; D48: Stufen-Symbole für die Stärke, alle vorhanden.
    func testLauf7DesignOnboardingSymbols() {
        for allergen in Allergen.allCases {
            XCTAssertFalse(allergen.symbol.hasSuffix(".fill"), allergen.symbol)
            XCTAssertNotNil(UIImage(systemName: allergen.symbol), allergen.symbol)
        }
        let levels = Severity.allCases.map(\.levelSymbol)
        XCTAssertEqual(Set(levels).count, levels.count)
        for symbol in levels { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
    }

    /// D49 Schutzplan, D50/D51 Karte, D52 Produkte, D53 Begrüßung, D55 Profil.
    @MainActor
    func testLauf7DesignPlanCardShelfWelcomeProfile() {
        // D49: Rand 24, Schritte je eine Zeile mit Symbol, Schrittanzeige übersetzt.
        XCTAssertEqual(ShieldPlanView.edge, 24)
        XCTAssertEqual(ShieldPlanView.stepSymbols.count, ShieldPlanView.steps.count)
        for symbol in ShieldPlanView.stepSymbols { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
        XCTAssertNotEqual(T("plan.progress"), "plan.progress")
        XCTAssertGreaterThanOrEqual(ShieldPlanView.buttonBottomInset, 12)
        // D50: keine Neigung, dunkel #EDEDED statt Reinweiß, Nummern ≥ 13 pt, ein Begriff wie auf der Karte.
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.rotation, 0)
        // Lauf 9 (Mangel F6, gewollte Änderung): hell und dunkel dasselbe warme Papier mit Rand statt #EDEDED/Weiß.
        // Lauf 23 (Z16, gewollt): dunkel gedämpftes Creme #ECE4D6 (blendet nicht), hell bleibt #FFFCF6.
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.paper(dark: true), Color(hex: 0xECE4D6))
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.paper(dark: false), Color(hex: 0xFFFCF6))
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.PreviewStyle.numberSize, 13)
        XCTAssertEqual(AllergyCardScreen.previewTerm(.nuts, appLanguage: "de"), "Nüsse")
        for allergen in Allergen.allCases {
            XCTAssertEqual(AllergyCardScreen.previewTerm(allergen, appLanguage: "de"),
                           CardLanguage.split(CardLanguage.german.label(for: allergen)).head)
        }
        XCTAssertFalse(T("card.preview.severe").hasPrefix("Dazu"))
        // D51: Oberbegriff groß, Beispiele 20 pt.
        let nuts = CardLanguage.split("Nüsse (Mandeln, Haselnüsse, Walnüsse, Cashews …)")
        XCTAssertEqual(nuts.head, "Nüsse")
        XCTAssertEqual(nuts.examples, "Mandeln, Haselnüsse, Walnüsse, Cashews …")
        XCTAssertNil(CardLanguage.split("Eier").examples)
        XCTAssertEqual(CardLanguage.split("Eier").head, "Eier")
        XCTAssertEqual(FullCardView.headSize, 36)
        XCTAssertEqual(FullCardView.examplesSize, 20)
        // D52: Titel → Suche → Chips, Vorschaubild 56 pt, Symbol für enthalten/Spur/möglich verschieden.
        XCTAssertEqual(ShelfView.headerOrder, [.title, .search, .people])
        XCTAssertEqual(ShelfView.thumbSize, 56)
        // Lauf 22 (Y1, gewollt): Spur und möglich teilen den gestrichelten Kreis (wie im Bericht), das Wort daneben
        // unterscheidet; „enthalten“ bleibt anders.
        let statusSymbols = [FindingStatus.contains.symbol, FindingStatus.traces.symbol, FindingStatus.possible.symbol]
        // Lauf 23 (Z2, gewollt): drei Stufen, drei Zeichen.
        XCTAssertEqual(Set(statusSymbols).count, 3)
        XCTAssertNotEqual(FindingStatus.contains.symbol, FindingStatus.possible.symbol)
        // D53: zwei Zeilen im Titel der Begrüßung.
        let welcome = T("q.welcome.title").components(separatedBy: "\n")
        XCTAssertEqual(welcome.count, 2)
        XCTAssertTrue(welcome.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty })
        // D55: Allergene unter dem Namen 15 pt statt 12 pt.
        XCTAssertEqual(ProfileScreen.summaryFont, Font.subheadline)
    }

    /// D52: Die Zeile nennt das Urteil mit Symbol (Kreuz bei enthalten, Dreieck bei Spuren).
    @MainActor
    func testLauf7DesignShelfLineSymbols() throws {
        let analysis = try demo()
        let contains = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts]))
        XCTAssertEqual(CheckRow.lineSymbol(contains), FindingStatus.contains.symbol)
        let traces = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertTrue(traces.contains.isEmpty)
        XCTAssertEqual(CheckRow.lineSymbol(traces), FindingStatus.traces.symbol)
        XCTAssertEqual(CheckRow.badge(traces, theme: AppRecipe.theme).symbol, FindingStatus.traces.symbol)
    }

    // MARK: Prüfrunde 27.12., Lauf 8 (Funktion)

    /// R1: Ergänzungsstrich bei Beeren ("Erd- und Himbeeren" sind Erdbeeren und Himbeeren, keine Erdnüsse).
    func testLauf8BerryHyphens() {
        let cases: [(String, String)] = [
            ("Erdbeere", "Erd- und Himbeeren"), ("Himbeere", "Him- und Brombeeren"),
            ("Johannisbeeren", "Johannis- und Stachelbeeren"), ("Brombeeren", "Him- und Brombeeren")
        ]
        for (entry, text) in cases {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .contains, "\(entry) | \(text)")
        }
        XCTAssertNil(Detector.find(.peanuts, in: "Erd- und Himbeeren"))
        XCTAssertNil(Detector.find(.peanuts, in: "Joghurt mit Erd- und Brombeeren"))
        // Erdnüsse bleiben vor Nüssen und Schalenfrüchten.
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd- und Haselnüssen")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Kann Spuren von Erd- und Schalenfrüchten enthalten")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd-, Hasel- und Walnüsse")?.sure, true)
    }

    /// R4: Ergänzungsstrich vor "Erdnusskerne", "-stücke", "-öl", "-mus" ergänzt "nuss" mit ("Haselnusskerne").
    func testLauf8NutKernelHyphens() {
        let nuts: [String] = ["Hasel- und Erdnusskerne", "Hasel- und Erdnussstücke", "Hasel- oder Erdnussöl", "Hasel- und Erdnussmus",
                              "Wal- und Erdnusskerne", "Wal-, Hasel- und Erdnusskerne", "Pekan- und Erdnusskerne", "Pekankerne"]
        for text in nuts {
            XCTAssertEqual(Detector.find(.nuts, in: text)?.sure, true, text)
        }
        XCTAssertEqual(Detector.find(.peanuts, in: "Wal-, Hasel- und Erdnusskerne")?.sure, true)
        // Andere Wortteile bekommen nur das Grundwort: Pinienkerne sind keine Schalenfrüchte, Kakaobutter ist keine Milch.
        XCTAssertNil(Detector.find(.nuts, in: "Pinien- und Erdnusskerne"))
        XCTAssertEqual(Detector.find(.peanuts, in: "Pinien- und Erdnusskerne")?.sure, true)
        XCTAssertNil(Detector.find(.milk, in: "Kakao- und Erdnussbutter"))
    }

    /// R5: Zweifel bei "-freiheit" und in den anderen Sprachen der App ist keine Entwarnung.
    func testLauf8DoubtFreedomAndForeign() {
        let doubted: [(Allergen, String)] = [
            (.nuts, "Nussfreiheit kann nicht garantiert werden"), (.gluten, "Glutenfreiheit kann nicht garantiert werden"),
            (.milk, "Milchfreiheit nicht garantiert"), (.gluten, "Glutenvrij kan niet worden gegarandeerd"),
            (.gluten, "No se puede garantizar sin gluten"), (.gluten, "Non si può garantire senza glutine"),
            (.gluten, "Ne peut garantir sans gluten"), (.gluten, "Não é possível garantir sem glúten"),
            (.gluten, "Nie można zagwarantować produktu bez glutenu"), (.gluten, "Nie gwarantujemy produktu bezglutenowego")
        ]
        for (allergen, text) in doubted {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        // Ohne Zweifel bleibt es eine Entwarnung.
        let clear: [(Allergen, String)] = [
            (.gluten, "Glutenfreiheit"), (.nuts, "Nussfreiheit garantiert"), (.gluten, "sin gluten"), (.gluten, "sans gluten"),
            (.gluten, "senza glutine"), (.gluten, "glutenvrij"), (.gluten, "Produkt bezglutenowy"), (.gluten, "Garantizado sin gluten")
        ]
        for (allergen, text) in clear {
            XCTAssertNil(Detector.find(allergen, in: text), text)
        }
    }

    /// R6: Wortlücken bei Gluten, Milch und Fisch; "pasta dough" fällt nicht mehr unter "pasta d'…".
    func testLauf8WordGaps() {
        let gluten: [String] = ["Brioche", "Donut", "sourdough", "flatbread", "shortbread", "gingerbread", "breadsticks", "Grissini",
                                "tagliatelle", "penne", "fusilli", "Naan", "wholemeal flour", "plain flour", "self-raising flour",
                                "pasta dough"]
        for text in gluten {
            XCTAssertEqual(Detector.find(.gluten, in: text)?.sure, true, text)
        }
        for text in ["Leerdammer", "Maasdamer", "Limburger"] {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
        XCTAssertEqual(Detector.find(.fish, in: "Worcestersauce")?.sure, true)
        XCTAssertNil(Detector.find(.gluten, in: "pasta d'arachidi"))
        XCTAssertNil(Detector.find(.gluten, in: "gluten-free plain flour"))
    }

    /// R2: Eigene Einträge mit Grundwort ("Kokosnuss", "Kiwifrucht", "Sonnenblumenkerne") finden den Wortteil davor als "möglich".
    func testLauf8CompoundCustomEntries() {
        let possible: [(String, String)] = [
            ("Kokosnuss", "Kokosraspeln"), ("Kokosnuss", "Kokosöl"), ("Kokosnuss", "Kokosmilch"), ("Kiwifrucht", "Kiwi (12 %)"),
            ("Kiwifrucht", "Goldkiwi"), ("Kiwifruit", "kiwi"), ("Sonnenblumenkerne", "Sonnenblumenöl"),
            ("Sonnenblumenkerne", "Sonnenblumenlecithin")
        ]
        for (entry, text) in possible {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .possible, "\(entry) | \(text)")
        }
        // Fehlfreunde des Wortteils.
        let none: [(String, String)] = [
            ("Johannisbeere", "Johannisbrotkernmehl"), ("Traubenkerne", "Traubenzucker"), ("Sternfrucht", "Sternanis"),
            ("Sternfrucht", "Austernsoße"), ("Paranuss", "polvo para hornear"), ("Brotfrucht", "Brot"), ("Kiwifrucht", "Kiwano")
        ]
        for (entry, text) in none {
            XCTAssertNil(Detector.customStatus(entry, in: text), "\(entry) | \(text)")
        }
    }

    /// R3: Ein unsicherer Fund in einer Zutat geht einem sicheren Spuren-Fund vor (außer bei schwerer Allergie).
    func testLauf8UnsureIngredientBeatsTraces() {
        let lecithin = label("de", [Ingredient(text: "Emulgator: Lecithin", translation: "")],
                             traces: "Kann Spuren von Soja enthalten.")
        XCTAssertEqual(Detector.match(.soy, in: lecithin)?.status, .possible)
        XCTAssertEqual(Detector.match(.soy, in: lecithin, tracesMatter: true)?.status, .traces)
        let mild = AllergenCheck.verdict(for: lecithin, profile: AllergyProfile(allergens: [.soy], severity: .allergy))
        XCTAssertEqual(mild.level, .unclear)
        XCTAssertEqual(mild.hits.first?.status, .possible)
        let severe = AllergenCheck.verdict(for: lecithin, profile: AllergyProfile(allergens: [.soy], severity: .severe))
        XCTAssertEqual(severe.level, .traces)
        XCTAssertTrue(severe.avoid)
        let seafood = label("de", [Ingredient(text: "Meeresfrüchte", translation: "")],
                            traces: "Kann Spuren von Krebstieren enthalten.")
        XCTAssertEqual(Detector.match(.crustaceans, in: seafood)?.status, .possible)
        // Ohne unsicheren Zutaten-Fund bleibt es "Spuren".
        let plain = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Soja enthalten.")
        XCTAssertEqual(Detector.match(.soy, in: plain)?.status, .traces)
        // Eigene Einträge ebenso.
        let tea = label("de", [Ingredient(text: "Grünteeextrakt", translation: "")], traces: "Kann Spuren von Tee enthalten.")
        XCTAssertEqual(Detector.matchCustom("Tee", in: tea)?.status, .possible)
        XCTAssertEqual(Detector.matchCustom("Tee", in: tea, tracesMatter: true)?.status, .traces)
    }

    /// R7: "melk" (niederländisch Milch) nur am Wortanfang und in eigenen Zusammensetzungen.
    func testLauf8MelkWordStart() {
        for text in ["Kümmelkörner", "Kreuzkümmelkörner", "Schwarzkümmelkerne", "Semmelknödel", "Karamelkern"] {
            XCTAssertNil(Detector.find(.milk, in: text), text)
        }
        for text in ["volle melk", "magere-melkpoeder", "magermelkpoeder", "volmelkpoeder", "karnemelk", "melkchocolade"] {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
    }

    /// R8: Fehlalarme der neuen Wörter aus Lauf 7; Halwa ist nur "möglich" Sesam.
    func testLauf8NewWordFalseAlarms() {
        let none: [(Allergen, String)] = [
            (.gluten, "gibier"), (.gluten, "fond de gibier"), (.fish, "Lieu d'abattage : France"), (.fish, "lieu de naissance"),
            (.fish, "Roe deer"), (.fish, "pasas doradas"), (.fish, "linaza dorada"), (.milk, "Bohnenquark"),
            (.gluten, "pasta jajeczna"), (.gluten, "pasta warzywna"), (.gluten, "pasta wasabi"), (.gluten, "pasta harissa"),
            (.gluten, "pasta tahini"), (.milk, "puede ser"), (.milk, "pode ser"), (.soy, "Tamarillo"), (.eggs, "Eierfrucht"),
            (.milk, "Butterbirne")
        ]
        for (allergen, text) in none {
            XCTAssertNil(Detector.find(allergen, in: text), text)
        }
        let still: [(Allergen, String)] = [
            (.fish, "dorada"), (.fish, "filetes de dorada"), (.fish, "filet de lieu"), (.fish, "roe"), (.soy, "tamari"),
            (.soy, "Bohnenquark"), (.milk, "ser"), (.gluten, "pasta"), (.sesame, "Halva")
        ]
        for (allergen, text) in still {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        XCTAssertEqual(Detector.find(.sesame, in: "Halwa")?.sure, false)
        XCTAssertEqual(Detector.find(.sesame, in: "carrot halwa")?.sure, false)
    }

    /// R9: Eigene Einträge in anderen Sprachen: Fehlfreunde am Wortanfang weg, weitere Formen sicher.
    func testLauf8CustomForeignForms() {
        let none: [(String, String)] = [("Mela", "melanzane"), ("Ajo", "ajonjolí"), ("Ail", "ailes de poulet"), ("Pesca", "pescado")]
        for (entry, text) in none {
            XCTAssertNil(Detector.customStatus(entry, in: text), "\(entry) | \(text)")
        }
        let contains: [(String, String)] = [
            ("Uva", "uve"), ("Druif", "druiven"), ("Arancia", "arance"), ("Jabłko", "jabłek"), ("Marchew", "marchwi"),
            ("Mela", "mele"), ("Ajo", "ajo"), ("Ail", "ail"), ("Pesca", "pesche")
        ]
        for (entry, text) in contains {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .contains, "\(entry) | \(text)")
        }
    }

    /// R10: Zusicherung und Zweifel heben die Verneinung nur auf, wenn der Zweifel bei der Zusicherung steht.
    func testLauf8GuaranteeNearDoubt() {
        XCTAssertNil(Detector.find(.gluten, in: "Guaranteed gluten free and not from concentrate"))
        XCTAssertEqual(Detector.find(.nuts, in: "We cannot guarantee that this product is nut free")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Nut free cannot be guaranteed")?.sure, true)
        // Polnisch "nie" (nicht) vor "bezglutenowy".
        XCTAssertEqual(Detector.find(.gluten, in: "Produkt nie jest bezglutenowy")?.sure, true)
        XCTAssertNil(Detector.find(.gluten, in: "Produkt bezglutenowy"))
    }

    /// K3-Rest2: Ohne gewählte Allergene nennt die Unterzeile die andere Person.
    @MainActor
    func testLauf8NoProfileSubtitleNamesPerson() {
        let verdict = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")]),
                                            profile: AllergyProfile(allergens: []))
        XCTAssertTrue(verdict.profileEmpty)
        XCTAssertEqual(VerdictStyle.subtitle(verdict, personName: nil, theme: AppRecipe.theme), T("report.noProfile"))
        XCTAssertEqual(VerdictStyle.subtitle(verdict, personName: "Mia", theme: AppRecipe.theme), T("report.noProfile.for", "Mia"))
        XCTAssertTrue(T("report.noProfile.for", "Mia").contains("Mia"))
    }

    // MARK: Prüfrunde 27.12., Lauf 9 (Funktion)

    /// T1: Zweifel an der Zusicherung vor dem Komma gilt im ganzen Satz.
    func testLauf9T1DoubtBeforeComma() {
        let hits: [(Allergen, String)] = [
            (.gluten, "Wir können nicht garantieren, dass das Produkt glutenfrei ist"),
            (.nuts, "Wir können nicht garantieren, dass das Produkt nussfrei ist"),
            (.milk, "Wir können nicht garantieren, dass das Produkt laktosefrei ist"),
            (.milk, "Wir können nicht garantieren, dass das Produkt milchfrei ist"),
            (.gluten, "Nie możemy zagwarantować, że produkt jest bezglutenowy"),
            (.nuts, "We cannot guarantee, that this product is nut free"),
            (.gluten, "Glutenfrei, das können wir nicht garantieren")
        ]
        for (allergen, text) in hits {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        // Gegenprobe: Zweifel ohne Zusicherung im selben Abschnitt, anderer Satz, Zusicherung ohne Zweifel.
        let none: [(Allergen, String)] = [
            (.gluten, "Kein Zuckerzusatz, garantiert glutenfrei"), (.gluten, "Glutenfrei, laktosefrei"),
            (.gluten, "Wir garantieren, dass das Produkt glutenfrei ist"), (.nuts, "Nicht gefärbt, nussfrei"),
            (.gluten, "Nicht garantiert vegan. Glutenfrei")
        ]
        for (allergen, text) in none {
            XCTAssertNil(Detector.find(allergen, in: text), text)
        }
    }

    /// T2 und R1-Rest: Ergänzungsstrich mit innerem Grundwort im letzten Wort.
    func testLauf9T2SuspendedInnerHead() {
        let custom: [(String, String)] = [
            ("Erdbeere", "Erd- und Himbeerstücke"), ("Erdbeere", "Erd- und Himbeerpüree"),
            ("Erdbeere", "Erd- und Himbeerfruchtzubereitung"), ("Erdbeere", "Erd- und Himbeersaftkonzentrat"),
            ("Erdbeere", "Erd- und Himbeerkonfitüre"), ("Himbeere", "Him- und Brombeermark"),
            ("Sauerkirsche", "Sauer- und Süßkirschsaft")
        ]
        for (entry, text) in custom {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .contains, text)
            XCTAssertNil(Detector.find(.peanuts, in: text), text)
        }
        let nuts: [String] = ["Hasel- und Erdnussgranulat", "Hasel- und Erdnussstückchen", "Wal- und Erdnusshälften"]
        for text in nuts {
            XCTAssertEqual(Detector.find(.nuts, in: text)?.sure, true, text)
            XCTAssertEqual(Detector.find(.peanuts, in: text)?.sure, true, text)
        }
        XCTAssertEqual(Detector.find(.nuts, in: "Hasel- und Macadamiastückchen")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "Weich- und Krebstierextrakt")?.sure, true)
        XCTAssertEqual(Detector.find(.crustaceans, in: "Weich- und Krebstierextrakt")?.sure, true)
        XCTAssertEqual(Detector.expandingSuspendedHyphens("Erd- und Himbeerstücke"), "Erdbeerstücke und Himbeerstücke")
        // Unverändert: Pinienkerne sind keine Schalenfrüchte, Kakaobutter ist keine Milch, "Erd-" vor Schalenfrüchten bleibt Erdnuss.
        XCTAssertNil(Detector.find(.nuts, in: "Pinien- und Erdnussgranulat"))
        XCTAssertNil(Detector.find(.milk, in: "Kakao- und Erdnussbutter"))
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd- und Schalenfrüchte")?.sure, true)
        XCTAssertEqual(Detector.find(.peanuts, in: "Erd- und Haselnüsse")?.sure, true)
    }

    /// T3: Eigene Einträge bei fremdsprachigem Etikett ohne Übersetzung: nie "nichts gefunden"; mit anderen Namen des
    /// Eintrags zählt die englische Fassung.
    func testLauf9T3CustomWithoutTranslation() {
        let strawberry = AllergyProfile(allergens: [], custom: ["Erdbeere"])
        let fragole = label("it", [Ingredient(text: "fragole", translation: "", matchEN: "strawberries")])
        XCTAssertEqual(AllergenCheck.verdict(for: fragole, profile: strawberry, appLanguage: "de").level, .contains)
        XCTAssertEqual(Detector.customStatus("Erdbeere", in: "fragole |  | strawberries"), .contains)
        // Eintrag ohne andere Namen: Zeile ohne Übersetzung bleibt ungeprüft.
        let kaki = AllergyProfile(allergens: [], custom: ["Kaki"])
        let sugar = label("it", [Ingredient(text: "zucchero", translation: "", matchEN: "sugar")])
        let open = AllergenCheck.verdict(for: sugar, profile: kaki, appLanguage: "de")
        XCTAssertEqual(open.level, .unclear)
        XCTAssertEqual(open.unmatched, ["zucchero"])
        XCTAssertEqual(AllergenCheck.nextStep(open, personName: nil), T("next.unmatched"))
        // Mit Übersetzung, gleicher Sprache von App und Etikett oder anderen Namen samt englischer Fassung: geprüft.
        let translated = label("it", [Ingredient(text: "zucchero", translation: "Zucker", matchEN: "sugar")])
        XCTAssertEqual(AllergenCheck.verdict(for: translated, profile: kaki, appLanguage: "de").level, .nothingFound)
        XCTAssertEqual(AllergenCheck.verdict(for: sugar, profile: kaki, appLanguage: "it").level, .nothingFound)
        XCTAssertEqual(AllergenCheck.verdict(for: sugar, profile: strawberry, appLanguage: "de").level, .nothingFound)
        // Englisches Etikett, deutsche App: Ohne Übersetzung nur mit anderen Namen geprüft.
        let english = label("en", [Ingredient(text: "sugar", translation: "")])
        XCTAssertEqual(AllergenCheck.verdict(for: english, profile: strawberry, appLanguage: "de").level, .nothingFound)
        XCTAssertEqual(AllergenCheck.verdict(for: english, profile: kaki, appLanguage: "de").level, .unclear)
        // Spuren-Satz ohne Übersetzung zählt mit; Gruppen (Laktose) suchen selbst auf Englisch.
        let traces = label("it", [Ingredient(text: "zucchero", translation: "Zucker", matchEN: "sugar")],
                           traces: "Può contenere tracce di cachi.", tracesEN: "May contain traces of persimmon.")
        XCTAssertEqual(AllergenCheck.verdict(for: traces, profile: kaki, appLanguage: "de").level, .unclear)
        let lactose = AllergyProfile(allergens: [], custom: ["group:lactose"])
        XCTAssertEqual(AllergenCheck.verdict(for: sugar, profile: lactose, appLanguage: "de").level, .nothingFound)
        // E-Nummern heißen überall gleich.
        let eNumber = label("it", [Ingredient(text: "E330", translation: "", matchEN: "E330")])
        XCTAssertEqual(AllergenCheck.verdict(for: eNumber, profile: kaki, appLanguage: "de").level, .nothingFound)
    }

    /// T4: englische Ein-Wort-Formen.
    func testLauf9T4EnglishOneWordForms() {
        for text in ["wholewheat flour", "oatmilk", "oatcakes", "Oatmilk (water, oats)"] {
            XCTAssertEqual(Detector.find(.gluten, in: text)?.sure, true, text)
        }
    }

    /// T5: Zweitliste fremder Sprachen.
    func testLauf9T5ForeignWords() {
        let hits: [(Allergen, String)] = [
            (.milk, "formaggi"), (.gluten, "paneermeel"), (.nuts, "schalenvruchten"), (.eggs, "mayonaise"),
            (.gluten, "moutextract"), (.soy, "śladowe ilości soi"), (.soy, "lecytyna z soi"), (.gluten, "pão ralado"),
            (.sulphites, "anidrido sulfuroso"), (.molluscs, "chocos"), (.molluscs, "berbigão"), (.molluscs, "encornets"),
            (.molluscs, "pétoncles"), (.molluscs, "coques"), (.fish, "abadejo"), (.crustaceans, "quisquillas"),
            (.nuts, "fruits à coques"), (.mustard, "moutarde")
        ]
        for (allergen, text) in hits {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        let none: [(Allergen, String)] = [
            (.gluten, "moutarde"), (.molluscs, "fruits à coques"), (.molluscs, "chocolat"), (.milk, "paneermeel"),
            (.eggs, "vegan mayonaise"), (.soy, "soif")
        ]
        for (allergen, text) in none {
            XCTAssertNil(Detector.find(allergen, in: text), text)
        }
    }

    /// T6: andere Namen häufiger eigener Einträge in den acht Sprachen; Hinweis im Profil.
    func testLauf9T6CustomSynonyms() {
        let contains: [(String, String)] = [
            ("Karotte", "Möhren"), ("Karotte", "Mohrrüben"), ("Karotte", "carrots"), ("Möhren", "Karotten"),
            ("Huhn", "Hähnchenbrust"), ("Huhn", "chicken"), ("Chicken", "Hähnchenbrust"), ("Palmöl", "Palmfett"),
            ("Palmöl", "Palmkernöl"), ("Palmöl", "palm oil"), ("Rosinen", "Sultaninen"), ("Rosinen", "Korinthen"),
            ("Rosinen", "raisins"), ("Sultaninen", "Rosinen"), ("Corn", "maize starch"), ("Mais", "corn starch"),
            ("Maize", "Maisstärke"), ("Paprika", "poivron"), ("Paprika", "bell peppers"), ("Erdbeere", "strawberries"),
            ("Erdbeere", "fraises")
        ]
        for (entry, text) in contains {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .contains, "\(entry) | \(text)")
        }
        let possible: [(String, String)] = [
            ("Huhn", "Geflügelfleisch"), ("Chicken", "poultry"), ("Paprika", "Chili"), ("Palmöl", "pflanzliche Fette (Palm, Kokos)")
        ]
        for (entry, text) in possible {
            XCTAssertEqual(Detector.customStatus(entry, in: text), .possible, "\(entry) | \(text)")
        }
        let none: [(String, String)] = [
            ("Rosinen", "raising agent"), ("Raisins", "self-raising flour"), ("Mais", "tomilho"), ("Corn", "acorn"),
            ("Corn", "peppercorns"), ("Corn", "cornichons"), ("Chicken", "Hühnervollei"), ("Chicken", "pollock"),
            ("Paprika", "pimenta preta"), ("Paprika", "red peppercorns"), ("Karotte", "zoethoutwortel"),
            ("Karotte", "beta-carotene"), ("Karotte", "Beta-Carotin"), ("Mais", "milho-painço"), ("Erdbeere", "fromage frais"),
            ("Rosinen", "blackcurrant"), ("Rosinen", "black currant juice"), ("Kip", "kippers")
        ]
        for (entry, text) in none {
            XCTAssertNil(Detector.customStatus(entry, in: text), "\(entry) | \(text)")
        }
        XCTAssertNotNil(Detector.synonyms(for: Detector.normalize("Möhren")))
        XCTAssertNil(Detector.synonyms(for: Detector.normalize("Kaki")))
        // Hinweis im Profil: Varianten einzeln eintragen, mit Beispiel in Klammern (in allen acht Sprachen).
        XCTAssertTrue(T("profile.custom.footer").contains("("))
    }

    /// T7: "alkoholfreies Bier" für den eigenen Eintrag "Alkohol" ist "möglich" (bis 0,5 %).
    func testLauf9T7NegatedCustomIsPossible() {
        XCTAssertEqual(Detector.customStatus("Alkohol", in: "alkoholfreies Bier"), .possible)
        XCTAssertEqual(Detector.customStatus("Alcohol", in: "alcohol free beer"), .possible)
        XCTAssertEqual(Detector.customStatus("Alcohol", in: "non-alcoholic beer"), .possible)
        XCTAssertEqual(Detector.customStatus("Alkohol", in: "Alkohol"), .contains)
        XCTAssertNil(Detector.customStatus("Alkohol", in: "Wasser"))
        let beer = label("de", [Ingredient(text: "alkoholfreies Bier", translation: "")])
        let verdict = AllergenCheck.verdict(for: beer, profile: AllergyProfile(allergens: [], custom: ["Alkohol"]), appLanguage: "de")
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.hits.first?.status, .possible)
    }

    /// T8: englische Namen für Käse, Bier, Gebäck, Fisch, Sulfite, Weichtiere und Sesam.
    func testLauf9T8EnglishNames() {
        let hits: [(Allergen, String)] = [
            (.milk, "Stilton"), (.milk, "Wensleydale"), (.milk, "Red Leicester"), (.milk, "Double Gloucester"), (.milk, "Edam"),
            (.gluten, "lager"), (.gluten, "ale"), (.gluten, "stout"), (.gluten, "pretzel"), (.gluten, "Laugengebäck"),
            (.fish, "basa"), (.fish, "kipper"), (.sulphites, "SO2"), (.molluscs, "winkles"), (.sesame, "benne seeds")
        ]
        for (allergen, text) in hits {
            XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, text)
        }
        let none: [(Allergen, String)] = [
            (.gluten, "ginger ale"), (.gluten, "Może zawierać orzechy, ale może też zawierać sezam"), (.milk, "edamame"),
            (.gluten, "kühl lagern"), (.milk, "Leicester"), (.fish, "Basilikum")
        ]
        for (allergen, text) in none {
            XCTAssertNil(Detector.find(allergen, in: text), text)
        }
    }

    /// K3-Rest2: Hauptschritt ohne gewählte Allergene nennt die andere Person.
    func testLauf9K3NoProfileStepNamesPerson() {
        let verdict = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")]),
                                            profile: AllergyProfile(allergens: []), appLanguage: "de")
        XCTAssertTrue(verdict.profileEmpty)
        XCTAssertEqual(AllergenCheck.nextStep(verdict, personName: "Mia"), T("next.profile.for", "Mia"))
        XCTAssertTrue(AllergenCheck.nextStep(verdict, personName: "Mia").contains("Mia"))
        XCTAssertEqual(AllergenCheck.nextStep(verdict, personName: nil), T("next.profile"))
        XCTAssertNotEqual(T("next.profile.for", "Mia"), "next.profile.for")
    }

    /// R9-Rest: "Uva" trifft die Verkleinerung "uvetta".
    func testLauf9R9Diminutive() {
        XCTAssertEqual(Detector.customStatus("Uva", in: "uvetta"), .contains)
        XCTAssertEqual(Detector.customStatus("Uva", in: "uvette"), .contains)
        XCTAssertTrue(Detector.customForms("uva").stems.contains("uvett"))
        XCTAssertNil(Detector.customStatus("Mela", in: "melanzane"))
    }

    // MARK: Lauf 9 – Design „Küchenbeleg“

    /// Farbe nur nach Stärke: enthalten immer Rot mit Fläche und durchgezogener Kante, Spur ohne Fläche gestrichelt –
    /// Rot bei schwerer Allergie, sonst Bernstein. „Enthalten“ ist immer lauter als „Spur“.
    @MainActor
    func testLauf9DesignColorByStrength() {
        for severe in [false, true] {
            let contains = HitChip.style(.contains, tracesMatter: severe)
            XCTAssertEqual(contains.fill, Palette.hitFill)
            XCTAssertEqual(contains.line, Palette.hitLine)
            XCTAssertEqual(contains.text, Palette.redInk)
            XCTAssertFalse(contains.dashed)
            XCTAssertEqual(contains.weight, .bold)
            XCTAssertNotNil(contains.symbol)
            for status in [FindingStatus.traces, .possible] {
                let trace = HitChip.style(status, tracesMatter: severe)
                // Lauf 19 (T5, gewollt): Spur auf Papier statt durchsichtig (Kontrast auf dem rosa Kopf), keine Rot-Fläche.
                XCTAssertEqual(trace.fill, HitChip.traceFill, "Spur auf Papier")
                XCTAssertNotEqual(trace.fill, Palette.hitFill)
                XCTAssertTrue(trace.dashed)
                XCTAssertEqual(trace.weight, .semibold)
                // Lauf 24 (AB1, gewollt): auch Spur- und möglich-Chips tragen ihr Stufenzeichen (vorher keins).
                XCTAssertEqual(trace.symbol, status.symbol)
                // Lauf 26 (AG5, gewollt): Rand des gelben Chips in der Schriftfarbe (vorher hell `traceLine`).
                XCTAssertEqual(trace.line, severe ? Palette.hitLine : Palette.amberInk)
                XCTAssertEqual(trace.text, severe ? Palette.redInk : Palette.amberInk)
            }
        }
        XCTAssertGreaterThan(MarkFill.underlineWidth, MarkFill.dashLineWidth)
        XCTAssertEqual(MarkTone.red.weight, .bold)
        XCTAssertEqual(MarkTone.redDashed.weight, .semibold)

        // Urteil und Tönung des oberen Bon-Teils nach Stärke.
        let analysis = try? demo()
        XCTAssertNotNil(analysis)
        if let analysis {
            let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
            let avoid = AllergenCheck.verdict(for: analysis, profile: severe)
            XCTAssertEqual(VerdictTone.of(avoid), .avoid)
            XCTAssertEqual(VerdictTone.of(avoid).tint, Palette.tintAvoid)
            XCTAssertEqual(VerdictHeader.headlineColor(for: avoid), Palette.hitLine)
        }
        let traceOnly = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Erdnüssen enthalten.")
        let mild = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        XCTAssertEqual(mild.level, .traces)
        XCTAssertEqual(VerdictTone.of(mild), .caution)
        XCTAssertEqual(VerdictHeader.headlineColor(for: mild), Palette.amberInk)
        let hard = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(VerdictTone.of(hard), .avoid)
        XCTAssertEqual(VerdictTone.avoid.headline, Palette.hitLine)
        XCTAssertEqual(VerdictTone.caution.headline, Palette.amberInk)
        XCTAssertEqual(VerdictTone.clear.headline, Palette.ink)
        XCTAssertEqual(VerdictTone.clear.tint, Palette.tintClear)
        XCTAssertNotEqual(VerdictTone.clear.tint, VerdictTone.avoid.tint)
    }

    /// Kontrast ≥ 4,5:1 für Mono-Kopfzeilen, Nebentexte, Urteile auf ihrer Tönung, Chips und Akzent (Menüleiste:
    /// aktives Ziel in der Akzentfarbe auf dem hellen bzw. dunklen Leistengrund), hell und dunkel.
    @MainActor
    func testLauf9DesignContrast() {
        let grounds: [UIColor] = [PaletteValues.paper, PaletteValues.linen, PaletteValues.tintAvoid,
                                  PaletteValues.tintCaution, PaletteValues.tintClear]
        for dark in [false, true] {
            let mode = dark ? "dunkel" : "hell"
            for ground in grounds {
                XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.mono, dark: dark), rgb(ground, dark: dark)), 4.5, "Mono \(mode)")
                XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.secondaryInk, dark: dark), rgb(ground, dark: dark)), 4.5, "Text 2 \(mode)")
                XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.ink, dark: dark), rgb(ground, dark: dark)), 7, "Tinte \(mode)")
            }
            // Verbesserung 1: Mono auf dem Papier mindestens 6:1.
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.mono, dark: dark), rgb(PaletteValues.paper, dark: dark)), 6)
            // Urteile auf ihrer Tönung.
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.hitLine, dark: dark), rgb(PaletteValues.tintAvoid, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.hitLine, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.amberInk, dark: dark), rgb(PaletteValues.tintCaution, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.amberInk, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.blueGrey, dark: dark), rgb(PaletteValues.tintClear, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.promise, dark: dark), rgb(PaletteValues.tintClear, dark: dark)), 4.5)
            // Chips: Schrift auf der Fläche bzw. auf dem Papier.
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.redInk, dark: dark), rgb(PaletteValues.hitFill, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.redInk, dark: dark), rgb(PaletteValues.tintAvoid, dark: dark)), 4.5)
            // Akzent (Knopf, Menüleiste aktiv).
            let accent = rgb(AppRecipe.petrolUI, dark: dark)
            XCTAssertGreaterThanOrEqual(contrast(accent, rgb(AppRecipe.onPetrolUI, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(accent, rgb(PaletteValues.linen, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(accent, rgb(PaletteValues.paper, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(accent, rgb(UIColor.systemBackground, dark: dark)), 4.5, "Menüleiste \(mode)")
            XCTAssertGreaterThanOrEqual(contrast(accent, rgb(UIColor.secondarySystemBackground, dark: dark)), 4.5, "Menüleiste \(mode)")
        }
        // Verbesserung 7: kein Hellcyan im Dunkeln. Lauf 26 (AG12, gewollt): dunkel Petrol statt Sand – Blau darf jetzt
        // über Rot liegen, aber gedämpft (Sättigung < 0,4; Hellcyan #62B8CC hatte 0,52).
        let darkAccent = rgb(AppRecipe.petrolUI, dark: true)
        let channels = [(darkAccent >> 16) & 0xFF, (darkAccent >> 8) & 0xFF, darkAccent & 0xFF].map { Double($0) }
        let high = channels.max() ?? 1, low = channels.min() ?? 0
        XCTAssertLessThan((high - low) / high, 0.4, "gedämpft, kein Hellcyan")
    }

    /// „Kein Treffer“ nie grün: Schrift, Tönung und Stempel in beiden Modi ohne Grün-Überhang; das Urteil in Tinte,
    /// immer mit „Das ist keine Garantie …“ und mit den tatsächlichen Suchwörtern.
    @MainActor
    func testLauf9DesignNoHitNeverGreen() {
        for dark in [false, true] {
            for color in [PaletteValues.blueGrey, PaletteValues.tintClear, PaletteValues.promise] {
                let value = rgb(color, dark: dark)
                let red = (value >> 16) & 0xFF, green = (value >> 8) & 0xFF, blue = value & 0xFF
                XCTAssertLessThanOrEqual(green, max(red, blue), "Kein Treffer grün (dunkel: \(dark))")
            }
        }
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let none = AllergenCheck.verdict(for: clean, profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(VerdictTone.of(none), .clear)
        XCTAssertEqual(VerdictHeader.headlineColor(for: none), Palette.ink)
        // Lauf 12 (L3, gewollt): „Kein Treffer“ trägt jetzt eine Lupe (vorher kein Zeichen); nie ein Häkchen.
        XCTAssertEqual(VerdictHeader.symbol(for: none), VerdictHeader.noHitSymbol)
        XCTAssertFalse((VerdictHeader.symbol(for: none) ?? "").contains("checkmark"))
        XCTAssertFalse(CheckReport.showsSummary(none))
        // Lauf 15 (O4, gewollt): eine Überschrift mit „keine Garantie“.
        XCTAssertEqual(VerdictHeader.title(none, personName: "Mia", theme: AppRecipe.theme), T("verdict.none.headline.for", "Mia"))
        XCTAssertNotNil(CheckReport.reason(none, profile: mia, personName: "Mia", theme: AppRecipe.theme))
        // Lauf 15 (O4, gewollt): ein kurzer Hinweis (die Garantie-Aussage steht in der Überschrift).
        XCTAssertEqual(CheckReport.promiseLines.first, T("verdict.none.hint"))

        // Verbesserung 5: "Gesucht: …" nur aus echten Suchwörtern des Abgleichs.
        let words = CheckReport.searchedWords(profile: mia, german: true)
        XCTAssertEqual(words.first, Allergen.milk.shortTitle)
        XCTAssertTrue(words.contains("Butter"))
        let titles = Set(mia.allergens.map { $0.shortTitle.lowercased() })
        let pool = Set(mia.allergens.flatMap { allergen -> [String] in
            let entry = AllergenTable.entries[allergen] ?? AllergenTable.Entry()
            return entry.anywhere + entry.exact + entry.wordStart
        })
        for word in words {
            XCTAssertTrue(titles.contains(word.lowercased()) || pool.contains(word.lowercased()), word)
        }
        XCTAssertEqual(Set(words.map { $0.lowercased() }).count, words.count, "keine doppelten Wörter")
        let text = CheckReport.searchedText(profile: mia, german: true)
        // Lauf 17 (R2, gewollt): „Beispiele für Suchwörter: Milch (…) · …“ und die Kürzung immer sichtbar
        // („… und N weitere“) statt eines „…“ nur ab 9 Wörtern.
        XCTAssertTrue(text.contains(Allergen.milk.shortTitle))
        let hidden = CheckReport.searchedGroups(profile: mia, german: true).reduce(0) { $0 + $1.hidden }
        XCTAssertGreaterThan(hidden, 0)
        XCTAssertTrue(text.hasSuffix(T("bon.searched.more", hidden)), text)
        XCTAssertTrue(CheckReport.searchedWords(profile: AllergyProfile(allergens: [], custom: ["Kiwi"]), german: true)
            .contains("Kiwi"))
    }

    /// Stempel bei „Kein Treffer“: ohne Haken, kein Siegel, gedreht und gedämpft; die Gesichter liegen als Bilder vor.
    /// Lauf 11 (H1, gewollte Änderung): Der runde Stempel ist durch den eckigen Vermerk `ReadNote` ersetzt (die
    /// Prüfung las ihn als Freigabe-Siegel). Geprüft wird jetzt: kein Ring, kein Haken, kein Siegel, nicht gedreht,
    /// normale Schreibung statt Versalien auf der Kreisbahn.
    @MainActor
    func testLauf9DesignStampWithoutCheckmark() {
        for part in ReadNote.parts {
            XCTAssertFalse(part.contains("check"), part)
            XCTAssertFalse(part.contains("seal"), part)
            XCTAssertFalse(part.contains("ring"), part)
        }
        XCTAssertEqual(ReadNote.rotation, 0)
        XCTAssertLessThanOrEqual(ReadNote.corner, 6)
        XCTAssertEqual(ReadNote.color, Palette.blueGrey)
        let note = ReadNote.text(personName: "Mia", date: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertTrue(note.contains("Mia"), note)
        XCTAssertFalse(note.contains("✓"))
        XCTAssertNotEqual(note, note.uppercased())
        XCTAssertFalse(ReadNote.text(personName: nil, date: Date()).isEmpty)
        XCTAssertEqual(FaceArt.names.count, 6)
        for name in FaceArt.names { XCTAssertNotNil(UIImage(named: name), name) }
        XCTAssertEqual(FaceArt.name(isMe: true, mood: .sorry), "face_ich_sorry")
        XCTAssertEqual(FaceArt.name(isMe: false, mood: .happy), "face_mia_happy")
    }

    /// Treffer-Zusammenfassung direkt unter dem Urteil: "4 Treffer", "8 Zutaten gelesen", Chips je Treffer.
    @MainActor
    func testLauf9DesignHitSummary() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        XCTAssertTrue(CheckReport.showsSummary(verdict))
        XCTAssertGreaterThanOrEqual(verdict.hits.count, 2)
        XCTAssertEqual(HitSummary.countLine(verdict.hits.count), T("bon.hits.many", verdict.hits.count))
        XCTAssertEqual(HitSummary.countLine(1), T("bon.hits.one"))
        XCTAssertNotEqual(T("bon.hits.one"), "bon.hits.one")
        XCTAssertEqual(CheckReport.readDone(analysis), T("bon.read.done", analysis.ingredients.count))
        XCTAssertEqual(ReceiptFont.summarySize, 15)
        XCTAssertEqual(HitChip.height, 32)
        // Stärkster Treffer zuerst: der erste Chip ist „enthalten“.
        XCTAssertEqual(verdict.hits.first?.status, .contains)
        // Kopf: Produkt links, Uhrzeit heute ohne Datum.
        XCTAssertEqual(CheckReport.headTitle(productName: "Knusper-Müsli", brand: "Hofgold"), "Hofgold · Knusper-Müsli")
        XCTAssertEqual(CheckReport.headTitle(productName: "", brand: ""), T("bon.head"))
        let now = Date()
        // Lauf 19 (T6, gewollt): auch heute mit Datum vor der Uhrzeit („29.12. · 09:41“).
        // Lauf 27 (AH3, gewollt): nur das Datum, im selben Format wie die Zeile in „Produkte“ – auch heute nie nur eine Uhrzeit.
        XCTAssertEqual(CheckReport.headTime(now, now: now), CheckDate.day(now))
        XCTAssertNotEqual(CheckReport.headTime(now, now: now), now.formatted(date: .omitted, time: .shortened))
        // Querverweis: dieselbe Liste für eine andere Person.
        let other = CrossCheck.make(person: Person(id: Person.meID, name: "Ich", profile: severe), analysis: analysis,
                                    theme: AppRecipe.theme)
        // Lauf 15 (O4, gewollt): „Ich: nicht geeignet (n Treffer)“ statt „Für dich: Nicht für dich · n Treffer“.
        XCTAssertEqual(other.title, T("person.me"))
        XCTAssertEqual(other.headline, T("cross.status.avoid"))
        XCTAssertEqual(other.hitCount, verdict.hits.count)
        XCTAssertEqual(other.color, Palette.hitLine)
    }

    /// Zackenrand als eine Form (8 × 5 pt), oben und/oder unten; Bildschirmfoto „Kein Treffer“ für Mia.
    @MainActor
    func testLauf9DesignZigzagAndNoHitShot() throws {
        let rect = CGRect(x: 0, y: 0, width: 60, height: 100)
        XCTAssertFalse(ReceiptShape().path(in: rect).contains(CGPoint(x: 0.5, y: 0.5)), "Zacken oben")
        XCTAssertTrue(ReceiptShape(top: false, bottom: true).path(in: rect).contains(CGPoint(x: 0.5, y: 0.5)))
        XCTAssertFalse(ReceiptShape().path(in: rect).contains(CGPoint(x: 0.5, y: 99.5)), "Zacken unten")
        XCTAssertTrue(ReceiptShape(top: true, bottom: false).path(in: rect).contains(CGPoint(x: 0.5, y: 99.5)))
        XCTAssertTrue(ReceiptShape().path(in: rect).contains(CGPoint(x: 30, y: 50)))
        XCTAssertEqual(ReceiptPaper.shadowY, 1)
        XCTAssertEqual(ReceiptPaper.shadowRadius, 2)
        XCTAssertEqual(ReceiptPaper.shadowOpacity, 0.06)

        var demoScan = try demo()
        demoScan.isExample = true
        let sample = CheckResultView.noHitSample(from: demoScan)
        XCTAssertNil(sample.isExample)
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        XCTAssertEqual(AllergenCheck.verdict(for: sample, profile: mia).level, .nothingFound)
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        XCTAssertEqual(VerdictTone.of(AllergenCheck.verdict(for: sample, profile: me)), .avoid)
    }

    // MARK: Prüfrunde 27.12., Lauf 10

    private static let lauf10Languages: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func lauf10Table(_ language: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil,
                                                  forLocalization: language))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    /// V1: Bei „Kein Treffer“ kein Erleichterungs-Wort vor dem Garantie-Hinweis. Sachlich „Nichts gefunden.“, bei
    /// schwerer Allergie gar keine Zeile und eine neutrale Figur im Stempel.
    @MainActor
    func testLauf10V1NoReliefBeforeGuarantee() throws {
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let mild = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        let severe = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(mild.level, .nothingFound)
        XCTAssertEqual(severe.level, .nothingFound)
        // Lauf 15 (O4, gewollt): keine Zeile „Nichts gefunden.“ mehr über der Überschrift (wiederholte sie nur).
        XCTAssertNil(VerdictHeader.kicker(for: mild))
        XCTAssertNil(VerdictHeader.kicker(for: severe))
        // Lauf 11 (H1, gewollte Änderung): Stempel ersetzt durch `ReadNote`; dessen Gesicht ist für jede Stärke
        // neutral (vorher froh ohne schwere Allergie) – keine Erleichterung neben „Kein Treffer“.
        XCTAssertEqual(ReadNote.mood, .ok)
        XCTAssertTrue(VerdictHeader.showsReadNote(mild))
        XCTAssertTrue(VerdictHeader.showsReadNote(severe))
        // Andere Urteile ohne Zeile.
        let hit = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Erdnüsse", translation: "")]),
                                        profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertNotEqual(hit.level, .nothingFound)
        XCTAssertNil(VerdictHeader.kicker(for: hit))
        // Lauf 15 (O4, gewollt): Hinweis kurz, „keine Garantie“ in der Überschrift; kein Text sagt mehr „Durchatmen“.
        XCTAssertEqual(CheckReport.promiseLines.first, T("verdict.none.hint"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertNil(table["verdict.none.breathe"], language)
            XCTAssertFalse((table["verdict.none.plain"] ?? "").isEmpty, language)
        }
        XCTAssertFalse(T("verdict.none.plain").lowercased().contains("atm"))
    }

    /// V2: „möglich“ ist gestrichelt wie „Spur“, die Legende sagt das in allen Sprachen.
    @MainActor
    func testLauf10V2LegendNamesPossible() throws {
        XCTAssertEqual(FindingStatus.possible.tone(tracesMatter: false).dash, FindingStatus.traces.tone(tracesMatter: false).dash)
        let marks: [String: String] = ["de": "möglich", "en": "possible", "fr": "possible", "es": "posible",
                                       "it": "possibile", "pt": "possível", "nl": "mogelijk", "pl": "możliwe"]
        // Lauf 24 (AB1, gewollt): „möglich“ ist ein eigener Legenden-Eintrag (`bon.possible`), nicht mehr im
        // Sammeleintrag „Spur oder möglich“ (`bon.legend.dashed` gibt es nicht mehr).
        XCTAssertTrue(ReceiptLegend.rows[0].contains("bon.possible"))
        XCTAssertTrue(ReceiptLegend.rows[0].contains("bon.traces"))
        for (language, mark) in marks {
            let text = try XCTUnwrap(try lauf10Table(language)["bon.possible"])
            XCTAssertTrue(text.contains(mark), "\(language): \(text)")
            XCTAssertNil(try lauf10Table(language)["bon.legend.dashed"], language)
        }
    }

    /// F1-Rest: Legende in zwei sauberen Zeilen (Form, Farbe), je Zeile kurz genug für 311 pt auch in fr/pl.
    @MainActor
    func testLauf10F1LegendTwoCleanRows() throws {
        // Lauf 15 (O7, gewollt): nur noch die Form-Zeile (zwei Zeichen), die Farbpunkte-Zeile ist weg.
        // Lauf 16 (Q5, gewollt): die Farb-Zeile ist zurück, fest für jede Person (rot = meiden, ocker = Vorsicht).
        // Lauf 24 (AB1, gewollt): erste Zeile drei Stufen, zweite Zeile zwei Farben.
        // Lauf 26 (AG1, gewollt): eine Zeile – nur die drei Stufen (Form und Wort tragen die Bedeutung).
        XCTAssertEqual(ReceiptLegend.rows.count, 1)
        XCTAssertEqual(ReceiptLegend.rows.map(\.count), [3])
        XCTAssertEqual(ReceiptLegend.keys, ReceiptLegend.rows.flatMap { $0 })
        XCTAssertEqual(ReceiptLegend.keys.count, 3)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for row in ReceiptLegend.rows {
                let characters = row.map { (table[$0] ?? "").count }.reduce(0, +)
                XCTAssertGreaterThan(characters, 0, language)
                XCTAssertLessThanOrEqual(characters, 30, "\(language): \(row)")
            }
        }
    }

    /// V3: Bei schwerer Allergie steht die Notfall-Kachel allein in einer vollen Zeile über den beiden anderen.
    @MainActor
    func testLauf10V3EmergencyTileOwnRow() {
        let severe: [[ShieldView.StartRow]] = [[.card], [.menu, .dish]]
        let mild: [[ShieldView.StartRow]] = [[.menu, .dish]]
        XCTAssertEqual(ShieldView.tileRows(severity: .severe), severe)
        XCTAssertEqual(ShieldView.tileRows(severity: .allergy), mild)
        XCTAssertEqual(ShieldView.tileRows(severity: .intolerance), mild)
        for severity in [Severity.intolerance, .allergy, .severe] {
            let rows = ShieldView.tileRows(severity: severity)
            XCTAssertEqual(rows.flatMap { $0 }, ShieldView.visibleRows(severity: severity))
            for row in rows { XCTAssertLessThanOrEqual(row.count, ShieldView.maxTilesPerRow) }
        }
    }

    /// V4: „Gesucht“ nennt zuerst jeden Allergen-Namen (auch das zehnte), dann Beispiele; fremde App-Sprache nur Namen.
    @MainActor
    func testLauf10V4SearchedNamesFirst() {
        let many = AllergyProfile(allergens: [.milk, .eggs, .peanuts, .nuts, .sesame, .soy, .gluten, .fish, .celery],
                                  custom: ["Kiwi"], severity: .allergy)
        let names = CheckReport.searchedNames(profile: many)
        XCTAssertEqual(names.count, 10)
        let text = CheckReport.searchedText(profile: many, german: true)
        for name in names { XCTAssertTrue(text.contains(name), name) }
        // Lauf 17 (R2, gewollt): gekürzt wird sichtbar mit „… und N weitere“ (vorher nur „…“).
        let hiddenMany = CheckReport.searchedGroups(profile: many, german: true).reduce(0) { $0 + $1.hidden }
        XCTAssertTrue(text.hasSuffix(T("bon.searched.more", hiddenMany)), text)
        let words = CheckReport.searchedWords(profile: many, german: true)
        XCTAssertEqual(words.prefix(names.count).map { $0.lowercased() }, names.map { $0.lowercased() })
        XCTAssertGreaterThan(words.count, names.count)
        // Fremde App-Sprache: nur die Namen.
        let foreign = CheckReport.searchedWords(profile: many, german: false)
        XCTAssertEqual(foreign.map { $0.lowercased() }, names.map { $0.lowercased() })
        XCTAssertFalse(CheckReport.searchedText(profile: many, german: false).hasSuffix("…"))
        // Beispiele reihum: das erste Beispiel von Eiern steht vor dem dritten von Milch.
        let mia = AllergyProfile(allergens: [.milk, .eggs], severity: .allergy)
        let miaWords = CheckReport.searchedWords(profile: mia, german: true)
        XCTAssertEqual(Array(miaWords.prefix(2)), [Allergen.milk.shortTitle, Allergen.eggs.shortTitle])
        XCTAssertTrue(miaWords.contains("Butter"))
    }

    /// V5: Treffer-Chips brechen um statt das Ergebnis abzuschneiden.
    @MainActor
    func testLauf10V5ChipWraps() {
        XCTAssertNil(HitChip.lineLimit)
        XCTAssertEqual(HitChip.height, 32)
        XCTAssertLessThanOrEqual(HitChip.verticalPadding * 2 + 17, HitChip.height)
    }

    /// V6: Querverweis bei „Kein Treffer“ zeigt auch „unklar“ ohne Treffer, nicht aber „Kein Treffer“.
    @MainActor
    func testLauf10V6CrossCheckShowsUnclear() {
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let empty = CrossCheck.make(person: Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [])),
                                    analysis: clean, theme: AppRecipe.theme)
        XCTAssertEqual(empty.level, .unclear)
        XCTAssertEqual(empty.hitCount, 0)
        XCTAssertTrue(empty.shownOnNoHit)
        XCTAssertEqual(empty.mood, .ok)
        XCTAssertEqual(empty.countSuffix, "")
        let none = CrossCheck.make(person: Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.fish])),
                                   analysis: clean, theme: AppRecipe.theme)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertFalse(none.shownOnNoHit)
        let hit = CrossCheck.make(person: Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.peanuts])),
                                  analysis: label("de", [Ingredient(text: "Erdnüsse", translation: "")]), theme: AppRecipe.theme)
        XCTAssertTrue(hit.shownOnNoHit)
        XCTAssertEqual(hit.mood, .sorry)
        XCTAssertTrue(hit.countSuffix.contains(HitSummary.countLine(hit.hitCount)))
        let others: [CrossCheck] = [empty, none, hit]
        XCTAssertEqual(CrossCheck.flagged(others, below: .nothingFound).map(\.id), ["leo", Person.meID])
        XCTAssertTrue(CrossCheck.flagged(others, below: .contains).isEmpty)
    }

    /// V7: Beim übersetzten Spuren-Satz sucht „Stelle im Foto“ das Originalwort, nicht das übersetzte.
    func testLauf10V7SpotUsesOriginalTraceWord() {
        var analysis = label("it", [Ingredient(text: "zucchero", translation: "Zucker", matchEN: "sugar")],
                             traces: "Può contenere tracce di arachidi.")
        analysis.tracesStatement = "Kann Spuren von Erdnüssen enthalten."
        let profile = AllergyProfile(allergens: [.peanuts])
        let translated = LabelMarking.make(analysis, profile: profile, translated: true)
        let marked = translated.traces.filter { $0.status != nil }
        XCTAssertFalse(marked.isEmpty)
        XCTAssertEqual(marked.first?.text, "Erdnüssen")
        XCTAssertEqual(marked.first?.term, "arachidi")
        // Original gezeigt: das Wort selbst.
        let original = LabelMarking.make(analysis, profile: profile, translated: false)
        XCTAssertEqual(original.traces.first { $0.status != nil }?.term, "arachidi")
    }

    /// Notfall: „Notfall in der EU: 112“ auf der Allergiekarte für alle Stärken, in allen Kartensprachen.
    @MainActor
    func testLauf10EmergencyLineOnCardForAll() throws {
        let marks: [String: String] = ["de": "EU", "en": "EU", "fr": "UE", "es": "UE", "it": "UE", "pt": "UE", "nl": "EU",
                                       "pl": "UE", "tr": "AB", "el": "ΕΕ"]
        XCTAssertEqual(Set(CardLanguage.all.map(\.code)), Set(marks.keys))
        for language in CardLanguage.all {
            let line = language.emergency
            XCTAssertEqual(CardLanguage.emergencyLines[language.code], line, language.code)
            XCTAssertTrue(line.contains("112"), language.code)
            XCTAssertTrue(line.contains(marks[language.code] ?? "?"), "\(language.code): \(line)")
            for severity in [Severity.intolerance, .allergy, .severe] {
                let content = CardContent(profile: AllergyProfile(allergens: [.peanuts], severity: severity), language: language)
                XCTAssertEqual(content.emergency, line)
            }
        }
        // Kartensprache Deutsch = derselbe Satz wie in der App auf Deutsch.
        XCTAssertEqual(try lauf10Table("de")["home.emergency.short"], CardLanguage.german.emergency)
        let share = AllergyCardScreen.shareText(profile: AllergyProfile(allergens: [.milk], severity: .allergy),
                                                language: .french, name: nil)
        XCTAssertTrue(share.contains(CardLanguage.french.emergency))
    }

    /// Aufräumen: ungenutzte Texte entfernt.
    func testLauf10CleanupUnusedTexts() throws {
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["home.emergency.body", "home.emergency.title", "home.last.title", "verdict.none.breathe"] {
                XCTAssertNil(table[key], "\(language): \(key)")
            }
            XCTAssertNotNil(table["home.emergency.short"], language)
        }
    }

    // MARK: Prüfrunde 27.12., Lauf 11 (Design)

    /// H1: Statt des runden Stempels ein eckiger Vermerk „Gelesen für Mia · 27.12. · 08:51“ (Schiefer, neutrales
    /// Gesicht); bei „Kein Treffer“ steht der Garantie-Hinweis vor den Suchwörtern.
    @MainActor
    func testLauf11DesignReadNoteAndGuaranteeFirst() throws {
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let none = AllergenCheck.verdict(for: clean, profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertTrue(VerdictHeader.showsReadNote(none))
        // Lauf 12 (L3, gewollt): „Kein Treffer“ trägt jetzt eine Lupe (vorher kein Zeichen); nie ein Häkchen.
        XCTAssertEqual(VerdictHeader.symbol(for: none), VerdictHeader.noHitSymbol)
        XCTAssertFalse((VerdictHeader.symbol(for: none) ?? "").contains("checkmark"))
        let parts: [CheckReport.NoHitPart] = [.guarantee, .searched]
        XCTAssertEqual(CheckReport.noHitParts, parts)
        let hit = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Erdnüsse", translation: "")]), profile: mia)
        XCTAssertNotEqual(hit.level, .nothingFound)
        XCTAssertFalse(VerdictHeader.showsReadNote(hit))
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let text = ReadNote.text(personName: "Mia", date: date)
        XCTAssertTrue(text.hasPrefix(T("readnote.for", "Mia")), text)
        XCTAssertTrue(text.contains(date.formatted(date: .omitted, time: .shortened)), text)
        XCTAssertTrue(ReadNote.text(personName: nil, date: date).hasPrefix(T("readnote.me")))
        XCTAssertEqual(ReadNote.mood, .ok)
        XCTAssertEqual(ReadNote.rotation, 0)
        for dark in [false, true] {
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.blueGrey, dark: dark), rgb(PaletteValues.tintClear, dark: dark)), 4.5)
        }
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertNil(table["stamp.for"], language)
            XCTAssertNil(table["stamp.me"], language)
            XCTAssertFalse((table["readnote.for"] ?? "").isEmpty, language)
            XCTAssertFalse((table["readnote.me"] ?? "").isEmpty, language)
        }
    }

    /// H2: Urteil zuerst, die Änderung darunter als Bernstein-Warnung ohne Pfeil nach unten; Datum der früheren
    /// Prüfung, kein „deiner“; verglichen wird nur dasselbe Produkt.
    @MainActor
    func testLauf11DesignChangeAfterVerdictAmber() throws {
        let noon = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date()) ?? Date()
        let change = RecipeChange(key: "peanuts", title: "Erdnüsse", before: .traces, after: nil)
        let withChanges: [CheckReport.LeadSection] = [.receipt, .changes]
        let only: [CheckReport.LeadSection] = [.receipt]
        let same: [CheckReport.LeadSection] = [.receipt, .same]
        XCTAssertEqual(CheckReport.leadSections(changes: [change], previousDate: noon.addingTimeInterval(-5 * 86_400), now: noon), withChanges)
        XCTAssertEqual(CheckReport.leadSections(changes: nil, previousDate: nil, now: noon), only)
        XCTAssertEqual(CheckReport.leadSections(changes: [], previousDate: noon.addingTimeInterval(-60), now: noon), only)
        XCTAssertEqual(CheckReport.leadSections(changes: [], previousDate: noon.addingTimeInterval(-3 * 86_400), now: noon), same)
        XCTAssertEqual(CheckReport.changeSymbol, "exclamationmark.triangle.fill")
        let line = CheckReport.changeLine(change)
        XCTAssertTrue(line.contains("→"), line)
        XCTAssertFalse(line.contains("↓") || line.contains("↑"), line)
        let earlier = noon.addingTimeInterval(-8 * 86_400)
        XCTAssertEqual(CheckReport.previousDateText(earlier, now: noon), earlier.formatted(date: .abbreviated, time: .omitted))
        let sameDay = noon.addingTimeInterval(-3_600)
        XCTAssertEqual(CheckReport.previousDateText(sameDay, now: noon), sameDay.formatted(date: .abbreviated, time: .shortened))
        let german = try lauf10Table("de")
        XCTAssertEqual(german["report.changed.title"], "Rezeptur geändert – Etikett selbst prüfen")
        XCTAssertFalse((german["report.same"] ?? "").contains("deiner"))
        XCTAssertFalse((try lauf10Table("en")["report.same"] ?? "").contains("your"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertNil(table["report.changed"], language)
            XCTAssertFalse((table["report.changed.title"] ?? "").isEmpty, language)
            XCTAssertTrue((table["report.changed.since"] ?? "").contains("%@"), language)
        }
        // Bernstein lesbar auf der Bernstein-Tönung, Tinte ebenso.
        for dark in [false, true] {
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.amberInk, dark: dark), rgb(PaletteValues.tintCaution, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.ink, dark: dark), rgb(PaletteValues.tintCaution, dark: dark)), 7)
        }
        // Nur dieselbe Ware wird verglichen (das Bildschirmfoto „Kein Treffer“ verglich die Kekse mit dem Müsli).
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.product = ProductInfo(name: "Knusper-Müsli Beere", brand: "Hofgold")
        let old = Check(analysis: analysis, photo: nil)
        container.mainContext.insert(old)
        XCTAssertTrue(CheckResultView.isSameProduct(old, as: analysis))
        XCTAssertFalse(CheckResultView.isSameProduct(old, as: CheckResultView.noHitSample(from: analysis)))
        XCTAssertFalse(CheckResultView.isSameProduct(nil, as: analysis))
    }

    /// H3: „Gesucht und nicht gefunden: Milch, Eier, Erdnüsse“ – Aufzählung nach dem Doppelpunkt, ohne Beugung.
    @MainActor
    func testLauf11DesignSearchedListWithoutInflection() throws {
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let none = AllergenCheck.verdict(for: clean, profile: mia)
        let reason = try XCTUnwrap(CheckReport.reason(none, profile: mia, personName: "Mia", theme: AppRecipe.theme))
        let names = CheckReport.searchedNames(profile: mia).joined(separator: ", ")
        XCTAssertEqual(reason, T("verdict.none.searched", names))
        XCTAssertTrue(reason.hasSuffix(names), reason)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertNil(table["verdict.none.reason"], language)
            let text = try XCTUnwrap(table["verdict.none.searched"], language)
            XCTAssertTrue(text.hasSuffix("%@"), "\(language): \(text)")
        }
        XCTAssertFalse((try lauf10Table("de")["bon.searched"] ?? "").hasPrefix("Gesucht"))
    }

    /// H4: In „Produkte“ ist „enthalten“ lauter als Spur/möglich (fett, mit „enthalten:“), Farbe wie im Bericht
    /// (Spur bei schwerer Allergie rot, sonst Bernstein; kein Treffer Schiefer); Abzeichen ≥ 24 pt.
    @MainActor
    func testLauf11DesignShelfStrengthAndBadge() throws {
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let analysis = try demo()
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        XCTAssertFalse(verdict.contains.isEmpty)
        XCTAssertEqual(CheckRow.lineWeight(verdict), .bold)
        let line = CheckRow.line(verdict, theme: AppRecipe.theme)
        XCTAssertEqual(line.color, Palette.redInk)
        // Lauf 19 (T1, gewollt): Die Zeile nennt nach „enthalten: …“ auch die Spuren (wie der Bericht).
        XCTAssertTrue(line.text.hasPrefix(T("shelf.row.contains", CheckRow.names(verdict.contains))), line.text)
        XCTAssertEqual(line.text, HitList.text(verdict))
        let traceOnly = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Erdnüssen enthalten.")
        let mild = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        XCTAssertEqual(CheckRow.lineWeight(mild), .medium)
        XCTAssertEqual(CheckRow.line(mild, theme: AppRecipe.theme).color, Palette.amberInk)
        let hard = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(CheckRow.lineWeight(hard), .medium)
        XCTAssertEqual(CheckRow.line(hard, theme: AppRecipe.theme).color, Palette.redInk, "Spur bei schwerer Allergie nie ruhiger")
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(CheckRow.lineWeight(none), .regular)
        XCTAssertEqual(CheckRow.line(none, theme: AppRecipe.theme).color, Palette.blueGrey)
        // Lauf 12 (L14, gewollt): Abzeichen wieder kleiner (20 pt, Zeichen 12 pt) mit hellem Ring (vorher ≥ 24/18).
        // Lauf 15 (O3, gewollt): Urteil als 20-pt-Zeichen auf 28-pt-Kreis (12 pt war ≈ 12 px, kaum lesbar).
        XCTAssertEqual(CheckRow.badgeSize, 28)
        XCTAssertEqual(CheckRow.badgeSymbolSize, 20)
        XCTAssertLessThan(CheckRow.badgeSymbolSize, CheckRow.badgeSize)
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertTrue((try lauf10Table(language)["shelf.row.contains"] ?? "").contains("%@"), language)
        }
    }

    /// H5: Start nur mit Personenwahl, Kamera und einem Nebenelement; „erneut prüfen“ und „Zuletzt“ in „Produkte“.
    @MainActor
    func testLauf11DesignStartCalm() {
        // Lauf 15 (O10, gewollt): „Zuletzt geprüft“ (zwei Produkte) wieder unter den Kacheln – vorher 95 px leer.
        let parts: [ShieldView.StartPart] = [.people, .camera, .secondary, .recent]
        XCTAssertEqual(ShieldView.startParts, parts)
        XCTAssertEqual(ShieldView.startParts.filter { $0 == .secondary }.count, 1)
        XCTAssertFalse(ShieldView.showsRecheckOnStart)
        XCTAssertTrue(ShieldView.showsLastOnStart)
        // Lauf 21 (W8, gewollt): ein Produkt – das zweite stand halb unter der Menüleiste.
        XCTAssertEqual(ShieldView.recentCount, 1)
        XCTAssertEqual(ShelfView.recheckTitle(count: 1), T("home.recheck.title.one"))
        XCTAssertEqual(ShelfView.recheckTitle(count: 3), T("home.recheck.title", 3))
    }

    /// H8: Legendenfelder sind exakt die Markierungen im Text (enthalten rosa Fläche + rote Linie, Spur gestrichelt
    /// in der Farbe der Person).
    @MainActor
    func testLauf11DesignLegendMatchesMarks() {
        for severe in [false, true] {
            let tones = ReceiptLegend.sampleTones(tracesMatter: severe)
            // Lauf 24 (AB1, gewollt): drei Muster (enthalten, Spur, möglich).
            XCTAssertEqual(tones.count, 3)
            XCTAssertEqual(tones[2], FindingStatus.possible.tone(tracesMatter: severe))
            XCTAssertEqual(tones[0], FindingStatus.contains.tone(tracesMatter: severe))
            XCTAssertEqual(tones[0].fill, Palette.hitFill)
            XCTAssertEqual(tones[0].underline, Optional(Palette.hitLine))
            XCTAssertNil(tones[0].dash)
            XCTAssertEqual(tones[1], FindingStatus.traces.tone(tracesMatter: severe))
            XCTAssertEqual(tones[1].underline, Optional(severe ? Palette.hitLine : Palette.traceLine))
            XCTAssertNotNil(tones[1].dash)
        }
    }

    /// H9 (App-Teil) und H12: Gesichter im Profil; Stärke-Symbole mit 1, 2, 3 Zeichen statt drei ähnlicher Tachos.
    @MainActor
    func testLauf11DesignProfileFacesAndSeverityMarks() {
        XCTAssertTrue(ProfileScreen.usesFaces)
        XCTAssertGreaterThanOrEqual(ProfileScreen.faceSize, 28)
        for name in FaceArt.names { XCTAssertNotNil(UIImage(named: name), name) }
        let marks: [Int] = Severity.allCases.map(\.levelMarks)
        XCTAssertEqual(marks, [1, 2, 3])
        for severity in Severity.allCases {
            XCTAssertFalse(severity.levelSymbol.contains("gauge"), severity.levelSymbol)
            XCTAssertNotNil(UIImage(systemName: severity.levelSymbol), severity.levelSymbol)
        }
        XCTAssertEqual(Set(Severity.allCases.map(\.levelSymbol)).count, 3)
    }

    /// H14/H15: Karte auf Papier wie die Vorschau, ohne Ordnungszahlen, Hinweis fest über der Sprachleiste, deutliche
    /// Ausblendung, „Teilen“ neben „Vorzeigen“, kurze Namen wie auf der Karte.
    @MainActor
    func testLauf11DesignCardPaperNoNumbersNames() {
        XCTAssertFalse(AllergyCardScreen.showsNumbers)
        XCTAssertTrue(AllergyCardScreen.shareBesideShow)
        XCTAssertEqual(FullCardView.paper, Color(hex: 0xFFFCF6))
        XCTAssertNotEqual(FullCardView.paper, Color.white)
        XCTAssertTrue(FullCardView.disclaimerPinned)
        XCTAssertGreaterThanOrEqual(CardLanguagePicker.fadeWidth, 40)
        let nuts = Hit(key: "nuts", title: Allergen.nuts.title, status: .contains, reason: "", allergen: .nuts, fromText: true)
        XCTAssertEqual(CheckRow.shortName(nuts), Allergen.nuts.shortTitle)
        XCTAssertTrue(ShieldView.chips(for: Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts])))
            .contains(CheckRow.shortName(nuts)))
        let kiwi = Hit(key: "custom:kiwi", title: "Kiwi", status: .contains, reason: "", allergen: nil, fromText: true)
        XCTAssertEqual(CheckRow.shortName(kiwi), "Kiwi")
    }

    // MARK: Prüfrunde 27.12., Lauf 12 (Funktionen und Aussehen)

    /// Lauf 12: eigene Ablage für Tests der Mitteilungs-Weiche (nicht die echten Einstellungen).
    private func lauf12Defaults() throws -> UserDefaults {
        let name = "spurenfrei.tests.lauf12"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// Y1: Antippen der Erinnerung merkt „Produkte öffnen“ genau einmal; fremde Mitteilungen ändern nichts. Die volle
    /// Liste hat einen Weg zur Kamera, das Hinweisfeld einen Knopf „Jetzt neu fotografieren“.
    @MainActor
    func testLauf12Y1ReminderTapOpensShelf() throws {
        let defaults = try lauf12Defaults()
        XCTAssertEqual(ReminderTapRouter.targetTab, "shelf")
        XCTAssertTrue(ReminderTapRouter.isReminder(RecheckReminder.idPrefix + "overdue"))
        XCTAssertFalse(ReminderTapRouter.isReminder("other.app.message"))
        XCTAssertFalse(ReminderTapRouter.consumePending(defaults: defaults))
        ReminderTapRouter.handleTap(identifier: "other.app.message", defaults: defaults)
        XCTAssertFalse(ReminderTapRouter.consumePending(defaults: defaults))
        ReminderTapRouter.handleTap(identifier: RecheckReminder.idPrefix + "hofgold knusper musli", defaults: defaults)
        XCTAssertTrue(ReminderTapRouter.consumePending(defaults: defaults))
        XCTAssertFalse(ReminderTapRouter.consumePending(defaults: defaults), "nur einmal")
        // Jede geplante Erinnerung wird von der Weiche erkannt.
        let check = Check(analysis: try demo(), photo: nil)
        check.date = Date.now.addingTimeInterval(-100 * 86_400)
        for plan in RecheckReminder.plans(for: [check]) { XCTAssertTrue(ReminderTapRouter.isReminder(plan.id), plan.id) }
        XCTAssertEqual(ShelfView.toolOrder.first, .scan)
        XCTAssertNotNil(UIImage(systemName: ShelfView.scanSymbol))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["shelf.scan", "shelf.recheck.scan"] { XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)") }
        }
    }

    /// Y8: Eine gespeicherte Prüfung nennt im Vermerk die damals gewählte Person, nicht die jetzt gewählte.
    @MainActor
    func testLauf12Y8ReadNoteNamesStoredPerson() throws {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts]))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        let check = Check(analysis: try demo(), photo: nil)
        // Lauf 13 (Daten): readForID/readForName sind optional (Standard nil), gelesen mit `?? ""`.
        XCTAssertEqual(check.readForID ?? "", "")
        check.noteReadFor(mia)
        XCTAssertEqual(check.readForID ?? "", "mia")
        XCTAssertEqual(check.readForName ?? "", "Mia")
        // Jetzt ist „Ich“ gewählt: der Vermerk sagt weiter „Mia“ und ergänzt „jetzt für dich bewertet“.
        let stored = ReadFor.make(storedID: check.readForID ?? "", storedName: check.readForName ?? "", active: me, people: [me, mia])
        XCTAssertEqual(stored.label, T("readnote.for", "Mia"))
        XCTAssertFalse(stored.isMe)
        XCTAssertEqual(stored.nowFor, T("person.you"))
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let text = ReadNote.text(readFor: stored, date: date)
        XCTAssertTrue(text.hasPrefix(T("readnote.for", "Mia")))
        XCTAssertTrue(text.contains(T("readnote.now", T("person.you"))))
        // Dieselbe Person: kein Zusatz.
        let same = ReadFor.make(storedID: "mia", storedName: "Mia", active: mia, people: [me, mia])
        XCTAssertNil(same.nowFor)
        XCTAssertFalse(ReadNote.text(readFor: same, date: date).contains(T("readnote.now", "Mia")))
        // Person inzwischen gelöscht: gespeicherter Name.
        XCTAssertEqual(ReadFor.make(storedID: "mia", storedName: "Mia", active: me, people: [me]).label, T("readnote.for", "Mia"))
        // Ich gespeichert, Mia gewählt.
        check.noteReadFor(me)
        XCTAssertEqual(check.readForName ?? "", "")
        let mine = ReadFor.make(storedID: check.readForID ?? "", storedName: check.readForName ?? "", active: mia, people: [me, mia])
        XCTAssertEqual(mine.label, T("readnote.me"))
        XCTAssertTrue(mine.isMe)
        XCTAssertEqual(mine.nowFor, "Mia")
        // Ältere Prüfung ohne gemerkte Person: kein Name (vorher die jetzt gewählte Person).
        let legacy = ReadFor.make(storedID: "", storedName: "", active: mia, people: [me, mia])
        XCTAssertEqual(legacy.label, T("readnote.plain"))
        XCTAssertFalse(legacy.label.contains("Mia"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["readnote.now"] ?? "").contains("%@"), language)
            XCTAssertFalse((table["readnote.plain"] ?? "").isEmpty, language)
        }
    }

    /// Y5: Ohne Marke zählt dieselbe Zeile (und der Vergleich) nur bei gleichem Namen UND ≥ 80 % gleichen Zutaten;
    /// die neutrale „gleich“-Karte nur mit Marke.
    @MainActor
    func testLauf12Y5UnbrandedNeedsEightyPercent() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            var analysis = label("de", ingredients.map { Ingredient(text: $0, translation: "") })
            analysis.product = ProductInfo(name: "Müsli", brand: "")
            let check = Check(analysis: analysis, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let base = ["Haferflocken", "Zucker", "Rosinen", "Sonnenblumenöl", "Salz"]
        let new = check(base, daysAgo: 0)
        let otherMaker = check(["Haferflocken", "Zucker", "Rosinen", "Sonnenblumenöl", "Haselnüsse"], daysAgo: 10)
        XCTAssertFalse(new.hasBrand)
        // 4 von 6 gleich (67 %): mit Marke dieselbe Sorte, ohne Marke nicht.
        XCTAssertTrue(ShelfGroup.sameRecipe(ShelfGroup.ingredientKeys(new), ShelfGroup.ingredientKeys(otherMaker), branded: true))
        XCTAssertFalse(ShelfGroup.sameRecipe(ShelfGroup.ingredientKeys(new), ShelfGroup.ingredientKeys(otherMaker), branded: false))
        XCTAssertEqual(ShelfGroup.make([new, otherMaker]).count, 2)
        XCTAssertNil(ShelfInsights.previous(of: new, in: [new, otherMaker]))
        // Gleiche Liste: dieselbe Zeile, Vergleich wie bisher.
        let again = check(base, daysAgo: 20)
        XCTAssertEqual(ShelfGroup.make([new, again]).count, 1)
        XCTAssertTrue(ShelfInsights.previous(of: new, in: [new, again]) === again)
        // Ohne gelesene Zutaten zählt der Name allein nicht mehr.
        XCTAssertFalse(ShelfGroup.sameRecipe([], ["a"], branded: false))
        XCTAssertTrue(ShelfGroup.sameRecipe([], ["a"], branded: true))
        XCTAssertEqual(ShelfGroup.unbrandedShare, 0.8)
        // „Gleich wie am …“ nur mit Marke; eine Änderung wird immer gezeigt.
        let noon = Date(timeIntervalSince1970: 1_800_000_000)
        let earlier = noon.addingTimeInterval(-3 * 86_400)
        let only: [CheckReport.LeadSection] = [.receipt]
        let same: [CheckReport.LeadSection] = [.receipt, .same]
        let changed: [CheckReport.LeadSection] = [.receipt, .changes]
        XCTAssertEqual(CheckReport.leadSections(changes: [], previousDate: earlier, hasBrand: false, now: noon), only)
        XCTAssertEqual(CheckReport.leadSections(changes: [], previousDate: earlier, hasBrand: true, now: noon), same)
        let change = RecipeChange(key: "nuts", title: "Nüsse", before: nil, after: .contains)
        XCTAssertEqual(CheckReport.leadSections(changes: [change], previousDate: earlier, hasBrand: false, now: noon), changed)
    }

    /// Y6: Gleiche Marke und gleicher Name mit mehr als der Hälfte neuer Zutaten: trotzdem Vergleich („Rezeptur
    /// geändert“), und die alte Zeile wird nicht mehr erinnert.
    @MainActor
    func testLauf12Y6SameBrandAlwaysCountsAsChange() throws {
        let base = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ ingredients: [String], daysAgo: Int) -> Check {
            var copy = base
            copy.product = ProductInfo(name: "Knusper-Müsli", brand: "Hofgold")
            copy.ingredients = ingredients.map { Ingredient(text: $0, translation: "") }
            copy.findings = []
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let old = check(["Haferflocken", "Zucker", "Haselnüsse", "Erdbeeren", "Himbeeren", "Honig"], daysAgo: 120)
        let new = check(["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Honig"], daysAgo: 0)
        let all = [old, new]
        XCTAssertEqual(ShelfGroup.make(all).count, 2, "Zeilen der Liste bleiben getrennt")
        XCTAssertTrue(ShelfInsights.previous(of: new, in: all) === old)
        let changes = ShelfInsights.changes(from: try XCTUnwrap(old.analysis), to: try XCTUnwrap(new.analysis))
        XCTAssertTrue(changes.contains { $0.key == Allergen.nuts.rawValue }, "Nüsse fehlen jetzt: Änderung, keine neue Sorte")
        // Lauf 13 (Z7, gewollt): Beide Zeilen erinnern (Lauf 12 erinnerte nur die neueste); die alte Zeile zeigt
        // stattdessen „Ältere Rezeptur – am … neu geprüft“ (Z1, `recheckedLater`).
        let reminded = ShelfInsights.latestPerVariant(all)
        XCTAssertEqual(reminded.count, 2)
        XCTAssertTrue(reminded.contains { $0.check === new })
        // Lauf 14 (AB1, gewollt geändert): Die alte Zeile (120 Tage) ist nicht mehr fällig, ihre Frist zählt ab der
        // neuen Prüfung derselben Ware (heute). Sie erinnert weiter, aber erst 90 Tage nach der neuen Prüfung.
        XCTAssertFalse(ShelfInsights.dueForRecheck(all).contains { $0 === old }, "Frist ab der neuesten Prüfung")
        let oldKey = RecheckReminder.announceKey(for: old)
        let oldPlan = try XCTUnwrap(RecheckReminder.plans(for: all).first { $0.keys.contains(oldKey) })
        XCTAssertGreaterThanOrEqual(oldPlan.date, new.date.addingTimeInterval(89 * 86_400))
        XCTAssertEqual(ShelfInsights.recheckedLater(old, in: all), new.date)
        // Andere Marke, gleicher Name: kein Vergleich.
        var foreign = base
        foreign.product = ProductInfo(name: "Knusper-Müsli", brand: "Kornkraft")
        let other = Check(analysis: foreign, photo: nil)
        container.mainContext.insert(other)
        other.date = Date.now.addingTimeInterval(-5 * 86_400)
        XCTAssertTrue(ShelfInsights.previous(of: new, in: all + [other]) === old)
    }

    /// Y2: Eine geänderte Rezeptur wird schon im oberen Bon-Teil angekündigt.
    @MainActor
    func testLauf12Y2ChangeNoticeInTopPart() throws {
        XCTAssertFalse(CheckReport.showsChangeNotice(nil))
        XCTAssertFalse(CheckReport.showsChangeNotice([]))
        XCTAssertTrue(CheckReport.showsChangeNotice([RecipeChange(key: "milk", title: "Milch", before: .traces, after: nil)]))
        XCTAssertEqual(CheckReport.noHitTopOrder.firstIndex(of: .changeNotice).map { $0 < (CheckReport.noHitTopOrder.firstIndex(of: .reason) ?? 0) }, true)
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["bon.changed.below"] ?? "").isEmpty, language)
        }
    }

    /// Y3: Listenkopf ohne Beugung: „Zutatenliste · Gesucht: Milch, Eier, Erdnüsse“.
    @MainActor
    func testLauf12Y3ListTitleUninflected() throws {
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let clean = label("de", [Ingredient(text: "Haferflocken", translation: ""), Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        let names = CheckReport.searchedNames(profile: mia)
        // Lauf 17 (R5, gewollt): Listenkopf immer nur „Zutatenliste“ – „Gesucht: …“ steht schon in der Begründung.
        XCTAssertFalse(names.isEmpty)
        XCTAssertEqual(CheckReport.listTitle(verdict: none, profile: mia), T("bon.list.head"))
        let hit = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Milch", translation: "")]), profile: mia)
        XCTAssertEqual(CheckReport.listTitle(verdict: hit, profile: mia), T("bon.list.head"))
        for language in SpurenfreiTests.lauf10Languages {
            let text = try lauf10Table(language)["bon.list.searched"] ?? ""
            XCTAssertTrue(text.contains(": %@"), "\(language): Aufzählung nach dem Doppelpunkt")
        }
        XCTAssertFalse((try lauf10Table("de")["bon.list.searched"] ?? "").contains("durchsucht"))
    }

    /// Y4: Mehrteiliges Allergen im Original („frutta a guscio“): „Stelle im Foto“ sucht die Wortgruppe, auch über
    /// einen Zeilenumbruch.
    @MainActor
    func testLauf12Y4PhraseTermsAndPhotoLines() {
        let nuts = AllergyProfile(allergens: [.nuts], severity: .allergy)
        var pesto = label("it", [Ingredient(text: "Basilico", translation: "Basilikum")],
                          traces: "Può contenere tracce di frutta a guscio.", tracesEN: "May contain traces of tree nuts.")
        pesto.tracesStatement = "Kann Spuren von Schalenfrüchten enthalten."
        let translated = LabelMarking.make(pesto, profile: nuts, translated: true).traces.filter { $0.status != nil }
        XCTAssertFalse(translated.isEmpty)
        XCTAssertTrue(translated.allSatisfy { $0.term == "frutta a guscio" }, translated.map(\.term).description)
        let original = LabelMarking.make(pesto, profile: nuts, translated: false).traces.filter { $0.status != nil }
        XCTAssertFalse(original.isEmpty)
        XCTAssertTrue(original.allSatisfy { $0.term == "frutta a guscio" }, original.map(\.term).description)
        let ingredient = label("it", [Ingredient(text: "frutta a guscio", translation: "")])
        let words = LabelMarking.make(ingredient, profile: nuts, translated: false).ingredients.filter { $0.status != nil }
        XCTAssertEqual(words.count, 3)
        XCTAssertTrue(words.allSatisfy { $0.term == "frutta a guscio" })
        // Einzelwort bleibt Einzelwort.
        let german = label("de", [Ingredient(text: "Haselnüsse (8 %)", translation: "")])
        XCTAssertEqual(LabelMarking.make(german, profile: nuts, translated: false).ingredients.first { $0.status != nil }?.term, "Haselnüsse")
        // Zeilen im Foto.
        XCTAssertEqual(PhotoSpot.match("frutta a guscio", in: ["Ingredienti: basilico", "Può contenere tracce di frutta a",
                                                               "guscio. Conservare in frigo"]), 1...2)
        XCTAssertEqual(PhotoSpot.match("Haselnüsse", in: ["Zutaten:", "Haselnusse (8 %), Frucht"]), 1...1)
        // Gruppe nicht im Foto: zuletzt das längste Wort allein („cáscara“).
        XCTAssertEqual(PhotoSpot.match("frutos de cáscara", in: ["Puede contener", "cáscara de frutos"]), 1...1)
        XCTAssertNil(PhotoSpot.match("frutta a guscio", in: ["Zucchero", "Sale"]))
        XCTAssertNil(PhotoSpot.match("", in: ["Zucchero"]))
    }

    /// Y7: Zahl im Hinweisfeld passend zur Ansicht oder „insgesamt“.
    @MainActor
    func testLauf12Y7BannerCountFollowsView() throws {
        XCTAssertNil(ShelfView.bannerCount(due: 0, dueShown: 0, filtered: false))
        let plain = try XCTUnwrap(ShelfView.bannerCount(due: 3, dueShown: 1, filtered: false))
        XCTAssertEqual(plain.count, 3)
        XCTAssertFalse(plain.overall)
        let inView = try XCTUnwrap(ShelfView.bannerCount(due: 3, dueShown: 1, filtered: true))
        XCTAssertEqual(inView.count, 1)
        XCTAssertFalse(inView.overall)
        let elsewhere = try XCTUnwrap(ShelfView.bannerCount(due: 3, dueShown: 0, filtered: true))
        XCTAssertEqual(elsewhere.count, 3)
        XCTAssertTrue(elsewhere.overall)
        XCTAssertEqual(ShelfView.recheckTitle(count: 3, overall: true), T("shelf.recheck.total", 3))
        XCTAssertEqual(ShelfView.recheckTitle(count: 1, overall: true), T("shelf.recheck.total.one"))
        XCTAssertEqual(ShelfView.recheckTitle(count: 2, overall: false), ShelfView.recheckTitle(count: 2))
    }

    /// Randfälle (mit Python-Nachbau py24 über alle Proben geprüft: 0 verloren, 0 schwächer).
    func testLauf12EdgeCases() {
        XCTAssertEqual(Detector.find(.gluten, in: "Ramen")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Instant-Ramen")?.sure, true)
        XCTAssertNil(Detector.find(.gluten, in: "Reis-Ramen"))
        XCTAssertNil(Detector.find(.gluten, in: "glutenfreie Ramen"))
        XCTAssertNil(Detector.find(.gluten, in: "Rahmen"))
        XCTAssertEqual(Detector.find(.celery, in: "Gemüsebrühe")?.sure, false)
        XCTAssertEqual(Detector.find(.celery, in: "Gemüsefond")?.sure, false)
        XCTAssertEqual(Detector.find(.celery, in: "Gemüsebrühe (Salz, Sellerie)")?.sure, true)
        // Lauf 13 (Z5, gewollt): Hühnerbrühe enthält meist Sellerie: "möglich" (Lauf 12: nil).
        XCTAssertEqual(Detector.find(.celery, in: "Hühnerbrühe")?.sure, false)
        XCTAssertEqual(Detector.find(.mustard, in: "Dijon")?.sure, true)
        XCTAssertEqual(Detector.find(.mustard, in: "Dijon-Senf")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Pesto")?.sure, false)
        XCTAssertEqual(Detector.find(.nuts, in: "Pesto alla Genovese")?.sure, false)
        XCTAssertEqual(Detector.find(.nuts, in: "Cashewkerne")?.sure, true)
        XCTAssertNil(Detector.find(.nuts, in: "Pinienkerne"))
    }

    /// Aufräumen L11: ungenutzte Texte entfernt.
    func testLauf12CleanupUnusedTexts() throws {
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["home.last.short", "home.last.all"] { XCTAssertNil(table[key], "\(language): \(key)") }
        }
    }

    /// L2/L3: „Kein Treffer“ eine Stufe kleiner, fett, mit Lupe; „Keine Garantie.“ gleich gewichtet darunter; ein
    /// Treffer für eine andere Person steht direkt unter der Überschrift, rot getönt.
    @MainActor
    func testLauf12DesignNoHitHeaderAndCrossAlert() throws {
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let analysis = label("de", [Ingredient(text: "Haferflocken", translation: ""), Ingredient(text: "Haselnüsse", translation: "")])
        let none = AllergenCheck.verdict(for: analysis, profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        let hit = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts], severity: .severe))
        XCTAssertEqual(hit.level, .contains)
        XCTAssertLessThan(ReceiptFont.noHitSize, ReceiptFont.verdictSize)
        XCTAssertEqual(VerdictHeader.titleWeight(none), .bold)
        XCTAssertEqual(VerdictHeader.titleWeight(hit), .heavy)
        // Lauf 15 (O4, gewollt): neutrales Zeichen statt Lupe; „keine Garantie“ in der einen Überschrift statt
        // eigener Zeile darunter.
        XCTAssertEqual(VerdictHeader.symbol(for: none), NoHitMark.symbol)
        XCTAssertNil(VerdictHeader.guaranteeLine(for: none))
        XCTAssertNil(VerdictHeader.guaranteeLine(for: hit))
        XCTAssertEqual(VerdictTone.of(none).headline, Palette.ink, "Kein Treffer nie grün, nie rot")
        // Lauf 20 (U1, gewollt): der Querverweis steht nicht mehr in der Kopfkarte, sondern als eigener Block direkt
        // unter ihr (vor Zutatenliste und Begründungen) – weiter ohne Scrollen sichtbar.
        let order = CheckReport.noHitTopOrder
        XCTAssertFalse(order.contains(.crossCheck))
        XCTAssertEqual(CheckReport.receiptOrder.firstIndex(of: .others), (CheckReport.receiptOrder.firstIndex(of: .head) ?? -9) + 1)
        XCTAssertLessThan(CheckReport.receiptOrder.firstIndex(of: .others) ?? 99, CheckReport.receiptOrder.firstIndex(of: .list) ?? 0)
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts], severity: .severe))
        let other = CrossCheck.make(person: me, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(other.tone, .avoid)
        XCTAssertEqual(other.color, Palette.hitLine)
        XCTAssertEqual(other.tone.tint, Palette.tintAvoid)
        XCTAssertEqual(other.symbol, "xmark.octagon.fill")
        XCTAssertEqual(CrossCheck.flagged([other], below: none.level).count, 1)
        XCTAssertNotNil(UIImage(systemName: VerdictHeader.noHitSymbol))
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["verdict.none.noguarantee"] ?? "").isEmpty, language)
        }
    }

    /// L5: Vollbild-Karte passt zuerst groß, dann kleiner, erst dann mit Scrollen und Hinweis.
    @MainActor
    func testLauf12DesignFullCardFits() {
        XCTAssertEqual(FullCardView.fitOrder, [.regular, .compact, .scrolling])
        XCTAssertLessThan(FullCardView.compactHeadSize, FullCardView.headSize)
        XCTAssertLessThan(FullCardView.compactExamplesSize, FullCardView.examplesSize)
        XCTAssertGreaterThanOrEqual(FullCardView.compactHeadSize, 24)
        XCTAssertGreaterThan(FullCardView.fadeHeight, 0)
    }

    /// L6: Sprachreihe mit festem Knopf „Alle 10“.
    @MainActor
    func testLauf12DesignLanguageMenu() throws {
        XCTAssertTrue(CardLanguagePicker.showsAllMenu)
        XCTAssertTrue(CardLanguagePicker.allTitle.contains("\(CardLanguage.all.count)"))
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertTrue((try lauf10Table(language)["card.lang.all"] ?? "").contains("%d"), language)
        }
    }

    /// L8 (App-Teil): Symbole der Menüleiste gleichartig, kein hoher 3D-Stapel mehr.
    @MainActor
    func testLauf12DesignTabSymbols() {
        XCTAssertEqual(RootView.tabSymbols.count, 4)
        XCTAssertEqual(Set(RootView.tabSymbols).count, 4)
        for symbol in RootView.tabSymbols {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
            XCTAssertFalse(symbol.contains("3d"), symbol)
        }
        XCTAssertEqual(RootView.tabSymbols[1], RootView.shelfSymbol)
    }

    /// L9: Chips kurz und ohne Unterstreichung; „enthalten“ bleibt lauter als „Spur“.
    @MainActor
    func testLauf12DesignCompactChips() {
        XCTAssertFalse(HitChip.underlinesChip)
        let nuts = Hit(key: "nuts", title: Allergen.nuts.title, status: .contains, reason: "", allergen: .nuts, fromText: true)
        XCTAssertEqual(HitChip.title(nuts), Allergen.nuts.shortTitle)
        let kiwi = Hit(key: "custom:kiwi", title: "Kiwi", status: .traces, reason: "", allergen: nil, fromText: true)
        XCTAssertEqual(HitChip.title(kiwi), "Kiwi")
        XCTAssertEqual(HitChip.statusWord(.traces), T("bon.traces"))
        XCTAssertEqual(HitChip.statusWord(.contains), T("bon.contains"))
        for severe in [false, true] {
            let contains = HitChip.style(.contains, tracesMatter: severe)
            let trace = HitChip.style(.traces, tracesMatter: severe)
            XCTAssertFalse(contains.dashed)
            XCTAssertTrue(trace.dashed)
            XCTAssertNotEqual(contains.fill, Color.clear)
            // Lauf 26 (AG5, gewollt): gelber Chip-Rand in Bernstein-Schrift statt hellem `traceLine`.
            XCTAssertEqual(trace.line, severe ? Palette.hitLine : Palette.amberInk, "Farbe nur nach Stärke")
        }
        XCTAssertGreaterThan(HitChip.solidBorder, 0)
    }

    /// L10: Fundstelle 2- bis 3-fach vergrößert, Ausschnitt ohne halbe Nachbarzeilen, Pinch-Zoom begrenzt.
    @MainActor
    func testLauf12DesignSpotZoom() {
        // Lauf 17 (R7, gewollt): kein vergrößerter Streifen mehr (Fundstelle stand dreifach da); das Foto mit Rahmen
        // steht vor der gelesenen Zeile.
        XCTAssertFalse(PhotoSpotView.order.contains(.zoom))
        XCTAssertLessThan(PhotoSpotView.order.firstIndex(of: .photo) ?? 99, PhotoSpotView.order.firstIndex(of: .readLine) ?? 0)
        let line = CGRect(x: 0.1, y: 0.5, width: 0.7, height: 0.04)
        let word = CGRect(x: 0.4, y: 0.5, width: 0.1, height: 0.04)
        let zoom = PhotoSpot.zoomRect(line: line, word: word)
        XCTAssertEqual(zoom.width, 1 / PhotoSpot.zoomFactor, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(PhotoSpot.zoomFactor, 2)
        XCTAssertLessThanOrEqual(PhotoSpot.zoomFactor, 3)
        XCTAssertTrue(zoom.contains(CGPoint(x: word.midX, y: word.midY)))
        XCTAssertLessThanOrEqual(zoom.height, line.height * 1.6)
        let whole = PhotoSpot.zoomRect(line: line, word: nil)
        XCTAssertLessThanOrEqual(whole.minX, line.minX)
        XCTAssertGreaterThanOrEqual(whole.maxX, line.maxX)
        let edge = PhotoSpot.zoomRect(line: line, word: CGRect(x: 0.95, y: 0.5, width: 0.04, height: 0.04))
        XCTAssertLessThanOrEqual(edge.maxX, 1.0001)
        XCTAssertEqual(PhotoSpotView.clampedZoom(0.5), 1)
        XCTAssertEqual(PhotoSpotView.clampedZoom(10), PhotoSpotView.maxZoom)
        XCTAssertFalse(T("spot.read").isEmpty)
    }

    /// L14: ein Kamera-Knopf und ein Menü statt drei Symbolen; Vorschau als Packungsfarbe mit Markenbuchstabe;
    /// kleines Abzeichen mit hellem Ring.
    @MainActor
    func testLauf12DesignShelfHeaderAndThumbnails() {
        // Lauf 22 (Y8, gewollt): neben dem Titel nur „Neu prüfen“; das Menü steht neben der Suche.
        XCTAssertEqual(ShelfView.toolOrder, [.scan])
        XCTAssertTrue(ShelfView.filterBesideSearch)
        XCTAssertEqual(ShelfView.menuParts, [.filter, .saved, .export])
        XCTAssertEqual(ShelfView.menuSymbol(filter: .all, savedOnly: false), ShelfView.filterSymbol(.all))
        XCTAssertNotEqual(ShelfView.menuSymbol(filter: .all, savedOnly: true), ShelfView.filterSymbol(.all))
        XCTAssertEqual(CheckRow.initial(brand: "Hofgold", name: "Knusper-Müsli"), "H")
        XCTAssertEqual(CheckRow.initial(brand: "", name: "pesto alla Genovese"), "P")
        XCTAssertNil(CheckRow.initial(brand: " ", name: ""))
        let red = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        let color = CheckRow.packColor(red)
        XCTAssertNotNil(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color?.getRed(&r, green: &g, blue: &b, alpha: &a)
        XCTAssertGreaterThan(r, 0.8)
        XCTAssertLessThan(g, 0.2)
        XCTAssertEqual(CheckRow.letterColor(on: UIColor.black), Color.white)
        XCTAssertEqual(CheckRow.letterColor(on: UIColor.white), Color(hex: 0x2B2420))
        XCTAssertEqual(CheckRow.letterColor(on: nil), Palette.ink)
        XCTAssertEqual(CheckRow.badgeRing, 2)
    }

    /// L15: Schutzplan mit nummerierten Schritten samt Unterzeile, kräftigem Fortschritt und Vorschau des Berichts.
    @MainActor
    func testLauf12DesignShieldPlan() throws {
        XCTAssertEqual(ShieldPlanView.stepNumber(0), "1")
        XCTAssertEqual(ShieldPlanView.stepNumber(2), "3")
        XCTAssertGreaterThanOrEqual(ShieldPlanView.detailLines, 2)
        XCTAssertGreaterThanOrEqual(ShieldPlanView.progressHeight, 6)
        let parts = ShieldPlanView.parts
        XCTAssertEqual(parts.firstIndex(of: .preview), (parts.firstIndex(of: .steps) ?? -9) + 1)
        for step in ShieldPlanView.steps { XCTAssertFalse(step.detail.isEmpty) }
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["plan.preview", "plan.preview.before", "plan.preview.after"] {
                XCTAssertNotNil(table[key], "\(language): \(key)")
            }
        }
    }

    // MARK: Prüfrunde 27.12., Lauf 13 (Funktion)

    /// Hilfe für Lauf 13: Etikett „Knusper-Müsli“ mit Marke und Zutaten, vor `daysAgo` Tagen geprüft.
    @MainActor
    private func lauf13Check(_ ingredients: [String], brand: String = "Hofgold", daysAgo: Int,
                             in container: ModelContainer) -> Check {
        var analysis = label("de", ingredients.map { Ingredient(text: $0, translation: "") })
        analysis.product = ProductInfo(name: "Knusper-Müsli", brand: brand)
        let check = Check(analysis: analysis, photo: nil)
        container.mainContext.insert(check)
        check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
        return check
    }

    /// Z1: Eine ältere Zeile gleicher Marke und gleichen Namens (neue Prüfung mit < 50 % gleichen Zutaten) zeigt
    /// „Ältere Rezeptur – am … neu geprüft“ in Bernstein und kein ruhiges „Kein Treffer“; nie unter „Ohne Treffer“.
    @MainActor
    func testLauf13Z1OlderRecipeShowsNoCalmVerdict() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let oldList: [String] = ["Haferflocken", "Zucker", "Rosinen", "Sonnenblumenöl", "Salz", "Honig"]
        let newList: [String] = ["Weizenflakes", "Haselnüsse", "Kakaopulver", "Glukosesirup", "Palmfett", "Honig"]
        let old = lauf13Check(oldList, daysAgo: 30, in: container)
        let new = lauf13Check(newList, daysAgo: 0, in: container)
        let all: [Check] = [old, new]
        let groups = ShelfGroup.make(all)
        XCTAssertEqual(groups.count, 2)
        let oldGroup = try XCTUnwrap(groups.first { $0.latest === old })
        let newGroup = try XCTUnwrap(groups.first { $0.latest === new })
        XCTAssertEqual(ShelfGroup.recheckedLater(oldGroup, among: groups), new.date)
        XCTAssertNil(ShelfGroup.recheckedLater(newGroup, among: groups))
        XCTAssertEqual(ShelfInsights.recheckedLater(old, in: all), new.date)
        XCTAssertNil(ShelfInsights.recheckedLater(new, in: all))
        // Für Nüsse: alte Rezeptur ohne Treffer – kein Urteil, Uhr in Bernstein statt Lupe.
        let nuts = AllergyProfile(allergens: [.nuts], severity: .allergy)
        let calm = AllergenCheck.verdict(for: try XCTUnwrap(old.analysis), profile: nuts)
        XCTAssertEqual(calm.level, .nothingFound)
        let date = new.date
        XCTAssertTrue(CheckRow.hidesVerdict(calm, recheckedLater: date))
        XCTAssertFalse(CheckRow.hidesVerdict(calm, recheckedLater: nil))
        let badge = CheckRow.badge(calm, recheckedLater: date, theme: AppRecipe.theme)
        XCTAssertEqual(badge.symbol, CheckRow.olderSymbol)
        XCTAssertEqual(badge.color, Palette.amberInk)
        XCTAssertNotEqual(badge.color, Palette.blueGrey)
        XCTAssertNotNil(UIImage(systemName: CheckRow.olderSymbol))
        // Treffer bleiben stehen (sie warnen).
        let hit = AllergenCheck.verdict(for: try XCTUnwrap(new.analysis), profile: nuts)
        XCTAssertFalse(CheckRow.hidesVerdict(hit, recheckedLater: date))
        XCTAssertEqual(CheckRow.badge(hit, recheckedLater: date, theme: AppRecipe.theme).symbol,
                       CheckRow.badge(hit, theme: AppRecipe.theme).symbol)
        XCTAssertTrue(ShelfGroup.olderRecipeNote(date).contains(date.formatted(date: .abbreviated, time: .omitted)))
        // Neuere Prüfung derselben Zeile (gleiche Sorte) zählt nicht als „neu geprüft“.
        let again = lauf13Check(newList, daysAgo: 10, in: container)
        XCTAssertNil(ShelfInsights.recheckedLater(again, in: all + [again]))
        // Ohne Marke kein Hinweis (gleicher Name kann ein anderer Hersteller sein).
        let plainOld = lauf13Check(oldList, brand: "", daysAgo: 30, in: container)
        let plainNew = lauf13Check(newList, brand: "", daysAgo: 0, in: container)
        XCTAssertNil(ShelfInsights.recheckedLater(plainOld, in: [plainOld, plainNew]))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["shelf.row.older", "detail.older"] {
                XCTAssertTrue((table[key] ?? "").contains("%@"), "\(language): \(key)")
            }
        }
    }

    /// Z2: „Stelle im Foto“ rechnet das Foto einmal (aufrecht, höchstens 2048 px) statt bei jedem Neuzeichnen.
    @MainActor
    func testLauf13Z2PhotoPreparedOnce() throws {
        XCTAssertEqual(PhotoSpot.displayMaxSide, 2048)
        XCTAssertEqual(PhotoSpot.targetPixels(CGSize(width: 4032, height: 3024), maxSide: 2048), CGSize(width: 2048, height: 1536))
        XCTAssertEqual(PhotoSpot.targetPixels(CGSize(width: 3024, height: 4032), maxSide: 2048), CGSize(width: 1536, height: 2048))
        XCTAssertEqual(PhotoSpot.targetPixels(CGSize(width: 800, height: 600), maxSide: 2048), CGSize(width: 800, height: 600))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let wide = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 300), format: format).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 400, height: 300))
        }
        let cgImage = try XCTUnwrap(wide.cgImage)
        let rotated = UIImage(cgImage: cgImage, scale: 1, orientation: .right)
        XCTAssertEqual(rotated.size, CGSize(width: 300, height: 400))
        let ready = PhotoSpot.prepared(rotated, maxSide: 200)
        XCTAssertEqual(ready.imageOrientation, .up)
        XCTAssertEqual(ready.scale, 1)
        XCTAssertEqual(ready.size, CGSize(width: 150, height: 200))
        // Schon aufrecht und klein: dasselbe Bild, keine Kopie.
        XCTAssertTrue(PhotoSpot.prepared(wide, maxSide: 2048) === wide)
        // Der Ausschnitt arbeitet auf dem vorbereiteten Bild.
        let zoomed = PhotoSpotView.crop(ready, to: CGRect(x: 0.1, y: 0.4, width: 0.5, height: 0.1))
        XCTAssertNotNil(zoomed)
    }

    /// Z3: Packungsfarbe wird beim Sichern gespeichert statt bei jedem Neuzeichnen aus dem Foto gerechnet.
    @MainActor
    func testLauf13Z3PackColorStored() throws {
        XCTAssertEqual(PackColor.rgb(UIColor(red: 1, green: 0, blue: 0, alpha: 1)), 0xFF0000)
        XCTAssertEqual(PackColor.rgb(UIColor(red: 0, green: 0, blue: 1, alpha: 1)), 0x0000FF)
        XCTAssertNil(PackColor.color(rgb: nil))
        XCTAssertNil(PackColor.color(rgb: PackColor.missing))
        XCTAssertEqual(PackColor.rgb(photoData: nil), PackColor.missing)
        let back = try XCTUnwrap(PackColor.color(rgb: 0x00FF00))
        XCTAssertEqual(PackColor.rgb(back), 0x00FF00)
        let red = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        let data = try XCTUnwrap(red.jpegData(compressionQuality: 0.9))
        let stored = PackColor.rgb(photoData: data)
        XCTAssertGreaterThan((stored >> 16) & 0xFF, 0xD0)
        XCTAssertLessThan((stored >> 8) & 0xFF, 0x40)
        // Neue Prüfung: noch nicht berechnet (nil), die Zeile rechnet einmal nach; dieselbe Rechnung wie vorher.
        let check = Check(analysis: try demo(), photo: nil)
        XCTAssertNil(check.packColorRGB)
        XCTAssertEqual(CheckRow.packColor(red).map { PackColor.rgb($0) }, PackColor.average(red).map { PackColor.rgb($0) })
        XCTAssertEqual(CheckRow.luminance(UIColor.white), PackColor.luminance(UIColor.white))
    }

    /// Z4: Buchweizennudeln und Soba sind oft mit Weizen gemischt: Gluten „möglich“. Ausdrücklich glutenfrei und
    /// Buchweizen(mehl) allein bleiben ohne Befund (Python-Nachbau py27: 7120 Proben, 0 verloren, 0 schwächer).
    @MainActor
    func testLauf13Z4BuckwheatNoodlesPossible() throws {
        let possible: [String] = ["Buchweizennudeln", "buckwheat noodles", "Soba", "Buchweizen-Nudeln", "Bio-Buchweizennudeln",
                                  "buckwheat-noodles", "Soba (Buchweizenmehl, Salz)"]
        for text in possible { XCTAssertEqual(Detector.find(.gluten, in: text)?.sure, false, text) }
        let none: [String] = ["glutenfreie Buchweizennudeln", "gluten free buckwheat noodles", "glutenfreie Soba",
                              "gluten free soba", "Buchweizenmehl", "Buchweizen", "buckwheat flour", "sobald",
                              "przed sobą", "Kasoba"]
        for text in none { XCTAssertNil(Detector.find(.gluten, in: text), text) }
        // Sichere Treffer bleiben sicher.
        XCTAssertEqual(Detector.find(.gluten, in: "Soba-Nudeln")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Nudeln (Buchweizenmehl, Weizenmehl)")?.sure, true)
        // Im Urteil: „unklar“ statt „Kein Treffer“.
        let soba = label("de", [Ingredient(text: "Buchweizennudeln", translation: ""), Ingredient(text: "Salz", translation: "")])
        let verdict = AllergenCheck.verdict(for: soba, profile: AllergyProfile(allergens: [.gluten], severity: .allergy))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.possible.first?.allergen, Allergen.gluten)
        // Nachschlagen: Buchweizennudel unter „möglich“, nicht mehr unter „zählt nicht“; Buchweizen allein zählt nicht.
        let gluten = try XCTUnwrap(AllergenTable.entries[.gluten])
        XCTAssertTrue(AliasLookupView.unsureNames(gluten).contains("Buchweizennudel"))
        XCTAssertTrue(AliasLookupView.unsureNames(gluten).contains("Soba"))
        XCTAssertFalse(AliasLookupView.notCountedNames(gluten).contains("Buchweizennudel"))
        XCTAssertTrue(AliasLookupView.notCountedNames(gluten).contains("Buchweizen"))
    }

    /// Z5: Suppengemüse, Hühner-, Fleisch- und Rinderbrühe, Mirepoix → Sellerie „möglich“; Sellerie im Text bleibt sicher.
    func testLauf13Z5SoupBasesCeleryPossible() {
        let possible: [String] = ["Suppengemüse", "Hühnerbrühe", "Huehnerbruehe", "Fleischbrühe", "Rinderbrühe", "Mirepoix",
                                  "chicken stock", "chicken broth", "beef stock", "beef broth", "Fleischbrühwürfel"]
        for text in possible { XCTAssertEqual(Detector.find(.celery, in: text)?.sure, false, text) }
        XCTAssertEqual(Detector.find(.celery, in: "Hühnerbrühe (Salz, Sellerie)")?.sure, true)
        let none: [String] = ["Brühe", "Gemüse", "Hühnerfleisch", "Suppenhuhn"]
        for text in none { XCTAssertNil(Detector.find(.celery, in: text), text) }
    }

    /// Z6: Ein Personenwechsel nach dem Sichern überschreibt den Vermerk nicht mehr.
    @MainActor
    func testLauf13Z6ReadForOnlyOnSave() throws {
        // Lauf 14 (Empfehlung, gewollt geändert): Die Konstante `notesReadForOnlyOnSave` ist entfallen (ihr Test prüfte
        // nichts); geprüft wird jetzt `CheckResultView.checkToSave` in `testLauf14ReadForSetOnlyOnce`.
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts]))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        let check = Check(analysis: try demo(), photo: nil)
        check.noteReadFor(mia)
        // Danach „Ich“ gewählt: gespeichert bleibt Mia, der Vermerk nennt Mia und „jetzt für dich“.
        let note = ReadFor.make(storedID: check.readForID ?? "", storedName: check.readForName ?? "", active: me, people: [me, mia])
        XCTAssertEqual(check.readForID ?? "", "mia")
        XCTAssertEqual(note.label, T("readnote.for", "Mia"))
        XCTAssertEqual(note.nowFor, T("person.you"))
    }

    /// Z7: Zwei Sorten mit gleicher Marke und gleichem Namen (< 50 % gleiche Zutaten): jede Zeile erinnert.
    @MainActor
    func testLauf13Z7EachVariantReminds() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let berry = lauf13Check(["Haferflocken", "Zucker", "Erdbeeren", "Himbeeren", "Honig", "Salz"], daysAgo: 150, in: container)
        let choco = lauf13Check(["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Salz"],
                                daysAgo: 100, in: container)
        let all: [Check] = [berry, choco]
        XCTAssertEqual(ShelfGroup.make(all).count, 2)
        let rows = ShelfInsights.latestPerVariant(all)
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(Set(rows.map(\.id)).count, 2, "eigene Kennung je Zeile")
        XCTAssertEqual(ShelfInsights.dueForRecheck(all).count, 2)
        let keys = Set(RecheckReminder.plans(for: all).flatMap(\.keys))
        XCTAssertTrue(keys.contains(RecheckReminder.announceKey(for: berry)))
        XCTAssertTrue(keys.contains(RecheckReminder.announceKey(for: choco)))
        // Dieselbe Sorte erneut geprüft: nur die neueste dieser Zeile.
        let berryAgain = lauf13Check(["Haferflocken", "Zucker", "Erdbeeren", "Himbeeren", "Honig", "Salz"], daysAgo: 0, in: container)
        let more = all + [berryAgain]
        XCTAssertEqual(ShelfInsights.latestPerVariant(more).count, 2)
        XCTAssertFalse(ShelfInsights.latestPerVariant(more).contains { $0.check === berry })
    }

    /// Daten: readForID/readForName optional (Standard nil, wie `formatVersion`), gelesen mit `?? ""`.
    @MainActor
    func testLauf13DataReadForOptional() throws {
        let check = Check(analysis: try demo(), photo: nil)
        XCTAssertNil(check.readForID)
        XCTAssertNil(check.readForName)
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts]))
        let legacy = ReadFor.make(storedID: check.readForID ?? "", storedName: check.readForName ?? "", active: me, people: [me])
        XCTAssertEqual(legacy.label, T("readnote.plain"))
        check.noteReadFor(me)
        XCTAssertEqual(check.readForID, Person.meID)
        XCTAssertEqual(check.readForName ?? "", "")
        // Gespeichert und wieder gelesen.
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container.mainContext.insert(check)
        try container.mainContext.save()
        let fetched = try container.mainContext.fetch(FetchDescriptor<Check>())
        XCTAssertEqual(fetched.first?.readForID ?? "", Person.meID)
    }

    // MARK: Prüfrunde 28.12., Lauf 14 (Funktion)

    /// AB1: Nach einer neuen Prüfung gleicher Marke und gleichen Namens (andere Zeile) zählt die Frist der älteren Zeile
    /// ab der neuen Prüfung; „Erneut prüfen“ bleibt nicht für immer an der alten Zeile.
    @MainActor
    func testLauf14AB1RecheckCountsFromNewest() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let oldList: [String] = ["Haferflocken", "Zucker", "Rosinen", "Sonnenblumenöl", "Salz", "Honig"]
        let newList: [String] = ["Weizenflakes", "Haselnüsse", "Kakaopulver", "Glukosesirup", "Palmfett", "Honig"]
        let old = lauf13Check(oldList, daysAgo: 120, in: container)
        let new = lauf13Check(newList, daysAgo: 10, in: container)
        let all: [Check] = [old, new]
        XCTAssertEqual(ShelfGroup.make(all).count, 2)
        XCTAssertEqual(ShelfInsights.recheckBase(old, in: all), new.date)
        XCTAssertEqual(ShelfInsights.recheckBase(new, in: all), new.date)
        let rows = ShelfInsights.recheckRows(all)
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows.first { $0.check === old }?.base, new.date)
        XCTAssertTrue(ShelfInsights.dueForRecheck(all).isEmpty, "alte Zeile nicht mehr fällig")
        XCTAssertFalse(ShelfInsights.isDue(old, in: all))
        // 85 Tage später sind beide Zeilen 95 Tage nach der neuesten Prüfung: beide fällig.
        let later = Date.now.addingTimeInterval(85 * 86_400)
        XCTAssertEqual(ShelfInsights.dueForRecheck(all, now: later).count, 2)
        XCTAssertTrue(ShelfInsights.isDue(old, in: all, now: later))
        // Mitteilung der alten Zeile erst 90 Tage nach der neuen Prüfung, auch wenn sie vorher auf morgen geplant war.
        let oldKey = RecheckReminder.announceKey(for: old)
        let earliest = new.date.addingTimeInterval(89 * 86_400)
        let plan = try XCTUnwrap(RecheckReminder.plans(for: all).first { $0.keys.contains(oldKey) })
        XCTAssertGreaterThanOrEqual(plan.date, earliest)
        let tomorrow = Date.now.addingTimeInterval(86_400)
        let moved = try XCTUnwrap(RecheckReminder.plans(for: all, announced: [oldKey: tomorrow]).first { $0.keys.contains(oldKey) })
        XCTAssertGreaterThanOrEqual(moved.date, earliest)
        // Ohne neue Prüfung derselben Ware bleibt es bei 90 Tagen ab der eigenen Prüfung.
        XCTAssertTrue(ShelfInsights.dueForRecheck([old]).contains { $0 === old })
        XCTAssertEqual(RecheckReminder.plans(for: [old]).count, 1)
        // Ohne Marke kein Verschieben (gleicher Name kann ein anderer Hersteller sein).
        let plainOld = lauf13Check(oldList, brand: "", daysAgo: 120, in: container)
        let plainNew = lauf13Check(newList, brand: "", daysAgo: 10, in: container)
        XCTAssertTrue(ShelfInsights.dueForRecheck([plainOld, plainNew]).contains { $0 === plainOld })
        // Detail: auch eine Packung ohne gelesenen Namen heißt nach 90 Tagen „alt“ (wie vorher).
        var unnamed = label("de", [Ingredient(text: "Zucker", translation: "")])
        unnamed.product = ProductInfo(name: "", brand: "")
        let nameless = Check(analysis: unnamed, photo: nil)
        container.mainContext.insert(nameless)
        nameless.date = Date.now.addingTimeInterval(-100 * 86_400)
        XCTAssertTrue(ShelfInsights.isDue(nameless, in: [nameless]))
    }

    /// AB2: Die Texterkennung bekommt das Foto aufrecht in voller Auflösung, nicht das 2048-px-Anzeigebild.
    @MainActor
    func testLauf14AB2SearchUsesFullResolution() throws {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let big = UIGraphicsImageRenderer(size: CGSize(width: 3000, height: 2250), format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 3000, height: 2250))
        }
        let search = try XCTUnwrap(PhotoSpot.searchImage(big))
        XCTAssertEqual(search.width, 3000)
        XCTAssertEqual(search.height, 2250)
        XCTAssertGreaterThan(CGFloat(search.width), PhotoSpot.displayMaxSide)
        // Gedreht aufgenommen: aufrecht, weiter in voller Auflösung.
        let rotated = UIImage(cgImage: try XCTUnwrap(big.cgImage), scale: 1, orientation: .right)
        let upright = try XCTUnwrap(PhotoSpot.searchImage(rotated))
        XCTAssertEqual(upright.width, 2250)
        XCTAssertEqual(upright.height, 3000)
        // Das Anzeigebild bleibt verkleinert.
        XCTAssertEqual(PhotoSpot.prepared(big, maxSide: PhotoSpot.displayMaxSide).size, CGSize(width: 2048, height: 1536))
    }

    /// Empfehlung: Datenbank über ein versioniertes Schema (Fassung 1 = heutiges Modell) mit Umstellungsplan; ältere,
    /// unversioniert gespeicherte Daten öffnen weiter.
    @MainActor
    func testLauf14SchemaVersionedContainer() throws {
        XCTAssertEqual(String(describing: SpurenfreiSchemaV1.versionIdentifier), String(describing: Schema.Version(1, 0, 0)))
        XCTAssertEqual(SpurenfreiMigrationPlan.schemas.count, 1)
        XCTAssertEqual(SpurenfreiMigrationPlan.schemas.first.map { ObjectIdentifier($0) }, ObjectIdentifier(SpurenfreiSchemaV1.self))
        XCTAssertTrue(SpurenfreiMigrationPlan.stages.isEmpty)
        XCTAssertEqual(SpurenfreiSchemaV1.models.count, 1)
        XCTAssertEqual(SpurenfreiStore.schema.entities.map(\.name), Schema([Check.self]).entities.map(\.name))
        // Im Speicher über das Schema: sichern und in einem neuen Kontext wieder lesen.
        let container = try SpurenfreiStore.inMemoryContainer()
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        let check = Check(analysis: try demo(), photo: nil)
        check.noteReadFor(mia)
        check.packColorRGB = 0x123456
        container.mainContext.insert(check)
        try container.mainContext.save()
        let fetched = try ModelContext(container).fetch(FetchDescriptor<Check>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.readForID, "mia")
        XCTAssertEqual(fetched.first?.packColorRGB, 0x123456)
        XCTAssertEqual(fetched.first?.formatVersion, Check.currentFormat)
        XCTAssertNotNil(fetched.first?.analysis)
        // Datei einer älteren Fassung (ohne Schema gespeichert) öffnet mit dem Plan weiter.
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("spurenfrei-l14-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("legacy.store")
        do {
            let legacy = try ModelContainer(for: Check.self, configurations: ModelConfiguration(url: url))
            let stored = Check(analysis: try demo(), photo: nil)
            legacy.mainContext.insert(stored)
            try legacy.mainContext.save()
        }
        let reopened = try SpurenfreiStore.container(ModelConfiguration(url: url))
        let old = try reopened.mainContext.fetch(FetchDescriptor<Check>())
        XCTAssertEqual(old.count, 1)
        XCTAssertEqual(old.first?.productName, try demo().product.name.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// AB4: Zwei echte Sorten gleicher Marke und gleichen Namens: neutral „Gleicher Name, andere Zutaten – zuletzt am …
    /// geprüft“ statt „Ältere Rezeptur“; weiterhin kein ruhiges Urteil, Bernstein statt Grün.
    @MainActor
    func testLauf14AB4NeutralSameNameNote() throws {
        let de = try lauf10Table("de")
        XCTAssertEqual(de["shelf.row.older"], "Gleicher Name, andere Zutaten – zuletzt am %@ geprüft")
        XCTAssertTrue((de["detail.older"] ?? "").hasPrefix("Gleicher Name, andere Zutaten"))
        XCTAssertTrue((try lauf10Table("en")["shelf.row.older"] ?? "").hasPrefix("Same name, different ingredients"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["shelf.row.older", "detail.older"] {
                let text = table[key] ?? ""
                XCTAssertTrue(text.contains("%@"), "\(language): \(key)")
                for old in ["Ältere Rezeptur", "Older recipe", "Ancienne recette", "Receta anterior", "Ricetta precedente",
                            "Receita anterior", "Oudere receptuur", "Starsza receptura"] {
                    XCTAssertFalse(text.hasPrefix(old), "\(language): \(key)")
                }
            }
        }
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let berry = lauf13Check(["Haferflocken", "Zucker", "Erdbeeren", "Himbeeren", "Honig", "Salz"], daysAgo: 20, in: container)
        let choco = lauf13Check(["Weizenflakes", "Zartbitterschokolade", "Kakaopulver", "Glukosesirup", "Palmfett", "Salz"],
                                daysAgo: 5, in: container)
        let all: [Check] = [berry, choco]
        let later = try XCTUnwrap(ShelfInsights.recheckedLater(berry, in: all))
        let calm = AllergenCheck.verdict(for: try XCTUnwrap(berry.analysis), profile: AllergyProfile(allergens: [.sesame], severity: .allergy))
        XCTAssertEqual(calm.level, .nothingFound)
        XCTAssertTrue(CheckRow.hidesVerdict(calm, recheckedLater: later))
        let badge = CheckRow.badge(calm, recheckedLater: later, theme: AppRecipe.theme)
        XCTAssertEqual(badge.color, Palette.amberInk)
        XCTAssertNotEqual(badge.color, CheckRow.badge(calm, theme: AppRecipe.theme).color)
        XCTAssertTrue(ShelfGroup.olderRecipeNote(later).contains(later.formatted(date: .abbreviated, time: .omitted)))
        XCTAssertTrue(CheckDetailView.olderRecipeText(later).contains(later.formatted(date: .abbreviated, time: .omitted)))
    }

    /// AB3: Fleisch- und Geflügelfonds, Knochen- und Kraftbrühe, Hühnersuppe (auch fremdsprachig) → Sellerie „möglich“.
    /// Fischfond, Fondant, Fondue, fondu, fond de teint bleiben ohne Befund (Python-Nachbau py31: 7212 Proben, 0 verloren,
    /// 0 schwächer, 36 neu, alle beabsichtigt).
    @MainActor
    func testLauf14AB3MeatStocksCeleryPossible() {
        let possible: [String] = ["Hühnerfond", "Huehnerfond", "Rinderfond", "Kalbsfond", "Wildfond", "Geflügelfond", "Lammfond",
                                  "Entenfond", "Bratenfond", "Knochenbrühe", "Rinderkraftbrühe", "Kraftbrühe", "Hühnersuppe",
                                  "chicken bouillon", "beef bouillon", "bone broth", "chicken soup", "bouillon de poulet",
                                  "bouillon de volaille", "fond de veau", "fond de volaille", "brodo di pollo", "brodo di carne",
                                  "caldo de pollo", "caldo de carne", "caldo de galinha", "kippenbouillon", "runderbouillon",
                                  "rosół", "rosol", "kostka rosołowa"]
        for text in possible { XCTAssertEqual(Detector.find(.celery, in: text)?.sure, false, text) }
        let none: [String] = ["Fischfond", "Fondant", "Fondue", "fondu", "fond de teint", "Käsefondue", "cioccolato fondente",
                              "rosolio", "Brühe", "Hühnerfleisch", "Suppenhuhn", "Bouillon"]
        for text in none { XCTAssertNil(Detector.find(.celery, in: text), text) }
        XCTAssertEqual(Detector.find(.celery, in: "Hühnerfond (Wasser, Sellerie)")?.sure, true)
        let stock = label("de", [Ingredient(text: "Kalbsfond", translation: ""), Ingredient(text: "Salz", translation: "")])
        let verdict = AllergenCheck.verdict(for: stock, profile: AllergyProfile(allergens: [.celery], severity: .allergy))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.possible.first?.allergen, Allergen.celery)
    }

    /// Empfehlung (ersetzt die Konstante `notesReadForOnlyOnSave`): Der Vermerk „für wen gelesen“ entsteht nur beim
    /// ersten Sichern; ein späterer Personenwechsel legt keine neue Prüfung an und ändert den gespeicherten Vermerk nicht.
    @MainActor
    func testLauf14ReadForSetOnlyOnce() throws {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts]))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        let analysis = try demo()
        let saved = try XCTUnwrap(CheckResultView.checkToSave(existing: nil, analysis: analysis, photo: nil, readFor: mia))
        XCTAssertEqual(saved.readForID, "mia")
        XCTAssertEqual(saved.readForName, "Mia")
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container.mainContext.insert(saved)
        try container.mainContext.save()
        // Danach „Ich“ gewählt: keine zweite Prüfung, der Vermerk bleibt Mia.
        XCTAssertNil(CheckResultView.checkToSave(existing: saved, analysis: analysis, photo: nil, readFor: me))
        XCTAssertEqual(saved.readForID, "mia")
        let stored = try ModelContext(container).fetch(FetchDescriptor<Check>())
        XCTAssertEqual(stored.count, 1)
        XCTAssertEqual(stored.first?.readForID, "mia")
        XCTAssertEqual(stored.first?.readForName, "Mia")
        // Für „Ich“ gesichert: Kennung „Ich“, kein Name.
        let mine = try XCTUnwrap(CheckResultView.checkToSave(existing: nil, analysis: analysis, photo: nil, readFor: me))
        XCTAssertEqual(mine.readForID, Person.meID)
        XCTAssertEqual(mine.readForName, "")
    }

    // MARK: Prüfrunde 28.12., Lauf 15 (Design)

    /// O1 (Sicherheit): Die Allergiekarte kürzt nie – in keiner der 10 Kartensprachen eine Auslassung, die Beispiele
    /// stehen vollständig (alle acht Schalenfrüchte nach EU-Anhang II), auch im geteilten Text; keine Zeilengrenze.
    @MainActor
    func testLauf15DesignCardNeverTruncates() {
        XCTAssertEqual(CardLanguage.all.count, 10)
        XCTAssertNil(FullCardView.allergenLineLimit)
        let profile = AllergyProfile(allergens: Allergen.allCases, custom: ["Kiwi"], severity: .severe)
        for language in CardLanguage.all {
            XCTAssertFalse(language.hasEllipsis, language.code)
            let extra: [String] = [language.disclaimer, language.emergency]
            for text in extra {
                for mark in CardLanguage.ellipsis { XCTAssertFalse(text.contains(mark), "\(language.code): \(text)") }
            }
            for allergen in Allergen.allCases {
                let label = language.label(for: allergen)
                for mark in CardLanguage.ellipsis { XCTAssertFalse(label.contains(mark), "\(language.code): \(label)") }
            }
            let nuts = CardLanguage.split(language.label(for: .nuts))
            let examples = (nuts.examples ?? "").split(separator: ",")
            XCTAssertEqual(examples.count, 8, "\(language.code): \(nuts.examples ?? "")")
            let shared = AllergyCardScreen.shareText(profile: profile, language: language, name: "Mia")
            for mark in CardLanguage.ellipsis { XCTAssertFalse(shared.contains(mark), "\(language.code): geteilter Text") }
            XCTAssertTrue(shared.contains(nuts.examples ?? "∅"), language.code)
            XCTAssertEqual(CardContent(profile: profile, language: language).allergens.count, Allergen.allCases.count)
        }
    }

    /// O3 (Sicherheit): Die Kachelfarbe aus der Packung ist nie grün und immer gedämpft (Farbton-Prüfung über alle
    /// Töne, Sättigungen und Helligkeiten); Urteil als ≥ 20-pt-Zeichen; einheitlich Buchstabe.
    @MainActor
    func testLauf15DesignTileNeverGreen() {
        let saturations: [CGFloat] = [0.15, 0.5, 1]
        let brightnesses: [CGFloat] = [0.2, 0.6, 1]
        for degree in stride(from: 0, to: 360, by: 3) {
            for saturation in saturations {
                for brightness in brightnesses {
                    let pack = UIColor(hue: CGFloat(degree) / 360, saturation: saturation, brightness: brightness, alpha: 1)
                    let tile = PackColor.tile(pack)
                    XCTAssertFalse(PackColor.looksGreen(tile), "Farbton \(degree)° ergibt eine grüne Kachel")
                    var hue: CGFloat = 0, sat: CGFloat = 0, bright: CGFloat = 0, alpha: CGFloat = 0
                    XCTAssertTrue(tile.getHue(&hue, saturation: &sat, brightness: &bright, alpha: &alpha))
                    XCTAssertLessThanOrEqual(sat, PackColor.maxSaturation + 0.01, "Farbton \(degree)° zu satt")
                    XCTAssertFalse(PackColor.greenHues.contains(hue) && sat > 0.02, "Farbton \(degree)° bleibt grün")
                    XCTAssertGreaterThanOrEqual(bright, PackColor.minBrightness - 0.01)
                }
            }
        }
        let pestoPack = UIColor(red: 0.29, green: 0.55, blue: 0.33, alpha: 1)
        XCTAssertTrue(PackColor.looksGreen(pestoPack))
        XCTAssertFalse(PackColor.looksGreen(PackColor.tile(pestoPack)))
        XCTAssertGreaterThanOrEqual(CheckRow.badgeSymbolSize, 20)
        XCTAssertLessThan(CheckRow.badgeSymbolSize, CheckRow.badgeSize)
        XCTAssertEqual(CheckRow.initial(brand: "", name: "Pad Thai"), "P")
    }

    /// O4 (Sicherheit): „Kein Treffer“ – eine Überschrift mit „keine Garantie“, ein kurzer Hinweis ohne eigene Fläche
    /// und ohne zweites „keine Garantie“, neutrales Zeichen (keine Lupe, kein Häkchen), nie grün; Querverweis
    /// „Ich: nicht geeignet (2 Treffer)“ in Rot.
    @MainActor
    func testLauf15DesignNoHitOneGuarantee() throws {
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let analysis = label("de", [Ingredient(text: "Haferflocken", translation: ""),
                                    Ingredient(text: "Haselnüsse (6 %)", translation: "")],
                             traces: "Kann Spuren von Sesam enthalten.")
        let none = AllergenCheck.verdict(for: analysis, profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(VerdictHeader.title(none, personName: "Mia", theme: AppRecipe.theme), T("verdict.none.headline.for", "Mia"))
        XCTAssertNil(VerdictHeader.guaranteeLine(for: none))
        XCTAssertNil(VerdictHeader.kicker(for: none))
        XCTAssertEqual(CheckReport.promiseLines.count, 1)
        XCTAssertFalse(CheckReport.promiseHasBox)
        let guarantee: [String: String] = ["de": "keine garantie", "en": "no guarantee", "fr": "sans garantie",
                                           "es": "sin garantía", "it": "nessuna garanzia", "pt": "sem garantia",
                                           "nl": "geen garantie", "pl": "bez gwarancji"]
        for (language, word) in guarantee {
            let table = try lauf10Table(language)
            let headline = try XCTUnwrap(table["verdict.none.headline.for"], language)
            XCTAssertTrue(headline.lowercased().contains(word), "\(language): \(headline)")
            XCTAssertTrue(headline.contains("%@"), language)
            let hint = try XCTUnwrap(table["verdict.none.hint"], language)
            XCTAssertFalse(hint.lowercased().contains(word), "\(language): \(hint)")
            for key in ["cross.status.avoid", "cross.status.traces", "cross.status.unclear"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
        let symbols: [String] = [VerdictHeader.noHitSymbol, NoHitMark.filledSymbol,
                                 CheckRow.badge(none, theme: AppRecipe.theme).symbol, CrossCheck.symbol(for: none)]
        for symbol in symbols {
            XCTAssertFalse(symbol.contains("magnifyingglass"), symbol)
            XCTAssertFalse(symbol.contains("checkmark"), symbol)
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        XCTAssertEqual(VerdictTone.of(none).headline, Palette.ink)
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts, .sesame], severity: .severe))
        let other = CrossCheck.make(person: me, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(other.title, T("person.me"))
        XCTAssertEqual(other.headline, T("cross.status.avoid"))
        XCTAssertEqual(other.color, Palette.hitLine, "Querverweis rot")
        XCTAssertGreaterThan(other.hitCount, 0)
        let count = other.hitCount == 1 ? T("bon.hits.one") : T("bon.hits.many", other.hitCount)
        // Lauf 16 (Q3, gewollt): „ · 2 Treffer“ statt „ (2 Treffer)“ – die Klammer brach um.
        XCTAssertEqual(other.countSuffix, " · " + count)
        XCTAssertEqual(CrossCheck.flagged([other], below: none.level).count, 1)
    }

    /// O2, O6, O7: „Alle 10“ fest links mit weicher Kante; Stärke-Stufen ohne rohe Ausrufezeichen; Legende zwei
    /// Zeichen ohne Farbpunkte; dunkle Treffer-Fläche sichtbar.
    @MainActor
    func testLauf15DesignPickerLevelsLegend() {
        XCTAssertTrue(CardLanguagePicker.allMenuLeading)
        XCTAssertGreaterThan(CardLanguagePicker.leadingFadeWidth, 0)
        XCTAssertGreaterThanOrEqual(CardLanguagePicker.fadeWidth, 40)
        for severity in Severity.allCases {
            XCTAssertFalse(severity.levelSymbol.contains("exclamationmark"), severity.levelSymbol)
            XCTAssertTrue(severity.levelSymbol.hasPrefix("\(severity.levelMarks)."), severity.levelSymbol)
            XCTAssertNotNil(UIImage(systemName: severity.levelSymbol), severity.levelSymbol)
        }
        // Lauf 16 (Q5, gewollt): dazu die feste Farb-Zeile.
        // Lauf 24 (AB1, gewollt): drei getrennte Stufen mit den Wörtern der Chips.
        // Lauf 26 (AG1, gewollt): ohne die Farb-Zeile.
        XCTAssertEqual(ReceiptLegend.keys, ["bon.contains", "bon.traces", "bon.possible"])
        let fill = rgb(PaletteValues.hitFill, dark: true)
        XCTAssertGreaterThanOrEqual(contrast(fill, rgb(PaletteValues.paper, dark: true)), 1.25, "Fläche dunkel sichtbar")
        XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.ink, dark: true), fill), 7)
        XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.redInk, dark: true), fill), 4.5)
    }

    /// O8, O9: Begründung ohne Beugungsfehler („Haselnüsse: Teil der Gruppe …“), „Weitere Allergene“ als Karte, Luft
    /// über „Fertig“; Ausschnitt im Foto bleibt in der Zeile und mittig, keine Bildunterschrift bei Fund.
    @MainActor
    func testLauf15DesignReasonAndSpot() throws {
        for language in SpurenfreiTests.lauf10Languages {
            let text = try XCTUnwrap(try lauf10Table(language)["reason.contains"], language)
            XCTAssertTrue(text.contains("%1$@") && text.contains("%2$@"), language)
        }
        let german = try lauf10Table("de")["reason.contains"] ?? ""
        XCTAssertFalse(german.contains("zählt zu"), german)
        XCTAssertTrue(CheckReport.othersInCard)
        XCTAssertGreaterThanOrEqual(CheckResultView.bottomPadding, 56)
        let line = CGRect(x: 0.2, y: 0.5, width: 0.6, height: 0.04)
        let word = CGRect(x: 0.21, y: 0.5, width: 0.08, height: 0.04)
        let zoom = PhotoSpot.zoomRect(line: line, word: word)
        XCTAssertGreaterThanOrEqual(zoom.minX, line.minX - line.height * PhotoSpot.cropLineSide - 0.0001)
        XCTAssertLessThanOrEqual(zoom.maxX, line.maxX + line.height * PhotoSpot.cropLineSide + 0.0001)
        XCTAssertTrue(zoom.contains(CGPoint(x: word.midX, y: word.midY)))
        let centred = PhotoSpot.zoomRect(line: line, word: CGRect(x: 0.46, y: 0.5, width: 0.08, height: 0.04))
        XCTAssertEqual(centred.midX, 0.5, accuracy: 0.001)
        XCTAssertFalse(PhotoSpotView.showsStatus(searching: false, found: true))
        XCTAssertTrue(PhotoSpotView.showsStatus(searching: true, found: false))
        XCTAssertTrue(PhotoSpotView.showsStatus(searching: false, found: false))
    }

    /// O10, O11: „Zuletzt geprüft“ zeigt höchstens zwei Produkte; Schutzplan zeigt eigene Einträge (Kiwi) oder den
    /// Hinweis, und hält ≥ 32 pt Abstand zum Knopf.
    @MainActor
    func testLauf15DesignRecentAndPlan() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let names: [String] = ["Müsli", "Kekse", "Cracker"]
        var checks: [Check] = []
        for (index, name) in names.enumerated() {
            var analysis = label("de", [Ingredient(text: name + "mehl", translation: "")])
            analysis.product = ProductInfo(name: name, brand: "Marke " + name)
            let check = Check(analysis: analysis, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-index) * 86_400)
            checks.append(check)
        }
        XCTAssertEqual(ShieldView.recent(checks).count, ShieldView.recentCount)
        XCTAssertTrue(ShieldView.recent([]).isEmpty)
        XCTAssertTrue(ShieldView.scanCardTeeth)
        let kiwi = AllergyProfile(allergens: [.peanuts], custom: ["Kiwi"], severity: .severe)
        XCTAssertTrue(ShieldPlanView.watchNames(profile: kiwi).contains("Kiwi"))
        XCTAssertFalse(ShieldPlanView.showsCustomHint(profile: kiwi))
        XCTAssertTrue(ShieldPlanView.showsCustomHint(profile: AllergyProfile(allergens: [.peanuts])))
        XCTAssertGreaterThanOrEqual(ShieldPlanView.contentBottom + ShieldPlanView.buttonTop, 32)
        XCTAssertNotEqual(T("plan.watch.custom"), "plan.watch.custom")
        XCTAssertNotEqual(T("home.recent"), "home.recent")
    }

    // MARK: Lauf 16 (Design-Prüfung von Lauf 15)

    /// Lauf 16, Q1 (Sicherheit): Zahl der Begründungszeilen = Trefferzahl; auch jede Spur hat eine eigene Zeile mit
    /// Begründung (vorher „4 Treffer“, aber nur zwei Zeilen).
    @MainActor
    func testLauf16Q1ReasonRowPerHit() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        XCTAssertEqual(verdict.hits.count, 4)
        XCTAssertFalse(verdict.traces.isEmpty)
        let reasons = CheckReport.reasonRows(verdict: verdict, analysis: analysis, profile: severe)
        XCTAssertEqual(reasons.count, verdict.hits.count, "Zeilen = Trefferzahl")
        XCTAssertEqual(reasons.map(\.id), verdict.hits.map(\.id))
        XCTAssertFalse(reasons.contains { $0.id == "read" || $0.id == "zero" })
        for row in reasons {
            XCTAssertFalse((row.detail ?? "").isEmpty, row.label)
        }
        let peanuts = try XCTUnwrap(reasons.first { $0.id == Allergen.peanuts.rawValue })
        XCTAssertEqual(peanuts.detail, T("bon.reason.trace"))
        // Lauf 21 (W1, gewollt): gleiches Wort wie im Abzeichen („Spur“), Schwere über die Farbe.
        XCTAssertEqual(peanuts.value, T("bon.traces"))
        XCTAssertEqual(peanuts.color, Palette.redInk)
        let sesame = try XCTUnwrap(reasons.first { $0.id == Allergen.sesame.rawValue })
        XCTAssertEqual(sesame.detail, T("bon.reason.trace"))

        // Ohne schwere Allergie: Spur-Zeile in Bernstein, ebenfalls mit Begründung.
        let traceOnly = label("de", [Ingredient(text: "Zucker", translation: "")],
                              traces: "Kann Spuren von Erdnüssen enthalten.")
        let mild = AllergyProfile(allergens: [.peanuts], severity: .allergy)
        let mildVerdict = AllergenCheck.verdict(for: traceOnly, profile: mild)
        let mildRows = CheckReport.reasonRows(verdict: mildVerdict, analysis: traceOnly, profile: mild)
        XCTAssertEqual(mildRows.count, mildVerdict.hits.count)
        XCTAssertEqual(mildRows.first?.color, Palette.amberInk)
        XCTAssertEqual(mildRows.first?.detail, T("bon.reason.trace"))

        // Zutat = Allergen („Sesam (12 %)“): Zeile bleibt, kurze Begründung `bon.reason.listed` (Lauf 25, AE5:
        // Wortlaut „gefunden in der Zutatenliste“ wie „gefunden als …“).
        let plain = label("de", [Ingredient(text: "Sesam (12 %)", translation: "")])
        let sesameProfile = AllergyProfile(allergens: [.sesame])
        let plainVerdict = AllergenCheck.verdict(for: plain, profile: sesameProfile)
        let plainRows = CheckReport.reasonRows(verdict: plainVerdict, analysis: plain, profile: sesameProfile)
        XCTAssertEqual(plainRows.count, plainVerdict.hits.count)
        XCTAssertEqual(plainRows.first?.detail, T("bon.reason.listed"))

        // Kein Treffer: keine Begründungszeile.
        let fish = AllergyProfile(allergens: [.fish])
        XCTAssertTrue(CheckReport.reasonRows(verdict: AllergenCheck.verdict(for: analysis, profile: fish),
                                             analysis: analysis, profile: fish).isEmpty)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["bon.reason.trace", "bon.reason.listed", "bon.reason.possible"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
    }

    /// Lauf 16, Q2 (Sicherheit): Produktliste „Kein Treffer – keine Garantie“ mit Info-Zeichen in Schiefer (kein
    /// Minus-Kreis, kein Häkchen, keine Lupe), nie abgeschnitten.
    @MainActor
    func testLauf16Q2NoHitListSaysNoGuarantee() throws {
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(none.level, .nothingFound)
        let line = CheckRow.line(none, theme: AppRecipe.theme)
        XCTAssertEqual(line.text, T("shelf.row.none"))
        XCTAssertEqual(line.color, Palette.blueGrey)
        XCTAssertNotEqual(line.color, Palette.redInk)
        XCTAssertEqual(CheckRow.lineSymbol(none), NoHitMark.symbol)
        XCTAssertEqual(CheckRow.badge(none, theme: AppRecipe.theme).color, Palette.blueGrey)
        let symbols: [String] = [NoHitMark.symbol, NoHitMark.filledSymbol, CheckRow.lineSymbol(none) ?? "",
                                 CheckRow.badge(none, theme: AppRecipe.theme).symbol, VerdictHeader.noHitSymbol,
                                 CrossCheck.symbol(for: none)]
        for symbol in symbols {
            for forbidden in NoHitMark.forbidden { XCTAssertFalse(symbol.contains(forbidden), symbol) }
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        XCTAssertGreaterThanOrEqual(CheckRow.verdictLineLimit, 2)
        let guarantee: [String: String] = ["de": "keine garantie", "en": "no guarantee", "fr": "sans garantie",
                                           "es": "sin garantía", "it": "nessuna garanzia", "pt": "sem garantia",
                                           "nl": "geen garantie", "pl": "bez gwarancji"]
        for (language, word) in guarantee {
            let text = try XCTUnwrap(try lauf10Table(language)["shelf.row.none"], language)
            XCTAssertTrue(text.lowercased().contains(word), "\(language): \(text)")
        }
    }

    /// Lauf 16, Q3: Querverweis „Ich: nicht geeignet · 2 Treffer“ ohne Klammer; Vermerk „Gelesen für Mia“ ohne
    /// zweite Uhrzeit.
    @MainActor
    func testLauf16Q3BannerAndSingleTime() throws {
        let analysis = try demo()
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts, .sesame], severity: .severe))
        let other = CrossCheck.make(person: me, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertGreaterThan(other.hitCount, 0)
        XCTAssertFalse(other.countSuffix.contains("("))
        XCTAssertEqual(other.countSuffix, " · " + other.countText)
        XCTAssertEqual(other.countText, HitSummary.countLine(other.hitCount))
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let empty = CrossCheck.make(person: Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [])),
                                    analysis: clean, theme: AppRecipe.theme)
        XCTAssertEqual(empty.countText, "")
        XCTAssertEqual(empty.countSuffix, "")

        XCTAssertFalse(CheckReport.readNoteShowsTime)
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let time = date.formatted(date: .omitted, time: .shortened)
        let note = ReadNote.label(personName: "Mia", readFor: nil)
        XCTAssertEqual(note, T("readnote.for", "Mia"))
        XCTAssertFalse(note.contains(time), note)
        XCTAssertEqual(ReadNote.label(personName: nil, readFor: nil), T("readnote.me"))
        let stored = ReadFor(label: T("readnote.for", "Mia"), isMe: false, nowFor: T("person.you"))
        XCTAssertEqual(ReadNote.label(personName: nil, readFor: stored),
                       T("readnote.for", "Mia") + " · " + T("readnote.now", T("person.you")))
        // Die Fassung mit Zeit bleibt für andere Stellen.
        XCTAssertTrue(ReadNote.text(personName: "Mia", date: date).contains(time))
    }

    /// Lauf 16, Q4 (Sicherheit): „Weitere Allergene im Produkt“ ist nie zugeklappt.
    @MainActor
    func testLauf16Q4OthersAlwaysVisible() throws {
        XCTAssertFalse(CheckReport.othersCollapsible)
        XCTAssertTrue(CheckReport.othersInCard)
        let analysis = try demo()
        let profile = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        XCTAssertFalse(AllergenCheck.others(in: analysis, profile: profile).isEmpty)
    }

    /// Lauf 16, Q5 (Sicherheit): Legende erklärt die Farben fest (rot = meiden, ocker = Vorsicht); die Muster tragen
    /// die Farbe nach der Stärke der gewählten Person, und diese Farben sind genau die Punkte der Legende.
    @MainActor
    func testLauf16Q5LegendExplainsColours() throws {
        // Lauf 26 (AG1, gewollt): im Bericht keine Farb-Zeile mehr (Form + Wort je Stufe); die Farbtexte und -punkte
        // bleiben für `StageLegend`. Die Muster tragen weiter die Farbe nach der Stärke der Person.
        XCTAssertEqual(ReceiptLegend.rows.count, 1)
        XCTAssertFalse(ReceiptLegend.keys.contains("bon.legend.avoid"))
        XCTAssertEqual(ReceiptLegend.colorLeadKey, "bon.legend.color")
        XCTAssertEqual(ReceiptLegend.dotColors, [Palette.hitLine, Palette.traceLine])
        XCTAssertEqual(ReceiptLegend.sampleTones(tracesMatter: true)[1].underline, ReceiptLegend.dotColors[0])
        XCTAssertEqual(ReceiptLegend.sampleTones(tracesMatter: false)[1].underline, ReceiptLegend.dotColors[1])
        XCTAssertEqual(ReceiptLegend.sampleTones(tracesMatter: false)[0].underline, ReceiptLegend.dotColors[0])
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ReceiptLegend.keys + [ReceiptLegend.colorLeadKey, "bon.legend.avoid", "bon.legend.caution"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
    }

    /// Lauf 16, Q6: Ausschnitt = ganze Zeile; Rahmen reicht bei 12-pt-Zeilen höchstens 3 pt über die Zeile; Foto
    /// in Graustufen.
    @MainActor
    func testLauf16Q6SpotWholeLineNeutralPhoto() {
        let line = CGRect(x: 0.2, y: 0.5, width: 0.6, height: 0.04)
        let word = CGRect(x: 0.21, y: 0.5, width: 0.08, height: 0.04)
        let region = PhotoSpotView.zoomRegion(PhotoSpot.Match(rect: line, text: "Haselnüsse (8 %), Fruchtmischung", word: word))
        XCTAssertFalse(PhotoSpotView.zoomUsesWord)
        XCTAssertLessThanOrEqual(region.minX, line.minX + 0.0001)
        XCTAssertGreaterThanOrEqual(region.maxX, line.maxX - 0.0001)
        let whole = PhotoSpot.zoomRect(line: line, word: nil)
        XCTAssertEqual(region.minX, whole.minX, accuracy: 0.0001)
        XCTAssertEqual(region.width, whole.width, accuracy: 0.0001)

        // Lauf 28 (AK5, gewollt): 2 pt frei um das Wort auf allen Seiten, Linie ganz außen; AL6: 2 pt → 4 pt Reichweite.
        XCTAssertLessThanOrEqual(PhotoSpotView.frameReach(lineHeight: 12), 4 + 0.0001)
        XCTAssertLessThanOrEqual(PhotoSpotView.frameLine, 2)
        XCTAssertEqual(PhotoSpotView.verticalPadding(lineHeight: 12), 2, accuracy: 0.0001)
        XCTAssertEqual(PhotoSpotView.verticalPadding(lineHeight: 100), PhotoSpotView.framePadding, accuracy: 0.0001)
        let box = PhotoSpotView.frameRect(CGRect(x: 0.1, y: 0.5, width: 0.8, height: 0.02), in: CGSize(width: 300, height: 600))
        XCTAssertEqual(box.minY, 300 - 4, accuracy: 0.001)
        XCTAssertEqual(box.height, 12 + 8, accuracy: 0.001)
        XCTAssertEqual(box.minX, 30 - PhotoSpotView.framePadding - PhotoSpotView.frameLine, accuracy: 0.001)
        XCTAssertEqual(PhotoSpotView.photoSaturation, 0, accuracy: 0.0001)
    }

    /// Lauf 16, Q7: Start rund 55 pt kompakter, damit „Zuletzt geprüft“ nicht von der Menüleiste angeschnitten wird.
    @MainActor
    func testLauf16Q7StartFitsRecentRow() {
        XCTAssertEqual(ShieldView.viewfinderHeight, 104)
        XCTAssertGreaterThanOrEqual(ShieldView.lauf16HeightSaved, 50)
        XCTAssertLessThan(ShieldView.startSpacing, 16)
        XCTAssertLessThan(ShieldView.scanCardSpacing, 14)
    }

    /// Lauf 16, Q8: Produktkachel als Beleg mit Zeichen der Art und Rand nach Stärke (nie Grün, kein Buchstabe).
    @MainActor
    func testLauf16Q8TileEdgeBySeverity() throws {
        XCTAssertFalse(CheckRow.tileShowsLetter)
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts], severity: .severe)
        XCTAssertEqual(CheckRow.tileEdge(AllergenCheck.verdict(for: analysis, profile: severe), recheckedLater: nil), Palette.hitLine)
        let traceOnly = label("de", [Ingredient(text: "Zucker", translation: "")], traces: "Kann Spuren von Erdnüssen enthalten.")
        let mild = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        XCTAssertEqual(CheckRow.tileEdge(mild, recheckedLater: nil), Palette.traceLine)
        let hard = AllergenCheck.verdict(for: traceOnly, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(CheckRow.tileEdge(hard, recheckedLater: nil), Palette.hitLine, "Spur bei schwerer Allergie rot")
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(CheckRow.tileEdge(none, recheckedLater: nil), Palette.blueGrey)
        XCTAssertEqual(CheckRow.tileEdge(none, recheckedLater: Date()), CheckRow.olderColor)
        XCTAssertEqual(CheckRow.tileEdge(nil, recheckedLater: nil), Palette.dots)
        for dark in [false, true] {
            for color in [PaletteValues.hitLine, PaletteValues.traceLine, PaletteValues.blueGrey, PaletteValues.dots] {
                let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
                XCTAssertFalse(PackColor.looksGreen(resolved))
            }
        }
        let kinds: [CheckKind] = [.label, .dish, .menu, .other]
        for kind in kinds { XCTAssertNotNil(UIImage(systemName: CheckRow.tileSymbol(kind)), kind.rawValue) }
        XCTAssertNotEqual(CheckRow.tileSymbol(.dish), CheckRow.tileSymbol(.label))
    }

    /// Lauf 16, Q9: Schutzplan sagt „Nüsse“ wie überall; die Schalenfrüchte stehen vollständig darunter; Seite
    /// kompakter, Rollbalken wird gezeigt.
    @MainActor
    func testLauf16Q9PlanNutsNameAndBreakdown() throws {
        let profile = AllergyProfile(allergens: [.peanuts, .nuts, .sesame], severity: .severe)
        let names = ShieldPlanView.watchNames(profile: profile)
        XCTAssertTrue(names.contains(Allergen.nuts.shortTitle))
        if Allergen.nuts.title != Allergen.nuts.shortTitle { XCTAssertFalse(names.contains(Allergen.nuts.title)) }
        let breakdown = try XCTUnwrap(ShieldPlanView.nutsBreakdown(profile: profile, appLanguage: "de"))
        let examples = try XCTUnwrap(CardLanguage.split(CardLanguage.german.label(for: .nuts)).examples)
        XCTAssertTrue(breakdown.contains(examples), breakdown)
        XCTAssertTrue(examples.contains("Mandeln") && examples.contains("Macadamianüsse"), examples)
        XCTAssertFalse(breakdown.contains("…"))
        XCTAssertNil(ShieldPlanView.nutsBreakdown(profile: AllergyProfile(allergens: [.peanuts]), appLanguage: "de"))
        XCTAssertNotNil(ShieldPlanView.nutsBreakdown(profile: profile, appLanguage: "xx"))
        XCTAssertLessThan(ShieldPlanView.sectionSpacing, 20)
        XCTAssertLessThan(ShieldPlanView.stepPadding, 12)
        XCTAssertTrue(ShieldPlanView.flashesScrollIndicator)
        XCTAssertGreaterThanOrEqual(ShieldPlanView.contentBottom + ShieldPlanView.buttonTop, 32)
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertTrue((try lauf10Table(language)["plan.watch.nuts"] ?? "").contains("%@"), language)
        }
    }

    /// Lauf 16, Q16: Kartenvorschau zeigt die Aufschlüsselung wie das Vollbild (gleiche Aufteilung).
    @MainActor
    func testLauf16Q16PreviewShowsBreakdown() throws {
        let nuts = AllergyCardScreen.previewLine(.nuts, appLanguage: "de")
        XCTAssertEqual(nuts.head, "Nüsse")
        let examples = try XCTUnwrap(nuts.examples)
        XCTAssertTrue(examples.contains("Mandeln") && examples.contains("Macadamianüsse"), examples)
        for language in CardLanguage.all {
            for allergen in Allergen.allCases {
                let parts = CardLanguage.split(language.label(for: allergen))
                let line = AllergyCardScreen.previewLine(allergen, appLanguage: language.code)
                XCTAssertEqual(line.head, parts.head, "\(language.code) \(allergen)")
                XCTAssertEqual(line.examples, parts.examples, "\(language.code) \(allergen)")
                XCTAssertEqual(line.head, AllergyCardScreen.previewTerm(allergen, appLanguage: language.code))
            }
        }
        // Lauf 21 (W9, gewollt): Erdnüsse haben jetzt auch eine Unterzeile; ohne Aufschlüsselung bleiben z. B. Eier.
        XCTAssertNotNil(AllergyCardScreen.previewLine(.peanuts, appLanguage: "de").examples)
        XCTAssertNil(AllergyCardScreen.previewLine(.eggs, appLanguage: "de").examples)
        let unknown = AllergyCardScreen.previewLine(.nuts, appLanguage: "xx")
        XCTAssertEqual(unknown.head, Allergen.nuts.shortTitle)
        XCTAssertNil(unknown.examples)
    }

    // MARK: Prüfrunde 29.12., Lauf 17

    /// Lauf 17, R1 (Sicherheit): „Hafer-Kekse“ gibt es nur einmal – Produktliste und Bericht zeigen für dasselbe
    /// Produkt dieselbe Zutatenliste und damit dasselbe Urteil je Person.
    @MainActor
    func testLauf17R1OneOatCookieSample() throws {
        let base = try demo()
        let named = ScreenshotSupport.samples.filter { $0.0 == DemoProducts.oatCookiesName }
        XCTAssertEqual(named.count, 1)
        let sample = try XCTUnwrap(named.first)
        let seeded = ScreenshotSupport.seededAnalysis(base: base, sample: sample)
        let report = CheckResultView.noHitSample(from: base)
        XCTAssertEqual(seeded.product.name, report.product.name)
        XCTAssertEqual(seeded.product.brand, report.product.brand)
        XCTAssertEqual(seeded.ingredients.map(\.text), report.ingredients.map(\.text))
        XCTAssertEqual(seeded.ingredients.map(\.text), DemoProducts.oatCookiesIngredients)
        XCTAssertEqual(seeded.tracesStatement, report.tracesStatement)
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        for profile in [me, mia] {
            let inList = AllergenCheck.verdict(for: seeded, profile: profile)
            let inReport = AllergenCheck.verdict(for: report, profile: profile)
            XCTAssertEqual(inList.level, inReport.level)
            XCTAssertEqual(inList.hits.map(\.id), inReport.hits.map(\.id))
        }
        XCTAssertEqual(AllergenCheck.verdict(for: seeded, profile: mia).level, .nothingFound)
        XCTAssertEqual(VerdictTone.of(AllergenCheck.verdict(for: seeded, profile: me)), .avoid)
    }

    /// Lauf 17, R2 (Sicherheit): Suchwörter nach Allergen gruppiert, jedes gewählte Allergen vertreten, die Kürzung
    /// sichtbar („… und N weitere“), die ganze Liste antippbar.
    @MainActor
    func testLauf17R2SearchedWordsGroupedAndShortenedVisibly() throws {
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let groups = CheckReport.searchedGroups(profile: mia, german: true)
        XCTAssertEqual(groups.map(\.name), mia.allergens.map(\.shortTitle))
        let parts = CheckReport.searchedParts(profile: mia, german: true)
        for group in groups {
            XCTAssertFalse(group.examples.isEmpty, group.name)
            XCTAssertLessThanOrEqual(group.examples.count, 3)
            XCTAssertTrue(parts.main.contains(group.name + " ("), parts.main)
            // Gezeigt + weitere = alle Wörter des Eintrags.
            // Lauf 18 (G7, gewollt): „weitere“ zählt auch die „möglich“-Wörter (Eiweiß, Lecithin) mit.
            let shownKeys = Set(group.examples.map { Matching.key($0) } + [Matching.key(group.name)])
            XCTAssertEqual(group.all.filter { shownKeys.contains(Matching.key($0)) }.count + group.hidden, group.count)
        }
        let hidden = groups.reduce(0) { $0 + $1.hidden }
        XCTAssertGreaterThan(hidden, 0)
        XCTAssertEqual(parts.more, T("bon.searched.more", hidden))
        XCTAssertTrue(try XCTUnwrap(groups.first).all.contains("Molke"), "Molke steht in der ganzen Liste")
        // Viele Allergene: jedes mit mindestens einem Beispiel, sobald die Tabelle eines hat.
        XCTAssertEqual(CheckReport.examplesPerAllergen(count: 3), 3)
        XCTAssertEqual(CheckReport.examplesPerAllergen(count: 10), 1)
        XCTAssertEqual(CheckReport.examplesPerAllergen(count: 0), 0)
        let many = AllergyProfile(allergens: [.milk, .eggs, .peanuts, .nuts, .sesame, .soy, .gluten, .fish, .celery, .mustard],
                                  severity: .allergy)
        for group in CheckReport.searchedGroups(profile: many, german: true)
        where group.all.contains(where: { Matching.key($0) != Matching.key(group.name) }) {
            XCTAssertFalse(group.examples.isEmpty, group.name)
        }
        // Andere App-Sprache: nur „Alle N Suchwörter ansehen“ (keine Beispiele, aber nichts verschwiegen).
        let foreign = CheckReport.searchedParts(profile: mia, german: false)
        XCTAssertEqual(foreign.main, "")
        let foreignHidden = CheckReport.searchedGroups(profile: mia, german: false).reduce(0) { $0 + $1.hidden }
        XCTAssertEqual(foreign.more, T("bon.searched.all", foreignHidden))
        _ = SearchedWordsView(groups: groups)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["bon.searched.more"] ?? "").contains("%d"), language)
            XCTAssertTrue((table["bon.searched.more"] ?? "").hasPrefix("…"), language)
            XCTAssertTrue((table["bon.searched.examples"] ?? "").contains("%@"), language)
        }
    }

    /// Lauf 17, R3 (Sicherheit): Die Stärke gilt für die Person – „Schwer · 4 Allergene“, nicht „Erdnüsse (schwer) +3“.
    @MainActor
    func testLauf17R3SeverityShownForPerson() {
        let me = Person(id: Person.meID, name: "Ich",
                        profile: AllergyProfile(allergens: [.peanuts, .nuts, .sesame], custom: ["Kiwi"], severity: .severe))
        let line = ShieldView.personLine(me)
        XCTAssertEqual(line, T("home.person.severe.many", 4))
        XCTAssertFalse(line.contains(Allergen.peanuts.shortTitle), line)
        let single = Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [.sesame], severity: .severe))
        XCTAssertEqual(ShieldView.personLine(single), T("home.person.severe.one"))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy))
        XCTAssertEqual(ShieldView.personLine(mia), Allergen.milk.shortTitle + " +2")
    }

    /// Lauf 17, R4 (Sicherheit): „keine Garantie“ auch bei Treffern im oberen Bon-Teil, bei „Kein Treffer“ nicht doppelt.
    @MainActor
    func testLauf17R4GuaranteeOnHitReports() throws {
        let me = AllergyProfile(allergens: [.nuts, .sesame], severity: .severe)
        let hit = AllergenCheck.verdict(for: try demo(), profile: me)
        XCTAssertNotEqual(hit.level, .nothingFound)
        XCTAssertTrue(CheckReport.showsHitGuarantee(hit))
        let none = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")]),
                                         profile: AllergyProfile(allergens: [.milk]))
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertFalse(CheckReport.showsHitGuarantee(none))
        for language in SpurenfreiTests.lauf10Languages {
            let text = try lauf10Table(language)["bon.noguarantee"] ?? ""
            XCTAssertFalse(text.isEmpty, language)
            XCTAssertLessThanOrEqual(text.count, 45, language)
        }
    }

    /// Lauf 17, R5: keine Doppelungen bei „Kein Treffer“ – kein „Gelesen für Mia“ unter „Kein Treffer für Mia“, der
    /// Listenkopf nur „Zutatenliste“; der Vermerk bleibt, wenn für eine andere Person gelesen wurde.
    @MainActor
    func testLauf17R5NoRepeatedHeaders() {
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let none = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Haferflocken", translation: "")]), profile: mia)
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(CheckReport.listTitle(verdict: none, profile: mia), T("bon.list.head"))
        XCTAssertFalse(CheckReport.showsReadNote(none, readFor: nil))
        XCTAssertFalse(CheckReport.showsReadNote(none, readFor: ReadFor(label: T("readnote.for", "Mia"), isMe: false, nowFor: nil)))
        XCTAssertTrue(CheckReport.showsReadNote(none, readFor: ReadFor(label: T("readnote.for", "Mia"), isMe: false,
                                                                       nowFor: T("person.you"))))
        let hit = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Milch", translation: "")]), profile: mia)
        XCTAssertFalse(CheckReport.showsReadNote(hit, readFor: ReadFor(label: "x", isMe: false, nowFor: "y")))
    }

    /// Lauf 17, R7: Fundstelle nicht dreifach (kein Streifen), Foto zuerst, darunter Zeile und Begründung.
    @MainActor
    func testLauf17R7SpotOnceWithReason() throws {
        XCTAssertFalse(PhotoSpotView.order.contains(.zoom))
        XCTAssertEqual(PhotoSpotView.order.filter { $0 == .photo }.count, 1)
        XCTAssertLessThan(PhotoSpotView.order.firstIndex(of: .photo) ?? 99, PhotoSpotView.order.firstIndex(of: .reason) ?? 0)
        XCTAssertLessThan(PhotoSpotView.pagePadding, 20)
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.nuts], severity: .severe))
        let nuts = try XCTUnwrap(verdict.hits.first { $0.allergen == .nuts })
        // Lauf 20 (U3, gewollt): kurzer Name wie im Abzeichen („Nüsse“) statt „Schalenfrüchte (Nüsse)“.
        XCTAssertEqual(CheckReport.spotReason(term: "Haselnüsse", verdict: verdict),
                       T("spot.reason", HitList.shortName(nuts), CheckReport.statusWord(nuts.status, tracesMatter: verdict.tracesMatter)))
        XCTAssertNil(CheckReport.spotReason(term: "", verdict: verdict))
        XCTAssertNil(CheckReport.spotReason(term: "Zucker", verdict: verdict))
        XCTAssertNil(SpotRequest(image: UIImage(), term: "x").reason)
    }

    /// Lauf 17, R8: „Vorzeigen“/„Teilen“ der Allergie-Karte stehen fest über der Menüleiste.
    @MainActor
    func testLauf17R8CardActionsPinned() {
        // Lauf 19 (T9, gewollt): keine feste Leiste mehr (dort noch angeschnitten), die Knöpfe stehen über der Karte.
        XCTAssertFalse(AllergyCardScreen.actionsPinned)
        XCTAssertTrue(AllergyCardScreen.actionsAbovePreview)
        XCTAssertGreaterThan(AllergyCardScreen.actionBarVertical, 0)
        XCTAssertGreaterThan(AllergyCardScreen.actionBarFade, 0)
        XCTAssertTrue(AllergyCardScreen.shareBesideShow)
    }

    /// Lauf 17, R16: Schritt 3 im Schutzplan nicht vom Knopf verdeckt – kürzere Unterzeilen, kleinerer Verlauf.
    @MainActor
    func testLauf17R16PlanStepsFitAboveButton() throws {
        XCTAssertLessThan(ShieldPlanView.fadeHeight, 24)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["plan.step1.d", "plan.step2.d", "plan.step3.d"] {
                let text = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertLessThanOrEqual(text.count, ShieldPlanView.stepDetailMaxLength, "\(language): \(key)")
            }
        }
    }

    /// Lauf 17, R18: „Erneut prüfen“ nur einmal (Banner); die Zeile nennt nur das Alter der Prüfung.
    @MainActor
    func testLauf17R18RecheckSaidOnce() throws {
        XCTAssertFalse((try lauf10Table("de")["shelf.row.recheck"] ?? "").lowercased().contains("erneut"))
        XCTAssertFalse((try lauf10Table("en")["shelf.row.recheck"] ?? "").lowercased().contains("again"))
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["shelf.row.recheck"] ?? "").isEmpty, language)
        }
    }

    // MARK: Lauf 18 (Funktion)

    /// Lauf 18, G1: Trennstrich mitten im Wort (auch Zeilenumbruch) ergibt einen Fund; Verneinungen, Ergänzungsstrich
    /// und Ausnahmen bleiben, bisherige Ergebnisse bleiben genau so.
    func testLauf18G1HyphenInsideWord() {
        let sure: [(Allergen, String)] = [
            (.gluten, "Wei-zenmehl"), (.celery, "Sel-lerie"), (.peanuts, "Erd-Nüsse"), (.gluten, "Wei-\nzenmehl"),
            (.celery, "Sel-\nlerie"), (.sesame, "Se-sam"), (.gluten, "Rog-genmehl"), (.molluscs, "Tinten-Fisch")
        ]
        for (allergen, text) in sure { XCTAssertEqual(Detector.find(allergen, in: text)?.sure, true, "\(allergen) \(text)") }
        let none: [(Allergen, String)] = [
            (.nuts, "Erd-Nüsse"), (.gluten, "gluten-free"), (.nuts, "nut-free"), (.milk, "Milk-free"), (.milk, "dairy-free"),
            (.eggs, "egg-free"), (.milk, "Kokos-Milch"), (.milk, "non-dairy"), (.gluten, "gluten-vrij"),
            (.peanuts, "Erd- und Himbeeren"), (.fish, "Tinten-fisch"), (.milk, "oatmilk"), (.milk, "coconutmilk")
        ]
        for (allergen, text) in none { XCTAssertNil(Detector.find(allergen, in: text), "\(allergen) \(text)") }
        // Ein Ergebnis der Fassung wie gelesen bleibt: „buckwheat-noodles“ bleibt „möglich“ (nicht „sicher“ über „noodle“).
        XCTAssertEqual(Detector.find(.gluten, in: "buckwheat-noodles")?.sure, false)
        XCTAssertNil(Detector.joinedWords("Weizenmehl, Zucker"))
        XCTAssertEqual(Detector.joinedWords("Wei-zenmehl"), "Weizenmehl")
        XCTAssertEqual(Detector.joinedWords("gluten-free"), nil)
        // Gruppen ebenso.
        XCTAssertEqual(Detector.customStatus("group:fructose", in: "Frucht-zucker"), .contains)
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "Voll-milchpulver"))
        // Im Urteil: deutsches Etikett ohne englische Fassung.
        let analysis = label("de", [Ingredient(text: "Wei-zenmehl", translation: ""), Ingredient(text: "Sel-lerie", translation: "")])
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.gluten, .celery]))
        XCTAssertEqual(verdict.level, .contains)
        XCTAssertEqual(verdict.hits.count, 2)
    }

    /// Lauf 18, G2: Fruktose kennt Isoglukose sicher und Fruchtsüße, Obstsaft, Dattelsirup, Trockenfrüchte als „möglich“.
    func testLauf18G2FructoseGroup() {
        for text in ["Isoglukose", "isoglucose", "Glukose-Fruktose-Sirup", "glucose-fructose syrup", "Honig", "fruit sugar"] {
            XCTAssertEqual(Detector.customStatus("group:fructose", in: text), .contains, text)
        }
        for text in ["Fruchtsüße", "Fruchtsuesse", "Apfelsaftkonzentrat", "Birnensaft", "Dattelsirup", "Trockenfrüchte",
                     "Rosinen", "apple juice concentrate", "pear juice", "date syrup", "dried fruit", "raisins"] {
            XCTAssertEqual(Detector.customStatus("group:fructose", in: text), .possible, text)
        }
        for text in ["Zucker", "Weizenmehl", "raising agent", "Backtriebmittel"] {
            XCTAssertNil(Detector.customStatus("group:fructose", in: text), text)
        }
        let analysis = label("de", [Ingredient(text: "Haferflocken", translation: ""), Ingredient(text: "Apfelsaftkonzentrat", translation: "")])
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [], custom: ["group:fructose"]))
        XCTAssertNotEqual(verdict.level, .nothingFound)
        XCTAssertEqual(verdict.hits.first?.status, .possible)
        XCTAssertFalse(IntoleranceGroup.group(for: "group:fructose")?.unsure.isEmpty ?? true)
    }

    /// Lauf 18, G4: englische Milchwörter in einem Wort.
    func testLauf18G4CompoundEnglishMilk() {
        for text in ["wholemilk powder", "skimmilk", "skimmedmilk powder", "goatmilk", "goatsmilk", "cowmilk", "sheepmilk",
                     "icecream", "sourcream", "buttermilk"] {
            XCTAssertEqual(Detector.find(.milk, in: text)?.sure, true, text)
        }
        for text in ["oatmilk", "coconutmilk", "soymilk", "almondmilk", "ricemilk"] {
            XCTAssertNil(Detector.find(.milk, in: text), text)
        }
        XCTAssertTrue(Detector.findCustom("group:lactose", in: "wholemilk powder"))
    }

    /// Lauf 18, G5: „Stelle im Foto“ begründet nach dem angetippten Wort, nicht nach der ganzen Zutat.
    func testLauf18G5SpotReasonByWord() throws {
        let analysis = label("de", [Ingredient(text: "Vollmilchschokolade (Zucker, Haselnüsse)", translation: "")])
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.milk, .nuts]))
        let milk = try XCTUnwrap(verdict.hits.first { $0.allergen == .milk })
        let nuts = try XCTUnwrap(verdict.hits.first { $0.allergen == .nuts })
        // Lauf 20 (U3, gewollt): kurzer Name wie im Abzeichen.
        func reason(_ hit: Hit) -> String {
            T("spot.reason", HitList.shortName(hit), CheckReport.statusWord(hit.status, tracesMatter: verdict.tracesMatter))
        }
        XCTAssertEqual(CheckReport.spotReason(term: "Haselnüsse", verdict: verdict), reason(nuts))
        XCTAssertEqual(CheckReport.spotReason(term: "Vollmilchschokolade", verdict: verdict), reason(milk))
        // Ganze Zutat (Übersetzungsansicht): beide Treffer.
        let whole = try XCTUnwrap(CheckReport.spotReason(term: "Vollmilchschokolade (Zucker, Haselnüsse)", verdict: verdict))
        XCTAssertTrue(whole.contains(reason(milk)), whole)
        XCTAssertTrue(whole.contains(reason(nuts)), whole)
        // Rückfall über die Zutat bleibt („Zucker“ steht in der Zutat mit Treffern).
        XCTAssertNotNil(CheckReport.spotReason(term: "Zucker", verdict: verdict))
        XCTAssertNil(CheckReport.spotReason(term: "Salz", verdict: verdict))
    }

    /// Lauf 18, G6: Im übersetzten Spuren-Satz bekommt jedes markierte Wort sein eigenes Originalwort.
    func testLauf18G6TraceWordsKeepOwnOriginal() {
        var analysis = label("it", [Ingredient(text: "zucchero", translation: "Zucker", matchEN: "sugar")],
                             traces: "Può contenere tracce di sesamo e arachidi.")
        analysis.tracesStatement = "Kann Spuren von Sesam und Erdnüssen enthalten."
        let profile = AllergyProfile(allergens: [.sesame, .peanuts])
        let marked = LabelMarking.make(analysis, profile: profile, translated: true).traces.filter { $0.status != nil }
        XCTAssertEqual(marked.first { $0.text == "Sesam" }?.term, "sesamo")
        XCTAssertEqual(marked.first { $0.text == "Erdnüssen" }?.term, "arachidi")
        // Original gezeigt: das Wort selbst.
        let original = LabelMarking.make(analysis, profile: profile, translated: false).traces.filter { $0.status != nil }
        XCTAssertEqual(original.map(\.term), ["sesamo", "arachidi"])
    }

    /// Lauf 18, G7: Die ganze Liste zeigt wirklich alle Suchwörter (auch fremdsprachig, „möglich“, Milch bei Laktose)
    /// und zählt richtig.
    @MainActor
    func testLauf18G7SearchedWordsComplete() throws {
        let profile = AllergyProfile(allergens: [.eggs, .soy, .milk], custom: ["group:lactose", "group:fructose", "Kiwi"],
                                     severity: .allergy)
        let groups = CheckReport.searchedGroups(profile: profile, german: true)
        func keys(_ list: [String]) -> Set<String> { Set(list.map { Matching.key($0) }) }
        let eggs = try XCTUnwrap(groups.first { $0.name == Allergen.eggs.shortTitle })
        XCTAssertTrue(keys(eggs.possible).contains(Matching.key("Eiweiß")))
        XCTAssertTrue(keys(eggs.all).contains(Matching.key("huevo")), "fremdsprachige Wörter")
        let soy = try XCTUnwrap(groups.first { $0.name == Allergen.soy.shortTitle })
        XCTAssertTrue(keys(soy.possible).contains(Matching.key("Lecithin")))
        let milk = try XCTUnwrap(groups.first { $0.name == Allergen.milk.shortTitle })
        XCTAssertTrue(keys(milk.all).contains(Matching.key("Milchschokolade")), "Wortverbindung trotz Ausnahme")
        let lactose = try XCTUnwrap(groups.first { $0.name == IntoleranceGroup.all[0].title })
        XCTAssertTrue(keys(lactose.all).contains(Matching.key("Mozzarella")), "Milch-Wörter zählen bei Laktose mit")
        let fructose = try XCTUnwrap(groups.first { $0.name == T("group.fructose") })
        XCTAssertTrue(keys(fructose.possible).contains(Matching.key("Fruchtsaft")))
        let kiwi = try XCTUnwrap(groups.first { $0.name == "Kiwi" })
        XCTAssertEqual(kiwi.all, ["Kiwi"])
        XCTAssertEqual(kiwi.hidden, 0)
        for group in groups {
            XCTAssertEqual(group.count, group.all.count + group.possible.count, group.name)
            let shownKeys = Set(group.examples.map { Matching.key($0) } + [Matching.key(group.name)])
            XCTAssertEqual(group.all.filter { shownKeys.contains(Matching.key($0)) }.count + group.hidden, group.count, group.name)
        }
        // Die Zahl in der Zeile ist die Summe der nicht gezeigten Wörter.
        let hidden = groups.reduce(0) { $0 + $1.hidden }
        XCTAssertEqual(CheckReport.searchedParts(profile: profile, german: true).more, T("bon.searched.more", hidden))
    }

    /// Lauf 18, G8: Beispiel „Hafer-Kekse“ nicht auf der Merkliste von „Ich“; gemerkt mit Treffer warnt die Zeile.
    @MainActor
    func testLauf18G8SavedListWarnsOnHit() throws {
        XCTAssertNotEqual(DemoProducts.oatCookiesSavedFor, Person.meID)
        let sample = try XCTUnwrap(ScreenshotSupport.samples.first { $0.0 == DemoProducts.oatCookiesName })
        let seeded = ScreenshotSupport.seededAnalysis(base: try demo(), sample: sample)
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        XCTAssertFalse(AllergenCheck.verdict(for: seeded, profile: me).hits.isEmpty)
        XCTAssertTrue(AllergenCheck.verdict(for: seeded, profile: mia).hits.isEmpty)
        XCTAssertTrue(CheckRow.warnsSaved(AllergenCheck.verdict(for: seeded, profile: me), saved: true))
        XCTAssertFalse(CheckRow.warnsSaved(AllergenCheck.verdict(for: seeded, profile: me), saved: false))
        XCTAssertFalse(CheckRow.warnsSaved(AllergenCheck.verdict(for: seeded, profile: mia), saved: true))
        XCTAssertFalse(CheckRow.warnsSaved(nil, saved: true))
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["favorite.nowHit"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 18, G9: Ist die gewählte Person gelb (Spur oder unklar), stehen rote andere Personen trotzdem da.
    @MainActor
    func testLauf18G9CrossCheckOnYellow() {
        let analysis = label("de", [Ingredient(text: "Erdnüsse", translation: "")], traces: "Kann Spuren von Milch enthalten.")
        let red = CrossCheck.make(person: Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.peanuts])),
                                  analysis: analysis, theme: AppRecipe.theme)
        let amber = CrossCheck.make(person: Person(id: "tom", name: "Tom", profile: AllergyProfile(allergens: [.milk])),
                                    analysis: analysis, theme: AppRecipe.theme)
        let clear = CrossCheck.make(person: Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [.fish])),
                                    analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(red.tone, .avoid)
        XCTAssertEqual(amber.tone, .caution)
        let others = [red, amber, clear]
        XCTAssertEqual(CrossCheck.flagged(others, below: .traces).map(\.id), [Person.meID])
        XCTAssertEqual(CrossCheck.flagged(others, below: .unclear).map(\.id), [Person.meID])
        XCTAssertTrue(CrossCheck.flagged(others, below: .contains).isEmpty)
        XCTAssertEqual(CrossCheck.flagged(others, below: .nothingFound).map(\.id), [Person.meID, "tom"])
        // Die gewählte Person (Mia, Milch) ist hier gelb.
        let mia = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.milk], severity: .allergy))
        XCTAssertEqual(VerdictTone.of(mia), .caution)
        XCTAssertEqual(CrossCheck.flagged([red], below: mia.level).count, 1)
    }

    /// Lauf 18, G10: Eine unlesbare Person verdrängt die anderen nicht und wird beim Speichern nicht gelöscht.
    func testLauf18G10UnreadablePersonKept() throws {
        let raw = #"""
        [{"id":"a","name":"Anna","profile":{"allergens":["milk"],"custom":[],"severity":"allergy"}},
         {"id":"x","name":"Neu","profile":{"allergens":["kiwi"],"custom":[],"severity":"allergy"}},
         {"id":"b","name":"Ben","profile":{"allergens":["eggs"],"custom":[],"severity":"severe"}}]
        """#
        let data = Data(raw.utf8)
        let extras = Household.extras(from: data)
        XCTAssertEqual(extras.map(\.id), ["a", "b"])
        XCTAssertEqual(Household.unreadable(in: data).count, 1)
        // Speichern (z. B. Ben umbenannt) behält den unlesbaren Eintrag.
        var changed = extras
        changed[1].name = "Benni"
        let saved = Household.encode(changed, keeping: data)
        XCTAssertEqual(Household.extras(from: saved).map(\.name), ["Anna", "Benni"])
        XCTAssertEqual(Household.unreadable(in: saved).count, 1)
        let list = try XCTUnwrap(try JSONSerialization.jsonObject(with: saved) as? [Any])
        XCTAssertEqual(list.count, 3)
        // Ohne alte Daten wie bisher.
        XCTAssertEqual(Household.extras(from: Household.encode(changed)).count, 2)
        XCTAssertTrue(Household.extras(from: Data()).isEmpty)
        let people = Household.people(answersData: Data(), extrasData: data)
        XCTAssertEqual(people.map(\.id), [Person.meID, "a", "b"])
    }

    // MARK: Prüfrunde 29.12., Lauf 19 (Design)

    /// Lauf 19, T1 (Sicherheit): Die Listenzeile nennt so viele Treffer wie der Bericht – für jedes Beispielprodukt
    /// und beide Personen; weitere Namen nur als sichtbares „+n“.
    @MainActor
    func testLauf19T1ListCountEqualsReport() throws {
        let base = try demo()
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        var analyses = ScreenshotSupport.samples.map { ScreenshotSupport.seededAnalysis(base: base, sample: $0) }
        analyses.append(base)
        analyses.append(CheckResultView.noHitSample(from: base))
        var withHits = 0
        for analysis in analyses {
            for profile in [me, mia] {
                let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
                let line = CheckRow.line(verdict, theme: AppRecipe.theme)
                var listed = 0
                for group in HitList.groups(verdict) {
                    for hit in group.hits.prefix(HitList.maxNames) {
                        XCTAssertTrue(line.text.contains(HitList.shortName(hit)), "\(line.text) – \(hit.title)")
                        listed += 1
                    }
                    let hidden = HitList.hiddenCount(group.hits)
                    if hidden > 0 {
                        XCTAssertTrue(line.text.contains("+" + String(hidden)), line.text)
                        listed += hidden
                    }
                }
                // Zahl in der Liste = Zahl im Bericht (`HitSummary.countLine(verdict.hits.count)`).
                XCTAssertEqual(listed, verdict.hits.count, "\(analysis.product.name): \(line.text)")
                XCTAssertEqual(HitList.listedCount(verdict), verdict.hits.count, analysis.product.name)
                if !verdict.hits.isEmpty { withHits += 1 }
            }
        }
        XCTAssertGreaterThanOrEqual(withHits, 3)
        // Knusper-Müsli für „Ich“: 4 Treffer, die Zeile nennt auch die Spuren (vorher nur „enthalten: Kiwi, Nüsse“).
        let muesli = AllergenCheck.verdict(for: base, profile: me)
        XCTAssertEqual(muesli.hits.count, 4)
        let muesliLine = CheckRow.line(muesli, theme: AppRecipe.theme).text
        XCTAssertTrue(muesliLine.contains(T("summary.traces", HitList.names(muesli.traces))), muesliLine)
        // Hafer-Kekse für „Ich“: Nüsse enthalten und Sesam als Spur.
        let cookies = AllergenCheck.verdict(for: CheckResultView.noHitSample(from: base), profile: me)
        XCTAssertFalse(cookies.traces.isEmpty)
        XCTAssertTrue(CheckRow.line(cookies, theme: AppRecipe.theme).text.contains(Allergen.sesame.shortTitle))
        // Mehr als drei Namen je Stufe: „+n“ statt still gekürzt.
        let five: [Hit] = [Allergen.nuts, .peanuts, .sesame, .milk, .eggs].map {
            Hit(key: $0.rawValue, title: $0.title, status: .contains, reason: "", allergen: $0, fromText: true)
        }
        XCTAssertEqual(HitList.hiddenCount(five), 2)
        XCTAssertTrue(HitList.names(five).hasSuffix(" +2"), HitList.names(five))
        XCTAssertEqual(CheckRow.names(five), HitList.names(five))
        XCTAssertGreaterThanOrEqual(CheckRow.verdictLineLimit, 3)
    }

    /// Lauf 19, T2 (Sicherheit): Die gelesene Zeile unter dem Foto bricht nie ohne „…“ ab; eine offene Klammer wird
    /// mit der nächsten Zeile geschlossen.
    func testLauf19T2ReadLineMarksCuts() {
        let lines = ["Zutaten: Haferflocken, Zucker,", "Haselnüsse (8 %), Fruchtmischung (Erdbeere,",
                     "Himbeere), Sonnenblumenöl.", "Kann Spuren von Erdnüssen enthalten."]
        let text = PhotoSpot.readText(lines: lines, range: 1...1)
        XCTAssertTrue(text.contains("Fruchtmischung (Erdbeere, Himbeere)"), text)
        XCTAssertTrue(text.hasPrefix(PhotoSpot.ellipsis), text)
        XCTAssertFalse(text.hasSuffix(PhotoSpot.ellipsis), text)
        let open = PhotoSpot.readText(lines: ["Haselnüsse, Fruchtmischung (Erdbeere,"], range: 0...0)
        XCTAssertTrue(open.hasSuffix(PhotoSpot.ellipsis), open)
        let middle = PhotoSpot.readText(lines: ["Zutaten.", "Zucker Haselnüsse", "Salz."], range: 1...1)
        XCTAssertFalse(middle.hasPrefix(PhotoSpot.ellipsis), middle)
        XCTAssertTrue(middle.hasSuffix(PhotoSpot.ellipsis), middle)
        XCTAssertEqual(PhotoSpot.readText(lines: ["Haselnüsse."], range: 0...0), "Haselnüsse.")
        XCTAssertEqual(PhotoSpot.readText(lines: [], range: 0...0), "")
        XCTAssertTrue(PhotoSpot.continues("Erdbeere,"))
        XCTAssertTrue(PhotoSpot.continues("Fruchtmischung (Erdbeere"))
        XCTAssertFalse(PhotoSpot.continues("Himbeere)."))
        // Kein Ergebnis endet auf Komma oder offener Klammer ohne „…“.
        for index in lines.indices {
            let shown = PhotoSpot.readText(lines: lines, range: index...index)
            if PhotoSpot.continues(shown.replacingOccurrences(of: PhotoSpot.ellipsis, with: "")) {
                XCTAssertTrue(shown.hasSuffix(PhotoSpot.ellipsis), shown)
            }
        }
    }

    /// Lauf 19, T3 (Sicherheit): Der Kasten „Ich: nicht geeignet · 2 Treffer“ nennt die Treffer mit Namen.
    @MainActor
    func testLauf19T3CrossCheckNamesHits() throws {
        let sample = CheckResultView.noHitSample(from: try demo())
        let me = Person(id: Person.meID, name: "Ich",
                        profile: AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe))
        let cross = CrossCheck.make(person: me, analysis: sample, theme: AppRecipe.theme)
        let verdict = AllergenCheck.verdict(for: sample, profile: me.profile)
        XCTAssertGreaterThan(cross.hitCount, 0)
        XCTAssertEqual(cross.hitCount, verdict.hits.count)
        XCTAssertEqual(cross.hitNames, HitList.text(verdict))
        for hit in verdict.hits {
            XCTAssertTrue(cross.hitNames.contains(HitList.shortName(hit)), cross.hitNames)
        }
        XCTAssertEqual(HitList.listedCount(verdict), cross.hitCount)
        let leo = Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [.fish]))
        XCTAssertTrue(CrossCheck.make(person: leo, analysis: sample, theme: AppRecipe.theme).hitNames.isEmpty)
    }

    /// Lauf 19, T4 (Sicherheit): Listen tragen fest „Keine Garantie“; Kein-Treffer-Zeilen weiterhin dazu.
    @MainActor
    func testLauf19T4ListsShowNoGuarantee() throws {
        XCTAssertTrue(ShieldView.recentShowsGuarantee)
        XCTAssertEqual(ListGuaranteeNote.text, T("bon.noguarantee"))
        // Lauf 23 (Z1, gewollt): die Zeile trägt kein Zeichen mehr (das „i“ steht nur für „Kein Treffer“).
        XCTAssertNil(ListGuaranteeNote.symbol)
        XCTAssertFalse(NoHitMark.hintLinesHaveSymbol)
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["bon.noguarantee"] ?? "").isEmpty, language)
        }
        XCTAssertTrue((try lauf10Table("de")["bon.noguarantee"] ?? "").contains("Garantie"))
        let clean = label("de", [Ingredient(text: "Zucker", translation: "")])
        let none = AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(CheckRow.line(none, theme: AppRecipe.theme).text, T("shelf.row.none"))
        XCTAssertTrue((try lauf10Table("de")["shelf.row.none"] ?? "").contains("Garantie"))
    }

    /// Lauf 19, T5: Spur-Chip in Bernstein ≥ 4,5:1 auch im rosa Kopf (Chip auf Papier), hell und dunkel.
    @MainActor
    func testLauf19T5TraceChipContrast() {
        let style = HitChip.style(.traces, tracesMatter: false)
        XCTAssertEqual(style.fill, Palette.paper)
        XCTAssertEqual(style.text, Palette.amberInk)
        for dark in [false, true] {
            let ink = rgb(PaletteValues.amberInk, dark: dark)
            let paper = rgb(PaletteValues.paper, dark: dark)
            XCTAssertGreaterThanOrEqual(contrast(ink, paper), 4.5, "dunkel: \(dark)")
        }
        // Vorher: Bernstein #9A6200 direkt auf Rosa unter 4,5:1.
        XCTAssertLessThan(contrast(0x9A6200, rgb(PaletteValues.tintAvoid, dark: false)), 4.5)
        // Lauf 26 (AG5, gewollt): Bernstein #845A00 – jetzt auch direkt auf Rosa ≥ 4,5:1.
        XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.amberInk, dark: false), rgb(PaletteValues.tintAvoid, dark: false)), 4.5)
        // Bei schwerer Allergie Rot auf Papier.
        let severe = HitChip.style(.traces, tracesMatter: true)
        XCTAssertEqual(severe.text, Palette.redInk)
        XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.redInk, dark: false), rgb(PaletteValues.paper, dark: false)), 4.5)
    }

    /// Lauf 19, T6: Belegkopf mit Datum und Uhrzeit; Merken-Knopf mit Wort und sichtbarem Zustand.
    @MainActor
    func testLauf19T6HeadDateAndSaveLabel() {
        let date = Date()
        let head = CheckReport.headTime(date, now: date)
        // Lauf 27 (AH3): Datum wie in „Produkte“ (`CheckDate.day`), ohne Uhrzeit – nie nur die Uhrzeit.
        XCTAssertEqual(head, CheckDate.day(date), head)
        XCTAssertNotEqual(head, date.formatted(date: .omitted, time: .shortened))
        XCTAssertNotEqual(FavoriteButton.title(on: true), FavoriteButton.title(on: false))
        XCTAssertEqual(FavoriteButton.symbol(on: true), "star.fill")
        XCTAssertEqual(FavoriteButton.symbol(on: false), "star")
        for language in SpurenfreiTests.lauf10Languages {
            let table = (try? lauf10Table(language)) ?? [:]
            XCTAssertFalse((table["favorite.short.add"] ?? "").isEmpty, language)
            XCTAssertFalse((table["favorite.short.on"] ?? "").isEmpty, language)
            XCTAssertNotEqual(table["favorite.short.add"], table["favorite.short.on"], language)
        }
    }

    /// Lauf 19, T7: Im Bericht nur „Fertig“ unten; „Schließen“ nur ohne Bericht und dann rechts wie überall.
    @MainActor
    func testLauf19T7OneCloseOneSide() {
        XCTAssertFalse(CheckResultView.showsTopClose(usable: true))
        XCTAssertTrue(CheckResultView.showsTopClose(usable: false))
        XCTAssertTrue(CheckResultView.closeOnTrailingSide)
    }

    /// Lauf 19, T8: Kein Verlauf über „Fertig“ (Begründung nie halb verblasst), Endabstand bleibt.
    @MainActor
    func testLauf19T8NoFadeOverDone() {
        // Lauf 22 (Y4, gewollt): ein Verlauf kürzer als eine Zeile – nie eine ganze Begründungszeile halb verblasst.
        // Lauf 23 (Z6, gewollt): eine Zeile hoch; am Listenende bleibt darüber eine ganze Zeile frei.
        XCTAssertGreaterThanOrEqual(CheckResultView.fadeHeight, CheckResultView.bodyLineHeight)
        XCTAssertGreaterThanOrEqual(CheckResultView.endGapAboveFade, CheckResultView.bodyLineHeight)
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
        XCTAssertGreaterThanOrEqual(CheckResultView.bottomPadding, 56)
        XCTAssertLessThan(CheckResultView.barShadowOpacity, 0.2)
    }

    /// Lauf 19, T9: Knöpfe der Karte über der Vorschau, nicht mehr unten an der Menüleiste.
    @MainActor
    func testLauf19T9CardButtonsAbovePreview() {
        XCTAssertTrue(AllergyCardScreen.actionsAbovePreview)
        XCTAssertFalse(AllergyCardScreen.actionsPinned)
        XCTAssertTrue(AllergyCardScreen.shareBesideShow)
    }

    /// Lauf 19, T10: eigene Einträge (Kiwi) in der Vorschau unter derselben Überschrift wie im Vollbild.
    @MainActor
    func testLauf19T10PreviewGroupsCustomLikeFull() throws {
        XCTAssertTrue(AllergyCardScreen.previewGroupsCustom)
        let profile = AllergyProfile(allergens: [.nuts], custom: ["Kiwi"], severity: .severe)
        for language in CardLanguage.all {
            let content = CardContent(profile: profile, language: language)
            XCTAssertEqual(AllergyCardScreen.previewCustomTitle(appLanguage: language.code), content.customTitle, language.code)
        }
        XCTAssertEqual(AllergyCardScreen.previewCustomTitle(appLanguage: "xx"), CardLanguage.english.custom)
        XCTAssertEqual(AllergyCardScreen.previewCustomTitle(appLanguage: "de"), "Außerdem:")
    }

    /// Lauf 19, T11: „+“ fest neben den Personen, die Reihe davor blendet beim Scrollen sichtbar aus.
    @MainActor
    func testLauf19T11PersonRowNotCut() {
        XCTAssertTrue(ShieldView.addButtonPinned)
        XCTAssertGreaterThanOrEqual(ShieldView.personFade, 24)
    }

    /// Lauf 19, T12: Filter mit Filter-Symbol im Kreis und dem Wort „Filter“.
    @MainActor
    func testLauf19T12FilterSymbolClear() throws {
        // Lauf 22 (Y8, gewollt): nur das Symbol neben der Suche; das Wort bleibt als VoiceOver-Name (Text vorhanden).
        // Lauf 28 (AK13, gewollt): das Wort steht wieder sichtbar, klein unter dem Symbol.
        XCTAssertTrue(ShelfView.filterShowsTitle)
        XCTAssertTrue(ShelfView.filterBesideSearch)
        for filter in ShelfFilter.allCases {
            let symbol = ShelfView.filterSymbol(filter)
            XCTAssertTrue(symbol.hasPrefix("line.3.horizontal.decrease.circle"), symbol)
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["shelf.filter"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 19, T19: Schutzplan zählt wie der Fragebogen („3 von 3“), keine Striche daneben.
    @MainActor
    func testLauf19T19PlanCountsLikeQuestionnaire() throws {
        XCTAssertFalse(ShieldPlanView.showsSegments)
        XCTAssertEqual(ShieldPlanView.counterText, T("plan.counter", ShieldPlanView.progressSegments, ShieldPlanView.progressSegments))
        for language in SpurenfreiTests.lauf10Languages {
            let text = try XCTUnwrap(try lauf10Table(language)["plan.counter"], language)
            XCTAssertTrue(text.contains("%1$d") && text.contains("%2$d"), language)
        }
        XCTAssertEqual(try lauf10Table("de")["plan.counter"], "%1$d von %2$d")
    }

    // MARK: Lauf 20 (Design)

    /// Beispiel „Hafer-Kekse“ des Bildes 3-ergebnis-mia-kein-treffer (`DemoProducts`, `-shotNoHit`).
    private func lauf20OatCookies() -> AllergenAnalysis {
        label("de", DemoProducts.oatCookiesIngredients.map { Ingredient(text: $0, translation: "") },
              traces: DemoProducts.oatCookiesTraces)
    }

    /// Lauf 20, U1 (Sicherheit): Der Hinweis „Ich: nicht geeignet“ steht als eigener Block unter Mias Kopfkarte, nicht
    /// in ihr. Hafer-Kekse: für Mia (Milch, Eier, Erdnüsse) kein Treffer, für „Ich“ Haselnüsse (enthalten) und Sesam
    /// (Spur) – zwei Treffer.
    @MainActor
    func testLauf20U1CrossCheckOwnBlock() throws {
        XCTAssertFalse(CheckReport.crossCheckInHead)
        XCTAssertFalse(CheckReport.noHitTopOrder.contains(.crossCheck))
        XCTAssertEqual(CheckReport.receiptOrder, [.head, .others, .list])
        XCTAssertGreaterThan(CheckReport.crossBlockTop, 0)
        let analysis = lauf20OatCookies()
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let miaVerdict = AllergenCheck.verdict(for: analysis, profile: mia)
        XCTAssertEqual(miaVerdict.level, .nothingFound)
        let me = Person(id: Person.meID, name: T("person.me"),
                        profile: AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe))
        let other = CrossCheck.make(person: me, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(other.hitCount, 2)
        XCTAssertEqual(other.tone, .avoid)
        XCTAssertEqual(other.hitNames, T("shelf.row.contains", Allergen.nuts.shortTitle) + " · "
                       + T("summary.traces", Allergen.sesame.shortTitle))
        XCTAssertEqual(CrossCheck.flagged([other], below: miaVerdict.level).count, 1)
        // Mias Urteil bleibt neutral (nie rot, nie grün), der Block ist rot.
        XCTAssertEqual(VerdictTone.of(miaVerdict).headline, Palette.ink)
        XCTAssertNotEqual(VerdictTone.of(miaVerdict).headline, other.color)
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["bon.others.head"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 20, U2 (Sicherheit): In der Produktliste je Stufe eine Zeile mit eigenem Zeichen und der Farbe ihrer
    /// Schwere; die Texte zusammen sind der Text des Berichts (Trefferzahl gleich). Legende mit vier Zeichen.
    @MainActor
    func testLauf20U2StageLinesAndLegend() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        let lines = CheckRow.stageLines(verdict, theme: AppRecipe.theme)
        // Knusper-Müsli Beere: enthalten Kiwi, Nüsse; Spuren Erdnüsse, Sesam.
        XCTAssertEqual(lines.map(\.text), [T("shelf.row.contains", "Kiwi, " + Allergen.nuts.shortTitle),
                                           T("summary.traces", Allergen.peanuts.shortTitle + ", " + Allergen.sesame.shortTitle)])
        XCTAssertEqual(lines.map(\.text).joined(separator: " · "), HitList.text(verdict))
        XCTAssertEqual(HitList.listedCount(verdict), 4)
        XCTAssertEqual(lines.map(\.symbol), [FindingStatus.contains.symbol, FindingStatus.traces.symbol])
        XCTAssertEqual(lines.map(\.color), [Palette.redInk, Palette.redInk], "Spur bei schwerer Allergie rot")
        XCTAssertEqual(lines.first?.weight, .bold)
        // Ohne schwere Allergie: Spur ocker.
        let mild = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let mildLines = CheckRow.stageLines(AllergenCheck.verdict(for: analysis, profile: mild), theme: AppRecipe.theme)
        XCTAssertEqual(mildLines.map(\.color), [Palette.redInk, Palette.amberInk])
        // Nur „möglich“ (Lecithine bei Soja): ocker bzw. rot bei schwerer Allergie. Lauf 22 (Y1): gestrichelter Kreis
        // statt Raute.
        let soy = CheckRow.stageLines(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy])),
                                      theme: AppRecipe.theme)
        XCTAssertEqual(soy.map(\.symbol), [FindingStatus.possible.symbol])
        XCTAssertEqual(soy.first?.color, Palette.amberInk)
        let soySevere = CheckRow.stageLines(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy], severity: .severe)),
                                            theme: AppRecipe.theme)
        XCTAssertEqual(soySevere.first?.color, Palette.redInk)
        // Kein Treffer: eine Zeile, Info-Zeichen, Schiefer, „keine Garantie“.
        let none = CheckRow.stageLines(AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.fish])),
                                       theme: AppRecipe.theme)
        XCTAssertEqual(none, [CheckRow.StageLine(symbol: NoHitMark.symbol, text: T("shelf.row.none"), color: Palette.blueGrey,
                                                 weight: .regular)])
        // Zeichen eindeutig und vorhanden; keine Dreiecke oder runden Fragezeichen mehr.
        // Lauf 28 (AK1): `StageLegend` entfernt; die drei Stufen der gemeinsamen Legende plus „Kein Treffer“.
        let symbols: [String] = ReceiptLegend.stages.map { ReceiptLegend.symbol(for: $0) } + [NoHitMark.symbol]
        XCTAssertEqual(symbols.count, 4)
        // Lauf 22 (Y1, gewollt): Spur und möglich/unklar teilen den gestrichelten Kreis (Wort daneben unterscheidet).
        // Lauf 23 (Z2, gewollt): jede Stufe ihr eigenes Zeichen (möglich = Kreis mit Fragezeichen, nicht gefüllt).
        XCTAssertEqual(Set(symbols).count, 4)
        for symbol in symbols {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
            XCTAssertFalse(symbol.contains("triangle"), symbol)
            XCTAssertNotEqual(symbol, "questionmark.circle.fill")
        }
        // Lauf 21 (W4, gewollt): Legende über der Liste entfernt – die Zeilen sagen es in Worten.
        // Lauf 28 (AK1, gewollt): wieder eine Zeile Legende, nur mit den vorkommenden Zeichen (`ReceiptLegend`).
        XCTAssertTrue(ShelfView.showsStageLegend)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ReceiptLegend.keys { XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) \(key)") }
        }
    }

    /// Lauf 20, U3: Ein Treffer heißt überall „Nüsse“ (Abzeichen, Begründung, Stelle im Foto); das gefundene Wort
    /// „Haselnüsse“ (aus „Haselnüsse (8 %)“) steht im Bericht getrennt als Fundstelle.
    @MainActor
    func testLauf20U3OneNamePerHit() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        let nuts = try XCTUnwrap(verdict.hits.first { $0.allergen == .nuts })
        let short = Allergen.nuts.shortTitle
        XCTAssertEqual(HitChip.title(nuts), short)
        let rows = CheckReport.reasonRows(verdict: verdict, analysis: analysis, profile: severe)
        XCTAssertEqual(rows.count, verdict.hits.count)
        XCTAssertEqual(rows.map(\.label), verdict.hits.map { HitChip.title($0) })
        let nutsRow = try XCTUnwrap(rows.first { $0.id == Allergen.nuts.rawValue })
        XCTAssertEqual(nutsRow.label, short)
        XCTAssertEqual(nutsRow.detail, T("bon.found", "Haselnüsse"))
        XCTAssertFalse((nutsRow.detail ?? "").contains(Allergen.nuts.title))
        XCTAssertNotEqual(nutsRow.label, nutsRow.detail)
        // Stelle im Foto: Titel und Begründung mit „Nüsse“.
        XCTAssertEqual(CheckReport.spotTitle(term: "Haselnüsse", verdict: verdict), short)
        let reason = try XCTUnwrap(CheckReport.spotReason(term: "Haselnüsse", verdict: verdict))
        XCTAssertTrue(reason.contains(short))
        // Lauf 20: In Sprachen, in denen Kurz- und Langname gleich sind (en „Tree nuts“), entfällt diese Prüfung.
        if short != Allergen.nuts.title { XCTAssertFalse(reason.contains(Allergen.nuts.title)) }
        XCTAssertNil(CheckReport.spotTitle(term: "Zucker", verdict: verdict))
        XCTAssertEqual(SpotRequest(image: UIImage(), term: "Haselnüsse", title: short).title, short)
        // „möglich“: Fundstelle mit „Herkunft steht nicht da“, ohne langen Gruppennamen.
        let soyVerdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy]))
        let soy = try XCTUnwrap(soyVerdict.hits.first)
        XCTAssertEqual(CheckReport.detail(for: soy), T("bon.found.possible", AllergenCheck.shownName(soy.source)))
        // Andere Begründungen bleiben ganz (KI-Vermutung).
        let guess = Hit(key: "soy", title: "Soja", status: .possible, reason: "Lecithin", allergen: .soy, fromText: false)
        XCTAssertEqual(CheckReport.detail(for: guess), "Lecithin · " + T("report.fromAI"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["bon.found"] ?? "").contains("%@"), language)
            XCTAssertTrue((table["bon.found.possible"] ?? "").contains("%@"), language)
        }
    }

    /// Lauf 20, U4: Rahmen um das Wort (wenn die Wortlage nur das Wort ist), sonst um die Zeile; Ausschnitt um die
    /// Fundstelle mit Knopf „Ganzes Foto zeigen“; Wort im gelesenen Text hervorgehoben; Begründung größer, oben.
    @MainActor
    func testLauf20U4FrameWordAndCrop() throws {
        let line = CGRect(x: 0.1, y: 0.30, width: 0.8, height: 0.02)
        let word = CGRect(x: 0.1, y: 0.30, width: 0.2, height: 0.02)
        let withWord = PhotoSpot.Match(rect: line, text: "Haselnüsse (8 %), Fruchtmischung (Erdbeere,", word: word)
        XCTAssertEqual(PhotoSpotView.highlightRect(withWord), word)
        XCTAssertEqual(PhotoSpotView.highlightRect(PhotoSpot.Match(rect: line, text: "x", word: nil)), line)
        // Wortlage fast so breit wie die Zeile (0,76 von 0,8 = 95 %) gilt nicht als Wort.
        let wide = PhotoSpot.Match(rect: line, text: "x", word: CGRect(x: 0.1, y: 0.3, width: 0.76, height: 0.02))
        XCTAssertNil(PhotoSpotView.usableWord(wide))
        XCTAssertEqual(PhotoSpotView.highlightRect(wide), line)
        // Ausschnitt: Höhe max(9 × 0,02; 0,35) = 0,35, mittig auf der Zeile (0,31 − 0,175 = 0,135).
        let region = PhotoSpotView.contentRegion(withWord)
        XCTAssertEqual(region.minX, 0, accuracy: 0.0001)
        XCTAssertEqual(region.width, 1, accuracy: 0.0001)
        XCTAssertEqual(region.height, 0.35, accuracy: 0.0001)
        XCTAssertEqual(region.minY, 0.135, accuracy: 0.0001)
        let inside = PhotoSpotView.relative(line, in: region)
        XCTAssertEqual(inside.minY, (0.30 - 0.135) / 0.35, accuracy: 0.0001)
        XCTAssertEqual(inside.height, 0.02 / 0.35, accuracy: 0.0001)
        // Am Rand bleibt der Ausschnitt im Bild.
        let bottom = PhotoSpotView.contentRegion(PhotoSpot.Match(rect: CGRect(x: 0, y: 0.95, width: 0.5, height: 0.02), text: "x"))
        XCTAssertEqual(bottom.maxY, 1, accuracy: 0.0001)
        let top = PhotoSpotView.contentRegion(PhotoSpot.Match(rect: CGRect(x: 0, y: 0.01, width: 0.5, height: 0.02), text: "x"))
        XCTAssertEqual(top.minY, 0, accuracy: 0.0001)
        XCTAssertEqual(PhotoSpotView.relative(line, in: PhotoSpotView.wholeRegion), line)
        // Wort im Text hervorgehoben, Text unverändert.
        let text = "… Haselnüsse (8 %), Fruchtmischung (Erdbeere, Kiwi, Himbeere), …"
        XCTAssertNotNil(PhotoSpotView.highlightRange(in: text, term: "haselnüsse"))
        XCTAssertNil(PhotoSpotView.highlightRange(in: text, term: ""))
        XCTAssertEqual(String(PhotoSpotView.highlighted(text, term: "Haselnüsse").characters), text)
        // Begründung direkt unter dem Foto, vor der gelesenen Zeile, eine Stufe größer.
        let order = PhotoSpotView.order
        XCTAssertEqual(order.firstIndex(of: .reason), (order.firstIndex(of: .photo) ?? -9) + 1)
        XCTAssertLessThan(order.firstIndex(of: .reason) ?? 99, order.firstIndex(of: .readLine) ?? 0)
        XCTAssertEqual(PhotoSpotView.reasonStyle, .body)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertFalse((table["spot.whole"] ?? "").isEmpty, language)
            XCTAssertFalse((table["spot.crop"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 20, U5: Die Restaurantkarte zeigt für „Ich“ nicht „Ich“, sondern neutral „Meine Allergien“.
    @MainActor
    func testLauf20U5CardNameNotMe() throws {
        let me = Person(id: Person.meID, name: T("person.me"), profile: AllergyProfile(allergens: [.nuts]))
        XCTAssertEqual(AllergyCardScreen.cardName(me), T("card.name.me"))
        XCTAssertNotEqual(AllergyCardScreen.cardName(me), T("person.me"))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertEqual(AllergyCardScreen.cardName(mia), "Mia")
        XCTAssertEqual(AllergyCardScreen.cardName(Person(id: "x", name: "  ", profile: AllergyProfile(allergens: []))), T("card.name.me"))
        XCTAssertEqual(try lauf10Table("de")["card.name.me"], "Meine Allergien")
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertFalse((table["card.name.me"] ?? "").isEmpty, language)
            XCTAssertNotEqual(table["card.name.me"], table["person.me"], language)
        }
    }

    /// Lauf 20, U7: Personen-Kapseln: erst voll, dann kompakt (ganzer Name), erst dann scrollend – nie „Mi…“.
    @MainActor
    func testLauf20U7PersonCapsulesWhole() {
        // Lauf 21 (W7, gewollt): Die eigenen Kapseln des Starts sind entfernt (Start nutzt `PersonPicker`, siehe
        // testLauf21W7SharedPersonPicker); die Werte bleiben als Festlegung stehen.
        XCTAssertTrue(ShieldView.usesSharedPicker)
        XCTAssertEqual(ShieldView.capsuleFitOrder, [.full, .compact, .scrolling])
        XCTAssertLessThan(ShieldView.compactFace, ShieldView.personFace)
        XCTAssertLessThan(ShieldView.compactHeight, ShieldView.personHeight)
        XCTAssertGreaterThanOrEqual(ShieldView.compactHeight, 44, "Tippfläche")
        XCTAssertFalse(ShieldView.nameTruncates)
        XCTAssertTrue(ShieldView.addButtonPinned)
    }

    /// Lauf 20, U8: Sprachreihe nur mit ganzen Sprachen („Françai“ nie halb); die gewählte steht immer da.
    @MainActor
    func testLauf20U8WholeLanguageChips() {
        // 90 + 8 + 80 = 178 ≤ 200; + 8 + 85 = 271 > 200 → die ersten beiden.
        XCTAssertEqual(WholeChipsRow.shown(widths: [90, 80, 85, 80], pinned: [false, false, false, false],
                                           available: 200, spacing: 8), [0, 1])
        // Gewählt ist die dritte (85): 85 + 8 + 90 = 183 ≤ 200; + 8 + 80 = 271 > 200 → erste und dritte.
        XCTAssertEqual(WholeChipsRow.shown(widths: [90, 80, 85, 80], pinned: [false, false, true, false],
                                           available: 200, spacing: 8), [0, 2])
        // Zu schmal: die gewählte bleibt trotzdem (wird verkleinert).
        XCTAssertEqual(WholeChipsRow.shown(widths: [90, 80, 85, 80], pinned: [false, false, false, true],
                                           available: 50, spacing: 8), [3])
        // Alles passt: alle.
        XCTAssertEqual(WholeChipsRow.shown(widths: [40, 40, 40], pinned: [true, false, false], available: 400, spacing: 8),
                       [0, 1, 2])
        XCTAssertFalse(CardLanguagePicker.usesFade)
        XCTAssertLessThan(CardLanguagePicker.minimumScale, 1)
        XCTAssertGreaterThanOrEqual(CardLanguagePicker.minimumScale, 0.6)
        XCTAssertTrue(CardLanguagePicker.showsAllMenu)
    }

    /// Lauf 20, U14: Begründungs-Bezeichner halbfett in Tinte (≥ 4,5:1 hell und dunkel), keine farbige Leiste an der
    /// Zutatenliste bei „Kein Treffer“.
    @MainActor
    func testLauf20U14DarkLabelsAndNoBar() {
        XCTAssertEqual(ReceiptLine.labelWeight, .semibold)
        XCTAssertEqual(ReceiptLine.labelColor, Palette.ink)
        for dark in [false, true] {
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.ink, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
            XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.secondaryInk, dark: dark), rgb(PaletteValues.paper, dark: dark)), 4.5)
        }
        // Dunkel: #F3EBE0 auf #312B25 ≈ 11,8:1.
        XCTAssertGreaterThan(contrast(0xF3EBE0, 0x312B25), 11)
        XCTAssertFalse(CheckReport.noHitListBar)
    }

    // MARK: Lauf 21 (Design-Prüfung von Lauf 20: vereinfachen statt hinzufügen)

    /// Lauf 21, W1 (Sicherheit): Abzeichen und Begründungszeile nennen dieselbe Stufe („Spur“, nicht „Spur · schwer“);
    /// die Schwere steht einmal im Kopf; die Begründung verbindet „Nüsse“ mit dem markierten Wort („gefunden als
    /// „Haselnüsse““).
    @MainActor
    func testLauf21W1SameWordChipAndRow() throws {
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let verdict = AllergenCheck.verdict(for: analysis, profile: severe)
        let rows = CheckReport.reasonRows(verdict: verdict, analysis: analysis, profile: severe)
        XCTAssertEqual(rows.count, verdict.hits.count, "Zeilen = Trefferzahl")
        for hit in verdict.hits {
            let row = try XCTUnwrap(rows.first { $0.id == hit.id })
            XCTAssertEqual(row.label, HitChip.title(hit))
            XCTAssertEqual(row.value, HitChip.statusWord(hit.status), "Abzeichen und Zeile gleich: \(row.label)")
            // Farbe nur nach Schwere: bei schwerer Allergie ist auch die Spur rot.
            XCTAssertEqual(row.color, Palette.redInk)
        }
        let peanuts = try XCTUnwrap(rows.first { $0.id == Allergen.peanuts.rawValue })
        XCTAssertEqual(peanuts.value, T("bon.traces"))
        XCTAssertNotEqual(peanuts.value, T("bon.traces.severe"))
        // Schwere einmal im Kopf.
        XCTAssertTrue(CheckReport.showsSevereNote(verdict))
        let reason = try XCTUnwrap(CheckReport.reason(verdict, profile: severe, personName: nil, theme: AppRecipe.theme))
        XCTAssertEqual(reason.components(separatedBy: T("bon.severe.note")).count - 1, 1, reason)
        // Ohne schwere Allergie und beim Urteil „Spuren“ (Satz nennt die Schwere schon) kein Zusatz.
        let mild = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        let mildVerdict = AllergenCheck.verdict(for: analysis, profile: mild)
        XCTAssertFalse(CheckReport.showsSevereNote(mildVerdict))
        XCTAssertFalse((CheckReport.reason(mildVerdict, profile: mild, personName: nil, theme: AppRecipe.theme) ?? "")
            .contains(T("bon.severe.note")))
        let traceOnly = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertTrue(traceOnly.contains.isEmpty)
        if traceOnly.level == .traces { XCTAssertFalse(CheckReport.showsSevereNote(traceOnly)) }
        // Name links, gefundenes Wort in der Begründung – einmal je Treffer.
        let nutsRow = try XCTUnwrap(rows.first { $0.id == Allergen.nuts.rawValue })
        XCTAssertEqual(nutsRow.detail, T("bon.found", "Haselnüsse"))
        XCTAssertTrue((nutsRow.detail ?? "").contains("Haselnüsse"))
        XCTAssertEqual(rows.filter { ($0.detail ?? "").contains("Haselnüsse") }.count, 1)
        XCTAssertEqual(try lauf10Table("de")["bon.found"], "gefunden als „%@“")
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["bon.found"] ?? "").contains("%@"), language)
            XCTAssertTrue((table["bon.found.possible"] ?? "").contains("%@"), language)
            XCTAssertFalse((table["bon.severe.note"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 21, W2 (Sicherheit): Foto ohne Abdunkeln – kein heller Kasten über dem Text, nichts abgedeckt; der rote
    /// Rahmen bleibt ums Wort.
    @MainActor
    func testLauf21W2NoShadeOverPhoto() {
        XCTAssertFalse(PhotoSpotView.shadesPhoto)
        let line = CGRect(x: 0.1, y: 0.30, width: 0.8, height: 0.02)
        let word = CGRect(x: 0.1, y: 0.30, width: 0.2, height: 0.02)
        XCTAssertEqual(PhotoSpotView.highlightRect(PhotoSpot.Match(rect: line, text: "Haselnüsse (8 %)", word: word)), word)
        XCTAssertEqual(PhotoSpotView.photoSaturation, 0)
    }

    /// Lauf 21, W3: Blatt „Stelle im Foto“ so hoch wie der Inhalt (mindestens 320 pt), nicht immer volle Höhe.
    @MainActor
    func testLauf21W3SheetFitsContent() {
        XCTAssertEqual(PhotoSpotView.sheetHeight(contentHeight: 0), PhotoSpotView.minSheetHeight)
        XCTAssertEqual(PhotoSpotView.sheetHeight(contentHeight: 400), 400 + PhotoSpotView.sheetChrome)
        XCTAssertLessThan(PhotoSpotView.sheetHeight(contentHeight: 400), 700, "vorher volle Höhe, halb leer")
        XCTAssertEqual(PhotoSpotView.fittedDetent(contentHeight: 400), .height(400 + PhotoSpotView.sheetChrome))
        XCTAssertGreaterThan(PhotoSpotView.sheetHeight(contentHeight: 600), PhotoSpotView.sheetHeight(contentHeight: 400))
    }

    /// Lauf 21, W4: keine Legende über der Produktliste; „Keine Garantie“ bleibt; die Zeilen tragen die Wörter.
    @MainActor
    func testLauf21W4NoListLegend() throws {
        // Lauf 28 (AK1, gewollt): wieder eine kurze Legende (eine Zeile, nur vorkommende Zeichen); die Wörter bleiben.
        XCTAssertTrue(ShelfView.showsStageLegend)
        XCTAssertFalse(ListGuaranteeNote.text.isEmpty)
        let analysis = try demo()
        let severe = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let lines = CheckRow.stageLines(AllergenCheck.verdict(for: analysis, profile: severe), theme: AppRecipe.theme)
        XCTAssertEqual(lines.map(\.text), [T("shelf.row.contains", "Kiwi, " + Allergen.nuts.shortTitle),
                                           T("summary.traces", Allergen.peanuts.shortTitle + ", " + Allergen.sesame.shortTitle)])
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["shelf.row.contains", "summary.traces", "summary.possible", "shelf.row.none"] {
                let text = table[key] ?? ""
                XCTAssertFalse(text.replacingOccurrences(of: "%@", with: "").trimmingCharacters(in: .whitespaces).isEmpty,
                               "\(language) \(key): Wort in der Zeile")
            }
        }
    }

    /// Lauf 21, W5: Spur-Zeichen ist ein leerer gestrichelter Kreis (kein sonnenartiges Zeichen mit Kern).
    @MainActor
    func testLauf21W5TraceSymbol() {
        let symbol = FindingStatus.traces.symbol
        XCTAssertEqual(symbol, "circle.dashed")
        XCTAssertNotNil(UIImage(systemName: symbol))
        for forbidden in ["inset", "sun", "gear", "triangle"] { XCTAssertFalse(symbol.contains(forbidden), forbidden) }
        // Lauf 22 (Y1): möglich trug dasselbe gestrichelte Zeichen wie die Spur.
        // Lauf 23 (Z2, gewollt): vier Zustände, vier Zeichen (enthalten, Spur, möglich, kein Treffer).
        XCTAssertEqual(Set([FindingStatus.contains.symbol, symbol, FindingStatus.possible.symbol, NoHitMark.symbol]).count, 4)
        XCTAssertNotEqual(FindingStatus.possible.symbol, symbol)
    }

    /// Lauf 21, W6: keine gleichförmigen Vorschau-Kacheln mehr; Trennlinie bündig mit dem Namen.
    @MainActor
    func testLauf21W6NoThumbnails() {
        XCTAssertFalse(CheckRow.showsThumbnail)
        XCTAssertEqual(CheckRow.dividerInset(thumbSize: ShelfView.thumbSize), 0)
    }

    /// Lauf 21, W7: Start nutzt dieselbe Personenauswahl wie die anderen Bildschirme, ohne roten Punkt.
    @MainActor
    func testLauf21W7SharedPersonPicker() {
        XCTAssertTrue(ShieldView.usesSharedPicker)
        XCTAssertFalse(ShieldView.showsSeverityDot)
        XCTAssertGreaterThanOrEqual(ShieldView.addButtonSize, 44, "Tippfläche")
        XCTAssertEqual(PersonPicker.faceSize, 28)
    }

    /// Lauf 21, W8: „Zuletzt geprüft“ zeigt ein ganzes Produkt (keines halb unter der Menüleiste).
    @MainActor
    func testLauf21W8OneRecentEntry() {
        XCTAssertEqual(ShieldView.recentCount, 1)
        XCTAssertTrue(ShieldView.recent([]).isEmpty)
        XCTAssertTrue(ShieldView.showsLastOnStart)
    }

    /// Lauf 21, W9: Erdnüsse, Nüsse und Sesam auf der Karte gleich aufgebaut (Oberbegriff + Unterzeile), in allen
    /// 10 Sprachen; nie gekürzt.
    @MainActor
    func testLauf21W9CardLinesUniform() {
        for language in CardLanguage.all {
            for allergen in [Allergen.peanuts, .nuts, .sesame] {
                let parts = CardLanguage.split(language.label(for: allergen))
                XCTAssertFalse(parts.head.contains("("), "\(language.code) \(allergen)")
                XCTAssertFalse((parts.examples ?? "").isEmpty, "\(language.code) \(allergen): Unterzeile")
            }
            XCTAssertFalse(language.hasEllipsis, language.code)
        }
        XCTAssertEqual(CardLanguage.split(CardLanguage.german.label(for: .peanuts)).head, "Erdnüsse")
        XCTAssertEqual(CardLanguage.split(CardLanguage.german.label(for: .sesame)).head, "Sesam")
        XCTAssertEqual(AllergyCardScreen.previewTerm(.peanuts, appLanguage: "de"), "Erdnüsse")
    }

    /// Lauf 21, W15: Kartenvorschau im Dunkeln mit feinem, gedämpftem Rand (hell bleibt wie bisher).
    @MainActor
    func testLauf21W15DarkCardEdge() {
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.edgeColor(dark: true), AllergyCardScreen.PreviewStyle.borderDark)
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.edgeColor(dark: false), AllergyCardScreen.PreviewStyle.border)
        XCTAssertNotEqual(AllergyCardScreen.PreviewStyle.borderDark, AllergyCardScreen.PreviewStyle.border)
        XCTAssertGreaterThan(AllergyCardScreen.PreviewStyle.borderDarkWidth, 1)
        // Rand sichtbar am hellen Papier (≈ 3:1), aber weicher als Tinte.
        XCTAssertGreaterThan(contrast(0x9C8F7E, 0xFFFCF6), 2.5)
        XCTAssertLessThan(contrast(0x9C8F7E, 0xFFFCF6), contrast(0x2B2420, 0xFFFCF6))
    }

    // MARK: Lauf 22 (Design)

    /// Lauf 22, Y1 (Sicherheit): „möglich“ hat überall dasselbe Zeichen (gestrichelter Kreis wie die Spur), keine
    /// Raute mit Fragezeichen mehr; das Wort „möglich“ steht direkt daneben; Farbe nur nach Schwere.
    @MainActor
    func testLauf22Y1PossibleSymbolUniform() throws {
        let analysis = try demo()
        // Lauf 23 (Z2, gewollt): „möglich“ hat jetzt ein eigenes Zeichen (Kreis mit Fragezeichen), überall dasselbe.
        XCTAssertEqual(FindingStatus.possible.symbol, FindingStatus.possibleSymbol)
        XCTAssertNotEqual(FindingStatus.possible.symbol, FindingStatus.traces.symbol)
        XCTAssertEqual(FindingStatus.traces.symbol, FindingStatus.dashedSymbol)
        XCTAssertNotEqual(FindingStatus.possible.symbol, FindingStatus.contains.symbol)
        XCTAssertNotNil(UIImage(systemName: FindingStatus.possible.symbol))
        let profiles: [AllergyProfile] = [AllergyProfile(allergens: [.soy]),
                                          AllergyProfile(allergens: [.soy], severity: .severe),
                                          AllergyProfile(allergens: [.peanuts]),
                                          AllergyProfile(allergens: [.nuts]),
                                          AllergyProfile(allergens: [.fish])]
        for profile in profiles {
            let verdict = AllergenCheck.verdict(for: analysis, profile: profile)
            var symbols: [String] = [VerdictStyle(verdict, theme: AppRecipe.theme).symbol, CrossCheck.symbol(for: verdict),
                                     CheckRow.badge(verdict, theme: AppRecipe.theme).symbol]
            symbols += [VerdictHeader.symbol(for: verdict), CheckRow.lineSymbol(verdict)].compactMap { $0 }
            symbols += CheckRow.stageLines(verdict, theme: AppRecipe.theme).map(\.symbol)
            for symbol in symbols {
                XCTAssertFalse(FindingStatus.retiredPossibleSymbols.contains(symbol), symbol)
                XCTAssertFalse(symbol.contains("diamond"), symbol)
            }
            if verdict.level == .unclear {
                XCTAssertEqual(VerdictHeader.symbol(for: verdict), FindingStatus.possible.symbol)
                XCTAssertEqual(CrossCheck.symbol(for: verdict), FindingStatus.possible.symbol)
            }
        }
        // Soja (Lecithine): nur „möglich“ – Zeile mit dem Wort „möglich“ neben dem Zeichen, ocker bzw. rot bei schwerer
        // Allergie.
        let soy = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy]))
        let lines = CheckRow.stageLines(soy, theme: AppRecipe.theme)
        XCTAssertFalse(soy.possible.isEmpty)
        XCTAssertEqual(lines.map(\.text), [T("summary.possible", HitList.names(soy.possible))])
        XCTAssertEqual(lines.map(\.symbol), [FindingStatus.possible.symbol])
        XCTAssertEqual(lines.first?.color, Palette.amberInk)
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.soy], severity: .severe))
        XCTAssertEqual(CheckRow.stageLines(severe, theme: AppRecipe.theme).first?.color, Palette.redInk)
        // Chip: Wort „möglich“ im Chip, gestrichelter Rand. Lauf 24 (AB1, gewollt): mit eigenem Stufenzeichen.
        XCTAssertEqual(HitChip.style(.possible, tracesMatter: false).symbol, FindingStatus.possible.symbol)
        XCTAssertFalse(HitChip.statusWord(.possible).isEmpty)
        XCTAssertNotEqual(HitChip.statusWord(.possible), HitChip.statusWord(.traces))
        XCTAssertTrue(HitChip.style(.possible, tracesMatter: false).dashed)
        // Bericht: gestrichelte Markierung für Spur und möglich (wie das Zeichen).
        XCTAssertTrue(FindingStatus.possible.tone(tracesMatter: false).dashed)
        XCTAssertTrue(FindingStatus.traces.tone(tracesMatter: false).dashed)
    }

    /// Lauf 22, Y2 (Sicherheit): Reiter „Prüfen“ und Bezahlseite ohne Schild mit Häkchen.
    @MainActor
    func testLauf22Y2CheckTabSymbolNoApproval() {
        XCTAssertEqual(RootView.tabSymbols.first, RootView.checkSymbol)
        XCTAssertEqual(AppRecipe.paywall.symbol, AppRecipe.paywallSymbol)
        for symbol in [RootView.checkSymbol, AppRecipe.paywallSymbol] {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
            for forbidden in RootView.approvalSymbols { XCTAssertFalse(symbol.contains(forbidden), symbol) }
        }
        XCTAssertEqual(Set(RootView.tabSymbols).count, RootView.tabSymbols.count)
    }

    /// Lauf 22, Y3 (Sicherheit): Blatt „Stelle im Foto“ endet mit „Keine Garantie – Rezepturen ändern sich.“.
    @MainActor
    func testLauf22Y3SpotSheetShowsNoGuarantee() throws {
        let order = PhotoSpotView.order
        XCTAssertEqual(order.last, .guarantee)
        XCTAssertEqual(order.filter { $0 == .guarantee }.count, 1)
        XCTAssertGreaterThan(order.firstIndex(of: .guarantee) ?? -1, order.firstIndex(of: .readLine) ?? 99)
        XCTAssertEqual(ListGuaranteeNote.text, T("bon.noguarantee"))
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["bon.noguarantee"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 22, Y4: kein Zeilenrest hart unter der Fertig-Leiste – kurzer Verlauf (kürzer als eine Zeile) statt
    /// Schatten, Linie bleibt, Endabstand bleibt.
    @MainActor
    func testLauf22Y4SoftEdgeOverDone() {
        XCTAssertGreaterThan(CheckResultView.fadeHeight, 0)
        // Lauf 23 (Z6, gewollt): mindestens eine Zeile hoch (vorher kürzer als eine Zeile).
        XCTAssertGreaterThanOrEqual(CheckResultView.fadeHeight, CheckResultView.bodyLineHeight)
        XCTAssertEqual(CheckResultView.barShadowOpacity, 0)
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
        XCTAssertGreaterThanOrEqual(CheckResultView.bottomPadding, 56)
    }

    /// Lauf 22, Y5: Personen-Karte nennt die Treffer je Stufe in eigener Zeile mit Zeichen und Schwere-Farbe; die
    /// Zeilen zusammen sind genau der bisherige Text (Trefferzahl gleich).
    @MainActor
    func testLauf22Y5CrossCheckStageLines() throws {
        let analysis = lauf20OatCookies()
        let me = Person(id: Person.meID, name: T("person.me"),
                        profile: AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe))
        let other = CrossCheck.make(person: me, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(other.stages.map(\.text), [T("shelf.row.contains", Allergen.nuts.shortTitle),
                                                  T("summary.traces", Allergen.sesame.shortTitle)])
        XCTAssertEqual(other.stages.map(\.symbol), [FindingStatus.contains.symbol, FindingStatus.traces.symbol])
        XCTAssertEqual(other.stages.map(\.color), [Palette.redInk, Palette.redInk], "Spur bei schwerer Allergie rot")
        XCTAssertEqual(other.stages.map(\.text).joined(separator: " · "), other.hitNames)
        XCTAssertFalse(other.showsHeadSymbol)
        // Leichte Allergie: Spur ocker.
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.nuts, .sesame], severity: .allergy))
        let mild = CrossCheck.make(person: mia, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertEqual(mild.stages.last?.color, Palette.amberInk)
        // Ohne Treffer keine Stufen-Zeile, dann bleibt das Zeichen vor dem Urteil.
        let leo = Person(id: "leo", name: "Leo", profile: AllergyProfile(allergens: [.fish]))
        let none = CrossCheck.make(person: leo, analysis: analysis, theme: AppRecipe.theme)
        XCTAssertTrue(none.stages.isEmpty)
        XCTAssertTrue(none.showsHeadSymbol)
    }

    /// Lauf 22, Y6: Suchwort-Beispiele und „… und N weitere“ auf der Schiefer-Tönung in beiden Modi ≥ 4,5:1, 14 pt.
    @MainActor
    func testLauf22Y6SearchedMoreContrast() {
        XCTAssertGreaterThanOrEqual(ReceiptFont.searchedSize, 14)
        for dark in [false, true] {
            let tint = rgb(PaletteValues.tintClear, dark: dark)
            XCTAssertGreaterThanOrEqual(contrast(rgb(ReceiptFont.searchedMoreColorUI, dark: dark), tint), 4.5, "dark \(dark)")
            XCTAssertGreaterThanOrEqual(contrast(rgb(ReceiptFont.searchedColorUI, dark: dark), tint), 4.5, "dark \(dark)")
            // Eine Stufe dunkler als vorher (Mono-Farbe).
            XCTAssertGreaterThan(contrast(rgb(ReceiptFont.searchedColorUI, dark: dark), tint),
                                 contrast(rgb(PaletteValues.mono, dark: dark), tint))
        }
    }

    /// Lauf 22, Y7: jede Zeile der Produktliste mit derselben Zusatzzeile (Datum der letzten Prüfung).
    @MainActor
    func testLauf22Y7UniformMetaLine() throws {
        XCTAssertTrue(ShelfView.rowsShowDate)
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        // Lauf 27 (AH3): Datum im Format des Belegkopfs (`CheckDate.day`, vorher `.abbreviated`).
        let day = CheckDate.day(date)
        XCTAssertEqual(CheckRow.metaLine(count: 1, latest: date), T("shelf.row.date", day))
        XCTAssertEqual(CheckRow.metaLine(count: 7, latest: date), CheckRow.countLine(7, latest: date))
        XCTAssertTrue(CheckRow.metaLine(count: 1, latest: date).contains(day))
        XCTAssertTrue(CheckRow.metaLine(count: 7, latest: date).contains(day))
        // Fällige Zeile: gleiche Zeile, VoiceOver nennt dazu das Alter.
        XCTAssertEqual(CheckRow.metaAccessibility(count: 1, latest: date, due: false), CheckRow.metaLine(count: 1, latest: date))
        XCTAssertTrue(CheckRow.metaAccessibility(count: 1, latest: date, due: true).hasSuffix(T("shelf.row.recheck")))
        for language in SpurenfreiTests.lauf10Languages {
            let text = try XCTUnwrap(try lauf10Table(language)["shelf.row.date"], language)
            XCTAssertTrue(text.contains("%@"), language)
        }
    }

    /// Lauf 22, Y8: Kopfzeile der Produktliste mit Titel und nur einem Knopf; Filter als Symbol neben der Suche.
    @MainActor
    func testLauf22Y8LighterShelfHeader() {
        XCTAssertEqual(ShelfView.toolOrder, [.scan])
        XCTAssertFalse(ShelfView.toolOrder.contains(.menu))
        XCTAssertTrue(ShelfView.filterBesideSearch)
        // Lauf 28 (AK13, gewollt): Wort klein unter dem Symbol, im selben 44-pt-Feld.
        XCTAssertTrue(ShelfView.filterShowsTitle)
        XCTAssertGreaterThanOrEqual(ShelfView.filterButtonSize, 44, "Tippfläche")
        XCTAssertEqual(ShelfView.menuParts, [.filter, .saved, .export])
        XCTAssertEqual(ShelfView.headerOrder, [.title, .search, .people])
    }

    /// Lauf 22, Y16: „Teilen“ so hoch wie „Vorzeigen“.
    @MainActor
    func testLauf22Y16CardButtonsSameHeight() {
        XCTAssertEqual(AllergyCardScreen.shareHeight, AllergyCardScreen.showHeight)
        XCTAssertEqual(AllergyCardScreen.showHeight, 56)
        XCTAssertTrue(AllergyCardScreen.shareBesideShow)
    }

    // MARK: Lauf 23 (Design)

    /// Beispielprodukt aus `ScreenshotSupport.samples` nach Namen, als gelesener Stand.
    @MainActor
    private func lauf23Sample(_ name: String) throws -> (sample: (String, String, Int, [String], String, CheckKind, String),
                                                         analysis: AllergenAnalysis) {
        let named = ScreenshotSupport.samples.filter { $0.0 == name }
        XCTAssertEqual(named.count, 1, name)
        let sample = try XCTUnwrap(named.first)
        return (sample, ScreenshotSupport.seededAnalysis(base: try demo(), sample: sample))
    }

    /// Lauf 23, Z1 (Sicherheit): Das „i“ steht nur für den Status „Kein Treffer“; Hinweiszeilen tragen kein Zeichen,
    /// und kein Treffer-Zeichen gleicht dem Kein-Treffer-Zeichen.
    @MainActor
    func testLauf23Z1NoHitSymbolOwnSign() {
        XCTAssertFalse(NoHitMark.hintLinesHaveSymbol)
        XCTAssertNil(ListGuaranteeNote.symbol)
        XCTAssertEqual(VerdictHeader.noHitSymbol, NoHitMark.symbol)
        for status in [FindingStatus.contains, .traces, .possible] {
            XCTAssertNotEqual(status.symbol, NoHitMark.symbol)
            XCTAssertNotEqual(status.symbol, NoHitMark.filledSymbol)
        }
        let none = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")]),
                                         profile: AllergyProfile(allergens: [.peanuts]))
        XCTAssertEqual(none.level, .nothingFound)
        XCTAssertEqual(CheckRow.lineSymbol(none), NoHitMark.symbol)
        XCTAssertEqual(CrossCheck.symbol(for: none), NoHitMark.symbol)
    }

    /// Lauf 23, Z2 (Sicherheit): enthalten, Spur und möglich haben je ein eigenes, vorhandenes Zeichen; „Pad Thai“
    /// ist in den Beispieldaten ein Gericht und die Liste nennt die Art.
    @MainActor
    func testLauf23Z2ThreeStagesThreeSigns() throws {
        let symbols = [FindingStatus.contains.symbol, FindingStatus.traces.symbol, FindingStatus.possible.symbol]
        XCTAssertEqual(Set(symbols).count, 3)
        for symbol in symbols {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
            XCTAssertFalse(FindingStatus.retiredPossibleSymbols.contains(symbol), symbol)
        }
        XCTAssertEqual(FindingStatus.possible.symbol, FindingStatus.possibleSymbol)
        // Lauf 28 (AK1): Legende ist `ReceiptLegend` (StageLegend entfernt).
        XCTAssertEqual(Set(ReceiptLegend.stages.map { ReceiptLegend.symbol(for: $0) }).count, ReceiptLegend.stages.count)
        // Das Wort bleibt neben dem Zeichen.
        XCTAssertNotEqual(HitChip.statusWord(.possible), HitChip.statusWord(.traces))
        // Pad Thai aus `DemoProducts`: Gericht, in der Zusatzzeile als solches benannt.
        let padThai = try lauf23Sample(DemoProducts.padThaiName)
        XCTAssertEqual(padThai.sample.5, .dish)
        XCTAssertEqual(padThai.analysis.kind, DemoProducts.padThaiKind)
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        let dishLine = CheckRow.metaLine(count: 1, latest: date, kind: .dish)
        XCTAssertTrue(dishLine.hasPrefix(T("check.unnamed.dish")), dishLine)
        // Lauf 27 (AH3): Datum im Format des Belegkopfs.
        XCTAssertTrue(dishLine.contains(CheckDate.day(date)), dishLine)
        XCTAssertTrue(CheckRow.metaLine(count: 1, latest: date, kind: .menu).hasPrefix(T("check.unnamed.menu")))
        XCTAssertEqual(CheckRow.metaLine(count: 1, latest: date, kind: .label), CheckRow.metaLine(count: 1, latest: date))
        XCTAssertNil(CheckRow.kindName(.label))
        XCTAssertNil(CheckRow.kindName(.other))
        // Ein Gericht ergibt nie „Kein Treffer“.
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        XCTAssertNotEqual(AllergenCheck.verdict(for: padThai.analysis, profile: me).level, .nothingFound)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertFalse((table["check.unnamed.dish"] ?? "").isEmpty, language)
            XCTAssertFalse((table["check.unnamed.menu"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 23, Z3 (Sicherheit): Die Beispiel-Produktliste enthält ein Produkt ohne Treffer; seine Zeile heißt „Kein
    /// Treffer – keine Garantie“ in Schiefer (nie Grün), Trefferzahl 0 in Liste und Bericht, im ersten Bildschirm.
    @MainActor
    func testLauf23Z3ShelfShowsNoHitRow() throws {
        let noHit = try lauf23Sample(DemoProducts.noHitName)
        XCTAssertEqual(noHit.sample.5, .label)
        XCTAssertEqual(noHit.analysis.ingredients.map(\.text), DemoProducts.noHitIngredients)
        let me = AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)
        let mia = AllergyProfile(allergens: [.milk, .eggs, .peanuts], severity: .allergy)
        for profile in [me, mia] {
            let verdict = AllergenCheck.verdict(for: noHit.analysis, profile: profile, appLanguage: "de")
            XCTAssertEqual(verdict.level, .nothingFound)
            XCTAssertEqual(verdict.hits.count, 0)
            XCTAssertEqual(HitList.listedCount(verdict), verdict.hits.count)
            XCTAssertEqual(VerdictTone.of(verdict), .clear)
            XCTAssertEqual(CheckRow.stageLines(verdict, theme: AppRecipe.theme),
                           [CheckRow.StageLine(symbol: NoHitMark.symbol, text: T("shelf.row.none"), color: Palette.blueGrey,
                                               weight: .regular)])
        }
        // Unter den fünf neuesten Beispielen (erster Bildschirm von „Produkte“).
        let newest: [String] = ScreenshotSupport.samples.sorted { $0.2 < $1.2 }.prefix(5).map { $0.0 }
        XCTAssertTrue(newest.contains(DemoProducts.noHitName), newest.joined(separator: ", "))
        // Mindestens drei Beispiele mit Treffern bleiben (Trefferzahl-Tests aus Lauf 19).
        let base = try demo()
        let withHits = ScreenshotSupport.samples.filter { sample in
            !AllergenCheck.verdict(for: ScreenshotSupport.seededAnalysis(base: base, sample: sample), profile: me).hits.isEmpty
        }
        XCTAssertGreaterThanOrEqual(withHits.count, 3)
    }

    /// Lauf 23, Z4: Treffer-Namen in Kärtchen und Begründungsliste in einem Schriftbild (SF Pro, gleiche Größe, gleiche
    /// Stärke je Befund).
    @MainActor
    func testLauf23Z4OneTypefaceForHitNames() {
        XCTAssertEqual(ReceiptLine.labelDesign, Font.Design.default)
        XCTAssertEqual(ReceiptLine.labelFontSize, HitChip.nameSize)
        for severe in [false, true] {
            for status in [FindingStatus.contains, .traces, .possible] {
                XCTAssertEqual(ReceiptLine.nameWeight(for: status, tracesMatter: severe),
                               HitChip.style(status, tracesMatter: severe).weight)
            }
        }
        XCTAssertEqual(ReceiptLine.nameWeight(for: .contains, tracesMatter: false), .bold)
    }

    /// Lauf 23, Z5: Stern überall gleich – rechts neben der Personenwahl, nie in der Titelleiste, Tippfläche ≥ 44 pt.
    @MainActor
    func testLauf23Z5StarInPersonRow() {
        XCTAssertTrue(FavoriteButton.inPersonRow)
        XCTAssertFalse(FavoriteButton.inToolbar)
        XCTAssertGreaterThanOrEqual(FavoriteButton.tapHeight, 44)
        XCTAssertNotEqual(FavoriteButton.symbol(on: true), FavoriteButton.symbol(on: false))
    }

    /// Lauf 23, Z6: über „Fertig“ ein Verlauf von mindestens einer Zeile; am Listenende eine ganze Zeile Luft darüber.
    @MainActor
    func testLauf23Z6ListEndClearOfDoneBar() {
        // Lauf 27 (AH1): der Verlauf wird nicht mehr gezeichnet (`barFade` = 0); `fadeHeight` ist nur noch die
        // Kantenzone für „Weitere Begründungen ↓“.
        XCTAssertEqual(CheckResultView.barFade, 0)
        XCTAssertGreaterThanOrEqual(CheckResultView.fadeHeight, CheckResultView.bodyLineHeight)
        XCTAssertGreaterThanOrEqual(CheckResultView.endGapAboveFade, CheckResultView.bodyLineHeight)
        XCTAssertEqual(CheckResultView.endGapAboveFade, CheckResultView.bottomPadding - CheckResultView.fadeHeight)
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
    }

    /// Lauf 23, Z7: „Neuer Beleg“ ohne „Für: …“ (die Personenwahl reicht); „Zuletzt geprüft“ mit Datum.
    @MainActor
    func testLauf23Z7StartWithoutForLabel() {
        XCTAssertFalse(ShieldView.scanCardShowsPerson)
        XCTAssertTrue(ShieldView.recentShowsDate)
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        // Lauf 27 (AH3): Datum im Format des Belegkopfs (`CheckDate.day`).
        XCTAssertTrue(CheckRow.metaLine(count: 1, latest: date).contains(CheckDate.day(date)))
    }

    /// Lauf 23, Z12: „3 von 3“ mittig auf der Höhe des Fragebogen-Zählers; der Mehrbedarf ist an Abständen ausgeglichen.
    @MainActor
    func testLauf23Z12CenteredCounter() {
        XCTAssertTrue(ShieldPlanView.progressCentered)
        XCTAssertEqual(ShieldPlanView.topPadding, 12)
        XCTAssertEqual(ShieldPlanView.progressRowHeight, 40)
        let extra = (ShieldPlanView.topPadding + ShieldPlanView.progressRowHeight) - (8 + 20)
        let saved = (14 - ShieldPlanView.sectionSpacing) * 5 + (8 - ShieldPlanView.stepPadding) * 2 * 3
        XCTAssertLessThanOrEqual(extra - saved, 4)
        XCTAssertEqual(ShieldPlanView.counterText, T("plan.counter", ShieldPlanView.progressSegments, ShieldPlanView.progressSegments))
    }

    /// Lauf 23, Z16: Karte im Dunkelmodus gedämpft (dunkler als das helle Papier, Schrift ≥ 4,5:1); Vollbild zeigt,
    /// wessen Karte es ist (Gesicht, bei anderen Personen der Name wie auf der Vorschau).
    @MainActor
    func testLauf23Z16DimCardAndOwner() {
        let dark = AllergyCardScreen.PreviewStyle.backgroundDarkHex
        XCTAssertNotEqual(AllergyCardScreen.PreviewStyle.paper(dark: true), AllergyCardScreen.PreviewStyle.paper(dark: false))
        XCTAssertLessThan(luminance(dark), luminance(0xFFFCF6))
        for ink: UInt32 in [0x2B2420, 0x5E584F, 0x8E1823] {
            XCTAssertGreaterThanOrEqual(contrast(ink, dark), 4.5, String(ink, radix: 16))
        }
        XCTAssertTrue(FullCardView.showsOwnerFace)
        XCTAssertGreaterThanOrEqual(FullCardView.ownerFaceSize, 28)
        let me = Person(id: Person.meID, name: T("person.me"), profile: AllergyProfile(allergens: [.nuts]))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertNil(FullCardView.shownName(for: me))
        XCTAssertEqual(FullCardView.shownName(for: mia), AllergyCardScreen.cardName(mia))
    }

    /// Lauf 23, Z17: Warnfeld der Vorschau direkt unter dem Namen (nicht mehr am Ende unter der Menüleiste).
    @MainActor
    func testLauf23Z17WarningOnTopOfPreview() {
        let order = AllergyCardScreen.previewOrder
        XCTAssertEqual(order.first, .name)
        XCTAssertEqual(order.firstIndex(of: .warning), 1)
        XCTAssertLessThan(order.firstIndex(of: .warning) ?? 99, order.firstIndex(of: .allergens) ?? -1)
        XCTAssertEqual(Set(order.map(\.rawValue)).count, order.count)
    }

    // MARK: Lauf 24 (Design)

    /// Lauf 24, AB1 (Sicherheit): ein Zeichensatz je Stufe – Chip, Legende, Liste und Querverweis nutzen
    /// `FindingStatus.symbol`; die Legende hat drei getrennte Einträge statt „Spur oder möglich“.
    @MainActor
    func testLauf24AB1OneSymbolSetPerStage() throws {
        XCTAssertEqual(ReceiptLegend.stages, [.contains, .traces, .possible])
        XCTAssertEqual(Set(ReceiptLegend.stages.map(\.symbol)).count, 3, "drei Stufen, drei Zeichen")
        for status in FindingStatus.allCases {
            XCTAssertEqual(ReceiptLegend.symbol(for: status), status.symbol)
            XCTAssertNotNil(UIImage(systemName: status.symbol), status.symbol)
            for severe in [false, true] {
                XCTAssertEqual(HitChip.style(status, tracesMatter: severe).symbol, status.symbol)
            }
        }
        // Legende: dieselben Wörter wie die Chips, je Stufe ein Eintrag.
        XCTAssertEqual(ReceiptLegend.rows[0].count, ReceiptLegend.stages.count)
        for (index, status) in ReceiptLegend.stages.enumerated() {
            XCTAssertEqual(T(ReceiptLegend.rows[0][index]), HitChip.statusWord(status))
            XCTAssertEqual(T(ReceiptLegend.rows[0][index]), CheckReport.statusWord(status, tracesMatter: false))
        }
        XCTAssertFalse(ReceiptLegend.keys.contains("bon.legend.dashed"))
        XCTAssertNotEqual(ReceiptLegend.sampleTones(tracesMatter: false)[1], ReceiptLegend.sampleTones(tracesMatter: false)[0])
        // Kopf und Querverweis: eine Funktion; Liste: Zeichen der Stufe.
        let analysis = try demo()
        let clean = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Salz", translation: "")])
        let verdicts = [
            AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts, .peanuts, .sesame], custom: ["Kiwi"], severity: .severe)),
            AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy)),
            AllergenCheck.verdict(for: clean, profile: AllergyProfile(allergens: [.peanuts]))
        ]
        for verdict in verdicts {
            XCTAssertEqual(VerdictHeader.symbol(for: verdict), CrossCheck.symbol(for: verdict))
            for stage in HitList.stages(verdict) {
                XCTAssertEqual(stage.symbol, stage.status.symbol)
            }
        }
    }

    /// Lauf 24, AB2 (Sicherheit): liegen Begründungen unter der Kante, zeigt der Bericht „n weitere Begründungen ↓“.
    /// Gemessen (Bild 3-ergebnis-mia, Lauf 23): zweite Begründung endet y ≈ 815, Leiste bei y 786, Verlauf 24 pt.
    @MainActor
    func testLauf24AB2HiddenReasonsHint() throws {
        // Lauf 24 (Korrektur): Mit 24 pt Verlauf liegt die lesbare Kante bei 762; die erste Zeile (bis 767) reicht in
        // den Verlauf und zählt vorsichtshalber mit (wie unten bei 770) – also 2.
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [767, 815], visibleBottom: 786, fade: CheckResultView.fadeHeight),
                       CheckResultView.fadeHeight > 19 ? 2 : 1)
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [755, 815], visibleBottom: 786, fade: 24), 1)
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [700, 790, 820], visibleBottom: 786, fade: 24), 2)
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [500, 600], visibleBottom: 786, fade: 24), 0)
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [], visibleBottom: 786, fade: 24), 0)
        // Eine Zeile, die in den Verlauf reicht, gilt als nicht sichtbar.
        XCTAssertEqual(ReasonEdgeHint.hiddenCount(bottoms: [770], visibleBottom: 786, fade: 24), 1)
        // Lauf 25 (AE2): der Hinweis nennt keine Zahl mehr (halb sichtbare Zeilen zählen mit, die Zahl wirkte falsch);
        // ein Text für jede Anzahl, mit Pfeil.
        XCTAssertEqual(ReasonEdgeHint.text, T("bon.reasons.more"))
        XCTAssertFalse(ReasonEdgeHint.text.contains("3"))
        XCTAssertNotEqual(CheckReport.reasonsID, CheckReport.ingredientsID)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["bon.reasons.more"] ?? "").contains("↓"), "\(language): bon.reasons.more")
            XCTAssertFalse((table["bon.reasons.more"] ?? "").contains("%d"), language)
            XCTAssertFalse((table["bon.reasons.more.hint"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 24, AB3 (Sicherheit): im Blatt „Stelle im Foto“ steht unter dem Titel „gefunden als „Haselnüsse““.
    @MainActor
    func testLauf24AB3FoundLineInSpotSheet() {
        let line = PhotoSpotView.foundLine(title: Allergen.nuts.shortTitle, term: "Haselnüsse")
        XCTAssertEqual(line, T("bon.found", "Haselnüsse"))
        XCTAssertTrue(line?.contains("Haselnüsse") ?? false)
        XCTAssertNil(PhotoSpotView.foundLine(title: nil, term: "Haselnüsse"), "ohne Oberbegriff steht das Wort schon im Titel")
        XCTAssertNil(PhotoSpotView.foundLine(title: "Kiwi", term: "kiwi"), "nicht dasselbe Wort zweimal")
        XCTAssertNil(PhotoSpotView.foundLine(title: "Kiwi", term: "  "))
    }

    /// Lauf 24, AB4: ein Name für die Karte – überall „Allergie-Karte“ (in jeder Sprache derselbe Name in Menü,
    /// Start, Schutzplan, Vorschau und leerer Karte); kein „Notfall-Karte“ mehr.
    @MainActor
    func testLauf24AB4OneCardName() throws {
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let name = try XCTUnwrap(table["tab.card"]).lowercased()
            XCTAssertTrue((table["card.preview"] ?? "").lowercased().hasPrefix(name), language)
            XCTAssertTrue((table["plan.step3"] ?? "").lowercased().contains(name), language)
            XCTAssertTrue((table["card.empty.body"] ?? "").lowercased().contains(name), language)
            XCTAssertEqual(table["home.row.card"], table["result.card"], language)
        }
        XCTAssertFalse(try lauf10Table("de").values.contains { $0.contains("Notfall-Karte") })
        XCTAssertFalse(try lauf10Table("en").values.contains { $0.lowercased().contains("emergency card") })
    }

    /// Lauf 24, AB5: Kopfleiste des Berichts im Papierton der Seite, in Ruhe ohne Fläche und Kante.
    @MainActor
    func testLauf24AB5HeaderInPaperTone() {
        XCTAssertEqual(CheckResultView.headerBackground, Palette.linen)
        XCTAssertEqual(CheckResultView.headerBackground, CheckResultView.barBackground)
        // Lauf 26 (AG3, gewollt): immer deckend, mit eigener feiner Linie (`headerLine`).
        XCTAssertEqual(CheckResultView.headerVisibility, .visible)
    }

    /// Lauf 24, AB6: Blatt „Stelle im Foto“ ohne leeren Fuß. Gemessen (Lauf 23): 69 pt über dem Inhalt, 64 pt leer
    /// unter dem Inhalt bei 100 pt Zuschlag.
    @MainActor
    func testLauf24AB6SheetWithoutEmptyFoot() {
        XCTAssertEqual(PhotoSpotView.sheetChrome, 72)
        XCTAssertGreaterThanOrEqual(PhotoSpotView.sheetChrome, PhotoSpotView.measuredTopChrome, "Inhalt passt ganz")
        let emptyFoot = 64 - (100 - PhotoSpotView.sheetChrome)
        XCTAssertLessThanOrEqual(emptyFoot, 40)
        XCTAssertEqual(PhotoSpotView.sheetHeight(contentHeight: 400), 472)
    }

    /// Lauf 24, AB16: „Außerdem:“ (y 803–815, Menüleiste ab y 810) läuft im Verlauf aus statt angeschnitten; am Ende
    /// bleibt über dem Verlauf eine Zeile frei.
    @MainActor
    func testLauf24AB16CardEdgeFade() {
        // Lauf 27 (AH15): kein Verlauf mehr (wie über „Fertig“); die Karte endet ganz über der Menüleiste.
        XCTAssertEqual(AllergyCardScreen.edgeFade, CheckResultView.barFade)
        XCTAssertLessThanOrEqual(AllergyCardScreen.measuredCardEnd - AllergyCardScreen.savedLauf27,
                                 AllergyCardScreen.tabBarTop - AllergyCardScreen.cardGapToTabBar)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.endGapAboveFade, 20)
    }

    // MARK: Lauf 25 (Design)

    /// Lauf 25, AE1 (Sicherheit): der Hinweis auf weitere Begründungen steht in der Leiste unter dem Inhalt (eigener
    /// Knopf `ReasonMoreButton`), nicht mehr schwebend über dem Text. Der Modifier meldet nur „es gibt mehr“.
    @MainActor
    func testLauf25AE1HintLivesInBar() {
        let fade = CheckResultView.fadeHeight
        let edge: CGFloat = 786
        // Gleiche Regel wie `hiddenCount`: mehr, sobald eine Unterkante unter der lesbaren Kante (edge − fade) liegt.
        let cases: [[CGFloat]] = [[edge - fade - 1], [edge - fade + 1], [], [edge + 30, edge - 200]]
        for bottoms in cases {
            XCTAssertEqual(ReasonEdgeHint.hasMore(bottoms: bottoms, visibleBottom: edge, fade: fade),
                           ReasonEdgeHint.hiddenCount(bottoms: bottoms, visibleBottom: edge, fade: fade) > 0, "\(bottoms)")
        }
        XCTAssertFalse(ReasonEdgeHint.hasMore(bottoms: [edge - fade - 1], visibleBottom: edge, fade: fade))
        XCTAssertTrue(ReasonEdgeHint.hasMore(bottoms: [edge - fade + 1], visibleBottom: edge, fade: fade))
        // Knopf in der Leiste: gut antippbar, aber flacher als der Fertig-Knopf darunter.
        XCTAssertGreaterThanOrEqual(ReasonEdgeHint.buttonHeight, 28)
        XCTAssertLessThan(ReasonEdgeHint.buttonHeight, 44)
    }

    /// Lauf 25, AE2 (Sicherheit): keine Zahl im Hinweis. Bild 3-ergebnis-mia: eine Begründung halb sichtbar (Unterkante
    /// unter der lesbaren Kante), eine ganz darunter – der Hinweis steht, sagt aber nicht „2 weitere“.
    @MainActor
    func testLauf25AE2NeutralHintWithoutNumber() throws {
        let fade = CheckResultView.fadeHeight
        let edge: CGFloat = 786
        let halfVisible = edge - fade / 2
        let hidden = edge + 30
        XCTAssertTrue(ReasonEdgeHint.hasMore(bottoms: [halfVisible, hidden], visibleBottom: edge, fade: fade))
        XCTAssertEqual(ReasonEdgeHint.text, T("bon.reasons.more"))
        XCTAssertFalse(ReasonEdgeHint.text.contains { $0.isNumber }, ReasonEdgeHint.text)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let text = try XCTUnwrap(table["bon.reasons.more"], language)
            XCTAssertTrue(text.contains("↓"), language)
            XCTAssertFalse(text.contains { $0.isNumber }, "\(language): \(text)")
            XCTAssertFalse(text.contains("%"), language)
            // Die alten Texte mit Zahl sind entfernt.
            XCTAssertNil(table["bon.reasons.more.one"], language)
            XCTAssertNil(table["bon.reasons.more.many"], language)
        }
    }

    /// Lauf 25, AE3: Produktname im Belegkopf nie gekürzt; eine Uhrzeit je Prüfung (Bericht vor dem Sichern =
    /// gespeicherte Prüfung); Bildschirmfotos fest 9:41, Beispielprüfungen davor.
    @MainActor
    func testLauf25AE3FullNameAndOneTime() throws {
        XCTAssertNil(CheckReport.headTitleLineLimit)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let opened = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 29, hour: 10, minute: 39, second: 12)))
        XCTAssertEqual(CheckResultView.checkTime(openedAt: opened, screenshots: false, calendar: calendar), opened)
        let shot = CheckResultView.checkTime(openedAt: opened, screenshots: true, calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: shot)
        XCTAssertEqual(parts.hour, CheckResultView.screenshotHour)
        XCTAssertEqual(parts.minute, CheckResultView.screenshotMinute)
        XCTAssertTrue(calendar.isDate(shot, inSameDayAs: opened))
        // Beispielprüfungen liegen vor der Prüfung im Bericht (Reihenfolge für `ShelfInsights.previous`).
        XCTAssertLessThan(CheckResultView.seedTime(now: opened, calendar: calendar), shot)
        XCTAssertTrue(calendar.isDate(CheckResultView.seedTime(now: opened, calendar: calendar), inSameDayAs: opened))
        // Gespeichert wird genau die Zeit, die der Bericht schon zeigt.
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.nuts]))
        let saved = try XCTUnwrap(CheckResultView.checkToSave(existing: nil, analysis: try demo(), photo: nil,
                                                              readFor: me, date: shot))
        XCTAssertEqual(saved.date, shot)
        XCTAssertEqual(CheckReport.headTime(saved.date), CheckReport.headTime(shot))
    }

    /// Lauf 25, AE4: Titel des Blatts „Stelle im Foto“ links bündig mit dem Inhalt.
    @MainActor
    func testLauf25AE4SpotTitleLeading() {
        XCTAssertEqual(PhotoSpotView.titleAlignment, HorizontalAlignment.leading)
    }

    /// Lauf 25, AE5: ein Wort für Spuren (wie im Abzeichen, `bon.traces`) in Status, Listen und Querverweis; eine
    /// Formel für Begründungen (alle beginnen mit dem ersten Wort von „gefunden als …“), auch für eigene Einträge.
    @MainActor
    func testLauf25AE5OneWordOneFormula() throws {
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let trace = try XCTUnwrap(table["bon.traces"], language).lowercased()
            XCTAssertEqual(table["status.traces"]?.lowercased(), trace, language)
            XCTAssertTrue((table["summary.traces"] ?? "").lowercased().hasPrefix(trace), language)
            XCTAssertTrue((table["cross.status.traces"] ?? "").lowercased().contains(trace), language)
            let lead = try XCTUnwrap(table["bon.found"]?.split(separator: " ").first.map(String.init), language)
            for key in ["bon.found.possible", "bon.found.part", "bon.reason.trace", "bon.reason.listed"] {
                XCTAssertTrue((table[key] ?? "").hasPrefix(lead), "\(language): \(key)")
            }
        }
        let german = try lauf10Table("de")
        for key in ["status.traces", "summary.traces", "cross.status.traces"] {
            XCTAssertFalse((german[key] ?? "").contains("Spuren"), key)
        }
        // Eigene Einträge: Anzeige „gefunden als …“, die Begründung des Abgleichs bleibt unverändert.
        let ingredient = "Fruchtmischung (Erdbeere, Kiwi, Himbeere)"
        let custom = Hit(key: "custom:kiwi", title: "Kiwi", status: .contains, reason: T("reason.custom", ingredient),
                         allergen: nil, fromText: true, source: ingredient, term: "Kiwi")
        XCTAssertEqual(CheckReport.detail(for: custom), T("bon.found", AllergenCheck.shownName(ingredient)))
        let part = "Bierhefeextrakt"
        let unsure = Hit(key: "custom:hefe", title: "Hefe", status: .possible, reason: T("reason.custom.possible", part),
                         allergen: nil, fromText: true, source: part, term: "Hefe")
        XCTAssertEqual(CheckReport.detail(for: unsure), T("bon.found.part", part))
        // Fremde Begründung (nicht die Standard-Begründung) bleibt ganz stehen.
        let other = Hit(key: "custom:x", title: "X", status: .contains, reason: "–", allergen: nil, fromText: true,
                        source: ingredient, term: "X")
        XCTAssertEqual(CheckReport.detail(for: other), "–")
    }

    /// Lauf 25, AE10: keine Trennlinien zwischen den Schritten des Schutzplans (berührten die Zahlenkreise).
    @MainActor
    func testLauf25AE10NoStepDividers() {
        XCTAssertFalse(ShieldPlanView.showsStepDividers)
        XCTAssertEqual(ShieldPlanView.steps.count, ShieldPlanView.stepSymbols.count)
    }

    /// Lauf 25, AE11: Allergie-Karte bleibt im Dunkelmodus bewusst hell (zum Vorzeigen); VoiceOver sagt es, hell sagt
    /// es nichts zusätzlich.
    @MainActor
    func testLauf25AE11CardLightOnPurpose() throws {
        XCTAssertTrue(AllergyCardScreen.PreviewStyle.staysLightInDark)
        let hex = AllergyCardScreen.PreviewStyle.backgroundDarkHex
        for shift in [UInt32(16), 8, 0] {
            XCTAssertGreaterThanOrEqual((hex >> shift) & 0xFF, 0xC0, "Papier im Dunkeln bleibt hell")
        }
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.accessibilityHint(dark: true), T("card.preview.light.hint"))
        XCTAssertEqual(AllergyCardScreen.PreviewStyle.accessibilityHint(dark: false), "")
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["card.preview.light.hint"] ?? "").isEmpty, language)
        }
    }

    // MARK: Lauf 26 (Design)

    /// Lauf 26, AG1/AG9 (Sicherheit): enthalten, Spur und möglich in klar verschiedener Form – Zeichen (gefülltes
    /// Achteck, gestrichelter Kreis, freies Fragezeichen) und Markierung (Fläche, gestrichelt, wellig). „möglich“ hat
    /// keine eigene Farbe (Schwere-Regel), Form und Wort unterscheiden. Legende eine Zeile, nur vorkommende Stufen.
    @MainActor
    func testLauf26AG1ThreeShapesOneLineLegend() throws {
        XCTAssertTrue(FindingStatus.contains.symbol.hasSuffix(".fill"))
        XCTAssertTrue(FindingStatus.traces.symbol.contains("dashed"))
        XCTAssertEqual(FindingStatus.possible.symbol, FindingStatus.possibleSymbol)
        XCTAssertFalse(FindingStatus.possible.symbol.contains("circle"), "kein Kreis wie das Achteck")
        XCTAssertFalse(FindingStatus.possible.symbol.contains("octagon"))
        XCTAssertTrue(FindingStatus.retiredPossibleSymbols.contains("questionmark.circle"))
        XCTAssertNotNil(UIImage(systemName: FindingStatus.possible.symbol))
        XCTAssertEqual(Set(FindingStatus.allCases.map(\.markShape)).count, FindingStatus.allCases.count)
        XCTAssertEqual(FindingStatus.possible.markShape, .wavy)
        XCTAssertEqual(FindingStatus.traces.markShape, .dashed)
        XCTAssertEqual(FindingStatus.contains.markShape, .fill)
        for severe in [false, true] {
            // Farbe nur nach Schwere: „möglich“ trägt dieselbe Farbe wie die Spur.
            XCTAssertEqual(FindingStatus.possible.tone(tracesMatter: severe).ink,
                           FindingStatus.traces.tone(tracesMatter: severe).ink)
        }
        XCTAssertGreaterThan(MarkFill.waveHeight, MarkFill.dashLineWidth)
        // Legende: eine Zeile (seit AL2 fest mit allen Zeichen).
        XCTAssertEqual(ReceiptLegend.rows.count, 1)
    }

    /// Lauf 26, AG2 (Sicherheit): Bericht verdichtet – gemessen fehlten ≈ 61 pt, damit der Spurenhinweis über der Leiste
    /// steht; Legende eine Zeile (≈ 19 pt) plus verdichtete Abstände.
    @MainActor
    func testLauf26AG2DenseReport() {
        let legendRow: CGFloat = 19
        let missing: CGFloat = 61
        let saved = (CheckReport.Dense.before - CheckReport.Dense.now)
            + (18 - CheckResultView.pageSpacing) + (8 - CheckResultView.pageTop)
            + (12 - CheckResultView.barTop) + (10 - CheckResultView.barSpacing)
        XCTAssertGreaterThanOrEqual(saved + legendRow, missing)
        XCTAssertLessThan(CheckReport.Dense.now, CheckReport.Dense.before)
        // Lesbarkeit bleibt: Verlauf eine ganze Zeile, Knopf „Weitere Begründungen“ weiter ≥ 32 pt.
        XCTAssertGreaterThanOrEqual(CheckResultView.fadeHeight, CheckResultView.bodyLineHeight)
        XCTAssertGreaterThanOrEqual(ReasonEdgeHint.buttonHeight, 32)
        XCTAssertGreaterThan(CheckResultView.barSpacing, 0)
    }

    /// Lauf 26, AG3: Kopfzeile des Berichts deckend mit feiner Trennlinie wie über der Knopfleiste.
    @MainActor
    func testLauf26AG3HeaderHairline() {
        XCTAssertEqual(CheckResultView.headerVisibility, .visible)
        XCTAssertGreaterThan(CheckResultView.headerLine, 0)
        XCTAssertEqual(CheckResultView.headerLine, CheckResultView.barLine)
        XCTAssertEqual(CheckResultView.headerBackground, CheckResultView.barBackground)
    }

    /// Lauf 26, AG4: Blatt „Stelle im Foto“ mit Kopf „Nüsse · enthalten“, ohne doppelte Zeile „Treffer für …“, mehr Luft.
    @MainActor
    func testLauf26AG4SpotHeadingSimple() throws {
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.nuts]))
        let nuts = try XCTUnwrap(verdict.hits.first { $0.allergen == .nuts })
        let word = CheckReport.statusWord(nuts.status, tracesMatter: verdict.tracesMatter)
        XCTAssertEqual(CheckReport.spotStatus(term: nuts.term, verdict: verdict), word)
        XCTAssertNil(CheckReport.spotStatus(term: "", verdict: verdict))
        let name = HitList.shortName(nuts)
        XCTAssertEqual(PhotoSpotView.heading(title: name, term: nuts.term, status: word), name + " · " + word)
        XCTAssertEqual(PhotoSpotView.heading(title: nil, term: nuts.term, status: nil), nuts.term)
        XCTAssertFalse(PhotoSpotView.showsReason(status: word))
        XCTAssertTrue(PhotoSpotView.showsReason(status: nil))
        XCTAssertGreaterThanOrEqual(PhotoSpotView.photoButtonGap, 16)
        XCTAssertGreaterThan(PhotoSpotView.partSpacing, 14)
        // „Keine Garantie“ bleibt am Ende des Blatts.
        XCTAssertEqual(PhotoSpotView.order.last, .guarantee)
    }

    /// Lauf 26, AG5 (Sicherheit): gelber Spur-Chip – Schrift und Rand ≥ 4,5:1 auf seiner Fläche (hell und dunkel),
    /// hell auch auf dem rosa Kopf.
    @MainActor
    func testLauf26AG5TraceChipContrast() {
        let style = HitChip.style(.traces, tracesMatter: false)
        XCTAssertEqual(style.fill, HitChip.traceFill)
        XCTAssertEqual(style.text, Palette.amberInk)
        XCTAssertEqual(style.line, Palette.amberInk)
        XCTAssertEqual(HitChip.chipLine(.yellow), Palette.amberInk)
        XCTAssertEqual(HitChip.chipLine(.redDashed), Palette.hitLine)
        for dark in [false, true] {
            let ink = rgb(PaletteValues.amberInk, dark: dark)
            XCTAssertGreaterThanOrEqual(contrast(ink, rgb(PaletteValues.paper, dark: dark)), 4.5, "dunkel: \(dark)")
            XCTAssertGreaterThanOrEqual(contrast(ink, rgb(PaletteValues.tintCaution, dark: dark)), 4.5, "dunkel: \(dark)")
        }
        XCTAssertGreaterThanOrEqual(contrast(rgb(PaletteValues.amberInk, dark: false),
                                             rgb(PaletteValues.tintAvoid, dark: false)), 4.5)
        // Gelb bleibt von Rot unterscheidbar (Bernstein: Grün deutlich über Blau).
        let amber = rgb(PaletteValues.amberInk, dark: false)
        XCTAssertGreaterThan((amber >> 8) & 0xFF, (amber & 0xFF) + 0x30)
    }

    /// Lauf 26, AG6 (Sicherheit): ein Name für „meiden“ – Kopf, Querverweis und Schutzplan „nicht geeignet“.
    @MainActor
    func testLauf26AG6OneVerdictName() throws {
        let milk = AllergyProfile(allergens: [.milk])
        let contains = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Vollmilch", translation: "")]), profile: milk)
        let severeTrace = AllergenCheck.verdict(for: label("de", [Ingredient(text: "Zucker", translation: "")],
                                                           traces: "Kann Spuren von Milch enthalten."),
                                                profile: AllergyProfile(allergens: [.milk], severity: .severe))
        for verdict in [contains, severeTrace] {
            XCTAssertTrue(verdict.avoid)
            for person in [nil, "Mia"] as [String?] {
                XCTAssertEqual(VerdictStyle.headline(verdict, personName: person, theme: AppRecipe.theme),
                               VerdictStyle.unsuitableHeadline)
            }
            XCTAssertEqual(CrossCheck.status(for: verdict).lowercased(), VerdictStyle.unsuitableHeadline.lowercased())
        }
        for language in SpurenfreiTests.lauf10Languages {
            XCTAssertFalse((try lauf10Table(language)["cross.status.avoid"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 26, AG7: Kein-Treffer-Kopf ohne dichte Suchwort-Beispiele, nur der Verweis auf alle Suchwörter.
    @MainActor
    func testLauf26AG7NoHitHeadLight() {
        XCTAssertFalse(CheckReport.showsSearchedExamples)
        let profile = AllergyProfile(allergens: [.milk, .eggs, .peanuts])
        let total = CheckReport.searchedTotal(profile: profile, german: true)
        XCTAssertGreaterThan(total, 0)
        XCTAssertEqual(CheckReport.searchedLink(profile: profile, german: true), T("bon.searched.all", total))
        XCTAssertNil(CheckReport.searchedLink(profile: AllergyProfile(allergens: []), german: true))
        // Die Namen stehen weiter in der Begründung.
        XCTAssertFalse(CheckReport.searchedNames(profile: profile).isEmpty)
    }

    /// Lauf 26, AG8: „Rezepturen ändern sich“ in „Produkte“ nur einmal – der Hinweis „erneut prüfen“ ist ein Satz.
    @MainActor
    func testLauf26AG8RecipesChangeOnce() throws {
        XCTAssertEqual(ShieldView.recheckDetail(count: 1), T("home.recheck.sub.one"))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in ["home.recheck.sub", "home.recheck.sub.one"] {
                let text = try XCTUnwrap(table[key], "\(language) \(key)")
                XCTAssertEqual(text.filter { ".!?".contains($0) }.count, 1, "\(language) \(key): \(text)")
            }
            XCTAssertFalse((table["bon.noguarantee"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 26, AG10 (Sicherheit): Karte verdichtet, damit „Außerdem: Kiwi“ nicht unter der Menüleiste liegt.
    @MainActor
    func testLauf26AG10CardFitsCustomEntry() {
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.savedHeight,
                                    AllergyCardScreen.measuredMissing + AllergyCardScreen.longerWarning)
        XCTAssertLessThan(AllergyCardScreen.layoutNow, AllergyCardScreen.layoutBefore)
        // Ende unverändert: am Listenende eine ganze Zeile frei über dem Verlauf.
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.endGapAboveFade, 20)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.previewAllergenPoints, 20)
    }

    /// Lauf 26, AG11: Warntext der Karte in Vorschau und Vollbild aus einer Quelle.
    @MainActor
    func testLauf26AG11OneWarningSource() {
        let profile = AllergyProfile(allergens: [.peanuts], severity: .severe)
        for code in SpurenfreiTests.lauf10Languages {
            let language = CardLanguage.find(code) ?? .english
            XCTAssertEqual(AllergyCardScreen.previewSevere(appLanguage: code), language.severe, code)
            XCTAssertEqual(CardContent(profile: profile, language: language).severe,
                           AllergyCardScreen.previewSevere(appLanguage: code), code)
        }
    }

    /// Lauf 26, AG12: Hauptknopf dunkel im selben Petrol-Ton wie hell (aufgehellt), Kontrast ≥ 4,5:1.
    @MainActor
    func testLauf26AG12DarkPetrolButton() {
        let dark = rgb(AppRecipe.petrolUI, dark: true)
        XCTAssertEqual(dark, AppRecipe.darkPetrol)
        XCTAssertEqual(rgb(PaletteValues.petrol, dark: true), dark)
        XCTAssertGreaterThanOrEqual(contrast(dark, rgb(AppRecipe.onPetrolUI, dark: true)), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(dark, rgb(PaletteValues.linen, dark: true)), 4.5)
        // Petrol-Ton: Blau und Grün über Rot (nicht Sand, wo Rot vorne lag).
        XCTAssertGreaterThan(dark & 0xFF, (dark >> 16) & 0xFF)
        XCTAssertGreaterThan((dark >> 8) & 0xFF, (dark >> 16) & 0xFF)
        let light = rgb(AppRecipe.petrolUI, dark: false)
        XCTAssertGreaterThan(light & 0xFF, (light >> 16) & 0xFF)
    }

    // MARK: Lauf 27 (Design)

    /// Lauf 27, AH1 (Sicherheit): kein Verlauf über der Fertig-Leiste – nur die Linie. Gemessen (Bild 3-ergebnis,
    /// Lauf 26): Linie y ≈ 752, Begründung „Kiwi … enthalten“ endet y ≈ 748; im 24-pt-Verlauf wirkte sie halb verblasst.
    @MainActor
    func testLauf27AH1NoFadeOverDoneBar() {
        XCTAssertEqual(CheckResultView.barFade, 0)
        let line: CGFloat = 752
        let reasonBottom: CGFloat = 748
        // Ohne Verlauf steht die Zeile ganz und unverblasst über der Linie (vorher lag sie im Verlauf).
        XCTAssertLessThanOrEqual(reasonBottom, line - CheckResultView.barFade)
        XCTAssertGreaterThan(reasonBottom, line - CheckResultView.fadeHeight, "lag vorher im Verlauf")
        // Am Listenende: mindestens zwei Zeilen frei über der Linie.
        XCTAssertEqual(CheckResultView.endGap, CheckResultView.bottomPadding - CheckResultView.barFade)
        XCTAssertGreaterThanOrEqual(CheckResultView.endGap, CheckResultView.bodyLineHeight * 2)
        // „Weitere Begründungen ↓“ bleibt in der Leiste, sobald eine Begründung darunter liegt.
        XCTAssertTrue(ReasonEdgeHint.hasMore(bottoms: [line + CheckResultView.bodyLineHeight], visibleBottom: line,
                                             fade: CheckResultView.fadeHeight))
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
    }

    /// Lauf 27, AH2: „Gelesenen Text berichtigen“ steht vor dem Fuß des Belegs, nicht als Letztes unter der Leiste.
    /// Gemessen (Bild 3-ergebnis-mia-kein-treffer, Lauf 26): Knopf y ≈ 776–792, Linie der Leiste y 791.
    @MainActor
    func testLauf27AH2CorrectionAboveFoot() throws {
        XCTAssertEqual(CheckReport.endParts, [.correct, .foot])
        let correct = try XCTUnwrap(CheckReport.endParts.firstIndex(of: .correct))
        let foot = try XCTUnwrap(CheckReport.endParts.firstIndex(of: .foot))
        XCTAssertLessThan(correct, foot)
        let buttonTop: CGFloat = 776
        let barLine: CGFloat = 791
        let footHeight: CGFloat = 70
        XCTAssertLessThan(buttonTop, barLine)
        XCTAssertLessThanOrEqual(buttonTop + CheckResultView.bodyLineHeight - footHeight, barLine - CheckResultView.barFade)
        XCTAssertNotEqual(T("report.correct"), "report.correct")
    }

    /// Lauf 27, AH3 (Sicherheit/Vertrauen): Datum in „Produkte“ und im Bericht aus einer Quelle und im selben Format.
    @MainActor
    func testLauf27AH3OneDateFormat() {
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        let head = CheckReport.headTime(date)
        XCTAssertEqual(head, CheckDate.day(date))
        XCTAssertTrue(CheckRow.metaLine(count: 1, latest: date).contains(head))
        XCTAssertTrue(CheckRow.countLine(7, latest: date).contains(head))
        XCTAssertTrue(CheckRow.metaLine(count: 1, latest: date, kind: .dish).contains(head))
        // Zeigt der Bericht ein schon gespeichertes Produkt, gilt dessen Datum (dieselbe Quelle wie die Zeile).
        let stored = date.addingTimeInterval(-2 * 86_400)
        let opened = date
        XCTAssertEqual(CheckResultView.reportDate(saved: opened, storedSample: stored, opened: opened), stored)
        XCTAssertEqual(CheckResultView.reportDate(saved: stored, storedSample: nil, opened: opened), stored)
        XCTAssertEqual(CheckResultView.reportDate(saved: nil, storedSample: nil, opened: opened), opened)
        XCTAssertEqual(CheckReport.headTime(CheckResultView.reportDate(saved: nil, storedSample: stored, opened: opened)),
                       CheckDate.day(stored))
        // VoiceOver liest dasselbe Datum.
        XCTAssertTrue(CheckReport.headLine(date: date, personName: nil).hasPrefix(head))
    }

    /// Lauf 27, AH4 (Sicherheit): Die Legende erklärt jede Stufe (AL2: fest, alle Stufen) – auch „möglich“.
    /// In Listen steht das Wort neben dem Zeichen.
    @MainActor
    func testLauf27AH4LegendExplainsPossible() throws {
        let guess = Hit(key: "peanuts", title: Allergen.peanuts.title, status: .possible, reason: "", allergen: .peanuts,
                        fromText: false)
        let unclear = Verdict(level: .unclear, hits: [guess], tracesMatter: false, readable: .none, kind: .dish)
        for status in FindingStatus.allCases {
            XCTAssertTrue(ReceiptLegend.stages.contains(status), "\(status)")
        }
        // Listen: Zeichen „möglich“ immer mit dem Wort (Zeile „möglich: …“).
        let stages = HitList.stages(unclear)
        XCTAssertEqual(stages.map(\.status), [.possible])
        XCTAssertEqual(stages.first?.symbol, FindingStatus.possible.symbol)
        XCTAssertTrue((stages.first?.text ?? "").contains(T("bon.possible")), stages.first?.text ?? "")
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let word = try XCTUnwrap(table["bon.possible"], language)
            XCTAssertTrue((table["summary.possible"] ?? "").contains(word), language)
        }
    }

    /// Lauf 27, AH5: „erneut prüfen“ nennt bei einem Produkt seinen Namen, bei mehreren die Zahl.
    @MainActor
    func testLauf27AH5RecheckNamesProduct() throws {
        let name = DemoProducts.oatCookiesName
        let one = ShelfView.recheckTitle(count: 1, overall: false, names: [name])
        XCTAssertEqual(one, T("shelf.recheck.named", name))
        XCTAssertTrue(one.contains(name), one)
        XCTAssertEqual(ShelfView.recheckTitle(count: 1, overall: true, names: [name]), one)
        XCTAssertEqual(ShelfView.recheckTitle(count: 3, overall: false, names: [name, "a", "b"]),
                       ShelfView.recheckTitle(count: 3))
        XCTAssertEqual(ShelfView.recheckTitle(count: 1, overall: false, names: []), ShelfView.recheckTitle(count: 1))
        XCTAssertEqual(ShelfView.recheckTitle(count: 1, overall: false, names: [" "]), ShelfView.recheckTitle(count: 1))
        // Namen aus derselben Auswahl wie die Zahl (`bannerCount`).
        XCTAssertEqual(ShelfView.recheckNames(due: ["a", "b"], dueShown: ["b"], filtered: true), ["b"])
        XCTAssertEqual(ShelfView.recheckNames(due: ["a", "b"], dueShown: [], filtered: true), ["a", "b"])
        XCTAssertEqual(ShelfView.recheckNames(due: ["a"], dueShown: ["a"], filtered: false), ["a"])
        for language in SpurenfreiTests.lauf10Languages {
            let text = try XCTUnwrap(try lauf10Table(language)["shelf.recheck.named"], language)
            XCTAssertTrue(text.contains("%@"), language)
        }
    }

    /// Lauf 27, AH6: Belegkopf mit Trenner „·“ vor dem Datum, als ein Text (bricht bei langen Namen um).
    @MainActor
    func testLauf27AH6HeadSeparatorBeforeDate() {
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        let title = CheckReport.headTitle(productName: DemoProducts.oatCookiesName, brand: DemoProducts.oatCookiesBrand)
        let head = CheckReport.headText(productName: DemoProducts.oatCookiesName, brand: DemoProducts.oatCookiesBrand,
                                        date: date)
        XCTAssertEqual(head, title + CheckReport.headSeparator + CheckReport.headTime(date))
        XCTAssertTrue(CheckReport.headSeparator.contains("·"))
        XCTAssertTrue(head.hasSuffix(CheckReport.headSeparator + CheckDate.day(date)), head)
        XCTAssertNil(CheckReport.headTitleLineLimit)
    }

    /// Lauf 27, AH7: gekürzter Auszug unter dem Foto heißt sichtbar „Ausschnitt“; ganzer Text ohne Zusatz.
    @MainActor
    func testLauf27AH7ExcerptMarked() throws {
        let mark = PhotoSpot.ellipsis
        XCTAssertEqual(PhotoSpot.readLabel(mark + " a b"), T("spot.read.excerpt"))
        XCTAssertEqual(PhotoSpot.readLabel("a b " + mark), T("spot.read.excerpt"))
        XCTAssertEqual(PhotoSpot.readLabel("a b."), T("spot.read"))
        // Aus `readText`: geht der Satz davor weiter, steht „…“ und damit „Ausschnitt“.
        let text = PhotoSpot.readText(lines: ["a,", "b c.", "d"], range: 1...1)
        XCTAssertEqual(PhotoSpot.isExcerpt(text), text.hasPrefix(mark) || text.hasSuffix(mark), text)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let read = try XCTUnwrap(table["spot.read"], language)
            let excerpt = try XCTUnwrap(table["spot.read.excerpt"], language)
            XCTAssertTrue(excerpt.hasPrefix(read), language)
            XCTAssertNotEqual(excerpt, read, language)
        }
    }

    /// Lauf 27, AH15: Allergie-Karte endet ganz über der Menüleiste (Zackenrand sichtbar), ohne Verlauf.
    @MainActor
    func testLauf27AH15CardClearOfTabBar() {
        XCTAssertEqual(AllergyCardScreen.edgeFade, 0)
        XCTAssertEqual(AllergyCardScreen.savedLauf27,
                       (14 - AllergyCardScreen.sectionSpacing) * 4 + (16 - AllergyCardScreen.previewVertical) * 2
                       + (4 - AllergyCardScreen.titleSpacing))
        XCTAssertGreaterThan(AllergyCardScreen.measuredCardEnd, AllergyCardScreen.tabBarTop, "vorher angeschnitten")
        XCTAssertLessThanOrEqual(AllergyCardScreen.measuredCardEnd - AllergyCardScreen.savedLauf27
                                 + AllergyCardScreen.cardGapToTabBar, AllergyCardScreen.tabBarTop)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.cardGapToTabBar, 24)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.sectionSpacing, 8)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.previewVertical, 12)
        XCTAssertGreaterThanOrEqual(AllergyCardScreen.endGapAboveFade, 20)
    }

    // MARK: Lauf 28 (Design)

    /// Lauf 28, AK1 / AL2 (Sicherheit): Listen und Bericht zeigen dieselbe feste Legende mit allen vier Zeichen.
    @MainActor
    func testLauf28AK1AndAL2FixedLegend() throws {
        XCTAssertTrue(ShelfView.showsStageLegend)
        XCTAssertEqual(ReceiptLegend.stages, [.contains, .traces, .possible])
        XCTAssertEqual(ReceiptLegend.rows.count, 1)
        XCTAssertNotNil(UIImage(systemName: NoHitMark.symbol))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertFalse((table[ReceiptLegend.noHitKey] ?? "").isEmpty, language)
        }
    }

    /// FM1: Packung wird nach dem ersten Foto ausgewertet, weitere Fotos bleiben möglich; Gericht und Karte wie bisher.
    @MainActor
    func testFM1LabelAnalyzesAfterFirstShot() {
        let label = AppRecipe.scanConfig(mode: .label)
        XCTAssertTrue(label.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(label.extraShots.count, 1)
        XCTAssertEqual(label.tips.count, 3)
        XCTAssertFalse(AppRecipe.scanConfig(mode: .dish).autoAnalyzeAfterFirstShot)
        XCTAssertFalse(AppRecipe.scanConfig(mode: .menu).autoAnalyzeAfterFirstShot)
    }

    /// AL4: eine Schreibweise für „geprüft am“, auch bei mehreren Prüfungen.
    @MainActor
    func testAL4CountLineStartsLikeSingleDate() {
        let date = Date(timeIntervalSince1970: 1_798_000_000)
        let single = CheckRow.metaLine(count: 1, latest: date)
        XCTAssertTrue(CheckRow.countLine(7, latest: date).hasPrefix(single))
        XCTAssertTrue(CheckRow.countLine(7, latest: date).contains("7"))
    }

    /// Lauf 28, AK2 (Sicherheit): Titel des Fundstellen-Blatts mit Stufenzeichen und Stufenfarbe wie Chip und Liste.
    @MainActor
    func testLauf28AK2SpotTitleStageSignAndColor() throws {
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: [.nuts]))
        let nuts = try XCTUnwrap(verdict.hits.first { $0.allergen == .nuts })
        let stage = try XCTUnwrap(CheckReport.spotStage(term: nuts.term, verdict: verdict))
        XCTAssertEqual(stage, nuts.status)
        // Stufe und Wort im Titel passen zusammen.
        XCTAssertEqual(CheckReport.spotStatus(term: nuts.term, verdict: verdict),
                       CheckReport.statusWord(stage, tracesMatter: verdict.tracesMatter))
        XCTAssertNil(CheckReport.spotStage(term: "", verdict: verdict))
        XCTAssertEqual(PhotoSpotView.titleSymbol(stage: .contains), FindingStatus.contains.symbol)
        XCTAssertEqual(PhotoSpotView.titleSymbol(stage: .traces), FindingStatus.traces.symbol)
        XCTAssertEqual(PhotoSpotView.titleSymbol(stage: .possible), FindingStatus.possible.symbol)
        XCTAssertNil(PhotoSpotView.titleSymbol(stage: nil))
        // Farbe nach Stufe und Schwere: enthalten rot, Spur ocker (schwer: rot), ohne Stufe Tinte.
        XCTAssertEqual(PhotoSpotView.titleColor(stage: .contains, tracesMatter: false), Palette.redInk)
        XCTAssertEqual(PhotoSpotView.titleColor(stage: .traces, tracesMatter: false), Palette.amberInk)
        XCTAssertEqual(PhotoSpotView.titleColor(stage: .traces, tracesMatter: true), Palette.redInk)
        XCTAssertEqual(PhotoSpotView.titleColor(stage: nil, tracesMatter: true), Palette.ink)
        let request = SpotRequest(image: UIImage(), term: nuts.term, stage: stage, tracesMatter: verdict.tracesMatter)
        XCTAssertEqual(request.stage, stage)
    }

    /// Lauf 28, AK3/AK4 (Sicherheit): Geht irgendein Inhalt unter der Leiste weiter, zeigt sie einen Hinweis –
    /// Begründungen haben Vorrang, sonst „Weiterer Inhalt ↓“. Gemessen (Bild 3-ergebnis-mia-kein-treffer, Lauf 27):
    /// Linie der Leiste y ≈ 790, Fußtext endet y ≈ 792 – vorher ohne Hinweis.
    @MainActor
    func testLauf28AK3AK4MoreHintForAnyContent() throws {
        let edge: CGFloat = 790
        let fade = CheckResultView.fadeHeight
        XCTAssertEqual(ReasonEdgeHint.state(bottoms: [], contentEnd: 792, visibleBottom: edge, fade: fade), .content)
        XCTAssertEqual(ReasonEdgeHint.state(bottoms: [500], contentEnd: 900, visibleBottom: edge, fade: fade), .content)
        XCTAssertEqual(ReasonEdgeHint.state(bottoms: [edge + 10], contentEnd: 900, visibleBottom: edge, fade: fade), .reasons)
        XCTAssertEqual(ReasonEdgeHint.state(bottoms: [500], contentEnd: edge - 40, visibleBottom: edge, fade: fade), .nothing)
        XCTAssertEqual(ReasonEdgeHint.state(bottoms: [], contentEnd: edge + ReasonEdgeHint.contentTolerance,
                                            visibleBottom: edge, fade: fade), .nothing)
        XCTAssertLessThanOrEqual(ReasonEdgeHint.contentTolerance, 1)
        XCTAssertEqual(ReasonEdgeHint.hintText(for: .reasons), ReasonEdgeHint.text)
        XCTAssertEqual(ReasonEdgeHint.hintText(for: .content), T("bon.content.more"))
        XCTAssertNotEqual(ReasonEdgeHint.hintText(for: .content), ReasonEdgeHint.hintText(for: .reasons))
        XCTAssertNotEqual(CheckReport.contentEndID, CheckReport.reasonsID)
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            XCTAssertTrue((table["bon.content.more"] ?? "").hasSuffix("↓"), "\(language): bon.content.more")
            XCTAssertFalse((table["bon.content.more.hint"] ?? "").isEmpty, language)
        }
        // Leiste deckend im Grund der Seite mit feiner Linie (Scrollkante).
        XCTAssertEqual(CheckResultView.barBackground, Palette.linen)
        XCTAssertGreaterThan(CheckResultView.barLine, 0)
        XCTAssertLessThanOrEqual(CheckResultView.barLine, 1)
    }

    /// Lauf 28, AK5: Ausschnitt in voller Breite (seitlich nichts abgeschnitten); Rahmen außen um das Wort mit 2 pt
    /// freiem Abstand, Linie ganz außerhalb.
    @MainActor
    func testLauf28AK5FrameOutsideWord() {
        let line = CGRect(x: 0.15, y: 0.4, width: 0.7, height: 0.03)
        let word = CGRect(x: 0.15, y: 0.4, width: 0.2, height: 0.03)
        let region = PhotoSpotView.contentRegion(PhotoSpot.Match(rect: line, text: "Haselnüsse (8 %)", word: word))
        XCTAssertEqual(region.minX, 0, accuracy: 0.0001)
        XCTAssertEqual(region.width, 1, accuracy: 0.0001)
        XCTAssertGreaterThanOrEqual(PhotoSpotView.framePadding, 2)
        let size = CGSize(width: 360, height: 120)
        let wordBox = CGRect(x: 0.2 * size.width, y: 0.4 * size.height, width: 0.25 * size.width, height: 0.1 * size.height)
        let outer = PhotoSpotView.frameRect(CGRect(x: 0.2, y: 0.4, width: 0.25, height: 0.1), in: size)
        // Innenkante der Linie (Außenkante minus Linie) liegt auf allen Seiten ≥ 2 pt vom Wort entfernt.
        let inner = outer.insetBy(dx: PhotoSpotView.frameLine, dy: PhotoSpotView.frameLine)
        XCTAssertGreaterThanOrEqual(wordBox.minX - inner.minX, 2 - 0.0001)
        XCTAssertGreaterThanOrEqual(inner.maxX - wordBox.maxX, 2 - 0.0001)
        XCTAssertGreaterThanOrEqual(wordBox.minY - inner.minY, 2 - 0.0001)
        XCTAssertGreaterThanOrEqual(inner.maxY - wordBox.maxY, 2 - 0.0001)
        // Seitlich reicht der Rahmen höchstens 4 pt über das Wort (vorher 5 pt: überdeckte „(8 %)“).
        XCTAssertLessThanOrEqual(wordBox.minX - outer.minX, 4)
    }

    /// Lauf 28, AK13: Filter mit Symbol und kleinem Wort im 44-pt-Feld; der Erinnerungstitel springt zur Zeile.
    @MainActor
    func testLauf28AK13FilterWordAndRecheckJump() throws {
        XCTAssertTrue(ShelfView.filterShowsTitle)
        XCTAssertLessThanOrEqual(ShelfView.filterSymbolSize + ShelfView.filterWordSize * 1.3 + 1, ShelfView.filterButtonSize)
        XCTAssertGreaterThanOrEqual(ShelfView.filterWordSize, 10)
        let a = ShelfGroup.Key.product("a"), b = ShelfGroup.Key.product("b"), c = ShelfGroup.Key.product("c")
        XCTAssertEqual(ShelfView.recheckTarget(visible: [a, b, c], due: [c, b]), b)
        XCTAssertNil(ShelfView.recheckTarget(visible: [a], due: [c]))
        XCTAssertNil(ShelfView.recheckTarget(visible: [], due: [c]))
        XCTAssertNotNil(UIImage(systemName: ShelfView.jumpSymbol))
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            let word = table["shelf.filter"] ?? ""
            XCTAssertFalse(word.isEmpty, language)
            XCTAssertLessThanOrEqual(word.count, 8, "\(language): Wort passt klein unter das Symbol")
            XCTAssertFalse((table["shelf.recheck.jump.hint"] ?? "").isEmpty, language)
        }
    }

    /// Lauf 28, AK14: Hauptknopf im Dunkeln kräftig gefüllt (Petrol #237A89, weiße Schrift ≥ 4,5:1), hell unverändert.
    @MainActor
    func testLauf28AK14DarkMainButtonStrong() {
        let dark = rgb(AppRecipe.buttonPetrolUI, dark: true)
        XCTAssertEqual(dark, AppRecipe.darkButtonPetrol)
        XCTAssertEqual(rgb(AppRecipe.onButtonUI, dark: true), 0xFFFFFF)
        XCTAssertGreaterThanOrEqual(contrast(dark, rgb(AppRecipe.onButtonUI, dark: true)), 4.5)
        // Knopffläche hebt sich vom dunklen Leinen ab (≥ 3:1 für Bedienelemente).
        XCTAssertGreaterThanOrEqual(contrast(dark, rgb(PaletteValues.linen, dark: true)), 3)
        // Hell wie bisher: Petrol mit weißer Schrift.
        XCTAssertEqual(rgb(AppRecipe.buttonPetrolUI, dark: false), rgb(AppRecipe.petrolUI, dark: false))
        XCTAssertEqual(rgb(AppRecipe.onButtonUI, dark: false), rgb(AppRecipe.onPetrolUI, dark: false))
        // Kräftiger als das bisherige helle Petrol: dunklere Fläche, stärker gesättigt.
        func saturation(_ hex: UInt32) -> Double {
            let r = Double((hex >> 16) & 0xFF), g = Double((hex >> 8) & 0xFF), b = Double(hex & 0xFF)
            let high = max(r, g, b), low = min(r, g, b)
            return high == 0 ? 0 : (high - low) / high
        }
        XCTAssertGreaterThan(saturation(dark), saturation(AppRecipe.darkPetrol))
        XCTAssertLessThan(luminance(dark), luminance(AppRecipe.darkPetrol))
        // Petrol-Ton (Blau und Grün über Rot).
        XCTAssertGreaterThan(dark & 0xFF, (dark >> 16) & 0xFF)
        XCTAssertGreaterThan((dark >> 8) & 0xFF, (dark >> 16) & 0xFF)
    }

    /// Lauf 28, AK15: Die Begrüßung trägt nur Bild, zwei Zeilen und den Fußsatz der App; der Leerraum darunter
    /// (Bild 1-begruessung y 650–760) entsteht im Fragebogen des Kerns (Fußsatz und Knopf fest unten) und wird dort
    /// gemeldet – die App fügt nichts hinzu.
    @MainActor
    func testLauf28AK15WelcomeAppContentUnchanged() throws {
        let welcome = try XCTUnwrap(AppRecipe.questions.first { $0.id == "welcome" })
        guard case .showcase(_, let lines, let footnote) = welcome.kind else {
            return XCTFail("Begrüßung ist kein Schaufenster")
        }
        XCTAssertEqual(lines.count, 2)
        XCTAssertFalse((footnote ?? "").isEmpty)
    }

    // MARK: Spitzenplan 30.12.2026

    /// Sicherheit: „Kiwi, Erdbeere“ in einem Zug eingetippt fand vorher keines von beiden („kein Treffer“ trotz Kiwi).
    func testCommaListFindsEveryEntry() {
        for typed in ["Kiwi, Erdbeere", "Kiwi; Erdbeere", "Kiwi/Erdbeere", "Kiwi und Erdbeere", "Kiwi\nErdbeere"] {
            XCTAssertEqual(AllergyProfile.cleanedCustom([typed]), ["Kiwi", "Erdbeere"], typed)
        }
        let profile = AllergyProfile(allergens: [], custom: AllergyProfile.cleanedCustom(["Kiwi, Erdbeere, Knoblauch"]))
        XCTAssertEqual(profile.custom.count, 3)
        let kiwi = label("de", [Ingredient(text: "Zucker", translation: ""), Ingredient(text: "Kiwi", translation: "")])
        let verdict = AllergenCheck.verdict(for: kiwi, profile: profile, appLanguage: "de")
        XCTAssertEqual(verdict.level, .contains)
        // Fertige Gruppen und Einträge aus mehreren Wörtern bleiben ganz.
        XCTAssertEqual(AllergyProfile.cleanedCustom(["Histamin (Hinweis)"]), ["group:histamine"])
        XCTAssertEqual(AllergyProfile.cleanedCustom(["Rote Bete"]), ["Rote Bete"])
        XCTAssertEqual(AllergyProfile.cleanedCustom(["Laktose, Kiwi"]), ["group:lactose", "Kiwi"])
    }

    /// Mehr als zwölf Einträge: Was nicht hineinpasst, wird genannt.
    func testLeftOutEntriesAreNamed() {
        let full: [String] = (1...AllergyProfile.maxCustom).map { "Eintrag\($0)" }
        let merged = AllergyProfile.cleanedCustom(full + ["Kiwi, Erdbeere"])
        XCTAssertEqual(merged.count, AllergyProfile.maxCustom)
        XCTAssertEqual(AllergyProfile.leftOut("Kiwi, Erdbeere", from: merged), ["Kiwi", "Erdbeere"])
        XCTAssertTrue(AllergyProfile.leftOut("Kiwi, ", from: ["kiwi"]).isEmpty)
    }

    /// Getippt, aber nicht „Hinzufügen“ gedrückt: kommt beim Verlassen trotzdem ins Profil.
    @MainActor
    func testTypedEntryIsKeptOnLeaving() {
        let profile = AllergyProfile(allergens: [.milk], custom: ["Kiwi"], severity: .severe)
        XCTAssertNil(PersonEditor.adding("  ", to: profile))
        let next = PersonEditor.adding(" Sellerieblatt ", to: profile)
        XCTAssertEqual(next?.custom, ["Kiwi", "Sellerieblatt"])
        XCTAssertEqual(next?.allergens, [.milk])
        XCTAssertEqual(next?.severity, .severe)
    }

    /// Mitteilung um 10 Uhr am 90. Tag: „Produkte“ zeigt das am Nachmittag geprüfte Produkt dann auch als fällig.
    func testDueOnTheDayOfTheReminder() throws {
        let calendar = TextLanguage.calendar
        let checked = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 17)))
        let day = try XCTUnwrap(calendar.date(byAdding: .day, value: ShelfInsights.recheckDays, to: checked))
        let morning = try XCTUnwrap(calendar.date(bySettingHour: RecheckReminder.hour, minute: 0, second: 0, of: day))
        XCTAssertEqual(ShelfInsights.daysSince(checked, now: morning), ShelfInsights.recheckDays)
    }

    @MainActor
    private func spitzenCheck(_ name: String, in context: ModelContext) throws -> Check {
        var analysis = try demo()
        analysis.product.name = name
        let check = Check(analysis: analysis, photo: Data([1, 2, 3]))
        context.insert(check)
        return check
    }

    /// „Von der Merkliste nehmen“ gilt für die ganze Zeile, sonst blieb der Stern einer älteren Prüfung für immer.
    @MainActor
    func testUnsavingClearsOlderChecks() throws {
        let context = ModelContext(try SpurenfreiStore.inMemoryContainer())
        let old = try spitzenCheck("Müsli", in: context)
        let new = try spitzenCheck("Müsli", in: context)
        old.toggleFavorite(for: "mia")
        XCTAssertTrue(Check.isSaved([new, old], for: "mia"))
        XCTAssertFalse(Check.isSaved([new, old], for: Person.meID))
        Check.setSaved(false, group: [new, old], for: "mia")
        XCTAssertFalse(Check.isSaved([new, old], for: "mia"))
        Check.setSaved(true, group: [new, old], for: Person.meID)
        XCTAssertTrue(new.isFavorite)
        XCTAssertFalse(old.isFavorite)
    }

    /// Gelöschte Prüfung kommt vollständig zurück, auch der Stand einer älteren Fassung (bleibt vorsichtig bewertet).
    @MainActor
    func testDeletedCheckComesBackComplete() throws {
        let context = ModelContext(try SpurenfreiStore.inMemoryContainer())
        let check = try spitzenCheck("Hafer-Kekse", in: context)
        check.date = Date(timeIntervalSince1970: 1_000_000)
        check.isFavorite = true
        check.favoritePeople = "mia"
        check.readForID = "mia"
        check.readForName = "Mia"
        check.formatVersion = nil
        XCTAssertTrue(context.keep())
        let copy = CheckCopy(check)
        let undo = UndoCenter()
        XCTAssertTrue(CheckRemoval.remove([check], in: context, undo: undo))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 0)
        XCTAssertNotNil(undo.offer)
        undo.undo()
        XCTAssertNil(undo.offer)
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Check>()).first)
        XCTAssertEqual(CheckCopy(back), copy)
        XCTAssertNil(back.formatVersion)
    }

    @MainActor
    func testUndoStaysWhenRestoreFailsAndPageOffersEnd() {
        let center = UndoCenter()
        center.propose("a") { false }
        XCTAssertTrue(center.shouldAnnounce())
        XCTAssertFalse(center.shouldAnnounce())
        center.undo()
        XCTAssertNotNil(center.offer)
        center.leavePage()
        XCTAssertNotNil(center.offer, "gilt überall")
        center.propose("b", onlyHere: true) { true }
        center.leavePage()
        XCTAssertNil(center.offer)
    }

    /// Entfernte Person kommt mit ihrem Profil an ihren alten Platz zurück und ist wieder gewählt.
    @MainActor
    func testRemovedPersonComesBack() throws {
        let suite = "spurenfrei-person-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let mia = ExtraPerson(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk], custom: ["Kiwi"], severity: .severe))
        let tom = ExtraPerson(id: "tom", name: "Tom", profile: AllergyProfile(allergens: [.eggs]))
        defaults.set(Household.encode([mia, tom]), forKey: Household.extrasKey)
        defaults.set("mia", forKey: Household.activeKey)
        let undo = UndoCenter()
        XCTAssertTrue(PersonRemoval.remove(id: "mia", defaults: defaults, undo: undo))
        XCTAssertEqual(defaults.string(forKey: Household.activeKey), Person.meID)
        XCTAssertEqual(Household.extras(from: defaults.data(forKey: Household.extrasKey) ?? Data()), [tom])
        undo.undo()
        XCTAssertEqual(Household.extras(from: defaults.data(forKey: Household.extrasKey) ?? Data()), [mia, tom])
        XCTAssertEqual(defaults.string(forKey: Household.activeKey), "mia")
        XCTAssertFalse(PersonRemoval.remove(id: "weg", defaults: defaults, undo: undo))
    }

    /// Nach dem Entfernen heißen nie zwei neue Personen gleich.
    func testNewPersonGetsFreeNumber() {
        XCTAssertEqual(Household.nextNumber(names: []), 2)
        XCTAssertEqual(Household.nextNumber(names: [T("profile.person.new", 3)]), 2)
        XCTAssertEqual(Household.nextNumber(names: [T("profile.person.new", 2), T("profile.person.new", 3)]), 4)
    }

    @MainActor
    func testFailedSaveRollsBackAndTells() throws {
        struct Full: Error {}
        let context = ModelContext(try SpurenfreiStore.inMemoryContainer())
        context.autosaveEnabled = false
        SaveNotice.shared.isShown = false
        defer { SaveNotice.shared.isShown = false }
        _ = try spitzenCheck("Müsli", in: context)
        XCTAssertFalse(context.keep(tells: false) { _ in throw Full() })
        XCTAssertFalse(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 0)
        XCTAssertFalse(context.keep { _ in throw Full() })
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(SaveNotice.shared.kind, .save)
    }

    /// „Alle Daten löschen“ misslingt: gemerkt und beim nächsten Öffnen nachgeholt.
    @MainActor
    func testFailedWipeIsFinishedLater() throws {
        struct Full: Error {}
        let suite = "spurenfrei-wipe-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let context = ModelContext(try SpurenfreiStore.inMemoryContainer())
        let old = try spitzenCheck("Müsli", in: context)
        old.date = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertTrue(context.keep())
        let asked = Date(timeIntervalSince1970: 2_000_000)
        XCTAssertFalse(DataWipe.run(in: context, defaults: defaults, now: asked, temporaryStore: false) { _ in throw Full() })
        XCTAssertNotNil(defaults.object(forKey: DataWipe.pendingKey))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 1)
        // Danach neu geprüft: Das bleibt.
        let new = try spitzenCheck("Kekse", in: context)
        new.date = Date(timeIntervalSince1970: 3_000_000)
        XCTAssertTrue(context.keep())
        // Notlösung nur im Speicher: nichts anfassen, der Auftrag bleibt offen.
        DataWipe.finishPending(in: context, defaults: defaults, temporaryStore: true)
        XCTAssertNotNil(defaults.object(forKey: DataWipe.pendingKey))
        DataWipe.finishPending(in: context, defaults: defaults, temporaryStore: false)
        XCTAssertNil(defaults.object(forKey: DataWipe.pendingKey))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Check>()).map(\.productName), ["Kekse"])
    }

    @MainActor
    func testCorrectionKnowsDrafts() throws {
        let analysis = try demo()
        let text = analysis.ingredientText, traces = analysis.tracesForEditing
        XCTAssertFalse(CorrectionView.hasDraft(analysis, text: text, traces: traces, checkedWhole: false))
        XCTAssertTrue(CorrectionView.hasDraft(analysis, text: text + "x", traces: traces, checkedWhole: false))
        XCTAssertTrue(CorrectionView.hasDraft(analysis, text: text, traces: traces, checkedWhole: true))
    }

    /// Kein Text der neuen Hinweise macht Schrift kleiner als 11 Punkt oder verspricht „sicher“.
    @MainActor
    func testSpitzenTextsAndSizes() throws {
        XCTAssertGreaterThanOrEqual(ShelfView.filterWordSize, 11)
        XCTAssertLessThan(ReceiptPrint.duration, 1)
        let keys: [String] = SaveNotice.Kind.allCases.flatMap { [$0.rawValue + ".failed.title", $0.rawValue + ".failed.text"] }
        for language in SpurenfreiTests.lauf10Languages {
            let table = try lauf10Table(language)
            for key in keys + ["undo.action", "undo.deleted", "profile.person.remove", "profile.custom.full"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
    }
}
