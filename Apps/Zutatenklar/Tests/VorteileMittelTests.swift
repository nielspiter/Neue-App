import XCTest
import PhotoCore
@testable import Zutatenklar

/// Kennzeichen und Quelle, Art und Ersatz aus dem eigenen Verlauf, Warnung mit Profil, Ansagen.
@MainActor
final class VorteileMittelTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .normal)
    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)

    private func item(_ printed: String, source: Source = .unknown) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: source, sourceStated: false, alcohol: false, note: "")
    }

    private func reading(_ items: [ReadIngredient], readable: Readability = .full, name: String = "Test") -> LabelReading {
        LabelReading(isIngredientList: true, readable: readable, product: ProductInfo(name: name, brand: "", labelLanguage: "de"),
                     rawText: items.map(\.printed).joined(separator: ", "), ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func check(_ name: String, _ ingredient: String, kind: ProductKind?, daysAgo: Double = 0,
                       readable: Readability = .full) -> Check {
        let check = Check(reading: reading([item(ingredient)], readable: readable, name: name), photo: nil)
        check.kind = kind
        check.date = Date(timeIntervalSinceNow: -daysAgo * 86_400)
        return check
    }

    // MARK: Grund mit Sicherheit der Aussage

    func testDisputedAloneNeverConflictsWithoutOwnStrictChoice() {
        for entry in Lexicon.shared.entries {
            for diet in Diet.allCases where entry.rule(diet).isDisputed {
                XCTAssertNotEqual(entry.rule(diet).verdict(.normal), .conflicts, "\(entry.id) \(diet)")
            }
        }
        XCTAssertNotEqual(Rules.evaluate(item("Karmin"), override: nil, diet: .halal, strictness: .normal).verdict, .conflicts)
    }

    func testEveryReasonCarriesMarkSourceAndYear() throws {
        let checked = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 6, day: 1)))
        let carmine = Rules.results(for: reading([item("Karmin")]), overrides: [:], profile: halal)[0]
        let line = try XCTUnwrap(IngredientDetail.reasons(carmine, diets: halal.diets, checked: checked).first)
        XCTAssertTrue(line.basis.hasPrefix(T("cite.disputed")), line.basis)
        XCTAssertTrue(line.basis.contains(Lexicon.shared.version), line.basis)

        let guessed = Rules.results(for: reading([item("Xqzvb", source: .pork)]), overrides: [:], profile: halal)[0]
        let guess = try XCTUnwrap(IngredientDetail.reasons(guessed, diets: halal.diets, checked: checked).first)
        XCTAssertTrue(guess.basis.hasPrefix(T("cite.guess")), guess.basis)
        XCTAssertTrue(guess.basis.contains("2026"), guess.basis)
    }

    func testOpenOriginIsNotCalledUndisputed() {
        let verdict = DietVerdict(verdict: .unclear, reason: "", basis: .table, disputed: false)
        XCTAssertEqual(Citation.mark(verdict, originKnown: false), T("cite.open"))
        XCTAssertEqual(Citation.mark(verdict, originKnown: true), T("cite.undisputed"))
    }

    // MARK: Art, Filter, Ersatz

    func testSubstitutesAreOwnFittingProductsOfTheSameKind() {
        let bad = check("Bärchen", "Gelatine", kind: .sweets)
        let good = check("Drops", "Zucker", kind: .sweets, daysAgo: 3)
        let otherKind = check("Brot", "Zucker", kind: .bakery, daysAgo: 1)
        let unread = check("Lolli", "Zucker", kind: .sweets, daysAgo: 2, readable: .partial)
        let all = [bad, good, otherKind, unread]
        XCTAssertEqual(Substitutes.find(for: bad, in: all, profile: vegan).map(\.productName), ["Drops"])
        XCTAssertTrue(Substitutes.find(for: good, in: all, profile: vegan).isEmpty, "nur bei „passt nicht“")
        bad.kind = nil
        XCTAssertTrue(Substitutes.find(for: bad, in: all, profile: vegan).isEmpty, "ohne Art kein Vorschlag")
    }

    func testOnlyTheNewestCheckOfAProductCounts() {
        let bad = check("Bärchen", "Gelatine", kind: .sweets)
        let oldGood = check("Drops", "Zucker", kind: .sweets, daysAgo: 30)
        let newBad = check("Drops", "Gelatine", kind: .sweets, daysAgo: 1)
        let sameProduct = check("Bärchen", "Zucker", kind: .sweets, daysAgo: 40)
        XCTAssertTrue(Substitutes.find(for: bad, in: [bad, oldGood, newBad, sameProduct], profile: vegan).isEmpty)
    }

    func testKindFilterAppearsOnlyWithFoodAndCosmetics() {
        XCTAssertTrue(KindFilter.options([.sweets, .dairy, nil]).isEmpty)
        XCTAssertEqual(KindFilter.options([.sweets, .cosmetic]), [.all, .food, .cosmetic])
        XCTAssertTrue(KindFilter.all.includes(nil))
        XCTAssertFalse(KindFilter.food.includes(nil))
        XCTAssertTrue(KindFilter.food.includes(.drinks))
        XCTAssertTrue(KindFilter.cosmetic.includes(.cosmetic))
        XCTAssertTrue(ShelfFilter.fits.includes(status: .fits, kept: false))
        XCTAssertFalse(ShelfFilter.fits.includes(status: .incomplete, kept: false))
    }

    func testKindIsStoredAsPlainTextAndUnknownValuesAreIgnored() {
        let stored = check("Drops", "Zucker", kind: .snacks)
        XCTAssertEqual(stored.kindRaw, "snacks")
        stored.kindRaw = "etwas neues"
        XCTAssertNil(stored.kind)
    }

    // MARK: Ansagen

    func testSpokenResultNamesProfileVerdictAndIngredient() {
        let text = ScanSpeech.result(check("Bärchen", "Gelatine", kind: nil), profile: vegan)
        XCTAssertTrue(text.contains(vegan.summary), text)
        XCTAssertTrue(text.contains(CheckStatus.conflicts.word), text)
        XCTAssertTrue(text.contains("Gelatine"), text)
    }

    func testCameraAnnouncementKeepsTheTip() {
        XCTAssertEqual(ScanSpeech.camera(tip: nil), T("scan.voice"))
        XCTAssertTrue(ScanSpeech.camera(tip: "Tipp.").hasSuffix("Tipp."))
    }
}
