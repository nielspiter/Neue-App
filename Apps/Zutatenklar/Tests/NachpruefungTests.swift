import XCTest
import PhotoCore
@testable import Zutatenklar

/// Nachprüfung vom 28.12.2026: je Mangel ein Test. Die Zuordnung der Zutaten (N4, N5, N8) steht in `RealIngredientsTests`.
final class NachpruefungTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)

    private func item(_ printed: String) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: .unknown, sourceStated: false, alcohol: false, note: "")
    }

    private func reading(_ names: [String], raw: String = "", readable: Readability = .full, traces: [String] = []) -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: "Kekse", brand: "", labelLanguage: "de"),
                     rawText: raw, ingredients: names.map(item), seals: [], mayContain: traces, photoTip: "")
    }

    private func status(_ reading: LabelReading, _ profile: DietProfile, _ own: [String: Override] = [:]) -> CheckStatus {
        Rules.status(reading, overrides: own, profile: profile)
    }

    // MARK: N1 Vollständigkeit

    func testAppendedRestNeedsConfirmation() {
        let joined = reading(["Zucker"], readable: .partial).appending(reading(["Salz"]))
        XCTAssertEqual(joined.readable, .partial)
        XCTAssertEqual(status(joined, vegan), .incomplete)
        XCTAssertEqual(status(joined.confirmedComplete, vegan), .fits)
        XCTAssertEqual(status(joined.confirmedComplete.appending(reading(["Wasser"])), vegan), .incomplete, "ein weiteres Foto braucht eine neue Bestätigung")
    }

    func testCameraPhotosNeedProofOfStartEndAndOverlap() {
        var one = reading(["Zucker"])
        XCTAssertEqual(status(one.fromPhotos(1), vegan), .incomplete, "ohne Angabe zu Anfang und Ende kein Beweis")
        one.showsStart = true
        one.showsEnd = true
        XCTAssertEqual(status(one.fromPhotos(1), vegan), .fits)
        XCTAssertEqual(status(one.fromPhotos(2), vegan), .incomplete, "zwei Fotos ohne belegte Überlappung")
        one.gapless = false
        XCTAssertEqual(status(one.fromPhotos(2), vegan), .incomplete)
        one.gapless = true
        XCTAssertEqual(status(one.fromPhotos(2), vegan), .fits)
        one.showsEnd = false
        XCTAssertEqual(status(one.fromPhotos(2), vegan), .incomplete)
        XCTAssertEqual(one.cleaned.readable, .partial, "„vollständig“ ohne Ende ist nicht vollständig")
        XCTAssertEqual(status(one.fromPhotos(2).confirmedComplete, vegan), .fits, "nur die Person kann das bestätigen")
    }

    func testAnswerWithAndWithoutTheNewFieldsIsRead() throws {
        let old = #"{"is_ingredient_list":true,"readable":"full","product":{"name":"","brand":"","label_language":"de"},"raw_text":"","ingredients":[],"seals":[],"may_contain":[],"photo_tip":""}"#
        XCTAssertNil(try JSONDecoder().decode(LabelReading.self, from: Data(old.utf8)).showsStart)
        let new = old.replacingOccurrences(of: #""readable""#, with: #""shows_start":true,"shows_end":false,"gapless":true,"readable""#)
        let answer = try JSONDecoder().decode(LabelReading.self, from: Data(new.utf8))
        XCTAssertEqual([answer.showsStart, answer.showsEnd, answer.gapless], [true, false, true])
    }

    // MARK: N2, N6 Restfotos

    func testUnusableRestPhotoKeepsTheStartedCheck() {
        XCTAssertEqual(RestPhoto.pending("Prüfung", after: reading(["Zucker"], readable: .unreadable)), "Prüfung")
        XCTAssertEqual(RestPhoto.pending("Prüfung", after: reading([])), "Prüfung")
        XCTAssertNil(RestPhoto.pending("Prüfung", after: reading(["Zucker"])), "nächstes Produkt: neue Prüfung")
    }

    func testRestPhotosAreFreeAndSaySo() {
        XCTAssertTrue(AppRecipe.scanConfig(rest: true).isFreeOfCharge)
        XCTAssertFalse(AppRecipe.scanConfig().isFreeOfCharge)
        XCTAssertTrue(AppRecipe.scanConfig(rest: true).tips.contains(T("scan.rest.free", RestPhoto.freePerCheck)))
    }

    // MARK: N3 Volltext gegen Aufzählung

    func testIngredientOnlyInRawTextKeepsResultOpen() {
        let gap = reading(["Zucker", "Salz"], raw: "Zutaten: Zucker, Gelatine, Salz.")
        XCTAssertEqual(Rules.missing(in: gap).map(\.printed), ["Gelatine"])
        XCTAssertEqual(status(gap, vegan), .incomplete)
        XCTAssertEqual(status(gap.confirmedComplete, vegan), .incomplete, "„Ja, alles da“ löst den Widerspruch nicht auf")
        XCTAssertTrue(Rules.product(.vegan, results: Rules.results(for: gap, overrides: [:], profile: vegan), reading: gap).notes.contains(T("note.missing", "Gelatine")))
        let added = gap.adding(Rules.missing(in: gap))
        XCTAssertTrue(Rules.missing(in: added).isEmpty)
        XCTAssertEqual(status(added, vegan), .conflicts)
        XCTAssertEqual(status(gap.ignoring(Rules.missing(in: gap)), vegan), .fits, "von der Person verneint")
    }

    func testUnknownWordOnlyInRawTextAlsoCounts() {
        XCTAssertEqual(Rules.missing(in: reading(["Zucker"], raw: "Zutaten: Zucker, Xqzvbium.")).map(\.printed), ["Xqzvbium"])
        XCTAssertEqual(Rules.missing(in: reading(["Zucker"], raw: "Zutaten: Xqzvbium: Zucker.")).map(\.printed), [], "eine Überschrift ist keine Zutat")
    }

    func testRawTextThatMatchesRaisesNoGap() {
        let names = ["Weizenmehl", "Zucker", "Butter", "Emulgator: Sojalecithin", "Citronensäure"]
        let raw = "Butterkekse 200 g. Zutaten: Weizenmehl (45 %), Zucker, Butter 12 %, Emulgator: Sojalecithin; Säuerungsmittel: Citronen-\nsäure. "
            + "Kann Spuren von Ei und Haselnüssen enthalten. Kühl und trocken lagern. Nährwerte je 100 g: Eiweiß 6 g, davon Zucker 20 g."
        XCTAssertEqual(Rules.missing(in: reading(names, raw: raw)).map(\.printed), [])
    }

    /// Die Beispiel-Etiketten sind in allen Sprachen in sich stimmig.
    func testDemoLabelsHaveNoGap() throws {
        for lang in AppLanguageChoice.supported {
            let name = lang == "de" ? "DemoLabel" : "DemoLabel.\(lang)"
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
            let demo = try JSONDecoder().decode(LabelReading.self, from: Data(contentsOf: url)).cleaned
            XCTAssertEqual(Rules.missing(in: demo).map(\.printed), [], lang)
        }
    }

    // MARK: N7, N10 Spuren und Hinweis

    func testTracesAndAllergyNoticeTravelWithTheVerdict() {
        let check = Check(reading: reading(["Zucker"], traces: ["Milch", "Ei"]), photo: nil)
        check.onList = true
        let line = T("traces.short", "Milch, Ei")
        for text in [ShelfExport.single(check, profile: vegan), ShelfExport.text([check], profile: vegan), ShelfExport.shoppingList([check], profile: vegan)] {
            XCTAssertTrue(text.contains(line), text)
            XCTAssertTrue(text.contains(T("result.allergy")), text)
        }
        XCTAssertNil(TraceLine.short(reading(["Zucker"])))
        XCTAssertEqual(TraceLine.full(check.reading), T("result.traces", "Milch, Ei"))
    }

    // MARK: N11

    func testReminderStaysUntilEveryQuestionIsAnswered() {
        let list = reading(["Gelatine", "Glycerin", "Zucker"])
        let results = Rules.results(for: list, overrides: [:], profile: halal)
        XCTAssertGreaterThanOrEqual(MakerQuestion.uniqueQuestions(results).count, 2)
        let plant = Override(source: .plant, alcoholFree: true)
        var own = [Rules.key(list.ingredients[0]): plant]
        XCTAssertFalse(MakerQuestion.allAnswered(results, overrides: own))
        own[Rules.key(list.ingredients[1])] = plant
        XCTAssertTrue(MakerQuestion.allAnswered(results, overrides: own))
    }

    func testOwnAnswerSurvivesATypoFixButNotAnotherIngredient() {
        let plant = Override(source: .plant, alcoholFree: true)
        let old = reading(["Glycerln", "Zucker"])
        let fixed = OverrideCarry.apply(["glycerln": plant], from: old, to: reading(["Glycerin", "Zucker"]))
        XCTAssertEqual(fixed, OverrideCarry.Outcome(overrides: ["glycerin": plant], lost: []))
        let other = OverrideCarry.apply(["glycerln": plant], from: old, to: reading(["Schweinefett", "Zucker"]))
        XCTAssertEqual(other, OverrideCarry.Outcome(overrides: [:], lost: ["Glycerln"]))
        let same = OverrideCarry.apply(["glycerln": plant], from: old, to: old)
        XCTAssertEqual(same, OverrideCarry.Outcome(overrides: ["glycerln": plant], lost: []))
        XCTAssertFalse(OverrideCarry.isSame(item("Rinderfett"), item("Kinderfett")), "andere Zutat laut Tabelle")
    }

    func testPrivacyManifestNamesFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let time = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(time?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }
}
