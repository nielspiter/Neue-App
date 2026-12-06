import XCTest
import SwiftData
import PhotoCore
@testable import Zutatenklar

/// DA-0012: Logik in Models.swift (Antwortformat, Quellen, Profil, Check, Rückfrage).
final class Z2CoverageModelsTests: XCTestCase {
    private func item(_ printed: String, name: String? = nil, e: String = "", source: Source = .unknown,
                      stated: Bool = false, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: name ?? printed, eNumber: e, source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient], isList: Bool = true, readable: Readability = .full,
                         product: ProductInfo = ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                         rawText: String = "", seals: [Seal] = [], mayContain: [String] = []) -> LabelReading {
        LabelReading(isIngredientList: isList, readable: readable, product: product, rawText: rawText,
                     ingredients: items, seals: seals, mayContain: mayContain, photoTip: "")
    }

    // MARK: LabelReading

    func testIsUsableNeedsListReadableAndIngredients() {
        XCTAssertTrue(reading([item("Zucker")]).isUsable)
        XCTAssertTrue(reading([item("Zucker")], readable: .partial).isUsable)
        XCTAssertFalse(reading([item("Zucker")], readable: .unreadable).isUsable)
        XCTAssertFalse(reading([item("Zucker")], isList: false).isUsable)
        XCTAssertFalse(reading([]).isUsable)
    }

    func testCleanedTrimsFillsAndDropsEmptyEntries() {
        let messy = reading([
            item("  Zucker \n", name: "  Saccharose "),
            item("", name: "Salz"),
            item("Gelatine", name: "   "),
            item("   ", name: ""),
            item("Emulgator", e: "e 471"),
            item("Farbstoff", e: "kein E")
        ], seals: [Seal(label: "  ", kind: .vegan), Seal(label: "Bio", kind: .other)],
        mayContain: [" Milch ", "  ", "Nüsse"])
        let cleaned = messy.cleaned
        XCTAssertEqual(cleaned.ingredients.map(\.printed), ["Zucker", "Salz", "Gelatine", "Emulgator", "Farbstoff"])
        XCTAssertEqual(cleaned.ingredients.map(\.name), ["Saccharose", "Salz", "Gelatine", "Emulgator", "Farbstoff"])
        XCTAssertEqual(cleaned.ingredients.map(\.eNumber), ["", "", "", "E471", ""])
        XCTAssertEqual(cleaned.seals.map(\.label), ["Bio"])
        XCTAssertEqual(cleaned.mayContain, ["Milch", "Nüsse"])
    }

    func testCleanedIsIdempotent() {
        let once = reading([item(" a "), item("b", e: "e-100")], mayContain: [" x "]).cleaned
        XCTAssertEqual(once.cleaned, once)
    }

    func testLabelReadingUsesProxyKeysForJSON() throws {
        let original = reading([item("Zucker", e: "E100", source: .plant, stated: true, alcohol: true)],
                               readable: .partial, rawText: "Zucker", seals: [Seal(label: "V", kind: .vegan)], mayContain: ["Milch"])
        let data = try JSONEncoder().encode(original)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNotNil(json["is_ingredient_list"])
        XCTAssertNotNil(json["raw_text"])
        XCTAssertNotNil(json["may_contain"])
        XCTAssertNotNil(json["photo_tip"])
        let first = try XCTUnwrap((json["ingredients"] as? [[String: Any]])?.first)
        XCTAssertEqual(first["e_number"] as? String, "E100")
        XCTAssertEqual(first["source_stated"] as? Bool, true)
        XCTAssertEqual(first["source"] as? String, "plant")
        XCTAssertEqual(try JSONDecoder().decode(LabelReading.self, from: data), original)
    }

    func testProductInfoUsesLabelLanguageKey() throws {
        let info = try JSONDecoder().decode(ProductInfo.self, from: Data(#"{"name":"A","brand":"B","label_language":"fr"}"#.utf8))
        XCTAssertEqual(info.labelLanguage, "fr")
    }

    // MARK: Source, SealKind, Readability

    func testUnknownSourceDecodesToUnknown() throws {
        let decoded = try JSONDecoder().decode([Source].self, from: Data(#"["plant","synthetic_or_mineral","other_meat","animal_unspecified","neu_im_proxy"]"#.utf8))
        XCTAssertEqual(decoded, [.plant, .syntheticOrMineral, .otherMeat, .animalUnspecified, .unknown])
    }

    func testUnknownSealKindDecodesToOther() throws {
        let decoded = try JSONDecoder().decode([SealKind].self, from: Data(#"["halal","kosher","vegan","vegetarian","other","fairtrade"]"#.utf8))
        XCTAssertEqual(decoded, [.halal, .kosher, .vegan, .vegetarian, .other, .other])
    }

    func testReadabilityRawValues() throws {
        XCTAssertEqual(Readability.allCases.map(\.rawValue).sorted(), ["full", "partial", "unreadable"])
        XCTAssertThrowsError(try JSONDecoder().decode(Readability.self, from: Data(#""half""#.utf8)))
    }

    func testSourceMeatClassification() {
        XCTAssertTrue(Source.beef.isLandMeat)
        XCTAssertTrue(Source.poultry.isLandMeat)
        XCTAssertTrue(Source.otherMeat.isLandMeat)
        XCTAssertFalse(Source.pork.isLandMeat)
        XCTAssertTrue(Source.pork.isMeat)
        for s in [Source.plant, .dairy, .egg, .bee, .fish, .shellfish, .insect, .animalUnspecified, .alcohol, .unknown, .microbial, .syntheticOrMineral] {
            XCTAssertFalse(s.isMeat, "\(s) ist kein Fleisch")
        }
    }

    func testSourceTitleUsesTranslationKey() {
        XCTAssertEqual(Source.pork.title, T("source.pork"))
        XCTAssertEqual(Source.syntheticOrMineral.title, T("source.synthetic_or_mineral"))
    }

    func testEverySourceHasATranslation() {
        for s in Source.allCases {
            XCTAssertNotEqual(s.title, "source.\(s.rawValue)", "Übersetzung fehlt für \(s)")
            XCTAssertNotEqual(T("why.\(s.rawValue)"), "why.\(s.rawValue)", "Begründung fehlt für \(s)")
        }
    }

    // MARK: typed

    func testTypedIngredientHasENumberOnlyWhenItLooksLikeOne() {
        let typed = ReadIngredient.typed("e 471")
        XCTAssertEqual(typed.printed, "e 471")
        XCTAssertEqual(typed.name, "e 471")
        XCTAssertEqual(typed.eNumber, "E471")
        XCTAssertEqual(typed.source, .unknown)
        XCTAssertFalse(typed.sourceStated)
        XCTAssertFalse(typed.alcohol)
        XCTAssertEqual(ReadIngredient.typed("Zucker").eNumber, "")
    }

    // MARK: Diet, Strictness, Topic, TopicChoice

    func testDietSymbolsAndTextsAreComplete() {
        XCTAssertEqual(Diet.allCases, [.halal, .kosher, .vegetarian, .vegan])
        XCTAssertEqual(Set(Diet.allCases.map(\.symbol)).count, 4, "vier verschiedene neutrale Zeichen")
        for d in Diet.allCases {
            XCTAssertEqual(d.id, d.rawValue)
            XCTAssertNotEqual(d.title, "diet.\(d.rawValue)")
            XCTAssertNotEqual(d.subtitle, "diet.\(d.rawValue).sub")
        }
    }

    func testStrictnessSymbolAndTexts() {
        XCTAssertNotEqual(Strictness.normal.symbol, Strictness.strict.symbol)
        for s in Strictness.allCases {
            XCTAssertNotEqual(s.title, "strict.\(s.rawValue)")
            XCTAssertNotEqual(s.subtitle, "strict.\(s.rawValue).sub")
        }
    }

    func testTopicRawValuesAndDiets() {
        XCTAssertEqual(Topic.allCases, [.alcoholCarrier, .insect, .shellfish])
        XCTAssertEqual(Topic.alcoholCarrier.rawValue, "alcohol")
        XCTAssertEqual(Topic.alcoholCarrier.diets, [.halal])
        XCTAssertEqual(Topic.shellfish.diets, [.halal])
        XCTAssertEqual(Topic.insect.diets, [.halal, .kosher, .vegetarian])
        XCTAssertEqual(TopicChoice.acceptable.rawValue, "ok")
        for t in Topic.allCases {
            XCTAssertNotEqual(t.title, "topic.\(t.rawValue)")
            XCTAssertNotEqual(t.subtitle, "topic.\(t.rawValue).sub")
        }
        for c in TopicChoice.allCases { XCTAssertNotEqual(c.title, "topic.choice.\(c.rawValue)") }
    }

    // MARK: DietProfile

    func testProfileInitNormalisesDietsAndTopics() {
        XCTAssertEqual(DietProfile(diets: [], strictness: .normal).diets, [.halal], "ohne Auswahl gilt Halal")
        XCTAssertEqual(DietProfile(diets: [.vegan, .halal, .vegan], strictness: .strict).diets, [.halal, .vegan])
        let profile = DietProfile(diets: [.halal], strictness: .normal, topics: [.insect: .auto, .shellfish: .avoid])
        XCTAssertEqual(profile.topics, [.shellfish: .avoid], ".auto wird nicht gespeichert")
        XCTAssertEqual(profile.choice(.insect), .auto)
        XCTAssertEqual(profile.choice(.shellfish), .avoid)
    }

    func testRelevantTopicsFollowDiets() {
        XCTAssertEqual(DietProfile(diets: [.halal], strictness: .normal).relevantTopics, [.alcoholCarrier, .insect, .shellfish])
        XCTAssertEqual(DietProfile(diets: [.kosher], strictness: .normal).relevantTopics, [.insect])
        XCTAssertEqual(DietProfile(diets: [.vegetarian], strictness: .normal).relevantTopics, [.insect])
        XCTAssertEqual(DietProfile(diets: [.vegan], strictness: .normal).relevantTopics, [])
    }

    func testProfileFromAnswers() {
        let answers = OnboardingAnswers(values: ["diets": "vegan,kosher,unsinn", "strictness": "strict"])
        let profile = DietProfile(answers: answers)
        XCTAssertEqual(profile.diets, [.kosher, .vegan])
        XCTAssertEqual(profile.strictness, .strict)
        let empty = DietProfile(answers: OnboardingAnswers())
        XCTAssertEqual(empty.diets, [.halal])
        XCTAssertEqual(empty.strictness, .normal)
        XCTAssertEqual(DietProfile(answers: OnboardingAnswers(values: ["strictness": "extrem"])).strictness, .normal)
    }

    func testFromRawStringsIgnoresBrokenParts() {
        let profile = DietProfile.from(dietsRaw: "vegan,halal,xyz", strictRaw: "strict;alcohol=ok;insect=bogus;shellfish=avoid;junk;a=b=c")
        XCTAssertEqual(profile.diets, [.halal, .vegan])
        XCTAssertEqual(profile.strictness, .strict)
        XCTAssertEqual(profile.topics, [.alcoholCarrier: .acceptable, .shellfish: .avoid])
        XCTAssertEqual(DietProfile.from(dietsRaw: "halal", strictRaw: "weird").strictness, .normal)
        XCTAssertEqual(DietProfile.from(dietsRaw: "halal", strictRaw: "").strictness, .normal)
        XCTAssertEqual(DietProfile.from(dietsRaw: "xyz", strictRaw: "normal").diets, [.halal], "nur ungültige Werte ergeben Halal")
    }

    func testStrictRawRoundTripAndOrder() {
        let plain = DietProfile(diets: [.halal], strictness: .normal)
        XCTAssertEqual(plain.strictRaw, "normal")
        let profile = DietProfile(diets: [.halal], strictness: .strict, topics: [.shellfish: .avoid, .alcoholCarrier: .acceptable])
        XCTAssertEqual(profile.strictRaw, "strict;alcohol=ok;shellfish=avoid", "Reihenfolge wie Topic.allCases")
        XCTAssertEqual(DietProfile.from(dietsRaw: "halal", strictRaw: profile.strictRaw), profile)
    }

    func testSummaryJoinsDietTitles() {
        let profile = DietProfile(diets: [.vegan, .halal], strictness: .normal)
        XCTAssertEqual(profile.summary, "\(Diet.halal.title) · \(Diet.vegan.title)")
    }

    func testSaveAndLoadRoundTripKeepsUserDataLocal() {
        let defaults = UserDefaults.standard
        let keys = [DietProfile.dietsKey, DietProfile.strictKey]
        let savedValues = keys.map { defaults.object(forKey: $0) }
        let savedAnswers = OnboardingStore.load()
        defer {
            for (key, value) in zip(keys, savedValues) { defaults.set(value, forKey: key) }
            OnboardingStore.save(savedAnswers)
        }
        let profile = DietProfile(diets: [.kosher, .vegetarian], strictness: .strict, topics: [.insect: .avoid])
        profile.save()
        XCTAssertEqual(defaults.string(forKey: DietProfile.dietsKey), "kosher,vegetarian")
        XCTAssertEqual(defaults.string(forKey: DietProfile.strictKey), "strict;insect=avoid")
        XCTAssertEqual(DietProfile.load(), profile)
        XCTAssertEqual(OnboardingStore.load()["diets"], "kosher,vegetarian")
        XCTAssertEqual(OnboardingStore.load()["strictness"], "strict")
    }

    func testLoadWithoutOwnKeysFallsBackToOnboardingAnswers() {
        let defaults = UserDefaults.standard
        let keys = [DietProfile.dietsKey, DietProfile.strictKey]
        let savedValues = keys.map { defaults.object(forKey: $0) }
        let savedAnswers = OnboardingStore.load()
        defer {
            for (key, value) in zip(keys, savedValues) { defaults.set(value, forKey: key) }
            OnboardingStore.save(savedAnswers)
        }
        keys.forEach { defaults.removeObject(forKey: $0) }
        OnboardingStore.save(OnboardingAnswers(values: ["diets": "vegan", "strictness": "strict"]))
        let profile = DietProfile.load()
        XCTAssertEqual(profile.diets, [.vegan])
        XCTAssertEqual(profile.strictness, .strict)
    }

    // MARK: Check

    func testCheckTrimsNamesAndStartsWithDefaults() {
        let check = Check(reading: reading([item("Zucker")], product: ProductInfo(name: "  Keks \n", brand: " Marke ", labelLanguage: "de")), photo: Data([1, 2]))
        XCTAssertEqual(check.productName, "Keks")
        XCTAssertEqual(check.brand, "Marke")
        XCTAssertEqual(check.photo, Data([1, 2]))
        XCTAssertFalse(check.onShelf)
        XCTAssertFalse(check.onList)
        XCTAssertFalse(check.listDone)
        XCTAssertFalse(check.makerAnswered)
        XCTAssertNil(check.askedMakerAt)
        XCTAssertTrue(check.overrides.isEmpty)
    }

    func testCheckReadingRoundTripAndBrokenData() {
        let original = reading([item("Zucker", e: "E100")])
        let check = Check(reading: original, photo: nil)
        XCTAssertEqual(check.reading, original)
        check.reading = nil
        XCTAssertNil(check.readingData)
        XCTAssertNil(check.reading)
        check.readingData = Data("kein json".utf8)
        XCTAssertNil(check.reading)
        check.reading = original
        XCTAssertEqual(check.reading, original)
    }

    func testCheckOverridesRoundTripAndBrokenData() {
        let check = Check(reading: reading([item("Gelatine")]), photo: nil)
        check.overrides = ["gelatine": Override(source: .plant, alcoholFree: true)]
        XCTAssertEqual(check.overrides["gelatine"], Override(source: .plant, alcoholFree: true))
        check.overridesData = Data("kaputt".utf8)
        XCTAssertTrue(check.overrides.isEmpty)
    }

    func testCheckDisplayName() {
        func make(_ name: String, _ brand: String) -> Check {
            Check(reading: reading([item("a")], product: ProductInfo(name: name, brand: brand, labelLanguage: "de")), photo: nil)
        }
        XCTAssertEqual(make("Keks", "").displayName, "Keks")
        XCTAssertEqual(make("Keks", "Marke").displayName, "Keks · Marke")
        XCTAssertEqual(make("", "").displayName, T("product.unknown"))
        XCTAssertEqual(make("   ", "Marke").displayName, "\(T("product.unknown")) · Marke")
    }

    // MARK: Rückfrage

    func testIngredientAnswerDecodingIsTolerant() throws {
        let decoder = JSONDecoder()
        XCTAssertEqual(try decoder.decode(IngredientAnswer.self, from: Data(#"{"answer":"a","needs":"maker"}"#.utf8)).needs, .maker)
        XCTAssertEqual(try decoder.decode(IngredientAnswer.self, from: Data(#"{"answer":"a","needs":"photo"}"#.utf8)).needs, .photo)
        XCTAssertEqual(try decoder.decode(IngredientAnswer.self, from: Data(#"{"answer":"a"}"#.utf8)).needs, .none, "fehlendes Feld")
        XCTAssertEqual(try decoder.decode(IngredientAnswer.self, from: Data(#"{"answer":"a","needs":5}"#.utf8)).needs, .none, "falscher Typ")
        XCTAssertThrowsError(try decoder.decode(IngredientAnswer.self, from: Data(#"{"needs":"maker"}"#.utf8)), "ohne Antwort ist es kein Ergebnis")
        XCTAssertEqual(IngredientAnswer(answer: "x", needs: .photo).answer, "x")
    }

    func testQuestionSummaryDetails() {
        let label = reading([item("Gelatine")], product: ProductInfo(name: "Gummibärchen", brand: "", labelLanguage: "de"), rawText: String(repeating: "Z", count: 3000))
        let stated = item("Gelatine", name: "Gelatine", e: "E441", source: .pork, stated: true, alcohol: true)
        let text = IngredientQuestion.summary(for: stated, reading: label)
        XCTAssertTrue(text.contains("Ingredient as printed: Gelatine"))
        XCTAssertTrue(text.contains("E-number: E441"))
        XCTAssertTrue(text.contains("Source stated on the label: pork"))
        XCTAssertTrue(text.contains("Label mentions alcohol"))
        XCTAssertTrue(text.contains("Product: Gummibärchen"))
        XCTAssertLessThanOrEqual(text.count, 2000)
        let excerpt = text.components(separatedBy: "Ingredient list (excerpt): ").last ?? ""
        XCTAssertEqual(excerpt.prefix { $0 == "Z" }.count, 900, "Auszug höchstens 900 Zeichen")
    }

    func testQuestionSummaryMinimalAndNeverContainsProfileWords() {
        let plain = IngredientQuestion.summary(for: item("Zucker"), reading: reading([item("Zucker")], product: ProductInfo(name: "", brand: "", labelLanguage: "de")))
        XCTAssertTrue(plain.contains("Source not stated on the label"))
        XCTAssertFalse(plain.contains("E-number"))
        XCTAssertFalse(plain.contains("alcohol"))
        XCTAssertFalse(plain.contains("Product:"))
        XCTAssertFalse(plain.contains("excerpt"))
        for word in ["halal", "kosher", "vegan", "profile", "verdict"] {
            XCTAssertFalse(plain.lowercased().contains(word), "'\(word)' darf nicht in der Rückfrage stehen")
        }
    }

    func testQuestionSuggestionsDependOnAlcohol() {
        let without = IngredientQuestion.suggestions(for: item("Zucker"))
        let with = IngredientQuestion.suggestions(for: item("Aroma", alcohol: true))
        XCTAssertEqual(without, [T("followup.s.source"), T("followup.s.label"), T("followup.s.alternative")])
        XCTAssertEqual(with, [T("followup.s.source"), T("followup.s.label"), T("followup.s.alcohol")])
    }
}
