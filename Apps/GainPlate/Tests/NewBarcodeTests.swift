import XCTest
@testable import GainPlate

/// Paket P11: Rechnung und Entscheidungen hinter dem Strichcode-Ablauf der neuen Oberfläche (`NewBarcodeLogic`).
final class NewBarcodeTests: XCTestCase {
    private let per100 = NewBarcodeLogic.Per100(kcal: 540, protein: 6.3, carbs: 57, fat: 31)

    func testDefaultIsPackageServingElseHundred() {
        XCTAssertEqual(NewBarcodeLogic.defaultGrams(servingGrams: 30), 30)
        XCTAssertEqual(NewBarcodeLogic.defaultGrams(servingGrams: nil), 100)
        XCTAssertEqual(NewBarcodeLogic.defaultGrams(servingGrams: 0), 100)
        XCTAssertEqual(NewBarcodeLogic.defaultGrams(servingGrams: -5), 100)
        XCTAssertEqual(NewBarcodeLogic.defaultGrams(servingGrams: 5000), 100)
    }

    func testScalingMatchesFoodProductRounding() {
        let product = FoodProduct(id: "4008400402222", name: "Riegel", brand: "", kcal100: 540, protein100: 6.3,
                                  carbs100: 57, fat100: 31, servingGrams: 30)
        for grams in [1.0, 30, 45, 100, 250, 333] {
            let mine = NewBarcodeLogic.scaled(per100, grams: grams)
            let theirs = product.amount(grams: grams)
            XCTAssertEqual(mine.kcal, theirs.kcal, accuracy: 0.001)
            XCTAssertEqual(mine.protein, theirs.protein, accuracy: 0.001)
            XCTAssertEqual(mine.carbs, theirs.carbs, accuracy: 0.001)
            XCTAssertEqual(mine.fat, theirs.fat, accuracy: 0.001)
        }
    }

    func testScalingHundredIsPer100AndZeroIsZero() {
        let hundred = NewBarcodeLogic.scaled(per100, grams: 100)
        XCTAssertEqual(hundred.kcal, 540)
        XCTAssertEqual(NewBarcodeLogic.scaled(per100, grams: 0), NewBarcodeLogic.Amount(kcal: 0, protein: 0, carbs: 0, fat: 0))
        XCTAssertEqual(NewBarcodeLogic.scaled(per100, grams: -20).kcal, 0)
        XCTAssertEqual(NewBarcodeLogic.scaled(per100, grams: .nan).kcal, 0)
    }

    func testChoicesWithAndWithoutServing() {
        let withServing = NewBarcodeLogic.choices(servingGrams: 45)
        XCTAssertEqual(withServing.map(\.kind), [.serving, .twoServings, .hundred])
        XCTAssertEqual(withServing.map(\.grams), [45, 90, 100])
        let without = NewBarcodeLogic.choices(servingGrams: nil)
        XCTAssertEqual(without.map(\.kind), [.hundred])
    }

