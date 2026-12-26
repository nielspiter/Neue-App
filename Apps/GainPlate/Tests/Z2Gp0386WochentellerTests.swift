import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0386 (26.12.2026): „Diese Woche im Schnitt“ als Teller, größeres neues Stück im Ergebnis, Öl in der Zeile der Nährwerte.
@MainActor
final class Z2Gp0386WochentellerTests: XCTestCase {
    private func entry(_ kind: TodayTimeGroups.Kind, _ kcal: Double) -> Z2WeekPlate.Entry {
        Z2WeekPlate.Entry(id: UUID(), kind: kind, kcal: kcal)
    }

    /// Die Zeilen neben dem Teller ergeben zusammen genau den Schnitt darüber, in der Reihenfolge des Tages.
    func testPartsAddUpToTheShownAverage() {
        let entries: [Z2WeekPlate.Entry] = [entry(.snack, 413), entry(.dinner, 1_737), entry(.breakfast, 1_061), entry(.lunch, 1_433),
                                            entry(.breakfast, 377), entry(.lunch, 603)]
        for average in [2_812.0, 2_870, 1_999, 3_333.4] {
            let parts = Z2WeekPlate.parts(entries, average: average)
            XCTAssertEqual(parts.map(\.kind), [.breakfast, .lunch, .dinner, .snack])
            XCTAssertEqual(parts.reduce(0) { $0 + $1.kcal }, average.rounded(), accuracy: 0.001)
            let odd = parts.filter { $0.kcal.truncatingRemainder(dividingBy: 10) != 0 }
            XCTAssertLessThanOrEqual(odd.count, 1, "nur die größte Tageszeit trägt den Rest")
        }
    }

    /// Stück und Foto gehören zur größten Mahlzeit der Tageszeit; leere Tageszeiten fehlen.
    func testPartsCarryTheLargestMealAndSkipEmptyTimes() {
        let small = entry(.lunch, 300)
        let large = entry(.lunch, 700)
        let parts = Z2WeekPlate.parts([small, large, entry(.dinner, 500), entry(.snack, 0)], average: 1_500)
        XCTAssertEqual(parts.map(\.kind), [.lunch, .dinner])
        XCTAssertEqual(parts.first?.id, large.id)
        XCTAssertEqual(parts.map(\.kcal), [1_000, 500])
        XCTAssertTrue(Z2WeekPlate.parts([], average: 2_000).isEmpty)
        XCTAssertTrue(Z2WeekPlate.parts([large], average: 0).isEmpty)
        XCTAssertNil(Z2WeekPlate.plate([], goal: 3_000, low: 2_740, high: 3_000))
    }

    func testWeekPlateShowsWhereTheAverageLies() throws {
        let parts = Z2WeekPlate.parts([entry(.lunch, 700), entry(.dinner, 700)], average: 2_870)
        let inside = try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_740, high: 3_000))
        XCTAssertEqual(inside.level, .inside)
        XCTAssertEqual(inside.eatenEnd, 2_870 / 3_000, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_900, high: 3_000)).level, .below)
    }

    /// Ergebnis und „Heute“ rechnen in den Bildern glatt: 1.500 gegessen, 1.240 fehlen; mit dem Curry fehlen 890.
    func testExampleNumbersFitAcrossTheScreens() throws {
        let kcal: [Double] = try ["oats", "eggs", "tofu", "chickpeas"].map { try XCTUnwrap(ScreenshotSupport.plateDishes[$0]).kcal }
        let lunch: Double = kcal[0] + kcal[1] + kcal[2]
        XCTAssertEqual(ApproxDisplay.kcal(lunch), lunch)
        XCTAssertEqual(2_740 - lunch, 1_240)
        XCTAssertEqual(2_740 - lunch - kcal[3], 890)
    }

    /// Das neue Stück ist deutlich größer; ein sehr breites bleibt nah an seinem Platz.
    func testNewPieceIsLargerButNeverCoversThePlate() {
        XCTAssertEqual(Z2PlateRing.pulledScale(MealResultView.pulledScale, length: 0.2), 1.3)
        XCTAssertEqual(Z2PlateRing.pulledScale(MealResultView.pulledScale, length: 0.6), 1.06)
        let side: CGFloat = MealResultView.plateSide
        let reach: CGFloat = Z2PlateRing.foodRadius(side: side) * MealResultView.pulledScale + MealResultView.pullDistance
        XCTAssertLessThanOrEqual(reach - side / 2, 20, "bleibt im Seitenrand")
    }

    func testTextsInAllLanguages() throws {
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in ["gp386.details.oil", "gp386.details.oil.plain", "own4.start.purpose"] {
                let text: String = bundle.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(text, key, language)
                XCTAssertFalse(text.isEmpty, language)
            }
        }
    }
}
