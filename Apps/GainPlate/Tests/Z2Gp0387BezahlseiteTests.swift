import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0387 (26.12.2026): eigene Bezahlseite, beschrifteter Wochenteller mit vier Bildern, gleiche Breite für gleiche Kalorien.
@MainActor
final class Z2Gp0387BezahlseiteTests: XCTestCase {
    private func offer(trialDays: Int, perMonth: String? = nil, isYearly: Bool = true) -> Z2PaywallOffer {
        Z2PaywallOffer(id: "x", isYearly: isYearly, price: "29,99 €", freePrice: "0 €", perMonth: perMonth, trialDays: trialDays)
    }

    // MARK: Bezahlseite

    func testTrialPathNamesPriceAndPromisesOnlyWhatCanCome() {
        let today = Date(timeIntervalSince1970: 1_797_000_000)
        let sure = offer(trialDays: 14).steps(promise: .sure, today: today)
        XCTAssertEqual(sure.count, 3)
        XCTAssertEqual(sure.first?.detail, "0 €")
        XCTAssertTrue(sure.last?.detail.contains("29,99 €") ?? false)
        XCTAssertEqual(offer(trialDays: 14).steps(promise: .none, today: today).count, 2, "ohne Mitteilungen keine Zusage")
        XCTAssertTrue(offer(trialDays: 0).steps(promise: .sure, today: today).isEmpty)
    }

    func testButtonAlwaysCarriesTheFullPrice() {
        for days in [0, 14] { XCTAssertTrue(offer(trialDays: days).buttonPrice.contains("29,99 €")) }
        XCTAssertTrue(offer(trialDays: 14).buttonTitle.contains("14"))
        XCTAssertTrue(offer(trialDays: 14, perMonth: "2,50 €").note?.contains("2,50 €") ?? false)
        XCTAssertNil(offer(trialDays: 14).note, "ohne günstigeren Monatspreis keine Aussage")
    }

    func testPictureTakesWhatTheTextLeaves() {
        XCTAssertEqual(Z2PaywallPage.heroHeight(room: 640, texts: 420), 220)
        XCTAssertEqual(Z2PaywallPage.heroHeight(room: 640, texts: 300), 250)
        XCTAssertEqual(Z2PaywallPage.heroHeight(room: 500, texts: 420), 130)
        XCTAssertEqual(Z2PaywallPage.heroHeight(room: 0, texts: 0), 130)
    }

    // MARK: Teller

    /// Bezahlseite und Willkommen zeigen jedes Gericht mit denselben Kalorien wie „Heute“.
    func testExampleDayUsesTheSameCaloriesEverywhere() throws {
        for meal in Z2PaywallHero.meals {
            XCTAssertTrue(ScreenshotSupport.plateDishes.values.contains { $0.photo == meal.photo && $0.kcal == meal.kcal }, meal.photo)
        }
        let plate = try XCTUnwrap(Z2PaywallHero.examplePlate())
        let lengths: [Double] = plate.segments.map(\.length)
        XCTAssertLessThan(lengths[2], lengths[4], "Curry (350) schmaler als Tofu (600)")
    }

    func testFourTimesOfDayShowFourDishes() {
        func entry(_ kind: TodayTimeGroups.Kind, _ kcal: Double, _ name: String) -> Z2WeekPlate.Entry {
            Z2WeekPlate.Entry(id: UUID(), kind: kind, kcal: kcal, name: name)
        }
        let tofu = entry(.snack, 500, "Tofu")
        let curry = entry(.snack, 700, "Curry")
        let base = [entry(.breakfast, 500, "Haferbrei"), entry(.lunch, 800, "Curry"), entry(.dinner, 900, "Lachs")]
        XCTAssertEqual(Z2WeekPlate.parts(base + [curry, tofu], average: 2_800).last?.id, tofu.id)
        XCTAssertEqual(Z2WeekPlate.parts(base + [curry], average: 2_800).last?.id, curry.id, "gibt es nur ein Gericht, bleibt es")
    }

    func testTagsStayOnThePlateAndNeverTouch() throws {
        let kcal: [(TodayTimeGroups.Kind, Double)] = [(.breakfast, 590), (.lunch, 800), (.dinner, 870), (.snack, 610)]
        let parts = kcal.map { Z2WeekPlate.Part(id: UUID(), kind: $0.0, kcal: $0.1) }
        let plate = try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_740, high: 3_000))
        let texts = Dictionary(uniqueKeysWithValues: parts.map { ($0.id, (title: "Zwischendurch", value: "870 kcal", width: CGFloat(116))) })
        let side: CGFloat = Z2WeekAverageRows.plateSide
        let tags = Z2WeekPlate.tags(plate, texts: texts, side: side, food: Z2PlateRing.foodRadius(side: side))
        XCTAssertEqual(tags.count, 4)
        for tag in tags {
            XCTAssertTrue(CGRect(x: -17, y: 0, width: side + 34, height: side).contains(tag.frame))
            XCTAssertFalse(tags.contains { $0.id != tag.id && $0.frame.intersects(tag.frame) })
        }
    }

    func testVeryNarrowPieceHasNoTag() throws {
        let parts = [Z2WeekPlate.Part(id: UUID(), kind: .lunch, kcal: 2_700), Z2WeekPlate.Part(id: UUID(), kind: .snack, kcal: 100)]
        let plate = try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_740, high: 3_000))
        let texts = Dictionary(uniqueKeysWithValues: parts.map { ($0.id, (title: "a", value: "b", width: CGFloat(80))) })
        XCTAssertEqual(Z2WeekPlate.tags(plate, texts: texts, side: 300, food: 124).map(\.id), [parts[0].id])
    }
}
