import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0387 (26.12.2026): eigene Bezahlseite, Wochenteller mit vier Bildern, gleiche Breite für gleiche Kalorien.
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
        for days in [0, 14] {
            let line: String = offer(trialDays: days).renewalLine
            XCTAssertTrue(line.contains(offer(trialDays: days).buttonPrice), "Betrag und Verlängerung stehen fest am Knopf")
            XCTAssertGreaterThan(line.count, offer(trialDays: days).buttonPrice.count + 5)
        }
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
}
