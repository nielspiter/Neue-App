import XCTest
import SwiftData
@testable import Zutatenklar

/// DA-0012: Logik in Rules.swift (Stufen, Zustände, Abgleich, Produktergebnis, Herstellerfrage).
/// Meist mit einer eigenen kleinen Tabelle, damit weder die echte Tabelle noch das Datum das Ergebnis verändern.
final class Z2CoverageRulesTests: XCTestCase {
    private func entry(_ id: String, e: String = "", keys: [String], origins: [Source],
                       halal: RuleValue = .ok, kosher: RuleValue = .ok, vegetarian: RuleValue = .ok, vegan: RuleValue = .ok,
                       ask: String = "") -> LexiconEntry {
        LexiconEntry(id: id, e: e, keys: keys, de: "Name \(id)", en: "Name \(id)", origins: origins,
                     halal: halal, kosher: kosher, vegetarian: vegetarian, vegan: vegan,
                     whyDe: "Grund \(id)", whyEn: "Reason \(id)", askDe: ask, askEn: ask, group: "g")
    }

    private func lexicon(_ entries: [LexiconEntry] = [], validUntil: String? = "2099-12") -> Lexicon {
        Lexicon(file: LexiconFile(version: "test", validUntil: validUntil, entries: entries))
    }

    private func item(_ printed: String, e: String = "", source: Source = .unknown, stated: Bool = false, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: e, source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient], readable: Readability = .full, name: String = "Test") -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: name, brand: "", labelLanguage: "de"),
                     rawText: "", ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func eval(_ ingredient: ReadIngredient, _ diet: Diet = .halal, _ strictness: Strictness = .normal,
                      override: Override? = nil, topics: [Topic: TopicChoice] = [:], lexicon: Lexicon? = nil) -> DietVerdict {
        Rules.evaluate(ingredient, override: override, diet: diet, strictness: strictness, topics: topics, lexicon: lexicon ?? self.lexicon())
    }

    // MARK: Verdict, Basis, CheckStatus

    func testVerdictOrderingWordsAndSymbols() {
        XCTAssertLessThan(Verdict.fits, .unclear)
        XCTAssertLessThan(Verdict.unclear, .conflicts)
        XCTAssertEqual([Verdict.conflicts, .fits, .unclear].max(), .conflicts)
        XCTAssertEqual(Verdict.allCases.sorted(), [.fits, .unclear, .conflicts])
        XCTAssertEqual(Verdict.fits.word, T("verdict.fits"))
        XCTAssertEqual(Verdict.unclear.word, T("verdict.unclear"))
        XCTAssertEqual(Verdict.conflicts.word, T("verdict.conflicts"))
        XCTAssertEqual(Set(Verdict.allCases.map(\.symbol)).count, 3)
        XCTAssertEqual(Set(Verdict.allCases.map(\.word)).count, 3)
    }

    func testBasisTitlesExistForAllCases() {
        for basis in [Basis.table, .label, .user, .ai] {
            XCTAssertEqual(basis.title, T("basis.\(basis.rawValue)"))
            XCTAssertNotEqual(basis.title, "basis.\(basis.rawValue)", "Übersetzung fehlt")
        }
    }

    func testCheckStatusOrderKeyToneAndSymbol() {
        XCTAssertEqual(CheckStatus.allCases, [.fits, .unclear, .incomplete, .conflicts])
        XCTAssertLessThan(CheckStatus.unclear, .incomplete)
        XCTAssertLessThan(CheckStatus.incomplete, .conflicts)
        XCTAssertEqual(CheckStatus.allCases.map(\.key), ["fits", "unclear", "incomplete", "conflicts"])
        XCTAssertEqual(CheckStatus.allCases.map(\.tone), [.fits, .unclear, .unclear, .conflicts])
        XCTAssertEqual(CheckStatus.fits.symbol, Verdict.fits.symbol)
        XCTAssertEqual(CheckStatus.unclear.symbol, Verdict.unclear.symbol)
        XCTAssertEqual(CheckStatus.conflicts.symbol, Verdict.conflicts.symbol)
        XCTAssertNotEqual(CheckStatus.incomplete.symbol, Verdict.unclear.symbol, "unvollständig hat ein eigenes Zeichen")
        for s in CheckStatus.allCases {
            XCTAssertEqual(s.word, T("status.\(s.key)"))
            XCTAssertNotEqual(s.word, "status.\(s.key)")
        }
        XCTAssertNotEqual(CheckStatus.incomplete.word, CheckStatus.fits.word, "nicht vollständig gelesen ist nie 'passt'")
    }

    // MARK: sourceRule

    func testSourceRuleForPlantAndSyntheticIsAlwaysOk() {
        for source in [Source.plant, .syntheticOrMineral, .microbial] {
            for diet in Diet.allCases { XCTAssertEqual(Rules.sourceRule(source, diet), .ok, "\(source) \(diet)") }
        }
    }

    func testSourceRuleDairyEggBee() {
        for source in [Source.dairy, .egg, .bee] {
            XCTAssertEqual(Rules.sourceRule(source, .vegan), .no)
            for diet in [Diet.halal, .kosher, .vegetarian] { XCTAssertEqual(Rules.sourceRule(source, diet), .ok) }
        }
    }

    func testSourceRuleFishShellfishInsect() {
        XCTAssertEqual(Rules.sourceRule(.fish, .halal), .ok)
        XCTAssertEqual(Rules.sourceRule(.fish, .kosher), .unclear)
        XCTAssertEqual(Rules.sourceRule(.fish, .vegetarian), .no)
        XCTAssertEqual(Rules.sourceRule(.fish, .vegan), .no)
        XCTAssertEqual(Rules.sourceRule(.shellfish, .halal), .okStrictUnclear)
        XCTAssertEqual(Rules.sourceRule(.shellfish, .kosher), .no)
        XCTAssertEqual(Rules.sourceRule(.shellfish, .vegetarian), .no)
        XCTAssertEqual(Rules.sourceRule(.insect, .halal), .unclearStrictNo)
        XCTAssertEqual(Rules.sourceRule(.insect, .kosher), .no)
        XCTAssertEqual(Rules.sourceRule(.insect, .vegan), .no)
    }

    func testSourceRuleMeat() {
        for diet in Diet.allCases { XCTAssertEqual(Rules.sourceRule(.pork, diet), .no) }
        for source in [Source.beef, .poultry, .otherMeat, .animalUnspecified] {
            XCTAssertEqual(Rules.sourceRule(source, .halal), .unclear, "\(source)")
            XCTAssertEqual(Rules.sourceRule(source, .kosher), .unclear, "\(source)")
            XCTAssertEqual(Rules.sourceRule(source, .vegetarian), .no, "\(source)")
            XCTAssertEqual(Rules.sourceRule(source, .vegan), .no, "\(source)")
        }
    }

    func testSourceRuleAlcoholAndUnknown() {
        XCTAssertEqual(Rules.sourceRule(.alcohol, .halal), .no)
        XCTAssertEqual(Rules.sourceRule(.alcohol, .kosher), .okStrictUnclear)
        XCTAssertEqual(Rules.sourceRule(.alcohol, .vegan), .okStrictUnclear)
        XCTAssertEqual(Rules.sourceRule(.alcohol, .vegetarian), .ok)
        for diet in Diet.allCases { XCTAssertEqual(Rules.sourceRule(.unknown, diet), .unclear) }
    }

    func testSourceRuleCoversEverySourceAndDiet() {
        // Fängt neue Herkünfte ab, die in der Regeltabelle vergessen würden: Es darf nie "ok" für unbekannte Tiere herauskommen.
        for source in Source.allCases {
            for diet in Diet.allCases {
                let rule = Rules.sourceRule(source, diet)
                if source.isMeat && diet == .vegan { XCTAssertEqual(rule, .no) }
                if source.isMeat && diet == .vegetarian { XCTAssertEqual(rule, .no) }
            }
        }
    }

    // MARK: evaluate

    func testEvaluateWithoutEntryIsAGuessFromTheAI() {
        let result = eval(item("Xqzvb", source: .plant))
        XCTAssertEqual(result.verdict, .unclear, "eine Vermutung der KI reicht nie für „nichts Fragliches“")
        XCTAssertEqual(result.basis, .ai)
        XCTAssertEqual(result.reason, T("why.ai", T("why.plant")))
        XCTAssertFalse(result.disputed)
        XCTAssertEqual(eval(item("Xqzvb")).verdict, .unclear, "unbekannte Herkunft bleibt fraglich")
        XCTAssertEqual(eval(item("Xqzvb", source: .pork)).verdict, .conflicts)
    }

    func testEvaluateStatedSourceHasBasisLabel() {
        let result = eval(item("Xqzvb", source: .pork, stated: true))
        XCTAssertEqual(result.basis, .label)
        XCTAssertEqual(result.verdict, .conflicts)
        XCTAssertEqual(result.reason, T("why.pork"))
    }

    func testEvaluateStatedButUnknownSourceStaysAGuess() {
        let result = eval(item("Xqzvb", source: .unknown, stated: true))
        XCTAssertEqual(result.basis, .ai)
        XCTAssertEqual(result.verdict, .unclear)
    }

    func testEvaluateUsesTableEntryAndItsReason() {
        let table = lexicon([entry("gel", keys: ["gelatine"], origins: [.pork], halal: .no, vegetarian: .no)])
        let result = eval(item("Gelatine"), .halal, lexicon: table)
        XCTAssertEqual(result.verdict, .conflicts)
        XCTAssertEqual(result.basis, .table)
        XCTAssertEqual(result.reason, table.entries[0].why)
        XCTAssertEqual(eval(item("Gelatine"), .kosher, lexicon: table).verdict, .fits, "Regel gilt je Ernährungsweise")
    }

    func testStatedSourceBeatsAmbiguousEntryButNotAClearOne() {
        let table = lexicon([entry("emu", e: "E471", keys: ["emulgator"], origins: [.plant, .animalUnspecified], halal: .unclear, vegan: .unclear),
                             entry("gel", keys: ["gelatine"], origins: [.pork], halal: .no)])
        let unstated = eval(item("Emulgator", e: "E471"), lexicon: table)
        XCTAssertEqual(unstated.verdict, .unclear)
        XCTAssertEqual(unstated.basis, .table)
        let plant = eval(item("Emulgator", e: "E471", source: .plant, stated: true), lexicon: table)
        XCTAssertEqual(plant.verdict, .fits)
        XCTAssertEqual(plant.basis, .label)
        let clear = eval(item("Gelatine", source: .plant, stated: true), lexicon: table)
        XCTAssertEqual(clear.verdict, .conflicts, "eindeutiger Tabelleneintrag wird nicht überstimmt")
        XCTAssertEqual(clear.basis, .table)
    }

    func testOverrideBeatsLabelAndHasBasisUser() {
        let table = lexicon([entry("emu", e: "E471", keys: ["emulgator"], origins: [.plant, .animalUnspecified], halal: .unclear)])
        let ingredient = item("Emulgator", e: "E471", source: .pork, stated: true)
        let result = eval(ingredient, override: Override(source: .plant, alcoholFree: true), lexicon: table)
        XCTAssertEqual(result.basis, .user)
        XCTAssertEqual(result.verdict, .fits)
        XCTAssertEqual(eval(ingredient, override: Override(source: .pork, alcoholFree: true), lexicon: table).verdict, .conflicts)
        // Eine Angabe "unbekannt" ersetzt keine Tabelle.
        let unknown = eval(item("Emulgator", e: "E471"), override: Override(source: .unknown, alcoholFree: true), lexicon: table)
        XCTAssertEqual(unknown.basis, .table)
    }

    func testDisputedPointFollowsOwnChoice() {
        let insect = item("Xqzvb", source: .insect, stated: true)
        XCTAssertEqual(eval(insect, .halal, .normal).verdict, .unclear)
        XCTAssertEqual(eval(insect, .halal, .strict).verdict, .conflicts)
        let fine = eval(insect, .halal, .strict, topics: [.insect: .acceptable])
        XCTAssertEqual(fine.verdict, .fits)
        XCTAssertTrue(fine.disputed)
        XCTAssertEqual(fine.basis, .label)
        XCTAssertTrue(fine.reason.contains(T("topic.applied.ok", Topic.insect.title)))
        let avoid = eval(insect, .halal, .normal, topics: [.insect: .avoid])
        XCTAssertEqual(avoid.verdict, .conflicts)
        XCTAssertTrue(avoid.reason.contains(T("topic.applied.avoid", Topic.insect.title)))
        XCTAssertEqual(eval(insect, .halal, .strict, topics: [.insect: .auto]).verdict, .conflicts, ".auto = allgemeine Strenge")
        XCTAssertEqual(eval(insect, .halal, .normal, topics: [.shellfish: .avoid]).verdict, .unclear, "anderer Punkt ändert nichts")
    }

    func testUnknownOriginPrecautionKeepsUncertaintyVisible() {
        // „Als fraglich anzeigen“: unbekannte Herkunft bleibt fraglich.
        let unknown = item("Xqzvb")
        XCTAssertEqual(eval(unknown, .halal, .normal).verdict, .unclear)
        // „Vorsorglich ausschließen“: passt nicht, der Grund nennt die Vorsicht.
        let precaution = eval(unknown, .halal, .strict)
        XCTAssertEqual(precaution.verdict, .conflicts)
        XCTAssertTrue(precaution.reason.contains(T("why.precaution")))
        // Mehrdeutiger Tabelleneintrag (z. B. Gelatine ohne Tierart) ebenso.
        let table = lexicon([entry("gel", keys: ["gelatine"], origins: [.pork, .beef], halal: .unclear)])
        XCTAssertEqual(eval(item("Gelatine"), .halal, .normal, lexicon: table).verdict, .unclear)
        XCTAssertEqual(eval(item("Gelatine"), .halal, .strict, lexicon: table).verdict, .conflicts)
        // Angegebene Herkunft wird nie vorsorglich ausgeschlossen.
        XCTAssertEqual(eval(item("Gelatine", source: .beef, stated: true), .vegetarian, .strict, lexicon: table).verdict, .conflicts)
        XCTAssertEqual(eval(item("Xqzvb", source: .plant, stated: true), .halal, .strict).verdict, .fits)
        // Eindeutiger Tabelleneintrag mit „fraglich“ (Herkunft bekannt, Regel offen) bleibt fraglich.
        let known = lexicon([entry("x", keys: ["xstoff"], origins: [.plant], halal: .unclear)])
        XCTAssertEqual(eval(item("Xstoff"), .halal, .strict, lexicon: known).verdict, .unclear)
    }

    func testTopicChoiceIgnoredForUndisputedRules() {
        // Schwein ist nie strittig, auch wenn jemand "Insekten sind in Ordnung" gewählt hat.
        XCTAssertEqual(eval(item("Xqzvb", source: .pork, stated: true), topics: [.insect: .acceptable, .shellfish: .acceptable]).verdict, .conflicts)
        // Kosher + Insekt ist .no (nicht strittig): die Wahl ändert nichts.
        XCTAssertEqual(eval(item("Xqzvb", source: .insect, stated: true), .kosher, topics: [.insect: .acceptable]).verdict, .conflicts)
    }

    func testShellfishChoiceForHalal() {
        let shrimp = item("Xqzvb", source: .shellfish, stated: true)
        XCTAssertEqual(eval(shrimp, .halal, .normal).verdict, .fits)
        XCTAssertEqual(eval(shrimp, .halal, .strict).verdict, .unclear)
        XCTAssertEqual(eval(shrimp, .halal, .normal, topics: [.shellfish: .avoid]).verdict, .conflicts)
        XCTAssertEqual(eval(shrimp, .halal, .strict, topics: [.shellfish: .acceptable]).verdict, .fits)
    }

    func testAlcoholCarrierRules() {
        let aroma = item("Xqzvb", source: .plant, stated: true, alcohol: true)
        let normal = eval(aroma, .halal, .normal)
        XCTAssertEqual(normal.verdict, .unclear, "angegebener Alkohol ist nie eine Entwarnung")
        XCTAssertTrue(normal.disputed)
        XCTAssertEqual(normal.reason, T("why.alcohol_carrier"))
        XCTAssertEqual(eval(aroma, .halal, .strict).verdict, .conflicts)
        XCTAssertEqual(eval(aroma, .halal, .normal, topics: [.alcoholCarrier: .avoid]).verdict, .conflicts)
        let acceptable = eval(aroma, .halal, .strict, topics: [.alcoholCarrier: .acceptable])
        XCTAssertEqual(acceptable.verdict, .fits)
        XCTAssertFalse(acceptable.disputed)
        // Nur Halal ist betroffen.
        for diet in [Diet.kosher, .vegetarian, .vegan] {
            XCTAssertEqual(eval(aroma, diet, .strict, topics: [.alcoholCarrier: .avoid]).verdict, .fits, "\(diet)")
        }
    }

    func testAlcoholCarrierNeverImprovesWorseVerdict() {
        let pork = item("Xqzvb", source: .pork, stated: true, alcohol: true)
        XCTAssertEqual(eval(pork, .halal, .normal, topics: [.alcoholCarrier: .acceptable]).verdict, .conflicts)
        let unknown = item("Xqzvb", source: .unknown, alcohol: true)
        XCTAssertEqual(eval(unknown, .halal, .normal, topics: [.alcoholCarrier: .acceptable]).verdict, .unclear)
        XCTAssertEqual(eval(unknown, .halal, .normal, topics: [.alcoholCarrier: .avoid]).verdict, .conflicts)
    }

    func testAlcoholItselfIsNotTreatedAsCarrier() {
        let wine = item("Xqzvb", source: .alcohol, stated: true, alcohol: true)
        let result = eval(wine, .halal, .normal, topics: [.alcoholCarrier: .acceptable])
        XCTAssertEqual(result.verdict, .conflicts, "Alkohol selbst bleibt für Halal ein Konflikt")
        let table = lexicon([entry("wine", keys: ["wein"], origins: [.alcohol], halal: .no)])
        XCTAssertEqual(eval(item("Wein", alcohol: true), .halal, .normal, topics: [.alcoholCarrier: .acceptable], lexicon: table).verdict, .conflicts)
    }

    func testOverrideAlcoholFreeRemovesCarrierNote() {
        let aroma = item("Xqzvb", source: .plant, stated: true, alcohol: true)
        let free = eval(aroma, .halal, .strict, override: Override(source: .plant, alcoholFree: true))
        XCTAssertEqual(free.verdict, .fits)
        XCTAssertFalse(free.disputed)
        let notFree = eval(aroma, .halal, .strict, override: Override(source: .plant, alcoholFree: false))
        XCTAssertEqual(notFree.verdict, .conflicts)
        // Ohne Alkohol-Merkmal auf der Zutat bewirkt "alkoholfrei" nichts.
        XCTAssertEqual(eval(item("Xqzvb", source: .plant, stated: true), .halal, .strict, override: Override(source: .plant, alcoholFree: false)).verdict, .fits)
    }

    func testEvaluateIsDeterministic() {
        let ingredient = item("Xqzvb", source: .insect, stated: true, alcohol: true)
        XCTAssertEqual(eval(ingredient, .halal, .strict), eval(ingredient, .halal, .strict))
    }

    // MARK: topic und verdict(entry)

    func testTopicAssignment() {
        XCTAssertEqual(Rules.topic(source: .insect, entry: nil), .insect)
        XCTAssertEqual(Rules.topic(source: .shellfish, entry: nil), .shellfish)
        XCTAssertNil(Rules.topic(source: .plant, entry: nil))
        XCTAssertNil(Rules.topic(source: .alcohol, entry: nil), "Alkohol wird getrennt behandelt")
        XCTAssertEqual(Rules.topic(source: .unknown, entry: entry("i", keys: ["i"], origins: [.insect])), .insect)
        XCTAssertEqual(Rules.topic(source: .unknown, entry: entry("s", keys: ["s"], origins: [.plant, .shellfish])), .shellfish)
        XCTAssertNil(Rules.topic(source: .unknown, entry: entry("p", keys: ["p"], origins: [.plant])))
    }

    func testVerdictForTableEntryHonoursOwnChoice() {
        let carmine = entry("e120", e: "E120", keys: ["karmin"], origins: [.insect], halal: .unclearStrictNo, kosher: .no)
        func profile(_ strictness: Strictness, _ choice: TopicChoice? = nil) -> DietProfile {
            DietProfile(diets: [.halal], strictness: strictness, topics: choice.map { [.insect: $0] } ?? [:])
        }
        XCTAssertEqual(Rules.verdict(carmine, diet: .halal, profile: profile(.normal)), .unclear)
        XCTAssertEqual(Rules.verdict(carmine, diet: .halal, profile: profile(.strict)), .conflicts)
        XCTAssertEqual(Rules.verdict(carmine, diet: .halal, profile: profile(.strict, .acceptable)), .fits)
        XCTAssertEqual(Rules.verdict(carmine, diet: .halal, profile: profile(.normal, .avoid)), .conflicts)
        XCTAssertEqual(Rules.verdict(carmine, diet: .kosher, profile: profile(.normal, .acceptable)), .conflicts, "nicht strittig für Kosher")
    }

    func testVerdictForUndisputedEntryIgnoresChoices() {
        let salt = entry("salt", keys: ["salz"], origins: [.syntheticOrMineral], halal: .unclear)
        let profile = DietProfile(diets: [.halal], strictness: .normal, topics: [.insect: .acceptable, .shellfish: .avoid])
        XCTAssertEqual(Rules.verdict(salt, diet: .halal, profile: profile), .unclear)
    }

    // MARK: results, key

    func testKeyIgnoresCaseAccentsAndPunctuation() {
        XCTAssertEqual(Rules.key(item("Gélatine, (Schwein)")), "gelatine schwein")
        XCTAssertEqual(Rules.key(item("GELATINE")), Rules.key(item("gelatine")))
    }

    func testResultsHaveIndexPerDietAndOverrideFlag() {
        let list = reading([item("Zucker", source: .plant, stated: true), item("Gelatine"), item("Käse", source: .dairy, stated: true)])
        let profile = DietProfile(diets: [.vegan, .halal], strictness: .normal)
        let overrides = [Rules.key(item("Gelatine")): Override(source: .plant, alcoholFree: true)]
        let results = Rules.results(for: list, overrides: overrides, profile: profile, lexicon: lexicon())
        XCTAssertEqual(results.map(\.index), [0, 1, 2])
        XCTAssertEqual(results.map(\.id), [0, 1, 2])
        XCTAssertEqual(results.map(\.overridden), [false, true, false])
        for r in results { XCTAssertEqual(Set(r.perDiet.keys), [.halal, .vegan]) }
        XCTAssertEqual(results[1].perDiet[.vegan]?.basis, .user)
        XCTAssertEqual(results[2].perDiet[.vegan]?.verdict, .conflicts)
        XCTAssertEqual(results[2].perDiet[.halal]?.verdict, .fits)
    }

    func testResultsPassTopicChoicesFromProfile() {
        let list = reading([item("Xqzvb", source: .insect, stated: true)])
        let strict = DietProfile(diets: [.halal], strictness: .strict)
        let tolerant = DietProfile(diets: [.halal], strictness: .strict, topics: [.insect: .acceptable])
        XCTAssertEqual(Rules.results(for: list, overrides: [:], profile: strict, lexicon: lexicon())[0].worst, .conflicts)
        XCTAssertEqual(Rules.results(for: list, overrides: [:], profile: tolerant, lexicon: lexicon())[0].worst, .fits)
    }

    // MARK: IngredientResult

    func testIngredientResultNamesAndGuessLabel() {
        let table = lexicon([entry("e471", e: "E471", keys: ["emulgator"], origins: [.plant, .animalUnspecified], halal: .unclear)])
        let list = reading([item("Emulgator", e: "E471"), item("Xqzvb", e: "E999"), item("Zucker", source: .plant)])
        let results = Rules.results(for: list, overrides: [:], profile: DietProfile(diets: [.halal], strictness: .normal), lexicon: table)
        XCTAssertEqual(results[0].displayName, "Emulgator (E471)")
        XCTAssertEqual(results[1].displayName, "Xqzvb (E999)")
        XCTAssertEqual(results[2].displayName, "Zucker")
        XCTAssertFalse(results[0].guessed)
        XCTAssertTrue(results[2].guessed, "KI-Einordnung ist eine Vermutung")
        XCTAssertEqual(results[0].listLabel, "Emulgator (E471) (\(Verdict.unclear.word))")
        XCTAssertEqual(results[2].listLabel, "Zucker (\(Verdict.unclear.word), \(T("basis.ai.short")))", "eigene Test-Tabelle ohne schlichte Lebensmittel")
    }

    func testIngredientResultWorstTakesTheWorstDiet() {
        let results = Rules.results(for: reading([item("Xqzvb", source: .dairy, stated: true)]), overrides: [:],
                                    profile: DietProfile(diets: [.halal, .vegan], strictness: .normal), lexicon: lexicon())
        XCTAssertEqual(results[0].worst, .conflicts)
        let none = IngredientResult(index: 0, ingredient: item("a"), entry: nil, perDiet: [:], overridden: false)
        XCTAssertEqual(none.worst, .fits, "ohne Einstufung gibt es keinen Befund")
        XCTAssertFalse(none.guessed)
    }

    func testIngredientResultQuestionOnlyWhenUnclear() {
        let table = lexicon([entry("emu", e: "E471", keys: ["emulgator"], origins: [.plant, .animalUnspecified], halal: .unclear, ask: "Woraus ist der Emulgator?"),
                             entry("noask", keys: ["noask"], origins: [.plant], halal: .unclear, ask: "")])
        let list = reading([item("Emulgator", e: "E471"), item("Noask"), item("Xqzvb"), item("Zucker", source: .plant, stated: true)])
        let results = Rules.results(for: list, overrides: [:], profile: DietProfile(diets: [.halal], strictness: .normal), lexicon: table)
        XCTAssertEqual(results[0].question, "Woraus ist der Emulgator?")
        XCTAssertEqual(results[1].question, T("ask.generic", "Noask"), "leere Tabellenfrage fällt auf die allgemeine Frage zurück")
        XCTAssertEqual(results[2].question, T("ask.generic", "Xqzvb"))
        XCTAssertNil(results[3].question)
    }

    // MARK: product

    private func product(_ diet: Diet, _ list: LabelReading, lexicon: Lexicon? = nil, now: Date = Date(), strictness: Strictness = .normal) -> ProductResult {
        let table = lexicon ?? self.lexicon()
        let profile = DietProfile(diets: [diet], strictness: strictness)
        let results = Rules.results(for: list, overrides: [:], profile: profile, lexicon: table)
        return Rules.product(diet, results: results, reading: list, lexicon: table, now: now)
    }

    func testProductFitsOnlyWhenFullyReadAndNotExpired() {
        let list = reading([item("Zucker", source: .plant, stated: true)])
        let result = product(.halal, list)
        XCTAssertEqual(result.verdict, .fits)
        XCTAssertFalse(result.incomplete)
        XCTAssertTrue(result.notes.isEmpty)
        XCTAssertEqual(result.unclearCount, 0)
        XCTAssertEqual(result.conflictCount, 0)
        XCTAssertEqual(result.headline, T("product.fits"))
    }

    func testProductPartialReadingNeverFits() {
        let list = reading([item("Zucker", source: .plant, stated: true)], readable: .partial)
        let result = product(.halal, list)
        XCTAssertEqual(result.verdict, .unclear)
        XCTAssertTrue(result.incomplete)
        XCTAssertEqual(result.notes, [T("note.partial")])
        XCTAssertEqual(result.headline, T("product.incomplete"))
    }

    func testProductEmptyListIsIncompleteAndUnclear() {
        let result = product(.vegan, reading([]))
        XCTAssertEqual(result.verdict, .unclear)
        XCTAssertTrue(result.incomplete)
        XCTAssertEqual(result.notes, [T("note.partial")])
    }

    func testProductConflictBeatsIncompleteHeadline() {
        let list = reading([item("Xqzvb", source: .pork, stated: true)], readable: .partial)
        let result = product(.halal, list)
        XCTAssertEqual(result.verdict, .conflicts)
        XCTAssertTrue(result.incomplete)
        XCTAssertEqual(result.headline, T("product.conflicts.one"))
        XCTAssertEqual(result.conflictCount, 1)
    }

    func testProductExpiredTableGivesNoAllClear() {
        let table = lexicon(validUntil: "2020-01")
        let list = reading([item("Zucker", source: .plant, stated: true)])
        let result = product(.halal, list, lexicon: table, now: Date())
        XCTAssertEqual(result.verdict, .unclear)
        XCTAssertEqual(result.notes, [T("note.expired", "2020-01")])
        XCTAssertFalse(result.incomplete, "abgelaufen ist nicht unvollständig gelesen")
        let withoutDate = product(.halal, list, lexicon: lexicon(validUntil: nil))
        XCTAssertEqual(withoutDate.notes, [T("note.expired", "–")])
    }

    func testProductExpiredDoesNotHideConflicts() {
        let list = reading([item("Xqzvb", source: .pork, stated: true)])
        XCTAssertEqual(product(.halal, list, lexicon: lexicon(validUntil: "2020-01")).verdict, .conflicts)
    }

    func testProductCountsAndHeadlines() {
        let unclear = reading([item("A1"), item("B2"), item("C3", source: .plant, stated: true)])
        let u = product(.halal, unclear)
        XCTAssertEqual(u.verdict, .unclear)
        XCTAssertEqual(u.unclearCount, 2)
        XCTAssertEqual(u.headline, T("product.unclear.n", 2))
        let one = product(.halal, reading([item("A1"), item("C3", source: .plant, stated: true)]))
        XCTAssertEqual(one.unclearCount, 1)
        XCTAssertEqual(one.headline, T("product.unclear.one"))
        let conflicts = product(.vegan, reading([item("M1", source: .dairy, stated: true), item("E1", source: .egg, stated: true)]))
        XCTAssertEqual(conflicts.conflictCount, 2)
        XCTAssertEqual(conflicts.headline, T("product.conflicts.n", 2))
    }

    func testProductResultHeadlineBranches() {
        func make(_ verdict: Verdict, unclear: Int = 0, conflicts: Int = 0, incomplete: Bool = false) -> ProductResult {
            ProductResult(diet: .halal, verdict: verdict, unclearCount: unclear, conflictCount: conflicts, notes: [], incomplete: incomplete)
        }
        XCTAssertEqual(make(.fits).headline, T("product.fits"))
        XCTAssertEqual(make(.unclear, unclear: 0).headline, T("product.unclear"))
        XCTAssertEqual(make(.unclear, unclear: 1).headline, T("product.unclear.one"))
        XCTAssertEqual(make(.unclear, unclear: 4).headline, T("product.unclear.n", 4))
        XCTAssertEqual(make(.conflicts, conflicts: 1).headline, T("product.conflicts.one"))
        XCTAssertEqual(make(.conflicts, conflicts: 3).headline, T("product.conflicts.n", 3))
        XCTAssertEqual(make(.fits, incomplete: true).headline, T("product.incomplete"))
        XCTAssertEqual(make(.unclear, unclear: 2, incomplete: true).headline, T("product.incomplete"))
        XCTAssertEqual(make(.conflicts, conflicts: 2, incomplete: true).headline, T("product.conflicts.n", 2))
    }

    func testKosherMeatAndDairyConflictOnlyForKosher() {
        let list = reading([item("Xqzvb", source: .beef, stated: true), item("Käse", source: .dairy, stated: true)])
        let kosher = product(.kosher, list)
        XCTAssertEqual(kosher.verdict, .conflicts)
        XCTAssertTrue(kosher.notes.contains(T("note.meat_dairy")))
        XCTAssertEqual(kosher.conflictCount, 1, "mindestens ein Konflikt wird gezählt, wenn nur die Mischung stört")
        let halal = product(.halal, list)
        XCTAssertFalse(halal.notes.contains(T("note.meat_dairy")))
        XCTAssertNotEqual(halal.verdict, .conflicts)
    }

    func testKosherMeatAndDairyFromTableOrigins() {
        let table = lexicon([entry("beef", keys: ["rindfett"], origins: [.beef], kosher: .unclear),
                             entry("milk", keys: ["molke"], origins: [.dairy]),
                             entry("amb", keys: ["emulgator"], origins: [.beef, .plant], kosher: .unclear)])
        let both = product(.kosher, reading([item("Rindfett"), item("Molke")]), lexicon: table)
        XCTAssertEqual(both.verdict, .conflicts)
        // Mehrdeutiger Eintrag zählt nicht als sicheres Fleisch.
        let ambiguous = product(.kosher, reading([item("Emulgator"), item("Molke")]), lexicon: table)
        XCTAssertFalse(ambiguous.notes.contains(T("note.meat_dairy")))
        let onlyMeat = product(.kosher, reading([item("Rindfett")]), lexicon: table)
        XCTAssertFalse(onlyMeat.notes.contains(T("note.meat_dairy")))
    }

    // MARK: overall und status

    func testOverallTakesTheWorstDietAndStatusMapsIt() {
        let list = reading([item("Xqzvb", source: .dairy, stated: true)])
        let profile = DietProfile(diets: [.halal, .vegan], strictness: .normal)
        XCTAssertEqual(Rules.overall(list, overrides: [:], profile: profile), .conflicts)
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: profile), .conflicts)
    }

    func testStatusIncompleteAndUnclear() {
        let profile = DietProfile(diets: [.halal], strictness: .normal)
        XCTAssertEqual(Rules.status(reading([item("Xqzvb", source: .plant, stated: true)], readable: .unreadable), overrides: [:], profile: profile), .incomplete)
        XCTAssertEqual(Rules.status(reading([item("Xqzvb", source: .plant, stated: true)], readable: .partial), overrides: [:], profile: profile), .incomplete)
        XCTAssertEqual(Rules.status(reading([]), overrides: [:], profile: profile), .incomplete)
        XCTAssertEqual(Rules.status(reading([item("Xqzvb")]), overrides: [:], profile: profile), .unclear)
    }

    func testStatusConflictWinsOverIncomplete() {
        let profile = DietProfile(diets: [.halal], strictness: .normal)
        let list = reading([item("Xqzvb", source: .pork, stated: true)], readable: .partial)
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: profile), .conflicts)
    }

    func testStatusRespectsOverrides() {
        let profile = DietProfile(diets: [.halal], strictness: .normal)
        let list = reading([item("Xqzvb", source: .pork, stated: true)])
        let overrides = [Rules.key(item("Xqzvb")): Override(source: .plant, alcoholFree: true)]
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: profile), .conflicts)
        XCTAssertNotEqual(Rules.status(list, overrides: overrides, profile: profile), .conflicts)
    }

    func testStatusOfCheckWithoutReadingIsIncomplete() {
        let check = Check(reading: reading([item("Xqzvb", source: .pork, stated: true)]), photo: nil)
        let profile = DietProfile(diets: [.halal], strictness: .normal)
        XCTAssertEqual(Rules.status(check, profile: profile), .conflicts)
        check.readingData = nil
        XCTAssertEqual(Rules.status(check, profile: profile), .incomplete)
    }

    func testStatusOfCheckUsesStoredOverrides() {
        let check = Check(reading: reading([item("Xqzvb", source: .pork, stated: true)]), photo: nil)
        check.overrides = [Rules.key(item("Xqzvb")): Override(source: .plant, alcoholFree: true)]
        XCTAssertNotEqual(Rules.status(check, profile: DietProfile(diets: [.halal], strictness: .normal)), .conflicts)
    }

    // MARK: MakerQuestion

    private func unclearResults(_ names: [String]) -> [IngredientResult] {
        Rules.results(for: reading(names.map { item($0) }), overrides: [:],
                      profile: DietProfile(diets: [.halal], strictness: .normal), lexicon: lexicon())
    }

    func testMakerQuestionTextStructure() {
        let text = MakerQuestion.text(productName: "Keks", brand: "Marke", results: unclearResults(["Alpha", "Beta"]))
        let lines = text.components(separatedBy: "\n")
        XCTAssertEqual(lines.first, T("ask.greeting"))
        XCTAssertEqual(lines[1], "")
        XCTAssertEqual(lines[2], T("ask.intro", "Keks, Marke"))
        XCTAssertTrue(lines.contains("1. \(T("ask.generic", "Alpha"))"))
        XCTAssertTrue(lines.contains("2. \(T("ask.generic", "Beta"))"))
        XCTAssertEqual(lines.last, T("ask.thanks"))
        XCTAssertTrue(lines.contains("3. " + T("ask.seal", Diet.halal.title)), "Zertifikat nur für die Ernährungsweisen des Profils")
    }

    func testMakerQuestionWithoutNameOrBrand() {
        XCTAssertTrue(MakerQuestion.text(productName: "", brand: "", results: []).contains(T("ask.intro.noname")))
        XCTAssertTrue(MakerQuestion.text(productName: "", brand: "Marke", results: []).contains(T("ask.intro", "Marke")))
        XCTAssertTrue(MakerQuestion.text(productName: "Keks", brand: "", results: []).contains(T("ask.intro", "Keks")))
    }

    func testMakerQuestionSubject() {
        XCTAssertEqual(MakerQuestion.subject(productName: ""), T("ask.subject.noname"))
        XCTAssertEqual(MakerQuestion.subject(productName: "Keks"), T("ask.subject", "Keks"))
    }

    func testUniqueQuestionsRemovesDuplicatesKeepsOrderAndSkipsClearOnes() {
        let table = lexicon([entry("a", keys: ["alpha"], origins: [.unknown], halal: .unclear, ask: "Gleiche Frage"),
                             entry("b", keys: ["beta"], origins: [.unknown], halal: .unclear, ask: "Gleiche Frage"),
                             entry("c", keys: ["gamma"], origins: [.unknown], halal: .unclear, ask: "Andere Frage")])
        let list = reading([item("Alpha"), item("Zucker", source: .plant, stated: true), item("Beta"), item("Gamma")])
        let results = Rules.results(for: list, overrides: [:], profile: DietProfile(diets: [.halal], strictness: .normal), lexicon: table)
        XCTAssertEqual(MakerQuestion.uniqueQuestions(results), ["Gleiche Frage", "Andere Frage"])
        XCTAssertEqual(MakerQuestion.uniqueQuestions([]), [])
    }
}