    func testChoicesDoNotRepeatHundred() {
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: 100).map(\.kind), [.serving, .twoServings])
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: 50).map(\.kind), [.serving, .twoServings])
    }

    func testIsSelected() {
        let choice = NewBarcodeLogic.Choice(kind: .serving, grams: 45)
        XCTAssertTrue(NewBarcodeLogic.isSelected(choice, grams: 45))
        XCTAssertFalse(NewBarcodeLogic.isSelected(choice, grams: 46))
    }

    func testClampAndSteps() {
        XCTAssertEqual(NewBarcodeLogic.clamp(0), 1)
        XCTAssertEqual(NewBarcodeLogic.clamp(99999), 5000)
        XCTAssertEqual(NewBarcodeLogic.clamp(.infinity), 100)
        XCTAssertEqual(NewBarcodeLogic.stepped(100, up: true), 110)
        XCTAssertEqual(NewBarcodeLogic.stepped(100, up: false), 90)
        XCTAssertEqual(NewBarcodeLogic.stepped(33, up: true), 35)
        XCTAssertEqual(NewBarcodeLogic.stepped(250, up: true), 275)
        XCTAssertEqual(NewBarcodeLogic.stepped(1, up: false), 1)
        XCTAssertEqual(NewBarcodeLogic.stepped(5000, up: true), 5000)
        for start in [1.0, 7, 33, 49, 50, 199, 200, 4999] {
            XCTAssertGreaterThanOrEqual(NewBarcodeLogic.stepped(start, up: true), start - 5)
            XCTAssertLessThanOrEqual(NewBarcodeLogic.stepped(start, up: false), start + 5)
            XCTAssertGreaterThanOrEqual(NewBarcodeLogic.stepped(start, up: false), 1)
        }
    }

    func testParseGrams() {
        XCTAssertEqual(NewBarcodeLogic.parseGrams("150"), 150)
        XCTAssertEqual(NewBarcodeLogic.parseGrams(" 150,5 "), 150.5)
        XCTAssertNil(NewBarcodeLogic.parseGrams(""))
        XCTAssertNil(NewBarcodeLogic.parseGrams("abc"))
        XCTAssertNil(NewBarcodeLogic.parseGrams("0"))
        XCTAssertNil(NewBarcodeLogic.parseGrams("-3"))
    }

    func testOwnFoodCodeIsFoundBeforeNetwork() {
        let own = ["4008400402222", "5000159407236"]
        XCTAssertEqual(NewBarcodeLogic.step(code: "5000159407236", ownBarcodes: own), .ownFood(index: 1))
        // Leerzeichen und Striche fallen weg.
        XCTAssertEqual(NewBarcodeLogic.step(code: "4008 4004-02222", ownBarcodes: own), .ownFood(index: 0))
    }

    func testValidUnknownCodeLooksUpAndGarbageIsInvalid() {
        XCTAssertEqual(NewBarcodeLogic.step(code: "4008400402222", ownBarcodes: []), .lookUp(code: "4008400402222"))
        XCTAssertEqual(NewBarcodeLogic.step(code: "12345", ownBarcodes: []), .invalid)
        XCTAssertEqual(NewBarcodeLogic.step(code: "4008400402223", ownBarcodes: []), .invalid)
        XCTAssertEqual(NewBarcodeLogic.step(code: "", ownBarcodes: []), .invalid)
    }

    func testFailureOptions() {
        XCTAssertEqual(NewBarcodeLogic.options(for: .unknown, cameraAvailable: true), [.readLabel, .enterByHand, .scanAgain])
        XCTAssertEqual(NewBarcodeLogic.options(for: .unknown, cameraAvailable: false), [.enterByHand, .scanAgain])
        XCTAssertEqual(NewBarcodeLogic.options(for: .offline, cameraAvailable: true), [.retry, .enterByHand, .scanAgain])
        for failure in [NewBarcodeLogic.Failure.unknown, .offline] {
            XCTAssertTrue(NewBarcodeLogic.options(for: failure, cameraAvailable: false).contains(.enterByHand))
        }
    }

    func testUnknownCodePrefillsDraftWithCode() {
        let draft = BarcodeOutcome.newFoodDraft(code: "4008 4004-02222")
        XCTAssertEqual(draft.barcode, "4008400402222")
    }

    // MARK: GP-0036 (Nr. 14): je 100 g neben deiner Menge, „Wie letztes Mal“

    private func entry(_ name: String, _ grams: Double, day: Int, origin: Meal.Origin = .package) -> NewBarcodeLogic.HistoryEntry {
        NewBarcodeLogic.HistoryEntry(name: name, grams: grams, date: Date(timeIntervalSince1970: Double(day) * 86_400), origin: origin)
    }

    func testPer100AndPortionValuesDiffer() {
        let hundred = NewBarcodeLogic.scaled(per100, grams: 100)
        let portion = NewBarcodeLogic.scaled(per100, grams: 150)
        XCTAssertEqual(hundred.kcal, 540)
        XCTAssertEqual(portion.kcal, 810)
        XCTAssertEqual(hundred.protein, 6)
        XCTAssertEqual(portion.protein, 9)
        XCTAssertEqual(hundred.fat, 31)
        XCTAssertEqual(portion.fat, 47)
    }

    func testLastAmountTakesNewestMatchingEntry() {
        let history = [entry("Skyr (150 g)", 150, day: 5), entry("Skyr (200 g)", 200, day: 9), entry("Skyr (100 g)", 100, day: 2)]
        XCTAssertEqual(NewBarcodeLogic.lastAmount(productName: "Skyr", history: history), 200)
    }

    func testLastAmountNilForUnknownProduct() {
        let history = [entry("Skyr (150 g)", 150, day: 5)]
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Quark", history: history))
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Sky", history: history))
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Skyr", history: []))
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "", history: history))
    }

    func testLastAmountIgnoresPhotoAndLongerNames() {
        let history = [entry("Skyr (300 g)", 300, day: 9, origin: .photo), entry("Skyr (Vanille) (120 g)", 120, day: 8)]
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Skyr", history: history))
        XCTAssertEqual(NewBarcodeLogic.lastAmount(productName: "Skyr (Vanille)", history: history), 120)
    }

    func testLastAmountRejectsInvalidGrams() {
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Skyr", history: [entry("Skyr (0 g)", 0, day: 1)]))
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Skyr", history: [entry("Skyr (9999 g)", 9999, day: 1)]))
        XCTAssertNil(NewBarcodeLogic.lastAmount(productName: "Skyr", history: [entry("Skyr (? g)", .nan, day: 1)]))
    }

    func testChoicesPutLastTimeFirstWithoutDuplicates() {
        let list = NewBarcodeLogic.choices(servingGrams: 45, lastGrams: 150)
        XCTAssertEqual(list.map(\.kind), [.lastTime, .serving, .twoServings, .hundred])
        XCTAssertEqual(list.first?.grams, 150)
        // Gleiche Menge wie eine vorhandene Wahl: kein zweiter Knopf.
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: 45, lastGrams: 100).map(\.kind), [.serving, .twoServings, .hundred])
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: 45, lastGrams: 90).map(\.kind), [.serving, .twoServings, .hundred])
        // Nichts vorausgewählt: bei der Standardmenge ist „letztes Mal“ nicht gewählt.
        XCTAssertFalse(NewBarcodeLogic.isSelected(list[0], grams: NewBarcodeLogic.defaultGrams(servingGrams: 45)))
    }

    func testChoicesWithoutLastTimeUnchanged() {
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: 45, lastGrams: nil), NewBarcodeLogic.choices(servingGrams: 45))
        XCTAssertEqual(NewBarcodeLogic.choices(servingGrams: nil, lastGrams: 0).map(\.kind), [.hundred])
    }
}
