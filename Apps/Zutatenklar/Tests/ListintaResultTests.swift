import SwiftData
import XCTest
import PhotoCore
@testable import Zutatenklar

/// „Unklar“ statt Entwarnung, der Leuchtstift, „Rest fotografieren“, Erinnerungen, Berichtigen, Löschen.
@MainActor
final class ListintaResultTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)

    private func item(_ printed: String, e: String = "", source: Source = .unknown, stated: Bool = false, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: e, source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient], readable: Readability = .full, name: String = "Test") -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: name, brand: "", labelLanguage: "de"),
                     rawText: items.map(\.printed).joined(separator: ", "), ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func check(_ item: ReadIngredient, _ diet: Diet, _ strictness: Strictness = .normal, override: Override? = nil,
                       topics: [Topic: TopicChoice] = [:]) -> DietVerdict {
        Rules.evaluate(item, override: override, diet: diet, strictness: strictness, topics: topics)
    }

    private func results(_ items: [ReadIngredient], _ profile: DietProfile, overrides: [String: Override] = [:]) -> [IngredientResult] {
        Rules.results(for: reading(items), overrides: overrides, profile: profile)
    }

    // MARK: Eine Vermutung der KI entwarnt nie

    func testGuessNeverClearsWhateverTheSettings() {
        for source in Source.allCases {
            let guess = item("Xqzvb", source: source)
            for diet in Diet.allCases {
                for strictness in Strictness.allCases {
                    let v = check(guess, diet, strictness, topics: [.insect: .acceptable, .shellfish: .acceptable, .alcoholCarrier: .acceptable])
                    XCTAssertNotEqual(v.verdict, .fits, "\(source) \(diet) \(strictness)")
                    XCTAssertEqual(v.basis, .ai)
                }
            }
        }
    }

    func testPlainFoodsAreKnownInAllLanguages() {
        for name in ["Zucker", "Weizenmehl", "Salz", "Sugar", "Wheat flour", "Sucre", "Farine de blé", "Azúcar", "Harina de trigo",
                     "Zucchero", "Farina di frumento", "Açúcar", "Farinha de trigo", "Suiker", "Tarwebloem", "Cukier", "Mąka pszenna"] {
            let v = check(item(name, source: .plant), .vegan)
            XCTAssertEqual(v.verdict, .fits, name)
            XCTAssertEqual(v.basis, .table, name)
            XCTAssertEqual(v.reason, T("why.plain"), name)
        }
        // Wörter, die nichts beweisen, bleiben offen.
        for name in ["Fett", "Eiweiß", "Extrakt", "Zucker mit Xqzvb"] {
            XCTAssertNotEqual(check(item(name, source: .plant), .vegan).verdict, .fits, name)
        }
    }

    // MARK: Tabelle

    func testENumberFamilyNeedsTheSameDigits() {
        let lexicon = Lexicon.shared
        XCTAssertNotEqual(lexicon.entry(forENumber: "E110")?.e, "E1105", "Gelborange ist kein Lysozym")
        XCTAssertNotEqual(lexicon.entry(forENumber: "E151")?.id, "e1510", "Brillantschwarz ist kein Alkohol")
        XCTAssertEqual(lexicon.entry(forENumber: "E472f")?.id, "e472a")
    }

    func testDisputedAndOpenAdditives() {
        XCTAssertEqual(check(item("Schellack", e: "E904"), .halal).verdict, .unclear)
        XCTAssertEqual(check(item("Schellack", e: "E904"), .vegan).verdict, .conflicts)
        for e in ["E627", "E631", "E635"] {
            for diet in Diet.allCases { XCTAssertEqual(check(item(e, e: e), diet).verdict, .unclear, "\(e) \(diet)") }
        }
    }

    func testStrictestOfSeveralEntriesCounts() {
        XCTAssertEqual(check(item("Gelatine (Schwein)"), .halal).verdict, .conflicts)
        XCTAssertEqual(check(item("Rindfleisch, Schweinefett"), .halal).verdict, .conflicts)
        XCTAssertEqual(check(item("Schokolade (Zucker, Kakaobutter, Vollmilchpulver)"), .vegan).verdict, .conflicts)
    }

    func testWordsThatOnlyLookLikeAnimalProducts() {
        for name in ["Flachs", "Butternut", "Légumes grillés", "Fruchtfleisch"] {
            XCTAssertNil(Lexicon.shared.entry(forText: name), name)
        }
    }

    func testOwnAnswerBeatsAClearTableEntry() {
        let gelatine = item("Schweinegelatine")
        XCTAssertEqual(check(gelatine, .halal).verdict, .conflicts)
        let own = check(gelatine, .halal, override: Override(source: .plant, alcoholFree: true))
        XCTAssertEqual(own.verdict, .fits)
        XCTAssertEqual(own.basis, .user)
    }

    func testKosherMixIgnoresGuessesAndRespectsOwnAnswer() {
        let kosher = DietProfile(diets: [.kosher], strictness: .normal)
        let cream = item("Sahne", source: .dairy, stated: true)
        let guessed = reading([item("Xqzvb", source: .beef), cream])
        let mixed = T("note.meat_dairy")
        XCTAssertFalse(Rules.product(.kosher, results: Rules.results(for: guessed, overrides: [:], profile: kosher), reading: guessed).notes.contains(mixed))
        let beef = item("Rindfett")
        let real = reading([beef, cream])
        XCTAssertTrue(Rules.product(.kosher, results: Rules.results(for: real, overrides: [:], profile: kosher), reading: real).notes.contains(mixed))
        let own = [Rules.key(beef): Override(source: .plant, alcoholFree: true)]
        XCTAssertFalse(Rules.product(.kosher, results: Rules.results(for: real, overrides: own, profile: kosher), reading: real).notes.contains(mixed))
    }

    func testTypedLineRecognisesStatedPlantOrigin() {
        let typed = ReadIngredient.typed("E471 (pflanzlich)")
        XCTAssertEqual(typed.source, .plant)
        XCTAssertTrue(typed.sourceStated)
        XCTAssertFalse(ReadIngredient.typed("E471 (nicht pflanzlich)").sourceStated)
        XCTAssertEqual(check(ReadIngredient.typed("Mono- und Diglyceride, pflanzlich"), .vegan).verdict, .fits)
    }

    func testCarrierAlcoholIsReadFromTheText() {
        let aroma = item("Aroma (enthält Alkohol)")
        XCTAssertTrue(Lexicon.shared.mentionsCarrierAlcohol(aroma))
        XCTAssertEqual(check(aroma, .halal, topics: [.alcoholCarrier: .avoid]).verdict, .conflicts)
        XCTAssertTrue(OverrideSheet.asksAboutAlcohol(results([aroma], halal)[0]))
        XCTAssertTrue(OverrideSheet.asksAboutAlcohol(results([item("Aroma")], halal)[0]))
        XCTAssertFalse(OverrideSheet.asksAboutAlcohol(results([item("E471", e: "E471")], halal)[0]))
    }

    // MARK: Satz unter dem Urteil und Hinweise

    func testDisputedIngredientIsNamedEvenWhenNothingIsFlagged() {
        let list = results([item("Zucker"), item("Aroma")], halal)
        XCTAssertEqual(list.map(\.worst), [.fits, .fits])
        XCTAssertEqual(Rules.hints(list).map(\.displayName), ["Aroma"])
        // In der Liste steht „strittig“ dabei, ohne Strich; Überschrift und Satz widersprechen dem nicht.
        XCTAssertEqual(list.map(\.field), [nil, T("mark.disputed")])
        XCTAssertFalse(MarkedWord.split(list).contains(where: \.marked))
        XCTAssertEqual(CheckStatus.fits.headline.lowercased(), Verdict.fits.word.lowercased())
        XCTAssertEqual(ResultWording.reason(results: list, products: [], status: .fits), T("result.fits.hints", "Aroma"))
    }

    /// Zwei strittige Zutaten, zwei Folgen: Karmin ist bei üblicher Auslegung fraglich, Aroma nicht. Der Satz sagt es so.
    func testDisputedSentenceSaysWhetherItChangesTheVerdict() {
        let list = results([item("Karmin", e: "E120"), item("Aroma")], halal)
        XCTAssertEqual(list.map(\.worst), [.unclear, .fits])
        XCTAssertEqual(ResultWording.reason(results: list, products: [], status: .unclear), T("result.disputed", list[0].displayName))
        XCTAssertEqual(Rules.hints(list).map(\.displayName), ["Aroma"])
        for lang in AppLanguageChoice.supported {
            let bundle = AppLanguageChoice.bundle(for: lang)
            let changes = bundle.localizedString(forKey: "result.disputed", value: nil, table: nil)
            let keeps = bundle.localizedString(forKey: "result.fits.hints", value: nil, table: nil)
            XCTAssertNotEqual(changes, keeps, lang)
        }
    }

    /// Jeder Zustand hat sein eigenes Zeichen, auch „unvollständig“.
    func testEveryStatusHasItsOwnSymbol() {
        XCTAssertEqual(Set(CheckStatus.allCases.map(\.symbol)).count, CheckStatus.allCases.count)
    }

    func testReasonNamesTheIngredients() {
        let pork = results([item("Zucker"), item("Schweinefleisch")], halal)
        XCTAssertEqual(ResultWording.reason(results: pork, products: [], status: .conflicts), T("result.contains", "Schweinefleisch"))
        let open = results([item("Gelatine")], halal)
        XCTAssertEqual(ResultWording.reason(results: open, products: [], status: .unclear), T("result.origin", open[0].displayName))
        XCTAssertEqual(ResultWording.reason(results: [], products: [], status: .fits), T("result.fits.d"))
    }

    /// Kurze Zeilen unter dem Urteil: jede Zutat, die es beeinflusst, was nicht passt zuerst; Strittiges ohne Folge fehlt.
    func testCausesNameEveryIngredientThatChangesTheVerdict() {
        let list = results([item("Gelatine"), item("Aroma"), item("Karmin", e: "E120"), item("Schweinefleisch"), item("Zucker")], halal)
        let causes = ResultWording.causes(list)
        XCTAssertEqual(causes.count, list.filter { $0.worst != .fits }.count)
        XCTAssertEqual(causes.map(\.verdict), [.conflicts, .unclear, .unclear])
        XCTAssertEqual(causes.map(\.text), [T("mark.pair", "Schweinefleisch", Source.pork.title), T("mark.pair", "Gelatine", T("brief.animal")),
                                            T("mark.pair", "Karmin", T("brief.disputed"))])
        let guess = results([item("Xqzvb", source: .pork)], halal)[0]
        XCTAssertTrue(ResultWording.brief(guess).contains(T("basis.ai.short")), "eine Vermutung heißt immer so")
        let e471 = results([item("Mono- und Diglyceride", e: "E471")], halal)[0]
        XCTAssertEqual(ResultWording.brief(e471), T("brief.origin"))
        XCTAssertEqual(ResultWording.brief(results([item("Gelatine")], vegan)[0]), Source.animalUnspecified.title)
        XCTAssertEqual(ResultWording.brief(results([item("Lammfleisch")], halal)[0]), T("brief.slaughter"))
    }

    /// Bei mehreren Prüfprofilen nennt die Zeile, welches anschlägt; bei einem bleibt sie kurz.
    func testCausesNameTheProfileThatObjects() {
        let both = DietProfile(diets: [.halal, .vegan], strictness: .normal)
        let list = results([item("Schweinefleisch"), item("Zucker")], both)
        XCTAssertEqual(ResultWording.causes(list, namesDiets: true).map(\.text),
                       [T("mark.pair", "Schweinefleisch", Source.pork.title) + " · \(Diet.halal.title), \(Diet.vegan.title)"])
        let milk = results([item("Milch")], both)
        XCTAssertEqual(ResultWording.dietNames(milk[0]), Diet.vegan.title)
        XCTAssertEqual(ResultWording.causes(list).map(\.text), [T("mark.pair", "Schweinefleisch", Source.pork.title)])
    }

    func testMoreThanThreeNamesAreShortened() {
        let many = results(["Xa", "Xb", "Xc", "Xd"].map { item($0) }, halal)
        XCTAssertEqual(ResultWording.names(many), "Xa, Xb, Xc \(T("names.more"))")
        XCTAssertEqual(ResultWording.names(Array(many.prefix(2))), "Xa, Xb")
    }

    func testKosherMixIsExplainedWhenNoIngredientConflicts() {
        let product = ProductResult(diet: .kosher, verdict: .conflicts, unclearCount: 0, conflictCount: 1, notes: [T("note.meat_dairy")])
        XCTAssertEqual(ResultWording.reason(results: [], products: [product], status: .conflicts), T("note.meat_dairy"))
    }

    /// Passt nur die Mischung nicht, gibt es kein großes Foto, sondern den Satz dazu. Passt auch eine Zutat nicht, steht der Satz unter dem Foto.
    func testBigPhotoNeverHidesTheMix() {
        let kosher = DietProfile(diets: [.kosher], strictness: .normal)
        let cream = item("Sahne", source: .dairy, stated: true)
        let mix = reading([item("Rindfett"), cream])
        let mixResults = Rules.results(for: mix, overrides: [:], profile: kosher)
        XCTAssertFalse(mixResults.contains { $0.worst == .conflicts })
        XCTAssertEqual(Rules.status(mix, overrides: [:], profile: kosher), .conflicts)
        XCTAssertFalse(LabelScene.isAllowed(mixResults, reading: mix, status: .conflicts))

        let both = reading([item("Schweinefett"), item("Rindfett"), cream])
        let bothResults = Rules.results(for: both, overrides: [:], profile: kosher)
        XCTAssertTrue(LabelScene.isAllowed(bothResults, reading: both, status: .conflicts))
        let products = [Rules.product(.kosher, results: bothResults, reading: both)]
        XCTAssertTrue(ExtraNotes.of(reading: both, results: bothResults, products: products, status: .conflicts).contains(T("note.meat_dairy")))
    }

    /// „Passt nicht“ steht auch bei unvollständiger Liste fest, das große Foto gibt es dann trotzdem nicht.
    func testBigPhotoNeedsACompleteList() {
        var list = reading([item("Schweinefett"), item("Zucker")])
        let found = Rules.results(for: list, overrides: [:], profile: halal)
        XCTAssertTrue(LabelScene.isAllowed(found, reading: list, status: .conflicts))
        list.readable = .partial
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: halal), .conflicts)
        XCTAssertFalse(LabelScene.isAllowed(found, reading: list, status: .conflicts))
    }

    func testDetailShowsTheStrictestReasonFirstAndOnlyOnce() {
        let both = DietProfile(diets: [.halal, .vegetarian, .vegan], strictness: .normal)
        let gelatine = results([item("Gelatine")], both)[0]
        let lines = IngredientDetail.reasons(gelatine, diets: both.diets)
        XCTAssertEqual(lines.count, Set(lines.map(\.text)).count)
        XCTAssertFalse(lines.isEmpty)
    }

    // MARK: Leuchtstift

    func testWordsOfTheMarkedList() {
        let list = results([item("Zucker"), item("Mono- und Diglyceride", e: "E471"), item("Gelatine")], halal)
        let words = MarkedWord.split(list)
        XCTAssertEqual(words.map(\.text), ["Zucker", "Mono-", "und", "Diglyceride", "Gelatine"])
        XCTAssertEqual(words.map(\.tail), [",", "", "", "", ""])
        XCTAssertEqual(words.map(\.after), ["", "", "", ",", "."], "Komma und Punkt stehen hinter dem grauen Feld")
        XCTAssertEqual(words.filter(\.isFirst).count, 3, "für VoiceOver ein Element je Zutat")
        XCTAssertEqual(words.map(\.id), Array(0..<5))
        XCTAssertEqual(MarkedWord.strokeOrder(list), [1: 0, 2: 1], "Striche nur bei Auffälligem, der Reihe nach")
    }

    func testMarkerStrokeGrowsFromLeftToRight() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 30)
        XCTAssertTrue(MarkerStroke(progress: 0).path(in: rect).isEmpty)
        let half = MarkerStroke(progress: 0.5).path(in: rect).boundingRect
        let full = MarkerStroke(progress: 1).path(in: rect).boundingRect
        XCTAssertLessThan(half.maxX, full.maxX)
        XCTAssertLessThanOrEqual(full.maxY, rect.maxY + 1)
    }

    // MARK: Rest fotografieren

    func testRestIsAppendedWithoutLosingAnything() {
        let first = reading([item("Zucker"), item("Milch")], readable: .partial)
        let rest = reading([item("Milch"), item("Milchsäure"), item("Gelatine")], readable: .partial)
        let joined = first.appending(rest)
        XCTAssertEqual(joined.ingredients.map(\.printed), ["Zucker", "Milch", "Milchsäure", "Gelatine"])
        XCTAssertEqual(joined.readable, .partial, "nur ein Teil auf dem zweiten Foto: noch keine Entwarnung")
        XCTAssertEqual(joined.joined, true)
        XCTAssertEqual(Rules.status(joined, overrides: [:], profile: vegan), .conflicts)
        // Auch ein für sich vollständiges zweites Foto beweist nicht, dass dazwischen nichts fehlt (Nachprüfung N1; vorher stand hier `.full`).
        let complete = first.appending(reading([item("Salz")]))
        XCTAssertEqual(complete.readable, .partial)
        XCTAssertEqual(complete.confirmedComplete.readable, .full)
    }

    func testOnlyTheUserCanConfirmAnIncompleteList() throws {
        let partial = reading([item("Zucker")], readable: .partial)
        XCTAssertEqual(Rules.status(partial, overrides: [:], profile: halal), .incomplete)
        let confirmed = partial.confirmedComplete
        XCTAssertEqual(Rules.status(confirmed, overrides: [:], profile: halal), .fits)
        XCTAssertEqual(confirmed.readableTitle, T("readable.confirmed"), "steht dabei, dass es die eigene Angabe ist")
        let back = try JSONDecoder().decode(LabelReading.self, from: JSONEncoder().encode(confirmed))
        XCTAssertEqual(back, confirmed)
        // Alte gespeicherte Prüfungen und die Antwort der KI kennen die Felder nicht.
        XCTAssertNil(partial.confirmed)
        XCTAssertNil(partial.joined)
    }

    // MARK: Berichtigen

    func testEditKeepsEachOfTwoEqualLines() {
        var salami = item("Salami", source: .pork, stated: true)
        salami.note = "erste"
        var second = item("Salami", source: .beef, stated: true)
        second.note = "zweite"
        let list = reading([salami, second])
        XCTAssertEqual(TextEdit.apply(TextEdit.lines(of: list), to: list), list, "nichts geändert")
        let edited = TextEdit.apply("Salami\nSalami\nSalz", to: list)
        XCTAssertEqual(edited.ingredients.map(\.note), ["erste", "zweite", ""])
    }

    // MARK: Fehler melden

    func testReportNeverNamesTheDiet() {
        let all = DietProfile(diets: Diet.allCases, strictness: .strict)
        let text = ReportSheet.report(name: "Testprodukt", results: results([item("Gelatine"), item("Zucker")], all)).lowercased()
        for diet in Diet.allCases {
            XCTAssertFalse(text.contains(diet.rawValue), diet.rawValue)
            XCTAssertFalse(text.contains(diet.title.lowercased()), diet.title)
        }
        XCTAssertTrue(text.contains("gelatine"))
    }

    // MARK: Angaben aus früherer Prüfung

    func testEarlierAnswersAreOnlyOffered() {
        let old = Check(reading: reading([item("Gelatine"), item("Aroma")]), photo: nil)
        old.overrides = [Rules.key(item("Gelatine")): Override(source: .beef, alcoholFree: true),
                         Rules.key(item("Aroma")): Override(source: .plant, alcoholFree: true)]
        let new = Check(reading: reading([item("Gelatine"), item("Salz")]), photo: nil)
        XCTAssertEqual(ScanResultScreen.reusable(from: old, for: new), [Rules.key(item("Gelatine")): Override(source: .beef, alcoholFree: true)])
        XCTAssertTrue(new.overrides.isEmpty, "nie still übernommen")
        new.overrides = [Rules.key(item("Gelatine")): Override(source: .pork, alcoholFree: true)]
        XCTAssertTrue(ScanResultScreen.reusable(from: old, for: new).isEmpty)
        XCTAssertTrue(ScanResultScreen.reusable(from: nil, for: new).isEmpty)
    }

    // MARK: Verlauf

    func testFilterOptionsCountAndInclude() {
        let options = ShelfFilter.options([(status: .fits, kept: true), (status: .unclear, kept: false),
                                           (status: .incomplete, kept: false), (status: .conflicts, kept: false)])
        XCTAssertEqual(options.map(\.filter), [.all, .fits, .open, .conflicts, .kept])
        XCTAssertEqual(options.map(\.count), [4, 1, 2, 1, 1])
        XCTAssertEqual(ShelfFilter.options([(status: .fits, kept: false)]).map(\.filter), [.all, .fits], "leere Auswahlen fehlen")
        XCTAssertFalse(ShelfFilter.open.includes(status: .conflicts, kept: true))
        XCTAssertTrue(ShelfFilter.kept.includes(status: .fits, kept: true))
        XCTAssertFalse(ShelfFilter.kept.includes(status: .fits, kept: false))
        XCTAssertTrue(ShelfFilter.all.includes(status: .incomplete, kept: false))
    }

    // MARK: Erinnerung, Löschen, Sprache

    func testReminderIdentifierStaysTheSame() {
        let check = Check(reading: reading([item("Gelatine")]), photo: nil)
        XCTAssertEqual(check.reminderID, "")
        let id = AnswerReminder.identifier(for: check)
        XCTAssertTrue(id.hasPrefix(AnswerReminder.prefix))
        XCTAssertEqual(AnswerReminder.identifier(for: check), id)
        XCTAssertNotEqual(AnswerReminder.identifier(for: Check(reading: reading([]), photo: nil)), id)
    }

    func testWaitsForAnswer() {
        let check = Check(reading: reading([item("Gelatine")]), photo: nil)
        XCTAssertFalse(check.waitsForAnswer)
        check.askedMakerAt = .now
        XCTAssertTrue(check.waitsForAnswer)
        check.makerAnswered = true
        XCTAssertFalse(check.waitsForAnswer)
    }

    /// Lässt sich das Löschen nicht sichern, sind alle Prüfungen noch da.
    func testDeleteThatFailsKeepsEveryCheck() throws {
        struct Full: Error {}
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(Check(reading: reading([item("Zucker")]), photo: nil))
        try context.save()
        XCTAssertFalse(ProfileScreen.deleteChecks(in: context, write: { _ in throw Full() }))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Check>()).count, 1)
        XCTAssertTrue(ProfileScreen.deleteChecks(in: context))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Check>()).count, 0)
    }

    func testDeleteEverything() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(Check(reading: reading([item("Zucker")]), photo: Data([1])))
        context.insert(Check(reading: reading([item("Salz")]), photo: nil))
        try context.save()
        ProfileScreen.deleteChecks(in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Check>()), 0)

        let defaults = try XCTUnwrap(UserDefaults(suiteName: "zk.delete"))
        defaults.removePersistentDomain(forName: "zk.delete")
        defaults.set("halal", forKey: DietProfile.dietsKey)
        defaults.set("strict", forKey: DietProfile.strictKey)
        AppLanguageChoice.save(.fr, defaults: defaults)
        ProfileScreen.resetSettings(defaults)
        XCTAssertNil(defaults.string(forKey: DietProfile.dietsKey))
        XCTAssertNil(defaults.string(forKey: DietProfile.strictKey))
        XCTAssertEqual(AppLanguageChoice.stored(defaults), .system)
    }

    // MARK: Fragen am Anfang

    /// Jede Ernährungsweise zeigt eine Zutat, die bei ihr wirklich angestrichen wird.
    func testQuestionExamplesAreMarkedByTheRules() {
        for diet in Diet.allCases {
            let words = QuestionsView.example(diet)
            XCTAssertFalse(words.isEmpty, "\(diet)")
            XCTAssertTrue(words.allSatisfy(\.marked), "\(diet)")
        }
        XCTAssertEqual(QuestionsView.example(.halal).last?.field, T("mark.origin"))
        XCTAssertEqual(QuestionsView.example(.vegan).first?.verdict, .conflicts)
    }

    func testQuestionsResumeWhereTheyStopped() throws {
        let name = "zk.questions"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertEqual(QuestionsView.firstPage(defaults), 0)
        defaults.set(1, forKey: QuestionsView.indexKey)
        XCTAssertEqual(QuestionsView.firstPage(defaults), 1)
        defaults.set(9, forKey: QuestionsView.indexKey)
        XCTAssertEqual(QuestionsView.firstPage(defaults), 1)
    }

    // MARK: Foto und Texte

    /// Im Einstieg liegt der Strich auf dem gedruckten Wort: In jeder Sprache gibt es das Foto und die gemessene Stelle.
    func testLabelPhotoAndMarkExistInEveryLanguage() throws {
        for lang in AppLanguageChoice.supported {
            let photo = try XCTUnwrap(DemoData.labelPhoto(lang), lang)
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 1, height: 1).contains(photo.mark), lang)
            XCTAssertGreaterThan(photo.mark.width * photo.image.size.width, photo.mark.height * photo.image.size.height, lang)
        }
    }

    /// Lexikon wie die Zutatenliste: Farbe trägt nur der Name, der Grund steht im grauen Feld; Unauffälliges bleibt ohne Strich.
    func testLexiconMarksTheIngredientNotTheReason() throws {
        let open = LexiconRow.words("Speisegelatine Pulver", mark: (verdict: .unclear, field: "woher?"))
        XCTAssertEqual(open.filter(\.marked).map(\.text), ["Speisegelatine", "Pulver"])
        XCTAssertEqual(open.map(\.field), [nil, "woher?"])
        XCTAssertFalse(LexiconRow.words("Zucker", mark: (verdict: .fits, field: nil)).contains(where: \.marked))
        // Ohne graues Feld steht die Stufe in Worten in der Zeile darunter, nie nur als Farbe.
        let entry = try XCTUnwrap(Lexicon.shared.entries.first { $0.id == "e441" })
        for verdict in [Verdict.unclear, .conflicts] {
            XCTAssertTrue(LexiconRow.detail(entry, mark: (verdict: verdict, field: nil)).hasSuffix(verdict.word))
        }
        XCTAssertEqual(open.filter(\.isFirst).count, 1)
    }

    /// „strittig“ steht hinter angestrichenen und nicht angestrichenen Zutaten als dasselbe Feld; die Einstufung bleibt getrennt.
    func testDisputedNoteNeverMarksAnUnflaggedIngredient() throws {
        let list = Rules.results(for: try XCTUnwrap(DemoData.reading()), overrides: [:], profile: IntroView.exampleProfile)
        let words = MarkedWord.split(list).filter { $0.field == T("mark.disputed") }
        XCTAssertTrue(words.contains { $0.marked && $0.verdict == .unclear })
        XCTAssertTrue(words.contains { !$0.marked && $0.verdict == .fits })
    }

    /// Französisch setzt vor den Doppelpunkt ein geschütztes Leerzeichen, alle anderen Sprachen keines.
    func testColonSpacingPerLanguage() {
        for lang in AppLanguageChoice.supported {
            let pair = AppLanguageChoice.bundle(for: lang).localizedString(forKey: "mark.pair", value: nil, table: nil)
            XCTAssertEqual(pair, lang == "fr" ? "%1$@\u{00A0}: %2$@" : "%1$@: %2$@", lang)
        }
    }

    /// Der Hinweis unter dem Ergebnis zitiert genau das Wort, das oben als Urteil steht.
    func testDisclaimerQuotesTheVerdictInEveryLanguage() {
        for lang in AppLanguageChoice.supported {
            let bundle = AppLanguageChoice.bundle(for: lang)
            let word = bundle.localizedString(forKey: "status.short.fits", value: nil, table: nil)
            let headline = word.prefix(1).uppercased() + word.dropFirst()
            XCTAssertTrue(bundle.localizedString(forKey: "result.disclaimer", value: nil, table: nil).contains(headline), lang)
        }
    }

    func testSmallPrintIsSentInFineDetail() {
        XCTAssertTrue(AppRecipe.scanConfig().sendsFineDetail)
    }

    /// Die einzige Stelle mit dem Wort „Allergie“ ist eine klare Absage, in jeder Sprache (Nachprüfung N10).
    func testAllergyNoticeIsAClearDenial() throws {
        let denial = ["de": "nicht fur", "en": "not for", "fr": "pas pour", "es": "no sirve para", "it": "non per", "pt": "nao serve para", "nl": "niet voor", "pl": "nie przy"]
        for lang in AppLanguageChoice.supported {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let table = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String])
            let text = Lexicon.fold(try XCTUnwrap(table["result.allergy"], lang))
            XCTAssertTrue(text.hasPrefix(try XCTUnwrap(denial[lang])), "\(lang): \(text)")
        }
    }

    /// Sonst keine Zusage zu Allergien und kein Hinweis, der so gelesen werden kann (Vorgabe des Inhabers).
    func testNoAllergyWordInAnyLanguage() throws {
        for lang in AppLanguageChoice.supported {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
            let table = try XCTUnwrap(plist as? [String: String])
            for (key, value) in table {
                let text = Lexicon.fold(value)
                if key == "result.allergy" { continue } // die eine klare Absage, siehe unten
                for word in ["allerg", "alerg", "intoleran", "unvertraglich", "zoliakie", "coeliac", "celiac"] {
                    XCTAssertFalse(text.contains(word), "\(lang) \(key): \(value)")
                }
            }
        }
    }
}
