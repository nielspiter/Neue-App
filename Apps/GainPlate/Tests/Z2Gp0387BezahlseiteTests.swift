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
        for meal in Z2PaywallHero.meals + Z2PaywallHero.welcomeMeals {
            XCTAssertTrue(ScreenshotSupport.plateDishes.values.contains { $0.photo == meal.photo && $0.kcal == meal.kcal }, meal.photo)
        }
        let plate = try XCTUnwrap(Z2PaywallHero.examplePlate())
        let lengths: [Double] = plate.segments.map(\.length)
        XCTAssertLessThan(lengths[2], lengths[4], "Curry (350) schmaler als Tofu (600)")
    }

    /// „Willkommen“ zeigt einen vollen Teller: Das letzte Stück endet am Anfang des ersten, der Rand ist grün.
    func testWelcomePlateIsFullWithoutAGap() throws {
        let day = try XCTUnwrap(Z2PaywallHero.welcomeDay())
        XCTAssertEqual(day.plate.segments.count, 4)
        XCTAssertEqual(day.photos.count, 4)
        XCTAssertEqual(day.plate.eatenEnd, 1, accuracy: 0.0001)
        XCTAssertEqual(day.plate.level, .inside)
        let lengths: [Double] = day.plate.segments.map(\.length)
        XCTAssertEqual(lengths[0] / lengths[2], 530.0 / 350.0, accuracy: 0.0001, "so breit wie die Kalorien")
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

    private func week() throws -> (parts: [Z2WeekPlate.Part], plate: Z2PlateDay) {
        let kcal: [(TodayTimeGroups.Kind, Double)] = [(.breakfast, 590), (.lunch, 800), (.dinner, 870), (.snack, 610)]
        let parts = kcal.map { Z2WeekPlate.Part(id: UUID(), kind: $0.0, kcal: $0.1) }
        return (parts, try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_740, high: 3_000)))
    }

    private func texts(_ parts: [Z2WeekPlate.Part], width: CGFloat) -> [UUID: (title: String, value: String, width: CGFloat)] {
        Dictionary(uniqueKeysWithValues: parts.map { ($0.id, (title: "Mittag", value: "870 kcal", width: width)) })
    }

    /// Kurze Namen liegen ganz auf ihrem Stück, der grüne Rand bleibt frei.
    func testTagsStayInsideTheirPieces() throws {
        let (parts, plate) = try week()
        let side: CGFloat = Z2WeekAverageRows.plateSide
        let food: CGFloat = Z2PlateRing.foodRadius(side: side)
        let tags = Z2WeekPlate.tags(plate, texts: texts(parts, width: 56), side: side, food: food)
        XCTAssertEqual(tags.count, 4)
        for tag in tags {
            let segment = try XCTUnwrap(plate.segments.first { $0.id == tag.id })
            XCTAssertTrue(Z2WeekPlate.isInside(tag.frame, segment, side: side, food: food))
            XCTAssertFalse(tags.contains { $0.id != tag.id && $0.frame.intersects(tag.frame) })
        }
    }

    /// Ein zu langer Name steht neben dem Teller, berührt das Porzellan nicht und bleibt im Seitenrand.
    func testLongNamesStandBesideThePlate() throws {
        let (parts, plate) = try week()
        let side: CGFloat = Z2WeekAverageRows.plateSide
        let food: CGFloat = Z2PlateRing.foodRadius(side: side)
        var words = texts(parts, width: 56)
        words[parts[3].id] = (title: "Zwischendurch", value: "610 kcal", width: 92)
        let tags = Z2WeekPlate.tags(plate, texts: words, side: side, food: food)
        XCTAssertEqual(tags.count, 4)
        let frame = try XCTUnwrap(tags.first { $0.id == parts[3].id }).frame
        XCTAssertGreaterThanOrEqual(frame.minX, -Z2WeekPlate.tagReach)
        XCTAssertLessThan(frame.maxX, side / 2, "links wie sein Stück")
        for corner in [CGPoint(x: frame.maxX, y: frame.minY), CGPoint(x: frame.maxX, y: frame.maxY)] {
            XCTAssertGreaterThanOrEqual(hypot(corner.x - side / 2, corner.y - side / 2), side / 2)
        }
    }

    func testVeryNarrowPieceHasNoTag() throws {
        let parts = [Z2WeekPlate.Part(id: UUID(), kind: .lunch, kcal: 2_700), Z2WeekPlate.Part(id: UUID(), kind: .snack, kcal: 100)]
        let plate = try XCTUnwrap(Z2WeekPlate.plate(parts, goal: 3_000, low: 2_740, high: 3_000))
        let texts = Dictionary(uniqueKeysWithValues: parts.map { ($0.id, (title: "a", value: "b", width: CGFloat(80))) })
        XCTAssertEqual(Z2WeekPlate.tags(plate, texts: texts, side: 300, food: 124).map(\.id), [parts[0].id])
    }
}
