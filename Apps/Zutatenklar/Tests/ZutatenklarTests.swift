import XCTest
import SwiftData
import UserNotifications
import PhotoCore
@testable import Zutatenklar

final class ZutatenklarTests: XCTestCase {
    private func demo() throws -> LabelReading {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLabel", withExtension: "json"))
        return try JSONDecoder().decode(LabelReading.self, from: Data(contentsOf: url)).cleaned
    }

    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let halalStrict = DietProfile(diets: [.halal], strictness: .strict)

    private func item(_ printed: String, e: String = "", source: Source = .unknown, stated: Bool = false, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: e, source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient], readable: Readability = .full) -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                     rawText: "", ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func verdict(_ ingredient: ReadIngredient, _ diet: Diet, _ strictness: Strictness = .normal, override: Override? = nil) -> Verdict {
        Rules.evaluate(ingredient, override: override, diet: diet, strictness: strictness).verdict
    }

    // MARK: Demo und Tabelle

    func testDemoDecodesAndIsUsable() throws {
        let reading = try demo()
        XCTAssertTrue(reading.isUsable)
        XCTAssertEqual(reading.ingredients.count, 12)
        XCTAssertEqual(reading.mayContain, ["Milch"])
    }

    func testLexiconLoadsOfflineWithVersion() {
        let lexicon = Lexicon.shared
        XCTAssertGreaterThanOrEqual(lexicon.entries.count, 80)
        XCTAssertFalse(lexicon.version.isEmpty)
        let e471 = lexicon.entry(forENumber: "E471")
        XCTAssertNotNil(e471)
        XCTAssertTrue(e471?.isAmbiguous ?? false)
        XCTAssertTrue(e471?.origins.contains(.animalUnspecified) ?? false)
        XCTAssertFalse(lexicon.search("e471").isEmpty)
        XCTAssertFalse(lexicon.search("Gelatine").isEmpty)
    }

    func testENumberNormalisation() {
        XCTAssertEqual(Lexicon.normalizedENumber("e 471"), "E471")
        XCTAssertEqual(Lexicon.normalizedENumber("E-150d"), "E150D")
        XCTAssertEqual(Lexicon.normalizedENumber("Zucker"), "")
        XCTAssertNotNil(Lexicon.shared.entry(forENumber: "E472f"), "Familie E472 greift auch ohne eigenen Eintrag")
    }

    func testMatchingPrefersLongestAndWholeWords() {
        let lexicon = Lexicon.shared
        XCTAssertEqual(lexicon.entry(forText: "Kakaobutter")?.id, "plantmilk")
        XCTAssertEqual(lexicon.entry(forText: "Kokosmilch")?.id, "plantmilk")
        XCTAssertEqual(lexicon.entry(forText: "Butter")?.id, "dairy")
        XCTAssertEqual(lexicon.entry(forText: "Schweinegelatine")?.id, "pork")
        XCTAssertEqual(lexicon.entry(forText: "Putenschinken")?.id, "poultry")
        XCTAssertEqual(lexicon.entry(forText: "Labaustauschstoff")?.id, "microrennet")
        XCTAssertEqual(lexicon.entry(forText: "Lab")?.id, "rennet")
        XCTAssertEqual(lexicon.entry(forText: "Emulgator E 471")?.id, "e471")
        XCTAssertEqual(lexicon.entry(forText: "Schafskäse")?.id, "cheese")
        XCTAssertNil(lexicon.entry(forText: "Weizenmehl"))
        XCTAssertEqual(lexicon.entry(forText: "Aroma (mit Alkohol)")?.id, "aroma", "Alkohol als Trägerstoff")
        XCTAssertEqual(lexicon.entry(forText: "Alkohol")?.id, "e1510")
        XCTAssertEqual(lexicon.entry(forText: "Weinsäure")?.id, "e334", "Weinsäure ist kein Wein")
        XCTAssertNil(lexicon.entry(forText: "Weinbergpfirsich"), "Kurze Wörter wie Wein nur als ganzes Wort")
    }

    /// ZK-0001: Teilwort-Treffer in Wortzusammensetzungen, die das Suchwort nur zufällig enthalten.
    func testCompoundsThatOnlyContainASearchWordDoNotMatch() {
        let lexicon = Lexicon.shared
        // Barilla Napoletana (EAN 8076809513692): Tomate, kein Fleisch.
        XCTAssertNil(lexicon.entry(forText: "Tomatenfruchtfleisch 66%"))
        XCTAssertNil(lexicon.entry(forText: "Fruchtfleisch"))
        XCTAssertNil(lexicon.entry(forText: "Fleischtomaten"))
        // Heinz Ketchup (EAN 87157277): Essig, kein Alkohol als Zutat.
        XCTAssertEqual(lexicon.entry(forText: "Österreich Weingeistessig")?.id, "winevinegar")
        XCTAssertEqual(lexicon.entry(forText: "Branntweinessig")?.id, "winevinegar")
        // Gewollte Treffer bleiben.
        XCTAssertEqual(lexicon.entry(forText: "Schweinefleisch")?.id, "pork")
        XCTAssertEqual(lexicon.entry(forText: "Rindfleisch mit Fruchtfleisch")?.id, "beef")
        XCTAssertEqual(lexicon.entry(forText: "Fleisch")?.id, "meat")
        XCTAssertEqual(lexicon.entry(forText: "Weingeist")?.id, "e1510")
    }

    /// DA-Z2-0001: Leerzeichen vor dem Bindestrich ("Mono - und Diglyceride") darf den Treffer nicht verhindern.
    func testHyphenWithSpaceBeforeStillMatches() {
        let lexicon = Lexicon.shared
        XCTAssertEqual(lexicon.entry(forText: "Mono- und Diglyceride von Speisefettsäuren")?.id, "e471")
        XCTAssertEqual(lexicon.entry(forText: "Mono - und Diglyceride von Speisefettsäuren")?.id, "e471")
        XCTAssertEqual(Lexicon.fold("Mono - und Diglyceride"), "mono- und diglyceride")
        // Ester von Mono- und Diglyceriden bleiben E472a–c, auch mit Leerzeichen am Bindestrich.
        XCTAssertEqual(lexicon.entry(forText: "Essigsäureester von Mono- und Diglyceriden")?.id, "e472a")
        XCTAssertEqual(lexicon.entry(forText: "Milchsäureester von Mono - und Diglyceriden")?.id, "e472b")
        XCTAssertEqual(lexicon.entry(forText: "Citronensäureester von Mono - und Diglyceriden von Speisefettsäuren")?.id, "e472c")
    }

    func testENumberFamilyIsDeterministic() {
        // E472f ist nicht einzeln geführt: immer derselbe Familien-Eintrag, nicht zufällig.
        let lexicon = Lexicon.shared
        let first = lexicon.entry(forENumber: "E472f")?.id
        XCTAssertEqual(first, "e472a")
        for _ in 0..<5 { XCTAssertEqual(lexicon.entry(forENumber: "E 472 f")?.id, first) }
    }

    func testE492IsInTheTable() {
        let lexicon = Lexicon.shared
        XCTAssertEqual(lexicon.entry(forENumber: "E492")?.id, "e492")
        XCTAssertEqual(lexicon.entry(forENumber: "e 492")?.id, "e492")
        XCTAssertEqual(lexicon.entry(forText: "Emulgator (Sorbitantristearat)")?.id, "e492")
        XCTAssertEqual(lexicon.entry(forENumber: "E491")?.id, "e491")
        // Gleiche Einstufung wie die übrigen Emulgatoren mit offener Herkunft (Pflanzenfett oder tierisches Fett).
        XCTAssertEqual(lexicon.entry(forENumber: "E492")?.origins, lexicon.entry(forENumber: "E491")?.origins)
        XCTAssertEqual(lexicon.entry(forENumber: "E492")?.halal, .unclear)
    }

    // MARK: Abgleich

    func testDemoHalalNormalIsUnclearAndStrictConflicts() throws {
        let reading = try demo()
        let normal = Rules.results(for: reading, overrides: [:], profile: halal)
        let gelatine = try XCTUnwrap(normal.first { $0.ingredient.printed == "Gelatine" })
        XCTAssertEqual(gelatine.perDiet[.halal]?.verdict, .unclear)
        XCTAssertEqual(gelatine.perDiet[.halal]?.basis, .table)
        let aroma = try XCTUnwrap(normal.first { $0.ingredient.printed == "Aroma" })
        XCTAssertEqual(aroma.perDiet[.halal]?.verdict, .fits)
        XCTAssertTrue(aroma.perDiet[.halal]?.disputed ?? false)
        XCTAssertEqual(Rules.product(.halal, results: normal, reading: reading).verdict, .unclear)
        XCTAssertEqual(normal.first { $0.entry?.e == "E120" }?.perDiet[.halal]?.verdict, .unclear)
        XCTAssertEqual(MakerQuestion.uniqueQuestions(normal).count, 2, "Karmin: Herkunft bekannt, da kann der Hersteller nichts klären")

        let strict = Rules.results(for: reading, overrides: [:], profile: halalStrict)
        let carmine = try XCTUnwrap(strict.first { $0.entry?.e == "E120" })
        XCTAssertEqual(carmine.perDiet[.halal]?.verdict, .conflicts)
        XCTAssertEqual(Rules.product(.halal, results: strict, reading: reading).verdict, .conflicts)
    }

    func testSameTextSameResult() throws {
        let reading = try demo()
        let profile = DietProfile(diets: Diet.allCases, strictness: .normal)
        XCTAssertEqual(Rules.results(for: reading, overrides: [:], profile: profile),
                       Rules.results(for: reading, overrides: [:], profile: profile))
    }

    func testProfileChangesResultWithoutNewPhoto() throws {
        let reading = try demo()
        let vegan = DietProfile(diets: [.vegan], strictness: .normal)
        let results = Rules.results(for: reading, overrides: [:], profile: vegan)
        let wax = try XCTUnwrap(results.first { $0.ingredient.printed == "Bienenwachs" })
        XCTAssertEqual(wax.perDiet[.vegan]?.verdict, .conflicts)
        let halalWax = Rules.results(for: reading, overrides: [:], profile: halal).first { $0.ingredient.printed == "Bienenwachs" }
        XCTAssertEqual(halalWax?.perDiet[.halal]?.verdict, .fits)
    }

    func testStatedPlantOriginClearsAmbiguousAdditive() {
        let unstated = item("Mono- und Diglyceride von Speisefettsäuren", e: "E471")
        XCTAssertEqual(verdict(unstated, .halal), .unclear)
        XCTAssertEqual(verdict(unstated, .vegan), .unclear)
        let stated = item("Mono- und Diglyceride von Speisefettsäuren (pflanzlich)", e: "E471", source: .plant, stated: true)
        XCTAssertEqual(verdict(stated, .halal), .fits)
        XCTAssertEqual(verdict(stated, .vegan), .fits)
        XCTAssertEqual(Rules.evaluate(stated, override: nil, diet: .halal, strictness: .normal).basis, .label)
    }

    func testOverrideFromManufacturerRechecks() {
        let e471 = item("E471", e: "E471")
        XCTAssertEqual(verdict(e471, .halal), .unclear)
        XCTAssertEqual(verdict(e471, .halal, override: Override(source: .plant, alcoholFree: true)), .fits)
        XCTAssertEqual(verdict(e471, .halal, override: Override(source: .pork, alcoholFree: true)), .conflicts)
        XCTAssertEqual(Rules.evaluate(e471, override: Override(source: .plant, alcoholFree: true), diet: .halal, strictness: .normal).basis, .user)
    }

    func testPorkNeverFits() {
        let pork = item("Schweinefleisch", source: .pork, stated: true)
        for diet in Diet.allCases { XCTAssertEqual(verdict(pork, diet), .conflicts, diet.rawValue) }
    }

    func testAlcoholCarrierDependsOnStrictness() {
        let aroma = item("Aroma (mit Alkohol)", alcohol: true)
        XCTAssertEqual(verdict(aroma, .halal, .normal), .unclear, "Alkohol steht auf der Packung: nie eine Entwarnung")
        XCTAssertEqual(verdict(aroma, .halal, .strict), .conflicts)
        XCTAssertEqual(verdict(aroma, .vegetarian, .normal), .fits)
        let rum = item("Rum", source: .alcohol, stated: true, alcohol: true)
        XCTAssertEqual(verdict(rum, .halal), .conflicts)
    }

    func testPartialListIsNeverFits() {
        let r = reading([item("Zucker", source: .plant, stated: true)], readable: .partial)
        let results = Rules.results(for: r, overrides: [:], profile: halal)
        XCTAssertEqual(results.first?.worst, .fits)
        XCTAssertEqual(Rules.product(.halal, results: results, reading: r).verdict, .unclear)
        let full = reading([item("Zucker", source: .plant, stated: true)])
        XCTAssertEqual(Rules.product(.halal, results: Rules.results(for: full, overrides: [:], profile: halal), reading: full).verdict, .fits)
    }

    func testOwnChoiceOnDisputedPoints() {
        let shellac = item("Überzugsmittel Schellack", e: "E904")
        let aroma = item("Aroma", alcohol: true)
        let pork = item("Schweinefleisch", source: .pork, stated: true)
        let ok = DietProfile(diets: [.halal], strictness: .strict, topics: [.insect: .acceptable, .alcoholCarrier: .acceptable])
        let avoid = DietProfile(diets: [.halal], strictness: .normal, topics: [.insect: .avoid, .alcoholCarrier: .avoid])
        func v(_ i: ReadIngredient, _ p: DietProfile) -> Verdict {
            Rules.evaluate(i, override: nil, diet: .halal, strictness: p.strictness, topics: p.topics).verdict
        }
        XCTAssertEqual(v(shellac, ok), .fits)
        XCTAssertEqual(v(shellac, avoid), .conflicts)
        XCTAssertEqual(v(aroma, ok), Rules.evaluate(item("Aroma"), override: nil, diet: .halal, strictness: .strict).verdict)
        XCTAssertEqual(v(aroma, avoid), .conflicts)
        // Eine eigene Wahl macht nie etwas Unstrittiges passend.
        XCTAssertEqual(v(pork, ok), .conflicts)
        // Vegan bleibt bei Schellack "passt nicht", egal was gewählt ist (dort nicht strittig).
        XCTAssertEqual(Rules.evaluate(shellac, override: nil, diet: .vegan, strictness: .normal, topics: [.insect: .acceptable]).verdict, .conflicts)
        // Speichern und Lesen über den einen Schlüssel.
        let back = DietProfile.from(dietsRaw: "halal", strictRaw: avoid.strictRaw)
        XCTAssertEqual(back, avoid)
        XCTAssertEqual(DietProfile.from(dietsRaw: "halal", strictRaw: "strict").strictness, .strict)
        XCTAssertEqual(DietProfile(diets: [.vegan], strictness: .normal).relevantTopics, [])
    }

    func testExpiredTableGivesNoAllClear() throws {
        let full = reading([item("Zucker", source: .plant, stated: true)])
        let results = Rules.results(for: full, overrides: [:], profile: halal)
        let formatter = ISO8601DateFormatter()
        let before = try XCTUnwrap(formatter.date(from: "2027-11-30T12:00:00Z"))
        let after = try XCTUnwrap(formatter.date(from: "2027-12-01T12:00:00Z"))
        XCTAssertEqual(Lexicon.shared.validUntil, "2027-11")
        XCTAssertFalse(Lexicon.shared.isExpired(now: before))
        XCTAssertTrue(Lexicon.shared.isExpired(now: after))
        XCTAssertEqual(Rules.product(.halal, results: results, reading: full, now: before).verdict, .fits)
        let expired = Rules.product(.halal, results: results, reading: full, now: after)
        XCTAssertEqual(expired.verdict, .unclear)
        XCTAssertFalse(expired.notes.isEmpty)
        // Ohne Ablaufdatum gilt eine Tabelle als abgelaufen.
        XCTAssertTrue(Lexicon(file: LexiconFile(version: "x", entries: [])).isExpired())
    }

    func testUnknownIngredientNotInTableIsUnclear() {
        let odd = item("Zutat X", source: .unknown)
        XCTAssertEqual(verdict(odd, .halal), .unclear)
        XCTAssertEqual(Rules.evaluate(odd, override: nil, diet: .halal, strictness: .normal).basis, .ai)
    }

    /// Messlatte Nr. 38: Eine KI-Einordnung erscheint als Vermutung, nie als Tatsache (Ergebnis, Export, Karte).
    func testAIGuessIsWordedAsGuessEverywhere() {
        let guessed = item("Fantasiezutat Q", source: .pork)
        let v = Rules.evaluate(guessed, override: nil, diet: .halal, strictness: .normal)
        XCTAssertEqual(v.basis, .ai)
        XCTAssertTrue(v.reason.hasPrefix(T("why.ai", "").trimmingCharacters(in: .whitespaces)))
        let r = reading([guessed])
        let results = Rules.results(for: r, overrides: [:], profile: halal)
        XCTAssertTrue(results[0].guessed)
        XCTAssertTrue(results[0].listLabel.contains(T("basis.ai.short")))
        let check = Check(reading: r, photo: nil)
        XCTAssertTrue(ShelfExport.single(check, profile: halal).contains(T("basis.ai.short")))
        XCTAssertTrue(ShelfExport.text([check], profile: halal).contains(T("basis.ai.short")))
        // Auf der Packung angegeben: keine Vermutung.
        let stated = Rules.results(for: reading([item("Gelatine (Schwein)", source: .pork, stated: true)]), overrides: [:], profile: halal)
        XCTAssertFalse(stated[0].guessed)
    }

    /// Einzahl richtig („1 Zutat“, nicht „1 Zutaten“).
    func testHeadlineSingular() {
        let one = Rules.product(.halal, results: Rules.results(for: reading([item("Schweinefleisch", source: .pork, stated: true)]), overrides: [:], profile: halal),
                                reading: reading([item("Schweinefleisch", source: .pork, stated: true)]))
        XCTAssertEqual(one.headline, T("product.conflicts.one"))
    }

    func testKosherMeatAndDairyTogetherConflicts() {
        let r = reading([item("Rindfleisch", source: .beef, stated: true), item("Sahne", source: .dairy, stated: true)])
        let kosher = DietProfile(diets: [.kosher], strictness: .normal)
        let product = Rules.product(.kosher, results: Rules.results(for: r, overrides: [:], profile: kosher), reading: r)
        XCTAssertEqual(product.verdict, .conflicts)
        XCTAssertFalse(product.notes.isEmpty)
    }

    func testNotAnIngredientListIsNotUsable() throws {
        var r = try demo()
        r.isIngredientList = false
        XCTAssertFalse(r.isUsable)
        var unreadable = try demo()
        unreadable.readable = .unreadable
        XCTAssertFalse(unreadable.isUsable)
    }

    // MARK: Text berichtigen und Hersteller-Frage

    func testTextEditKeepsKnownLinesAndTypesNewOnes() throws {
        let reading = try demo()
        let text = "Zucker\nGelatine\n\nSchweineschmalz"
        let edited = TextEdit.apply(text, to: reading)
        XCTAssertEqual(edited.ingredients.map(\.printed), ["Zucker", "Gelatine", "Schweineschmalz"])
        XCTAssertEqual(edited.ingredients[0].source, .plant, "Bekannte Zeile behält die Angaben der KI")
        let results = Rules.results(for: edited, overrides: [:], profile: halal)
        XCTAssertEqual(results[2].perDiet[.halal]?.verdict, .conflicts)
    }

    func testMakerQuestionIsBuiltOnDevice() throws {
        let reading = try demo()
        let results = Rules.results(for: reading, overrides: [:], profile: halal)
        let questions = MakerQuestion.uniqueQuestions(results)
        XCTAssertFalse(questions.isEmpty)
        XCTAssertEqual(questions.count, Set(questions).count)
        let text = MakerQuestion.text(productName: "Waldbeer-Fruchtgummi", brand: "Beispielmarke", results: results)
        XCTAssertTrue(text.contains("Waldbeer-Fruchtgummi"))
        XCTAssertTrue(text.contains("E471"))
    }

    /// A12: Kein Text der App nennt den günstigen Fall pauschal „passt“ / „fits“ (nur „passt nicht“ / „does not fit“ ist erlaubt).
    func testNoBareFitsWordInAnyText() throws {
        for lang in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            let table = try XCTUnwrap(plist as? [String: String])
            let pattern = try NSRegularExpression(pattern: #"\bpasst\b(?! nicht)|(?<!not )\bfits\b"#, options: [.caseInsensitive])
            for (key, value) in table {
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertNil(pattern.firstMatch(in: value, range: range), "\(lang) \(key): \(value)")
            }
        }
    }

    func testNoReligiousRulingInTexts() throws {
        for lang in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            // Im Bündel liegen die Texte je nach Build als Text- oder Binär-Liste; beides liest PropertyListSerialization.
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            let table = try XCTUnwrap(plist as? [String: String])
            XCTAssertGreaterThan(table.count, 100)
            let text = table.values.joined(separator: "\n").lowercased()
            for word in ["ist halal", "ist koscher", "is halal", "is kosher", "haram", "verboten", "forbidden"] {
                XCTAssertFalse(text.contains(word), "\(lang): \(word)")
            }
        }
    }

    /// ZK-0008: Kein Text der App verwendet Stufenwörter des Leitbilds (Halal/Haram/Mushbooh) oder urteilt über
    /// Gesundheit, Giftigkeit oder Nährwert. Geprüft werden DE und EN aus Localizable.strings, nur ganze Wörter
    /// (Wortgrenzen, ohne Groß- und Kleinschreibung).
    /// Liste: mushbooh; toxisch, toxic; giftig, poisonous; gesund, healthy; ungesund, unhealthy; nährwert, nutri-score.
    /// Wortgrenzen heißen: „gesund“ trifft nicht „Gesundheit“ oder „ungesund“, und kein Zutatenname wird getroffen.
    func testNoVerdictOrHealthWordInTexts() throws {
        let words = ["mushbooh", "toxisch", "toxic", "giftig", "poisonous", "gesund", "healthy", "ungesund", "unhealthy", "nährwert", "nutri-score"]
        let pattern = try NSRegularExpression(pattern: #"(?<!\p{L})(\#(words.joined(separator: "|")))(?!\p{L})"#, options: [.caseInsensitive])
        for lang in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            let table = try XCTUnwrap(plist as? [String: String])
            for (key, value) in table {
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertNil(pattern.firstMatch(in: value, range: range), "\(lang) \(key): \(value)")
            }
        }
    }

    /// Rückfrage ohne Foto: übertragen wird nur die Zutat, nie Profil oder Einstufung.
    func testFollowUpSummaryCarriesNoProfileOrVerdict() throws {
        let label = try demo()
        let gelatine = try XCTUnwrap(label.ingredients.first { Lexicon.shared.match($0)?.id == "e441" } ?? label.ingredients.first)
        let summary = IngredientQuestion.summary(for: gelatine, reading: label)
        XCTAssertTrue(summary.contains(gelatine.printed))
        XCTAssertLessThanOrEqual(summary.count, 2000)
        let lower = summary.lowercased()
        for word in ["halal", "kosher", "koscher", "vegan", "vegetar", "strict", "streng", Verdict.unclear.word.lowercased(), Verdict.conflicts.word.lowercased()] {
            XCTAssertFalse(lower.contains(word), word)
        }
        XCTAssertEqual(IngredientQuestion.recipeID, "halal-frage")
        XCTAssertEqual(IngredientQuestion.suggestions(for: gelatine).count, 3)
        let decoded = try JSONDecoder().decode(IngredientAnswer.self, from: Data(#"{"answer":"x","needs":"weird"}"#.utf8))
        XCTAssertEqual(decoded.needs, .none)
    }

    /// Messlatte Nr. 37: Eine unsichere Prüfung erscheint in keiner Folgeansicht als sicher.
    func testUncertainResultStaysUncertainEverywhere() {
        let partial = reading([item("Zucker", source: .plant, stated: true)], readable: .partial)
        let check = Check(reading: partial, photo: nil)
        // Regal-Gruppe, Startseite und Export lesen denselben Zustand: "nicht vollständig gelesen", nie "passt".
        XCTAssertEqual(Rules.overall(partial, overrides: [:], profile: halal), .unclear)
        XCTAssertEqual(Rules.status(check, profile: halal), .incomplete)
        let results = Rules.results(for: partial, overrides: [:], profile: halal)
        let product = Rules.product(.halal, results: results, reading: partial)
        XCTAssertTrue(product.incomplete)
        XCTAssertEqual(product.headline, T("product.incomplete"))
        // Schwein bleibt "passt nicht", auch wenn die Liste unvollständig ist.
        let porkPartial = reading([item("Schweinefleisch", source: .pork, stated: true)], readable: .partial)
        XCTAssertEqual(Rules.status(porkPartial, overrides: [:], profile: halal), .conflicts)
        // Vollständig gelesen und unbedenklich: passt (Gegenrichtung).
        let full = reading([item("Zucker", source: .plant, stated: true)])
        XCTAssertEqual(Rules.status(full, overrides: [:], profile: halal), .fits)
        // Regal-Export: nicht "passt", Grund dabei.
        let list = ShelfExport.text([check], profile: halal)
        XCTAssertFalse(list.contains("· \(CheckStatus.fits.word) ·"))
        XCTAssertTrue(list.contains("· \(CheckStatus.incomplete.word) ·"))
        XCTAssertTrue(list.contains(T("note.partial")))
        // Einzelnes Ergebnis teilen: keine Entwarnung.
        let single = ShelfExport.single(check, profile: halal)
        XCTAssertFalse(single.contains(T("product.fits")))
        XCTAssertTrue(single.contains(T("note.partial")))
        // A12: Das Schild in Regal und Einkaufsliste sagt nie pauschal „passt“, sondern nur, dass nichts Fragliches gefunden wurde.
        // Und kein Wort für den günstigen Fall sagt pauschal „passt“ (Ergebnis, Lexikon, „damals …“, Export).
        for word in [CheckStatus.fits.word, Verdict.fits.word] {
            XCTAssertFalse(["passt", "fits"].contains(word.lowercased()), word)
        }
        XCTAssertFalse(ShelfExport.text([Check(reading: full, photo: nil)], profile: halal).lowercased().contains("· passt ·"))
        // Einkaufsliste: derselbe Zustand.
        check.onList = true
        let shopping = ShelfExport.shoppingList([check], profile: halal)
        XCTAssertTrue(shopping.contains(CheckStatus.incomplete.word))
        XCTAssertFalse(shopping.contains(CheckStatus.fits.word))
        check.productName = "Kekse"
        check.brand = "Testmarke"
        let lines = ShelfExport.shoppingList([check], profile: halal)
        XCTAssertEqual(lines.components(separatedBy: "Testmarke").count, 2, "die Marke steht nur einmal da")
    }

    /// Ist die App gerade offen, zeigt iOS eine fällige Erinnerung nur mit diesem Empfänger.
    @MainActor
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// Tempo im Laden: dasselbe Produkt wird am Namen wiedererkannt, ein anderes nicht.
    func testRecognisesEarlierCheckOfSameProduct() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let old = Check(reading: try demo(), photo: nil)
        old.date = Date(timeIntervalSinceNow: -86_400 * 30)
        context.insert(old)
        try context.save()
        let again = Check(reading: try demo(), photo: nil)
        again.productName = old.productName.uppercased()
        XCTAssertTrue(ScanResultScreen.earlier(than: again, in: context) === old)
        let other = Check(reading: try demo(), photo: nil)
        other.productName = "Ganz anderes Produkt"
        XCTAssertNil(ScanResultScreen.earlier(than: other, in: context))
    }

    func testShelfExportListsProductsAndOpenPoints() throws {
        let check = Check(reading: try demo(), photo: nil)
        check.onShelf = true
        let text = ShelfExport.text([check], profile: halal)
        XCTAssertTrue(text.contains("Waldbeer-Fruchtgummi"))
        XCTAssertTrue(text.contains("★"))
        XCTAssertTrue(text.contains("E471"))
    }
}
