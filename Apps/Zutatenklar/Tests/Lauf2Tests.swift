import XCTest
@testable import Zutatenklar

/// Nachprüfung nach Lauf 1 (28.12.2026): M1 bis M4 und die kleinen Reste. Alltagsnamen, Alltagslisten und Bio-Etiketten stehen in `Everyday.json`.
final class Lauf2Tests: XCTestCase {
    private struct Everyday: Decodable {
        let basics: [String: String]
        /// „Sprache|Produkt|Zutat|Zutat …“, die 36 Listen des Prüfers.
        let lists: [String]
        /// „Zutat|Zutat#Hinweis“, zehn je Sprache.
        let labels: [String: [String]]
    }

    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)
    private let halal = DietProfile(diets: [.halal], strictness: .normal)

    private func everyday() throws -> Everyday {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Everyday", withExtension: "json"))
        return try JSONDecoder().decode(Everyday.self, from: Data(contentsOf: url))
    }

    private func item(_ printed: String) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: .unknown, sourceStated: false, alcohol: false, note: "")
    }

    private func verdict(_ printed: String, _ diet: Diet, _ strictness: Strictness = .normal) -> Verdict {
        Rules.evaluate(item(printed), override: nil, diet: diet, strictness: strictness).verdict
    }

    private func reading(_ names: [String], raw: String, traces: [String] = []) -> LabelReading {
        LabelReading(isIngredientList: true, readable: .full, product: ProductInfo(name: "Kekse", brand: "", labelLanguage: "de"),
                     rawText: raw, ingredients: names.map(item), seals: [], mayContain: traces, photoTip: "")
    }

    private func status(_ reading: LabelReading, _ profile: DietProfile) -> CheckStatus { Rules.status(reading, overrides: [:], profile: profile) }
    private func gaps(_ names: [String], _ raw: String, traces: [String] = []) -> [String] {
        Rules.missing(in: reading(names, raw: raw, traces: traces)).map(\.printed)
    }

    // MARK: M1 Eine Berichtigung löscht keine fremde Warnung

    /// Genau der Ablauf des Prüfers.
    func testCorrectingOneWordKeepsTheWarningAboutAnother() {
        let list = reading(["Zucker", "Sa1z"], raw: "Zucker, Schweinegelatine, Sa1z")
        XCTAssertEqual(Rules.missing(in: list).map(\.printed), ["Schweinegelatine"])
        let fixed = TextEdit.apply("Zucker\nSalz", to: list)
        XCTAssertEqual(fixed.rawText, list.rawText, "der gelesene Volltext bleibt")
        XCTAssertEqual(Rules.missing(in: fixed).map(\.printed), ["Schweinegelatine"], "die Warnung bleibt, der Lesefehler meldet sich nicht")
        XCTAssertEqual(status(fixed, vegan), .incomplete)
        XCTAssertEqual(status(fixed, halal), .incomplete)
        XCTAssertEqual(fixed.takenBack, [])
        // Mit dem Schalter „Die Liste ist vollständig“.
        let confirmed = fixed.confirmedComplete.ignoring(Rules.missing(in: fixed))
        XCTAssertEqual(status(confirmed, vegan), .fits)
        XCTAssertEqual(confirmed.takenBack, ["Schweinegelatine"], "auch über den Schalter bleibt es sichtbar")
    }

    func testEachWarningIsTakenBackOnItsOwn() {
        let list = reading(["Zucker"], raw: "Zucker, Schweinegelatine, Karmin")
        let missing = Rules.missing(in: list)
        XCTAssertEqual(missing.map(\.printed), ["Schweinegelatine", "Karmin"])
        let one = list.ignoring([missing[0]])
        XCTAssertEqual(Rules.missing(in: one).map(\.printed), ["Karmin"])
        XCTAssertEqual(status(one, vegan), .incomplete)
        let both = one.ignoring([missing[1]])
        XCTAssertEqual(status(both, vegan), .fits)
        XCTAssertEqual(both.takenBack, ["Schweinegelatine", "Karmin"])
        let back = both.restoring("Karmin")
        XCTAssertEqual(back.takenBack, ["Schweinegelatine"])
        XCTAssertEqual(status(back, vegan), .conflicts, "„steht doch drauf“ zählt wieder")
    }

    func testTakenBackIsShownWhereverTheVerdictIs() throws {
        let done = reading(["Zucker"], raw: "Zucker, Schweinegelatine").ignoring([item("Schweinegelatine")])
        let line = T("result.takenback", "Schweinegelatine")
        XCTAssertEqual(TraceLine.takenBack(done), line)
        XCTAssertNil(TraceLine.takenBack(reading(["Zucker"], raw: "Zucker")))
        let check = Check(reading: done, photo: nil)
        check.onList = true
        for text in [ShelfExport.single(check, profile: vegan), ShelfExport.text([check], profile: vegan), ShelfExport.shoppingList([check], profile: vegan)] {
            XCTAssertTrue(text.contains(line), text)
        }
        let stored = try JSONDecoder().decode(LabelReading.self, from: JSONEncoder().encode(done))
        XCTAssertEqual(stored, done, "bleibt gespeichert")
    }

    func testUnknownNumberOnlyInTheFullTextIsAGap() {
        XCTAssertEqual(gaps(["Zucker", "Salz"], "Zucker, Salz, E630"), ["E630"])
        XCTAssertEqual(gaps(["Zucker", "E 630"], "Zucker, E630"), [], "nur anders geschrieben")
    }

    func testDeletingALineIsVisible() {
        let list = reading(["Zucker", "Gelatine", "Salz"], raw: "Zucker, Gelatine, Salz")
        let edited = TextEdit.apply("Zucker\nSalz", to: list)
        XCTAssertEqual(edited.takenBack, ["Gelatine"])
        XCTAssertEqual(TextEdit.apply("Zucker\nGelatine\nSalz", to: edited).takenBack, [], "wieder eingetragen")
        XCTAssertEqual(TextEdit.apply("Zucker\nGelatine", to: list).takenBack, [], "Salz ist harmlos und braucht keinen Vermerk")
        // Etwas anderes eingetragen ist keine Berichtigung eines Lesefehlers.
        XCTAssertEqual(TextEdit.apply("Zucker\nPektin\nSalz", to: list).takenBack, ["Gelatine"])
    }

    // MARK: M2 Alltägliches, ohne Spielraum

    /// Jede Grundzutat jeder Sprache einzeln: halal, vegetarisch und vegan nichts Fragliches. Koscher ebenso, außer bei Essig (Trauben).
    func testEveryBasicIngredientFits() throws {
        let basics = try everyday().basics
        XCTAssertEqual(Set(basics.keys), Set(AppLanguageChoice.supported))
        for (lang, text) in basics {
            let names = text.split(separator: "|").map(String.init)
            XCTAssertGreaterThanOrEqual(names.count, 40, lang)
            for name in names {
                let vinegar = Lexicon.shared.entries(inText: name).contains { ["vinegar", "winevinegar"].contains($0.id) }
                for diet in Diet.allCases where !(diet == .kosher && vinegar) { XCTAssertEqual(verdict(name, diet), .fits, "\(lang) \(name) \(diet)") }
            }
        }
    }

    /// Die 36 harmlosen Alltagslisten: offen bleibt nur, was wirklich offen ist, und der Grund steht dabei.
    func testEverydayListsStayOpenOnlyForAReason() throws {
        let lists = try everyday().lists.map { $0.split(separator: "|").map(String.init) }
        XCTAssertEqual(lists.count, 36)
        var open: [String: [String]] = [:]
        for cells in lists {
            let results = Rules.results(for: reading(Array(cells.dropFirst(2)), raw: cells.dropFirst(2).joined(separator: ", ")), overrides: [:], profile: vegan)
            XCTAssertFalse(results.contains { $0.worst == .conflicts }, cells[1])
            let names = results.filter { $0.worst != .fits }
            if !names.isEmpty { open["\(cells[0]) \(cells[1])"] = names.map(\.ingredient.printed) }
            for name in names { XCTAssertFalse(name.perDiet[.vegan]?.reason.isEmpty ?? true, name.ingredient.printed) }
        }
        // Honigwabe oder Karamell ohne Honig; Calciumphosphat aus Gestein oder Knochen.
        XCTAssertEqual(open, ["en Granola": ["Honeycomb"], "en Oat drink": ["Calcium phosphates"]])
    }

    func testVagueWordsStayOpen() {
        for name in ["glace sucre", "icing", "Fett", "graisse", "grassi", "vetten", "tłuszcz", "Öl mit Xqzvb", "tahini Xqzvb", "petit salé", "kidney", "gehakt met ui",
                     "levure de bière", "Vitamin K", "Hummus", "pain"] {
            XCTAssertNotEqual(verdict(name, .vegan), .fits, name)
        }
        for name in ["kidney beans", "Kidneybohnen", "haricots kidney"] { XCTAssertNotEqual(verdict(name, .vegan), .conflicts, name) }
        XCTAssertEqual(verdict("kidney beans", .vegan), .fits)
    }

    // MARK: M3 Hinweise und Fußnoten

    func testBioLabelsRaiseNoGapButGelatineDoes() throws {
        let gelatine = ["de": "Gelatine", "en": "gelatine", "fr": "gélatine", "es": "gelatina", "it": "gelatina", "pt": "gelatina", "nl": "gelatine", "pl": "żelatyna"]
        let labels = try everyday().labels
        XCTAssertEqual(Set(labels.keys), Set(AppLanguageChoice.supported))
        for (lang, list) in labels {
            XCTAssertEqual(list.count, 10, lang)
            let animal = try XCTUnwrap(gelatine[lang])
            for label in list {
                let parts = label.components(separatedBy: "#"), names = parts[0].split(separator: "|").map(String.init)
                let start = names.joined(separator: "*, ") + ". "
                XCTAssertEqual(gaps(names, start + parts[1]), [], "\(lang) \(parts[1])")
                for note in ["\(animal) \(parts[1])", "\(parts[1]), \(animal)", "\(parts[1]). \(animal)"] {
                    XCTAssertTrue(gaps(names, start + note).contains { Lexicon.fold($0).contains(Lexicon.fold(animal)) }, "\(lang) \(note)")
                }
            }
        }
    }

    func testUnknownWordsInNotesStayOpen() {
        for note in ["Xqzvbium aus Italien", "*Xqzvb aus biologischem Anbau", "Fett aus Italien", "Allergene sind Xqzvb", "Wild aus Deutschland"] {
            XCTAssertFalse(gaps(["Zucker"], "Zucker. \(note)").isEmpty, note)
        }
        XCTAssertEqual(gaps(["Zucker"], "sugar, fat from turkey"), ["fat from turkey"], "nur „origin“ und „made in“ meinen das Land")
        XCTAssertEqual(gaps(["Zucker"], "Zucker. Made in Turkey"), [])
    }

    /// K4: Lagerung und Spuren in Klammern verstecken keine Zutat dahinter.
    func testIngredientsAfterStorageAndTracesAreSeen() {
        XCTAssertEqual(gaps(["Zucker"], "Zucker. Lagerung: kühl und trocken, Gelatine"), ["Gelatine"])
        XCTAssertEqual(gaps(["sugar"], "sugar (contains traces of milk), gelatine", traces: ["milk"]), ["gelatine"])
        XCTAssertEqual(gaps(["sucre"], "sucre (peut contenir: lait, œufs), gélatine", traces: ["lait", "œufs"]), ["gélatine"])
        XCTAssertEqual(gaps(["sugar"], "sugar, contains traces of milk, gelatine", traces: ["milk"]), ["gelatine"])
        XCTAssertEqual(gaps(["Zucker"], "Zucker. Dieses Produkt wird in einem Betrieb hergestellt, der auch Milch verarbeitet."), [])
    }

    // MARK: M4 Pflanzliches geht vor

    func testPlantCompoundsAreNeverAnimal() {
        for name in ["Kokosmilchpulver", "Sojamilchpulver", "Reismilchpulver", "Mandelmilchpulver", "Hafermilchpulver", "Kokosmilchextrakt", "Kokosnussmilchpulver", "kokosmelkpoeder",
                     "sojamelkpoeder", "soymilk powder", "coconut milk powder", "lait de coco en poudre", "leche de coco en polvo", "latte di cocco in polvere", "leite de coco em pó",
                     "mleko kokosowe w proszku", "Kakaobutter", "Kakaobutterpulver", "Erdnussbutter", "pindakaas", "cream of coconut", "Vleestomaten", "vleestomaat",
                     "aceto di alcool", "aceto d'alcool", "aceto di alcol", "Branntweinessig", "vinaigre d'alcool", "vinagre de alcohol", "vinagre de álcool", "alcoholazijn",
                     "ocet spirytusowy", "spirit vinegar", "Sherryessig", "Champagneressig"] {
            for diet in [Diet.halal, .vegetarian, .vegan] { XCTAssertEqual(verdict(name, diet), .fits, "\(name) \(diet)") }
        }
        // Milch bleibt Milch, Alkohol bleibt Alkohol.
        for name in ["Milchpulver", "Vollmilchpulver", "melkpoeder", "Kokosmilchschokolade", "Milchpulver mit Kokos"] { XCTAssertEqual(verdict(name, .vegan), .conflicts, name) }
        for name in ["alcool", "Branntwein", "sherry", "cider"] { XCTAssertNotEqual(verdict(name, .halal), .fits, name) }
    }

    // MARK: Kleine Reste

    func testNutCreamsStayOpen() {
        for name in ["Haselnusscreme", "hazelnut cream", "crème d'amandes", "crema di nocciole", "Erbsenrahm"] { XCTAssertEqual(verdict(name, .vegan), .unclear, name) }
        for name in ["Hafercreme", "coconut cream", "crème de coco", "Mandelmus", "almond butter"] { XCTAssertEqual(verdict(name, .vegan), .fits, name) }
    }

    func testBloodAndTriacetin() {
        for name in ["Blut", "Blutplasma", "blood plasma", "sangre", "bloedplasma", "krew"] {
            for diet in Diet.allCases { XCTAssertEqual(verdict(name, diet), .conflicts, "\(name) \(diet)") }
        }
        XCTAssertNotEqual(verdict("blood orange", .vegan), .conflicts)
        for name in ["E1518", "Triacetin"] { for diet in Diet.allCases { XCTAssertEqual(verdict(name, diet), .unclear, name) } }
        XCTAssertFalse(Lexicon.shared.entry(forENumber: "E1518")?.ask.isEmpty ?? true)
    }

    func testRestPhotosAreLimited() {
        var check = reading(["Zucker"], raw: "")
        for number in 1...RestPhoto.freePerCheck {
            XCTAssertTrue(RestPhoto.isFree(check), "\(number)")
            XCTAssertEqual(RestPhoto.hint(check), T("scan.rest.free", 5))
            check = check.appending(reading(["Salz"], raw: ""))
        }
        XCTAssertFalse(RestPhoto.isFree(check))
        XCTAssertEqual(RestPhoto.hint(check), T("scan.rest.counted", 5))
    }

    func testSixthRestPhotoCounts() {
        var check = reading(["Zucker"], raw: "")
        check.restPhotos = RestPhoto.freePerCheck
        XCTAssertFalse(AppRecipe.scanConfig(rest: true, of: check).isFreeOfCharge)
        XCTAssertTrue(AppRecipe.scanConfig(rest: true, of: check).tips.contains(T("scan.rest.counted", 5)))
    }

    /// K5: Ohne Dienst-Adresse kein Beispiel als Ergebnis; nur die automatischen Bildschirmfotos zeigen es.
    func testNoSampleResultWithoutTheService() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "zutatenklar.test.\(UUID().uuidString)"))
        XCTAssertFalse(ScanService.usesSample(defaults))
        XCTAssertFalse(ScanService.canScan(configured: false, defaults))
        XCTAssertTrue(ScanService.canScan(configured: true, defaults))
        defaults.set(true, forKey: "shotScan")
        XCTAssertTrue(ScanService.canScan(configured: false, defaults))
    }
}
